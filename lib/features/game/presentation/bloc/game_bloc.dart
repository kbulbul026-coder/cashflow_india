import 'dart:async';
import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/audio/sound_service.dart';
import '../../data/game_catalog.dart';
import '../../data/repositories/local_game_storage_repository.dart';
import '../../domain/entities/board_space.dart';
import '../../domain/entities/deal_card.dart';
import '../../domain/entities/dream.dart';
import '../../domain/entities/player.dart';
import '../../domain/entities/profession.dart';
import '../../domain/repositories/game_storage_repository.dart';
import '../../domain/services/ai_decision_engine.dart';
import '../../domain/services/dice_roller.dart';
import '../../domain/services/game_calculator.dart';
import 'game_event.dart';
import 'game_state.dart';

class GameBloc extends Bloc<GameEvent, GameState> {
  GameBloc({
    GameState? initialState,
    DiceRoller? diceRoller,
    SoundService? soundService,
    GameStorageRepository? storageRepository,
    int Function(int max)? randomIndexPicker,
    this.aiTurnDelay = const Duration(milliseconds: 800),
  })  : _diceRoller = diceRoller ?? RandomDiceRoller(),
        _soundService = soundService ?? NoopSoundService(),
        _storageRepository = storageRepository ?? InMemoryGameStorageRepository(),
        _randomIndexPicker = randomIndexPicker ?? Random().nextInt,
        super(initialState ?? defaultLobbyState()) {
    on<LobbyPlayerAdded>(_onLobbyPlayerAdded);
    on<LobbyPlayerRemoved>(_onLobbyPlayerRemoved);
    on<LobbyPlayerUpdated>(_onLobbyPlayerUpdated);
    on<LobbyModeSelected>(_onLobbyModeSelected);
    on<LobbySettingsUpdated>(_onLobbySettingsUpdated);
    on<GameSavedCheckRequested>(_onSavedCheckRequested);
    on<GameResumed>(_onGameResumed);
    on<GameAiStepRequested>(_onAiStepRequested);
    on<GameStarted>(_onGameStarted);
    on<GameReturnedToLobby>(_onReturnedToLobby);
    on<GameDiceRolled>(_onDiceRolled);
    on<GameDealTypeSelected>(_onDealTypeSelected);
    on<GameDealReviewStarted>(_onDealReviewStarted);
    on<GameMarketAssetSelected>(_onMarketAssetSelected);
    on<GameBookkeepingVerified>(_onBookkeepingVerified);
    on<GameBookkeepingHintRequested>(_onBookkeepingHintRequested);
    on<GamePendingConfirmed>(_onPendingConfirmed);
    on<GamePendingDeclined>(_onPendingDeclined);
    on<GameLoanRepaid>(_onLoanRepaid);
    on<GameTurnEnded>(_onTurnEnded);
    on<GamePlayerStatementUpdated>(_onPlayerStatementUpdated);
  }

  final DiceRoller _diceRoller;
  final SoundService _soundService;
  final GameStorageRepository _storageRepository;
  final int Function(int max) _randomIndexPicker;
  final Duration aiTurnDelay;
  Timer? _aiTimer;
  int _smallDealIndex = 0;
  int _bigDealIndex = 0;
  int _doodadIndex = 0;
  int _marketIndex = 0;
  int _ftBusinessIndex = 0;
  int _assetCounter = 0;
  int _noticeCounter = 0;

  @override
  void onChange(Change<GameState> change) {
    super.onChange(change);
    _aiTimer?.cancel();
    final next = change.nextState;

    if (next.phase == GamePhase.playing && next.players.isNotEmpty) {
      unawaited(_storageRepository.saveGame(next));
    } else if (next.phase == GamePhase.gameOver) {
      unawaited(_storageRepository.clearGame());
    }

    if (next.phase != GamePhase.playing ||
        next.players.isEmpty ||
        !next.activePlayer.isBot ||
        isClosed) {
      return;
    }
    _aiTimer = Timer(aiTurnDelay, () {
      if (!isClosed) {
        add(const GameAiStepRequested());
      }
    });
  }

