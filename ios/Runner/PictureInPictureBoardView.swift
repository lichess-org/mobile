import ChessgroundAssets
import SwiftUI

/// The board shown in the Picture in Picture window, as sent by Dart.
///
/// Must match `PictureInPictureBoard` in `lib/src/model/common/picture_in_picture.dart`.
struct PictureInPictureBoard: Decodable, Equatable {
  enum Side: String, Decodable {
    case white, black
  }

  struct Player: Decodable, Equatable {
    let name: String
    let title: String?
    /// Remaining time in milliseconds, as of `clockAt`.
    let clock: Int?
    /// The player's score once the game is over: "1", "0" or "½".
    let score: String?
  }

  /// The board part of the FEN.
  let fen: String
  let lastMove: String?
  let orientation: Side
  let white: Player
  let black: Player
  /// The side whose clock is running, if any.
  let activeClock: Side?
  /// When the clocks were read, in milliseconds since the epoch.
  let clockAt: Double

  /// The remaining time of `side` at `date`, or nil if it has no clock.
  func clock(of side: Side, at date: Date) -> TimeInterval? {
    let player = side == .white ? white : black
    guard let clock = player.clock else { return nil }
    let remaining = TimeInterval(clock) / 1000
    guard activeClock == side else { return remaining }
    let elapsed = date.timeIntervalSince1970 - clockAt / 1000
    return max(0, remaining - elapsed)
  }
}

/// A frame of the Picture in Picture window: the board between the two players, the orientation's
/// side at the bottom.
struct PictureInPictureBoardView: View {
  static let boardSize: CGFloat = 360
  static let playerRowHeight: CGFloat = 40
  static let size = CGSize(width: boardSize, height: boardSize + playerRowHeight * 2)

  let board: PictureInPictureBoard
  let date: Date

  var body: some View {
    let bottom = board.orientation
    let top: PictureInPictureBoard.Side = bottom == .white ? .black : .white
    VStack(spacing: 0) {
      playerRow(top)
      ChessBoardView(
        fen: board.fen,
        lastMove: board.lastMove,
        flipped: board.orientation == .black,
        boardStyle: .fromAppGroup()
      )
      .frame(width: Self.boardSize, height: Self.boardSize)
      .overlay {
        if let white = board.white.score, let black = board.black.score {
          // The game is over: makes it obvious that the window no longer follows a live game.
          ZStack {
            Color.black.opacity(0.55)
            Text("\(white)-\(black)")
              .font(.system(size: 64, weight: .bold))
              .monospacedDigit()
              .foregroundStyle(.white)
          }
        }
      }
      playerRow(bottom)
    }
    .frame(width: Self.size.width, height: Self.size.height)
    .background(Color(white: 0.13))
    .environment(\.colorScheme, .dark)
  }

  private func playerRow(_ side: PictureInPictureBoard.Side) -> some View {
    let player = side == .white ? board.white : board.black
    let isActive = board.activeClock == side
    return HStack(spacing: 6) {
      if let title = player.title {
        Text(title)
          .fontWeight(.bold)
          .foregroundStyle(Color(red: 0.75, green: 0.6, blue: 0.2))
      }
      Text(player.name)
        .fontWeight(.semibold)
        .lineLimit(1)
        .truncationMode(.tail)
      Spacer(minLength: 8)
      if let score = player.score {
        Text(score)
          .fontWeight(.bold)
      } else if let clock = board.clock(of: side, at: date) {
        Text(Self.format(clock))
          .monospacedDigit()
          .fontWeight(.semibold)
          .padding(.horizontal, 6)
          .padding(.vertical, 2)
          .background(
            RoundedRectangle(cornerRadius: 4)
              .fill(isActive ? Color(red: 0.36, green: 0.55, blue: 0.2) : Color(white: 0.25))
          )
      }
    }
    .font(.system(size: 18))
    .foregroundStyle(.white)
    .padding(.horizontal, 10)
    .frame(height: Self.playerRowHeight)
  }

  private static func format(_ time: TimeInterval) -> String {
    let seconds = Int(time.rounded(.up))
    let hours = seconds / 3600
    let minutes = (seconds % 3600) / 60
    let secs = seconds % 60
    return hours > 0
      ? String(format: "%d:%02d:%02d", hours, minutes, secs)
      : String(format: "%d:%02d", minutes, secs)
  }
}
