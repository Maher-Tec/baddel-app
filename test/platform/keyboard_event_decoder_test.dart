import 'package:flutter_test/flutter_test.dart';

import 'package:badeli/platform/keyboard_event_decoder.dart';
import 'package:badeli/platform/keyboard_hook.dart';

KeyboardHookEvent event(
  int virtualKey, {
  bool control = false,
  bool shift = false,
  int languageId = 0,
}) {
  return KeyboardHookEvent(
    virtualKey: virtualKey,
    scanCode: 0,
    flags: 0,
    time: 0,
    foregroundWindow: 1,
    processName: 'code.exe',
    languageId: languageId,
    keyDown: true,
    injected: false,
    controlDown: control,
    altDown: false,
    shiftDown: shift,
  );
}

void main() {
  test('navigation and shortcut keys reset the typing buffer', () {
    expect(KeyboardEventDecoder.resetsBuffer(event(0x25)), isTrue);
    expect(KeyboardEventDecoder.resetsBuffer(event(0x24)), isTrue);
    expect(
      KeyboardEventDecoder.resetsBuffer(event(0x41, control: true)),
      isTrue,
    );
    expect(KeyboardEventDecoder.resetsBuffer(event(0x41)), isFalse);
  });

  test('keeps capital letters so the text matches what the app shows', () {
    expect(KeyboardEventDecoder.decode(event(0x48, shift: true)), 'H');
    expect(KeyboardEventDecoder.decode(event(0x48)), 'h');
    expect(KeyboardEventDecoder.decode(event(0xBC, shift: true)), ',');
  });

  test('decodes Shift+H as alef with hamza on the Arabic layout', () {
    expect(
      KeyboardEventDecoder.decode(event(0x48, shift: true, languageId: 0x0401)),
      '\u0623',
    );
  });

  test('decodes the thal key', () {
    expect(KeyboardEventDecoder.decode(event(0xC0)), '`');
  });
}
