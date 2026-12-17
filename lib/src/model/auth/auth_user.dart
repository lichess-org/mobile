import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/user/user.dart';

part 'auth_user.freezed.dart';
part 'auth_user.g.dart';

@Freezed(fromJson: true, toJson: true)
sealed class const AuthUser._() with _$AuthUser {
  const factory({
    required LightUser user,
    required String token,

    /// The real name of the account, from its profile, for its avatar.
    ///
    /// `null` if the account has no real name, or for a session stored before it was recorded.
    String? realName,
  }) = _AuthUser;

  /// The initials shown by the avatar of the account.
  String get initials => accountInitials(username: user.name, realName: realName);

  factory fromJson(Map<String, dynamic> json) => _$AuthUserFromJson(json);
}
