import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/localization/locale_cubit.dart';
import 'features/game/presentation/bloc/game_bloc.dart';
import 'features/game/presentation/pages/home_page.dart';
import 'l10n/generated/app_localizations.dart';

void main() {
  runApp(const CashflowIndiaApp());
}

class CashflowIndiaApp extends StatelessWidget {
  const CashflowIndiaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<LocaleCubit>(create: (_) => LocaleCubit()),
        BlocProvider<GameBloc>(create: (_) => GameBloc()),
      ],
      child: BlocBuilder<LocaleCubit, Locale>(
        builder: (context, locale) {
          return MaterialApp(
            onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
            locale: locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
            ),
            home: const HomePage(),
          );
        },
      ),
    );
  }
}
