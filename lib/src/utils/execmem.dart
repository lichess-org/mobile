import 'dart:ffi';
import 'dart:io';

import 'package:flutter/foundation.dart';

typedef _MmapNative = Pointer<Void> Function(
  Pointer<Void> address,
  Size length,
  Int32 protection,
  Int32 flags,
  Int32 fd,
  Long offset,
);

typedef _MmapDart = Pointer<Void> Function(
  Pointer<Void> address,
  int length,
  int protection,
  int flags,
  int fd,
  int offset,
);

typedef _MunmapNative = Int32 Function(Pointer<Void> address, Size length);

typedef _MunmapDart = int Function(Pointer<Void> address, int length);

/// Whether this process is allowed to load code from memory.
///
/// FFI callbacks (`NativeCallable`) are backed by trampolines on anonymous pages that are made
/// executable with `mprotect`. Hardened Android systems can deny this - on GrapheneOS, the
/// per-app "Dynamic code loading via memory" toggle does - and creating such a callback then
/// aborts the process. Code that can do without an FFI callback should check [isRestricted] first.
// ignore: avoid_classes_with_only_static_members
abstract class ExecmemRestriction() {
  // SELinux flag set when executable anonymous memory is denied (DENY_EXECMEM).
  static const int _denyExecmem = 1;
  static const List<String> _flagFiles = [
    '/proc/self/attr/grapheneos_flags',
    '/proc/self/attr/selinux_flags',
  ];

  static bool? _cached;

  /// Overrides reading [_flagFiles] in tests.
  @visibleForTesting
  static String? Function(String path)? debugReadFile;

  /// Overrides the executable memory probe in tests.
  @visibleForTesting
  static bool Function()? debugProbeExecmem;

  /// Whether executable anonymous memory is denied to this process.
  static bool get isRestricted => _cached ??= _detect();

  /// Forgets the detected value, so that the next read detects it again.
  @visibleForTesting
  static void resetCache() {
    _cached = null;
  }

  static bool _detect() {
    if (!Platform.isAndroid && debugReadFile == null && debugProbeExecmem == null) {
      return false;
    }
    for (final path in _flagFiles) {
      final value = _readFile(path);
      if (value == null) continue;
      final flags = int.tryParse(value.trim(), radix: 16);
      if (flags != null) {
        return (flags & _denyExecmem) != 0;
      }
    }
    return (debugProbeExecmem ?? _probeExecmem)();
  }

  static String? _readFile(String path) {
    final reader = debugReadFile;
    if (reader != null) return reader(path);
    try {
      final file = File(path);
      if (!file.existsSync()) return null;
      return file.readAsStringSync();
    } catch (_) {
      return null;
    }
  }

  // Last resort for systems that deny executable memory without exposing flags: try to map a
  // single executable anonymous page.
  static bool _probeExecmem() {
    if (!Platform.isAndroid && !Platform.isLinux) return false;
    try {
      final process = DynamicLibrary.process();
      final mmap = process.lookupFunction<_MmapNative, _MmapDart>('mmap', isLeaf: true);
      final munmap = process.lookupFunction<_MunmapNative, _MunmapDart>('munmap', isLeaf: true);

      const probeLength = 4096;
      const protRead = 0x1;
      const protExec = 0x4;
      const mapPrivate = 0x2;
      const mapAnonymous = 0x20;
      final mapping = mmap(
        nullptr,
        probeLength,
        protRead | protExec,
        mapPrivate | mapAnonymous,
        -1,
        0,
      );
      final mapFailed = sizeOf<IntPtr>() == 4 ? 0xFFFFFFFF : -1;
      if (mapping.address == mapFailed) return true;
      munmap(mapping, probeLength);
      return false;
    } catch (_) {
      return false;
    }
  }
}
