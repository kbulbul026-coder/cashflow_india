import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';
import 'game/presentation/bloc/game_bloc.dart';
import 'game/presentation/bloc/game_state.dart';
import 'game/presentation/pages/game_page.dart';
import 'game/presentation/pages/lobby_page.dart';
import 'game/presentation/pages/winner_page.dart';
import 'tracker/presentation/pages/daily_tracker_page.dart';

class MainShellPage extends StatefulWidget {
  const MainShellPage({super.key});

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: IndexedStack(
        index: _selectedTab,
        children: [
          BlocBuilder<GameBloc, GameState>(
            buildWhen: (prev, curr) => prev.phase != curr.phase,
            builder: (context, state) {
              return switch (state.phase) {
                GamePhase.lobby => const LobbyPage(),
                GamePhase.playing => const GamePage(),
                GamePhase.gameOver => const WinnerPage(),
              };
            },
          ),
          const DailyTrackerPage(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        key: const Key('main_navigation_bar'),
        selectedIndex: _selectedTab,
        onDestinationSelected: (idx) => setState(() => _selectedTab = idx),
        destinations: [
          NavigationDestination(
            key: const Key('nav_game_tab'),
            icon: const Icon(Icons.casino_outlined),
            selectedIcon: const Icon(Icons.casino),
            label: l10n.tabGame,
          ),
          NavigationDestination(
            key: const Key('nav_tracker_tab'),
            icon: const Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: const Icon(Icons.account_balance_wallet),
            label: l10n.tabDailyTracker,
          ),
        ],
      ),
    );
  }
}
