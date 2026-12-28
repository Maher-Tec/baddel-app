import 'package:badeli/core/keyboard_layout.dart';
import 'package:badeli/screens/dashboard_controller.dart';
import 'package:badeli/settings/app_settings.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('baddel/keyboard_hook');

  test('pastes text converted with the layout the user selected', () async {
    SharedPreferences.setMockInitialValues({});
    final typed = KeyboardLayout.convertForProfile(
      'azerty',
      LayoutDirection.usToArabic,
      KeyboardLayoutProfile.frenchAzerty,
    );
    Object? pasted;
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'captureSelection') return typed;
      if (call.method == 'pasteReplacement') {
        pasted = call.arguments;
        return true;
      }
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    final controller = DashboardController(
      settings: AppSettings.inMemory(
        layoutProfile: KeyboardLayoutProfile.frenchAzerty,
      ),
      enableDesktopShell: false,
    );
    addTearDown(controller.dispose);

    controller.runTestConversion(typed);
    expect(controller.testConvertedOutput, 'azerty');

    await messenger.handlePlatformMessage(
      channel.name,
      const StandardMethodCodec().encodeMethodCall(
        const MethodCall('manualFixRequested'),
      ),
      (_) {},
    );
    await pumpEventQueue();
    expect(pasted, 'azerty');
  });
}
