import 'package:flutter_test/flutter_test.dart';
import 'package:lifesync/services/notification_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('NotificationService', () {
    test('showNotification and scheduleNotification return Futures', () async {
      final service = NotificationService();

      expect(service.showNotification(0, 'title', 'body'), isA<Future<void>>());

      final when = DateTime.now().add(Duration(seconds: 1));
      expect(
        service.scheduleNotification(1, 't', 'b', when),
        isA<Future<void>>(),
      );
    });
  });
}
