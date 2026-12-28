import 'package:material_ui/material_ui.dart';

import '../../../../core/localization/l10n_keys.dart';
import '../../../../core/utils/inr_formatter.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/player.dart';

class PlayersStatusDialog extends StatelessWidget {
  const PlayersStatusDialog({
    super.key,
    required this.players,
    required this.activePlayerIndex,
    required this.onInspectPlayer,
    required this.onConfirmNewGame,
  });

  final List<Player> players;
  final int activePlayerIndex;
  final ValueChanged<Player> onInspectPlayer;
  final VoidCallback onConfirmNewGame;

  Future<void> _showNewGameConfirmation(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.newGameConfirmTitle),
        content: Text(l10n.newGameConfirmMessage),
        actions: [
          TextButton(
            key: const Key('new_game_cancel_button'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const Key('new_game_confirm_button'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.newGame),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      Navigator.of(context).pop();
      onConfirmNewGame();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(l10n.playersStatusTitle),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < players.length; i++)
                _PlayerStatusTile(
                  player: players[i],
                  turnOrder: i + 1,
                  isActive: i == activePlayerIndex,
                  l10n: l10n,
                  onTap: () {
                    Navigator.of(context).pop();
                    onInspectPlayer(players[i]);
                  },
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          key: const Key('open_new_game_confirm_button'),
          onPressed: () => _showNewGameConfirmation(context),
          child: Text(l10n.newGame),
        ),
        FilledButton.tonal(
          key: const Key('players_status_close_button'),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.close),
        ),
      ],
    );
  }
}

class _PlayerStatusTile extends StatelessWidget {
  const _PlayerStatusTile({
    required this.player,
    required this.turnOrder,
    required this.isActive,
    required this.l10n,
    required this.onTap,
  });

  final Player player;
  final int turnOrder;
  final bool isActive;
  final AppLocalizations l10n;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isFastTrack = player.track == TrackType.fastTrack;
    final trackLabel = isFastTrack ? l10n.fastTrack : l10n.ratRace;
    final secondaryMetrics = isFastTrack
        ? '${l10n.addedCashFlow}: ${formatInr(player.fastTrackAddedCashFlow)}'
        : '${l10n.passiveIncome}: ${formatInr(player.statement.passiveIncome)} • '
            '${l10n.totalExpenses}: ${formatInr(player.statement.totalExpenses)}';

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: isActive ? Color(player.colorValue).withValues(alpha: 0.12) : null,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Color(player.colorValue),
          child: Text(
            '$turnOrder',
            style: const TextStyle(color: Colors.white),
          ),
        ),
        title: Row(
          children: [
            Flexible(
              child: Text(
                player.name,
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (player.isBot) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.indigo.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  l10n.aiBadge,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Colors.indigo.shade900,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
            ],
            if (isActive) ...[
              const SizedBox(width: 6),
              Text(
                '• ${l10n.currentTurnBadge}',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Colors.teal.shade800,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${resolveL10nKey(l10n, player.professionTitleKey)} • $trackLabel',
            ),
            Text('${l10n.cashOnHand}: ${formatInr(player.cashOnHand)}'),
            Text(secondaryMetrics, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}
