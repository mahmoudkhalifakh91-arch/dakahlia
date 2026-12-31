import 'package:web/web.dart' as web;

void requestPermission() {
  try {
    web.Notification.requestPermission();
  } catch (_) {}
}

/// إشعار المتصفح (يعمل والتطبيق مفتوح)
void show(String title, String body) {
  try {
    if (web.Notification.permission == 'granted') {
      web.Notification(title, web.NotificationOptions(body: body));
    }
  } catch (_) {
    // بعض متصفحات الموبايل لا تدعم الإشعار المباشر؛ القائمة داخل التطبيق تظل ظاهرة
  }
}