  @override
  Future<void> close() {
    _aiTimer?.cancel();
    return super.close();
  }

  void _playSound(SoundEffect effect) {
    unawaited(_soundService.play(effect));
  }

  void _onLobbySettingsUpdated(
    LobbySettingsUpdated event,
    Emitter<GameState> emit,
  ) {
    emit(
      state.copyWith(
        isHardMode202: event.isHardMode202,
        practiceStatementMode: event.practiceStatementMode,
      ),
    );
  }

  Future<void> _onSavedCheckRequested(
    GameSavedCheckRequested event,
    Emitter<GameState> emit,
  ) async {
    final saved = await _storageRepository.loadGame();
    emit(
      state.copyWith(
        hasSavedGame:
            saved != null &&
            saved.phase == GamePhase.playing &&
            saved.players.isNotEmpty,
      ),
    );
  }

  Future<void> _onGameResumed(
    GameResumed event,
    Emitter<GameState> emit,
  ) async {
    final saved = await _storageRepository.loadGame();
    if (saved == null ||
        saved.phase != GamePhase.playing ||
        saved.players.isEmpty) {
      emit(state.copyWith(hasSavedGame: false));
      return;
    }
    emit(saved.copyWith(hasSavedGame: false));
  }

  static GameState defaultLobbyState() {
    return GameState(
      phase: GamePhase.lobby,
      lobbyDrafts: <LobbyPlayerDraft>[
        LobbyPlayerDraft(
          name: 'Aarav',
          colorValue: GameCatalog.tokenColorValues[0],
          professionId: GameCatalog.professions[0].id,
          dreamId: GameCatalog.dreams[0].id,
        ),
        LobbyPlayerDraft(
          name: 'Priya',
          colorValue: GameCatalog.tokenColorValues[1],
          professionId: GameCatalog.professions[1].id,
          dreamId: GameCatalog.dreams[1].id,
        ),
      ],
      players: const <Player>[],
      activePlayerIndex: 0,
      turnNumber: 1,
    );
  }

  Profession _professionById(String id) {
    if (id == LobbyPlayerDraft.randomProfessionId) {
      final index = _randomIndexPicker(GameCatalog.professions.length) %
          GameCatalog.professions.length;
      return GameCatalog.professions[index];
    }
    return GameCatalog.professions.firstWhere(
      (p) => p.id == id,
      orElse: () => GameCatalog.professions.first,
    );
  }

  Dream _dreamById(String id) {
    return GameCatalog.dreams.firstWhere(
      (d) => d.id == id,
      orElse: () => GameCatalog.dreams.first,
    );
  }

  LastNotice _nextNotice(String messageKey, [int? amount]) {
    _noticeCounter++;
    return LastNotice(
      id: _noticeCounter,
      messageKey: messageKey,
      amount: amount,
    );
  }

  List<Player> _replacePlayer(List<Player> players, Player updated) {
    return players
        .map((p) => p.id == updated.id ? updated : p)
        .toList(growable: false);
  }

  void _onLobbyPlayerAdded(LobbyPlayerAdded event, Emitter<GameState> emit) {
    if (state.lobbyDrafts.length >= 6) return;
    final idx = state.lobbyDrafts.length;
    final updatedDrafts = <LobbyPlayerDraft>[
      ...state.lobbyDrafts,
      LobbyPlayerDraft(
        name: 'Player ${idx + 1}',
        colorValue:
            GameCatalog.tokenColorValues[idx % GameCatalog.tokenColorValues.length],
        professionId:
            GameCatalog.professions[idx % GameCatalog.professions.length].id,
        dreamId: GameCatalog.dreams[idx % GameCatalog.dreams.length].id,
      ),
    ];
    emit(state.copyWith(lobbyDrafts: updatedDrafts));
  }

  void _onLobbyPlayerRemoved(
    LobbyPlayerRemoved event,
    Emitter<GameState> emit,
  ) {
    if (state.lobbyDrafts.length <= 1) return;
    if (event.index < 0 || event.index >= state.lobbyDrafts.length) return;
    final updatedDrafts = List<LobbyPlayerDraft>.from(state.lobbyDrafts)
      ..removeAt(event.index);
    emit(state.copyWith(lobbyDrafts: updatedDrafts));
  }

