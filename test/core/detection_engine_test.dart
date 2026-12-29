import 'package:flutter_test/flutter_test.dart';

import 'package:badeli/core/detection_engine.dart';
import 'package:badeli/core/keyboard_layout.dart';

void main() {
  const detector = DetectionEngine();

  test('detects English typed while the Arabic layout is active', () {
    const intended = 'hello this is code';
    final typed = KeyboardLayout.convert(intended, LayoutDirection.usToArabic);

    final result = detector.detect(typed);

    expect(result, isNotNull);
    expect(result!.shouldWarn, isTrue);
    expect(result.suggestedLanguage, SuggestedLanguage.english);
    expect(result.suggestion, intended);
  });

  test('detects a clear phrase when one converted word has a typo', () {
    final typed = KeyboardLayout.convert(
      'herllo my name is maher',
      LayoutDirection.usToArabic,
    );

    final result = detector.detect(typed);

    expect(result, isNotNull);
    expect(result!.shouldWarn, isTrue);
    expect(result.suggestion, 'herllo my name is maher');
  });

  test('warns for a clear phrase with a short typo and an unknown name', () {
    const intended = 'hello mny name is maher';
    final typed = KeyboardLayout.convert(intended, LayoutDirection.usToArabic);

    final result = detector.detect(typed);

    expect(result, isNotNull);
    expect(result!.shouldWarn, isTrue);
    expect(result.confidence, greaterThanOrEqualTo(0.82));
    expect(result.suggestion, intended);
  });

  test('warns again for a new common phrase after a correction', () {
    const intended = 'nothing apear next i mean';
    final typed = KeyboardLayout.convert(intended, LayoutDirection.usToArabic);

    final result = detector.detect(typed);

    expect(result, isNotNull);
    expect(result!.shouldWarn, isTrue);
    expect(result.suggestion, intended);
  });

  test('warns for a common follow-up phrase with small typos', () {
    const intended = 'im so happy to have you in mmy lige';
    final typed = KeyboardLayout.convert(intended, LayoutDirection.usToArabic);

    final result = detector.detect(typed);

    expect(result, isNotNull);
    expect(result!.shouldWarn, isTrue);
    expect(result.suggestion, intended);
  });

  test('detects Arabic typed while the English layout is active', () {
    const intended = 'مرحبا في من';
    final typed = KeyboardLayout.convert(intended, LayoutDirection.arabicToUs);

    final result = detector.detect(typed);

    expect(result, isNotNull);
    expect(result!.shouldWarn, isTrue);
    expect(result.suggestedLanguage, SuggestedLanguage.arabic);
    expect(result.suggestion, intended);
  });

  test('does not warn on ordinary English', () {
    final result = detector.detect('hello this is code');

    expect(result, isNotNull);
    expect(result!.shouldWarn, isFalse);
  });

  test('does not warn on Tunisian Franco-Arabic developer chat', () {
    final result = detector.detect('3lech flutter ma5demch');

    expect(result, isNotNull);
    expect(result!.shouldWarn, isFalse);
  });

  test('detects a short English phrase in the wrong layout', () {
    final typed = KeyboardLayout.convert('hi', LayoutDirection.usToArabic);

    final result = detector.detect(typed);

    expect(result, isNotNull);
    expect(result!.shouldWarn, isTrue);
    expect(result.suggestion, 'hi');
  });

  test('detects a short Arabic phrase in the wrong layout', () {
    const intended = '\u0641\u064a';
    final typed = KeyboardLayout.convert(intended, LayoutDirection.arabicToUs);

    final result = detector.detect(typed);

    expect(result, isNotNull);
    expect(result!.shouldWarn, isTrue);
    expect(result.suggestion, intended);
  });

  test('does not warn on Tunisian Arabizi with numeric consonants', () {
    final result = detector.detect('3lech ma5demch');

    expect(result, isNotNull);
    expect(result!.shouldWarn, isFalse);
    expect(result.reason, contains('Arabizi'));
  });

  group('everyday Arabic typed while the English layout is active', () {
    for (final phrase in const [
      'كيف حالك اليوم',
      'السلام عليكم ورحمة الله',
      'صباح الخير صديقي',
      'شكرا جدا',
      'موعد العمل الجديد يوم الاثنين',
      'عندي مشكلة في هاتفي',
      'نحب نخرج معاك غدوة',
      'علاش ما جيتش اليوم',
      'اهلا وسهلا بك',
      'تصبح على خير',
      'كل عام وانت بخير',
      'يعطيك الصحة',
      'من فضلك',
      'أهلا بيك',
      'إن شاء الله',
      'أنا في الدار',
      'آسف على التأخير',
      'أحبك برشا',
    ]) {
      test(phrase, () {
        final typed = KeyboardLayout.convert(
          phrase,
          LayoutDirection.arabicToUs,
        );
        final result = detector.detect(typed);
        expect(result!.shouldWarn, isTrue);
        expect(result.suggestion, phrase);
      });
    }
  });

  test('does not warn on everyday English, French, Arabizi or code', () {
    for (final phrase in const [
      'i will send you the file tomorrow',
      'can you call me later',
      'high',
      'high score',
      'Yes',
      'Thanks',
      'The new version is here',
      'Bonjour Nadia',
      'wpm',
      'hub',
      'huit',
      'il',
      'bonjour comment allez vous',
      'merci beaucoup pour votre aide',
      'je ne sais pas',
      'chbik winek tawa',
      'git push origin master',
      'final value equals null',
    ]) {
      expect(detector.detect(phrase)!.shouldWarn, isFalse, reason: phrase);
    }
  });
}
