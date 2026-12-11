import AVFoundation
import AVKit
import CoreMedia
import Flutter
import os
import SwiftUI
import UIKit

/// Shows the board of a live game in a Picture in Picture window when the app goes to the
/// background, over the `mobile.lichess.org/picture_in_picture` channel.
///
/// The window shows a video made of frames rendered here (`PictureInPictureBoardView`) and fed to
/// an `AVSampleBufferDisplayLayer`: Flutter doesn't draw in the background. While the window is
/// shown the app keeps running, so the Dart side keeps its socket and sends the new positions.
///
/// Dart calls `setBoard {board}` to make the window available and update it, and `clear` when the
/// screen showing the game is left. Calls back with `onActiveChanged {active, dismissed}` when the
/// window is shown or closed; `dismissed` when the user closed it while the app is in the
/// background, after which the app goes back to the usual background behaviour.
public final class PictureInPicturePlugin: NSObject, FlutterPlugin {
  /// The scale the frames are rendered at, over `PictureInPictureBoardView.size` points.
  private static let frameScale: CGFloat = 2
  private static let logger = Logger(subsystem: "org.lichess.mobileV2", category: "PictureInPicture")

  private let channel: FlutterMethodChannel

  private var board: PictureInPictureBoard?
  private var hostView: UIView?
  private var displayLayer: AVSampleBufferDisplayLayer?
  private var controller: AVPictureInPictureController?
  private var possibleObservation: NSKeyValueObservation?
  /// Redraws the frame every second, for the running clock, and so the layer always has a recent
  /// frame to show.
  private var tickTimer: Timer?
  private var previousAudioCategory: AVAudioSession.Category?
  private var previousAudioOptions: AVAudioSession.CategoryOptions = []
  /// Set when the user taps the window's button to return to the app, as opposed to closing it.
  private var isRestoring = false