  void _onLobbyPlayerUpdated(
    LobbyPlayerUpdated event,
    Emitter<GameState> emit,
  ) {
    if (event.index < 0 || event.index >= state.lobbyDrafts.length) return;
    final updatedDrafts = List<LobbyPlayerDraft>.from(state.lobbyDrafts);
    final current = updatedDrafts[event.index];
    updatedDrafts[event.index] = current.copyWith(
      name: event.name,
      colorValue: event.colorValue,
      professionId: event.professionId,
      dreamId: event.dreamId,
      isBot: event.isBot,
    );
    emit(state.copyWith(lobbyDrafts: updatedDrafts));
  }

  void _onLobbyModeSelected(
    LobbyModeSelected event,
    Emitter<GameState> emit,
  ) {
    final first = state.lobbyDrafts.first.copyWith(isBot: false);
    switch (event.mode) {
      case LobbyMode.solo:
        emit(state.copyWith(lobbyDrafts: <LobbyPlayerDraft>[first]));
      case LobbyMode.vsAi:
        final bots = state.lobbyDrafts.length > 1
            ? state.lobbyDrafts
                .skip(1)
                .take(3)
                .map((d) => d.copyWith(isBot: true))
                .toList(growable: false)
            : <LobbyPlayerDraft>[
                LobbyPlayerDraft(
                  name: 'Bot 1',
                  colorValue: GameCatalog.tokenColorValues[1],
                  professionId: GameCatalog.professions[1].id,
                  dreamId: GameCatalog.dreams[1].id,
                  isBot: true,
                ),
              ];
        emit(state.copyWith(lobbyDrafts: <LobbyPlayerDraft>[first, ...bots]));
      case LobbyMode.passAndPlay:
        final humans = state.lobbyDrafts
            .map((d) => d.copyWith(isBot: false))
            .toList(growable: true);
        if (humans.length < 2) {
          humans.add(
            LobbyPlayerDraft(
              name: 'Player 2',
              colorValue: GameCatalog.tokenColorValues[1],
              professionId: GameCatalog.professions[1].id,
              dreamId: GameCatalog.dreams[1].id,
            ),
          );
        }
        emit(state.copyWith(lobbyDrafts: humans));
    }
  }

  void _onGameStarted(GameStarted event, Emitter<GameState> emit) {
    if (state.lobbyDrafts.isEmpty || state.lobbyDrafts.length > 6) return;
    final players = <Player>[];
    for (var i = 0; i < state.lobbyDrafts.length; i++) {
      final draft = state.lobbyDrafts[i];
      final profession = _professionById(draft.professionId);
      final dream = _dreamById(draft.dreamId);
      final trimmedName = draft.name.trim();
      players.add(
        Player(
          id: 'p${i + 1}',
          name: trimmedName.isEmpty
              ? (draft.isBot ? 'Bot $i' : 'Player ${i + 1}')
              : trimmedName,
          colorValue: draft.colorValue,
          professionId: profession.id,
          professionTitleKey: profession.titleKey,
          dreamId: dream.id,
          dreamTitleKey: dream.titleKey,
          dreamCost: dream.cost,
          track: TrackType.ratRace,
          boardPosition: 0,
          cashOnHand: profession.initialSavings,
          statement: profession.toInitialStatement(),
          balanceSheet: profession.toInitialBalanceSheet(),
          isBot: draft.isBot,
        ),
      );
    }

    _smallDealIndex = 0;
    _bigDealIndex = 0;
    _doodadIndex = 0;
    _marketIndex = 0;
    _ftBusinessIndex = 0;
    _assetCounter = 0;

    emit(
      GameState(
        phase: GamePhase.playing,
        lobbyDrafts: state.lobbyDrafts,
        players: players,
        activePlayerIndex: 0,
        turnNumber: 1,
        isHardMode202: state.isHardMode202,
        practiceStatementMode: state.practiceStatementMode,
      ),
    );
  }

