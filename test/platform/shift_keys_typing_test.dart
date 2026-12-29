import 'package:flutter_test/flutter_test.dart';

import 'package:badeli/core/detection_engine.dart';
import 'package:badeli/core/typing_buffer.dart';
import 'package:badeli/platform/keyboard_event_decoder.dart';
import 'package:badeli/platform/keyboard_hook.dart';

const _punctuationKeys = {' ': 0x20, ';': 0xBA, ']': 0xDD};

KeyboardHookEvent _keyFor(String character) {
  final isCapital = RegExp('[A-Z]').hasMatch(character);
  return KeyboardHookEvent(
    virtualKey:
        _punctuationKeys[character] ?? character.toUpperCase().codeUnitAt(0),
    scanCode: 0,
    flags: 0,
    time: 0,
    foregroundWindow: 1,
    processName: 'notepad.exe',
    languageId: 0x0409,
    keyDown: true,
    injected: false,
    controlDown: false,
    altDown: false,
    shiftDown: isCapital,
  );
}

void main() {
  // These phrases were also typed and corrected by hand in Notepad.
  const phrases = {
    'Hib fd;': 'أهلا بيك',
    'Yk ahx hggi': 'إن شاء الله',
    'Hkh td hg]hv': 'أنا في الدار',
    'Hpf; fvah': 'أحبك برشا',
  };

  phrases.forEach((typed, arabic) {
    test('typing $typed key by key suggests $arabic', () {
      final buffer = TypingBuffer();
      for (final character in typed.split('')) {
        buffer.append(KeyboardEventDecoder.decode(_keyFor(character))!);
      }

      // The correction is refused unless this equals the text in the app.
      expect(buffer.value, typed);
      final result = const DetectionEngine().detect(buffer.value)!;
      expect(result.shouldWarn, isTrue);
      expect(result.suggestion, arabic);
    });
  });
}
