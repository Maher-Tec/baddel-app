import 'package:badeli/screens/dashboard_controller.dart';
import 'package:badeli/settings/app_settings.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('baddel/keyboard_hook');

  Future<String> logAfterTyping(String app, {required bool developer}) async {
    SharedPreferences.setMockInitialValues({});
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async => null);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final controller = DashboardController(
      settings: AppSettings.inMemory(developerModeEnabled: developer),
      enableDesktopShell: false,
    );
    for (final key in 'SECRET'.codeUnits) {
      await messenger.handlePlatformMessage(
        channel.name,
        const StandardMethodCodec().encodeMethodCall(
          MethodCall('keyEvent', {
            'virtualKey': key,
            'scanCode': 0,
            'flags': 0,
            'time': 0,
            'foregroundWindow': 1,
            'processName': app,
          }),
        ),
        (_) {},
      );
    }
    await pumpEventQueue();
    final log = controller.debugMessages.join('\n');
    controller.dispose();
    return log;
  }

  test('never logs keys typed in a password manager', () async {
    final log = await logAfterTyping('bitwarden.exe', developer: true);
    expect(log, isNot(contains('vk=')));
  });

  test('never logs keys typed in an app with detection disabled', () async {
    final log = await logAfterTyping('code.exe', developer: true);
    expect(log, isNot(contains('vk=')));
  });

  test('does not keep typed text outside developer mode', () async {
    final log = await logAfterTyping('notepad.exe', developer: false);
    expect(log, isNot(contains('secret')));
    expect(log, isNot(contains('vk=')));
  });

  test('still traces enabled apps in developer mode', () async {
    final log = await logAfterTyping('notepad.exe', developer: true);
    expect(log, contains('secret'));
  });
}