  void _onReturnedToLobby(GameReturnedToLobby event, Emitter<GameState> emit) {
    _aiTimer?.cancel();
    unawaited(_storageRepository.clearGame());
    emit(
      GameState(
        phase: GamePhase.lobby,
        lobbyDrafts: state.lobbyDrafts,
        players: const <Player>[],
        activePlayerIndex: 0,
        turnNumber: 1,
        isHardMode202: state.isHardMode202,
        practiceStatementMode: state.practiceStatementMode,
        hasSavedGame: false,
      ),
    );
  }

  void _onAiStepRequested(
    GameAiStepRequested event,
    Emitter<GameState> emit,
  ) {
    if (state.phase != GamePhase.playing || !state.activePlayer.isBot) return;
    final player = state.activePlayer;
    final pending = state.pendingAction;

    if (pending == null) {
      if (!state.hasRolledThisTurn && player.downsizedTurnsRemaining == 0) {
        add(GameDiceRolled(diceCount: AiDecisionEngine.chooseDiceCount(player)));
      } else {
        add(const GameTurnEnded());
      }
      return;
    }

    switch (pending) {
      case OpportunityChoicePending():
        add(GameDealTypeSelected(AiDecisionEngine.chooseDealSize(player)));
      case DealCardPending(:final card, :final requiredLoan):
        if (AiDecisionEngine.shouldBuyDeal(
          player: player,
          card: card,
          requiredLoan: requiredLoan,
        )) {
          add(GameDealReviewStarted(takeRequiredLoan: requiredLoan > 0));
        } else {
          add(const GamePendingDeclined());
        }
      case MarketOfferPending(:final card, :final matchingAssets):
        final assetToSell = AiDecisionEngine.chooseAssetToSell(
          player: player,
          card: card,
          matchingAssets: matchingAssets,
        );
        if (assetToSell != null) {
          add(GameMarketAssetSelected(assetToSell));
        } else {
          add(const GamePendingDeclined());
        }
      case BookkeepingPending():
        if (!pending.isVerified) {
          add(
            GameBookkeepingVerified(
              pending.projectedPlayer.statement.monthlyCashFlow,
            ),
          );
        } else {
          add(const GamePendingConfirmed());
        }
      case CharityPending(:final donationAmount):
        if (AiDecisionEngine.shouldDonateCharity(
          player: player,
          donationAmount: donationAmount,
        )) {
          add(const GamePendingConfirmed());
        } else {
          add(const GamePendingDeclined());
        }
      case FastTrackBusinessPending(:final card):
        if (AiDecisionEngine.shouldBuyFastTrackBusiness(
          player: player,
          card: card,
        )) {
          add(const GamePendingConfirmed());
        } else {
          add(const GamePendingDeclined());
        }
      case FastTrackDreamPending(:final dream, :final isOwnDream):
        if (AiDecisionEngine.shouldBuyFastTrackDream(
          player: player,
          dream: dream,
          isOwnDream: isOwnDream,
        )) {
          add(const GamePendingConfirmed());
        } else {
          add(const GamePendingDeclined());
        }
      case DoodadPending():
      case BabyPending():
      case DownsizedPending():
      case FastTrackEscapePending():
      case FastTrackSetbackPending():
        add(const GamePendingConfirmed());
    }
  }

