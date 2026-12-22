import 'package:flutter_riverpod/experimental/mutation.dart';
import 'package:lichess_mobile/src/model/auth/auth_repository.dart';
import 'package:lichess_mobile/src/model/auth/auth_storage.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:material_ui/material_ui.dart';

/// Shows an error snackbar when the sign-in [signInMutation] fails.
///
/// Meant to be used as the listener of `ref.listen(signInMutation, ...)`.
void showSignInErrorSnackBar(BuildContext context, MutationState<void> state) {
  if (state case MutationError(:final error) when error is! SignInCancelledException) {
    showSnackBar(context, signInErrorMessage(context, error), type: SnackBarType.error);
  }
}

/// The message telling the user why signing in failed with [error].
String signInErrorMessage(BuildContext context, Object error) {
  return switch (error) {
    SecureStorageException() => kSecureStorageErrorMessage,
    _ => context.l10n.mobileSomethingWentWrong,
  };
}

/// Shown when the session could not be saved because the device secure storage failed.
const kSecureStorageErrorMessage =
    "Your session could not be saved: this device's secure storage is not working.";
