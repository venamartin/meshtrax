import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/helpers/gif_helper.dart';
import 'package:meshtrax/services/notification_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final shown = <ShownNotification>[];
  setUp(() {
    shown.clear();
    NotificationService.debugOnShow = shown.add;
  });
  tearDown(() => NotificationService.debugOnShow = null);

  // Review, 2026-12-22: the text was read as a GIF only after its sender's
  // name went in front of it, so it never was one.
  test('a GIF in a channel reads as one, after its sender', () async {
    await NotificationService().showChannelMessageNotification(
      channelName: '#hike',
      senderName: 'Alice',
      message: GifHelper.encodeGif('AbCdEfGhIjKl12'),
      channelIndex: 1,
    );
    expect(shown.single.body, 'Alice: Sent a GIF');
  });
}