  void _onDiceRolled(GameDiceRolled event, Emitter<GameState> emit) {
    if (state.phase != GamePhase.playing ||
        state.hasRolledThisTurn ||
        state.pendingAction != null) {
      return;
    }

    var player = state.activePlayer;
    if (player.downsizedTurnsRemaining > 0) return;

    final isFastTrack = player.track == TrackType.fastTrack;
    final allowedDiceCount = isFastTrack
        ? 2
        : (player.charityTurnsRemaining > 0 && event.diceCount == 2 ? 2 : 1);

    final diceValues = List<int>.generate(
      allowedDiceCount,
      (_) => _diceRoller.rollDie(),
      growable: false,
    );
    final steps = diceValues.fold(0, (sum, die) => sum + die);
    final oldPos = player.boardPosition;

    if (!isFastTrack) {
      final newPos = (oldPos + steps) % BoardLayouts.ratRaceLength;
      final paychecksPassed = GameCalculator.countSpacesCrossed(
        oldPosition: oldPos,
        steps: steps,
        trackLength: BoardLayouts.ratRaceLength,
        targetIndices: BoardLayouts.ratRacePaycheckIndices,
      );
      final cashGain = paychecksPassed * player.statement.monthlyCashFlow;
      final nextCharityTurns = player.charityTurnsRemaining > 0
          ? player.charityTurnsRemaining - 1
          : 0;

      player = player.copyWith(
        boardPosition: newPos,
        cashOnHand: player.cashOnHand + cashGain,
        charityTurnsRemaining: nextCharityTurns,
      );

      final landedSpace = BoardLayouts.ratRaceSpaces[newPos];
      PendingAction? pending;
      LastNotice? notice;
      if (paychecksPassed > 0) {
        notice = _nextNotice('paycheckCollected', cashGain);
      }

      switch (landedSpace) {
        case RatRaceSpaceType.opportunity:
          pending = const OpportunityChoicePending();
        case RatRaceSpaceType.paycheck:
          notice = _nextNotice('paycheckCollected', cashGain);
        case RatRaceSpaceType.doodad:
          final card =
              GameCatalog.doodads[_doodadIndex % GameCatalog.doodads.length];
          _doodadIndex++;
          pending = DoodadPending(
            card,
            requiredLoan: GameCalculator.requiredLoanForShortfall(
              player.cashOnHand,
              card.cost,
            ),
          );
        case RatRaceSpaceType.market:
          final card = GameCatalog
              .marketCards[_marketIndex % GameCatalog.marketCards.length];
          _marketIndex++;
          final matching = player.balanceSheet.assets
              .where((a) => a.category == card.targetCategory)
              .toList(growable: false);
          pending = MarketOfferPending(card: card, matchingAssets: matching);
        case RatRaceSpaceType.charity:
          pending = CharityPending(player.statement.charityCost);
        case RatRaceSpaceType.baby:
          pending = BabyPending(
            reachedMax:
                player.statement.childCount >= GameCalculator.maxChildren,
          );
        case RatRaceSpaceType.downsized:
          pending = DownsizedPending(player.statement.totalExpenses);
      }

      _playSound(
        paychecksPassed > 0 ? SoundEffect.payday : SoundEffect.diceRoll,
      );
      emit(
        state.copyWith(
          players: _replacePlayer(state.players, player),
          hasRolledThisTurn: true,
          lastDiceValues: diceValues,
          pendingAction: pending,
          lastNotice: notice,
          moveSequence: state.moveSequence + 1,
          lastMovedPlayerId: player.id,
          lastMoveFromPosition: oldPos,
          lastMoveSteps: steps,
        ),
      );
      return;
    }

    // Fast Track roll (always 2 dice)
    final newPos = (oldPos + steps) % BoardLayouts.fastTrackLength;
    final cashFlowDaysCrossed = GameCalculator.countSpacesCrossed(
      oldPosition: oldPos,
      steps: steps,
      trackLength: BoardLayouts.fastTrackLength,
      targetIndices: BoardLayouts.fastTrackCashFlowDayIndices,
    );
    final ftCashGain = cashFlowDaysCrossed * player.fastTrackTotalMonthlyIncome;
    player = player.copyWith(
      boardPosition: newPos,
      cashOnHand: player.cashOnHand + ftCashGain,
    );

    final space = BoardLayouts.fastTrackSpaces[newPos];
    PendingAction? pending;
    LastNotice? notice;
    if (cashFlowDaysCrossed > 0) {
      notice = _nextNotice('cashFlowDayCollected', ftCashGain);
    }

    switch (space.type) {
      case FastTrackSpaceType.cashFlowDay:
        notice = _nextNotice('cashFlowDayCollected', ftCashGain);
      case FastTrackSpaceType.business:
        final card = GameCatalog.fastTrackBusinesses[
            _ftBusinessIndex % GameCatalog.fastTrackBusinesses.length];
        _ftBusinessIndex++;
        pending = FastTrackBusinessPending(card);
      case FastTrackSpaceType.dream:
        final dream = _dreamById(space.dreamId ?? '');
        pending = FastTrackDreamPending(
          dream: dream,
          isOwnDream: dream.id == player.dreamId,
        );
      case FastTrackSpaceType.taxAudit:
      case FastTrackSpaceType.lawsuit:
        pending = FastTrackSetbackPending(
          type: space.type,
          amountLost: player.cashOnHand ~/ 2,
        );
      case FastTrackSpaceType.divorce:
        pending = FastTrackSetbackPending(
          type: space.type,
          amountLost: player.cashOnHand,
        );
    }

    _playSound(
      cashFlowDaysCrossed > 0 ? SoundEffect.payday : SoundEffect.diceRoll,
    );
    emit(
      state.copyWith(
        players: _replacePlayer(state.players, player),
        hasRolledThisTurn: true,
        lastDiceValues: diceValues,
        pendingAction: pending,
        lastNotice: notice,
        moveSequence: state.moveSequence + 1,
        lastMovedPlayerId: player.id,
        lastMoveFromPosition: oldPos,
        lastMoveSteps: steps,
      ),
    );
  }

