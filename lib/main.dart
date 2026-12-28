import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/audio/sound_service.dart';
import 'core/localization/locale_cubit.dart';
import 'features/game/presentation/bloc/game_bloc.dart';
import 'features/game/presentation/bloc/game_state.dart';
import 'features/game/presentation/pages/game_page.dart';
import 'features/game/presentation/pages/lobby_page.dart';
import 'features/game/presentation/pages/winner_page.dart';
import 'l10n/generated/app_localizations.dart';

void main() {
  runApp(const CashflowIndiaApp());
}

class CashflowIndiaApp extends StatefulWidget {
  const CashflowIndiaApp({super.key, this.soundService});

  final SoundService? soundService;

  @override
  State<CashflowIndiaApp> createState() => _CashflowIndiaAppState();
}

class _CashflowIndiaAppState extends State<CashflowIndiaApp> {
  late final SoundService _soundService;
  late final bool _ownsSoundService;

  @override
  void initState() {
    super.initState();
    _ownsSoundService = widget.soundService == null;
    _soundService = widget.soundService ?? AudioPlayerSoundService();
  }

  @override
  void dispose() {
    if (_ownsSoundService) {
      _soundService.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<LocaleCubit>(create: (_) => LocaleCubit()),
        BlocProvider<SoundCubit>(create: (_) => SoundCubit(_soundService)),
        BlocProvider<GameBloc>(
          create: (_) => GameBloc(soundService: _soundService),
        ),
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
            home: BlocBuilder<GameBloc, GameState>(
              buildWhen: (prev, curr) => prev.phase != curr.phase,
              builder: (context, state) {
                return switch (state.phase) {
                  GamePhase.lobby => const LobbyPage(),
                  GamePhase.playing => const GamePage(),
                  GamePhase.gameOver => const WinnerPage(),
                };
              },
            ),
          );
        },
      ),
    );
  }
}
