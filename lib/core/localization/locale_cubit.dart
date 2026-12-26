import 'dart:ui';

import 'package:flutter_bloc/flutter_bloc.dart';

class LocaleCubit extends Cubit<Locale> {
  LocaleCubit() : super(const Locale('en'));

  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
  ];

  void toggleLocale() {
    emit(state.languageCode == 'en' ? const Locale('hi') : const Locale('en'));
  }

  void setLocale(Locale locale) {
    if (locale.languageCode == 'en' || locale.languageCode == 'hi') {
      emit(locale);
    }
  }
}