  void _onDealTypeSelected(
    GameDealTypeSelected event,
    Emitter<GameState> emit,
  ) {
    if (state.pendingAction is! OpportunityChoicePending) return;
    final DealCard card;
    if (event.size == DealSize.small) {
      card = GameCatalog
          .smallDeals[_smallDealIndex % GameCatalog.smallDeals.length];
      _smallDealIndex++;
    } else {
      card = GameCatalog.bigDeals[_bigDealIndex % GameCatalog.bigDeals.length];
      _bigDealIndex++;
    }

    final requiredLoan = GameCalculator.requiredLoanForShortfall(
      state.activePlayer.cashOnHand,
      card.downPayment,
    );
    emit(
      state.copyWith(
        pendingAction: DealCardPending(card: card, requiredLoan: requiredLoan),
      ),
    );
  }

  void _onDealReviewStarted(
    GameDealReviewStarted event,
    Emitter<GameState> emit,
  ) {
    final pending = state.pendingAction;
    if (pending is! DealCardPending) return;
    final player = state.activePlayer;
    if (pending.requiredLoan > 0 && !event.takeRequiredLoan) return;

    final loanAmount = event.takeRequiredLoan ? pending.requiredLoan : 0;
    _assetCounter++;
    final projected = GameCalculator.purchaseDeal(
      player: player,
      card: pending.card,
      assetInstanceId: 'asset_$_assetCounter',
      loanAmount: loanAmount,
    );
    if (!state.practiceStatementMode) {
      _playSound(SoundEffect.buyAsset);
      _emitWithEscapeOrClear(emit, projected);
      return;
    }
    emit(
      state.copyWith(
        pendingAction: BookkeepingPending(
          beforePlayer: player,
          projectedPlayer: projected,
          dealCard: pending.card,
          loanAmount: loanAmount,
        ),
      ),
    );
  }

  void _onMarketAssetSelected(
    GameMarketAssetSelected event,
    Emitter<GameState> emit,
  ) {
    final pending = state.pendingAction;
    if (pending is! MarketOfferPending) return;
    final player = state.activePlayer;
    final projected = GameCalculator.sellAssetOnMarket(
      player: player,
      asset: event.asset,
      card: pending.card,
    );
    if (!state.practiceStatementMode) {
      _playSound(SoundEffect.buyAsset);
      _emitWithEscapeOrClear(emit, projected);
      return;
    }
    emit(
      state.copyWith(
        pendingAction: BookkeepingPending(
          beforePlayer: player,
          projectedPlayer: projected,
          marketCard: pending.card,
          soldAsset: event.asset,
        ),
      ),
    );
  }

