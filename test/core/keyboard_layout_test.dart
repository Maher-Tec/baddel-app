import 'package:flutter_test/flutter_test.dart';

import 'package:badeli/core/keyboard_layout.dart';

void main() {
  group('KeyboardLayout', () {
    test('converts US keys to Arabic characters', () {
      expect(
        KeyboardLayout.convert('qwerty', LayoutDirection.usToArabic),
        '\u0636\u0635\u062b\u0642\u0641\u063a',
      );
    });

    test('handles the b key as a multi-character Arabic sequence', () {
      expect(
        KeyboardLayout.convert('b', LayoutDirection.usToArabic),
        '\u0644\u0627',
      );
      expect(
        KeyboardLayout.convert('\u0644\u0627', LayoutDirection.arabicToUs),
        'b',
      );
    });

    test('converts the thal key in both directions', () {
      const typed = 'ih`h'; // هاذا
      const arabic = '\u0647\u0627\u0630\u0627';
      expect(KeyboardLayout.convert(typed, LayoutDirection.usToArabic), arabic);
      expect(KeyboardLayout.convert(arabic, LayoutDirection.arabicToUs), typed);
    });

    test('converts the Shift keys for hamza and madda in both directions', () {
      const pairs = {
        'Hib': '\u0623\u0647\u0644\u0627', // أهلا
        'Yk ahx': '\u0625\u0646 \u0634\u0627\u0621', // إن شاء
        'Nst': '\u0622\u0633\u0641', // آسف
        'Gk': '\u0644\u0623\u0646', // لأن
        'Tk': '\u0644\u0625\u0646', // لإن
        'Bk': '\u0644\u0622\u0646', // لآن
      };
      pairs.forEach((typed, arabic) {
        expect(KeyboardLayout.convert(typed, LayoutDirection.usToArabic), arabic);
        expect(KeyboardLayout.convert(arabic, LayoutDirection.arabicToUs), typed);
      });
    });

    test('ignores capitals that come from Caps Lock', () {
      expect(
        KeyboardLayout.convert('HIB', LayoutDirection.usToArabic),
        '\u0627\u0647\u0644\u0627',
      );
    });

    test('prefers the multi-character reverse mapping', () {
      expect(
        KeyboardLayout.convert(
          '\u0644\u0627\u0645',
          LayoutDirection.arabicToUs,
        ),
        'bl',
      );
    });

    test('passes through punctuation, digits, spaces, and mixed scripts', () {
      expect(
        KeyboardLayout.convert('q 123! سلام', LayoutDirection.usToArabic),
        '\u0636 123! \u0633\u0644\u0627\u0645',
      );
      expect(
        KeyboardLayout.convert('\u0636 123! hello', LayoutDirection.arabicToUs),
        'q 123! hello',
      );
    });

    test('returns an empty string unchanged', () {
      expect(KeyboardLayout.convert('', LayoutDirection.usToArabic), isEmpty);
    });

    test('supports the French AZERTY physical key profile', () {
      expect(
        KeyboardLayout.convertForProfile(
          'azerty',
          LayoutDirection.usToArabic,
          KeyboardLayoutProfile.frenchAzerty,
        ),
        KeyboardLayout.convert('qwerty', LayoutDirection.usToArabic),
      );
      expect(
        KeyboardLayout.convertForProfile(
          '\u0636\u0635\u062b\u0642\u0641\u063a',
          LayoutDirection.arabicToUs,
          KeyboardLayoutProfile.frenchAzerty,
        ),
        'azerty',
      );
    });

    test('maps the AZERTY M and punctuation keys by position', () {
      const profile = KeyboardLayoutProfile.frenchAzerty;
      // M sits where US has ";", and the comma sits where US has "M".
      expect(
        KeyboardLayout.convertForProfile('m', LayoutDirection.usToArabic, profile),
        '\u0643',
      );
      expect(
        KeyboardLayout.convertForProfile(';', LayoutDirection.usToArabic, profile),
        '\u0648',
      );
      const phrase = 'comment allez vous mon ami';
      final typed = KeyboardLayout.convertForProfile(
        phrase,
        LayoutDirection.usToArabic,
        profile,
      );
      expect(
        KeyboardLayout.convertForProfile(typed, LayoutDirection.arabicToUs, profile),
        phrase,
      );
    });

    test('leaves real punctuation alone when converting to AZERTY', () {
      expect(
        KeyboardLayout.convertForProfile(
          '\u0636.',
          LayoutDirection.arabicToUs,
          KeyboardLayoutProfile.frenchAzerty,
        ),
        'a.',
      );
    });

    test('supports Arabic phonetic conversion', () {
      expect(
        KeyboardLayout.convertForProfile('salam', LayoutDirection.usToArabic, KeyboardLayoutProfile.arabicPhonetic),
        '\u0633\u0627\u0644\u0627\u0645',
      );
      expect(
        KeyboardLayout.convertForProfile('\u0633\u0644\u0627\u0645', LayoutDirection.arabicToUs, KeyboardLayoutProfile.arabicPhonetic),
        'slam',
      );
    });

    test('keeps Arabic 101 compatible with the standard map', () {
      expect(
        KeyboardLayout.convertForProfile('qwerty', LayoutDirection.usToArabic, KeyboardLayoutProfile.arabic101),
        KeyboardLayout.convert('qwerty', LayoutDirection.usToArabic),
      );
    });
  });
}
