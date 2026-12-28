import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/audio/sound_service.dart';
import '../../../../core/localization/locale_cubit.dart';
import '../../../../core/utils/inr_formatter.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/player.dart';
import '../bloc/game_bloc.dart';
import '../bloc/game_event.dart';
import '../bloc/game_state.dart';
import '../widgets/animated_board_view.dart';
import '../widgets/card_action_dialog.dart';
import '../widgets/financial_statement_sheet.dart';
import '../widgets/players_status_dialog.dart';

class GamePage extends StatelessWidget {
  const GamePage({super.key});

  void _openPlayersStatusDialog(BuildContext context, GameState state) {
    final bloc = context.read<GameBloc>();
    showDialog<void>(
      context: context,
      builder: (_) => PlayersStatusDialog(
        players: state.players,
        activePlayerIndex: state.activePlayerIndex,
        onInspectPlayer: (player) => _openStatementSheet(context, player),
        onConfirmNewGame: () => bloc.add(const GameReturnedToLobby()),
      ),
    );
  }

  void _openStatementSheet(BuildContext context, Player player) {
    final bloc = context.read<GameBloc>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: BlocBuilder<GameBloc, GameState>(
          builder: (sheetCtx, state) {
            final current = state.players.firstWhere(
              (p) => p.id == player.id,
              orElse: () => player,
            );
            return FinancialStatementSheet(
              player: current,
              canRepayLoan: state.pendingAction == null &&
                  !current.isBot &&
                  current.id == state.activePlayer.id,
              onRepayLoan: () => bloc.add(const GameLoanRepaid()),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<GameBloc>();

    return BlocBuilder<GameBloc, GameState>(
      builder: (context, state) {
        final player = state.activePlayer;
        final isFastTrack = player.track == TrackType.fastTrack;
        final isDownsized = player.downsizedTurnsRemaining > 0;
        final hasPending = state.pendingAction != null;
        final isAiTurn = player.isBot;
        final controlsBlocked = hasPending || isAiTurn;
        final activeLabel =
            isAiTurn ? '${player.name} [${l10n.aiBadge}]' : player.name;

        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.appTitle),
            actions: [
              IconButton(
                key: const Key('app_bar_statement_button'),
                tooltip: l10n.viewStatement,
                onPressed: () => _openStatementSheet(context, player),
                icon: const Icon(Icons.receipt_long),
              ),
              BlocBuilder<SoundCubit, bool>(
                builder: (context, isMuted) {
                  return IconButton(
                    key: const Key('sound_toggle_button'),
                    tooltip: isMuted ? l10n.soundOff : l10n.soundOn,
                    onPressed: () => context.read<SoundCubit>().toggleMute(),
                    icon: Icon(
                      isMuted ? Icons.volume_off : Icons.volume_up,
                    ),
                  );
                },
              ),
              IconButton(
                key: const Key('players_status_button'),
                tooltip: l10n.playersStatusTitle,
                onPressed: () => _openPlayersStatusDialog(context, state),
                icon: const Icon(Icons.group_outlined),
              ),
              TextButton(
                key: const Key('language_toggle_button'),
                onPressed: () => context.read<LocaleCubit>().toggleLocale(),
                child: Text(l10n.switchLanguage),
              ),
            ],
          ),
          body: Stack(
            children: [
              Column(
                children: [
                  SizedBox(
                    height: 54,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      itemCount: state.players.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final p = state.players[index];
                        final active = index == state.activePlayerIndex;
                        final nameLabel =
                            p.isBot ? '${p.name} (${l10n.aiBadge})' : p.name;
                        return ActionChip(
                          avatar: CircleAvatar(
                            backgroundColor: Color(p.colorValue),
                          ),
                          backgroundColor: active
                              ? Color(p.colorValue).withValues(alpha: 0.18)
                              : null,
                          label: Text(
                            '$nameLabel • ${formatInr(p.cashOnHand)}',
                          ),
                          onPressed: () => _openStatementSheet(context, p),
                        );
                      },
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: AnimatedBoardView(
                            players: state.players,
                            activePlayerId: player.id,
                            moveSequence: state.moveSequence,
                            lastMovedPlayerId: state.lastMovedPlayerId,
                            lastMoveFromPosition: state.lastMoveFromPosition,
                            lastMoveSteps: state.lastMoveSteps,
                            centerChild: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  isFastTrack ? l10n.fastTrack : l10n.ratRace,
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                Text(
                                  '${l10n.turnLabel} ${state.turnNumber} • $activeLabel',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                if (state.lastDiceValues.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    '${l10n.diceRolled}: ${state.lastDiceValues.join(' + ')}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelMedium
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (isAiTurn)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                      child: Text(
                        l10n.aiThinking,
                        style: TextStyle(
                          color: Colors.indigo.shade700,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    )
                  else if (state.lastNotice != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                      child: Text(
                        _formatNotice(l10n, state.lastNotice!),
                        style: TextStyle(
                          color: Colors.teal.shade800,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isDownsized && !state.hasRolledThisTurn)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Text(
                                '${l10n.downsizedSkip} (${player.downsizedTurnsRemaining} ${l10n.turnsLeft})',
                                style: TextStyle(color: Colors.red.shade700),
                              ),
                            )
                          else if (!isFastTrack &&
                              player.charityTurnsRemaining > 0)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Text(
                                '${l10n.charityActive} (${player.charityTurnsRemaining} ${l10n.turnsLeft})',
                                style: TextStyle(color: Colors.orange.shade800),
                              ),
                            ),
                          Row(
                            children: [
                              OutlinedButton.icon(
                                key: const Key('view_statement_button'),
                                onPressed: () =>
                                    _openStatementSheet(context, player),
                                icon: const Icon(Icons.receipt_long),
                                label: Text(l10n.viewStatement),
                              ),
                              const SizedBox(width: 8),
                              if (!state.hasRolledThisTurn && !isDownsized) ...[
                                if (!isFastTrack)
                                  Expanded(
                                    child: FilledButton(
                                      key: const Key('roll_one_die_button'),
                                      onPressed: controlsBlocked
                                          ? null
                                          : () => bloc.add(
                                                const GameDiceRolled(),
                                              ),
                                      child: Text(l10n.rollOneDie),
                                    ),
                                  ),
                                if (isFastTrack ||
                                    player.charityTurnsRemaining > 0) ...[
                                  if (!isFastTrack) const SizedBox(width: 8),
                                  Expanded(
                                    child: FilledButton.tonal(
                                      key: const Key('roll_two_dice_button'),
                                      onPressed: controlsBlocked
                                          ? null
                                          : () => bloc.add(
                                                const GameDiceRolled(
                                                  diceCount: 2,
                                                ),
                                              ),
                                      child: Text(l10n.rollTwoDice),
                                    ),
                                  ),
                                ],
                              ] else
                                Expanded(
                                  child: FilledButton(
                                    key: const Key('next_turn_button'),
                                    onPressed: controlsBlocked
                                        ? null
                                        : () => bloc.add(const GameTurnEnded()),
                                    child: Text(l10n.nextTurn),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              if (state.pendingAction != null)
                PendingActionOverlay(
                  pending: state.pendingAction!,
                  activePlayer: player,
                ),
            ],
          ),
        );
      },
    );
  }

  String _formatNotice(AppLocalizations l10n, LastNotice notice) {
    final text = notice.messageKey == 'cashFlowDayCollected'
        ? l10n.cashFlowDayCollected
        : l10n.paycheckCollected;
    if (notice.amount == null) return text;
    return '$text +${formatInr(notice.amount!)}';
  }
}
