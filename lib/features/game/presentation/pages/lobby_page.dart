import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/localization/l10n_keys.dart';
import '../../../../core/localization/locale_cubit.dart';
import '../../../../core/utils/inr_formatter.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/game_catalog.dart';
import '../bloc/game_bloc.dart';
import '../bloc/game_event.dart';
import '../bloc/game_state.dart';

class LobbyPage extends StatelessWidget {
  const LobbyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<GameBloc>();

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
          final drafts = state.lobbyDrafts;
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(
                      l10n.lobbyTitle,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.lobbySubtitle,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    if (state.hasSavedGame) ...[
                      Card(
                        color: Colors.teal.shade50,
                        child: ListTile(
                          leading: const Icon(Icons.restore),
                          title: Text(l10n.resumeSavedGame),
                          trailing: FilledButton.tonal(
                            key: const Key('resume_game_button'),
                            onPressed: () => bloc.add(const GameResumed()),
                            child: Text(l10n.continueBtn),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    const SizedBox(height: 8),
                    SegmentedButton<LobbyMode>(
                      key: const Key('lobby_mode_toggle'),
                      segments: [
                        ButtonSegment<LobbyMode>(
                          value: LobbyMode.solo,
                          icon: const Icon(Icons.person),
                          label: Text(l10n.soloMode),
                        ),
                        ButtonSegment<LobbyMode>(
                          value: LobbyMode.vsAi,
                          icon: const Icon(Icons.smart_toy_outlined),
                          label: Text(l10n.vsAiMode),
                        ),
                        ButtonSegment<LobbyMode>(
                          value: LobbyMode.passAndPlay,
                          icon: const Icon(Icons.group),
                          label: Text(l10n.multiplayerMode),
                        ),
                      ],
                      selected: <LobbyMode>{_currentMode(drafts)},
                      onSelectionChanged: (selection) => bloc.add(
                        LobbyModeSelected(selection.first),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Card(
                      child: Column(
                        children: [
                          SwitchListTile(
                            key: const Key('hard_mode_202_toggle'),
                            title: Text(l10n.hardMode202Title),
                            subtitle: Text(l10n.hardMode202Subtitle),
                            value: state.isHardMode202,
                            onChanged: (val) => bloc.add(
                              LobbySettingsUpdated(isHardMode202: val),
                            ),
                          ),
                          const Divider(height: 1),
                          SwitchListTile(
                            key: const Key('practice_mode_toggle'),
                            title: Text(l10n.practiceModeTitle),
                            subtitle: Text(l10n.practiceModeSubtitle),
                            value: state.practiceStatementMode,
                            onChanged: (val) => bloc.add(
                              LobbySettingsUpdated(practiceStatementMode: val),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (var i = 0; i < drafts.length; i++)
                      _PlayerDraftCard(
                        index: i,
                        draft: drafts[i],
                        canRemove: drafts.length > 1,
                      ),
                    if (drafts.length < 6)
                      OutlinedButton.icon(
                        key: const Key('add_player_button'),
                        onPressed: () => bloc.add(const LobbyPlayerAdded()),
                        icon: const Icon(Icons.person_add_alt_1),
                        label: Text(l10n.addPlayer),
                      ),
                  ],
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: const Key('start_game_button'),
                      onPressed: () => bloc.add(const GameStarted()),
                      icon: const Icon(Icons.play_arrow),
                      label: Text(l10n.startGame),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  LobbyMode _currentMode(List<LobbyPlayerDraft> drafts) {
    if (drafts.length == 1) return LobbyMode.solo;
    if (drafts.any((d) => d.isBot)) return LobbyMode.vsAi;
    return LobbyMode.passAndPlay;
  }
}

class _PlayerDraftCard extends StatelessWidget {
  const _PlayerDraftCard({
    required this.index,
    required this.draft,
    required this.canRemove,
  });

  final int index;
  final LobbyPlayerDraft draft;
  final bool canRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<GameBloc>();
    final isRandomProf =
        draft.professionId == LobbyPlayerDraft.randomProfessionId;
    final selectedProf = isRandomProf
        ? null
        : GameCatalog.professions.firstWhere(
            (p) => p.id == draft.professionId,
            orElse: () => GameCatalog.professions.first,
          );
    final statement = selectedProf?.toInitialStatement();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    key: Key('player_name_$index'),
                    initialValue: draft.name,
                    decoration: InputDecoration(
                      labelText: '${l10n.playerName} ${index + 1}',
                      isDense: true,
                    ),
                    onChanged: (value) => bloc.add(
                      LobbyPlayerUpdated(index: index, name: value),
                    ),
                  ),
                ),
                if (index > 0) ...[
                  const SizedBox(width: 6),
                  FilterChip(
                    key: Key('ai_toggle_$index'),
                    label: Text(l10n.aiBotToggle),
                    avatar: const Icon(Icons.smart_toy_outlined, size: 16),
                    selected: draft.isBot,
                    onSelected: (isBot) => bloc.add(
                      LobbyPlayerUpdated(index: index, isBot: isBot),
                    ),
                  ),
                ],
                if (canRemove)
                  IconButton(
                    tooltip: l10n.removePlayer,
                    onPressed: () => bloc.add(LobbyPlayerRemoved(index)),
                    icon: const Icon(Icons.delete_outline),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(l10n.tokenColor, style: Theme.of(context).textTheme.labelSmall),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                for (final colorVal in GameCatalog.tokenColorValues)
                  GestureDetector(
                    onTap: () => bloc.add(
                      LobbyPlayerUpdated(index: index, colorValue: colorVal),
                    ),
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: Color(colorVal),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: draft.colorValue == colorVal
                              ? Colors.black
                              : Colors.transparent,
                          width: 2.5,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              key: Key('profession_dropdown_$index'),
              initialValue: draft.professionId,
              decoration: InputDecoration(
                labelText: l10n.profession,
                isDense: true,
              ),
              items: [
                DropdownMenuItem<String>(
                  value: LobbyPlayerDraft.randomProfessionId,
                  child: Text(l10n.randomProfession),
                ),
                for (final prof in GameCatalog.professions)
                  DropdownMenuItem<String>(
                    value: prof.id,
                    child: Text(
                      '${resolveL10nKey(l10n, prof.titleKey)} (${formatInr(prof.salary)})',
                    ),
                  ),
              ],
              onChanged: (value) {
                if (value != null) {
                  bloc.add(
                    LobbyPlayerUpdated(index: index, professionId: value),
                  );
                }
              },
            ),
            const SizedBox(height: 6),
            Text(
              isRandomProf
                  ? l10n.randomProfessionHint
                  : '${l10n.initialSavings}: ${formatInr(selectedProf!.initialSavings)} • '
                      '${l10n.totalExpenses}: ${formatInr(statement!.totalExpenses)} • '
                      '${l10n.monthlyCashFlow}: ${formatInr(statement.monthlyCashFlow)} • '
                      '${l10n.perChild}: ${formatInr(selectedProf.perChildExpense)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: draft.dreamId,
              decoration: InputDecoration(
                labelText: l10n.dream,
                isDense: true,
              ),
              items: [
                for (final dream in GameCatalog.dreams)
                  DropdownMenuItem<String>(
                    value: dream.id,
                    child: Text(
                      '${resolveL10nKey(l10n, dream.titleKey)} (${formatInr(dream.cost)})',
                    ),
                  ),
              ],
              onChanged: (value) {
                if (value != null) {
                  bloc.add(LobbyPlayerUpdated(index: index, dreamId: value));
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