  private init(channel: FlutterMethodChannel) {
    self.channel = channel
    super.init()
    NotificationCenter.default.addObserver(
      self, selector: #selector(willEnterForeground),
      name: UIScene.willEnterForegroundNotification, object: nil)
  }

  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "mobile.lichess.org/picture_in_picture", binaryMessenger: registrar.messenger())
    let instance = PictureInPicturePlugin(channel: channel)
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "isSupported":
      result(AVPictureInPictureController.isPictureInPictureSupported())
    case "setBoard":
      do {
        let args = call.arguments as? [String: Any] ?? [:]
        let board: PictureInPictureBoard = try Self.decode(args["board"])
        setBoard(board)
        result(nil)
      } catch {
        result(
          FlutterError(code: "bad_args", message: String(describing: error), details: nil))
      }
    case "clear":
      tearDown()
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  // MARK: - Setup

  private func setBoard(_ board: PictureInPictureBoard) {
    self.board = board
    let isNew = controller == nil
    if isNew { setUp() }
    renderFrame()
    // Once the layer has a frame, for the system to read the live time range against its time.
    if isNew { controller?.invalidatePlaybackState() }
  }

  private func setUp() {
    guard AVPictureInPictureController.isPictureInPictureSupported(),
      let window = Self.keyWindow()
    else {
      log("not supported or no window")
      return
    }

    configureAudioSession()

    let layer = AVSampleBufferDisplayLayer()
    layer.videoGravity = .resizeAspect
    // A timebase running on the host clock, which also times the frames: the current time is
    // always inside the live range returned by `pictureInPictureControllerTimeRangeForPlayback`.
    var timebase: CMTimebase?
    CMTimebaseCreateWithSourceClock(
      allocator: kCFAllocatorDefault, sourceClock: CMClockGetHostTimeClock(),
      timebaseOut: &timebase)
    if let timebase {
      CMTimebaseSetTime(timebase, time: CMClockGetTime(CMClockGetHostTimeClock()))
      CMTimebaseSetRate(timebase, rate: 1)
      layer.controlTimebase = timebase
    }
    // The layer must be in the view hierarchy for the window to start automatically when the app
    // goes to the background. One point in the top-left corner, which the screen's rounded corner
    // hides.
    let view = UIView(frame: CGRect(x: 0, y: 0, width: 1, height: 1))
    view.isUserInteractionEnabled = false
    layer.frame = view.bounds
    view.layer.addSublayer(layer)
    window.addSubview(view)

    let source = AVPictureInPictureController.ContentSource(
      sampleBufferDisplayLayer: layer, playbackDelegate: self)
    let controller = AVPictureInPictureController(contentSource: source)
    controller.delegate = self
    controller.canStartPictureInPictureAutomaticallyFromInline = true
    controller.requiresLinearPlayback = true

    possibleObservation = controller.observe(\.isPictureInPicturePossible, options: [.new]) {
      [weak self] _, change in
      self?.log("possible: \(change.newValue ?? false)")
    }

    hostView = view
    displayLayer = layer
    self.controller = controller

    tickTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
      self?.renderFrame()
    }
  }

  private func tearDown() {
    tickTimer?.invalidate()
    tickTimer = nil
    possibleObservation = nil
    if controller?.isPictureInPictureActive == true {
      controller?.stopPictureInPicture()
    }
    controller?.delegate = nil
    controller = nil
    if let displayLayer {
      if #available(iOS 17.0, *) {
        displayLayer.sampleBufferRenderer.flush(removingDisplayedImage: true, completionHandler: nil)
      } else {
        displayLayer.flushAndRemoveImage()
      }
    }
    displayLayer = nil
    hostView?.removeFromSuperview()
    hostView = nil
    board = nil
    restoreAudioSession()
  }

  /// Picture in Picture needs the `playback` category, which keeps the app running in the
  /// background. Mixes with other audio, so that the window doesn't stop the user's music.
  private func configureAudioSession() {
    guard previousAudioCategory == nil else { return }
    let session = AVAudioSession.sharedInstance()
    previousAudioCategory = session.category
    previousAudioOptions = session.categoryOptions
    do {
      try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
      try session.setActive(true)
    } catch {
      log("audio session error: \(error)")
    }
  }

  private func restoreAudioSession() {
    guard let category = previousAudioCategory else { return }
    previousAudioCategory = nil
    do {
      try AVAudioSession.sharedInstance().setCategory(
        category, mode: .default, options: previousAudioOptions)
    } catch {
      log("audio session error: \(error)")
    }
  }

  @objc private func willEnterForeground() {
    guard let controller else { return }
    // Back in the app, the board is on screen again.
    if controller.isPictureInPictureActive {
      controller.stopPictureInPicture()
    }
    // Restored when the window was closed in the background, the window must be possible again
    // for the next time the app goes to the background.
    configureAudioSession()
  }

  // MARK: - Frames

  private func renderFrame() {
    guard let board, let displayLayer else { return }
    let date = Date()
    let image: CGImage? = MainActor.assumeIsolated {
      let renderer = ImageRenderer(content: PictureInPictureBoardView(board: board, date: date))
      renderer.scale = Self.frameScale
      return renderer.cgImage
    }
    guard let image, let pixelBuffer = Self.pixelBuffer(from: image),
      let sampleBuffer = Self.sampleBuffer(from: pixelBuffer)
    else {
      log("could not render frame")
      return
    }
    if #available(iOS 17.0, *) {
      let renderer = displayLayer.sampleBufferRenderer
      if renderer.status == .failed { renderer.flush() }
      renderer.enqueue(sampleBuffer)
    } else {
      if displayLayer.status == .failed { displayLayer.flush() }
      displayLayer.enqueue(sampleBuffer)
    }
  }

  private static func pixelBuffer(from image: CGImage) -> CVPixelBuffer? {
    let attributes =
      [
        kCVPixelBufferCGImageCompatibilityKey: true,
        kCVPixelBufferCGBitmapContextCompatibilityKey: true,
        kCVPixelBufferIOSurfacePropertiesKey: [:] as CFDictionary,
      ] as CFDictionary
    var buffer: CVPixelBuffer?
    let status = CVPixelBufferCreate(
      kCFAllocatorDefault, image.width, image.height, kCVPixelFormatType_32BGRA, attributes,
      &buffer)
    guard status == kCVReturnSuccess, let buffer else { return nil }

    CVPixelBufferLockBaseAddress(buffer, [])
    defer { CVPixelBufferUnlockBaseAddress(buffer, []) }
    guard
      let context = CGContext(
        data: CVPixelBufferGetBaseAddress(buffer),
        width: image.width,
        height: image.height,
        bitsPerComponent: 8,
        bytesPerRow: CVPixelBufferGetBytesPerRow(buffer),
        space: CGColorSpace(name: CGColorSpace.sRGB)!,
        bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue
          | CGBitmapInfo.byteOrder32Little.rawValue)
    else { return nil }
    context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
    return buffer
  }

  /// A sample buffer of `pixelBuffer`, shown as soon as it is enqueued.
  private static func sampleBuffer(from pixelBuffer: CVPixelBuffer) -> CMSampleBuffer? {
    var format: CMVideoFormatDescription?
    CMVideoFormatDescriptionCreateForImageBuffer(
      allocator: kCFAllocatorDefault, imageBuffer: pixelBuffer, formatDescriptionOut: &format)
    guard let format else { return nil }
    var timing = CMSampleTimingInfo(
      duration: .invalid,
      presentationTimeStamp: CMClockGetTime(CMClockGetHostTimeClock()),
      decodeTimeStamp: .invalid)
    var sampleBuffer: CMSampleBuffer?
    CMSampleBufferCreateReadyWithImageBuffer(
      allocator: kCFAllocatorDefault, imageBuffer: pixelBuffer, formatDescription: format,
      sampleTiming: &timing, sampleBufferOut: &sampleBuffer)
    guard let sampleBuffer else { return nil }
    if let attachments = CMSampleBufferGetSampleAttachmentsArray(
      sampleBuffer, createIfNecessary: true),
      CFArrayGetCount(attachments) > 0
    {
      let dictionary = unsafeBitCast(
        CFArrayGetValueAtIndex(attachments, 0), to: CFMutableDictionary.self)
      CFDictionarySetValue(
        dictionary,
        Unmanaged.passUnretained(kCMSampleAttachmentKey_DisplayImmediately).toOpaque(),
        Unmanaged.passUnretained(kCFBooleanTrue).toOpaque())
    }
    return sampleBuffer
  }

  // MARK: - Helpers

  private static func keyWindow() -> UIWindow? {
    UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .flatMap(\.windows)
      .first { $0.isKeyWindow }
  }

  private static func decode<T: Decodable>(_ value: Any?) throws -> T {
    guard let value, JSONSerialization.isValidJSONObject(value) else {
      throw DecodingError.dataCorrupted(
        .init(codingPath: [], debugDescription: "Not a JSON object"))
    }
    let data = try JSONSerialization.data(withJSONObject: value)
    return try JSONDecoder().decode(T.self, from: data)
  }

  /// Logs to the unified log, also in release builds: `#if DEBUG` code is compiled out of the
  /// Runner target, which doesn't define the flag.
  private func log(_ message: String) {
    Self.logger.info("\(message, privacy: .public)")
  }
}