  void _onBookkeepingVerified(
    GameBookkeepingVerified event,
    Emitter<GameState> emit,
  ) {
    final pending = state.pendingAction;
    if (pending is! BookkeepingPending) return;
    final isCorrect = GameCalculator.verifyBookkeepingCashFlow(
      projectedPlayer: pending.projectedPlayer,
      enteredMonthlyCashFlow: event.enteredMonthlyCashFlow,
    );
    emit(
      state.copyWith(
        pendingAction: pending.copyWith(
          isVerified: isCorrect,
          showError: !isCorrect,
        ),
      ),
    );
  }

  void _onBookkeepingHintRequested(
    GameBookkeepingHintRequested event,
    Emitter<GameState> emit,
  ) {
    final pending = state.pendingAction;
    if (pending is! BookkeepingPending) return;
    emit(state.copyWith(pendingAction: pending.copyWith(showHint: true)));
  }

  void _onPendingConfirmed(
    GamePendingConfirmed event,
    Emitter<GameState> emit,
  ) {
    final pending = state.pendingAction;
    if (pending == null) return;
    var player = state.activePlayer;

    switch (pending) {
      case BookkeepingPending():
        if (!pending.isVerified) return;
        player = pending.projectedPlayer;
        _playSound(
          pending.doodadCard != null ? SoundEffect.doodad : SoundEffect.buyAsset,
        );
        _emitWithEscapeOrClear(emit, player);

      case DoodadPending():
        final projected =
            GameCalculator.payMandatoryExpense(player, pending.card.cost);
        if (state.practiceStatementMode && !player.isBot) {
          emit(
            state.copyWith(
              pendingAction: BookkeepingPending(
                beforePlayer: player,
                projectedPlayer: projected,
                doodadCard: pending.card,
                loanAmount: pending.requiredLoan,
              ),
            ),
          );
          return;
        }
        _playSound(SoundEffect.doodad);
        emit(
          state.copyWith(
            players: _replacePlayer(state.players, projected),
            pendingAction: null,
          ),
        );

      case CharityPending():
        player = GameCalculator.donateCharity(player);
        emit(
          state.copyWith(
            players: _replacePlayer(state.players, player),
            pendingAction: null,
          ),
        );

      case BabyPending():
        player = GameCalculator.addBaby(player);
        _emitWithEscapeOrClear(emit, player);

      case DownsizedPending():
        player = GameCalculator.applyDownsized(player);
        _playSound(SoundEffect.doodad);
        emit(
          state.copyWith(
            players: _replacePlayer(state.players, player),
            pendingAction: null,
          ),
        );

      case FastTrackEscapePending():
        emit(state.copyWith(pendingAction: null));

      case FastTrackBusinessPending():
        if (player.cashOnHand < pending.card.cost) return;
        player = GameCalculator.buyFastTrackBusiness(player, pending.card);
        if (GameCalculator.hasPlayerWon(
          player,
          isHardMode202: state.isHardMode202,
        )) {
          _playSound(SoundEffect.victory);
          emit(
            state.copyWith(
              players: _replacePlayer(state.players, player),
              pendingAction: null,
              phase: GamePhase.gameOver,
              winnerId: player.id,
              winReason: state.isHardMode202
                  ? WinReason.hardModeComplete
                  : WinReason.cashFlowTarget,
            ),
          );
          return;
        }
        _playSound(SoundEffect.buyAsset);
        emit(
          state.copyWith(
            players: _replacePlayer(state.players, player),
            pendingAction: null,
          ),
        );

      case FastTrackDreamPending():
        final canBuyThisDream =
            (pending.isOwnDream || state.isHardMode202) &&
            player.cashOnHand >= pending.dream.cost &&
            !player.boughtDreamIds.contains(pending.dream.id);
        if (canBuyThisDream) {
          player = GameCalculator.buyFastTrackDream(
            player: player,
            dreamId: pending.dream.id,
            dreamCost: pending.dream.cost,
          );
          if (GameCalculator.hasPlayerWon(
            player,
            isHardMode202: state.isHardMode202,
          )) {
            _playSound(SoundEffect.victory);
            emit(
              state.copyWith(
                players: _replacePlayer(state.players, player),
                pendingAction: null,
                phase: GamePhase.gameOver,
                winnerId: player.id,
                winReason: state.isHardMode202
                    ? WinReason.hardModeComplete
                    : WinReason.dreamPurchased,
              ),
            );
            return;
          }
          _playSound(SoundEffect.buyAsset);
          emit(
            state.copyWith(
              players: _replacePlayer(state.players, player),
              pendingAction: null,
            ),
          );
          return;
        }
        emit(state.copyWith(pendingAction: null));

      case FastTrackSetbackPending():
        player = GameCalculator.applyFastTrackSetback(player, pending.type);
        _playSound(SoundEffect.doodad);
        emit(
          state.copyWith(
            players: _replacePlayer(state.players, player),
            pendingAction: null,
          ),
        );

      case OpportunityChoicePending():
      case DealCardPending():
      case MarketOfferPending():
        return;
    }
  }

