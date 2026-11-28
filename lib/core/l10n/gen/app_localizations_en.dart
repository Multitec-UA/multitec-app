// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get home => 'Home';

  @override
  String get genericError => 'Something went wrong.';

  @override
  String get errorNetworkGeneric =>
      'Connection error. Check your internet connection.';

  @override
  String get errorTimeoutGeneric => 'The request timed out. Please try again.';

  @override
  String get errorPermissionGeneric => 'Permission denied.';

  @override
  String get errorLocationGeneric => 'Location service is unavailable.';

  @override
  String get errorAuthenticationGeneric =>
      'There was an authentication problem.';

  @override
  String get errorEmailAlreadyInUse => 'Email is already in use.';

  @override
  String get errorInvalidCredentials => 'Invalid credentials.';

  @override
  String get errorWeakPassword => 'The password is too weak.';

  @override
  String get errorUserNotFound => 'User not found.';

  @override
  String get errorWrongPassword => 'Incorrect password.';

  @override
  String get errorDomainNotAllowed =>
      'Only accounts @multitecua.com can access.';

  @override
  String get errorNetworkBadCertificate =>
      'Secure connection failed (SSL certificate error).';

  @override
  String get errorHttp400BadRequest => 'Bad request.';

  @override
  String get errorHttp401Unauthorized => 'Unauthorized.';

  @override
  String get errorHttp403Forbidden => 'Forbidden.';

  @override
  String get errorHttp404NotFound => 'Resource not found.';

  @override
  String get errorHttp409Conflict => 'Conflict while processing the request.';

  @override
  String get errorHttp429TooManyRequests =>
      'Too many requests. Please try again later.';

  @override
  String get errorHttp5xxServer => 'Server error. Please try again later.';

  @override
  String get joinedSchedulesNetworkError =>
      'Couldn\'t fetch your events due to a connection error';

  @override
  String get joinedSchedulesTimeoutError =>
      'Couldn\'t fetch your events because it took too long';

  @override
  String get signInNetworkError =>
      'Couldn\'t sign in due to a connection error';

  @override
  String get signInTimeoutError => 'Couldn\'t sign in because it took too long';

  @override
  String get details => 'Details';

  @override
  String get date => 'Date';

  @override
  String get time => 'Time';

  @override
  String get location => 'Location';

  @override
  String get attendees => 'Attendees';

  @override
  String get joinEvent => 'Join Event';

  @override
  String get leaveEvent => 'Leave Event';

  @override
  String get joinActivity => 'Join Activity';

  @override
  String get leaveActivity => 'Leave Activity';

  @override
  String welcomeUser(Object name) {
    return 'Welcome, $name!';
  }

  @override
  String get homeUpcomingSectionTitle => 'Upcoming events and activities';

  @override
  String get homeQuickActionsSectionTitle => 'Quick actions';

  @override
  String get joinedSchedulesTitle => 'My activities and events';

  @override
  String get joinedSchedulesEmptyTitle =>
      'You haven\'t joined any event or activity';

  @override
  String get joinedSchedulesEmptySubtitle =>
      'Explore available events and activities to join';

  @override
  String get listErrorTitle => 'Load error';

  @override
  String get retry => 'Retry';

  @override
  String get scheduleEmptyTitle => 'No upcoming events';

  @override
  String get scheduleEmptySubtitle =>
      'Come back later to see new events and activities';

  @override
  String get scheduleLoadError => 'Failed to load events';

  @override
  String get seeMore => 'See more';

  @override
  String get events => 'events';

  @override
  String get developerSectionTitle => 'Developer';

  @override
  String get developerClearDbTitle => 'Clear database';

  @override
  String get developerClearDbSubtitle => 'Delete local data';

  @override
  String get signInWelcomeTitle => 'Welcome to Multitec';

  @override
  String get signInWelcomeDescription =>
      'Sign in to access the Multitec UA community';

  @override
  String get domainRestrictionNotice => '@multitecua.com accounts only';

  @override
  String get signInWithGoogle => 'Sign in with Google';

  @override
  String get signInHelpContent =>
      'You must use a Google account with the @multitecua.com domain.\n\nIf you need access, contact your coordinator or support.';

  @override
  String get understood => 'Got it';

  @override
  String get needHelpQuestion => 'Need help?';

  @override
  String get reportSentSuccess => 'Report sent successfully';

  @override
  String get sending => 'Sending…';

  @override
  String get sendReport => 'Send report';

  @override
  String get noItemsAvailable => 'No items available';

  @override
  String get eventDetailsTitle => 'Event Details';

  @override
  String get activityDetailsTitle => 'Activity Details';

  @override
  String get eventInfoSectionTitle => 'Event Information';

  @override
  String get participationSectionTitle => 'Participation';

  @override
  String get registeredPeople => 'Registered people';

  @override
  String get scheduleTabEvents => 'Events';

  @override
  String get scheduleTabActivities => 'Activities';

  @override
  String get quickActionsEventsTitle => 'Events';

  @override
  String get quickActionsEventsSubtitle => 'See events';

  @override
  String get quickActionsActivitiesTitle => 'Activities';

  @override
  String get quickActionsActivitiesSubtitle => 'See activities';

  @override
  String get quickActionsSavedTitle => 'My saved';

  @override
  String get quickActionsSavedSubtitle => 'Saved events and activities';

  @override
  String get confirm => 'Confirm';

  @override
  String get cancel => 'Cancel';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutDialogTitle => 'Sign out';

  @override
  String get signOutDialogContent => 'Are you sure you want to sign out?';

  @override
  String get signOutConfirm => 'Sign out';

  @override
  String get privacyPolicyPrefix => 'By continuing you accept our ';

  @override
  String get privacyPolicyLinkText => 'privacy policy';

  @override
  String get privacyPolicySuffix => '.';

  @override
  String get privacyPolicyUrl => 'https://www.google.com';

  @override
  String get loadMoreError => 'Failed to load more items';

  @override
  String get languageTitle => 'Language';

  @override
  String get themeSystemTitle => 'System theme';

  @override
  String get themeSystemSubtitle => 'Follow device settings';

  @override
  String get themeLightTitle => 'Light theme';

  @override
  String get helpAndFeedbackTitle => 'Help & Feedback';

  @override
  String get contactDeveloperTitle => 'Contact the developer';

  @override
  String get contactDeveloperSubtitle =>
      'Invite for a virtual coffee and get in touch';

  @override
  String get contactDeveloperEmailSubject => 'I invite you to a coffee';

  @override
  String get contactDeveloperEmailBody =>
      'Hello,\n\nI would like to invite you to a virtual coffee to chat about Multitec UA and get in touch.\n\nLooking forward to your response!\n\nBest, [ Your Name ]';

  @override
  String get reportBugTitle => 'Report a bug / Suggest a feature';

  @override
  String get reportBugSubtitle => 'Send bug reports or request new features';

  @override
  String get reportBugEmailSubject => 'Bug report or feature request';

  @override
  String get reportBugEmailBody =>
      'Hi,\n\nI found an issue in Multitec UA I\'d like to report. Here are the details:\n[Brief description of the bug or issue]\n\nDevice and OS version:\n[Device info and OS version]\n\nOr,\n\nI have an idea for a new feature that could be great for Multitec UA:\n[Feature description]\n\nThanks for your attention.\n\nBest, [ Your Name ]';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsPreferencesTitle => 'Preferences';

  @override
  String get settingsHelpTitle => 'Help';

  @override
  String get settingsAccountTitle => 'Account';

  @override
  String get helpAndFeedbackSubtitle => 'Get help and send feedback';

  @override
  String get profileMySchedulesSectionTitle => 'My activities and events';

  @override
  String get profileMySchedulesTitle => 'My activities and events';

  @override
  String get profileMySchedulesSubtitle => 'View saved';

  @override
  String get profileSettingsSectionTitle => 'Settings';

  @override
  String get profileSettingsTitle => 'Settings';

  @override
  String get profileSettingsSubtitle => 'Theme, language and more';

  @override
  String get languageSpanish => 'Spanish';

  @override
  String get languageEnglish => 'English';

  @override
  String get subTabTitle => 'Subscriptions';

  @override
  String get subTitleMembership => 'Member fee';

  @override
  String get subTitleClaude => 'Claude Team';

  @override
  String get subStateActive => 'Up to date';

  @override
  String get subStateExpiring => 'Expires soon';

  @override
  String get subStateExpired => 'Expired';

  @override
  String get subStatePending => 'Pending approval';

  @override
  String get subStateNoAutoRenew => 'No automatic renewal';

  @override
  String get subStateNotMember => 'Not a member';

  @override
  String subActiveSentence(String date) {
    return 'Your fee is paid until $date.';
  }

  @override
  String subExpiringSentence(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'You have $days days left. Renew now and you lose no days.',
      one: 'You have 1 day left. Renew now and you lose no days.',
      zero: 'Your fee expires today. Renew now and you lose no days.',
    );
    return '$_temp0';
  }

  @override
  String subExpiredSentence(String date) {
    return 'Your fee expired on $date. Renew it to use the services again.';
  }

  @override
  String get subPendingSentence =>
      'Paid. The board approves your membership within 48 hours.';

  @override
  String subNoAutoRenewSentence(String date) {
    return 'Your fee is paid until $date and will not renew by itself.';
  }

  @override
  String get subNotMemberSentence =>
      'Join for 12 € a year and become part of Multitec.';

  @override
  String subDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
      zero: 'Today',
    );
    return '$_temp0';
  }

  @override
  String get subPaidUntil => 'Paid until';

  @override
  String get subNextCharge => 'Next charge';

  @override
  String get subLastPayment => 'Last payment';

  @override
  String subMemberNumber(int number) {
    return 'Member no. $number';
  }

  @override
  String get subActionRenew => 'Renew';

  @override
  String get subActionPay => 'Pay';

  @override
  String get subActionJoin => 'Become a member';

  @override
  String get subActionManageCard => 'Change card';

  @override
  String get subActionInvoices => 'See invoices';

  @override
  String get subActionCancel => 'Cancel subscription';

  @override
  String get subActionConfirmCancel => 'Yes, cancel';

  @override
  String get subActionKeep => 'Keep my fee';

  @override
  String get subActionRequestSeat => 'Request a seat';

  @override
  String get subActionCancelSeat => 'Cancel my seat';

  @override
  String get subActionChangeTier => 'Change plan';

  @override
  String get subRenewNoLoss =>
      'You lose no days: the new year starts when the current one ends.';

  @override
  String subRenewNewDate(String date) {
    return 'It will be paid until $date.';
  }

  @override
  String subRenewAmount(String amount) {
    return 'You pay $amount today.';
  }

  @override
  String subRenewKeeps(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Your $days remaining days are kept.',
      one: 'Your remaining day is kept.',
    );
    return '$_temp0';
  }

  @override
  String get subCancelTitle => 'Before you cancel';

  @override
  String subCancelAccessUntil(String date) {
    return 'You stay a member until $date.';
  }

  @override
  String get subCancelKept => 'Until then you keep';

  @override
  String get subCancelLost => 'After that you lose';

  @override
  String get subCancelUnaffected => 'Does not change';

  @override
  String get subCancelSeatSeparate =>
      'Your Claude seat is a separate subscription and is not cancelled.';

  @override
  String get subBenefitMemberAccess => 'Member access';

  @override
  String get subBenefitWorkspace => 'Your @multitecua.com account';

  @override
  String get subBenefitDrive => 'Your Drive files';

  @override
  String get subBenefitEvents => 'Member events';

  @override
  String get subBenefitClaudeSeat => 'Your Claude seat';

  @override
  String get subClaudeStateNone => 'No seat';

  @override
  String get subClaudeStateRequested => 'Requested';

  @override
  String get subClaudeStateActive => 'Active';

  @override
  String get subClaudeStateCancelling => 'Cancelling';

  @override
  String get subClaudeStateCancelled => 'Cancelled';

  @override
  String get subClaudeTierStandard => 'Standard';

  @override
  String get subClaudeTierPremium => 'Premium';

  @override
  String subClaudeNextCharge(String date) {
    return 'Next charge on the 28th: $date';
  }

  @override
  String subClaudeCapacity(int free, int total) {
    return '$free of $total seats free';
  }

  @override
  String get subClaudeFull => 'No seats are free.';

  @override
  String subClaudePerMonth(String amount) {
    return '$amount a month';
  }

  @override
  String subClaudeCancellingUntil(String date) {
    return 'Your seat works until $date.';
  }

  @override
  String get subClaudeNoneSentence => 'Request a seat and start today.';

  @override
  String subUpdatedAgo(int minutes) {
    return 'Updated $minutes min ago';
  }

  @override
  String get subStaleNotice => 'Could not refresh. Showing the latest data.';

  @override
  String get subLoadError => 'Your subscriptions could not be loaded.';
}
