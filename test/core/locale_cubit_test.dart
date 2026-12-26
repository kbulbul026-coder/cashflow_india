import 'dart:ui';

import 'package:bloc_test/bloc_test.dart';
import 'package:cashflow_india/core/localization/locale_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LocaleCubit', () {
    blocTest<LocaleCubit, Locale>(
      'toggles between en and hi',
      build: LocaleCubit.new,
      act: (cubit) => cubit
        ..toggleLocale()
        ..toggleLocale(),
      expect: () => const <Locale>[Locale('hi'), Locale('en')],
    );

    blocTest<LocaleCubit, Locale>(
      'ignores unsupported locales',
      build: LocaleCubit.new,
      act: (cubit) => cubit.setLocale(const Locale('fr')),
      expect: () => const <Locale>[],
    );
  });
}
