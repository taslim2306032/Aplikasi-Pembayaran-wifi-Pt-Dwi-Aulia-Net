import 'dart:js_interop';
import 'dart:js_interop_unsafe';

Future<bool> requestWebPermission() async {
  try {
    final globalThis = globalContext;
    final notifClass = globalThis['Notification'] as JSObject?;
    if (notifClass == null) return false;

    final permission = notifClass['permission'] as JSString?;
    if (permission?.toDart == 'granted') return true;

    final requestFn = notifClass['requestPermission'];
    if (requestFn == null) return false;

    final result = (requestFn as JSFunction).callAsFunction(notifClass);
    if (result is JSPromise) {
      final jsResult = await result.toDart;
      final permStr = (jsResult as JSString).toDart;
      return permStr == 'granted';
    }
    return false;
  } catch (e) {
    return false;
  }
}

void showWebNotification({
  required String title,
  required String body,
  String icon = 'icons/Icon-192.png',
}) {
  try {
    final globalThis = globalContext;
    final notifClass = globalThis['Notification'] as JSObject?;
    if (notifClass == null) return;

    final permission = notifClass['permission'] as JSString?;
    if (permission?.toDart != 'granted') return;

    final options = JSObject();
    options['body'] = body.toJS;
    options['icon'] = icon.toJS;
    options['badge'] = icon.toJS;

    (notifClass as JSFunction).callAsConstructor(title.toJS, options);
  } catch (e) {}
}

