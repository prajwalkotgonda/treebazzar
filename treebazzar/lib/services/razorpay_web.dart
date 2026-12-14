import 'dart:js_interop';
import 'dart:js_interop_unsafe';

@JS('Razorpay')
extension type _RazorpayJS._(JSObject _) implements JSObject {
  external factory _RazorpayJS(JSObject options);
  external void open();
  external void on(String event, JSFunction callback);
}

/// Opens the Razorpay Standard Web Checkout modal using checkout.js.
void openRazorpayWebCheckout({
  required Map<String, dynamic> options,
  required void Function(Map<String, dynamic> response) onSuccess,
  required void Function(Map<String, dynamic> error) onFailure,
  required void Function() onDismiss,
}) {
  if (!globalContext.has('Razorpay')) {
    onFailure({
      'code': 'SCRIPT_NOT_LOADED',
      'message': 'Razorpay checkout.js script is not loaded.',
    });
    return;
  }

  final jsOptions = <String, dynamic>{
    ...options,
    'handler': (JSObject resp) {
      final dartResp = (resp.dartify() as Map?)?.map(
            (k, v) => MapEntry(k.toString(), v),
          ) ??
          <String, dynamic>{};
      onSuccess(dartResp);
    }.toJS,
    'modal': <String, dynamic>{
      'ondismiss': () {
        onDismiss();
      }.toJS,
    },
  }.jsify() as JSObject;

  final rzp = _RazorpayJS(jsOptions);
  rzp.on(
    'payment.failed',
    (JSObject resp) {
      final dartResp = (resp.dartify() as Map?)?.map(
            (k, v) => MapEntry(k.toString(), v),
          ) ??
          <String, dynamic>{};
      final errObj = dartResp['error'];
      if (errObj is Map) {
        onFailure(errObj.map((k, v) => MapEntry(k.toString(), v)));
      } else {
        onFailure({'message': 'Payment failed'});
      }
    }.toJS,
  );
  rzp.open();
}
