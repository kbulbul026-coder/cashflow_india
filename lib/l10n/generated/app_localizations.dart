import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Cashflow India'**
  String get appTitle;

  /// No description provided for @switchLanguage.
  ///
  /// In en, this message translates to:
  /// **'हिंदी'**
  String get switchLanguage;

  /// No description provided for @currentTurn.
  ///
  /// In en, this message translates to:
  /// **'Current Turn'**
  String get currentTurn;

  /// No description provided for @nextTurn.
  ///
  /// In en, this message translates to:
  /// **'End Turn'**
  String get nextTurn;

  /// No description provided for @ratRace.
  ///
  /// In en, this message translates to:
  /// **'Rat Race'**
  String get ratRace;

  /// No description provided for @fastTrack.
  ///
  /// In en, this message translates to:
  /// **'Fast Track'**
  String get fastTrack;

  /// No description provided for @incomeStatement.
  ///
  /// In en, this message translates to:
  /// **'Income Statement'**
  String get incomeStatement;

  /// No description provided for @balanceSheet.
  ///
  /// In en, this message translates to:
  /// **'Balance Sheet'**
  String get balanceSheet;

  /// No description provided for @salary.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get salary;

  /// No description provided for @passiveIncome.
  ///
  /// In en, this message translates to:
  /// **'Passive Income'**
  String get passiveIncome;

  /// No description provided for @totalIncome.
  ///
  /// In en, this message translates to:
  /// **'Total Income'**
  String get totalIncome;

  /// No description provided for @totalExpenses.
  ///
  /// In en, this message translates to:
  /// **'Total Expenses'**
  String get totalExpenses;

  /// No description provided for @monthlyCashFlow.
  ///
  /// In en, this message translates to:
  /// **'Monthly Cash Flow'**
  String get monthlyCashFlow;

  /// No description provided for @cashOnHand.
  ///
  /// In en, this message translates to:
  /// **'Cash on Hand'**
  String get cashOnHand;

  /// No description provided for @assets.
  ///
  /// In en, this message translates to:
  /// **'Assets'**
  String get assets;

  /// No description provided for @liabilities.
  ///
  /// In en, this message translates to:
  /// **'Liabilities'**
  String get liabilities;

  /// No description provided for @netWorth.
  ///
  /// In en, this message translates to:
  /// **'Net Worth'**
  String get netWorth;

  /// No description provided for @escapeReady.
  ///
  /// In en, this message translates to:
  /// **'Ready for Fast Track (100x Passive Income)'**
  String get escapeReady;

  /// No description provided for @currencyCode.
  ///
  /// In en, this message translates to:
  /// **'INR'**
  String get currencyCode;

  /// No description provided for @lobbyTitle.
  ///
  /// In en, this message translates to:
  /// **'Pass & Play Lobby'**
  String get lobbyTitle;

  /// No description provided for @lobbySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Configure 1 to 6 players in Indian Rupees (₹)'**
  String get lobbySubtitle;

  /// No description provided for @addPlayer.
  ///
  /// In en, this message translates to:
  /// **'Add Player'**
  String get addPlayer;

  /// No description provided for @removePlayer.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removePlayer;

  /// No description provided for @startGame.
  ///
  /// In en, this message translates to:
  /// **'Start Game'**
  String get startGame;

  /// No description provided for @playerName.
  ///
  /// In en, this message translates to:
  /// **'Player Name'**
  String get playerName;

  /// No description provided for @playerDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Player'**
  String get playerDefaultName;

  /// No description provided for @tokenColor.
  ///
  /// In en, this message translates to:
  /// **'Token Color'**
  String get tokenColor;

  /// No description provided for @profession.
  ///
  /// In en, this message translates to:
  /// **'Profession'**
  String get profession;

  /// No description provided for @dream.
  ///
  /// In en, this message translates to:
  /// **'Fast Track Dream'**
  String get dream;

  /// No description provided for @initialSavings.
  ///
  /// In en, this message translates to:
  /// **'Initial Savings'**
  String get initialSavings;

  /// No description provided for @perChild.
  ///
  /// In en, this message translates to:
  /// **'Per Child'**
  String get perChild;

  /// No description provided for @children.
  ///
  /// In en, this message translates to:
  /// **'Children'**
  String get children;

  /// No description provided for @taxes.
  ///
  /// In en, this message translates to:
  /// **'Taxes'**
  String get taxes;

  /// No description provided for @homeLoanEmi.
  ///
  /// In en, this message translates to:
  /// **'Home Loan EMI'**
  String get homeLoanEmi;

  /// No description provided for @carLoanEmi.
  ///
  /// In en, this message translates to:
  /// **'Car Loan EMI'**
  String get carLoanEmi;

  /// No description provided for @educationLoanEmi.
  ///
  /// In en, this message translates to:
  /// **'Education Loan EMI'**
  String get educationLoanEmi;

  /// No description provided for @creditCardEmi.
  ///
  /// In en, this message translates to:
  /// **'Credit Card EMI'**
  String get creditCardEmi;

  /// No description provided for @otherExpenses.
  ///
  /// In en, this message translates to:
  /// **'Other Expenses'**
  String get otherExpenses;

  /// No description provided for @childExpenses.
  ///
  /// In en, this message translates to:
  /// **'Child Expenses'**
  String get childExpenses;

  /// No description provided for @bankLoanPayment.
  ///
  /// In en, this message translates to:
  /// **'Bank Loan Interest (10%/mo)'**
  String get bankLoanPayment;

  /// No description provided for @bankLoan.
  ///
  /// In en, this message translates to:
  /// **'Bank Loan'**
  String get bankLoan;

  /// No description provided for @repayLoan.
  ///
  /// In en, this message translates to:
  /// **'Repay ₹10,000 Loan'**
  String get repayLoan;

  /// No description provided for @liabilityHomeLoan.
  ///
  /// In en, this message translates to:
  /// **'Home Loan'**
  String get liabilityHomeLoan;

  /// No description provided for @liabilityCarLoan.
  ///
  /// In en, this message translates to:
  /// **'Car Loan'**
  String get liabilityCarLoan;

  /// No description provided for @liabilityEducationLoan.
  ///
  /// In en, this message translates to:
  /// **'Education Loan'**
  String get liabilityEducationLoan;

  /// No description provided for @liabilityCreditCard.
  ///
  /// In en, this message translates to:
  /// **'Credit Card Debt'**
  String get liabilityCreditCard;

  /// No description provided for @liabilityBankLoan.
  ///
  /// In en, this message translates to:
  /// **'Bank Loan (10%/mo)'**
  String get liabilityBankLoan;

  /// No description provided for @rollOneDie.
  ///
  /// In en, this message translates to:
  /// **'Roll 1 Die'**
  String get rollOneDie;

  /// No description provided for @rollTwoDice.
  ///
  /// In en, this message translates to:
  /// **'Roll 2 Dice'**
  String get rollTwoDice;

  /// No description provided for @diceRolled.
  ///
  /// In en, this message translates to:
  /// **'Rolled'**
  String get diceRolled;

  /// No description provided for @viewStatement.
  ///
  /// In en, this message translates to:
  /// **'Statement'**
  String get viewStatement;

  /// No description provided for @charityActive.
  ///
  /// In en, this message translates to:
  /// **'2 dice active'**
  String get charityActive;

  /// No description provided for @turnsLeft.
  ///
  /// In en, this message translates to:
  /// **'turns left'**
  String get turnsLeft;

  /// No description provided for @downsizedSkip.
  ///
  /// In en, this message translates to:
  /// **'Downsized — skipping turn'**
  String get downsizedSkip;

  /// No description provided for @spaceOpportunity.
  ///
  /// In en, this message translates to:
  /// **'Opportunity'**
  String get spaceOpportunity;

  /// No description provided for @spacePaycheck.
  ///
  /// In en, this message translates to:
  /// **'Paycheck'**
  String get spacePaycheck;

  /// No description provided for @spaceDoodad.
  ///
  /// In en, this message translates to:
  /// **'Doodad'**
  String get spaceDoodad;

  /// No description provided for @spaceMarket.
  ///
  /// In en, this message translates to:
  /// **'The Market'**
  String get spaceMarket;

  /// No description provided for @spaceCharity.
  ///
  /// In en, this message translates to:
  /// **'Charity'**
  String get spaceCharity;

  /// No description provided for @spaceBaby.
  ///
  /// In en, this message translates to:
  /// **'Baby'**
  String get spaceBaby;

  /// No description provided for @spaceDownsized.
  ///
  /// In en, this message translates to:
  /// **'Downsized'**
  String get spaceDownsized;

  /// No description provided for @spaceCashFlowDay.
  ///
  /// In en, this message translates to:
  /// **'CASHFLOW Day'**
  String get spaceCashFlowDay;

  /// No description provided for @spaceBusiness.
  ///
  /// In en, this message translates to:
  /// **'Business Investment'**
  String get spaceBusiness;

  /// No description provided for @spaceDream.
  ///
  /// In en, this message translates to:
  /// **'Dream'**
  String get spaceDream;

  /// No description provided for @spaceTaxAudit.
  ///
  /// In en, this message translates to:
  /// **'Tax Audit'**
  String get spaceTaxAudit;

  /// No description provided for @spaceLawsuit.
  ///
  /// In en, this message translates to:
  /// **'Lawsuit'**
  String get spaceLawsuit;

  /// No description provided for @spaceDivorce.
  ///
  /// In en, this message translates to:
  /// **'Divorce'**
  String get spaceDivorce;

  /// No description provided for @chooseDealType.
  ///
  /// In en, this message translates to:
  /// **'Choose Deal Type'**
  String get chooseDealType;

  /// No description provided for @smallDeal.
  ///
  /// In en, this message translates to:
  /// **'Small Deal'**
  String get smallDeal;

  /// No description provided for @bigDeal.
  ///
  /// In en, this message translates to:
  /// **'Big Deal'**
  String get bigDeal;

  /// No description provided for @costLabel.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get costLabel;

  /// No description provided for @downPaymentLabel.
  ///
  /// In en, this message translates to:
  /// **'Down Payment'**
  String get downPaymentLabel;

  /// No description provided for @mortgageLabel.
  ///
  /// In en, this message translates to:
  /// **'Loan / Mortgage'**
  String get mortgageLabel;

  /// No description provided for @cashFlowLabel.
  ///
  /// In en, this message translates to:
  /// **'Cash Flow / mo'**
  String get cashFlowLabel;

  /// No description provided for @offerPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Offer Price'**
  String get offerPriceLabel;

  /// No description provided for @proceedToBookkeeping.
  ///
  /// In en, this message translates to:
  /// **'Review & Buy'**
  String get proceedToBookkeeping;

  /// No description provided for @takeLoanAndReview.
  ///
  /// In en, this message translates to:
  /// **'Take Bank Loan & Review'**
  String get takeLoanAndReview;

  /// No description provided for @passDeal.
  ///
  /// In en, this message translates to:
  /// **'Pass'**
  String get passDeal;

  /// No description provided for @payNow.
  ///
  /// In en, this message translates to:
  /// **'Pay Now'**
  String get payNow;

  /// No description provided for @donateCharity.
  ///
  /// In en, this message translates to:
  /// **'Donate 10%'**
  String get donateCharity;

  /// No description provided for @declineCharity.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get declineCharity;

  /// No description provided for @charityPrompt.
  ///
  /// In en, this message translates to:
  /// **'Donate 10% of Total Income to roll 1 or 2 dice for your next 3 turns.'**
  String get charityPrompt;

  /// No description provided for @babyMessage.
  ///
  /// In en, this message translates to:
  /// **'Congratulations! A new baby increases your monthly expenses.'**
  String get babyMessage;

  /// No description provided for @babyMaxMessage.
  ///
  /// In en, this message translates to:
  /// **'Maximum 3 children reached — no extra expense added.'**
  String get babyMaxMessage;

  /// No description provided for @downsizedMessage.
  ///
  /// In en, this message translates to:
  /// **'Downsized! Pay Total Expenses and skip your next 2 turns.'**
  String get downsizedMessage;

  /// No description provided for @paycheckCollected.
  ///
  /// In en, this message translates to:
  /// **'Paycheck collected!'**
  String get paycheckCollected;

  /// No description provided for @cashFlowDayCollected.
  ///
  /// In en, this message translates to:
  /// **'CASHFLOW Day collected!'**
  String get cashFlowDayCollected;

  /// No description provided for @sellAsset.
  ///
  /// In en, this message translates to:
  /// **'Sell Asset'**
  String get sellAsset;

  /// No description provided for @noMatchingAssets.
  ///
  /// In en, this message translates to:
  /// **'No matching assets owned for this market offer.'**
  String get noMatchingAssets;

  /// No description provided for @bookkeepingTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify Your Statement'**
  String get bookkeepingTitle;

  /// No description provided for @bookkeepingPrompt.
  ///
  /// In en, this message translates to:
  /// **'Enter your new Monthly Cash Flow (₹) to confirm this deal.'**
  String get bookkeepingPrompt;

  /// No description provided for @currentLabel.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get currentLabel;

  /// No description provided for @projectedLabel.
  ///
  /// In en, this message translates to:
  /// **'Projected'**
  String get projectedLabel;

  /// No description provided for @newMonthlyCashFlowInput.
  ///
  /// In en, this message translates to:
  /// **'New Monthly Cash Flow (₹)'**
  String get newMonthlyCashFlowInput;

  /// No description provided for @verifyButton.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verifyButton;

  /// No description provided for @confirmDeal.
  ///
  /// In en, this message translates to:
  /// **'Confirm Deal'**
  String get confirmDeal;

  /// No description provided for @showHint.
  ///
  /// In en, this message translates to:
  /// **'Show Hint'**
  String get showHint;

  /// No description provided for @bookkeepingCorrect.
  ///
  /// In en, this message translates to:
  /// **'Verified! Your statement balances accurately.'**
  String get bookkeepingCorrect;

  /// No description provided for @bookkeepingIncorrect.
  ///
  /// In en, this message translates to:
  /// **'That doesn\'t match the projected Monthly Cash Flow. Check income minus expenses.'**
  String get bookkeepingIncorrect;

  /// No description provided for @hintLabel.
  ///
  /// In en, this message translates to:
  /// **'Expected'**
  String get hintLabel;

  /// No description provided for @escapedTitle.
  ///
  /// In en, this message translates to:
  /// **'You Escaped the Rat Race!'**
  String get escapedTitle;

  /// No description provided for @escapedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your Passive Income exceeded Total Expenses! Starting Fast Track with 100x CASHFLOW Day income and cash.'**
  String get escapedMessage;

  /// No description provided for @enterFastTrack.
  ///
  /// In en, this message translates to:
  /// **'Enter Fast Track'**
  String get enterFastTrack;

  /// No description provided for @fastTrackIncome.
  ///
  /// In en, this message translates to:
  /// **'CASHFLOW Day Income'**
  String get fastTrackIncome;

  /// No description provided for @addedCashFlow.
  ///
  /// In en, this message translates to:
  /// **'Added Cash Flow'**
  String get addedCashFlow;

  /// No description provided for @winGoalProgress.
  ///
  /// In en, this message translates to:
  /// **'Goal: +₹50,00,000/mo or Buy Dream'**
  String get winGoalProgress;

  /// No description provided for @buyBusiness.
  ///
  /// In en, this message translates to:
  /// **'Buy Business'**
  String get buyBusiness;

  /// No description provided for @notEnoughCash.
  ///
  /// In en, this message translates to:
  /// **'Not enough cash on hand.'**
  String get notEnoughCash;

  /// No description provided for @buyDream.
  ///
  /// In en, this message translates to:
  /// **'Buy Your Dream!'**
  String get buyDream;

  /// No description provided for @otherPlayerDream.
  ///
  /// In en, this message translates to:
  /// **'Another player\'s dream space.'**
  String get otherPlayerDream;

  /// No description provided for @taxAuditMsg.
  ///
  /// In en, this message translates to:
  /// **'Tax Audit! You lose 50% of your cash on hand.'**
  String get taxAuditMsg;

  /// No description provided for @lawsuitMsg.
  ///
  /// In en, this message translates to:
  /// **'Lawsuit! You lose 50% of your cash on hand.'**
  String get lawsuitMsg;

  /// No description provided for @divorceMsg.
  ///
  /// In en, this message translates to:
  /// **'Divorce! You lose 100% of your cash on hand.'**
  String get divorceMsg;

  /// No description provided for @continueBtn.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueBtn;

  /// No description provided for @winnerTitle.
  ///
  /// In en, this message translates to:
  /// **'Winner!'**
  String get winnerTitle;

  /// No description provided for @wonByDream.
  ///
  /// In en, this message translates to:
  /// **'Won by buying their Fast Track Dream!'**
  String get wonByDream;

  /// No description provided for @wonByCashFlow.
  ///
  /// In en, this message translates to:
  /// **'Won by adding ₹50,00,000+ monthly Fast Track cash flow!'**
  String get wonByCashFlow;

  /// No description provided for @playAgain.
  ///
  /// In en, this message translates to:
  /// **'Play Again'**
  String get playAgain;

  /// No description provided for @turnLabel.
  ///
  /// In en, this message translates to:
  /// **'Turn'**
  String get turnLabel;

  /// No description provided for @backToLobby.
  ///
  /// In en, this message translates to:
  /// **'Lobby'**
  String get backToLobby;

  /// No description provided for @profSoftwareEngineer.
  ///
  /// In en, this message translates to:
  /// **'Software Engineer'**
  String get profSoftwareEngineer;

  /// No description provided for @profDoctor.
  ///
  /// In en, this message translates to:
  /// **'Doctor'**
  String get profDoctor;

  /// No description provided for @profCA.
  ///
  /// In en, this message translates to:
  /// **'Chartered Accountant'**
  String get profCA;

  /// No description provided for @profTeacher.
  ///
  /// In en, this message translates to:
  /// **'School Teacher'**
  String get profTeacher;

  /// No description provided for @profBankManager.
  ///
  /// In en, this message translates to:
  /// **'Bank Manager'**
  String get profBankManager;

  /// No description provided for @profCivilEngineer.
  ///
  /// In en, this message translates to:
  /// **'Civil Engineer'**
  String get profCivilEngineer;

  /// No description provided for @dreamGoaVillaTitle.
  ///
  /// In en, this message translates to:
  /// **'Goa Beach Villa'**
  String get dreamGoaVillaTitle;

  /// No description provided for @dreamGoaVillaDesc.
  ///
  /// In en, this message translates to:
  /// **'Private sea-facing villa in South Goa.'**
  String get dreamGoaVillaDesc;

  /// No description provided for @dreamHimalayanResortTitle.
  ///
  /// In en, this message translates to:
  /// **'Himalayan Eco-Resort'**
  String get dreamHimalayanResortTitle;

  /// No description provided for @dreamHimalayanResortDesc.
  ///
  /// In en, this message translates to:
  /// **'Boutique mountain retreat in Uttarakhand.'**
  String get dreamHimalayanResortDesc;

  /// No description provided for @dreamStartupIncubatorTitle.
  ///
  /// In en, this message translates to:
  /// **'Startup Incubator Fund'**
  String get dreamStartupIncubatorTitle;

  /// No description provided for @dreamStartupIncubatorDesc.
  ///
  /// In en, this message translates to:
  /// **'Seed fund backing Indian founders.'**
  String get dreamStartupIncubatorDesc;

  /// No description provided for @dreamCricketAcademyTitle.
  ///
  /// In en, this message translates to:
  /// **'Cricket Academy'**
  String get dreamCricketAcademyTitle;

  /// No description provided for @dreamCricketAcademyDesc.
  ///
  /// In en, this message translates to:
  /// **'World-class youth cricket training center.'**
  String get dreamCricketAcademyDesc;

  /// No description provided for @dreamWorldYachtTitle.
  ///
  /// In en, this message translates to:
  /// **'Luxury Yacht & World Tour'**
  String get dreamWorldYachtTitle;

  /// No description provided for @dreamWorldYachtDesc.
  ///
  /// In en, this message translates to:
  /// **'Sail the globe on your own yacht.'**
  String get dreamWorldYachtDesc;

  /// No description provided for @dreamEducationFoundationTitle.
  ///
  /// In en, this message translates to:
  /// **'Rural Education Foundation'**
  String get dreamEducationFoundationTitle;

  /// No description provided for @dreamEducationFoundationDesc.
  ///
  /// In en, this message translates to:
  /// **'Free STEM schools across rural India.'**
  String get dreamEducationFoundationDesc;

  /// No description provided for @sdNiftySipTitle.
  ///
  /// In en, this message translates to:
  /// **'Nifty 50 Index Units'**
  String get sdNiftySipTitle;

  /// No description provided for @sdNiftySipDesc.
  ///
  /// In en, this message translates to:
  /// **'Dividend-paying blue-chip index fund basket (100 units).'**
  String get sdNiftySipDesc;

  /// No description provided for @sdItStockTitle.
  ///
  /// In en, this message translates to:
  /// **'Bengaluru IT Stock'**
  String get sdItStockTitle;

  /// No description provided for @sdItStockDesc.
  ///
  /// In en, this message translates to:
  /// **'High-growth mid-cap tech equity (200 shares).'**
  String get sdItStockDesc;

  /// No description provided for @sdGoldEtfTitle.
  ///
  /// In en, this message translates to:
  /// **'Sovereign Gold Bonds'**
  String get sdGoldEtfTitle;

  /// No description provided for @sdGoldEtfDesc.
  ///
  /// In en, this message translates to:
  /// **'50 units of gold-linked bonds. Great hedge for market spikes.'**
  String get sdGoldEtfDesc;

  /// No description provided for @sd1BhkPuneTitle.
  ///
  /// In en, this message translates to:
  /// **'1BHK Rental Flat (Pune)'**
  String get sd1BhkPuneTitle;

  /// No description provided for @sd1BhkPuneDesc.
  ///
  /// In en, this message translates to:
  /// **'IT park rental apartment with steady tenant demand.'**
  String get sd1BhkPuneDesc;

  /// No description provided for @sdCloudKitchenTitle.
  ///
  /// In en, this message translates to:
  /// **'Cloud Kitchen Stake'**
  String get sdCloudKitchenTitle;

  /// No description provided for @sdCloudKitchenDesc.
  ///
  /// In en, this message translates to:
  /// **'Minority stake in a profitable delivery kitchen.'**
  String get sdCloudKitchenDesc;

  /// No description provided for @sd2BhkJaipurTitle.
  ///
  /// In en, this message translates to:
  /// **'2BHK Rental Flat (Jaipur)'**
  String get sd2BhkJaipurTitle;

  /// No description provided for @sd2BhkJaipurDesc.
  ///
  /// In en, this message translates to:
  /// **'Family apartment near metro corridor.'**
  String get sd2BhkJaipurDesc;

  /// No description provided for @sdEvFleetTitle.
  ///
  /// In en, this message translates to:
  /// **'EV Scooter Rental Fleet'**
  String get sdEvFleetTitle;

  /// No description provided for @sdEvFleetDesc.
  ///
  /// In en, this message translates to:
  /// **'Leased e-scooters for gig delivery riders.'**
  String get sdEvFleetDesc;

  /// No description provided for @bdCommercialShopTitle.
  ///
  /// In en, this message translates to:
  /// **'High-Street Commercial Shop'**
  String get bdCommercialShopTitle;

  /// No description provided for @bdCommercialShopDesc.
  ///
  /// In en, this message translates to:
  /// **'Retail corner unit leased to a pharmacy chain.'**
  String get bdCommercialShopDesc;

  /// No description provided for @bdApartment8Title.
  ///
  /// In en, this message translates to:
  /// **'8-Unit Apartment Block'**
  String get bdApartment8Title;

  /// No description provided for @bdApartment8Desc.
  ///
  /// In en, this message translates to:
  /// **'Residential building with strong rental yield.'**
  String get bdApartment8Desc;

  /// No description provided for @bdChaiFranchiseTitle.
  ///
  /// In en, this message translates to:
  /// **'Chai Cafe Franchise'**
  String get bdChaiFranchiseTitle;

  /// No description provided for @bdChaiFranchiseDesc.
  ///
  /// In en, this message translates to:
  /// **'Turnkey outlet in a busy corporate park.'**
  String get bdChaiFranchiseDesc;

  /// No description provided for @bdIndustrialPlotTitle.
  ///
  /// In en, this message translates to:
  /// **'Industrial Warehouse Plot'**
  String get bdIndustrialPlotTitle;

  /// No description provided for @bdIndustrialPlotDesc.
  ///
  /// In en, this message translates to:
  /// **'Leased to a regional e-commerce hub.'**
  String get bdIndustrialPlotDesc;

  /// No description provided for @bdSolarFarmTitle.
  ///
  /// In en, this message translates to:
  /// **'Rooftop Solar Co-op'**
  String get bdSolarFarmTitle;

  /// No description provided for @bdSolarFarmDesc.
  ///
  /// In en, this message translates to:
  /// **'Commercial solar PPAs generating recurring income.'**
  String get bdSolarFarmDesc;

  /// No description provided for @ddPhoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Flagship Smartphone Upgrade'**
  String get ddPhoneTitle;

  /// No description provided for @ddPhoneDesc.
  ///
  /// In en, this message translates to:
  /// **'Impulse gadget upgrade on weekend sale.'**
  String get ddPhoneDesc;

  /// No description provided for @ddWeddingTitle.
  ///
  /// In en, this message translates to:
  /// **'Destination Wedding Gift'**
  String get ddWeddingTitle;

  /// No description provided for @ddWeddingDesc.
  ///
  /// In en, this message translates to:
  /// **'Travel, outfits, and shagun for a cousin\'s wedding.'**
  String get ddWeddingDesc;

  /// No description provided for @ddWatchTitle.
  ///
  /// In en, this message translates to:
  /// **'Luxury Watch'**
  String get ddWatchTitle;

  /// No description provided for @ddWatchDesc.
  ///
  /// In en, this message translates to:
  /// **'Celebratory impulse purchase at the mall.'**
  String get ddWatchDesc;

  /// No description provided for @ddVacationTitle.
  ///
  /// In en, this message translates to:
  /// **'International Holiday'**
  String get ddVacationTitle;

  /// No description provided for @ddVacationDesc.
  ///
  /// In en, this message translates to:
  /// **'Unplanned long-weekend trip abroad.'**
  String get ddVacationDesc;

  /// No description provided for @ddTvTitle.
  ///
  /// In en, this message translates to:
  /// **'65\" OLED Home Theater'**
  String get ddTvTitle;

  /// No description provided for @ddTvDesc.
  ///
  /// In en, this message translates to:
  /// **'Upgrade right before the cricket finals.'**
  String get ddTvDesc;

  /// No description provided for @mkFlatBuyerTitle.
  ///
  /// In en, this message translates to:
  /// **'NRI Flat Buyer'**
  String get mkFlatBuyerTitle;

  /// No description provided for @mkFlatBuyerDesc.
  ///
  /// In en, this message translates to:
  /// **'Buyer offering ₹28,00,000 for any rental flat.'**
  String get mkFlatBuyerDesc;

  /// No description provided for @mkGoldSurgeTitle.
  ///
  /// In en, this message translates to:
  /// **'Diwali Gold Surge'**
  String get mkGoldSurgeTitle;

  /// No description provided for @mkGoldSurgeDesc.
  ///
  /// In en, this message translates to:
  /// **'Jewellers buying gold units at ₹1,400 per unit.'**
  String get mkGoldSurgeDesc;

  /// No description provided for @mkItRallyTitle.
  ///
  /// In en, this message translates to:
  /// **'IT Sector Rally'**
  String get mkItRallyTitle;

  /// No description provided for @mkItRallyDesc.
  ///
  /// In en, this message translates to:
  /// **'Institutional buyer bidding ₹350 per IT share.'**
  String get mkItRallyDesc;

  /// No description provided for @mkBizBuyoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Angel Business Buyout'**
  String get mkBizBuyoutTitle;

  /// No description provided for @mkBizBuyoutDesc.
  ///
  /// In en, this message translates to:
  /// **'Strategic investor offering ₹9,50,000 for a business stake.'**
  String get mkBizBuyoutDesc;

  /// No description provided for @mkLandHighwayTitle.
  ///
  /// In en, this message translates to:
  /// **'Expressway Land Acquisition'**
  String get mkLandHighwayTitle;

  /// No description provided for @mkLandHighwayDesc.
  ///
  /// In en, this message translates to:
  /// **'Developer offering ₹52,00,000 for industrial land.'**
  String get mkLandHighwayDesc;

  /// No description provided for @ftLogisticsHubTitle.
  ///
  /// In en, this message translates to:
  /// **'Pan-India Logistics Hub'**
  String get ftLogisticsHubTitle;

  /// No description provided for @ftLogisticsHubDesc.
  ///
  /// In en, this message translates to:
  /// **'Automated warehousing network across metro corridors.'**
  String get ftLogisticsHubDesc;

  /// No description provided for @ftHospitalChainTitle.
  ///
  /// In en, this message translates to:
  /// **'Multi-Specialty Clinic Chain'**
  String get ftHospitalChainTitle;

  /// No description provided for @ftHospitalChainDesc.
  ///
  /// In en, this message translates to:
  /// **'Regional diagnostic and care centers.'**
  String get ftHospitalChainDesc;

  /// No description provided for @ftEvChargingTitle.
  ///
  /// In en, this message translates to:
  /// **'Highway EV Charging Grid'**
  String get ftEvChargingTitle;

  /// No description provided for @ftEvChargingDesc.
  ///
  /// In en, this message translates to:
  /// **'Fast-charging stations along national expressways.'**
  String get ftEvChargingDesc;

  /// No description provided for @ftBoutiqueHotelsTitle.
  ///
  /// In en, this message translates to:
  /// **'Heritage Boutique Hotels'**
  String get ftBoutiqueHotelsTitle;

  /// No description provided for @ftBoutiqueHotelsDesc.
  ///
  /// In en, this message translates to:
  /// **'Restored palace stays in Rajasthan & Kerala.'**
  String get ftBoutiqueHotelsDesc;

  /// No description provided for @ftFintechStakeTitle.
  ///
  /// In en, this message translates to:
  /// **'UPI Fintech Series B'**
  String get ftFintechStakeTitle;

  /// No description provided for @ftFintechStakeDesc.
  ///
  /// In en, this message translates to:
  /// **'Merchant payments platform scaling nationwide.'**
  String get ftFintechStakeDesc;

  /// No description provided for @ftSolarParkTitle.
  ///
  /// In en, this message translates to:
  /// **'Gujarat Solar Park'**
  String get ftSolarParkTitle;

  /// No description provided for @ftSolarParkDesc.
  ///
  /// In en, this message translates to:
  /// **'Utility-scale renewable power generation asset.'**
  String get ftSolarParkDesc;

  /// No description provided for @loanTakenNotice.
  ///
  /// In en, this message translates to:
  /// **'Bank loan taken'**
  String get loanTakenNotice;

  /// No description provided for @playersStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Players & Turn Order'**
  String get playersStatusTitle;

  /// No description provided for @currentTurnBadge.
  ///
  /// In en, this message translates to:
  /// **'Current Turn'**
  String get currentTurnBadge;

  /// No description provided for @newGame.
  ///
  /// In en, this message translates to:
  /// **'New Game'**
  String get newGame;

  /// No description provided for @newGameConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Start New Game?'**
  String get newGameConfirmTitle;

  /// No description provided for @newGameConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Start a new game? Current progress will be lost.'**
  String get newGameConfirmMessage;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @soloMode.
  ///
  /// In en, this message translates to:
  /// **'1 Player (Solo)'**
  String get soloMode;

  /// No description provided for @multiplayerMode.
  ///
  /// In en, this message translates to:
  /// **'Pass & Play (2–6)'**
  String get multiplayerMode;

  /// No description provided for @vsAiMode.
  ///
  /// In en, this message translates to:
  /// **'vs AI'**
  String get vsAiMode;

  /// No description provided for @aiBadge.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get aiBadge;

  /// No description provided for @aiBotToggle.
  ///
  /// In en, this message translates to:
  /// **'AI Bot'**
  String get aiBotToggle;

  /// No description provided for @aiThinking.
  ///
  /// In en, this message translates to:
  /// **'AI Bot is playing...'**
  String get aiThinking;

  /// No description provided for @soundOn.
  ///
  /// In en, this message translates to:
  /// **'Sound On'**
  String get soundOn;

  /// No description provided for @soundOff.
  ///
  /// In en, this message translates to:
  /// **'Sound Muted'**
  String get soundOff;

  /// No description provided for @sdRanchi2BhkTitle.
  ///
  /// In en, this message translates to:
  /// **'Ranchi 2BHK Rental Flat'**
  String get sdRanchi2BhkTitle;

  /// No description provided for @sdRanchi2BhkDesc.
  ///
  /// In en, this message translates to:
  /// **'Morabadi area family flat with steady monthly rent.'**
  String get sdRanchi2BhkDesc;

  /// No description provided for @sdTataSteelTitle.
  ///
  /// In en, this message translates to:
  /// **'Tata Steel Equity Shares'**
  String get sdTataSteelTitle;

  /// No description provided for @sdTataSteelDesc.
  ///
  /// In en, this message translates to:
  /// **'120 shares of India\'s iconic Jamshedpur steel maker.'**
  String get sdTataSteelDesc;

  /// No description provided for @sdCoalIndiaTitle.
  ///
  /// In en, this message translates to:
  /// **'Coal India Dividend Shares'**
  String get sdCoalIndiaTitle;

  /// No description provided for @sdCoalIndiaDesc.
  ///
  /// In en, this message translates to:
  /// **'55 high-dividend PSU shares backed by strong cash flows.'**
  String get sdCoalIndiaDesc;

  /// No description provided for @sdHazaribaghCoachingTitle.
  ///
  /// In en, this message translates to:
  /// **'Hazaribagh Coaching Center'**
  String get sdHazaribaghCoachingTitle;

  /// No description provided for @sdHazaribaghCoachingDesc.
  ///
  /// In en, this message translates to:
  /// **'Minority stake in a thriving competitive exam institute.'**
  String get sdHazaribaghCoachingDesc;

  /// No description provided for @bdJamshedpurAutoTitle.
  ///
  /// In en, this message translates to:
  /// **'Jamshedpur Auto-Parts Workshop'**
  String get bdJamshedpurAutoTitle;

  /// No description provided for @bdJamshedpurAutoDesc.
  ///
  /// In en, this message translates to:
  /// **'Ancillary machining unit supplying commercial EV & truck OEMs.'**
  String get bdJamshedpurAutoDesc;

  /// No description provided for @bdDhanbadGodownTitle.
  ///
  /// In en, this message translates to:
  /// **'Dhanbad Commercial Godown'**
  String get bdDhanbadGodownTitle;

  /// No description provided for @bdDhanbadGodownDesc.
  ///
  /// In en, this message translates to:
  /// **'Highway logistics warehouse leased to FMCG distributors.'**
  String get bdDhanbadGodownDesc;

  /// No description provided for @bdBokaroDairySolarTitle.
  ///
  /// In en, this message translates to:
  /// **'Bokaro Solar & Dairy Farm'**
  String get bdBokaroDairySolarTitle;

  /// No description provided for @bdBokaroDairySolarDesc.
  ///
  /// In en, this message translates to:
  /// **'Solar-powered dairy co-op selling milk across the steel city.'**
  String get bdBokaroDairySolarDesc;

  /// No description provided for @bdDeogharGuestHouseTitle.
  ///
  /// In en, this message translates to:
  /// **'Deoghar Pilgrim Guest House'**
  String get bdDeogharGuestHouseTitle;

  /// No description provided for @bdDeogharGuestHouseDesc.
  ///
  /// In en, this message translates to:
  /// **'Year-round hospitality income near Baidyanath Dham.'**
  String get bdDeogharGuestHouseDesc;

  /// No description provided for @ddRanchiTripTitle.
  ///
  /// In en, this message translates to:
  /// **'Ranchi Weekend Trip'**
  String get ddRanchiTripTitle;

  /// No description provided for @ddRanchiTripDesc.
  ///
  /// In en, this message translates to:
  /// **'Road trip to Hundru & Jonha Falls with resort stay.'**
  String get ddRanchiTripDesc;

  /// No description provided for @ddDurgaPujaTitle.
  ///
  /// In en, this message translates to:
  /// **'Durga Puja Family Shopping'**
  String get ddDurgaPujaTitle;

  /// No description provided for @ddDurgaPujaDesc.
  ///
  /// In en, this message translates to:
  /// **'Festive outfits, pandal hopping, and gifts for relatives.'**
  String get ddDurgaPujaDesc;

  /// No description provided for @ddJamshedpurPartyTitle.
  ///
  /// In en, this message translates to:
  /// **'Jubilee Park Celebration'**
  String get ddJamshedpurPartyTitle;

  /// No description provided for @ddJamshedpurPartyDesc.
  ///
  /// In en, this message translates to:
  /// **'Big family dinner and festive outing in Jamshedpur.'**
  String get ddJamshedpurPartyDesc;

  /// No description provided for @mkJharkhandBoomTitle.
  ///
  /// In en, this message translates to:
  /// **'Jharkhand Property Boom'**
  String get mkJharkhandBoomTitle;

  /// No description provided for @mkJharkhandBoomDesc.
  ///
  /// In en, this message translates to:
  /// **'Out-of-state buyers offering ₹34,00,000 for Ranchi/Jamshedpur flats.'**
  String get mkJharkhandBoomDesc;

  /// No description provided for @mkMetalRallyTitle.
  ///
  /// In en, this message translates to:
  /// **'Metal Sector Rally'**
  String get mkMetalRallyTitle;

  /// No description provided for @mkMetalRallyDesc.
  ///
  /// In en, this message translates to:
  /// **'Institutions bidding ₹480 per share for steel & equity holdings.'**
  String get mkMetalRallyDesc;

  /// No description provided for @mkIndustrialBuyoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Industrial Hub Buyout'**
  String get mkIndustrialBuyoutTitle;

  /// No description provided for @mkIndustrialBuyoutDesc.
  ///
  /// In en, this message translates to:
  /// **'Strategic group offering ₹12,00,000 for any business stake.'**
  String get mkIndustrialBuyoutDesc;

  /// No description provided for @profJanitor.
  ///
  /// In en, this message translates to:
  /// **'Janitor'**
  String get profJanitor;

  /// No description provided for @profSecretary.
  ///
  /// In en, this message translates to:
  /// **'Secretary'**
  String get profSecretary;

  /// No description provided for @profTruckDriver.
  ///
  /// In en, this message translates to:
  /// **'Truck Driver'**
  String get profTruckDriver;

  /// No description provided for @randomProfession.
  ///
  /// In en, this message translates to:
  /// **'Random Profession'**
  String get randomProfession;

  /// No description provided for @randomProfessionHint.
  ///
  /// In en, this message translates to:
  /// **'A profession will be assigned randomly when the game starts.'**
  String get randomProfessionHint;

  /// No description provided for @tabGame.
  ///
  /// In en, this message translates to:
  /// **'Game'**
  String get tabGame;

  /// No description provided for @tabDailyTracker.
  ///
  /// In en, this message translates to:
  /// **'Daily Tracker'**
  String get tabDailyTracker;

  /// No description provided for @resumeSavedGame.
  ///
  /// In en, this message translates to:
  /// **'Resume Saved Game'**
  String get resumeSavedGame;

  /// No description provided for @hardMode202Title.
  ///
  /// In en, this message translates to:
  /// **'CASHFLOW 202 (Hard Mode)'**
  String get hardMode202Title;

  /// No description provided for @hardMode202Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Win requires +₹50,00,000/mo Fast Track cash flow AND your Dream (or 2 other Dreams).'**
  String get hardMode202Subtitle;

  /// No description provided for @practiceModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Active Statement Practice Mode'**
  String get practiceModeTitle;

  /// No description provided for @practiceModeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your new Monthly Cash Flow after buying deals, selling assets, or paying Doodads.'**
  String get practiceModeSubtitle;

  /// No description provided for @wonByHardMode.
  ///
  /// In en, this message translates to:
  /// **'Completed CASHFLOW 202! Hit +₹50,00,000/mo AND achieved your Dream goal!'**
  String get wonByHardMode;

  /// No description provided for @dailyTrackerTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Finance Tracker'**
  String get dailyTrackerTitle;

  /// No description provided for @trackerAddShort.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get trackerAddShort;

  /// No description provided for @trackerAddTransaction.
  ///
  /// In en, this message translates to:
  /// **'Add Transaction'**
  String get trackerAddTransaction;

  /// No description provided for @trackerEditTransaction.
  ///
  /// In en, this message translates to:
  /// **'Edit Transaction'**
  String get trackerEditTransaction;

  /// No description provided for @trackerTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get trackerTitleLabel;

  /// No description provided for @trackerAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount (₹)'**
  String get trackerAmountLabel;

  /// No description provided for @trackerCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get trackerCategoryLabel;

  /// No description provided for @trackerDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get trackerDateLabel;

  /// No description provided for @trackerNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get trackerNotesLabel;

  /// No description provided for @trackerSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get trackerSave;

  /// No description provided for @trackerDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get trackerDelete;

  /// No description provided for @trackerDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Transaction?'**
  String get trackerDeleteTitle;

  /// No description provided for @trackerDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'This transaction will be removed permanently.'**
  String get trackerDeleteMessage;

  /// No description provided for @trackerRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a title.'**
  String get trackerRequiredError;

  /// No description provided for @trackerAmountError.
  ///
  /// In en, this message translates to:
  /// **'Enter a positive rupee amount.'**
  String get trackerAmountError;

  /// No description provided for @trackerEarnedIncome.
  ///
  /// In en, this message translates to:
  /// **'Earned Income'**
  String get trackerEarnedIncome;

  /// No description provided for @trackerPassiveIncome.
  ///
  /// In en, this message translates to:
  /// **'Passive Income'**
  String get trackerPassiveIncome;

  /// No description provided for @trackerExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get trackerExpenses;

  /// No description provided for @trackerAssetPurchase.
  ///
  /// In en, this message translates to:
  /// **'Asset Purchase'**
  String get trackerAssetPurchase;

  /// No description provided for @trackerCurrentBalance.
  ///
  /// In en, this message translates to:
  /// **'Current Balance'**
  String get trackerCurrentBalance;

  /// No description provided for @trackerChartTitle.
  ///
  /// In en, this message translates to:
  /// **'Cash Flow Breakdown'**
  String get trackerChartTitle;

  /// No description provided for @trackerPieChart.
  ///
  /// In en, this message translates to:
  /// **'Pie'**
  String get trackerPieChart;

  /// No description provided for @trackerBarChart.
  ///
  /// In en, this message translates to:
  /// **'Bar'**
  String get trackerBarChart;

  /// No description provided for @trackerNoChartData.
  ///
  /// In en, this message translates to:
  /// **'Add transactions to visualize your finances.'**
  String get trackerNoChartData;

  /// No description provided for @trackerSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search title or notes...'**
  String get trackerSearchHint;

  /// No description provided for @trackerAllCategories.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get trackerAllCategories;

  /// No description provided for @trackerFilterDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get trackerFilterDate;

  /// No description provided for @trackerFilterMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get trackerFilterMonth;

  /// No description provided for @trackerClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get trackerClearFilters;

  /// No description provided for @trackerEmptyList.
  ///
  /// In en, this message translates to:
  /// **'No transactions found.'**
  String get trackerEmptyList;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
