import 'package:web/web.dart' as web;

void requestPermission() {
  try {
    web.Notification.requestPermission();
  } catch (_) {}
}

/// إشعار المتصفح (يعمل والتطبيق مفتوح)
void _beep() {
  try {
    final ctx = web.AudioContext();
    final osc = ctx.createOscillator();
    osc.frequency.value = 880;
    osc.connect(ctx.destination);
    osc.start();
    osc.stop(ctx.currentTime + 0.35);
  } catch (_) {}
}

void show(String title, String body) {
  _beep();
  try {
    if (web.Notification.permission == 'granted') {
      web.Notification(title, web.NotificationOptions(body: body));
    }
  } catch (_) {
    // بعض متصفحات الموبايل لا تدعم الإشعار المباشر؛ القائمة داخل التطبيق تظل ظاهرة
  }
}
