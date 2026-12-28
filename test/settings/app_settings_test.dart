import 'package:badeli/core/personality.dart';
import 'package:badeli/core/keyboard_layout.dart';
import 'package:badeli/settings/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppSettings', () {
    test('uses privacy-conscious application defaults', () {
      final settings = AppSettings.inMemory();

      expect(settings.isDetectionEnabled('notepad.exe'), isTrue);
      expect(settings.isDetectionEnabled('winword.exe'), isTrue);
      expect(settings.isDetectionEnabled('code.exe'), isFalse);
      expect(settings.isDetectionEnabled('windowsterminal.exe'), isFalse);
    });

    test('always excludes sensitive applications', () {
      final settings = AppSettings.inMemory(
        detectionEnabledApps: {'bitwarden.exe', 'mstsc.exe'},
      );

      expect(settings.isDetectionEnabled('bitwarden.exe'), isFalse);
      expect(settings.isDetectionEnabled('mstsc.exe'), isFalse);
    });

    test('does not watch apps that only share part of a name', () {
      final settings = AppSettings.inMemory(
        detectionEnabledApps: {'notepad.exe', 'code.exe'},
      );

      expect(settings.isDetectionEnabled('notepad++.exe'), isFalse);
      expect(settings.isDetectionEnabled('opencode.exe'), isFalse);
      expect(settings.isDetectionEnabled('note.exe'), isFalse);
      expect(settings.isDetectionEnabled(''), isFalse);
      expect(settings.isTargetApp('notepad++.exe'), isFalse);
      expect(settings.isDetectionEnabled('Notepad.EXE'), isTrue);
      expect(settings.isDetectionEnabled('notepad'), isTrue);
    });

    test('excludes sensitive applications without the .exe suffix', () {
      final settings = AppSettings.inMemory(
        detectionEnabledApps: {'bitwarden'},
      );

      expect(settings.isDetectionEnabled('bitwarden'), isFalse);
    });

    test('updates an application preference', () async {
      final settings = AppSettings.inMemory();

      await settings.setAppDetectionEnabled('code.exe', true);
      expect(settings.isDetectionEnabled('CODE.EXE'), isTrue);

      await settings.setAppDetectionEnabled('code.exe', false);
      expect(settings.isDetectionEnabled('code.exe'), isFalse);
    });

    test('global pause overrides application preferences', () async {
      final settings = AppSettings.inMemory();

      await settings.setDetectionPaused(true);
      expect(settings.isDetectionEnabled('notepad.exe'), isFalse);
    });

    test('can reopen onboarding without changing preferences', () async {
      final settings = AppSettings.inMemory(onboardingComplete: true);

      await settings.restartOnboarding();

      expect(settings.onboardingComplete, isFalse);
      expect(settings.isDetectionEnabled('notepad.exe'), isTrue);
    });

    test('defaults to Weld El Houma personality and allows switching modes', () async {
      final settings = AppSettings.inMemory();

      expect(settings.personalityMode, PersonalityMode.weldElHouma);

      await settings.setPersonalityMode(PersonalityMode.devTanbir);
      expect(settings.personalityMode, PersonalityMode.devTanbir);
    });

    test('allows adding and removing custom target applications', () async {
      final settings = AppSettings.inMemory();

      await settings.addCustomApp(
        processName: 'whatsapp',
        label: 'WhatsApp Desktop',
        category: 'Messaging',
      );

      expect(settings.isTargetApp('whatsapp.exe'), isTrue);
      expect(settings.isDetectionEnabled('whatsapp.exe'), isTrue);

      await settings.removeCustomApp('whatsapp.exe');
      expect(settings.isTargetApp('whatsapp.exe'), isFalse);
      expect(settings.isDetectionEnabled('whatsapp.exe'), isFalse);
    });

    test('excludes every known password manager even when enabled', () {
      const managers = {
        '1password.exe',
        'dashlane.exe',
        'enpass.exe',
        'keepass.exe',
        'keepassxc.exe',
        'lastpass.exe',
        'nordpass.exe',
        'protonpass.exe',
      };
      final settings = AppSettings.inMemory(detectionEnabledApps: managers);

      for (final manager in managers) {
        expect(settings.isDetectionEnabled(manager), isFalse, reason: manager);
      }
    });

    test('stores the selected keyboard layout profile', () async {
      final settings = AppSettings.inMemory();

      await settings.setLayoutProfile(KeyboardLayoutProfile.frenchAzerty);

      expect(settings.layoutProfile, KeyboardLayoutProfile.frenchAzerty);
    });
  });
}
