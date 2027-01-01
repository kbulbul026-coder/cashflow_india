import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/audio/sound_service.dart';
import 'core/localization/locale_cubit.dart';
import 'features/game/data/repositories/local_game_storage_repository.dart';
import 'features/game/domain/repositories/game_storage_repository.dart';
import 'features/game/presentation/bloc/game_bloc.dart';
import 'features/game/presentation/bloc/game_event.dart';
import 'features/main_shell_page.dart';
import 'features/tracker/data/repositories/local_transaction_repository.dart';
import 'features/tracker/domain/repositories/transaction_repository.dart';
import 'features/tracker/presentation/bloc/tracker_bloc.dart';
import 'features/tracker/presentation/bloc/tracker_event.dart';
import 'l10n/generated/app_localizations.dart';

void main() {
  runApp(const CashflowIndiaApp());
}

class CashflowIndiaApp extends StatefulWidget {
  const CashflowIndiaApp({
    super.key,
    this.soundService,
    this.gameStorageRepository,
    this.transactionRepository,
  });

  final SoundService? soundService;
  final GameStorageRepository? gameStorageRepository;
  final TransactionRepository? transactionRepository;

  @override
  State<CashflowIndiaApp> createState() => _CashflowIndiaAppState();
}

class _CashflowIndiaAppState extends State<CashflowIndiaApp> {
  late final SoundService _soundService;
  late final bool _ownsSoundService;
  late final GameStorageRepository _gameStorageRepository;
  late final TransactionRepository _transactionRepository;

  @override
  void initState() {
    super.initState();
    _ownsSoundService = widget.soundService == null;
    _soundService = widget.soundService ?? AudioPlayerSoundService();
    _gameStorageRepository =
        widget.gameStorageRepository ?? LocalGameStorageRepository();
    _transactionRepository =
        widget.transactionRepository ?? LocalTransactionRepository();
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
          create: (_) => GameBloc(
            soundService: _soundService,
            storageRepository: _gameStorageRepository,
          )..add(const GameSavedCheckRequested()),
        ),
        BlocProvider<TrackerBloc>(
          create: (_) => TrackerBloc(repository: _transactionRepository)
            ..add(const TrackerLoaded()),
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
            home: const MainShellPage(),
          );
        },
      ),
    );
  }
}
