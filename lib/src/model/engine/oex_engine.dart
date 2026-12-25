import 'package:flutter/widgets.dart' show StringCharacters;
import 'package:meta/meta.dart';

/// The length of the longest built-in engine button label, "SF 19 1MB".
const _maxShortNameLength = 9;

/// A third-party chess engine installed on Android via the Open Exchange (OEX) protocol.
@immutable
class const OexEngine({
  /// Stable identifier (`<packageName>:<fileName>`).
  required final String id,

  /// Display name declared in the provider's `enginelist.xml`.
  required final String name,

  /// Android package name of the OEX provider app.
  required final String packageName,

  /// Executable filename declared in the provider's `enginelist.xml`.
  required final String fileName,

  /// Provider app version code.
  final int versionCode = 0,
}) {
  String get shortName {
    if (name.characters.length <= _maxShortNameLength) return name;
    final start = name.characters.take(_maxShortNameLength - 1).toString().trimRight();
    return '$start…';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OexEngine &&
          other.id == id &&
          other.name == name &&
          other.packageName == packageName &&
          other.fileName == fileName &&
          other.versionCode == versionCode;

  @override
  int get hashCode => Object.hash(id, name, packageName, fileName, versionCode);

  @override
  String toString() => 'OexEngine($id, name: $name)';
}

/// Builds an [OexEngine] from a platform channel map.
OexEngine oexEngineFromMap(Map<Object?, Object?> map) {
  return OexEngine(
    id: map['id']! as String,
    name: map['name']! as String,
    packageName: map['packageName']! as String,
    fileName: map['fileName']! as String,
    versionCode: (map['versionCode'] as num?)?.toInt() ?? 0,
  );
}

/// Filesystem paths resolved by Android native code for launching an [OexEngine].
@immutable
class const ResolvedOexExecutable({
  required final String executablePath,
  required final String workingDirectory,
}) {
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ResolvedOexExecutable &&
          other.executablePath == executablePath &&
          other.workingDirectory == workingDirectory;

  @override
  int get hashCode => Object.hash(executablePath, workingDirectory);
}

/// Builds a [ResolvedOexExecutable] from a platform channel map.
ResolvedOexExecutable resolvedOexExecutableFromMap(Map<Object?, Object?> map) {
  return ResolvedOexExecutable(
    executablePath: map['executablePath']! as String,
    workingDirectory: map['workingDirectory']! as String,
  );
}
