import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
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
    Locale('es'),
  ];

  /// Home page title
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @genericError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get genericError;

  /// No description provided for @errorNetworkGeneric.
  ///
  /// In en, this message translates to:
  /// **'Connection error. Check your internet connection.'**
  String get errorNetworkGeneric;

  /// No description provided for @errorTimeoutGeneric.
  ///
  /// In en, this message translates to:
  /// **'The request timed out. Please try again.'**
  String get errorTimeoutGeneric;

  /// No description provided for @errorPermissionGeneric.
  ///
  /// In en, this message translates to:
  /// **'Permission denied.'**
  String get errorPermissionGeneric;

  /// No description provided for @errorLocationGeneric.
  ///
  /// In en, this message translates to:
  /// **'Location service is unavailable.'**
  String get errorLocationGeneric;

  /// No description provided for @errorAuthenticationGeneric.
  ///
  /// In en, this message translates to:
  /// **'There was an authentication problem.'**
  String get errorAuthenticationGeneric;

  /// No description provided for @errorEmailAlreadyInUse.
  ///
  /// In en, this message translates to:
  /// **'Email is already in use.'**
  String get errorEmailAlreadyInUse;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Invalid credentials.'**
  String get errorInvalidCredentials;

  /// No description provided for @errorWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'The password is too weak.'**
  String get errorWeakPassword;

  /// No description provided for @errorUserNotFound.
  ///
  /// In en, this message translates to:
  /// **'User not found.'**
  String get errorUserNotFound;

  /// No description provided for @errorWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Incorrect password.'**
  String get errorWrongPassword;

  /// No description provided for @errorDomainNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Only accounts @multitecua.com can access.'**
  String get errorDomainNotAllowed;

  /// No description provided for @errorNetworkBadCertificate.
  ///
  /// In en, this message translates to:
  /// **'Secure connection failed (SSL certificate error).'**
  String get errorNetworkBadCertificate;

  /// No description provided for @errorHttp400BadRequest.
  ///
  /// In en, this message translates to:
  /// **'Bad request.'**
  String get errorHttp400BadRequest;

  /// No description provided for @errorHttp401Unauthorized.
  ///
  /// In en, this message translates to:
  /// **'Unauthorized.'**
  String get errorHttp401Unauthorized;

  /// No description provided for @errorHttp403Forbidden.
  ///
  /// In en, this message translates to:
  /// **'Forbidden.'**
  String get errorHttp403Forbidden;

  /// No description provided for @errorHttp404NotFound.
  ///
  /// In en, this message translates to:
  /// **'Resource not found.'**
  String get errorHttp404NotFound;

  /// No description provided for @errorHttp409Conflict.
  ///
  /// In en, this message translates to:
  /// **'Conflict while processing the request.'**
  String get errorHttp409Conflict;

  /// No description provided for @errorHttp429TooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Please try again later.'**
  String get errorHttp429TooManyRequests;

  /// No description provided for @errorHttp5xxServer.
  ///
  /// In en, this message translates to:
  /// **'Server error. Please try again later.'**
  String get errorHttp5xxServer;

  /// No description provided for @joinedSchedulesNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t fetch your events due to a connection error'**
  String get joinedSchedulesNetworkError;

  /// No description provided for @joinedSchedulesTimeoutError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t fetch your events because it took too long'**
  String get joinedSchedulesTimeoutError;

  /// No description provided for @signInNetworkError.
  ///
  /// In en, this message translates to:
  /// **'No connection. Check your network and try again.'**
  String get signInNetworkError;

  /// No description provided for @signInTimeoutError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign in because it took too long'**
  String get signInTimeoutError;

  /// Details section title
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// Date label
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// Time label
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// Location label
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// Attendees label
  ///
  /// In en, this message translates to:
  /// **'Attendees'**
  String get attendees;

  /// Join event button text
  ///
  /// In en, this message translates to:
  /// **'Join Event'**
  String get joinEvent;

  /// Leave event button text
  ///
  /// In en, this message translates to:
  /// **'Leave Event'**
  String get leaveEvent;

  /// Join activity button text
  ///
  /// In en, this message translates to:
  /// **'Join Activity'**
  String get joinActivity;

  /// Leave activity button text
  ///
  /// In en, this message translates to:
  /// **'Leave Activity'**
  String get leaveActivity;

  /// No description provided for @welcomeUser.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}!'**
  String welcomeUser(Object name);

  /// Home section title for upcoming events and activities
  ///
  /// In en, this message translates to:
  /// **'Upcoming events and activities'**
  String get homeUpcomingSectionTitle;

  /// Home section title for quick actions
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get homeQuickActionsSectionTitle;

  /// AppBar title in joined schedules screen
  ///
  /// In en, this message translates to:
  /// **'My activities and events'**
  String get joinedSchedulesTitle;

  /// No description provided for @joinedSchedulesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t joined any event or activity'**
  String get joinedSchedulesEmptyTitle;

  /// No description provided for @joinedSchedulesEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Explore available events and activities to join'**
  String get joinedSchedulesEmptySubtitle;

  /// No description provided for @listErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Load error'**
  String get listErrorTitle;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @scheduleEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No upcoming events'**
  String get scheduleEmptyTitle;

  /// No description provided for @scheduleEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Come back later to see new events and activities'**
  String get scheduleEmptySubtitle;

  /// No description provided for @scheduleLoadError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load events'**
  String get scheduleLoadError;

  /// No description provided for @seeMore.
  ///
  /// In en, this message translates to:
  /// **'See more'**
  String get seeMore;

  /// Lowercase 'events' label
  ///
  /// In en, this message translates to:
  /// **'events'**
  String get events;

  /// No description provided for @developerSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Developer'**
  String get developerSectionTitle;

  /// No description provided for @developerClearDbTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear database'**
  String get developerClearDbTitle;

  /// No description provided for @developerClearDbSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Delete local data'**
  String get developerClearDbSubtitle;

  /// No description provided for @signInWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to Multitec'**
  String get signInWelcomeTitle;

  /// No description provided for @signInWelcomeDescription.
  ///
  /// In en, this message translates to:
  /// **'Your fee, your Claude accounts, the agenda and the association services, on your phone.'**
  String get signInWelcomeDescription;

  /// No description provided for @domainRestrictionNotice.
  ///
  /// In en, this message translates to:
  /// **'Only with your @multitecua.com account. Personal Gmail accounts do not work.'**
  String get domainRestrictionNotice;

  /// No description provided for @signInWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get signInWithGoogle;

  /// No description provided for @signInHelpContent.
  ///
  /// In en, this message translates to:
  /// **'Sign in with the association Google account, the one ending in @multitecua.com. You have it since you paid the fee.\n\nIf you do not remember it or it does not work, write to direccion@multitecua.com.'**
  String get signInHelpContent;

  /// No description provided for @understood.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get understood;

  /// No description provided for @needHelpQuestion.
  ///
  /// In en, this message translates to:
  /// **'Need help?'**
  String get needHelpQuestion;

  /// No description provided for @signInDomainError.
  ///
  /// In en, this message translates to:
  /// **'That is not a Multitec account. Try again and pick your @multitecua.com account.'**
  String get signInDomainError;

  /// No description provided for @signInEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Multitec UA association'**
  String get signInEyebrow;

  /// No description provided for @reportSentSuccess.
  ///
  /// In en, this message translates to:
  /// **'Report sent successfully'**
  String get reportSentSuccess;

  /// No description provided for @sending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get sending;

  /// No description provided for @sendReport.
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get sendReport;

  /// No description provided for @noItemsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No items available'**
  String get noItemsAvailable;

  /// No description provided for @eventDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Event Details'**
  String get eventDetailsTitle;

  /// No description provided for @activityDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Activity Details'**
  String get activityDetailsTitle;

  /// No description provided for @eventInfoSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Event Information'**
  String get eventInfoSectionTitle;

  /// No description provided for @participationSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Participation'**
  String get participationSectionTitle;

  /// No description provided for @registeredPeople.
  ///
  /// In en, this message translates to:
  /// **'Registered people'**
  String get registeredPeople;

  /// Tab title for events in Schedule screen
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get scheduleTabEvents;

  /// Tab title for activities in Schedule screen
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get scheduleTabActivities;

  /// No description provided for @quickActionsEventsTitle.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get quickActionsEventsTitle;

  /// No description provided for @quickActionsEventsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'See events'**
  String get quickActionsEventsSubtitle;

  /// No description provided for @quickActionsActivitiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get quickActionsActivitiesTitle;

  /// No description provided for @quickActionsActivitiesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'See activities'**
  String get quickActionsActivitiesSubtitle;

  /// No description provided for @quickActionsSavedTitle.
  ///
  /// In en, this message translates to:
  /// **'My saved'**
  String get quickActionsSavedTitle;

  /// No description provided for @quickActionsSavedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Saved events and activities'**
  String get quickActionsSavedSubtitle;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signOutDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOutDialogTitle;

  /// No description provided for @signOutDialogContent.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to sign out?'**
  String get signOutDialogContent;

  /// No description provided for @signOutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOutConfirm;

  /// No description provided for @privacyPolicyPrefix.
  ///
  /// In en, this message translates to:
  /// **'By continuing you accept the '**
  String get privacyPolicyPrefix;

  /// No description provided for @privacyPolicyLinkText.
  ///
  /// In en, this message translates to:
  /// **'privacy policy'**
  String get privacyPolicyLinkText;

  /// No description provided for @privacyPolicySuffix.
  ///
  /// In en, this message translates to:
  /// **'.'**
  String get privacyPolicySuffix;

  /// No description provided for @loadMoreError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load more items'**
  String get loadMoreError;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @themeSystemTitle.
  ///
  /// In en, this message translates to:
  /// **'System theme'**
  String get themeSystemTitle;

  /// No description provided for @themeSystemSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Follow device settings'**
  String get themeSystemSubtitle;

  /// No description provided for @themeLightTitle.
  ///
  /// In en, this message translates to:
  /// **'Light theme'**
  String get themeLightTitle;

  /// No description provided for @helpAndFeedbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Help & Feedback'**
  String get helpAndFeedbackTitle;

  /// No description provided for @reportBugTitle.
  ///
  /// In en, this message translates to:
  /// **'Report a bug or suggest an idea'**
  String get reportBugTitle;

  /// No description provided for @reportBugSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Write to the Multitec UA board'**
  String get reportBugSubtitle;

  /// No description provided for @reportBugEmailSubject.
  ///
  /// In en, this message translates to:
  /// **'Multitec UA app: bug or idea'**
  String get reportBugEmailSubject;

  /// No description provided for @reportBugEmailBody.
  ///
  /// In en, this message translates to:
  /// **'Hi,\n\nWhat happened, or your idea:\n\n\nIf it is a bug, steps to see it:\n1.\n2.\n\nWhat you expected to happen:\n\n\nDevice and browser or system:\n\n\nThanks.'**
  String get reportBugEmailBody;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsPreferencesTitle.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get settingsPreferencesTitle;

  /// No description provided for @settingsHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get settingsHelpTitle;

  /// No description provided for @settingsAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccountTitle;

  /// No description provided for @helpAndFeedbackSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Get help and send feedback'**
  String get helpAndFeedbackSubtitle;

  /// No description provided for @profileMySchedulesSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'My activities and events'**
  String get profileMySchedulesSectionTitle;

  /// No description provided for @profileMySchedulesTitle.
  ///
  /// In en, this message translates to:
  /// **'My activities and events'**
  String get profileMySchedulesTitle;

  /// No description provided for @profileMySchedulesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View saved'**
  String get profileMySchedulesSubtitle;

  /// No description provided for @profileSettingsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get profileSettingsSectionTitle;

  /// No description provided for @profileSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get profileSettingsTitle;

  /// No description provided for @profileSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Theme, language and more'**
  String get profileSettingsSubtitle;

  /// No description provided for @languageSpanish.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get languageSpanish;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @subTabTitle.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get subTabTitle;

  /// No description provided for @subTitleMembership.
  ///
  /// In en, this message translates to:
  /// **'Member fee'**
  String get subTitleMembership;

  /// No description provided for @subTitleClaude.
  ///
  /// In en, this message translates to:
  /// **'Claude Team'**
  String get subTitleClaude;

  /// No description provided for @subStateActive.
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get subStateActive;

  /// No description provided for @subStateExpiring.
  ///
  /// In en, this message translates to:
  /// **'Expires soon'**
  String get subStateExpiring;

  /// No description provided for @subStateExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get subStateExpired;

  /// No description provided for @subStatePending.
  ///
  /// In en, this message translates to:
  /// **'Pending approval'**
  String get subStatePending;

  /// No description provided for @subStateNoAutoRenew.
  ///
  /// In en, this message translates to:
  /// **'No automatic renewal'**
  String get subStateNoAutoRenew;

  /// No description provided for @subStateNotMember.
  ///
  /// In en, this message translates to:
  /// **'Not a member'**
  String get subStateNotMember;

  /// No description provided for @subActiveSentence.
  ///
  /// In en, this message translates to:
  /// **'Your fee is paid until {date}.'**
  String subActiveSentence(String date);

  /// No description provided for @subExpiringSentence.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Your fee expires today. Renew now and you lose no days.} =1{You have 1 day left. Renew now and you lose no days.} other{You have {days} days left. Renew now and you lose no days.}}'**
  String subExpiringSentence(int days);

  /// No description provided for @subExpiredSentence.
  ///
  /// In en, this message translates to:
  /// **'Your fee expired on {date}. Renew it to use the services again.'**
  String subExpiredSentence(String date);

  /// No description provided for @subPendingSentence.
  ///
  /// In en, this message translates to:
  /// **'Paid. The board approves your membership within 48 hours.'**
  String get subPendingSentence;

  /// No description provided for @subNoAutoRenewSentence.
  ///
  /// In en, this message translates to:
  /// **'Your fee is paid until {date} and will not renew by itself.'**
  String subNoAutoRenewSentence(String date);

  /// No description provided for @subNotMemberSentence.
  ///
  /// In en, this message translates to:
  /// **'Join for 12 € a year and become part of Multitec.'**
  String get subNotMemberSentence;

  /// No description provided for @subDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Today} =1{1 day} other{{days} days}}'**
  String subDaysLeft(int days);

  /// No description provided for @subPaidUntil.
  ///
  /// In en, this message translates to:
  /// **'Paid until'**
  String get subPaidUntil;

  /// No description provided for @subNextCharge.
  ///
  /// In en, this message translates to:
  /// **'Next charge'**
  String get subNextCharge;

  /// No description provided for @subLastPayment.
  ///
  /// In en, this message translates to:
  /// **'Last payment'**
  String get subLastPayment;

  /// No description provided for @subMemberNumber.
  ///
  /// In en, this message translates to:
  /// **'Member no. {number}'**
  String subMemberNumber(int number);

  /// No description provided for @subActionRenew.
  ///
  /// In en, this message translates to:
  /// **'Renew'**
  String get subActionRenew;

  /// No description provided for @subActionPay.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get subActionPay;

  /// No description provided for @subActionJoin.
  ///
  /// In en, this message translates to:
  /// **'Become a member'**
  String get subActionJoin;

  /// No description provided for @subActionManageCard.
  ///
  /// In en, this message translates to:
  /// **'Change card'**
  String get subActionManageCard;

  /// No description provided for @subActionInvoices.
  ///
  /// In en, this message translates to:
  /// **'See invoices'**
  String get subActionInvoices;

  /// No description provided for @subActionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel subscription'**
  String get subActionCancel;

  /// No description provided for @subActionConfirmCancel.
  ///
  /// In en, this message translates to:
  /// **'Yes, cancel'**
  String get subActionConfirmCancel;

  /// No description provided for @subActionKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep my fee'**
  String get subActionKeep;

  /// No description provided for @subActionRequestSeat.
  ///
  /// In en, this message translates to:
  /// **'Request a seat'**
  String get subActionRequestSeat;

  /// No description provided for @subActionCancelSeat.
  ///
  /// In en, this message translates to:
  /// **'Cancel my seat'**
  String get subActionCancelSeat;

  /// No description provided for @subActionChangeTier.
  ///
  /// In en, this message translates to:
  /// **'Change tier'**
  String get subActionChangeTier;

  /// No description provided for @subRenewNoLoss.
  ///
  /// In en, this message translates to:
  /// **'You lose no days: the new year starts when the current one ends.'**
  String get subRenewNoLoss;

  /// No description provided for @subRenewNewDate.
  ///
  /// In en, this message translates to:
  /// **'It will be paid until {date}.'**
  String subRenewNewDate(String date);

  /// No description provided for @subRenewAmount.
  ///
  /// In en, this message translates to:
  /// **'You pay {amount} today.'**
  String subRenewAmount(String amount);

  /// No description provided for @subRenewKeeps.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Your remaining day is kept.} other{Your {days} remaining days are kept.}}'**
  String subRenewKeeps(int days);

  /// No description provided for @subCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Before you cancel'**
  String get subCancelTitle;

  /// No description provided for @subCancelAccessUntil.
  ///
  /// In en, this message translates to:
  /// **'You stay a member until {date}.'**
  String subCancelAccessUntil(String date);

  /// No description provided for @subCancelKept.
  ///
  /// In en, this message translates to:
  /// **'Until then you keep'**
  String get subCancelKept;

  /// No description provided for @subCancelLost.
  ///
  /// In en, this message translates to:
  /// **'After that you lose'**
  String get subCancelLost;

  /// No description provided for @subCancelUnaffected.
  ///
  /// In en, this message translates to:
  /// **'Does not change'**
  String get subCancelUnaffected;

  /// No description provided for @subCancelSeatSeparate.
  ///
  /// In en, this message translates to:
  /// **'Your Claude seat is a separate subscription and is not cancelled.'**
  String get subCancelSeatSeparate;

  /// No description provided for @subBenefitMemberAccess.
  ///
  /// In en, this message translates to:
  /// **'Member access'**
  String get subBenefitMemberAccess;

  /// No description provided for @subBenefitWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Your @multitecua.com account'**
  String get subBenefitWorkspace;

  /// No description provided for @subBenefitDrive.
  ///
  /// In en, this message translates to:
  /// **'Your Drive files'**
  String get subBenefitDrive;

  /// No description provided for @subBenefitEvents.
  ///
  /// In en, this message translates to:
  /// **'Member events'**
  String get subBenefitEvents;

  /// No description provided for @subBenefitClaudeSeat.
  ///
  /// In en, this message translates to:
  /// **'Your Claude accounts'**
  String get subBenefitClaudeSeat;

  /// No description provided for @subClaudeStateNone.
  ///
  /// In en, this message translates to:
  /// **'No seat'**
  String get subClaudeStateNone;

  /// No description provided for @subClaudeStateRequested.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get subClaudeStateRequested;

  /// No description provided for @subClaudeStateActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get subClaudeStateActive;

  /// No description provided for @subClaudeStateCancelling.
  ///
  /// In en, this message translates to:
  /// **'Cancelling'**
  String get subClaudeStateCancelling;

  /// No description provided for @subClaudeStateCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get subClaudeStateCancelled;

  /// No description provided for @subClaudeTierStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get subClaudeTierStandard;

  /// No description provided for @subClaudeTierPremium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get subClaudeTierPremium;

  /// No description provided for @subClaudeNextCharge.
  ///
  /// In en, this message translates to:
  /// **'Next charge on the 28th: {date}'**
  String subClaudeNextCharge(String date);

  /// No description provided for @subClaudeCapacity.
  ///
  /// In en, this message translates to:
  /// **'{free} of {total} seats free'**
  String subClaudeCapacity(int free, int total);

  /// No description provided for @subClaudeFull.
  ///
  /// In en, this message translates to:
  /// **'No seats are free.'**
  String get subClaudeFull;

  /// No description provided for @subClaudePerMonth.
  ///
  /// In en, this message translates to:
  /// **'{amount} a month'**
  String subClaudePerMonth(String amount);

  /// No description provided for @subClaudeCancellingUntil.
  ///
  /// In en, this message translates to:
  /// **'Your seat works until {date}.'**
  String subClaudeCancellingUntil(String date);

  /// No description provided for @subClaudeNoneSentence.
  ///
  /// In en, this message translates to:
  /// **'Request a seat and start today.'**
  String get subClaudeNoneSentence;

  /// No description provided for @subUpdatedAgo.
  ///
  /// In en, this message translates to:
  /// **'Updated {minutes} min ago'**
  String subUpdatedAgo(int minutes);

  /// No description provided for @subStaleNotice.
  ///
  /// In en, this message translates to:
  /// **'Could not refresh. Showing the latest data.'**
  String get subStaleNotice;

  /// No description provided for @subLoadError.
  ///
  /// In en, this message translates to:
  /// **'Your subscriptions could not be loaded.'**
  String get subLoadError;

  /// No description provided for @navPlanes.
  ///
  /// In en, this message translates to:
  /// **'Plans'**
  String get navPlanes;

  /// No description provided for @navAgenda.
  ///
  /// In en, this message translates to:
  /// **'Agenda'**
  String get navAgenda;

  /// No description provided for @navServices.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get navServices;

  /// No description provided for @navMe.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get navMe;

  /// No description provided for @navBoard.
  ///
  /// In en, this message translates to:
  /// **'Board'**
  String get navBoard;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String homeGreeting(String name);

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your plans'**
  String get homeTitle;

  /// No description provided for @homeNextEventTitle.
  ///
  /// In en, this message translates to:
  /// **'Next event'**
  String get homeNextEventTitle;

  /// No description provided for @homeLatestNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Latest notice'**
  String get homeLatestNoticeTitle;

  /// No description provided for @homeNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get homeNotifications;

  /// No description provided for @homeAccount.
  ///
  /// In en, this message translates to:
  /// **'Your account'**
  String get homeAccount;

  /// No description provided for @homeEventMeta.
  ///
  /// In en, this message translates to:
  /// **'{time} · {place}'**
  String homeEventMeta(String time, String place);

  /// No description provided for @homeNoticeMeta.
  ///
  /// In en, this message translates to:
  /// **'Board notice · {when}'**
  String homeNoticeMeta(String when);

  /// No description provided for @feeKicker.
  ///
  /// In en, this message translates to:
  /// **'Member fee'**
  String get feeKicker;

  /// No description provided for @feeStatusPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get feeStatusPaid;

  /// No description provided for @feeStatusExpiring.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Expires today} =1{Expires in 1 d} other{Expires in {days} d}}'**
  String feeStatusExpiring(int days);

  /// No description provided for @feeStatusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get feeStatusExpired;

  /// No description provided for @feeStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get feeStatusPending;

  /// No description provided for @feeStatusNone.
  ///
  /// In en, this message translates to:
  /// **'No fee'**
  String get feeStatusNone;

  /// No description provided for @feeUnitDays.
  ///
  /// In en, this message translates to:
  /// **'fee days'**
  String get feeUnitDays;

  /// No description provided for @feeUnitYear.
  ///
  /// In en, this message translates to:
  /// **'year'**
  String get feeUnitYear;

  /// No description provided for @feeRingBoard.
  ///
  /// In en, this message translates to:
  /// **'board'**
  String get feeRingBoard;

  /// No description provided for @feeSentActive.
  ///
  /// In en, this message translates to:
  /// **'Paid until {date}.'**
  String feeSentActive(String date);

  /// No description provided for @feeSentActiveSub.
  ///
  /// In en, this message translates to:
  /// **'It renews by itself that day for {amount}.'**
  String feeSentActiveSub(String amount);

  /// No description provided for @feeSentExpiring.
  ///
  /// In en, this message translates to:
  /// **'Until {date}.'**
  String feeSentExpiring(String date);

  /// No description provided for @feeSentExpired.
  ///
  /// In en, this message translates to:
  /// **'Ended on {date}.'**
  String feeSentExpired(String date);

  /// No description provided for @feeSentPending.
  ///
  /// In en, this message translates to:
  /// **'Payment received. The board approves within 48 h.'**
  String get feeSentPending;

  /// No description provided for @feeSentNoAuto.
  ///
  /// In en, this message translates to:
  /// **'Until {date}.'**
  String feeSentNoAuto(String date);

  /// No description provided for @feeSentNone.
  ///
  /// In en, this message translates to:
  /// **'You are not a member. One fee a year.'**
  String get feeSentNone;

  /// No description provided for @feeActManage.
  ///
  /// In en, this message translates to:
  /// **'Manage fee'**
  String get feeActManage;

  /// No description provided for @feeActPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get feeActPayments;

  /// No description provided for @feeActRenew.
  ///
  /// In en, this message translates to:
  /// **'Renew'**
  String get feeActRenew;

  /// No description provided for @feeActRejoin.
  ///
  /// In en, this message translates to:
  /// **'Become a member again'**
  String get feeActRejoin;

  /// No description provided for @feeActViewRequest.
  ///
  /// In en, this message translates to:
  /// **'View my application'**
  String get feeActViewRequest;

  /// No description provided for @feeActReactivate.
  ///
  /// In en, this message translates to:
  /// **'Turn renewal back on'**
  String get feeActReactivate;

  /// No description provided for @feeActJoin.
  ///
  /// In en, this message translates to:
  /// **'Join Multitec'**
  String get feeActJoin;

  /// No description provided for @seatKicker.
  ///
  /// In en, this message translates to:
  /// **'Claude Team'**
  String get seatKicker;

  /// No description provided for @seatKickerTier.
  ///
  /// In en, this message translates to:
  /// **'Claude Team · {tier}'**
  String seatKickerTier(String tier);

  /// No description provided for @seatTierStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get seatTierStandard;

  /// No description provided for @seatTierPremium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get seatTierPremium;

  /// No description provided for @seatStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get seatStatusActive;

  /// No description provided for @seatStatusRequested.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get seatStatusRequested;

  /// No description provided for @seatStatusNone.
  ///
  /// In en, this message translates to:
  /// **'No seat'**
  String get seatStatusNone;

  /// No description provided for @seatStatusCancelling.
  ///
  /// In en, this message translates to:
  /// **'Cancelling'**
  String get seatStatusCancelling;

  /// No description provided for @seatStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get seatStatusCancelled;

  /// No description provided for @seatStatusFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get seatStatusFull;

  /// No description provided for @seatUnitDays.
  ///
  /// In en, this message translates to:
  /// **'days to charge'**
  String get seatUnitDays;

  /// No description provided for @seatSentActive.
  ///
  /// In en, this message translates to:
  /// **'Charge of {amount} on {date}.'**
  String seatSentActive(String amount, String date);

  /// No description provided for @seatCapacityLeft.
  ///
  /// In en, this message translates to:
  /// **'{free, plural, =0{No seats left of {total}.} =1{1 seat left of {total}.} other{{free} seats left of {total}.}}'**
  String seatCapacityLeft(int free, int total);

  /// No description provided for @seatSentRequested.
  ///
  /// In en, this message translates to:
  /// **'Payment received. The invitation arrives at your @multitecua.com mail, usually in minutes.'**
  String get seatSentRequested;

  /// No description provided for @seatSentNone.
  ///
  /// In en, this message translates to:
  /// **'Claude Team at half price, for members only.'**
  String get seatSentNone;

  /// No description provided for @seatSentCancelling.
  ///
  /// In en, this message translates to:
  /// **'Works until {date}. There will be no more charges.'**
  String seatSentCancelling(String date);

  /// No description provided for @seatSentCancelled.
  ///
  /// In en, this message translates to:
  /// **'Your seat ended. You can ask for another.'**
  String get seatSentCancelled;

  /// No description provided for @seatSentFull.
  ///
  /// In en, this message translates to:
  /// **'Programme full. No seats left right now.'**
  String get seatSentFull;

  /// No description provided for @seatActManage.
  ///
  /// In en, this message translates to:
  /// **'Manage seat'**
  String get seatActManage;

  /// No description provided for @seatActPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get seatActPayments;

  /// No description provided for @seatActRequest.
  ///
  /// In en, this message translates to:
  /// **'Ask for a seat'**
  String get seatActRequest;

  /// No description provided for @seatActFull.
  ///
  /// In en, this message translates to:
  /// **'Programme full'**
  String get seatActFull;

  /// No description provided for @feeManageTitle.
  ///
  /// In en, this message translates to:
  /// **'My fee'**
  String get feeManageTitle;

  /// No description provided for @feeCancelBtn.
  ///
  /// In en, this message translates to:
  /// **'Cancel fee'**
  String get feeCancelBtn;

  /// No description provided for @feeCancelNote.
  ///
  /// In en, this message translates to:
  /// **'You keep the paid year. Two steps, without leaving the app.'**
  String get feeCancelNote;

  /// No description provided for @feeCancelCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel the renewal'**
  String get feeCancelCardTitle;

  /// No description provided for @feeCardSection.
  ///
  /// In en, this message translates to:
  /// **'Card and receipts (in Stripe)'**
  String get feeCardSection;

  /// No description provided for @feeCardChange.
  ///
  /// In en, this message translates to:
  /// **'Change card'**
  String get feeCardChange;

  /// No description provided for @feeCardNote.
  ///
  /// In en, this message translates to:
  /// **'Changing the card and seeing receipts opens the Stripe portal in your browser.'**
  String get feeCardNote;

  /// No description provided for @feeAutoOn.
  ///
  /// In en, this message translates to:
  /// **'Automatic renewal on: {amount} is charged that day.'**
  String feeAutoOn(String amount);

  /// No description provided for @feeAutoOff.
  ///
  /// In en, this message translates to:
  /// **'No automatic renewal.'**
  String get feeAutoOff;

  /// No description provided for @feePaymentsSection.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get feePaymentsSection;

  /// No description provided for @feeAnnual.
  ///
  /// In en, this message translates to:
  /// **'Annual fee'**
  String get feeAnnual;

  /// No description provided for @feeNoPayments.
  ///
  /// In en, this message translates to:
  /// **'There are no Stripe receipts for this fee.'**
  String get feeNoPayments;

  /// No description provided for @feeYearStart.
  ///
  /// In en, this message translates to:
  /// **'{date}'**
  String feeYearStart(String date);

  /// No description provided for @feeYearToday.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get feeYearToday;

  /// No description provided for @renewTitle.
  ///
  /// In en, this message translates to:
  /// **'Renew'**
  String get renewTitle;

  /// No description provided for @renewHeading.
  ///
  /// In en, this message translates to:
  /// **'Renew your fee'**
  String get renewHeading;

  /// No description provided for @renewNoLossTitle.
  ///
  /// In en, this message translates to:
  /// **'You lose no days'**
  String get renewNoLossTitle;

  /// No description provided for @renewNewDate.
  ///
  /// In en, this message translates to:
  /// **'New date: {date}'**
  String renewNewDate(String date);

  /// No description provided for @renewRunning.
  ///
  /// In en, this message translates to:
  /// **'Your current year runs until {date}. The new fee starts that day.'**
  String renewRunning(String date);

  /// No description provided for @renewEnded.
  ///
  /// In en, this message translates to:
  /// **'Your fee has ended. The new fee starts today.'**
  String get renewEnded;

  /// No description provided for @renewKept.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{No days left to keep.} =1{1 day is kept.} other{{days} days are kept.}}'**
  String renewKept(int days);

  /// No description provided for @renewPay.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount} and renew'**
  String renewPay(String amount);

  /// No description provided for @renewStripeNote.
  ///
  /// In en, this message translates to:
  /// **'Payment in Stripe. You can cancel whenever you want.'**
  String get renewStripeNote;

  /// No description provided for @renewAutoTitle.
  ///
  /// In en, this message translates to:
  /// **'Automatic renewal'**
  String get renewAutoTitle;

  /// No description provided for @renewAutoHeading.
  ///
  /// In en, this message translates to:
  /// **'Nothing to do'**
  String get renewAutoHeading;

  /// No description provided for @renewAutoBody.
  ///
  /// In en, this message translates to:
  /// **'Your fee renews by itself on {date} for {amount}.'**
  String renewAutoBody(String date, String amount);

  /// No description provided for @renewAutoNote.
  ///
  /// In en, this message translates to:
  /// **'You can cancel it whenever you want from Manage fee.'**
  String get renewAutoNote;

  /// No description provided for @payTitle.
  ///
  /// In en, this message translates to:
  /// **'Card and receipts'**
  String get payTitle;

  /// No description provided for @payHeading.
  ///
  /// In en, this message translates to:
  /// **'Your card lives in Stripe'**
  String get payHeading;

  /// No description provided for @payStep1.
  ///
  /// In en, this message translates to:
  /// **'The Stripe portal opens'**
  String get payStep1;

  /// No description provided for @payStep1Sub.
  ///
  /// In en, this message translates to:
  /// **'In your browser, with your secure session.'**
  String get payStep1Sub;

  /// No description provided for @payStep2.
  ///
  /// In en, this message translates to:
  /// **'Change the card or download receipts'**
  String get payStep2;

  /// No description provided for @payStep2Sub.
  ///
  /// In en, this message translates to:
  /// **'Stripe keeps the payment data, the app does not.'**
  String get payStep2Sub;

  /// No description provided for @payStep3.
  ///
  /// In en, this message translates to:
  /// **'Come back to the app'**
  String get payStep3;

  /// No description provided for @payStep3Sub.
  ///
  /// In en, this message translates to:
  /// **'It can take a few minutes to show up.'**
  String get payStep3Sub;

  /// No description provided for @payOpen.
  ///
  /// In en, this message translates to:
  /// **'Open Stripe'**
  String get payOpen;

  /// No description provided for @cancelStepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of 2'**
  String cancelStepOf(int step);

  /// No description provided for @cancelHeading.
  ///
  /// In en, this message translates to:
  /// **'What happens if you cancel?'**
  String get cancelHeading;

  /// No description provided for @cancelConfirmHeading.
  ///
  /// In en, this message translates to:
  /// **'Confirm the cancellation'**
  String get cancelConfirmHeading;

  /// No description provided for @cancelKeepsUntil.
  ///
  /// In en, this message translates to:
  /// **'You keep everything until {date}'**
  String cancelKeepsUntil(String date);

  /// No description provided for @cancelNoMoreCharges.
  ///
  /// In en, this message translates to:
  /// **'There will be no more charges'**
  String get cancelNoMoreCharges;

  /// No description provided for @cancelLostTitle.
  ///
  /// In en, this message translates to:
  /// **'After that date'**
  String get cancelLostTitle;

  /// No description provided for @cancelUnaffectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Does not change'**
  String get cancelUnaffectedTitle;

  /// No description provided for @cancelReasonTitle.
  ///
  /// In en, this message translates to:
  /// **'Why are you leaving? (optional)'**
  String get cancelReasonTitle;

  /// No description provided for @cancelReasonUse.
  ///
  /// In en, this message translates to:
  /// **'I do not use the services'**
  String get cancelReasonUse;

  /// No description provided for @cancelReasonLeave.
  ///
  /// In en, this message translates to:
  /// **'I am finishing my studies'**
  String get cancelReasonLeave;

  /// No description provided for @cancelReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Another reason'**
  String get cancelReasonOther;

  /// No description provided for @cancelContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get cancelContinue;

  /// No description provided for @cancelConfirm.
  ///
  /// In en, this message translates to:
  /// **'Cancel fee'**
  String get cancelConfirm;

  /// No description provided for @cancelKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep my fee'**
  String get cancelKeep;

  /// No description provided for @cancelDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Renewal cancelled'**
  String get cancelDoneTitle;

  /// No description provided for @cancelDoneBody.
  ///
  /// In en, this message translates to:
  /// **'You stay a member until {date}. There will be no more charges.'**
  String cancelDoneBody(String date);

  /// No description provided for @cancelBackToPlans.
  ///
  /// In en, this message translates to:
  /// **'Back to Plans'**
  String get cancelBackToPlans;

  /// No description provided for @cancelStripeNote.
  ///
  /// In en, this message translates to:
  /// **'Finish in Stripe, it opens in your browser.'**
  String get cancelStripeNote;

  /// No description provided for @joinTitle.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get joinTitle;

  /// No description provided for @joinHeading.
  ///
  /// In en, this message translates to:
  /// **'Join Multitec'**
  String get joinHeading;

  /// No description provided for @joinPriceUnit.
  ///
  /// In en, this message translates to:
  /// **'a year'**
  String get joinPriceUnit;

  /// No description provided for @joinPriceLine.
  ///
  /// In en, this message translates to:
  /// **'One fee a year and you are in. You can cancel whenever you want and you keep the paid year.'**
  String get joinPriceLine;

  /// No description provided for @joinStep1.
  ///
  /// In en, this message translates to:
  /// **'Pay the fee'**
  String get joinStep1;

  /// No description provided for @joinStep1Sub.
  ///
  /// In en, this message translates to:
  /// **'By card, in Stripe. Stripe asks for your ID number and a personal e-mail.'**
  String get joinStep1Sub;

  /// No description provided for @joinStep2.
  ///
  /// In en, this message translates to:
  /// **'The board approves your membership'**
  String get joinStep2;

  /// No description provided for @joinStep2Sub.
  ///
  /// In en, this message translates to:
  /// **'Manual step, up to 48 hours.'**
  String get joinStep2Sub;

  /// No description provided for @joinStep3.
  ///
  /// In en, this message translates to:
  /// **'Get the welcome'**
  String get joinStep3;

  /// No description provided for @joinStep3Sub.
  ///
  /// In en, this message translates to:
  /// **'Your account, the groups and the welcome pack.'**
  String get joinStep3Sub;

  /// No description provided for @joinRefundTitle.
  ///
  /// In en, this message translates to:
  /// **'If it is not approved, it is refunded'**
  String get joinRefundTitle;

  /// No description provided for @joinRefundBody.
  ///
  /// In en, this message translates to:
  /// **'The money goes back to your card by itself, in about 3 working days.'**
  String get joinRefundBody;

  /// No description provided for @joinIncludes.
  ///
  /// In en, this message translates to:
  /// **'What is included'**
  String get joinIncludes;

  /// No description provided for @joinPerk1.
  ///
  /// In en, this message translates to:
  /// **'@multitecua.com account with 1 TB of Drive'**
  String get joinPerk1;

  /// No description provided for @joinPerk2.
  ///
  /// In en, this message translates to:
  /// **'Claude at half price'**
  String get joinPerk2;

  /// No description provided for @joinPerk3.
  ///
  /// In en, this message translates to:
  /// **'Multicasa: coworking, 3D, electronics'**
  String get joinPerk3;

  /// No description provided for @joinPerk4.
  ///
  /// In en, this message translates to:
  /// **'Minecraft server for members only'**
  String get joinPerk4;

  /// No description provided for @joinPerk5.
  ///
  /// In en, this message translates to:
  /// **'Voice and vote in assemblies'**
  String get joinPerk5;

  /// No description provided for @joinPay.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount} and join'**
  String joinPay(String amount);

  /// No description provided for @joinSecure.
  ///
  /// In en, this message translates to:
  /// **'Secure payment with Stripe.'**
  String get joinSecure;

  /// No description provided for @seatManageTitle.
  ///
  /// In en, this message translates to:
  /// **'My Claude seat'**
  String get seatManageTitle;

  /// No description provided for @seatManagePortalSection.
  ///
  /// In en, this message translates to:
  /// **'Payments and card (in Stripe)'**
  String get seatManagePortalSection;

  /// No description provided for @seatManagePortalBtn.
  ///
  /// In en, this message translates to:
  /// **'Payments and card'**
  String get seatManagePortalBtn;

  /// No description provided for @seatManagePortalNote.
  ///
  /// In en, this message translates to:
  /// **'The Stripe portal opens in your browser.'**
  String get seatManagePortalNote;

  /// No description provided for @seatCancelBtn.
  ///
  /// In en, this message translates to:
  /// **'Cancel seat'**
  String get seatCancelBtn;

  /// No description provided for @seatCancelNote.
  ///
  /// In en, this message translates to:
  /// **'The seat stays active until the charge day. Two steps.'**
  String get seatCancelNote;

  /// No description provided for @seatReqTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask for a seat'**
  String get seatReqTitle;

  /// No description provided for @seatReqHeading.
  ///
  /// In en, this message translates to:
  /// **'Ask for your Claude seat'**
  String get seatReqHeading;

  /// No description provided for @seatReqSub.
  ///
  /// In en, this message translates to:
  /// **'Claude Team at half price, for members only. Monthly charge on day 28.'**
  String get seatReqSub;

  /// No description provided for @seatTierStandardDesc.
  ///
  /// In en, this message translates to:
  /// **'Daily use, more limit than the free version'**
  String get seatTierStandardDesc;

  /// No description provided for @seatTierPremiumDesc.
  ///
  /// In en, this message translates to:
  /// **'For intensive work, higher limit'**
  String get seatTierPremiumDesc;

  /// No description provided for @seatPerMonth.
  ///
  /// In en, this message translates to:
  /// **'a month'**
  String get seatPerMonth;

  /// No description provided for @seatPricePending.
  ///
  /// In en, this message translates to:
  /// **'Price to be confirmed'**
  String get seatPricePending;

  /// No description provided for @ladderPlan.
  ///
  /// In en, this message translates to:
  /// **'{tier} tier'**
  String ladderPlan(String tier);

  /// No description provided for @ladderPublic.
  ///
  /// In en, this message translates to:
  /// **'List price'**
  String get ladderPublic;

  /// No description provided for @ladderWith.
  ///
  /// In en, this message translates to:
  /// **'With Multitec'**
  String get ladderWith;

  /// No description provided for @ladderDiscount.
  ///
  /// In en, this message translates to:
  /// **'{percent} % less'**
  String ladderDiscount(int percent);

  /// No description provided for @ladderToday.
  ///
  /// In en, this message translates to:
  /// **'You pay today'**
  String get ladderToday;

  /// No description provided for @ladderDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{It is 1 day until {date}.} other{It is the {days} days until {date}.}}'**
  String ladderDays(int days, String date);

  /// No description provided for @ladderThen.
  ///
  /// In en, this message translates to:
  /// **'From {date}, every month'**
  String ladderThen(String date);

  /// No description provided for @seatCapTitle.
  ///
  /// In en, this message translates to:
  /// **'Free seats'**
  String get seatCapTitle;

  /// No description provided for @seatCapLeft.
  ///
  /// In en, this message translates to:
  /// **'{free} of {total} left'**
  String seatCapLeft(int free, int total);

  /// No description provided for @seatInviteNote.
  ///
  /// In en, this message translates to:
  /// **'The invitation arrives at your @multitecua.com mail, usually in minutes.'**
  String get seatInviteNote;

  /// No description provided for @seatReqPay.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount} and ask for a seat'**
  String seatReqPay(String amount);

  /// No description provided for @seatReqStripe.
  ///
  /// In en, this message translates to:
  /// **'Payment in Stripe. You can cancel whenever you want.'**
  String get seatReqStripe;

  /// No description provided for @seatCancelHeading.
  ///
  /// In en, this message translates to:
  /// **'Cancel your seat?'**
  String get seatCancelHeading;

  /// No description provided for @seatCancelKeeps.
  ///
  /// In en, this message translates to:
  /// **'You keep the seat until {date}'**
  String seatCancelKeeps(String date);

  /// No description provided for @seatCancelRemoved.
  ///
  /// In en, this message translates to:
  /// **'After that your Claude Team seat is removed'**
  String get seatCancelRemoved;

  /// No description provided for @seatCancelConfirmBtn.
  ///
  /// In en, this message translates to:
  /// **'Cancel seat'**
  String get seatCancelConfirmBtn;

  /// No description provided for @seatCancelKeepBtn.
  ///
  /// In en, this message translates to:
  /// **'Keep my seat'**
  String get seatCancelKeepBtn;

  /// No description provided for @seatCancelDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Seat cancelled'**
  String get seatCancelDoneTitle;

  /// No description provided for @seatCancelDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Your seat works until {date}. There will be no more charges.'**
  String seatCancelDoneBody(String date);

  /// No description provided for @applicationTitle.
  ///
  /// In en, this message translates to:
  /// **'My application'**
  String get applicationTitle;

  /// No description provided for @applicationHeading.
  ///
  /// In en, this message translates to:
  /// **'The board is reviewing your membership'**
  String get applicationHeading;

  /// No description provided for @applicationPaid.
  ///
  /// In en, this message translates to:
  /// **'Payment received'**
  String get applicationPaid;

  /// No description provided for @applicationPaidSub.
  ///
  /// In en, this message translates to:
  /// **'Your fee is paid.'**
  String get applicationPaidSub;

  /// No description provided for @applicationReview.
  ///
  /// In en, this message translates to:
  /// **'Board approval'**
  String get applicationReview;

  /// No description provided for @applicationReviewSub.
  ///
  /// In en, this message translates to:
  /// **'Manual step, up to 48 hours.'**
  String get applicationReviewSub;

  /// No description provided for @applicationWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get applicationWelcome;

  /// No description provided for @applicationWelcomeSub.
  ///
  /// In en, this message translates to:
  /// **'Your account, the groups and the welcome pack.'**
  String get applicationWelcomeSub;

  /// No description provided for @applicationNone.
  ///
  /// In en, this message translates to:
  /// **'You have no open application.'**
  String get applicationNone;

  /// No description provided for @offlineBanner.
  ///
  /// In en, this message translates to:
  /// **'No connection. Data from {minutes} min ago.'**
  String offlineBanner(int minutes);

  /// No description provided for @offlineBannerNoAge.
  ///
  /// In en, this message translates to:
  /// **'No connection. There is no saved data.'**
  String get offlineBannerNoAge;

  /// No description provided for @updatedNow.
  ///
  /// In en, this message translates to:
  /// **'Updated just now'**
  String get updatedNow;

  /// No description provided for @errorCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not load'**
  String get errorCardTitle;

  /// No description provided for @errorCardBody.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong loading your data. Try again.'**
  String get errorCardBody;

  /// No description provided for @seatSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get seatSoon;

  /// No description provided for @feeFailedHint.
  ///
  /// In en, this message translates to:
  /// **'Update your card so you do not lose the fee.'**
  String get feeFailedHint;

  /// No description provided for @seatFailedHint.
  ///
  /// In en, this message translates to:
  /// **'Update your card so you do not lose the seat.'**
  String get seatFailedHint;

  /// No description provided for @placeholderOldSchedule.
  ///
  /// In en, this message translates to:
  /// **'See activities and events'**
  String get placeholderOldSchedule;

  /// No description provided for @demoSwitchTitle.
  ///
  /// In en, this message translates to:
  /// **'Demo scenario'**
  String get demoSwitchTitle;

  /// No description provided for @demoSwitchHint.
  ///
  /// In en, this message translates to:
  /// **'Change who you are to see every state.'**
  String get demoSwitchHint;

  /// No description provided for @commonRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get commonRefresh;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonOpensStripe.
  ///
  /// In en, this message translates to:
  /// **'Opens in your browser'**
  String get commonOpensStripe;

  /// No description provided for @commonOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'The page could not be opened.'**
  String get commonOpenFailed;

  /// No description provided for @stepReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get stepReview;

  /// No description provided for @stepPay.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get stepPay;

  /// No description provided for @stepDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get stepDone;

  /// No description provided for @stepWhatHappens.
  ///
  /// In en, this message translates to:
  /// **'What happens'**
  String get stepWhatHappens;

  /// No description provided for @stepConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get stepConfirm;

  /// No description provided for @renewRowLeft.
  ///
  /// In en, this message translates to:
  /// **'Today you have'**
  String get renewRowLeft;

  /// No description provided for @renewRowDaysValue.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{0 days} =1{1 day} other{{days} days}}'**
  String renewRowDaysValue(int days);

  /// No description provided for @renewRowEnds.
  ///
  /// In en, this message translates to:
  /// **'Expires on'**
  String get renewRowEnds;

  /// No description provided for @renewRowPay.
  ///
  /// In en, this message translates to:
  /// **'You pay today'**
  String get renewRowPay;

  /// No description provided for @renewNoLossHeader.
  ///
  /// In en, this message translates to:
  /// **'You lose no days'**
  String get renewNoLossHeader;

  /// No description provided for @renewNewDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Your new date will be'**
  String get renewNewDateLabel;

  /// No description provided for @renewNoSurprises.
  ///
  /// In en, this message translates to:
  /// **'No surprises.'**
  String get renewNoSurprises;

  /// No description provided for @renewNoSurprisesBody.
  ///
  /// In en, this message translates to:
  /// **'You pay {amount} once in Stripe. After that, automatic renewal stays on and is charged on {date}. You can cancel it whenever you want.'**
  String renewNoSurprisesBody(String amount, String date);

  /// No description provided for @renewContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue to payment · {amount}'**
  String renewContinue(String amount);

  /// No description provided for @renewNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get renewNotNow;

  /// No description provided for @renewIntroExpiring.
  ///
  /// In en, this message translates to:
  /// **'Your fee expires in {days, plural, =0{less than a day} =1{1 day} other{{days} days}} and has no automatic renewal. Renewing now loses no days.'**
  String renewIntroExpiring(int days);

  /// No description provided for @renewIntroExpired.
  ///
  /// In en, this message translates to:
  /// **'Your fee has ended. When you renew, the new year starts today.'**
  String get renewIntroExpired;

  /// No description provided for @cancelRowFee.
  ///
  /// In en, this message translates to:
  /// **'Fee'**
  String get cancelRowFee;

  /// No description provided for @cancelRowFeeValue.
  ///
  /// In en, this message translates to:
  /// **'Multitec member · {amount}/year'**
  String cancelRowFeeValue(String amount);

  /// No description provided for @cancelRowUntil.
  ///
  /// In en, this message translates to:
  /// **'You stay a member until'**
  String get cancelRowUntil;

  /// No description provided for @cancelRowLast.
  ///
  /// In en, this message translates to:
  /// **'Last charge'**
  String get cancelRowLast;

  /// No description provided for @cancelRowFuture.
  ///
  /// In en, this message translates to:
  /// **'Future charges'**
  String get cancelRowFuture;

  /// No description provided for @cancelRowNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get cancelRowNone;

  /// No description provided for @cancelReasonNote.
  ///
  /// In en, this message translates to:
  /// **'Choosing none is fine too. It is saved without your name to improve the association.'**
  String get cancelReasonNote;

  /// No description provided for @cancelReasonHeader.
  ///
  /// In en, this message translates to:
  /// **'A reason (optional)'**
  String get cancelReasonHeader;

  /// No description provided for @feeSentExpiringSub.
  ///
  /// In en, this message translates to:
  /// **'No automatic renewal.'**
  String get feeSentExpiringSub;

  /// No description provided for @feeSentNoAutoSub.
  ///
  /// In en, this message translates to:
  /// **'There will be no charge.'**
  String get feeSentNoAutoSub;

  /// No description provided for @feeSentExpiredSub.
  ///
  /// In en, this message translates to:
  /// **'Your @multitecua.com account closes after the paid year.'**
  String get feeSentExpiredSub;

  /// No description provided for @seatToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get seatToday;

  /// No description provided for @seatUnitToday.
  ///
  /// In en, this message translates to:
  /// **'is charged'**
  String get seatUnitToday;

  /// No description provided for @seatUnitDaysN.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{day to charge} other{days to charge}}'**
  String seatUnitDaysN(int days);

  /// No description provided for @feeStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Payment failed'**
  String get feeStatusFailed;

  /// No description provided for @seatStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Payment failed'**
  String get seatStatusFailed;

  /// No description provided for @feeSentFailed.
  ///
  /// In en, this message translates to:
  /// **'The last charge did not go through.'**
  String get feeSentFailed;

  /// No description provided for @seatSentFailed.
  ///
  /// In en, this message translates to:
  /// **'The last charge for your seat did not go through.'**
  String get seatSentFailed;

  /// No description provided for @feeFailedUntil.
  ///
  /// In en, this message translates to:
  /// **'Update your card before {date}.'**
  String feeFailedUntil(String date);

  /// No description provided for @seatFailedUntil.
  ///
  /// In en, this message translates to:
  /// **'Update your card before {date} so you do not lose the seat.'**
  String seatFailedUntil(String date);

  /// No description provided for @feeActUpdateCard.
  ///
  /// In en, this message translates to:
  /// **'Update card'**
  String get feeActUpdateCard;

  /// No description provided for @cancelReactivate.
  ///
  /// In en, this message translates to:
  /// **'Turn renewal back on'**
  String get cancelReactivate;

  /// No description provided for @seatReactivate.
  ///
  /// In en, this message translates to:
  /// **'Keep my seat'**
  String get seatReactivate;

  /// No description provided for @seatActJoinFirst.
  ///
  /// In en, this message translates to:
  /// **'Become a member to ask for a seat'**
  String get seatActJoinFirst;

  /// No description provided for @seatSentVisitor.
  ///
  /// In en, this message translates to:
  /// **'Members get Claude Team at half price.'**
  String get seatSentVisitor;

  /// No description provided for @agendaEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'There are no events in this category'**
  String get agendaEmptyTitle;

  /// No description provided for @agendaEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Try another filter.'**
  String get agendaEmptyBody;

  /// No description provided for @eventDateTbc.
  ///
  /// In en, this message translates to:
  /// **'Date to be confirmed'**
  String get eventDateTbc;

  /// No description provided for @eventAddToCalendar.
  ///
  /// In en, this message translates to:
  /// **'Add to calendar'**
  String get eventAddToCalendar;

  /// No description provided for @eventAttendees.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nobody signed up yet} =1{1 person signed up} other{{count} people signed up}}'**
  String eventAttendees(int count);

  /// No description provided for @eventCatGamejam.
  ///
  /// In en, this message translates to:
  /// **'GameJam'**
  String get eventCatGamejam;

  /// No description provided for @eventCatSocial.
  ///
  /// In en, this message translates to:
  /// **'Social'**
  String get eventCatSocial;

  /// No description provided for @eventCatTalk.
  ///
  /// In en, this message translates to:
  /// **'Talk'**
  String get eventCatTalk;

  /// No description provided for @eventCatRockets.
  ///
  /// In en, this message translates to:
  /// **'Rockets'**
  String get eventCatRockets;

  /// No description provided for @eventCatWorkshop.
  ///
  /// In en, this message translates to:
  /// **'Workshop'**
  String get eventCatWorkshop;

  /// No description provided for @eventDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get eventDetailTitle;

  /// No description provided for @eventFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get eventFilterAll;

  /// No description provided for @eventFilterRockets.
  ///
  /// In en, this message translates to:
  /// **'Rockets'**
  String get eventFilterRockets;

  /// No description provided for @eventFilterTalks.
  ///
  /// In en, this message translates to:
  /// **'Talks'**
  String get eventFilterTalks;

  /// No description provided for @eventFilterWorkshops.
  ///
  /// In en, this message translates to:
  /// **'Workshops'**
  String get eventFilterWorkshops;

  /// No description provided for @eventFree.
  ///
  /// In en, this message translates to:
  /// **'free'**
  String get eventFree;

  /// No description provided for @eventGoing.
  ///
  /// In en, this message translates to:
  /// **'Sign me up'**
  String get eventGoing;

  /// No description provided for @eventGoingRemove.
  ///
  /// In en, this message translates to:
  /// **'Signed up, remove'**
  String get eventGoingRemove;

  /// No description provided for @eventNotFound.
  ///
  /// In en, this message translates to:
  /// **'This event was not found.'**
  String get eventNotFound;

  /// No description provided for @eventSignupEventbrite.
  ///
  /// In en, this message translates to:
  /// **'Sign up on Eventbrite'**
  String get eventSignupEventbrite;

  /// No description provided for @juntaTitle.
  ///
  /// In en, this message translates to:
  /// **'How the association is doing'**
  String get juntaTitle;

  /// No description provided for @juntaMembers.
  ///
  /// In en, this message translates to:
  /// **'active members'**
  String get juntaMembers;

  /// No description provided for @juntaRenewals.
  ///
  /// In en, this message translates to:
  /// **'renew in 30 days'**
  String get juntaRenewals;

  /// No description provided for @juntaSeats.
  ///
  /// In en, this message translates to:
  /// **'of {total} Claude seats in use'**
  String juntaSeats(int total);

  /// No description provided for @juntaSeatsInUse.
  ///
  /// In en, this message translates to:
  /// **'Claude accounts in use'**
  String get juntaSeatsInUse;

  /// No description provided for @juntaApprovals.
  ///
  /// In en, this message translates to:
  /// **'Applications to approve'**
  String get juntaApprovals;

  /// No description provided for @juntaNoApprovals.
  ///
  /// In en, this message translates to:
  /// **'There are no pending applications.'**
  String get juntaNoApprovals;

  /// No description provided for @juntaPaidAgo.
  ///
  /// In en, this message translates to:
  /// **'Paid {hours} h ago · {left} h left'**
  String juntaPaidAgo(int hours, int left);

  /// No description provided for @juntaReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get juntaReview;

  /// No description provided for @juntaApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get juntaApprove;

  /// No description provided for @juntaReject.
  ///
  /// In en, this message translates to:
  /// **'Reject and refund'**
  String get juntaReject;

  /// No description provided for @juntaServices.
  ///
  /// In en, this message translates to:
  /// **'Association services'**
  String get juntaServices;

  /// No description provided for @juntaLinks.
  ///
  /// In en, this message translates to:
  /// **'Board links'**
  String get juntaLinks;

  /// No description provided for @linkFavourite.
  ///
  /// In en, this message translates to:
  /// **'Mark as favourite'**
  String get linkFavourite;

  /// No description provided for @linkUnfavourite.
  ///
  /// In en, this message translates to:
  /// **'Remove from favourites'**
  String get linkUnfavourite;

  /// No description provided for @minecraftTitle.
  ///
  /// In en, this message translates to:
  /// **'Minecraft'**
  String get minecraftTitle;

  /// No description provided for @minecraftKicker.
  ///
  /// In en, this message translates to:
  /// **'Minecraft server'**
  String get minecraftKicker;

  /// No description provided for @minecraftPlayers.
  ///
  /// In en, this message translates to:
  /// **'players online'**
  String get minecraftPlayers;

  /// No description provided for @minecraftVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String minecraftVersion(String version);

  /// No description provided for @minecraftEditions.
  ///
  /// In en, this message translates to:
  /// **'Java and Bedrock'**
  String get minecraftEditions;

  /// No description provided for @minecraftCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy address'**
  String get minecraftCopy;

  /// No description provided for @minecraftCopied.
  ///
  /// In en, this message translates to:
  /// **'Address copied'**
  String get minecraftCopied;

  /// No description provided for @minecraftSwitchNote.
  ///
  /// In en, this message translates to:
  /// **'Nintendo Switch: use the router DNS the guide explains.'**
  String get minecraftSwitchNote;

  /// No description provided for @minecraftAccess.
  ///
  /// In en, this message translates to:
  /// **'Your access'**
  String get minecraftAccess;

  /// No description provided for @minecraftAuthorised.
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get minecraftAuthorised;

  /// No description provided for @minecraftNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'No access'**
  String get minecraftNotAllowed;

  /// No description provided for @minecraftDaysUnit.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get minecraftDaysUnit;

  /// No description provided for @minecraftAccessLasts.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Your access ends today} =1{Your access lasts 1 more day} other{Your access lasts {days} more days}}'**
  String minecraftAccessLasts(int days);

  /// No description provided for @minecraftExpires.
  ///
  /// In en, this message translates to:
  /// **'Ends on {date}. When it ends, you allow your IP again.'**
  String minecraftExpires(String date);

  /// No description provided for @minecraftAllowed.
  ///
  /// In en, this message translates to:
  /// **'Allowed addresses'**
  String get minecraftAllowed;

  /// No description provided for @minecraftCount.
  ///
  /// In en, this message translates to:
  /// **'{used} of {max}'**
  String minecraftCount(int used, int max);

  /// No description provided for @minecraftAdded.
  ///
  /// In en, this message translates to:
  /// **'added {date}'**
  String minecraftAdded(String date);

  /// No description provided for @minecraftRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove address'**
  String get minecraftRemove;

  /// No description provided for @minecraftIpMissing.
  ///
  /// In en, this message translates to:
  /// **'Your current IP is not on the list.'**
  String get minecraftIpMissing;

  /// No description provided for @minecraftIpMissingBody.
  ///
  /// In en, this message translates to:
  /// **'Allow it to play from here. The change can take a few minutes.'**
  String get minecraftIpMissingBody;

  /// No description provided for @minecraftAllowMine.
  ///
  /// In en, this message translates to:
  /// **'Allow my current IP'**
  String get minecraftAllowMine;

  /// No description provided for @minecraftAllowNote.
  ///
  /// In en, this message translates to:
  /// **'Kept for 365 days. You can remove it whenever you want.'**
  String get minecraftAllowNote;

  /// No description provided for @minecraftLimit.
  ///
  /// In en, this message translates to:
  /// **'You reached the limit. Remove an address to add another.'**
  String get minecraftLimit;

  /// No description provided for @noticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Notice'**
  String get noticeTitle;

  /// No description provided for @noticeOpen.
  ///
  /// In en, this message translates to:
  /// **'Open document'**
  String get noticeOpen;

  /// No description provided for @noticesAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get noticesAll;

  /// No description provided for @noticesCharges.
  ///
  /// In en, this message translates to:
  /// **'Charges'**
  String get noticesCharges;

  /// No description provided for @noticesEvents.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get noticesEvents;

  /// No description provided for @noticesMarkRead.
  ///
  /// In en, this message translates to:
  /// **'Mark as read'**
  String get noticesMarkRead;

  /// No description provided for @noticesEmpty.
  ///
  /// In en, this message translates to:
  /// **'There are no notices here.'**
  String get noticesEmpty;

  /// No description provided for @offlineActionsNote.
  ///
  /// In en, this message translates to:
  /// **'The buttons come back when you are online.'**
  String get offlineActionsNote;

  /// No description provided for @servicesSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search among {count} links'**
  String servicesSearchHint(int count);

  /// No description provided for @servicesNoResults.
  ///
  /// In en, this message translates to:
  /// **'No link matches'**
  String get servicesNoResults;

  /// No description provided for @servicesClaudeSeat.
  ///
  /// In en, this message translates to:
  /// **'Your {tier} seat'**
  String servicesClaudeSeat(String tier);

  /// No description provided for @servicesClaudeNone.
  ///
  /// In en, this message translates to:
  /// **'No seat yet'**
  String get servicesClaudeNone;

  /// No description provided for @servicesCloudApps.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No apps deployed} =1{1 app deployed} other{{count} apps deployed}}'**
  String servicesCloudApps(int count);

  /// No description provided for @servicesCloudTitle.
  ///
  /// In en, this message translates to:
  /// **'Your apps in Cloud'**
  String get servicesCloudTitle;

  /// No description provided for @servicesCloudNone.
  ///
  /// In en, this message translates to:
  /// **'You have not deployed any app yet.'**
  String get servicesCloudNone;

  /// No description provided for @servicesMinecraftPlayers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 player now} other{{count} players now}}'**
  String servicesMinecraftPlayers(int count);

  /// No description provided for @servicesLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get servicesLibrary;

  /// No description provided for @servicesLibraryBooks.
  ///
  /// In en, this message translates to:
  /// **'{books} books'**
  String servicesLibraryBooks(int books);

  /// No description provided for @servicesInfoHub.
  ///
  /// In en, this message translates to:
  /// **'Info hub'**
  String get servicesInfoHub;

  /// No description provided for @servicesInfoHubSub.
  ///
  /// In en, this message translates to:
  /// **'Announcements, documents and guides for members'**
  String get servicesInfoHubSub;

  /// No description provided for @servicesCommunity.
  ///
  /// In en, this message translates to:
  /// **'Community and news'**
  String get servicesCommunity;

  /// No description provided for @servicesDiscordOnline.
  ///
  /// In en, this message translates to:
  /// **'{online} members online'**
  String servicesDiscordOnline(int online);

  /// No description provided for @servicesDriveNews.
  ///
  /// In en, this message translates to:
  /// **'News in Drive'**
  String get servicesDriveNews;

  /// No description provided for @servicesDriveNewsSub.
  ///
  /// In en, this message translates to:
  /// **'{docs} new documents this week'**
  String servicesDriveNewsSub(int docs);

  /// No description provided for @servicesFavourites.
  ///
  /// In en, this message translates to:
  /// **'Favourites'**
  String get servicesFavourites;

  /// No description provided for @servicesDirectory.
  ///
  /// In en, this message translates to:
  /// **'Directory'**
  String get servicesDirectory;

  /// No description provided for @statusOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get statusOnline;

  /// No description provided for @statusOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get statusOffline;

  /// No description provided for @statusDeploying.
  ///
  /// In en, this message translates to:
  /// **'Deploying'**
  String get statusDeploying;

  /// No description provided for @statusStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get statusStopped;

  /// No description provided for @statusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failing'**
  String get statusFailed;

  /// No description provided for @statusOk.
  ///
  /// In en, this message translates to:
  /// **'All good'**
  String get statusOk;

  /// No description provided for @whenToday.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get whenToday;

  /// No description provided for @whenTomorrow.
  ///
  /// In en, this message translates to:
  /// **'tomorrow'**
  String get whenTomorrow;

  /// No description provided for @whenDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{days} d ago'**
  String whenDaysAgo(int days);

  /// No description provided for @yoFee.
  ///
  /// In en, this message translates to:
  /// **'My fee and payments'**
  String get yoFee;

  /// No description provided for @yoFeeSub.
  ///
  /// In en, this message translates to:
  /// **'Paid until {date}'**
  String yoFeeSub(String date);

  /// No description provided for @yoApplicationPending.
  ///
  /// In en, this message translates to:
  /// **'Under board review'**
  String get yoApplicationPending;

  /// No description provided for @yoApplicationApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get yoApplicationApproved;

  /// No description provided for @yoNotices.
  ///
  /// In en, this message translates to:
  /// **'Notices'**
  String get yoNotices;

  /// No description provided for @yoNoticesNone.
  ///
  /// In en, this message translates to:
  /// **'All read'**
  String get yoNoticesNone;

  /// No description provided for @yoNoticesUnread.
  ///
  /// In en, this message translates to:
  /// **'{unread} unread'**
  String yoNoticesUnread(int unread);

  /// No description provided for @yoSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get yoSettings;

  /// No description provided for @yoTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get yoTheme;

  /// No description provided for @yoThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get yoThemeLight;

  /// No description provided for @yoThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get yoThemeSystem;

  /// No description provided for @yoThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get yoThemeDark;

  /// No description provided for @yoNotifyCharges.
  ///
  /// In en, this message translates to:
  /// **'Charges and renewal'**
  String get yoNotifyCharges;

  /// No description provided for @yoNotifyEvents.
  ///
  /// In en, this message translates to:
  /// **'New events'**
  String get yoNotifyEvents;

  /// No description provided for @yoNotifyClaude.
  ///
  /// In en, this message translates to:
  /// **'Claude notices'**
  String get yoNotifyClaude;

  /// No description provided for @yoHelp.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get yoHelp;

  /// No description provided for @yoLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave Multitec'**
  String get yoLeave;

  /// No description provided for @yoLeaveNote.
  ///
  /// In en, this message translates to:
  /// **'Takes you to Cancel fee: you keep the paid year.'**
  String get yoLeaveNote;

  /// No description provided for @yoCardMember.
  ///
  /// In en, this message translates to:
  /// **'Multitec member'**
  String get yoCardMember;

  /// No description provided for @yoCardVisitor.
  ///
  /// In en, this message translates to:
  /// **'Visitor'**
  String get yoCardVisitor;

  /// No description provided for @yoCardNumber.
  ///
  /// In en, this message translates to:
  /// **'No. {number}'**
  String yoCardNumber(String number);

  /// No description provided for @yoCardValidUntil.
  ///
  /// In en, this message translates to:
  /// **'Valid until'**
  String get yoCardValidUntil;

  /// No description provided for @yoCardPaid.
  ///
  /// In en, this message translates to:
  /// **'Fee paid'**
  String get yoCardPaid;

  /// No description provided for @seatSentActiveToday.
  ///
  /// In en, this message translates to:
  /// **'Charge of {amount} today.'**
  String seatSentActiveToday(String amount);

  /// No description provided for @seatTierLine.
  ///
  /// In en, this message translates to:
  /// **'{tier} tier'**
  String seatTierLine(String tier);

  /// No description provided for @seatActNotify.
  ///
  /// In en, this message translates to:
  /// **'Notify me when a seat is free'**
  String get seatActNotify;

  /// No description provided for @seatWaitlistDone.
  ///
  /// In en, this message translates to:
  /// **'You will get a notice when an account is free.'**
  String get seatWaitlistDone;

  /// No description provided for @feeUnitPaidDays.
  ///
  /// In en, this message translates to:
  /// **'paid fee days'**
  String get feeUnitPaidDays;

  /// No description provided for @seatManageSentence.
  ///
  /// In en, this message translates to:
  /// **'You keep the seat until {date}. Cancelling takes two steps, without leaving the app.'**
  String seatManageSentence(String date);

  /// No description provided for @seatTimelineRequested.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get seatTimelineRequested;

  /// No description provided for @seatTimelineRequestedSub.
  ///
  /// In en, this message translates to:
  /// **'You asked for the seat.'**
  String get seatTimelineRequestedSub;

  /// No description provided for @seatTimelinePaid.
  ///
  /// In en, this message translates to:
  /// **'Payment confirmed'**
  String get seatTimelinePaid;

  /// No description provided for @seatTimelinePaidSub.
  ///
  /// In en, this message translates to:
  /// **'The first charge went through Stripe.'**
  String get seatTimelinePaidSub;

  /// No description provided for @seatTimelineActive.
  ///
  /// In en, this message translates to:
  /// **'Seat active'**
  String get seatTimelineActive;

  /// No description provided for @seatTimelineActiveSub.
  ///
  /// In en, this message translates to:
  /// **'Your Claude Team account is ready.'**
  String get seatTimelineActiveSub;

  /// No description provided for @seatIndependentTitle.
  ///
  /// In en, this message translates to:
  /// **'It is separate from your fee'**
  String get seatIndependentTitle;

  /// No description provided for @seatIndependentBody.
  ///
  /// In en, this message translates to:
  /// **'If you leave Multitec, the Claude seat is not cancelled by itself. Cancel it here.'**
  String get seatIndependentBody;

  /// No description provided for @seatChangeTierTitle.
  ///
  /// In en, this message translates to:
  /// **'Change tier'**
  String get seatChangeTierTitle;

  /// No description provided for @seatChangeTierBody.
  ///
  /// In en, this message translates to:
  /// **'Cancel and ask for the other tier. You lose the seat if the programme fills up between the two steps.'**
  String get seatChangeTierBody;

  /// No description provided for @cancelAccountCloses.
  ///
  /// In en, this message translates to:
  /// **'After that, your @multitecua.com account and member access close'**
  String get cancelAccountCloses;

  /// No description provided for @cancelNoRefund.
  ///
  /// In en, this message translates to:
  /// **'There is no refund: the year is already paid'**
  String get cancelNoRefund;

  /// No description provided for @cancelClaudeSeparate.
  ///
  /// In en, this message translates to:
  /// **'Your Claude accounts are separate and stay as they are'**
  String get cancelClaudeSeparate;

  /// No description provided for @cancelCanReturn.
  ///
  /// In en, this message translates to:
  /// **'You can become a member again whenever you want'**
  String get cancelCanReturn;

  /// No description provided for @applicationPendingLeft.
  ///
  /// In en, this message translates to:
  /// **'About {hours} h left.'**
  String applicationPendingLeft(int hours);

  /// No description provided for @applicationApprovedHeading.
  ///
  /// In en, this message translates to:
  /// **'Your membership was approved'**
  String get applicationApprovedHeading;

  /// No description provided for @applicationApprovedBody.
  ///
  /// In en, this message translates to:
  /// **'You are now a Multitec member.'**
  String get applicationApprovedBody;

  /// No description provided for @applicationRejectedHeading.
  ///
  /// In en, this message translates to:
  /// **'The board did not approve your membership'**
  String get applicationRejectedHeading;

  /// No description provided for @applicationRejectedBody.
  ///
  /// In en, this message translates to:
  /// **'The payment will go back to your card in about 3 working days.'**
  String get applicationRejectedBody;

  /// No description provided for @applicationRefundedHeading.
  ///
  /// In en, this message translates to:
  /// **'Payment refunded'**
  String get applicationRefundedHeading;

  /// No description provided for @applicationRefundedBody.
  ///
  /// In en, this message translates to:
  /// **'The money went back to your card. You can apply again whenever you want.'**
  String get applicationRefundedBody;

  /// No description provided for @yoApplicationApprovedOn.
  ///
  /// In en, this message translates to:
  /// **'Approved on {date}'**
  String yoApplicationApprovedOn(String date);

  /// No description provided for @yoApplicationRejected.
  ///
  /// In en, this message translates to:
  /// **'Not approved'**
  String get yoApplicationRejected;

  /// No description provided for @yoApplicationRefunded.
  ///
  /// In en, this message translates to:
  /// **'Payment refunded'**
  String get yoApplicationRefunded;

  /// No description provided for @notFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get notFoundTitle;

  /// No description provided for @notFoundHeading.
  ///
  /// In en, this message translates to:
  /// **'The page was not found'**
  String get notFoundHeading;

  /// No description provided for @notFoundBody.
  ///
  /// In en, this message translates to:
  /// **'The page you look for does not exist or was moved.'**
  String get notFoundBody;

  /// No description provided for @notFoundHome.
  ///
  /// In en, this message translates to:
  /// **'Go to the start'**
  String get notFoundHome;

  /// No description provided for @eventGoingShort.
  ///
  /// In en, this message translates to:
  /// **'Signed up'**
  String get eventGoingShort;

  /// No description provided for @seatTimelineTitle.
  ///
  /// In en, this message translates to:
  /// **'Your seat step by step'**
  String get seatTimelineTitle;

  /// No description provided for @cancelHeadingKeeps.
  ///
  /// In en, this message translates to:
  /// **'When your year ends'**
  String get cancelHeadingKeeps;

  /// No description provided for @offlineBannerFresh.
  ///
  /// In en, this message translates to:
  /// **'No connection. Data from a moment ago.'**
  String get offlineBannerFresh;

  /// No description provided for @renewIntroExpiringPlain.
  ///
  /// In en, this message translates to:
  /// **'Your fee expires in {days, plural, =0{less than a day} =1{1 day} other{{days} days}} and has no automatic renewal.'**
  String renewIntroExpiringPlain(int days);

  /// No description provided for @renewNewYearHeader.
  ///
  /// In en, this message translates to:
  /// **'Your new fee'**
  String get renewNewYearHeader;

  /// No description provided for @renewStartsOnPayment.
  ///
  /// In en, this message translates to:
  /// **'The new fee starts on the day you pay.'**
  String get renewStartsOnPayment;

  /// No description provided for @eventMoreInfo.
  ///
  /// In en, this message translates to:
  /// **'See the event'**
  String get eventMoreInfo;

  /// No description provided for @minecraftManageOnWeb.
  ///
  /// In en, this message translates to:
  /// **'Manage my connections'**
  String get minecraftManageOnWeb;

  /// No description provided for @minecraftManageOnWebHint.
  ///
  /// In en, this message translates to:
  /// **'Allowing or removing a connection is done on minecraft.multitecua.com.'**
  String get minecraftManageOnWebHint;

  /// No description provided for @errorResumeInstead.
  ///
  /// In en, this message translates to:
  /// **'Your fee is still running. Turn it back on from Manage fee, without paying again.'**
  String get errorResumeInstead;

  /// The phone API answered 403 not_member: the account is in no member feed
  ///
  /// In en, this message translates to:
  /// **'Your account is not on Multitec\'s member list yet. If you just joined, try again later.'**
  String get errorNotMember;

  /// No description provided for @errorNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'This action is not available here yet.'**
  String get errorNotAvailable;

  /// No description provided for @eventDateRange.
  ///
  /// In en, this message translates to:
  /// **'{from} – {to}'**
  String eventDateRange(String from, String to);

  /// No description provided for @agendaPastTitle.
  ///
  /// In en, this message translates to:
  /// **'Already over'**
  String get agendaPastTitle;

  /// No description provided for @inStripeTitle.
  ///
  /// In en, this message translates to:
  /// **'Finish in Stripe'**
  String get inStripeTitle;

  /// No description provided for @inStripeOpen.
  ///
  /// In en, this message translates to:
  /// **'Open Stripe'**
  String get inStripeOpen;

  /// No description provided for @inStripeNotOpened.
  ///
  /// In en, this message translates to:
  /// **'Did it not open? Tap Open Stripe.'**
  String get inStripeNotOpened;

  /// No description provided for @inStripeCancelFeeBody.
  ///
  /// In en, this message translates to:
  /// **'You confirm the cancellation on the Stripe page, in another tab. Until you confirm it there, your fee still renews.'**
  String get inStripeCancelFeeBody;

  /// No description provided for @inStripeResumeFeeBody.
  ///
  /// In en, this message translates to:
  /// **'You turn renewal back on in the Stripe page, in another tab. Until you confirm it there, your fee does not renew.'**
  String get inStripeResumeFeeBody;

  /// No description provided for @inStripeCancelSeatBody.
  ///
  /// In en, this message translates to:
  /// **'You confirm the cancellation on the Stripe page, in another tab. Until you confirm it there, your seat is still charged.'**
  String get inStripeCancelSeatBody;

  /// No description provided for @inStripeResumeSeatBody.
  ///
  /// In en, this message translates to:
  /// **'You keep the seat by confirming on the Stripe page, in another tab. Until you confirm it there, the seat still ends on the planned date.'**
  String get inStripeResumeSeatBody;

  /// No description provided for @seatCancelIntro.
  ///
  /// In en, this message translates to:
  /// **'Your membership fee does not change. This is what happens with Claude.'**
  String get seatCancelIntro;

  /// No description provided for @seatCancelRowKeeps.
  ///
  /// In en, this message translates to:
  /// **'You keep the seat until {date}.'**
  String seatCancelRowKeeps(String date);

  /// No description provided for @seatCancelRowKeepsDetail.
  ///
  /// In en, this message translates to:
  /// **'The day before the next charge of {amount}.'**
  String seatCancelRowKeepsDetail(String amount);

  /// No description provided for @seatCancelRowKeepsDetailNoAmount.
  ///
  /// In en, this message translates to:
  /// **'The day before the next charge.'**
  String get seatCancelRowKeepsDetailNoAmount;

  /// No description provided for @seatCancelRowCharges.
  ///
  /// In en, this message translates to:
  /// **'There are no more charges.'**
  String get seatCancelRowCharges;

  /// No description provided for @seatCancelRowChargesDetail.
  ///
  /// In en, this message translates to:
  /// **'Nothing is charged on {date}, and what you already paid is not refunded.'**
  String seatCancelRowChargesDetail(String date);

  /// No description provided for @seatCancelRowAccess.
  ///
  /// In en, this message translates to:
  /// **'That day you lose access to the Claude team.'**
  String get seatCancelRowAccess;

  /// No description provided for @seatCancelRowAccessDetail.
  ///
  /// In en, this message translates to:
  /// **'Save what you need before then.'**
  String get seatCancelRowAccessDetail;

  /// No description provided for @seatCancelRowPlan.
  ///
  /// In en, this message translates to:
  /// **'To change plan, cancel and ask for the other one.'**
  String get seatCancelRowPlan;

  /// No description provided for @seatCancelRowPlanDetail.
  ///
  /// In en, this message translates to:
  /// **'If the programme fills up between the two steps, you lose the seat.'**
  String get seatCancelRowPlanDetail;

  /// No description provided for @seatCancelRowFree.
  ///
  /// In en, this message translates to:
  /// **'Your seat becomes free for another member.'**
  String get seatCancelRowFree;

  /// No description provided for @seatCancelRowFreeDetail.
  ///
  /// In en, this message translates to:
  /// **'If you come back, it depends on free seats.'**
  String get seatCancelRowFreeDetail;

  /// No description provided for @seatCancelContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue cancelling'**
  String get seatCancelContinue;

  /// No description provided for @seatCancelRowSeat.
  ///
  /// In en, this message translates to:
  /// **'Seat'**
  String get seatCancelRowSeat;

  /// No description provided for @seatCancelRowUntil.
  ///
  /// In en, this message translates to:
  /// **'You keep the seat until'**
  String get seatCancelRowUntil;

  /// No description provided for @seatCancelPlanName.
  ///
  /// In en, this message translates to:
  /// **'Claude Team {tier}'**
  String seatCancelPlanName(String tier);

  /// No description provided for @seatCancelAfterLabel.
  ///
  /// In en, this message translates to:
  /// **'Afterwards.'**
  String get seatCancelAfterLabel;

  /// No description provided for @seatCancelAfter.
  ///
  /// In en, this message translates to:
  /// **'The seat shows \"Ends on {date}\" on the Planes card, and you can keep it until that day.'**
  String seatCancelAfter(String date);

  /// No description provided for @seatReqMonthly.
  ///
  /// In en, this message translates to:
  /// **'Every month'**
  String get seatReqMonthly;

  /// No description provided for @seatReqFirstNote.
  ///
  /// In en, this message translates to:
  /// **'Charged on the 28th. The first charge is only the part of the month until then. You see it on the payment page before you pay.'**
  String get seatReqFirstNote;

  /// No description provided for @seatReqPriceOnPage.
  ///
  /// In en, this message translates to:
  /// **'The payment page shows the price before you pay.'**
  String get seatReqPriceOnPage;

  /// No description provided for @feePaymentsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Your receipts cannot be shown here right now. They are in Stripe, under Change card.'**
  String get feePaymentsUnavailable;

  /// No description provided for @seatStatusUnknown.
  ///
  /// In en, this message translates to:
  /// **'No data'**
  String get seatStatusUnknown;

  /// No description provided for @plTitle.
  ///
  /// In en, this message translates to:
  /// **'Plans'**
  String get plTitle;

  /// No description provided for @plLede.
  ///
  /// In en, this message translates to:
  /// **'What you pay in Multitec, and when.'**
  String get plLede;

  /// No description provided for @plUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming charges'**
  String get plUpcoming;

  /// No description provided for @plFeeTitle.
  ///
  /// In en, this message translates to:
  /// **'Membership fee'**
  String get plFeeTitle;

  /// No description provided for @plFeeRenewal.
  ///
  /// In en, this message translates to:
  /// **'Automatic renewal, {year}'**
  String plFeeRenewal(String year);

  /// No description provided for @plAgenda.
  ///
  /// In en, this message translates to:
  /// **'Agenda'**
  String get plAgenda;

  /// No description provided for @plAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get plAll;

  /// No description provided for @plSeeEvent.
  ///
  /// In en, this message translates to:
  /// **'See the event'**
  String get plSeeEvent;

  /// No description provided for @plNoNotices.
  ///
  /// In en, this message translates to:
  /// **'No new notices'**
  String get plNoNotices;

  /// No description provided for @plNoNoticesSub.
  ///
  /// In en, this message translates to:
  /// **'What the board posts appears here.'**
  String get plNoNoticesSub;

  /// No description provided for @plChargeThen.
  ///
  /// In en, this message translates to:
  /// **'{workspace}, then on day {day}'**
  String plChargeThen(String workspace, String day);

  /// No description provided for @plChargeDue.
  ///
  /// In en, this message translates to:
  /// **'Claude {tier}, pending'**
  String plChargeDue(String tier);

  /// No description provided for @plChargeDueSub.
  ///
  /// In en, this message translates to:
  /// **'Failed. Stripe tries again in the next few days.'**
  String get plChargeDueSub;

  /// No description provided for @clKicker.
  ///
  /// In en, this message translates to:
  /// **'Claude for members'**
  String get clKicker;

  /// No description provided for @clSellTitle.
  ///
  /// In en, this message translates to:
  /// **'Claude and Claude Code at a member price'**
  String get clSellTitle;

  /// No description provided for @clTierStandard.
  ///
  /// In en, this message translates to:
  /// **'Claude Standard'**
  String get clTierStandard;

  /// No description provided for @clTierPremium.
  ///
  /// In en, this message translates to:
  /// **'Claude Premium'**
  String get clTierPremium;

  /// No description provided for @clTierWordStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get clTierWordStandard;

  /// No description provided for @clTierWordPremium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get clTierWordPremium;

  /// No description provided for @clUsage.
  ///
  /// In en, this message translates to:
  /// **'{times} times the use of Claude Pro'**
  String clUsage(String times);

  /// No description provided for @clUsageSession.
  ///
  /// In en, this message translates to:
  /// **'{times} times the use of Claude Pro per session'**
  String clUsageSession(String times);

  /// No description provided for @clPerMonth.
  ///
  /// In en, this message translates to:
  /// **'a month'**
  String get clPerMonth;

  /// No description provided for @clPerMonthShort.
  ///
  /// In en, this message translates to:
  /// **'{amount}/mo'**
  String clPerMonthShort(String amount);

  /// No description provided for @clChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose my Claude account'**
  String get clChoose;

  /// No description provided for @clSellNote.
  ///
  /// In en, this message translates to:
  /// **'One charge a month, always on the same day. Cancel any time. {free} accounts left.'**
  String clSellNote(String free);

  /// No description provided for @clSellNoteNoCount.
  ///
  /// In en, this message translates to:
  /// **'One charge a month, always on the same day. Cancel any time.'**
  String get clSellNoteNoCount;

  /// No description provided for @clYourAccount.
  ///
  /// In en, this message translates to:
  /// **'Your Claude account'**
  String get clYourAccount;

  /// No description provided for @clYourAccounts.
  ///
  /// In en, this message translates to:
  /// **'Your Claude accounts'**
  String get clYourAccounts;

  /// No description provided for @clRowSub.
  ///
  /// In en, this message translates to:
  /// **'{workspace} · charged on {date}'**
  String clRowSub(String workspace, String date);

  /// No description provided for @clRowSubEnds.
  ///
  /// In en, this message translates to:
  /// **'{workspace} · active until {date}'**
  String clRowSubEnds(String workspace, String date);

  /// No description provided for @clRowSubFailed.
  ///
  /// In en, this message translates to:
  /// **'{workspace} · failed on {date}'**
  String clRowSubFailed(String workspace, String date);

  /// No description provided for @clRowSubRequested.
  ///
  /// In en, this message translates to:
  /// **'{workspace} · set up by hand within 24 h'**
  String clRowSubRequested(String workspace);

  /// No description provided for @clStateActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get clStateActive;

  /// No description provided for @clStateRequested.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get clStateRequested;

  /// No description provided for @clStateFailed.
  ///
  /// In en, this message translates to:
  /// **'Payment failed'**
  String get clStateFailed;

  /// No description provided for @clStateEnds.
  ///
  /// In en, this message translates to:
  /// **'Ends {date}'**
  String clStateEnds(String date);

  /// No description provided for @clStateEndsOn.
  ///
  /// In en, this message translates to:
  /// **'Ends on {date}'**
  String clStateEndsOn(String date);

  /// No description provided for @clNoCharges.
  ///
  /// In en, this message translates to:
  /// **'no charges'**
  String get clNoCharges;

  /// No description provided for @clMonthTotal.
  ///
  /// In en, this message translates to:
  /// **'Total a month'**
  String get clMonthTotal;

  /// No description provided for @clNextOne.
  ///
  /// In en, this message translates to:
  /// **'Next charge: {date}, {amount}.'**
  String clNextOne(String date, String amount);

  /// No description provided for @clNextMany.
  ///
  /// In en, this message translates to:
  /// **'Next charges: {list}.'**
  String clNextMany(String list);

  /// No description provided for @clDateAmount.
  ///
  /// In en, this message translates to:
  /// **'{date}, {amount}'**
  String clDateAmount(String date, String amount);

  /// No description provided for @clAnd.
  ///
  /// In en, this message translates to:
  /// **'and'**
  String get clAnd;

  /// No description provided for @clNoMore.
  ///
  /// In en, this message translates to:
  /// **'The {tier} is not charged again.'**
  String clNoMore(String tier);

  /// No description provided for @clManage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get clManage;

  /// No description provided for @clAdd.
  ///
  /// In en, this message translates to:
  /// **'Add account'**
  String get clAdd;

  /// No description provided for @clFullNote.
  ///
  /// In en, this message translates to:
  /// **'You have an account in each Claude workspace, the most per member.'**
  String get clFullNote;

  /// No description provided for @clFullEndsNote.
  ///
  /// In en, this message translates to:
  /// **'You have an account in each workspace. When the {tier} ends on {date}, you can add another.'**
  String clFullEndsNote(String tier, String date);

  /// No description provided for @clProgrammeFullTitle.
  ///
  /// In en, this message translates to:
  /// **'No accounts are free right now'**
  String get clProgrammeFullTitle;

  /// No description provided for @clProgrammeFullNote.
  ///
  /// In en, this message translates to:
  /// **'No accounts are free right now.'**
  String get clProgrammeFullNote;

  /// No description provided for @clProgrammeFullBodyWaitlist.
  ///
  /// In en, this message translates to:
  /// **'All {total} accounts of the programme are in use. You get a notice when one is free.'**
  String clProgrammeFullBodyWaitlist(String total);

  /// No description provided for @clProgrammeFullBody.
  ///
  /// In en, this message translates to:
  /// **'All {total} accounts of the programme are in use. Check again later.'**
  String clProgrammeFullBody(String total);

  /// No description provided for @clNotifyMe.
  ///
  /// In en, this message translates to:
  /// **'Notify me'**
  String get clNotifyMe;

  /// No description provided for @clNoWorkspaceTitle.
  ///
  /// In en, this message translates to:
  /// **'An account cannot be added right now'**
  String get clNoWorkspaceTitle;

  /// No description provided for @clNoWorkspaceBody.
  ///
  /// In en, this message translates to:
  /// **'The workspace is not ready yet. Nothing was charged. Try again later.'**
  String get clNoWorkspaceBody;

  /// No description provided for @clNoWorkspaceNote.
  ///
  /// In en, this message translates to:
  /// **'No Claude workspace has room right now. Check again later.'**
  String get clNoWorkspaceNote;

  /// No description provided for @clNotMemberNote.
  ///
  /// In en, this message translates to:
  /// **'Claude accounts are for members. Join first.'**
  String get clNotMemberNote;

  /// No description provided for @clSvcSub.
  ///
  /// In en, this message translates to:
  /// **'{tiers} · {amount} a month'**
  String clSvcSub(String tiers, String amount);

  /// No description provided for @clActiveCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 active} other{{count} active}}'**
  String clActiveCount(int count);

  /// No description provided for @clFailedLead.
  ///
  /// In en, this message translates to:
  /// **'Payment failed'**
  String get clFailedLead;

  /// No description provided for @clFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Your {name} account ({amount}) could not be charged on {date}. Change the card and Stripe tries again.'**
  String clFailedBody(String name, String amount, String date);

  /// No description provided for @clChangeCard.
  ///
  /// In en, this message translates to:
  /// **'Change card'**
  String get clChangeCard;

  /// No description provided for @clScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Claude'**
  String get clScreenTitle;

  /// No description provided for @clCountTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Your Claude account} other{{count} Claude accounts}}'**
  String clCountTitle(int count);

  /// No description provided for @clSumActive.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 active} other{{count} active}}'**
  String clSumActive(int count);

  /// No description provided for @clSumRequested.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 requested} other{{count} requested}}'**
  String clSumRequested(int count);

  /// No description provided for @clSumFailed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 with a failed payment} other{{count} with a failed payment}}'**
  String clSumFailed(int count);

  /// No description provided for @clSumEnds.
  ///
  /// In en, this message translates to:
  /// **'1 ends on {date}'**
  String clSumEnds(String date);

  /// No description provided for @clSumEndsMany.
  ///
  /// In en, this message translates to:
  /// **'{count} ending'**
  String clSumEndsMany(String count);

  /// No description provided for @clManageNoteMany.
  ///
  /// In en, this message translates to:
  /// **'One charge per account, each on the day of its workspace.'**
  String get clManageNoteMany;

  /// No description provided for @clManageNoteOne.
  ///
  /// In en, this message translates to:
  /// **'One charge a month, on the day of its workspace.'**
  String get clManageNoteOne;

  /// No description provided for @clAccountsSection.
  ///
  /// In en, this message translates to:
  /// **'Your accounts ({count})'**
  String clAccountsSection(String count);

  /// No description provided for @clAccountSection.
  ///
  /// In en, this message translates to:
  /// **'Your account'**
  String get clAccountSection;

  /// No description provided for @clCardWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Workspace {workspace}, charges on day {day}'**
  String clCardWorkspace(String workspace, String day);

  /// No description provided for @clCardWorkspaceNoDay.
  ///
  /// In en, this message translates to:
  /// **'Workspace {workspace}'**
  String clCardWorkspaceNoDay(String workspace);

  /// No description provided for @clPrice.
  ///
  /// In en, this message translates to:
  /// **'Monthly price'**
  String get clPrice;

  /// No description provided for @clNextCharge.
  ///
  /// In en, this message translates to:
  /// **'Next charge'**
  String get clNextCharge;

  /// No description provided for @clCard.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get clCard;

  /// No description provided for @clLastDay.
  ///
  /// In en, this message translates to:
  /// **'Last day'**
  String get clLastDay;

  /// No description provided for @clNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get clNone;

  /// No description provided for @clAmountDue.
  ///
  /// In en, this message translates to:
  /// **'Still to pay'**
  String get clAmountDue;

  /// No description provided for @clSetup.
  ///
  /// In en, this message translates to:
  /// **'Set up'**
  String get clSetup;

  /// No description provided for @clSetupValue.
  ///
  /// In en, this message translates to:
  /// **'By hand, within 24 h'**
  String get clSetupValue;

  /// No description provided for @clInviteLead.
  ///
  /// In en, this message translates to:
  /// **'You get an invitation at your @multitecua.com address.'**
  String get clInviteLead;

  /// No description provided for @clInviteText.
  ///
  /// In en, this message translates to:
  /// **'When you join, choose «Keep both accounts».'**
  String get clInviteText;

  /// No description provided for @clCardReceipts.
  ///
  /// In en, this message translates to:
  /// **'Card and receipts'**
  String get clCardReceipts;

  /// No description provided for @clReceipts.
  ///
  /// In en, this message translates to:
  /// **'Receipts'**
  String get clReceipts;

  /// No description provided for @clCancelThis.
  ///
  /// In en, this message translates to:
  /// **'Cancel this account'**
  String get clCancelThis;

  /// No description provided for @clResume.
  ///
  /// In en, this message translates to:
  /// **'Reactivate'**
  String get clResume;

  /// No description provided for @clAddAnother.
  ///
  /// In en, this message translates to:
  /// **'Add another account'**
  String get clAddAnother;

  /// No description provided for @clAddAnotherSub.
  ///
  /// In en, this message translates to:
  /// **'Standard {standard} or Premium {premium} a month, with its own charge.'**
  String clAddAnotherSub(String standard, String premium);

  /// No description provided for @clAddBlockedEnds.
  ///
  /// In en, this message translates to:
  /// **'You have one in each workspace. When the {tier} ends on {date}, you can add another.'**
  String clAddBlockedEnds(String tier, String date);

  /// No description provided for @clAddBlockedFull.
  ///
  /// In en, this message translates to:
  /// **'You have one in each workspace, the most per member.'**
  String get clAddBlockedFull;

  /// No description provided for @clInfoSeparateLead.
  ///
  /// In en, this message translates to:
  /// **'Each account is a separate subscription.'**
  String get clInfoSeparateLead;

  /// No description provided for @clInfoSeparateText.
  ///
  /// In en, this message translates to:
  /// **'You can change the card, see the receipts or cancel one without touching the other.'**
  String get clInfoSeparateText;

  /// No description provided for @clInfoUpgradeLead.
  ///
  /// In en, this message translates to:
  /// **'To move from Standard to Premium:'**
  String get clInfoUpgradeLead;

  /// No description provided for @clInfoUpgradeText.
  ///
  /// In en, this message translates to:
  /// **'cancel the Standard. When it ends, add a Premium. It is another account, without the chats of the old one.'**
  String get clInfoUpgradeText;

  /// No description provided for @clCancelConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel your {name}?'**
  String clCancelConfirmTitle(String name);

  /// No description provided for @clCancelConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'It is not charged again. You keep it until {date}. Your other accounts do not change.'**
  String clCancelConfirmBody(String date);

  /// No description provided for @clCancelConfirmBodyNoDate.
  ///
  /// In en, this message translates to:
  /// **'It is not charged again. Your other accounts do not change.'**
  String get clCancelConfirmBodyNoDate;

  /// No description provided for @clKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get clKeep;

  /// No description provided for @clCancelledSnack.
  ///
  /// In en, this message translates to:
  /// **'Cancelled. You keep it until {date}.'**
  String clCancelledSnack(String date);

  /// No description provided for @clCancelledSnackNoDate.
  ///
  /// In en, this message translates to:
  /// **'Cancelled.'**
  String get clCancelledSnackNoDate;

  /// No description provided for @clResumedSnack.
  ///
  /// In en, this message translates to:
  /// **'Reactivated. It is charged as before.'**
  String get clResumedSnack;

  /// No description provided for @clChooseTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your account'**
  String get clChooseTitle;

  /// No description provided for @clChooseLede.
  ///
  /// In en, this message translates to:
  /// **'Both include Claude and Claude Code with your Multitec address. Only how much you can use it changes.'**
  String get clChooseLede;

  /// No description provided for @clAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add another account'**
  String get clAddTitle;

  /// No description provided for @clAddLede.
  ///
  /// In en, this message translates to:
  /// **'You already have one. The new one goes to the workspace {workspace}, which charges on day {day}, with its own charge.'**
  String clAddLede(String workspace, String day);

  /// No description provided for @clNewType.
  ///
  /// In en, this message translates to:
  /// **'Type of the new account'**
  String get clNewType;

  /// No description provided for @clCodeIncluded.
  ///
  /// In en, this message translates to:
  /// **'Claude Code included'**
  String get clCodeIncluded;

  /// No description provided for @clDailyUse.
  ///
  /// In en, this message translates to:
  /// **'For daily, moderate use'**
  String get clDailyUse;

  /// No description provided for @clListPrice.
  ///
  /// In en, this message translates to:
  /// **'{list} if you bought it yourself: you pay {pct} less'**
  String clListPrice(String list, String pct);

  /// No description provided for @clMoreUse.
  ///
  /// In en, this message translates to:
  /// **'More use'**
  String get clMoreUse;

  /// No description provided for @clContinueSeats.
  ///
  /// In en, this message translates to:
  /// **'Continue on claude.multitecua.com'**
  String get clContinueSeats;

  /// No description provided for @clSeatsNote.
  ///
  /// In en, this message translates to:
  /// **'There you pick {tier} again and pay {amount} with Stripe.'**
  String clSeatsNote(String tier, String amount);

  /// No description provided for @clSeatsNoteAdd.
  ///
  /// In en, this message translates to:
  /// **'There you pick {tier} again and pay {amount} with Stripe. Your {current} account does not change.'**
  String clSeatsNoteAdd(String tier, String amount, String current);

  /// No description provided for @clPayToday.
  ///
  /// In en, this message translates to:
  /// **'You pay today'**
  String get clPayToday;

  /// No description provided for @clFreeUntil.
  ///
  /// In en, this message translates to:
  /// **'Free until {date}'**
  String clFreeUntil(String date);

  /// No description provided for @clUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get clUnavailable;

  /// No description provided for @clWhatYouPay.
  ///
  /// In en, this message translates to:
  /// **'What you pay'**
  String get clWhatYouPay;

  /// No description provided for @clTodayRange.
  ///
  /// In en, this message translates to:
  /// **'Today, {from} to {to}'**
  String clTodayRange(String from, String to);

  /// No description provided for @clAfterEvery.
  ///
  /// In en, this message translates to:
  /// **'Then on day {day} each month (the day of your workspace, {workspace})'**
  String clAfterEvery(String day, String workspace);

  /// No description provided for @clCancelRow.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get clCancelRow;

  /// No description provided for @clCancelAnytime.
  ///
  /// In en, this message translates to:
  /// **'Any time'**
  String get clCancelAnytime;

  /// No description provided for @clSetupNote.
  ///
  /// In en, this message translates to:
  /// **'The account is set up by hand within 24 hours. {free} accounts left.'**
  String clSetupNote(String free);

  /// No description provided for @clYourTotal.
  ///
  /// In en, this message translates to:
  /// **'Your total a month'**
  String get clYourTotal;

  /// No description provided for @clNowTotal.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get clNowTotal;

  /// No description provided for @clNowOnDay.
  ///
  /// In en, this message translates to:
  /// **'Now, on day {day}'**
  String clNowOnDay(String day);

  /// No description provided for @clWithNew.
  ///
  /// In en, this message translates to:
  /// **'With the new account'**
  String get clWithNew;

  /// No description provided for @clTodayOnlyNew.
  ///
  /// In en, this message translates to:
  /// **'Today you pay only the new one, {from} to {to}'**
  String clTodayOnlyNew(String from, String to);

  /// No description provided for @clAfterNew.
  ///
  /// In en, this message translates to:
  /// **'Then the new one on day {day}'**
  String clAfterNew(String day);

  /// No description provided for @clBefore.
  ///
  /// In en, this message translates to:
  /// **'Before you add it'**
  String get clBefore;

  /// No description provided for @clB1Title.
  ///
  /// In en, this message translates to:
  /// **'Same address, separate accounts'**
  String get clB1Title;

  /// No description provided for @clB1Sub.
  ///
  /// In en, this message translates to:
  /// **'You switch workspace from your account menu in Claude.'**
  String get clB1Sub;

  /// No description provided for @clB2Title.
  ///
  /// In en, this message translates to:
  /// **'When you join, choose «Keep both accounts»'**
  String get clB2Title;

  /// No description provided for @clB2Sub.
  ///
  /// In en, this message translates to:
  /// **'The other option deletes your personal Claude account.'**
  String get clB2Sub;

  /// No description provided for @clB3Title.
  ///
  /// In en, this message translates to:
  /// **'Separate chats and projects'**
  String get clB3Title;

  /// No description provided for @clB3Sub.
  ///
  /// In en, this message translates to:
  /// **'What you do in one account does not appear in the other.'**
  String get clB3Sub;

  /// No description provided for @clCheckoutOpened.
  ///
  /// In en, this message translates to:
  /// **'Finish the payment in Stripe and come back here.'**
  String get clCheckoutOpened;

  /// No description provided for @clCannotChoose.
  ///
  /// In en, this message translates to:
  /// **'An account cannot be requested.'**
  String get clCannotChoose;

  /// No description provided for @clCannotAdd.
  ///
  /// In en, this message translates to:
  /// **'Another account cannot be added.'**
  String get clCannotAdd;

  /// No description provided for @svTitle.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get svTitle;

  /// No description provided for @svLede.
  ///
  /// In en, this message translates to:
  /// **'Everything you have as a member, in one place.'**
  String get svLede;

  /// No description provided for @svSearch.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Search 1 service} other{Search {count} services}}'**
  String svSearch(int count);

  /// No description provided for @svSearchPlain.
  ///
  /// In en, this message translates to:
  /// **'Search services'**
  String get svSearchPlain;

  /// No description provided for @svAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get svAll;

  /// No description provided for @svChipMultitec.
  ///
  /// In en, this message translates to:
  /// **'Multitec'**
  String get svChipMultitec;

  /// No description provided for @svChipGoogle.
  ///
  /// In en, this message translates to:
  /// **'Google'**
  String get svChipGoogle;

  /// No description provided for @svChipCommunity.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get svChipCommunity;

  /// No description provided for @svGroupSubs.
  ///
  /// In en, this message translates to:
  /// **'Your subscriptions'**
  String get svGroupSubs;

  /// No description provided for @svGroupMultitec.
  ///
  /// In en, this message translates to:
  /// **'Multitec services'**
  String get svGroupMultitec;

  /// No description provided for @svGroupGoogle.
  ///
  /// In en, this message translates to:
  /// **'Google Workspace'**
  String get svGroupGoogle;

  /// No description provided for @svGroupCommunity.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get svGroupCommunity;

  /// No description provided for @svGroupBoard.
  ///
  /// In en, this message translates to:
  /// **'Board'**
  String get svGroupBoard;

  /// No description provided for @svFeeSub.
  ///
  /// In en, this message translates to:
  /// **'Active until {date}'**
  String svFeeSub(String date);

  /// No description provided for @svFeeSubNone.
  ///
  /// In en, this message translates to:
  /// **'Become a member'**
  String get svFeeSubNone;

  /// No description provided for @svNoResults.
  ///
  /// In en, this message translates to:
  /// **'No service matches'**
  String get svNoResults;

  /// No description provided for @svMinecraftOnline.
  ///
  /// In en, this message translates to:
  /// **'Online, {count} players'**
  String svMinecraftOnline(String count);

  /// No description provided for @svMinecraftOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline now'**
  String get svMinecraftOffline;

  /// No description provided for @svMinecraftSub.
  ///
  /// In en, this message translates to:
  /// **'The association\'s server'**
  String get svMinecraftSub;

  /// No description provided for @svBooksCount.
  ///
  /// In en, this message translates to:
  /// **'{count} books to read'**
  String svBooksCount(String count);

  /// No description provided for @svBooksSub.
  ///
  /// In en, this message translates to:
  /// **'Books to read'**
  String get svBooksSub;

  /// No description provided for @svInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Multitec info'**
  String get svInfoTitle;

  /// No description provided for @svInfoSub.
  ///
  /// In en, this message translates to:
  /// **'Guides and documents for members'**
  String get svInfoSub;

  /// No description provided for @svPortalTitle.
  ///
  /// In en, this message translates to:
  /// **'Member portal'**
  String get svPortalTitle;

  /// No description provided for @svPortalSub.
  ///
  /// In en, this message translates to:
  /// **'The classic member panel'**
  String get svPortalSub;

  /// No description provided for @svMailTitle.
  ///
  /// In en, this message translates to:
  /// **'Mail'**
  String get svMailTitle;

  /// No description provided for @svMailSub.
  ///
  /// In en, this message translates to:
  /// **'Your @multitecua.com account'**
  String get svMailSub;

  /// No description provided for @svCalendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get svCalendarTitle;

  /// No description provided for @svCalendarSub.
  ///
  /// In en, this message translates to:
  /// **'Events and meetings'**
  String get svCalendarSub;

  /// No description provided for @svDriveTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Drive'**
  String get svDriveTitle;

  /// No description provided for @svDriveSub.
  ///
  /// In en, this message translates to:
  /// **'1 TB with your @multitecua.com account'**
  String get svDriveSub;

  /// No description provided for @svChatTitle.
  ///
  /// In en, this message translates to:
  /// **'Google Chat'**
  String get svChatTitle;

  /// No description provided for @svChatSub.
  ///
  /// In en, this message translates to:
  /// **'The association\'s chat'**
  String get svChatSub;

  /// No description provided for @svDirectoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Member directory'**
  String get svDirectoryTitle;

  /// No description provided for @svDirectorySub.
  ///
  /// In en, this message translates to:
  /// **'Who is who in Multitec'**
  String get svDirectorySub;

  /// No description provided for @svDiscordOnline.
  ///
  /// In en, this message translates to:
  /// **'{count} online · voice and channels'**
  String svDiscordOnline(String count);

  /// No description provided for @svDiscordSub.
  ///
  /// In en, this message translates to:
  /// **'Voice and channels'**
  String get svDiscordSub;

  /// No description provided for @svWebSub.
  ///
  /// In en, this message translates to:
  /// **'The public website and the agenda'**
  String get svWebSub;

  /// No description provided for @svClaudeBoardTitle.
  ///
  /// In en, this message translates to:
  /// **'Claude: board view'**
  String get svClaudeBoardTitle;

  /// No description provided for @svClaudeBoardSub.
  ///
  /// In en, this message translates to:
  /// **'Free accounts and requests'**
  String get svClaudeBoardSub;

  /// No description provided for @svCmsTitle.
  ///
  /// In en, this message translates to:
  /// **'Website editor'**
  String get svCmsTitle;

  /// No description provided for @svCmsSub.
  ///
  /// In en, this message translates to:
  /// **'Content of multitecua.com'**
  String get svCmsSub;

  /// No description provided for @svLibraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get svLibraryTitle;

  /// No description provided for @yoMemberKicker.
  ///
  /// In en, this message translates to:
  /// **'Multitec member'**
  String get yoMemberKicker;

  /// No description provided for @yoChangePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get yoChangePhoto;

  /// No description provided for @yoChangePhotoSub.
  ///
  /// In en, this message translates to:
  /// **'Opens your Google account'**
  String get yoChangePhotoSub;

  /// No description provided for @yoNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Member no.'**
  String get yoNumberLabel;

  /// No description provided for @yoNotifyChargesSub.
  ///
  /// In en, this message translates to:
  /// **'Before each charge and if a payment fails.'**
  String get yoNotifyChargesSub;

  /// No description provided for @yoNotifyEventsSub.
  ///
  /// In en, this message translates to:
  /// **'When an event is added to the agenda.'**
  String get yoNotifyEventsSub;

  /// No description provided for @yoNotifyClaudeSub.
  ///
  /// In en, this message translates to:
  /// **'New, cancelled and changed accounts.'**
  String get yoNotifyClaudeSub;

  /// No description provided for @yoAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get yoAppearance;

  /// No description provided for @yoLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get yoLanguage;

  /// No description provided for @yoAccountSection.
  ///
  /// In en, this message translates to:
  /// **'Your account'**
  String get yoAccountSection;

  /// No description provided for @yoPayments.
  ///
  /// In en, this message translates to:
  /// **'My payments'**
  String get yoPayments;

  /// No description provided for @yoPaymentsSub.
  ///
  /// In en, this message translates to:
  /// **'Your fee and its receipts'**
  String get yoPaymentsSub;

  /// No description provided for @yoApplicationTitle.
  ///
  /// In en, this message translates to:
  /// **'My application'**
  String get yoApplicationTitle;

  /// No description provided for @yoHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Help and ideas'**
  String get yoHelpTitle;

  /// No description provided for @yoHelpSub.
  ///
  /// In en, this message translates to:
  /// **'Report a problem or suggest an idea'**
  String get yoHelpSub;

  /// No description provided for @yoSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get yoSignOut;

  /// No description provided for @yoSignOutSub.
  ///
  /// In en, this message translates to:
  /// **'You leave the app on this device'**
  String get yoSignOutSub;

  /// No description provided for @yoLeaveNote2.
  ///
  /// In en, this message translates to:
  /// **'Takes you to Cancel fee. You keep the days already paid.'**
  String get yoLeaveNote2;

  /// No description provided for @yoLeaveCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave the association'**
  String get yoLeaveCardTitle;

  /// No description provided for @phNoPhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'No profile photo'**
  String get phNoPhotoTitle;

  /// No description provided for @phPhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'Your profile photo'**
  String get phPhotoTitle;

  /// No description provided for @phBody.
  ///
  /// In en, this message translates to:
  /// **'The app uses the photo of your @multitecua.com Google account. When you change it there, it shows here by itself.'**
  String get phBody;

  /// No description provided for @phButton.
  ///
  /// In en, this message translates to:
  /// **'Change photo in Google'**
  String get phButton;

  /// No description provided for @phNote.
  ///
  /// In en, this message translates to:
  /// **'Opens myaccount.google.com, outside the app.'**
  String get phNote;

  /// No description provided for @phClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get phClose;

  /// No description provided for @avatarLabel.
  ///
  /// In en, this message translates to:
  /// **'Your profile: {name}'**
  String avatarLabel(String name);

  /// No description provided for @railMember.
  ///
  /// In en, this message translates to:
  /// **'Member no. {number}'**
  String railMember(String number);

  /// No description provided for @navNotices.
  ///
  /// In en, this message translates to:
  /// **'Notices'**
  String get navNotices;

  /// No description provided for @clFullNoteMember.
  ///
  /// In en, this message translates to:
  /// **'You are already in every Claude workspace, so none is left for another account.'**
  String get clFullNoteMember;

  /// No description provided for @hlBody.
  ///
  /// In en, this message translates to:
  /// **'Tell the board about a fault or an idea. Your mail app opens with the message ready.'**
  String get hlBody;

  /// No description provided for @hlMail.
  ///
  /// In en, this message translates to:
  /// **'Write to the board'**
  String get hlMail;

  /// No description provided for @hlGuides.
  ///
  /// In en, this message translates to:
  /// **'See the member guides'**
  String get hlGuides;

  /// No description provided for @mcVisitorTitle.
  ///
  /// In en, this message translates to:
  /// **'Minecraft is for members.'**
  String get mcVisitorTitle;

  /// No description provided for @mcVisitorBody.
  ///
  /// In en, this message translates to:
  /// **'Become a member to play on the association\'s server.'**
  String get mcVisitorBody;

  /// No description provided for @mcNoAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'You have not allowed any connection yet.'**
  String get mcNoAccessTitle;

  /// No description provided for @mcNoAccessBody.
  ///
  /// In en, this message translates to:
  /// **'Do it on minecraft.multitecua.com so you can play.'**
  String get mcNoAccessBody;

  /// No description provided for @mcNoAccessBodyApp.
  ///
  /// In en, this message translates to:
  /// **'Allow your current IP to play from here.'**
  String get mcNoAccessBodyApp;

  /// No description provided for @yoCardNoName.
  ///
  /// In en, this message translates to:
  /// **'Not a member yet'**
  String get yoCardNoName;

  /// No description provided for @plYourPlans.
  ///
  /// In en, this message translates to:
  /// **'Your plans'**
  String get plYourPlans;

  /// No description provided for @agendaLede.
  ///
  /// In en, this message translates to:
  /// **'Events, workshops and meetups of Multitec.'**
  String get agendaLede;

  /// No description provided for @noticesLede.
  ///
  /// In en, this message translates to:
  /// **'Charges, events and board notices.'**
  String get noticesLede;

  /// No description provided for @yoLede.
  ///
  /// In en, this message translates to:
  /// **'Your card, your notices and your account.'**
  String get yoLede;

  /// No description provided for @yoThemeSub.
  ///
  /// In en, this message translates to:
  /// **'System follows your computer\'s mode.'**
  String get yoThemeSub;

  /// No description provided for @yoLanguageSub.
  ///
  /// In en, this message translates to:
  /// **'The app\'s, not the browser\'s.'**
  String get yoLanguageSub;

  /// No description provided for @agendaUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get agendaUpcoming;

  /// No description provided for @agendaPast.
  ///
  /// In en, this message translates to:
  /// **'Already happened'**
  String get agendaPast;

  /// No description provided for @eventWhen.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get eventWhen;

  /// No description provided for @eventWhere.
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get eventWhere;

  /// No description provided for @eventPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get eventPrice;

  /// No description provided for @eventAttending.
  ///
  /// In en, this message translates to:
  /// **'Going'**
  String get eventAttending;

  /// No description provided for @juntaNoPending.
  ///
  /// In en, this message translates to:
  /// **'No sign-ups to approve. When one comes in, you review it here.'**
  String get juntaNoPending;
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
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
