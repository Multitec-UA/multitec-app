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
      'No connection. Check your network and try again.';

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
  String get signInWelcomeTitle => 'Sign in to Multitec';

  @override
  String get signInWelcomeDescription =>
      'Your fee, your Claude accounts, the agenda and the association services, on your phone.';

  @override
  String get domainRestrictionNotice =>
      'Only with your @multitecua.com account. Personal Gmail accounts do not work.';

  @override
  String get signInWithGoogle => 'Continue with Google';

  @override
  String get signInHelpContent =>
      'Sign in with the association Google account, the one ending in @multitecua.com. You have it since you paid the fee.\n\nIf you do not remember it or it does not work, write to direccion@multitecua.com.';

  @override
  String get understood => 'Got it';

  @override
  String get needHelpQuestion => 'Need help?';

  @override
  String get signInDomainError =>
      'That is not a Multitec account. Try again and pick your @multitecua.com account.';

  @override
  String get signInEyebrow => 'Multitec UA association';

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
  String get privacyPolicyPrefix => 'By continuing you accept the ';

  @override
  String get privacyPolicyLinkText => 'privacy policy';

  @override
  String get privacyPolicySuffix => '.';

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
  String get reportBugTitle => 'Report a bug or suggest an idea';

  @override
  String get reportBugSubtitle => 'Write to the Multitec UA board';

  @override
  String get reportBugEmailSubject => 'Multitec UA app: bug or idea';

  @override
  String get reportBugEmailBody =>
      'Hi,\n\nWhat happened, or your idea:\n\n\nIf it is a bug, steps to see it:\n1.\n2.\n\nWhat you expected to happen:\n\n\nDevice and browser or system:\n\n\nThanks.';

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
  String get subActionChangeTier => 'Change tier';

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
  String get subBenefitClaudeSeat => 'Your Claude accounts';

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

  @override
  String get navPlanes => 'Plans';

  @override
  String get navAgenda => 'Agenda';

  @override
  String get navServices => 'Services';

  @override
  String get navMe => 'Me';

  @override
  String get navBoard => 'Board';

  @override
  String homeGreeting(String name) {
    return 'Hello, $name';
  }

  @override
  String get homeTitle => 'Your plans';

  @override
  String get homeNextEventTitle => 'Next event';

  @override
  String get homeLatestNoticeTitle => 'Latest notice';

  @override
  String get homeNotifications => 'Notifications';

  @override
  String get homeAccount => 'Your account';

  @override
  String homeEventMeta(String time, String place) {
    return '$time · $place';
  }

  @override
  String homeNoticeMeta(String when) {
    return 'Board notice · $when';
  }

  @override
  String get feeKicker => 'Member fee';

  @override
  String get feeStatusPaid => 'Paid';

  @override
  String feeStatusExpiring(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Expires in $days d',
      one: 'Expires in 1 d',
      zero: 'Expires today',
    );
    return '$_temp0';
  }

  @override
  String get feeStatusExpired => 'Expired';

  @override
  String get feeStatusPending => 'Pending';

  @override
  String get feeStatusNone => 'No fee';

  @override
  String get feeUnitDays => 'fee days';

  @override
  String get feeUnitYear => 'year';

  @override
  String get feeRingBoard => 'board';

  @override
  String feeSentActive(String date) {
    return 'Paid until $date.';
  }

  @override
  String feeSentActiveSub(String amount) {
    return 'It renews by itself that day for $amount.';
  }

  @override
  String feeSentExpiring(String date) {
    return 'Until $date.';
  }

  @override
  String feeSentExpired(String date) {
    return 'Ended on $date.';
  }

  @override
  String get feeSentPending =>
      'Payment received. The board approves within 48 h.';

  @override
  String feeSentNoAuto(String date) {
    return 'Until $date.';
  }

  @override
  String get feeSentNone => 'You are not a member. One fee a year.';

  @override
  String get feeActManage => 'Manage fee';

  @override
  String get feeActPayments => 'Payments';

  @override
  String get feeActRenew => 'Renew';

  @override
  String get feeActRejoin => 'Become a member again';

  @override
  String get feeActViewRequest => 'View my application';

  @override
  String get feeActReactivate => 'Turn renewal back on';

  @override
  String get feeActJoin => 'Join Multitec';

  @override
  String get seatKicker => 'Claude Team';

  @override
  String seatKickerTier(String tier) {
    return 'Claude Team · $tier';
  }

  @override
  String get seatTierStandard => 'Standard';

  @override
  String get seatTierPremium => 'Premium';

  @override
  String get seatStatusActive => 'Active';

  @override
  String get seatStatusRequested => 'Requested';

  @override
  String get seatStatusNone => 'No seat';

  @override
  String get seatStatusCancelling => 'Cancelling';

  @override
  String get seatStatusCancelled => 'Cancelled';

  @override
  String get seatStatusFull => 'Full';

  @override
  String get seatUnitDays => 'days to charge';

  @override
  String seatSentActive(String amount, String date) {
    return 'Charge of $amount on $date.';
  }

  @override
  String seatCapacityLeft(int free, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      free,
      locale: localeName,
      other: '$free seats left of $total.',
      one: '1 seat left of $total.',
      zero: 'No seats left of $total.',
    );
    return '$_temp0';
  }

  @override
  String get seatSentRequested =>
      'Payment received. The invitation arrives at your @multitecua.com mail, usually in minutes.';

  @override
  String get seatSentNone => 'Claude Team at half price, for members only.';

  @override
  String seatSentCancelling(String date) {
    return 'Works until $date. There will be no more charges.';
  }

  @override
  String get seatSentCancelled => 'Your seat ended. You can ask for another.';

  @override
  String get seatSentFull => 'Programme full. No seats left right now.';

  @override
  String get seatActManage => 'Manage seat';

  @override
  String get seatActPayments => 'Payments';

  @override
  String get seatActRequest => 'Ask for a seat';

  @override
  String get seatActFull => 'Programme full';

  @override
  String get feeManageTitle => 'My fee';

  @override
  String get feeCancelBtn => 'Cancel fee';

  @override
  String get feeCancelNote =>
      'You keep the paid year. Two steps, without leaving the app.';

  @override
  String get feeCancelCardTitle => 'Cancel the renewal';

  @override
  String get feeCardSection => 'Card and receipts (in Stripe)';

  @override
  String get feeCardChange => 'Change card';

  @override
  String get feeCardNote =>
      'Changing the card and seeing receipts opens the Stripe portal in your browser.';

  @override
  String feeAutoOn(String amount) {
    return 'Automatic renewal on: $amount is charged that day.';
  }

  @override
  String get feeAutoOff => 'No automatic renewal.';

  @override
  String get feePaymentsSection => 'Payments';

  @override
  String get feeAnnual => 'Annual fee';

  @override
  String get feeNoPayments => 'There are no Stripe receipts for this fee.';

  @override
  String feeYearStart(String date) {
    return '$date';
  }

  @override
  String get feeYearToday => 'today';

  @override
  String get renewTitle => 'Renew';

  @override
  String get renewHeading => 'Renew your fee';

  @override
  String get renewNoLossTitle => 'You lose no days';

  @override
  String renewNewDate(String date) {
    return 'New date: $date';
  }

  @override
  String renewRunning(String date) {
    return 'Your current year runs until $date. The new fee starts that day.';
  }

  @override
  String get renewEnded => 'Your fee has ended. The new fee starts today.';

  @override
  String renewKept(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days are kept.',
      one: '1 day is kept.',
      zero: 'No days left to keep.',
    );
    return '$_temp0';
  }

  @override
  String renewPay(String amount) {
    return 'Pay $amount and renew';
  }

  @override
  String get renewStripeNote =>
      'Payment in Stripe. You can cancel whenever you want.';

  @override
  String get renewAutoTitle => 'Automatic renewal';

  @override
  String get renewAutoHeading => 'Nothing to do';

  @override
  String renewAutoBody(String date, String amount) {
    return 'Your fee renews by itself on $date for $amount.';
  }

  @override
  String get renewAutoNote =>
      'You can cancel it whenever you want from Manage fee.';

  @override
  String get payTitle => 'Card and receipts';

  @override
  String get payHeading => 'Your card lives in Stripe';

  @override
  String get payStep1 => 'The Stripe portal opens';

  @override
  String get payStep1Sub => 'In your browser, with your secure session.';

  @override
  String get payStep2 => 'Change the card or download receipts';

  @override
  String get payStep2Sub => 'Stripe keeps the payment data, the app does not.';

  @override
  String get payStep3 => 'Come back to the app';

  @override
  String get payStep3Sub => 'It can take a few minutes to show up.';

  @override
  String get payOpen => 'Open Stripe';

  @override
  String cancelStepOf(int step) {
    return 'Step $step of 2';
  }

  @override
  String get cancelHeading => 'What happens if you cancel?';

  @override
  String get cancelConfirmHeading => 'Confirm the cancellation';

  @override
  String cancelKeepsUntil(String date) {
    return 'You keep everything until $date';
  }

  @override
  String get cancelNoMoreCharges => 'There will be no more charges';

  @override
  String get cancelLostTitle => 'After that date';

  @override
  String get cancelUnaffectedTitle => 'Does not change';

  @override
  String get cancelReasonTitle => 'Why are you leaving? (optional)';

  @override
  String get cancelReasonUse => 'I do not use the services';

  @override
  String get cancelReasonLeave => 'I am finishing my studies';

  @override
  String get cancelReasonOther => 'Another reason';

  @override
  String get cancelContinue => 'Continue';

  @override
  String get cancelConfirm => 'Cancel fee';

  @override
  String get cancelKeep => 'Keep my fee';

  @override
  String get cancelDoneTitle => 'Renewal cancelled';

  @override
  String cancelDoneBody(String date) {
    return 'You stay a member until $date. There will be no more charges.';
  }

  @override
  String get cancelBackToPlans => 'Back to Plans';

  @override
  String get cancelStripeNote => 'Finish in Stripe, it opens in your browser.';

  @override
  String get joinTitle => 'Join';

  @override
  String get joinHeading => 'Join Multitec';

  @override
  String get joinPriceUnit => 'a year';

  @override
  String get joinPriceLine =>
      'One fee a year and you are in. You can cancel whenever you want and you keep the paid year.';

  @override
  String get joinStep1 => 'Pay the fee';

  @override
  String get joinStep1Sub =>
      'By card, in Stripe. Stripe asks for your ID number and a personal e-mail.';

  @override
  String get joinStep2 => 'The board approves your membership';

  @override
  String get joinStep2Sub => 'Manual step, up to 48 hours.';

  @override
  String get joinStep3 => 'Get the welcome';

  @override
  String get joinStep3Sub => 'Your account, the groups and the welcome pack.';

  @override
  String get joinRefundTitle => 'If it is not approved, it is refunded';

  @override
  String get joinRefundBody =>
      'The money goes back to your card by itself, in about 3 working days.';

  @override
  String get joinIncludes => 'What is included';

  @override
  String get joinPerk1 => '@multitecua.com account with 1 TB of Drive';

  @override
  String get joinPerk2 => 'Claude at half price';

  @override
  String get joinPerk3 => 'Multicasa: coworking, 3D, electronics';

  @override
  String get joinPerk4 => 'Minecraft server for members only';

  @override
  String get joinPerk5 => 'Voice and vote in assemblies';

  @override
  String joinPay(String amount) {
    return 'Pay $amount and join';
  }

  @override
  String get joinSecure => 'Secure payment with Stripe.';

  @override
  String get seatManageTitle => 'My Claude seat';

  @override
  String get seatManagePortalSection => 'Payments and card (in Stripe)';

  @override
  String get seatManagePortalBtn => 'Payments and card';

  @override
  String get seatManagePortalNote => 'The Stripe portal opens in your browser.';

  @override
  String get seatCancelBtn => 'Cancel seat';

  @override
  String get seatCancelNote =>
      'The seat stays active until the charge day. Two steps.';

  @override
  String get seatReqTitle => 'Ask for a seat';

  @override
  String get seatReqHeading => 'Ask for your Claude seat';

  @override
  String get seatReqSub =>
      'Claude Team at half price, for members only. Monthly charge on day 28.';

  @override
  String get seatTierStandardDesc =>
      'Daily use, more limit than the free version';

  @override
  String get seatTierPremiumDesc => 'For intensive work, higher limit';

  @override
  String get seatPerMonth => 'a month';

  @override
  String get seatPricePending => 'Price to be confirmed';

  @override
  String ladderPlan(String tier) {
    return '$tier tier';
  }

  @override
  String get ladderPublic => 'List price';

  @override
  String get ladderWith => 'With Multitec';

  @override
  String ladderDiscount(int percent) {
    return '$percent % less';
  }

  @override
  String get ladderToday => 'You pay today';

  @override
  String ladderDays(int days, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'It is the $days days until $date.',
      one: 'It is 1 day until $date.',
    );
    return '$_temp0';
  }

  @override
  String ladderThen(String date) {
    return 'From $date, every month';
  }

  @override
  String get seatCapTitle => 'Free seats';

  @override
  String seatCapLeft(int free, int total) {
    return '$free of $total left';
  }

  @override
  String get seatInviteNote =>
      'The invitation arrives at your @multitecua.com mail, usually in minutes.';

  @override
  String seatReqPay(String amount) {
    return 'Pay $amount and ask for a seat';
  }

  @override
  String get seatReqStripe =>
      'Payment in Stripe. You can cancel whenever you want.';

  @override
  String get seatCancelHeading => 'Cancel your seat?';

  @override
  String seatCancelKeeps(String date) {
    return 'You keep the seat until $date';
  }

  @override
  String get seatCancelRemoved => 'After that your Claude Team seat is removed';

  @override
  String get seatCancelConfirmBtn => 'Cancel seat';

  @override
  String get seatCancelKeepBtn => 'Keep my seat';

  @override
  String get seatCancelDoneTitle => 'Seat cancelled';

  @override
  String seatCancelDoneBody(String date) {
    return 'Your seat works until $date. There will be no more charges.';
  }

  @override
  String get applicationTitle => 'My application';

  @override
  String get applicationHeading => 'The board is reviewing your membership';

  @override
  String get applicationPaid => 'Payment received';

  @override
  String get applicationPaidSub => 'Your fee is paid.';

  @override
  String get applicationReview => 'Board approval';

  @override
  String get applicationReviewSub => 'Manual step, up to 48 hours.';

  @override
  String get applicationWelcome => 'Welcome';

  @override
  String get applicationWelcomeSub =>
      'Your account, the groups and the welcome pack.';

  @override
  String get applicationNone => 'You have no open application.';

  @override
  String offlineBanner(int minutes) {
    return 'No connection. Data from $minutes min ago.';
  }

  @override
  String get offlineBannerNoAge => 'No connection. There is no saved data.';

  @override
  String get updatedNow => 'Updated just now';

  @override
  String get errorCardTitle => 'Could not load';

  @override
  String get errorCardBody =>
      'Something went wrong loading your data. Try again.';

  @override
  String get seatSoon => 'Coming soon';

  @override
  String get feeFailedHint => 'Update your card so you do not lose the fee.';

  @override
  String get seatFailedHint => 'Update your card so you do not lose the seat.';

  @override
  String get placeholderOldSchedule => 'See activities and events';

  @override
  String get demoSwitchTitle => 'Demo scenario';

  @override
  String get demoSwitchHint => 'Change who you are to see every state.';

  @override
  String get commonRefresh => 'Refresh';

  @override
  String get commonBack => 'Back';

  @override
  String get commonOpensStripe => 'Opens in your browser';

  @override
  String get commonOpenFailed => 'The page could not be opened.';

  @override
  String get stepReview => 'Review';

  @override
  String get stepPay => 'Pay';

  @override
  String get stepDone => 'Done';

  @override
  String get stepWhatHappens => 'What happens';

  @override
  String get stepConfirm => 'Confirm';

  @override
  String get renewRowLeft => 'Today you have';

  @override
  String renewRowDaysValue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
      zero: '0 days',
    );
    return '$_temp0';
  }

  @override
  String get renewRowEnds => 'Expires on';

  @override
  String get renewRowPay => 'You pay today';

  @override
  String get renewNoLossHeader => 'You lose no days';

  @override
  String get renewNewDateLabel => 'Your new date will be';

  @override
  String get renewNoSurprises => 'No surprises.';

  @override
  String renewNoSurprisesBody(String amount, String date) {
    return 'You pay $amount once in Stripe. After that, automatic renewal stays on and is charged on $date. You can cancel it whenever you want.';
  }

  @override
  String renewContinue(String amount) {
    return 'Continue to payment · $amount';
  }

  @override
  String get renewNotNow => 'Not now';

  @override
  String renewIntroExpiring(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
      zero: 'less than a day',
    );
    return 'Your fee expires in $_temp0 and has no automatic renewal. Renewing now loses no days.';
  }

  @override
  String get renewIntroExpired =>
      'Your fee has ended. When you renew, the new year starts today.';

  @override
  String get cancelRowFee => 'Fee';

  @override
  String cancelRowFeeValue(String amount) {
    return 'Multitec member · $amount/year';
  }

  @override
  String get cancelRowUntil => 'You stay a member until';

  @override
  String get cancelRowLast => 'Last charge';

  @override
  String get cancelRowFuture => 'Future charges';

  @override
  String get cancelRowNone => 'None';

  @override
  String get cancelReasonNote =>
      'Choosing none is fine too. It is saved without your name to improve the association.';

  @override
  String get cancelReasonHeader => 'A reason (optional)';

  @override
  String get feeSentExpiringSub => 'No automatic renewal.';

  @override
  String get feeSentNoAutoSub => 'There will be no charge.';

  @override
  String get feeSentExpiredSub =>
      'Your @multitecua.com account closes after the paid year.';

  @override
  String get seatToday => 'Today';

  @override
  String get seatUnitToday => 'is charged';

  @override
  String seatUnitDaysN(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'days to charge',
      one: 'day to charge',
    );
    return '$_temp0';
  }

  @override
  String get feeStatusFailed => 'Payment failed';

  @override
  String get seatStatusFailed => 'Payment failed';

  @override
  String get feeSentFailed => 'The last charge did not go through.';

  @override
  String get seatSentFailed =>
      'The last charge for your seat did not go through.';

  @override
  String feeFailedUntil(String date) {
    return 'Update your card before $date.';
  }

  @override
  String seatFailedUntil(String date) {
    return 'Update your card before $date so you do not lose the seat.';
  }

  @override
  String get feeActUpdateCard => 'Update card';

  @override
  String get cancelReactivate => 'Turn renewal back on';

  @override
  String get seatReactivate => 'Keep my seat';

  @override
  String get seatActJoinFirst => 'Become a member to ask for a seat';

  @override
  String get seatSentVisitor => 'Members get Claude Team at half price.';

  @override
  String get agendaEmptyTitle => 'There are no events in this category';

  @override
  String get agendaEmptyBody => 'Try another filter.';

  @override
  String get eventDateTbc => 'Date to be confirmed';

  @override
  String get eventAddToCalendar => 'Add to calendar';

  @override
  String eventAttendees(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people signed up',
      one: '1 person signed up',
      zero: 'Nobody signed up yet',
    );
    return '$_temp0';
  }

  @override
  String get eventCatGamejam => 'GameJam';

  @override
  String get eventCatSocial => 'Social';

  @override
  String get eventCatTalk => 'Talk';

  @override
  String get eventCatRockets => 'Rockets';

  @override
  String get eventCatWorkshop => 'Workshop';

  @override
  String get eventDetailTitle => 'Event';

  @override
  String get eventFilterAll => 'All';

  @override
  String get eventFilterRockets => 'Rockets';

  @override
  String get eventFilterTalks => 'Talks';

  @override
  String get eventFilterWorkshops => 'Workshops';

  @override
  String get eventFree => 'free';

  @override
  String get eventGoing => 'Sign me up';

  @override
  String get eventGoingRemove => 'Signed up, remove';

  @override
  String get eventNotFound => 'This event was not found.';

  @override
  String get eventSignupEventbrite => 'Sign up on Eventbrite';

  @override
  String get juntaTitle => 'How the association is doing';

  @override
  String get juntaMembers => 'active members';

  @override
  String get juntaRenewals => 'renew in 30 days';

  @override
  String juntaSeats(int total) {
    return 'of $total Claude seats in use';
  }

  @override
  String get juntaSeatsInUse => 'Claude accounts in use';

  @override
  String get juntaApprovals => 'Applications to approve';

  @override
  String get juntaNoApprovals => 'There are no pending applications.';

  @override
  String juntaPaidAgo(int hours, int left) {
    return 'Paid $hours h ago · $left h left';
  }

  @override
  String get juntaReview => 'Review';

  @override
  String get juntaApprove => 'Approve';

  @override
  String get juntaReject => 'Reject and refund';

  @override
  String get juntaServices => 'Association services';

  @override
  String get juntaLinks => 'Board links';

  @override
  String get linkFavourite => 'Mark as favourite';

  @override
  String get linkUnfavourite => 'Remove from favourites';

  @override
  String get minecraftTitle => 'Minecraft';

  @override
  String get minecraftKicker => 'Minecraft server';

  @override
  String get minecraftPlayers => 'players online';

  @override
  String minecraftVersion(String version) {
    return 'Version $version';
  }

  @override
  String get minecraftEditions => 'Java and Bedrock';

  @override
  String get minecraftCopy => 'Copy address';

  @override
  String get minecraftCopied => 'Address copied';

  @override
  String get minecraftSwitchNote =>
      'Nintendo Switch: use the router DNS the guide explains.';

  @override
  String get minecraftAccess => 'Your access';

  @override
  String get minecraftAuthorised => 'Allowed';

  @override
  String get minecraftNotAllowed => 'No access';

  @override
  String get minecraftDaysUnit => 'days';

  @override
  String minecraftAccessLasts(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Your access lasts $days more days',
      one: 'Your access lasts 1 more day',
      zero: 'Your access ends today',
    );
    return '$_temp0';
  }

  @override
  String minecraftExpires(String date) {
    return 'Ends on $date. When it ends, you allow your IP again.';
  }

  @override
  String get minecraftAllowed => 'Allowed addresses';

  @override
  String minecraftCount(int used, int max) {
    return '$used of $max';
  }

  @override
  String minecraftAdded(String date) {
    return 'added $date';
  }

  @override
  String get minecraftRemove => 'Remove address';

  @override
  String get minecraftIpMissing => 'Your current IP is not on the list.';

  @override
  String get minecraftIpMissingBody =>
      'Allow it to play from here. The change can take a few minutes.';

  @override
  String get minecraftAllowMine => 'Allow my current IP';

  @override
  String get minecraftAllowNote =>
      'Kept for 365 days. You can remove it whenever you want.';

  @override
  String get minecraftLimit =>
      'You reached the limit. Remove an address to add another.';

  @override
  String get noticeTitle => 'Notice';

  @override
  String get noticeOpen => 'Open document';

  @override
  String get noticesAll => 'All';

  @override
  String get noticesCharges => 'Charges';

  @override
  String get noticesEvents => 'Events';

  @override
  String get noticesMarkRead => 'Mark as read';

  @override
  String get noticesEmpty => 'There are no notices here.';

  @override
  String get offlineActionsNote => 'The buttons come back when you are online.';

  @override
  String servicesSearchHint(int count) {
    return 'Search among $count links';
  }

  @override
  String get servicesNoResults => 'No link matches';

  @override
  String servicesClaudeSeat(String tier) {
    return 'Your $tier seat';
  }

  @override
  String get servicesClaudeNone => 'No seat yet';

  @override
  String servicesCloudApps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count apps deployed',
      one: '1 app deployed',
      zero: 'No apps deployed',
    );
    return '$_temp0';
  }

  @override
  String get servicesCloudTitle => 'Your apps in Cloud';

  @override
  String get servicesCloudNone => 'You have not deployed any app yet.';

  @override
  String servicesMinecraftPlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count players now',
      one: '1 player now',
    );
    return '$_temp0';
  }

  @override
  String get servicesLibrary => 'Library';

  @override
  String servicesLibraryBooks(int books) {
    final intl.NumberFormat booksNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String booksString = booksNumberFormat.format(books);

    return '$booksString books';
  }

  @override
  String get servicesInfoHub => 'Info hub';

  @override
  String get servicesInfoHubSub =>
      'Announcements, documents and guides for members';

  @override
  String get servicesCommunity => 'Community and news';

  @override
  String servicesDiscordOnline(int online) {
    return '$online members online';
  }

  @override
  String get servicesDriveNews => 'News in Drive';

  @override
  String servicesDriveNewsSub(int docs) {
    return '$docs new documents this week';
  }

  @override
  String get servicesFavourites => 'Favourites';

  @override
  String get servicesDirectory => 'Directory';

  @override
  String get statusOnline => 'Online';

  @override
  String get statusOffline => 'Offline';

  @override
  String get statusDeploying => 'Deploying';

  @override
  String get statusStopped => 'Stopped';

  @override
  String get statusFailed => 'Failing';

  @override
  String get statusOk => 'All good';

  @override
  String get whenToday => 'today';

  @override
  String get whenTomorrow => 'tomorrow';

  @override
  String whenDaysAgo(int days) {
    return '$days d ago';
  }

  @override
  String get yoFee => 'My fee and payments';

  @override
  String yoFeeSub(String date) {
    return 'Paid until $date';
  }

  @override
  String get yoApplicationPending => 'Under board review';

  @override
  String get yoApplicationApproved => 'Approved';

  @override
  String get yoNotices => 'Notices';

  @override
  String get yoNoticesNone => 'All read';

  @override
  String yoNoticesUnread(int unread) {
    return '$unread unread';
  }

  @override
  String get yoSettings => 'Settings';

  @override
  String get yoTheme => 'Theme';

  @override
  String get yoThemeLight => 'Light';

  @override
  String get yoThemeSystem => 'System';

  @override
  String get yoThemeDark => 'Dark';

  @override
  String get yoNotifyCharges => 'Charges and renewal';

  @override
  String get yoNotifyEvents => 'New events';

  @override
  String get yoNotifyClaude => 'Claude notices';

  @override
  String get yoHelp => 'Help';

  @override
  String get yoLeave => 'Leave Multitec';

  @override
  String get yoLeaveNote => 'Takes you to Cancel fee: you keep the paid year.';

  @override
  String get yoCardMember => 'Multitec member';

  @override
  String get yoCardVisitor => 'Visitor';

  @override
  String yoCardNumber(String number) {
    return 'No. $number';
  }

  @override
  String get yoCardValidUntil => 'Valid until';

  @override
  String get yoCardPaid => 'Fee paid';

  @override
  String seatSentActiveToday(String amount) {
    return 'Charge of $amount today.';
  }

  @override
  String seatTierLine(String tier) {
    return '$tier tier';
  }

  @override
  String get seatActNotify => 'Notify me when a seat is free';

  @override
  String get seatWaitlistDone =>
      'You will get a notice when an account is free.';

  @override
  String get feeUnitPaidDays => 'paid fee days';

  @override
  String seatManageSentence(String date) {
    return 'You keep the seat until $date. Cancelling takes two steps, without leaving the app.';
  }

  @override
  String get seatTimelineRequested => 'Requested';

  @override
  String get seatTimelineRequestedSub => 'You asked for the seat.';

  @override
  String get seatTimelinePaid => 'Payment confirmed';

  @override
  String get seatTimelinePaidSub => 'The first charge went through Stripe.';

  @override
  String get seatTimelineActive => 'Seat active';

  @override
  String get seatTimelineActiveSub => 'Your Claude Team account is ready.';

  @override
  String get seatIndependentTitle => 'It is separate from your fee';

  @override
  String get seatIndependentBody =>
      'If you leave Multitec, the Claude seat is not cancelled by itself. Cancel it here.';

  @override
  String get seatChangeTierTitle => 'Change tier';

  @override
  String get seatChangeTierBody =>
      'Cancel and ask for the other tier. You lose the seat if the programme fills up between the two steps.';

  @override
  String get cancelAccountCloses =>
      'After that, your @multitecua.com account and member access close';

  @override
  String get cancelNoRefund => 'There is no refund: the year is already paid';

  @override
  String get cancelClaudeSeparate =>
      'Your Claude accounts are separate and stay as they are';

  @override
  String get cancelCanReturn =>
      'You can become a member again whenever you want';

  @override
  String applicationPendingLeft(int hours) {
    return 'About $hours h left.';
  }

  @override
  String get applicationApprovedHeading => 'Your membership was approved';

  @override
  String get applicationApprovedBody => 'You are now a Multitec member.';

  @override
  String get applicationRejectedHeading =>
      'The board did not approve your membership';

  @override
  String get applicationRejectedBody =>
      'The payment will go back to your card in about 3 working days.';

  @override
  String get applicationRefundedHeading => 'Payment refunded';

  @override
  String get applicationRefundedBody =>
      'The money went back to your card. You can apply again whenever you want.';

  @override
  String yoApplicationApprovedOn(String date) {
    return 'Approved on $date';
  }

  @override
  String get yoApplicationRejected => 'Not approved';

  @override
  String get yoApplicationRefunded => 'Payment refunded';

  @override
  String get notFoundTitle => 'Page not found';

  @override
  String get notFoundHeading => 'The page was not found';

  @override
  String get notFoundBody =>
      'The page you look for does not exist or was moved.';

  @override
  String get notFoundHome => 'Go to the start';

  @override
  String get eventGoingShort => 'Signed up';

  @override
  String get seatTimelineTitle => 'Your seat step by step';

  @override
  String get cancelHeadingKeeps => 'When your year ends';

  @override
  String get offlineBannerFresh => 'No connection. Data from a moment ago.';

  @override
  String renewIntroExpiringPlain(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
      zero: 'less than a day',
    );
    return 'Your fee expires in $_temp0 and has no automatic renewal.';
  }

  @override
  String get renewNewYearHeader => 'Your new fee';

  @override
  String get renewStartsOnPayment => 'The new fee starts on the day you pay.';

  @override
  String get eventMoreInfo => 'See the event';

  @override
  String get minecraftManageOnWeb => 'Manage my connections';

  @override
  String get minecraftManageOnWebHint =>
      'Allowing or removing a connection is done on minecraft.multitecua.com.';

  @override
  String get errorResumeInstead =>
      'Your fee is still running. Turn it back on from Manage fee, without paying again.';

  @override
  String get errorNotMember =>
      'Your account is not on Multitec\'s member list yet. If you just joined, try again later.';

  @override
  String get errorNotAvailable => 'This action is not available here yet.';

  @override
  String eventDateRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get agendaPastTitle => 'Already over';

  @override
  String get inStripeTitle => 'Finish in Stripe';

  @override
  String get inStripeOpen => 'Open Stripe';

  @override
  String get inStripeNotOpened => 'Did it not open? Tap Open Stripe.';

  @override
  String get inStripeCancelFeeBody =>
      'You confirm the cancellation on the Stripe page, in another tab. Until you confirm it there, your fee still renews.';

  @override
  String get inStripeResumeFeeBody =>
      'You turn renewal back on in the Stripe page, in another tab. Until you confirm it there, your fee does not renew.';

  @override
  String get inStripeCancelSeatBody =>
      'You confirm the cancellation on the Stripe page, in another tab. Until you confirm it there, your seat is still charged.';

  @override
  String get inStripeResumeSeatBody =>
      'You keep the seat by confirming on the Stripe page, in another tab. Until you confirm it there, the seat still ends on the planned date.';

  @override
  String get seatCancelIntro =>
      'Your membership fee does not change. This is what happens with Claude.';

  @override
  String seatCancelRowKeeps(String date) {
    return 'You keep the seat until $date.';
  }

  @override
  String seatCancelRowKeepsDetail(String amount) {
    return 'The day before the next charge of $amount.';
  }

  @override
  String get seatCancelRowKeepsDetailNoAmount =>
      'The day before the next charge.';

  @override
  String get seatCancelRowCharges => 'There are no more charges.';

  @override
  String seatCancelRowChargesDetail(String date) {
    return 'Nothing is charged on $date, and what you already paid is not refunded.';
  }

  @override
  String get seatCancelRowAccess =>
      'That day you lose access to the Claude team.';

  @override
  String get seatCancelRowAccessDetail => 'Save what you need before then.';

  @override
  String get seatCancelRowPlan =>
      'To change plan, cancel and ask for the other one.';

  @override
  String get seatCancelRowPlanDetail =>
      'If the programme fills up between the two steps, you lose the seat.';

  @override
  String get seatCancelRowFree => 'Your seat becomes free for another member.';

  @override
  String get seatCancelRowFreeDetail =>
      'If you come back, it depends on free seats.';

  @override
  String get seatCancelContinue => 'Continue cancelling';

  @override
  String get seatCancelRowSeat => 'Seat';

  @override
  String get seatCancelRowUntil => 'You keep the seat until';

  @override
  String seatCancelPlanName(String tier) {
    return 'Claude Team $tier';
  }

  @override
  String get seatCancelAfterLabel => 'Afterwards.';

  @override
  String seatCancelAfter(String date) {
    return 'The seat shows \"Ends on $date\" on the Planes card, and you can keep it until that day.';
  }

  @override
  String get seatReqMonthly => 'Every month';

  @override
  String get seatReqFirstNote =>
      'Charged on the 28th. The first charge is only the part of the month until then. You see it on the payment page before you pay.';

  @override
  String get seatReqPriceOnPage =>
      'The payment page shows the price before you pay.';

  @override
  String get feePaymentsUnavailable =>
      'Your receipts cannot be shown here right now. They are in Stripe, under Change card.';

  @override
  String get seatStatusUnknown => 'No data';

  @override
  String get plTitle => 'Plans';

  @override
  String get plLede => 'What you pay in Multitec, and when.';

  @override
  String get plUpcoming => 'Upcoming charges';

  @override
  String get plFeeTitle => 'Membership fee';

  @override
  String plFeeRenewal(String year) {
    return 'Automatic renewal, $year';
  }

  @override
  String get plAgenda => 'Agenda';

  @override
  String get plAll => 'All';

  @override
  String get plSeeEvent => 'See the event';

  @override
  String get plNoNotices => 'No new notices';

  @override
  String get plNoNoticesSub => 'What the board posts appears here.';

  @override
  String plChargeThen(String workspace, String day) {
    return '$workspace, then on day $day';
  }

  @override
  String plChargeDue(String tier) {
    return 'Claude $tier, pending';
  }

  @override
  String get plChargeDueSub =>
      'Failed. Stripe tries again in the next few days.';

  @override
  String get clKicker => 'Claude for members';

  @override
  String get clSellTitle => 'Claude and Claude Code at a member price';

  @override
  String get clTierStandard => 'Claude Standard';

  @override
  String get clTierPremium => 'Claude Premium';

  @override
  String get clTierWordStandard => 'Standard';

  @override
  String get clTierWordPremium => 'Premium';

  @override
  String clUsage(String times) {
    return '$times times the use of Claude Pro';
  }

  @override
  String clUsageSession(String times) {
    return '$times times the use of Claude Pro per session';
  }

  @override
  String get clPerMonth => 'a month';

  @override
  String clPerMonthShort(String amount) {
    return '$amount/mo';
  }

  @override
  String get clChoose => 'Choose my Claude account';

  @override
  String clSellNote(String free) {
    return 'One charge a month, always on the same day. Cancel any time. $free accounts left.';
  }

  @override
  String get clSellNoteNoCount =>
      'One charge a month, always on the same day. Cancel any time.';

  @override
  String get clYourAccount => 'Your Claude account';

  @override
  String get clYourAccounts => 'Your Claude accounts';

  @override
  String clRowSub(String workspace, String date) {
    return '$workspace · charged on $date';
  }

  @override
  String clRowSubEnds(String workspace, String date) {
    return '$workspace · active until $date';
  }

  @override
  String clRowSubFailed(String workspace, String date) {
    return '$workspace · failed on $date';
  }

  @override
  String clRowSubRequested(String workspace) {
    return '$workspace · set up by hand within 24 h';
  }

  @override
  String get clStateActive => 'Active';

  @override
  String get clStateRequested => 'Requested';

  @override
  String get clStateFailed => 'Payment failed';

  @override
  String clStateEnds(String date) {
    return 'Ends $date';
  }

  @override
  String clStateEndsOn(String date) {
    return 'Ends on $date';
  }

  @override
  String get clNoCharges => 'no charges';

  @override
  String get clMonthTotal => 'Total a month';

  @override
  String clNextOne(String date, String amount) {
    return 'Next charge: $date, $amount.';
  }

  @override
  String clNextMany(String list) {
    return 'Next charges: $list.';
  }

  @override
  String clDateAmount(String date, String amount) {
    return '$date, $amount';
  }

  @override
  String get clAnd => 'and';

  @override
  String clNoMore(String tier) {
    return 'The $tier is not charged again.';
  }

  @override
  String get clManage => 'Manage';

  @override
  String get clAdd => 'Add account';

  @override
  String get clFullNote =>
      'You have an account in each Claude workspace, the most per member.';

  @override
  String clFullEndsNote(String tier, String date) {
    return 'You have an account in each workspace. When the $tier ends on $date, you can add another.';
  }

  @override
  String get clProgrammeFullTitle => 'No accounts are free right now';

  @override
  String get clProgrammeFullNote => 'No accounts are free right now.';

  @override
  String clProgrammeFullBodyWaitlist(String total) {
    return 'All $total accounts of the programme are in use. You get a notice when one is free.';
  }

  @override
  String clProgrammeFullBody(String total) {
    return 'All $total accounts of the programme are in use. Check again later.';
  }

  @override
  String get clNotifyMe => 'Notify me';

  @override
  String get clNoWorkspaceTitle => 'An account cannot be added right now';

  @override
  String get clNoWorkspaceBody =>
      'The workspace is not ready yet. Nothing was charged. Try again later.';

  @override
  String get clNoWorkspaceNote =>
      'No Claude workspace has room right now. Check again later.';

  @override
  String get clNotMemberNote => 'Claude accounts are for members. Join first.';

  @override
  String clSvcSub(String tiers, String amount) {
    return '$tiers · $amount a month';
  }

  @override
  String clActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active',
      one: '1 active',
    );
    return '$_temp0';
  }

  @override
  String get clFailedLead => 'Payment failed';

  @override
  String clFailedBody(String name, String amount, String date) {
    return 'Your $name account ($amount) could not be charged on $date. Change the card and Stripe tries again.';
  }

  @override
  String get clChangeCard => 'Change card';

  @override
  String get clScreenTitle => 'Claude';

  @override
  String clCountTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Claude accounts',
      one: 'Your Claude account',
    );
    return '$_temp0';
  }

  @override
  String clSumActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active',
      one: '1 active',
    );
    return '$_temp0';
  }

  @override
  String clSumRequested(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count requested',
      one: '1 requested',
    );
    return '$_temp0';
  }

  @override
  String clSumFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count with a failed payment',
      one: '1 with a failed payment',
    );
    return '$_temp0';
  }

  @override
  String clSumEnds(String date) {
    return '1 ends on $date';
  }

  @override
  String clSumEndsMany(String count) {
    return '$count ending';
  }

  @override
  String get clManageNoteMany =>
      'One charge per account, each on the day of its workspace.';

  @override
  String get clManageNoteOne =>
      'One charge a month, on the day of its workspace.';

  @override
  String clAccountsSection(String count) {
    return 'Your accounts ($count)';
  }

  @override
  String get clAccountSection => 'Your account';

  @override
  String clCardWorkspace(String workspace, String day) {
    return 'Workspace $workspace, charges on day $day';
  }

  @override
  String clCardWorkspaceNoDay(String workspace) {
    return 'Workspace $workspace';
  }

  @override
  String get clPrice => 'Monthly price';

  @override
  String get clNextCharge => 'Next charge';

  @override
  String get clCard => 'Card';

  @override
  String get clLastDay => 'Last day';

  @override
  String get clNone => 'None';

  @override
  String get clAmountDue => 'Still to pay';

  @override
  String get clSetup => 'Set up';

  @override
  String get clSetupValue => 'By hand, within 24 h';

  @override
  String get clInviteLead =>
      'You get an invitation at your @multitecua.com address.';

  @override
  String get clInviteText => 'When you join, choose «Keep both accounts».';

  @override
  String get clCardReceipts => 'Card and receipts';

  @override
  String get clReceipts => 'Receipts';

  @override
  String get clCancelThis => 'Cancel this account';

  @override
  String get clResume => 'Reactivate';

  @override
  String get clAddAnother => 'Add another account';

  @override
  String clAddAnotherSub(String standard, String premium) {
    return 'Standard $standard or Premium $premium a month, with its own charge.';
  }

  @override
  String clAddBlockedEnds(String tier, String date) {
    return 'You have one in each workspace. When the $tier ends on $date, you can add another.';
  }

  @override
  String get clAddBlockedFull =>
      'You have one in each workspace, the most per member.';

  @override
  String get clInfoSeparateLead => 'Each account is a separate subscription.';

  @override
  String get clInfoSeparateText =>
      'You can change the card, see the receipts or cancel one without touching the other.';

  @override
  String get clInfoUpgradeLead => 'To move from Standard to Premium:';

  @override
  String get clInfoUpgradeText =>
      'cancel the Standard. When it ends, add a Premium. It is another account, without the chats of the old one.';

  @override
  String clCancelConfirmTitle(String name) {
    return 'Cancel your $name?';
  }

  @override
  String clCancelConfirmBody(String date) {
    return 'It is not charged again. You keep it until $date. Your other accounts do not change.';
  }

  @override
  String get clCancelConfirmBodyNoDate =>
      'It is not charged again. Your other accounts do not change.';

  @override
  String get clKeep => 'Keep it';

  @override
  String clCancelledSnack(String date) {
    return 'Cancelled. You keep it until $date.';
  }

  @override
  String get clCancelledSnackNoDate => 'Cancelled.';

  @override
  String get clResumedSnack => 'Reactivated. It is charged as before.';

  @override
  String get clChooseTitle => 'Choose your account';

  @override
  String get clChooseLede =>
      'Both include Claude and Claude Code with your Multitec address. Only how much you can use it changes.';

  @override
  String get clAddTitle => 'Add another account';

  @override
  String clAddLede(String workspace, String day) {
    return 'You already have one. The new one goes to the workspace $workspace, which charges on day $day, with its own charge.';
  }

  @override
  String get clNewType => 'Type of the new account';

  @override
  String get clCodeIncluded => 'Claude Code included';

  @override
  String get clDailyUse => 'For daily, moderate use';

  @override
  String clListPrice(String list, String pct) {
    return '$list if you bought it yourself: you pay $pct less';
  }

  @override
  String get clMoreUse => 'More use';

  @override
  String get clContinueSeats => 'Continue on claude.multitecua.com';

  @override
  String clSeatsNote(String tier, String amount) {
    return 'There you pick $tier again and pay $amount with Stripe.';
  }

  @override
  String clSeatsNoteAdd(String tier, String amount, String current) {
    return 'There you pick $tier again and pay $amount with Stripe. Your $current account does not change.';
  }

  @override
  String get clPayToday => 'You pay today';

  @override
  String clFreeUntil(String date) {
    return 'Free until $date';
  }

  @override
  String get clUnavailable => 'Coming soon';

  @override
  String get clWhatYouPay => 'What you pay';

  @override
  String clTodayRange(String from, String to) {
    return 'Today, $from to $to';
  }

  @override
  String clAfterEvery(String day, String workspace) {
    return 'Then on day $day each month (the day of your workspace, $workspace)';
  }

  @override
  String get clCancelRow => 'Cancel';

  @override
  String get clCancelAnytime => 'Any time';

  @override
  String clSetupNote(String free) {
    return 'The account is set up by hand within 24 hours. $free accounts left.';
  }

  @override
  String get clYourTotal => 'Your total a month';

  @override
  String get clNowTotal => 'Now';

  @override
  String clNowOnDay(String day) {
    return 'Now, on day $day';
  }

  @override
  String get clWithNew => 'With the new account';

  @override
  String clTodayOnlyNew(String from, String to) {
    return 'Today you pay only the new one, $from to $to';
  }

  @override
  String clAfterNew(String day) {
    return 'Then the new one on day $day';
  }

  @override
  String get clBefore => 'Before you add it';

  @override
  String get clB1Title => 'Same address, separate accounts';

  @override
  String get clB1Sub =>
      'You switch workspace from your account menu in Claude.';

  @override
  String get clB2Title => 'When you join, choose «Keep both accounts»';

  @override
  String get clB2Sub =>
      'The other option deletes your personal Claude account.';

  @override
  String get clB3Title => 'Separate chats and projects';

  @override
  String get clB3Sub =>
      'What you do in one account does not appear in the other.';

  @override
  String get clCheckoutOpened =>
      'Finish the payment in Stripe and come back here.';

  @override
  String get clCannotChoose => 'An account cannot be requested.';

  @override
  String get clCannotAdd => 'Another account cannot be added.';

  @override
  String get svTitle => 'Services';

  @override
  String get svLede => 'Everything you have as a member, in one place.';

  @override
  String svSearch(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Search $count services',
      one: 'Search 1 service',
    );
    return '$_temp0';
  }

  @override
  String get svSearchPlain => 'Search services';

  @override
  String get svAll => 'All';

  @override
  String get svChipMultitec => 'Multitec';

  @override
  String get svChipGoogle => 'Google';

  @override
  String get svChipCommunity => 'Community';

  @override
  String get svGroupSubs => 'Your subscriptions';

  @override
  String get svGroupMultitec => 'Multitec services';

  @override
  String get svGroupGoogle => 'Google Workspace';

  @override
  String get svGroupCommunity => 'Community';

  @override
  String get svGroupBoard => 'Board';

  @override
  String svFeeSub(String date) {
    return 'Active until $date';
  }

  @override
  String get svFeeSubNone => 'Become a member';

  @override
  String get svNoResults => 'No service matches';

  @override
  String svMinecraftOnline(String count) {
    return 'Online, $count players';
  }

  @override
  String get svMinecraftOffline => 'Offline now';

  @override
  String get svMinecraftSub => 'The association\'s server';

  @override
  String svBooksCount(String count) {
    return '$count books to read';
  }

  @override
  String get svBooksSub => 'Books to read';

  @override
  String get svInfoTitle => 'Multitec info';

  @override
  String get svInfoSub => 'Guides and documents for members';

  @override
  String get svPortalTitle => 'Member portal';

  @override
  String get svPortalSub => 'The classic member panel';

  @override
  String get svMailTitle => 'Mail';

  @override
  String get svMailSub => 'Your @multitecua.com account';

  @override
  String get svCalendarTitle => 'Calendar';

  @override
  String get svCalendarSub => 'Events and meetings';

  @override
  String get svDriveTitle => 'Your Drive';

  @override
  String get svDriveSub => '1 TB with your @multitecua.com account';

  @override
  String get svChatTitle => 'Google Chat';

  @override
  String get svChatSub => 'The association\'s chat';

  @override
  String get svDirectoryTitle => 'Member directory';

  @override
  String get svDirectorySub => 'Who is who in Multitec';

  @override
  String svDiscordOnline(String count) {
    return '$count online · voice and channels';
  }

  @override
  String get svDiscordSub => 'Voice and channels';

  @override
  String get svWebSub => 'The public website and the agenda';

  @override
  String get svClaudeBoardTitle => 'Claude: board view';

  @override
  String get svClaudeBoardSub => 'Free accounts and requests';

  @override
  String get svCmsTitle => 'Website editor';

  @override
  String get svCmsSub => 'Content of multitecua.com';

  @override
  String get svLibraryTitle => 'Library';

  @override
  String get yoMemberKicker => 'Multitec member';

  @override
  String get yoChangePhoto => 'Change photo';

  @override
  String get yoChangePhotoSub => 'Opens your Google account';

  @override
  String get yoNumberLabel => 'Member no.';

  @override
  String get yoNotifyChargesSub => 'Before each charge and if a payment fails.';

  @override
  String get yoNotifyEventsSub => 'When an event is added to the agenda.';

  @override
  String get yoNotifyClaudeSub => 'New, cancelled and changed accounts.';

  @override
  String get yoAppearance => 'Appearance';

  @override
  String get yoLanguage => 'Language';

  @override
  String get yoAccountSection => 'Your account';

  @override
  String get yoPayments => 'My payments';

  @override
  String get yoPaymentsSub => 'Your fee and its receipts';

  @override
  String get yoApplicationTitle => 'My application';

  @override
  String get yoHelpTitle => 'Help and ideas';

  @override
  String get yoHelpSub => 'Report a problem or suggest an idea';

  @override
  String get yoSignOut => 'Sign out';

  @override
  String get yoSignOutSub => 'You leave the app on this device';

  @override
  String get yoLeaveNote2 =>
      'Takes you to Cancel fee. You keep the days already paid.';

  @override
  String get yoLeaveCardTitle => 'Leave the association';

  @override
  String get phNoPhotoTitle => 'No profile photo';

  @override
  String get phPhotoTitle => 'Your profile photo';

  @override
  String get phBody =>
      'The app uses the photo of your @multitecua.com Google account. When you change it there, it shows here by itself.';

  @override
  String get phButton => 'Change photo in Google';

  @override
  String get phNote => 'Opens myaccount.google.com, outside the app.';

  @override
  String get phClose => 'Close';

  @override
  String avatarLabel(String name) {
    return 'Your profile: $name';
  }

  @override
  String railMember(String number) {
    return 'Member no. $number';
  }

  @override
  String get navNotices => 'Notices';

  @override
  String get clFullNoteMember =>
      'You are already in every Claude workspace, so none is left for another account.';

  @override
  String get hlBody =>
      'Tell the board about a fault or an idea. Your mail app opens with the message ready.';

  @override
  String get hlMail => 'Write to the board';

  @override
  String get hlGuides => 'See the member guides';

  @override
  String get mcVisitorTitle => 'Minecraft is for members.';

  @override
  String get mcVisitorBody =>
      'Become a member to play on the association\'s server.';

  @override
  String get mcNoAccessTitle => 'You have not allowed any connection yet.';

  @override
  String get mcNoAccessBody =>
      'Do it on minecraft.multitecua.com so you can play.';

  @override
  String get mcNoAccessBodyApp => 'Allow your current IP to play from here.';

  @override
  String get yoCardNoName => 'Not a member yet';

  @override
  String get plYourPlans => 'Your plans';

  @override
  String get agendaLede => 'Events, workshops and meetups of Multitec.';

  @override
  String get noticesLede => 'Charges, events and board notices.';

  @override
  String get yoLede => 'Your card, your notices and your account.';

  @override
  String get yoThemeSub => 'System follows your computer\'s mode.';

  @override
  String get yoLanguageSub => 'The app\'s, not the browser\'s.';

  @override
  String get agendaUpcoming => 'Upcoming';

  @override
  String get agendaPast => 'Already happened';

  @override
  String get eventWhen => 'When';

  @override
  String get eventWhere => 'Where';

  @override
  String get eventPrice => 'Price';

  @override
  String get eventAttending => 'Going';

  @override
  String get juntaNoPending =>
      'No sign-ups to approve. When one comes in, you review it here.';
}