// MARK: - AVPictureInPictureControllerDelegate

extension PictureInPicturePlugin: AVPictureInPictureControllerDelegate {
  public func pictureInPictureControllerDidStartPictureInPicture(
    _ pictureInPictureController: AVPictureInPictureController
  ) {
    log("started")
    isRestoring = false
    channel.invokeMethod("onActiveChanged", arguments: ["active": true, "dismissed": false])
  }

  public func pictureInPictureControllerDidStopPictureInPicture(
    _ pictureInPictureController: AVPictureInPictureController
  ) {
    let dismissed = !isRestoring && UIApplication.shared.applicationState == .background
    isRestoring = false
    log("stopped, dismissed: \(dismissed)")
    if dismissed {
      // Without the playback category, the app is suspended as usual, which stops the game sounds
      // and closes the socket.
      restoreAudioSession()
    }
    channel.invokeMethod("onActiveChanged", arguments: ["active": false, "dismissed": dismissed])
  }

  public func pictureInPictureController(
    _ pictureInPictureController: AVPictureInPictureController,
    failedToStartPictureInPictureWithError error: Error
  ) {
    log("failed to start: \(error)")
  }

  public func pictureInPictureController(
    _ pictureInPictureController: AVPictureInPictureController,
    restoreUserInterfaceForPictureInPictureStopWithCompletionHandler completionHandler:
      @escaping (Bool) -> Void
  ) {
    // The game screen is still there, under the window.
    isRestoring = true
    completionHandler(true)
  }
}

// MARK: - AVPictureInPictureSampleBufferPlaybackDelegate

extension PictureInPicturePlugin: AVPictureInPictureSampleBufferPlaybackDelegate {
  /// The window can't hide its play/pause button with public API: pausing closes it instead, as
  /// there is nothing to pause in a live game. Closed in the background, the app then goes back to
  /// the usual background behaviour (see `pictureInPictureControllerDidStopPictureInPicture`).
  public func pictureInPictureController(
    _ pictureInPictureController: AVPictureInPictureController, setPlaying playing: Bool
  ) {
    guard !playing else { return }
    log("paused: closing")
    DispatchQueue.main.async {
      pictureInPictureController.stopPictureInPicture()
    }
  }

  /// A range of infinite duration: live content, without skip buttons nor scrubber.
  public func pictureInPictureControllerTimeRangeForPlayback(
    _ pictureInPictureController: AVPictureInPictureController
  ) -> CMTimeRange {
    CMTimeRange(start: .zero, duration: .positiveInfinity)
  }

  public func pictureInPictureControllerIsPlaybackPaused(
    _ pictureInPictureController: AVPictureInPictureController
  ) -> Bool {
    false
  }

  public func pictureInPictureController(
    _ pictureInPictureController: AVPictureInPictureController,
    didTransitionToRenderSize newRenderSize: CMVideoDimensions
  ) {}

  public func pictureInPictureController(
    _ pictureInPictureController: AVPictureInPictureController,
    skipByInterval skipInterval: CMTime, completion completionHandler: @escaping () -> Void
  ) {
    completionHandler()
  }
}
