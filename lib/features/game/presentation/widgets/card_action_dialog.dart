import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/localization/l10n_keys.dart';
import '../../../../core/utils/inr_formatter.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/board_space.dart';
import '../../domain/entities/deal_card.dart';
import '../../domain/entities/player.dart';
import '../../domain/services/game_calculator.dart';
import '../bloc/game_bloc.dart';
import '../bloc/game_event.dart';
import '../bloc/game_state.dart';
import 'bookkeeping_dialog.dart';

class PendingActionOverlay extends StatelessWidget {
  const PendingActionOverlay({
    super.key,
    required this.pending,
    required this.activePlayer,
  });

  final PendingAction pending;
  final Player activePlayer;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<GameBloc>();
    final l10n = AppLocalizations.of(context);

    return ColoredBox(
      color: Colors.black54,
      child: Center(
        child: switch (pending) {
          OpportunityChoicePending() => AlertDialog(
              title: Text(l10n.chooseDealType),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FilledButton(
                    key: const Key('small_deal_button'),
                    onPressed: () =>
                        bloc.add(const GameDealTypeSelected(DealSize.small)),
                    child: Text(l10n.smallDeal),
                  ),
                  const SizedBox(height: 8),
                  FilledButton.tonal(
                    key: const Key('big_deal_button'),
                    onPressed: () =>
                        bloc.add(const GameDealTypeSelected(DealSize.big)),
                    child: Text(l10n.bigDeal),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => bloc.add(const GamePendingDeclined()),
                  child: Text(l10n.passDeal),
                ),
              ],
            ),
          DealCardPending(:final card, :final requiredLoan) => AlertDialog(
              title: Text(resolveL10nKey(l10n, card.titleKey)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(resolveL10nKey(l10n, card.descriptionKey)),
                  const SizedBox(height: 12),
                  _InfoLine(l10n.costLabel, formatInr(card.cost)),
                  _InfoLine(l10n.downPaymentLabel, formatInr(card.downPayment)),
                  _InfoLine(l10n.mortgageLabel, formatInr(card.mortgage)),
                  _InfoLine(
                    l10n.cashFlowLabel,
                    formatInr(card.monthlyCashFlow),
                  ),
                  if (requiredLoan > 0) ...[
                    const SizedBox(height: 8),
                    Text(
                      '${l10n.bankLoan}: ${formatInr(requiredLoan)} '
                      '(${formatInr((requiredLoan * 0.1).round())}/mo)',
                      style: TextStyle(color: Colors.deepOrange.shade700),
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => bloc.add(const GamePendingDeclined()),
                  child: Text(l10n.passDeal),
                ),
                FilledButton(
                  key: const Key('review_deal_button'),
                  onPressed: () => bloc.add(
                    GameDealReviewStarted(
                      takeRequiredLoan: requiredLoan > 0,
                    ),
                  ),
                  child: Text(
                    requiredLoan > 0
                        ? l10n.takeLoanAndReview
                        : l10n.proceedToBookkeeping,
                  ),
                ),
              ],
            ),
          MarketOfferPending(:final card, :final matchingAssets) =>
            AlertDialog(
              title: Text(resolveL10nKey(l10n, card.titleKey)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(resolveL10nKey(l10n, card.descriptionKey)),
                  const SizedBox(height: 12),
                  if (matchingAssets.isEmpty)
                    Text(l10n.noMatchingAssets)
                  else
                    for (final asset in matchingAssets)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          tileColor: Colors.blue.shade50,
                          title: Text(resolveL10nKey(l10n, asset.titleKey)),
                          subtitle: Text(
                            '${l10n.offerPriceLabel}: '
                            '${formatInr(GameCalculator.marketSalePrice(asset, card))}',
                          ),
                          trailing: FilledButton(
                            onPressed: () =>
                                bloc.add(GameMarketAssetSelected(asset)),
                            child: Text(l10n.sellAsset),
                          ),
                        ),
                      ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => bloc.add(const GamePendingDeclined()),
                  child: Text(l10n.continueBtn),
                ),
              ],
            ),
          BookkeepingPending() => BookkeepingDialog(
              pending: pending as BookkeepingPending,
              onVerify: (val) => bloc.add(GameBookkeepingVerified(val)),
              onRequestHint: () =>
                  bloc.add(const GameBookkeepingHintRequested()),
              onConfirm: () => bloc.add(const GamePendingConfirmed()),
              onCancel: () => bloc.add(const GamePendingDeclined()),
            ),
          DoodadPending(:final card, :final requiredLoan) => AlertDialog(
              title: Text(resolveL10nKey(l10n, card.titleKey)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(resolveL10nKey(l10n, card.descriptionKey)),
                  const SizedBox(height: 10),
                  _InfoLine(l10n.costLabel, formatInr(card.cost)),
                  if (requiredLoan > 0)
                    Text(
                      '${l10n.loanTakenNotice}: ${formatInr(requiredLoan)}',
                      style: TextStyle(color: Colors.red.shade700),
                    ),
                ],
              ),
              actions: [
                FilledButton(
                  key: const Key('confirm_pending_button'),
                  onPressed: () => bloc.add(const GamePendingConfirmed()),
                  child: Text(l10n.payNow),
                ),
              ],
            ),
          CharityPending(:final donationAmount) => AlertDialog(
              title: Text(l10n.spaceCharity),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.charityPrompt),
                  const SizedBox(height: 8),
                  _InfoLine(l10n.costLabel, formatInr(donationAmount)),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => bloc.add(const GamePendingDeclined()),
                  child: Text(l10n.declineCharity),
                ),
                FilledButton(
                  key: const Key('confirm_pending_button'),
                  onPressed: () => bloc.add(const GamePendingConfirmed()),
                  child: Text(l10n.donateCharity),
                ),
              ],
            ),
          BabyPending(:final reachedMax) => AlertDialog(
              title: Text(l10n.spaceBaby),
              content: Text(
                reachedMax ? l10n.babyMaxMessage : l10n.babyMessage,
              ),
              actions: [
                FilledButton(
                  key: const Key('confirm_pending_button'),
                  onPressed: () => bloc.add(const GamePendingConfirmed()),
                  child: Text(l10n.continueBtn),
                ),
              ],
            ),
          DownsizedPending(:final expensesDue) => AlertDialog(
              title: Text(l10n.spaceDownsized),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.downsizedMessage),
                  const SizedBox(height: 8),
                  _InfoLine(l10n.totalExpenses, formatInr(expensesDue)),
                ],
              ),
              actions: [
                FilledButton(
                  key: const Key('confirm_pending_button'),
                  onPressed: () => bloc.add(const GamePendingConfirmed()),
                  child: Text(l10n.payNow),
                ),
              ],
            ),
          FastTrackEscapePending(:final startingIncome) => AlertDialog(
              title: Text(l10n.escapedTitle),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.escapedMessage),
                  const SizedBox(height: 8),
                  _InfoLine(l10n.fastTrackIncome, formatInr(startingIncome)),
                  _InfoLine(l10n.cashOnHand, formatInr(startingIncome)),
                ],
              ),
              actions: [
                FilledButton(
                  key: const Key('confirm_pending_button'),
                  onPressed: () => bloc.add(const GamePendingConfirmed()),
                  child: Text(l10n.enterFastTrack),
                ),
              ],
            ),
          FastTrackBusinessPending(:final card) => AlertDialog(
              title: Text(resolveL10nKey(l10n, card.titleKey)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(resolveL10nKey(l10n, card.descriptionKey)),
                  const SizedBox(height: 10),
                  _InfoLine(l10n.costLabel, formatInr(card.cost)),
                  _InfoLine(
                    l10n.cashFlowLabel,
                    formatInr(card.monthlyCashFlow),
                  ),
                  if (activePlayer.cashOnHand < card.cost) ...[
                    const SizedBox(height: 6),
                    Text(
                      l10n.notEnoughCash,
                      style: TextStyle(color: Colors.red.shade700),
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => bloc.add(const GamePendingDeclined()),
                  child: Text(l10n.passDeal),
                ),
                FilledButton(
                  onPressed: activePlayer.cashOnHand >= card.cost
                      ? () => bloc.add(const GamePendingConfirmed())
                      : null,
                  child: Text(l10n.buyBusiness),
                ),
              ],
            ),
          FastTrackDreamPending(:final dream, :final isOwnDream) => AlertDialog(
              title: Text(resolveL10nKey(l10n, dream.titleKey)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(resolveL10nKey(l10n, dream.descriptionKey)),
                  const SizedBox(height: 8),
                  _InfoLine(l10n.costLabel, formatInr(dream.cost)),
                  if (!isOwnDream) ...[
                    const SizedBox(height: 6),
                    Text(l10n.otherPlayerDream),
                  ] else if (activePlayer.cashOnHand < dream.cost) ...[
                    const SizedBox(height: 6),
                    Text(
                      l10n.notEnoughCash,
                      style: TextStyle(color: Colors.red.shade700),
                    ),
                  ],
                ],
              ),
              actions: [
                if (isOwnDream && activePlayer.cashOnHand >= dream.cost)
                  TextButton(
                    onPressed: () => bloc.add(const GamePendingDeclined()),
                    child: Text(l10n.passDeal),
                  ),
                FilledButton(
                  onPressed: () => bloc.add(const GamePendingConfirmed()),
                  child: Text(
                    isOwnDream && activePlayer.cashOnHand >= dream.cost
                        ? l10n.buyDream
                        : l10n.continueBtn,
                  ),
                ),
              ],
            ),
          FastTrackSetbackPending(:final type, :final amountLost) =>
            AlertDialog(
              title: Text(switch (type) {
                FastTrackSpaceType.taxAudit => l10n.spaceTaxAudit,
                FastTrackSpaceType.lawsuit => l10n.spaceLawsuit,
                _ => l10n.spaceDivorce,
              }),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(switch (type) {
                    FastTrackSpaceType.taxAudit => l10n.taxAuditMsg,
                    FastTrackSpaceType.lawsuit => l10n.lawsuitMsg,
                    _ => l10n.divorceMsg,
                  }),
                  const SizedBox(height: 8),
                  _InfoLine(l10n.costLabel, formatInr(amountLost)),
                ],
              ),
              actions: [
                FilledButton(
                  key: const Key('confirm_pending_button'),
                  onPressed: () => bloc.add(const GamePendingConfirmed()),
                  child: Text(l10n.continueBtn),
                ),
              ],
            ),
        },
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
