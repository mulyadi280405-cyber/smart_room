import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_room/state/theme_state.dart';
import '../helpers/fakes.dart';

void main() {
  test('load membaca mode gelap dari storage', () async {
    final storage = FakeSettingsStorage()..dark = true;
    final theme = ThemeState(storage);
    await theme.load();
    expect(theme.isDark, isTrue);
    expect(theme.mode, ThemeMode.dark);
  });

  test('setDark mengubah tema, memberi tahu listener, dan menyimpan', () {
    final storage = FakeSettingsStorage();
    final theme = ThemeState(storage);
    var calls = 0;
    theme.addListener(() => calls++);
    theme.setDark(true);
    expect(theme.isDark, isTrue);
    expect(calls, 1);
    expect(storage.dark, isTrue);
  });
}
