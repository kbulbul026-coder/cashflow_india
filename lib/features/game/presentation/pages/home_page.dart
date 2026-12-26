import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/localization/locale_cubit.dart';
import '../../../../core/utils/inr_formatter.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/player.dart';
import '../bloc/game_bloc.dart';
import '../bloc/game_event.dart';
import '../bloc/game_state.dart';
import '../widgets/two_track_board_painter.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          TextButton(
            key: const Key('language_toggle_button'),
            onPressed: () => context.read<LocaleCubit>().toggleLocale(),
            child: Text(l10n.switchLanguage),
          ),
        ],
      ),
      body: BlocBuilder<GameBloc, GameState>(
        builder: (context, state) {
          final player = state.activePlayer;
          final statement = player.statement;
          final balanceSheet = player.balanceSheet;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AspectRatio(
                  aspectRatio: 1.25,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: CustomPaint(
                        painter: TwoTrackBoardPainter(players: state.players),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                player.track == TrackType.fastTrack
                                    ? l10n.fastTrack
                                    : l10n.ratRace,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${l10n.currentTurn}: ${player.name}',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  key: const Key('next_turn_button'),
                  onPressed: () =>
                      context.read<GameBloc>().add(const GameTurnEnded()),
                  child: Text(l10n.nextTurn),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.incomeStatement,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        _MetricRow(
                          label: l10n.salary,
                          value: formatInr(statement.salary),
                        ),
                        _MetricRow(
                          label: l10n.passiveIncome,
                          value: formatInr(statement.passiveIncome),
                        ),
                        _MetricRow(
                          label: l10n.totalExpenses,
                          value: formatInr(statement.totalExpenses),
                        ),
                        const Divider(),
                        _MetricRow(
                          label: l10n.monthlyCashFlow,
                          value: formatInr(statement.monthlyCashFlow),
                          isEmphasized: true,
                        ),
                        if (statement.canEscapeRatRace) ...[
                          const SizedBox(height: 8),
                          Text(
                            l10n.escapeReady,
                            style: TextStyle(color: Colors.green.shade800),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.balanceSheet,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        _MetricRow(
                          label: l10n.assets,
                          value: formatInr(balanceSheet.totalAssets),
                        ),
                        _MetricRow(
                          label: l10n.liabilities,
                          value: formatInr(balanceSheet.totalLiabilities),
                        ),
                        const Divider(),
                        _MetricRow(
                          label: l10n.netWorth,
                          value: formatInr(balanceSheet.netWorth),
                          isEmphasized: true,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({
    required this.label,
    required this.value,
    this.isEmphasized = false,
  });

  final String label;
  final String value;
  final bool isEmphasized;

  @override
  Widget build(BuildContext context) {
    final textStyle = isEmphasized
        ? Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.bold,
            )
        : Theme.of(context).textTheme.bodyMedium;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: textStyle),
          Text(value, style: textStyle),
        ],
      ),
    );
  }
}
