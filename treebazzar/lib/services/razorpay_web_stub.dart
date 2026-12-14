/// Stub implementation for non-web platforms.
void openRazorpayWebCheckout({
  required Map<String, dynamic> options,
  required void Function(Map<String, dynamic> response) onSuccess,
  required void Function(Map<String, dynamic> error) onFailure,
  required void Function() onDismiss,
}) {
  onFailure({
    'code': 'UNSUPPORTED_PLATFORM',
    'message': 'Web checkout is only supported on Flutter Web.',
  });
}
