import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/localization/l10n_keys.dart';
import '../../../../core/utils/inr_formatter.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../bloc/game_bloc.dart';
import '../bloc/game_event.dart';
import '../bloc/game_state.dart';

class WinnerPage extends StatelessWidget {
  const WinnerPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<GameBloc, GameState>(
      builder: (context, state) {
        final winner = state.winner;
        final reasonText = switch (state.winReason) {
          WinReason.dreamPurchased => l10n.wonByDream,
          WinReason.hardModeComplete => l10n.wonByHardMode,
          _ => l10n.wonByCashFlow,
        };

        return Scaffold(
          appBar: AppBar(title: Text(l10n.appTitle)),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.emoji_events,
                        size: 64,
                        color: Colors.amber,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l10n.winnerTitle,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      if (winner != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          winner.isBot
                              ? '${winner.name} [${l10n.aiBadge}]'
                              : winner.name,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          resolveL10nKey(l10n, winner.dreamTitleKey),
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(reasonText, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        Text(
                          '${l10n.addedCashFlow}: '
                          '${formatInr(winner.fastTrackAddedCashFlow)}',
                        ),
                        Text(
                          '${l10n.cashOnHand}: ${formatInr(winner.cashOnHand)}',
                        ),
                      ],
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: () => context
                            .read<GameBloc>()
                            .add(const GameReturnedToLobby()),
                        child: Text(l10n.playAgain),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