  void _emitWithEscapeOrClear(Emitter<GameState> emit, Player updatedPlayer) {
    if (updatedPlayer.track == TrackType.ratRace &&
        updatedPlayer.statement.canEscapeRatRace) {
      final escaped = GameCalculator.transitionToFastTrack(updatedPlayer);
      _playSound(SoundEffect.victory);
      emit(
        state.copyWith(
          players: _replacePlayer(state.players, escaped),
          pendingAction: FastTrackEscapePending(
            playerId: escaped.id,
            startingIncome: escaped.fastTrackCashFlowDay,
          ),
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        players: _replacePlayer(state.players, updatedPlayer),
        pendingAction: null,
      ),
    );
  }

  void _onPendingDeclined(
    GamePendingDeclined event,
    Emitter<GameState> emit,
  ) {
    final pending = state.pendingAction;
    if (pending == null) return;
    if (pending is DoodadPending ||
        (pending is BookkeepingPending && pending.doodadCard != null) ||
        pending is BabyPending ||
        pending is DownsizedPending ||
        pending is FastTrackSetbackPending ||
        pending is FastTrackEscapePending) {
      return;
    }
    emit(state.copyWith(pendingAction: null));
  }

  void _onLoanRepaid(GameLoanRepaid event, Emitter<GameState> emit) {
    if (state.phase != GamePhase.playing || state.pendingAction != null) return;
    final updated = GameCalculator.repayBankLoan(
      state.activePlayer,
      event.amount,
    );
    if (updated == state.activePlayer) return;
    _emitWithEscapeOrClear(emit, updated);
  }

  void _onTurnEnded(GameTurnEnded event, Emitter<GameState> emit) {
    if (state.phase != GamePhase.playing ||
        state.players.isEmpty ||
        state.pendingAction != null) {
      return;
    }

    var players = state.players;
    final current = state.activePlayer;
    if (!state.hasRolledThisTurn && current.downsizedTurnsRemaining > 0) {
      players = _replacePlayer(
        players,
        current.copyWith(
          downsizedTurnsRemaining: current.downsizedTurnsRemaining - 1,
        ),
      );
    }

    final nextIndex = (state.activePlayerIndex + 1) % players.length;
    final nextTurn = nextIndex == 0 ? state.turnNumber + 1 : state.turnNumber;

    emit(
      state.copyWith(
        players: players,
        activePlayerIndex: nextIndex,
        turnNumber: nextTurn,
        hasRolledThisTurn: false,
        lastDiceValues: const <int>[],
        pendingAction: null,
        lastNotice: null,
      ),
    );
  }

  void _onPlayerStatementUpdated(
    GamePlayerStatementUpdated event,
    Emitter<GameState> emit,
  ) {
    final target = state.players.where((p) => p.id == event.playerId).firstOrNull;
    if (target == null) return;
    final updatedStatement = target.statement.copyWith(
      passiveIncome: event.passiveIncome,
      totalExpensesOverride: event.totalExpensesOverride,
    );
    var updated = target.copyWith(statement: updatedStatement);
    if (updated.statement.canEscapeRatRace) {
      updated = GameCalculator.transitionToFastTrack(updated);
    }
    emit(state.copyWith(players: _replacePlayer(state.players, updated)));
  }
}
