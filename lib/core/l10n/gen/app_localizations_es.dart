// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get home => 'Inicio';

  @override
  String get genericError => 'Ha ocurrido un error.';

  @override
  String get errorNetworkGeneric =>
      'Error de conexión. Revisa tu conexión a Internet.';

  @override
  String get errorTimeoutGeneric =>
      'La solicitud ha superado el tiempo de espera. Inténtalo de nuevo.';

  @override
  String get errorPermissionGeneric => 'Permiso denegado.';

  @override
  String get errorLocationGeneric =>
      'El servicio de ubicación no está disponible.';

  @override
  String get errorAuthenticationGeneric =>
      'Ha habido un problema de autenticación.';

  @override
  String get errorEmailAlreadyInUse => 'El correo electrónico ya está en uso.';

  @override
  String get errorInvalidCredentials => 'Credenciales inválidas.';

  @override
  String get errorWeakPassword => 'La contraseña es demasiado débil.';

  @override
  String get errorUserNotFound => 'Usuario no encontrado.';

  @override
  String get errorWrongPassword => 'Contraseña incorrecta.';

  @override
  String get errorDomainNotAllowed =>
      'Solo cuentas @multitecua.com pueden acceder.';

  @override
  String get errorNetworkBadCertificate =>
      'Fallo de conexión segura (error de certificado SSL).';

  @override
  String get errorHttp400BadRequest => 'Solicitud incorrecta.';

  @override
  String get errorHttp401Unauthorized => 'No autorizado.';

  @override
  String get errorHttp403Forbidden => 'Prohibido.';

  @override
  String get errorHttp404NotFound => 'Recurso no encontrado.';

  @override
  String get errorHttp409Conflict => 'Conflicto al procesar la solicitud.';

  @override
  String get errorHttp429TooManyRequests =>
      'Demasiadas solicitudes. Inténtalo de nuevo más tarde.';

  @override
  String get errorHttp5xxServer =>
      'Error del servidor. Inténtalo de nuevo más tarde.';

  @override
  String get joinedSchedulesNetworkError =>
      'No se han podido obtener tus eventos debido a un fallo de conexión';

  @override
  String get joinedSchedulesTimeoutError =>
      'No se han podido obtener tus eventos porque ha tardado demasiado';

  @override
  String get signInNetworkError =>
      'No se ha podido iniciar sesión debido a un fallo de conexión';

  @override
  String get signInTimeoutError =>
      'No se ha podido iniciar sesión porque ha tardado demasiado';

  @override
  String get details => 'Detalles';

  @override
  String get date => 'Fecha';

  @override
  String get time => 'Hora';

  @override
  String get location => 'Ubicación';

  @override
  String get attendees => 'Asistentes';

  @override
  String get joinEvent => 'Unirse al Evento';

  @override
  String get leaveEvent => 'Salir del Evento';

  @override
  String get joinActivity => 'Unirse a la Actividad';

  @override
  String get leaveActivity => 'Salir de la Actividad';

  @override
  String welcomeUser(Object name) {
    return '¡Bienvenido, $name!';
  }

  @override
  String get homeUpcomingSectionTitle => 'Próximos eventos y actividades';

  @override
  String get homeQuickActionsSectionTitle => 'Acciones rápidas';

  @override
  String get joinedSchedulesTitle => 'Mis actividades y eventos';

  @override
  String get joinedSchedulesEmptyTitle =>
      'No te has unido a ningún evento o actividad';

  @override
  String get joinedSchedulesEmptySubtitle =>
      'Explora los eventos y actividades disponibles para unirte';

  @override
  String get listErrorTitle => 'Error al cargar';

  @override
  String get retry => 'Reintentar';

  @override
  String get scheduleEmptyTitle => 'No hay eventos próximos';

  @override
  String get scheduleEmptySubtitle =>
      'Vuelve pronto para ver nuevos eventos y actividades';

  @override
  String get scheduleLoadError => 'Error al cargar eventos';

  @override
  String get seeMore => 'Ver más';

  @override
  String get events => 'eventos';

  @override
  String get developerSectionTitle => 'Desarrollador';

  @override
  String get developerClearDbTitle => 'Limpiar base de datos';

  @override
  String get developerClearDbSubtitle => 'Eliminar datos locales';

  @override
  String get signInWelcomeTitle => 'Bienvenido a Multitec';

  @override
  String get signInWelcomeDescription =>
      'Inicia sesión para acceder a la comunidad de Multitec UA';

  @override
  String get domainRestrictionNotice => 'Solo cuentas @multitecua.com';

  @override
  String get signInWithGoogle => 'Iniciar sesión con Google';

  @override
  String get signInHelpContent =>
      'Debes usar una cuenta de Google con el dominio @multitecua.com.\n\nSi necesitas acceso, contacta con tu coordinador o soporte.';

  @override
  String get understood => 'Entendido';

  @override
  String get needHelpQuestion => '¿Necesitas ayuda?';

  @override
  String get reportSentSuccess => 'Informe enviado correctamente';

  @override
  String get sending => 'Enviando…';

  @override
  String get sendReport => 'Enviar informe';

  @override
  String get noItemsAvailable => 'No hay elementos disponibles';

  @override
  String get eventDetailsTitle => 'Detalles del Evento';

  @override
  String get activityDetailsTitle => 'Detalles de la Actividad';

  @override
  String get eventInfoSectionTitle => 'Información del Evento';

  @override
  String get participationSectionTitle => 'Participación';

  @override
  String get registeredPeople => 'Personas inscritas';

  @override
  String get scheduleTabEvents => 'Eventos';

  @override
  String get scheduleTabActivities => 'Actividades';

  @override
  String get quickActionsEventsTitle => 'Eventos';

  @override
  String get quickActionsEventsSubtitle => 'Ver eventos';

  @override
  String get quickActionsActivitiesTitle => 'Actividades';

  @override
  String get quickActionsActivitiesSubtitle => 'Ver actividades';

  @override
  String get quickActionsSavedTitle => 'Mis guardados';

  @override
  String get quickActionsSavedSubtitle => 'Ver eventos y actividades guardados';

  @override
  String get confirm => 'Aceptar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get signOut => 'Cerrar sesión';

  @override
  String get signOutDialogTitle => 'Cerrar sesión';

  @override
  String get signOutDialogContent =>
      '¿Estás seguro de que quieres cerrar sesión?';

  @override
  String get signOutConfirm => 'Cerrar sesión';

  @override
  String get privacyPolicyPrefix => 'Al continuar aceptas la ';

  @override
  String get privacyPolicyLinkText => 'política de privacidad';

  @override
  String get privacyPolicySuffix => '.';

  @override
  String get privacyPolicyUrl => 'https://www.google.com';

  @override
  String get loadMoreError => 'Error al cargar más elementos';

  @override
  String get languageTitle => 'Idioma';

  @override
  String get themeSystemTitle => 'Tema del sistema';

  @override
  String get themeSystemSubtitle => 'Seguir configuración del dispositivo';

  @override
  String get themeLightTitle => 'Tema claro';

  @override
  String get helpAndFeedbackTitle => 'Ayuda y Feedback';

  @override
  String get contactDeveloperTitle => 'Contactar con el desarrollador';

  @override
  String get contactDeveloperSubtitle =>
      'Invitar a un café virtual y ponerse en contacto';

  @override
  String get contactDeveloperEmailSubject => 'Te invito a un café';

  @override
  String get contactDeveloperEmailBody =>
      '¡Hola! \n\nMe gustaría invitarte a un café virtual para charlar sobre Multitec UA y ponernos en contacto. \n\n¡Espero tu respuesta! \n\nSaludos, [ Tu Nombre ]';

  @override
  String get reportBugTitle => 'Reportar un bug / Sugerir una funcionalidad';

  @override
  String get reportBugSubtitle =>
      'Enviar reporte de errores o solicitar nuevas características';

  @override
  String get reportBugEmailSubject =>
      'Reporte de bug o solicitud de funcionalidad';

  @override
  String get reportBugEmailBody =>
      'Hola, \n\nHe encontrado un problem en Multitec UA que quiero reportar. Aquí están los detalles: \n[Descripción breve del bug o problem] \n\nDispositivo y versión del sistema operativo: \n[Información del dispositivo y versión del SO] \n\nO, \n\nTengo una idea para una nueva funcionalidad que podría ser genial para Multitec UA: \n[Descripción de la funcionalidad sugerida] \n\nGracias por tu atención. \n\nSaludos, [ Tu Nombre ]';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsPreferencesTitle => 'Preferencias';

  @override
  String get settingsHelpTitle => 'Ayuda';

  @override
  String get settingsAccountTitle => 'Cuenta';

  @override
  String get helpAndFeedbackSubtitle => 'Obtener ayuda y enviar comentarios';

  @override
  String get profileMySchedulesSectionTitle => 'Mis actividades y eventos';

  @override
  String get profileMySchedulesTitle => 'Mis actividades y eventos';

  @override
  String get profileMySchedulesSubtitle => 'Ver guardados';

  @override
  String get profileSettingsSectionTitle => 'Configuración';

  @override
  String get profileSettingsTitle => 'Ajustes';

  @override
  String get profileSettingsSubtitle => 'Tema, idioma y más';

  @override
  String get languageSpanish => 'Español';

  @override
  String get languageEnglish => 'Inglés';

  @override
  String get subTabTitle => 'Suscripciones';

  @override
  String get subTitleMembership => 'Cuota de socio';

  @override
  String get subTitleClaude => 'Claude Team';

  @override
  String get subStateActive => 'Al día';

  @override
  String get subStateExpiring => 'Caduca pronto';

  @override
  String get subStateExpired => 'Caducada';

  @override
  String get subStatePending => 'Pendiente de aprobación';

  @override
  String get subStateNoAutoRenew => 'Sin renovación automática';

  @override
  String get subStateNotMember => 'No eres socio';

  @override
  String subActiveSentence(String date) {
    return 'Tu cuota está pagada hasta el $date.';
  }

  @override
  String subExpiringSentence(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Te quedan $days días. Renueva ahora y no pierdes ningún día.',
      one: 'Te queda 1 día. Renueva ahora y no pierdes ningún día.',
      zero: 'Tu cuota caduca hoy. Renueva ahora y no pierdes ningún día.',
    );
    return '$_temp0';
  }

  @override
  String subExpiredSentence(String date) {
    return 'Tu cuota caducó el $date. Renuévala para volver a usar los servicios.';
  }

  @override
  String get subPendingSentence =>
      'Pagado. La junta aprueba tu alta en un máximo de 48 horas.';

  @override
  String subNoAutoRenewSentence(String date) {
    return 'Tu cuota está pagada hasta el $date y no se renovará sola.';
  }

  @override
  String get subNotMemberSentence =>
      'Hazte socio por 12 € al año y entra en Multitec.';

  @override
  String subDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días',
      one: '1 día',
      zero: 'Hoy',
    );
    return '$_temp0';
  }

  @override
  String get subPaidUntil => 'Pagado hasta';

  @override
  String get subNextCharge => 'Próximo cobro';

  @override
  String get subLastPayment => 'Último pago';

  @override
  String subMemberNumber(int number) {
    return 'Socio n.º $number';
  }

  @override
  String get subActionRenew => 'Renovar';

  @override
  String get subActionPay => 'Pagar';

  @override
  String get subActionJoin => 'Hacerme socio';

  @override
  String get subActionManageCard => 'Cambiar tarjeta';

  @override
  String get subActionInvoices => 'Ver facturas';

  @override
  String get subActionCancel => 'Cancelar suscripción';

  @override
  String get subActionConfirmCancel => 'Sí, cancelar';

  @override
  String get subActionKeep => 'Mantener mi cuota';

  @override
  String get subActionRequestSeat => 'Pedir una plaza';

  @override
  String get subActionCancelSeat => 'Cancelar mi plaza';

  @override
  String get subActionChangeTier => 'Cambiar de modalidad';

  @override
  String get subRenewNoLoss =>
      'No pierdes días: el nuevo año empieza cuando termina el actual.';

  @override
  String subRenewNewDate(String date) {
    return 'Quedará pagada hasta el $date.';
  }

  @override
  String subRenewAmount(String amount) {
    return 'Pagas $amount hoy.';
  }

  @override
  String subRenewKeeps(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Se conservan tus $days días restantes.',
      one: 'Se conserva tu día restante.',
    );
    return '$_temp0';
  }

  @override
  String get subCancelTitle => 'Antes de cancelar';

  @override
  String subCancelAccessUntil(String date) {
    return 'Seguirás siendo socio hasta el $date.';
  }

  @override
  String get subCancelKept => 'Hasta esa fecha conservas';

  @override
  String get subCancelLost => 'Después pierdes';

  @override
  String get subCancelUnaffected => 'No cambia';

  @override
  String get subCancelSeatSeparate =>
      'Tu plaza de Claude es otra suscripción y no se cancela.';

  @override
  String get subBenefitMemberAccess => 'Acceso de socio';

  @override
  String get subBenefitWorkspace => 'Tu cuenta @multitecua.com';

  @override
  String get subBenefitDrive => 'Tus archivos de Drive';

  @override
  String get subBenefitEvents => 'Eventos para socios';

  @override
  String get subBenefitClaudeSeat => 'Tu plaza de Claude';

  @override
  String get subClaudeStateNone => 'Sin plaza';

  @override
  String get subClaudeStateRequested => 'Solicitado';

  @override
  String get subClaudeStateActive => 'Activo';

  @override
  String get subClaudeStateCancelling => 'Se cancela';

  @override
  String get subClaudeStateCancelled => 'Cancelado';

  @override
  String get subClaudeTierStandard => 'Estándar';

  @override
  String get subClaudeTierPremium => 'Premium';

  @override
  String subClaudeNextCharge(String date) {
    return 'Próximo cobro el día 28: $date';
  }

  @override
  String subClaudeCapacity(int free, int total) {
    return '$free de $total plazas libres';
  }

  @override
  String get subClaudeFull => 'No quedan plazas libres.';

  @override
  String subClaudePerMonth(String amount) {
    return '$amount al mes';
  }

  @override
  String subClaudeCancellingUntil(String date) {
    return 'Tu plaza funciona hasta el $date.';
  }

  @override
  String get subClaudeNoneSentence => 'Pide una plaza y empieza hoy.';

  @override
  String subUpdatedAgo(int minutes) {
    return 'Actualizado hace $minutes min';
  }

  @override
  String get subStaleNotice =>
      'No se ha podido actualizar. Se muestran los últimos datos.';

  @override
  String get subLoadError => 'No se han podido cargar tus suscripciones.';

  @override
  String get navPlanes => 'Planes';

  @override
  String get navAgenda => 'Agenda';

  @override
  String get navServices => 'Servicios';

  @override
  String get navMe => 'Yo';

  @override
  String get navBoard => 'Junta';

  @override
  String homeGreeting(String name) {
    return 'Hola, $name';
  }

  @override
  String get homeTitle => 'Tus planes';

  @override
  String get homeNextTitle => 'Lo siguiente';

  @override
  String get homeNotifications => 'Avisos';

  @override
  String get homeAccount => 'Tu cuenta';

  @override
  String homeEventMeta(String time, String place) {
    return '$time · $place';
  }

  @override
  String homeNoticeMeta(String when) {
    return 'Aviso de la junta · $when';
  }

  @override
  String get feeKicker => 'Cuota de socio';

  @override
  String get feeStatusPaid => 'Pagada';

  @override
  String feeStatusExpiring(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Caduca en $days d',
      one: 'Caduca en 1 d',
      zero: 'Caduca hoy',
    );
    return '$_temp0';
  }

  @override
  String get feeStatusExpired => 'Caducada';

  @override
  String get feeStatusPending => 'Pendiente';

  @override
  String get feeStatusNone => 'Sin cuota';

  @override
  String get feeUnitDays => 'días de cuota';

  @override
  String get feeUnitYear => 'año';

  @override
  String get feeRingBoard => 'junta';

  @override
  String feeSentActive(String date) {
    return 'Pagada hasta el $date.';
  }

  @override
  String feeSentActiveSub(String amount) {
    return 'Se renueva sola ese día por $amount.';
  }

  @override
  String feeSentExpiring(String date) {
    return 'Hasta el $date.';
  }

  @override
  String feeSentExpired(String date) {
    return 'Cerró el $date.';
  }

  @override
  String get feeSentPending =>
      'Pago recibido. La junta aprueba en un máximo de 48 h.';

  @override
  String feeSentNoAuto(String date) {
    return 'Hasta el $date.';
  }

  @override
  String get feeSentNone => 'No eres socio. Una cuota al año.';

  @override
  String get feeActManage => 'Gestionar cuota';

  @override
  String get feeActPayments => 'Pagos y tarjeta';

  @override
  String get feeActRenew => 'Renovar';

  @override
  String get feeActRejoin => 'Volver a ser socio';

  @override
  String get feeActViewRequest => 'Ver mi solicitud';

  @override
  String get feeActReactivate => 'Reactivar renovación';

  @override
  String get feeActJoin => 'Únete a Multitec';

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
  String get seatStatusActive => 'Activa';

  @override
  String get seatStatusRequested => 'Solicitada';

  @override
  String get seatStatusNone => 'Sin plaza';

  @override
  String get seatStatusCancelling => 'Se cancela';

  @override
  String get seatStatusCancelled => 'Cancelada';

  @override
  String get seatStatusFull => 'Completo';

  @override
  String get seatUnitDays => 'días al cobro';

  @override
  String seatSentActive(String amount, String date) {
    return 'Cobro de $amount el $date.';
  }

  @override
  String seatCapacityLeft(int free, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      free,
      locale: localeName,
      other: 'Quedan $free plazas de $total.',
      one: 'Queda 1 plaza de $total.',
      zero: 'No quedan plazas de $total.',
    );
    return '$_temp0';
  }

  @override
  String get seatSentRequested =>
      'Pago recibido. La invitación llega a tu correo @multitecua.com, normalmente en minutos.';

  @override
  String get seatSentNone => 'Claude Team a mitad de precio, solo para socios.';

  @override
  String seatSentCancelling(String date) {
    return 'Funciona hasta el $date. No habrá más cobros.';
  }

  @override
  String get seatSentCancelled => 'Tu plaza terminó. Puedes pedir otra.';

  @override
  String get seatSentFull => 'Programa completo. Ahora no quedan plazas.';

  @override
  String get seatActManage => 'Gestionar plaza';

  @override
  String get seatActPayments => 'Pagos';

  @override
  String get seatActRequest => 'Pedir plaza';

  @override
  String get seatActFull => 'Programa completo';

  @override
  String get feeManageTitle => 'Mi cuota';

  @override
  String get feeCancelBtn => 'Cancelar cuota';

  @override
  String get feeCancelNote =>
      'Conservas el año pagado. Dos pasos, sin salir de la app.';

  @override
  String get feeCardSection => 'Tarjeta y recibos (en Stripe)';

  @override
  String get feeCardChange => 'Cambiar tarjeta';

  @override
  String get feeCardNote =>
      'Cambiar la tarjeta y ver los recibos abre el portal de Stripe en el navegador.';

  @override
  String feeAutoOn(String amount) {
    return 'Renovación automática activa: se cobran $amount ese día.';
  }

  @override
  String get feeAutoOff => 'Sin renovación automática.';

  @override
  String get feePaymentsSection => 'Pagos';

  @override
  String get feeAnnual => 'Cuota anual';

  @override
  String get feeNoPayments => 'No hay recibos en Stripe para esta cuota.';

  @override
  String feeYearStart(String date) {
    return '$date';
  }

  @override
  String get feeYearToday => 'hoy';

  @override
  String get renewTitle => 'Renovar';

  @override
  String get renewHeading => 'Renueva tu cuota';

  @override
  String get renewNoLossTitle => 'No pierdes días';

  @override
  String renewNewDate(String date) {
    return 'Nueva fecha: $date';
  }

  @override
  String renewRunning(String date) {
    return 'Tu año actual sigue hasta el $date. La nueva cuota empieza ese día.';
  }

  @override
  String get renewEnded => 'Tu cuota ya caducó. La nueva cuota empieza hoy.';

  @override
  String renewKept(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Se conservan $days días.',
      one: 'Se conserva 1 día.',
      zero: 'No queda ningún día por conservar.',
    );
    return '$_temp0';
  }

  @override
  String renewPay(String amount) {
    return 'Pagar $amount y renovar';
  }

  @override
  String get renewStripeNote =>
      'Pago en Stripe. Puedes cancelar cuando quieras.';

  @override
  String get renewAutoTitle => 'Renovación automática';

  @override
  String get renewAutoHeading => 'Nada que hacer';

  @override
  String renewAutoBody(String date, String amount) {
    return 'Tu cuota se renovará sola el $date por $amount.';
  }

  @override
  String get renewAutoNote =>
      'Puedes cancelarla cuando quieras desde Gestionar cuota.';

  @override
  String get payTitle => 'Tarjeta y recibos';

  @override
  String get payHeading => 'Tu tarjeta vive en Stripe';

  @override
  String get payStep1 => 'Se abre el portal de Stripe';

  @override
  String get payStep1Sub => 'En el navegador, con tu sesión segura.';

  @override
  String get payStep2 => 'Cambia la tarjeta o descarga recibos';

  @override
  String get payStep2Sub => 'Stripe guarda los datos de pago, la app no.';

  @override
  String get payStep3 => 'Vuelve a la app';

  @override
  String get payStep3Sub => 'Puede tardar unos minutos en aparecer.';

  @override
  String get payOpen => 'Abrir Stripe';

  @override
  String cancelStepOf(int step) {
    return 'Paso $step de 2';
  }

  @override
  String get cancelHeading => '¿Qué pasa si cancelas?';

  @override
  String get cancelConfirmHeading => 'Confirma la cancelación';

  @override
  String cancelKeepsUntil(String date) {
    return 'Conservas todo hasta el $date';
  }

  @override
  String get cancelNoMoreCharges => 'No habrá más cobros';

  @override
  String get cancelLostTitle => 'Después de esa fecha';

  @override
  String get cancelUnaffectedTitle => 'No cambia';

  @override
  String get cancelReasonTitle => '¿Por qué te vas? (opcional)';

  @override
  String get cancelReasonUse => 'No uso los servicios';

  @override
  String get cancelReasonLeave => 'Termino mis estudios';

  @override
  String get cancelReasonOther => 'Otro motivo';

  @override
  String get cancelContinue => 'Continuar';

  @override
  String get cancelConfirm => 'Cancelar cuota';

  @override
  String get cancelKeep => 'Mantener mi cuota';

  @override
  String get cancelDoneTitle => 'Renovación cancelada';

  @override
  String cancelDoneBody(String date) {
    return 'Sigues siendo socio hasta el $date. No habrá más cobros.';
  }

  @override
  String get cancelBackToPlans => 'Volver a Planes';

  @override
  String get cancelStripeNote => 'Termina en Stripe, se abre en el navegador.';

  @override
  String get joinTitle => 'Únete';

  @override
  String get joinHeading => 'Únete a Multitec';

  @override
  String get joinPriceUnit => 'al año';

  @override
  String get joinPriceLine =>
      'Una cuota al año y estás dentro. Puedes cancelar cuando quieras y conservas el año pagado.';

  @override
  String get joinStep1 => 'Paga la cuota';

  @override
  String get joinStep1Sub =>
      'Con tarjeta, en Stripe. Stripe te pide tu DNI y un correo personal.';

  @override
  String get joinStep2 => 'La junta aprueba tu alta';

  @override
  String get joinStep2Sub => 'Paso manual, hasta 48 horas.';

  @override
  String get joinStep3 => 'Recibe la bienvenida';

  @override
  String get joinStep3Sub => 'Tu cuenta, los grupos y el pack de bienvenida.';

  @override
  String get joinRefundTitle => 'Si no se aprueba, se devuelve';

  @override
  String get joinRefundBody =>
      'El dinero vuelve a tu tarjeta solo, en unos 3 días laborables.';

  @override
  String get joinIncludes => 'Qué incluye';

  @override
  String get joinPerk1 => 'Cuenta @multitecua.com con 1 TB de Drive';

  @override
  String get joinPerk2 => 'Claude a mitad de precio';

  @override
  String get joinPerk3 => 'Multicasa: coworking, 3D, electrónica';

  @override
  String get joinPerk4 => 'Servidor de Minecraft solo para socios';

  @override
  String get joinPerk5 => 'Voz y voto en asambleas';

  @override
  String joinPay(String amount) {
    return 'Pagar $amount y unirme';
  }

  @override
  String get joinSecure => 'Pago seguro con Stripe.';

  @override
  String get seatManageTitle => 'Mi plaza de Claude';

  @override
  String get seatManagePortalSection => 'Pagos y tarjeta (en Stripe)';

  @override
  String get seatManagePortalBtn => 'Pagos y tarjeta';

  @override
  String get seatManagePortalNote =>
      'Se abre el portal de Stripe en el navegador.';

  @override
  String get seatCancelBtn => 'Cancelar plaza';

  @override
  String get seatCancelNote =>
      'La plaza sigue activa hasta el día del cobro. Dos pasos.';

  @override
  String get seatReqTitle => 'Pedir plaza';

  @override
  String get seatReqHeading => 'Pide tu plaza de Claude';

  @override
  String get seatReqSub =>
      'Claude Team a mitad de precio, solo para socios. Cobro mensual el día 28.';

  @override
  String get seatTierStandardDesc =>
      'Uso diario, más límite que la versión gratuita';

  @override
  String get seatTierPremiumDesc => 'Para trabajo intensivo, límite mayor';

  @override
  String get seatPerMonth => 'al mes';

  @override
  String get seatPricePending => 'Precio por confirmar';

  @override
  String ladderPlan(String tier) {
    return 'Modalidad $tier';
  }

  @override
  String get ladderPublic => 'Precio público';

  @override
  String get ladderWith => 'Con Multitec';

  @override
  String ladderDiscount(int percent) {
    return '$percent % menos';
  }

  @override
  String get ladderToday => 'Pagas hoy';

  @override
  String ladderDays(int days, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Son los $days días hasta el $date.',
      one: 'Es 1 día hasta el $date.',
    );
    return '$_temp0';
  }

  @override
  String ladderThen(String date) {
    return 'Desde el $date, cada mes';
  }

  @override
  String get seatCapTitle => 'Plazas libres';

  @override
  String seatCapLeft(int free, int total) {
    return 'quedan $free de $total';
  }

  @override
  String get seatInviteNote =>
      'La invitación llega a tu correo @multitecua.com, normalmente en minutos.';

  @override
  String seatReqPay(String amount) {
    return 'Pagar $amount y pedir plaza';
  }

  @override
  String get seatReqStripe => 'Pago en Stripe. Puedes cancelar cuando quieras.';

  @override
  String get seatCancelHeading => '¿Cancelar tu plaza?';

  @override
  String seatCancelKeeps(String date) {
    return 'Mantienes la plaza hasta el $date';
  }

  @override
  String get seatCancelRemoved => 'Después se retira tu plaza de Claude Team';

  @override
  String get seatCancelConfirmBtn => 'Cancelar plaza';

  @override
  String get seatCancelKeepBtn => 'Mantener mi plaza';

  @override
  String get seatCancelDoneTitle => 'Plaza cancelada';

  @override
  String seatCancelDoneBody(String date) {
    return 'Tu plaza funciona hasta el $date. No habrá más cobros.';
  }

  @override
  String get applicationTitle => 'Mi solicitud';

  @override
  String get applicationHeading => 'La junta revisa tu alta';

  @override
  String get applicationPaid => 'Pago recibido';

  @override
  String get applicationPaidSub => 'Tu cuota está pagada.';

  @override
  String get applicationReview => 'Aprobación de la junta';

  @override
  String get applicationReviewSub => 'Paso manual, hasta 48 horas.';

  @override
  String get applicationWelcome => 'Bienvenida';

  @override
  String get applicationWelcomeSub =>
      'Tu cuenta, los grupos y el pack de bienvenida.';

  @override
  String get applicationNone => 'No tienes ninguna solicitud abierta.';

  @override
  String offlineBanner(int minutes) {
    return 'Sin conexión. Datos de hace $minutes min.';
  }

  @override
  String get offlineBannerNoAge => 'Sin conexión. No hay datos guardados.';

  @override
  String get updatedNow => 'Actualizado ahora';

  @override
  String get errorCardTitle => 'No se ha podido cargar';

  @override
  String get errorCardBody =>
      'Algo ha fallado al cargar tus datos. Inténtalo de nuevo.';

  @override
  String get seatSoon => 'Próximamente';

  @override
  String get feeFailedHint => 'Actualiza tu tarjeta para no perder la cuota.';

  @override
  String get seatFailedHint => 'Actualiza tu tarjeta para no perder la plaza.';

  @override
  String get placeholderOldSchedule => 'Ver actividades y eventos';

  @override
  String get demoSwitchTitle => 'Escenario de demostración';

  @override
  String get demoSwitchHint => 'Cambia quién eres para ver cada estado.';

  @override
  String get commonRefresh => 'Actualizar';

  @override
  String get commonBack => 'Atrás';

  @override
  String get commonOpensStripe => 'Se abre en el navegador';

  @override
  String get commonOpenFailed => 'No se ha podido abrir la página.';

  @override
  String get stepReview => 'Revisa';

  @override
  String get stepPay => 'Paga';

  @override
  String get stepDone => 'Listo';

  @override
  String get stepWhatHappens => 'Qué pasa';

  @override
  String get stepConfirm => 'Confirmar';

  @override
  String get renewRowLeft => 'Hoy te quedan';

  @override
  String renewRowDaysValue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días',
      one: '1 día',
      zero: '0 días',
    );
    return '$_temp0';
  }

  @override
  String get renewRowEnds => 'Caduca el';

  @override
  String get renewRowPay => 'Pagas hoy';

  @override
  String get renewNoLossHeader => 'No pierdes días';

  @override
  String get renewNewDateLabel => 'Tu nueva fecha será';

  @override
  String get renewNoSurprises => 'Sin sorpresas.';

  @override
  String renewNoSurprisesBody(String amount, String date) {
    return 'Pagas $amount una vez en Stripe. Después, la renovación automática queda activa y se cobra el $date. Puedes cancelarla cuando quieras.';
  }

  @override
  String renewContinue(String amount) {
    return 'Continuar al pago · $amount';
  }

  @override
  String get renewNotNow => 'Ahora no';

  @override
  String renewIntroExpiring(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días',
      one: '1 día',
      zero: 'menos de un día',
    );
    return 'Tu cuota caduca en $_temp0 y no tiene renovación automática. Renovar ahora no pierde ningún día.';
  }

  @override
  String get renewIntroExpired =>
      'Tu cuota caducó. Al renovar, el nuevo año empieza hoy.';

  @override
  String get cancelRowFee => 'Cuota';

  @override
  String cancelRowFeeValue(String amount) {
    return 'Socio Multitec · $amount/año';
  }

  @override
  String get cancelRowUntil => 'Sigues como socio hasta';

  @override
  String get cancelRowLast => 'Último cobro';

  @override
  String get cancelRowFuture => 'Cobros futuros';

  @override
  String get cancelRowNone => 'Ninguno';

  @override
  String get cancelReasonNote =>
      'Sin elegir ninguno también vale. Se guarda sin tu nombre para mejorar la asociación.';

  @override
  String get cancelReasonHeader => 'Un motivo (opcional)';

  @override
  String get feeSentExpiringSub => 'Sin renovación automática.';

  @override
  String get feeSentNoAutoSub => 'No habrá cobro.';

  @override
  String get feeSentExpiredSub =>
      'Tu cuenta @multitecua.com se cierra tras el año pagado.';

  @override
  String get seatToday => 'Hoy';

  @override
  String get seatUnitToday => 'se cobra';

  @override
  String seatUnitDaysN(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'días al cobro',
      one: 'día al cobro',
    );
    return '$_temp0';
  }

  @override
  String get feeStatusFailed => 'Cobro fallido';

  @override
  String get seatStatusFailed => 'Cobro fallido';

  @override
  String get feeSentFailed => 'El último cobro no se pudo hacer.';

  @override
  String get seatSentFailed => 'El último cobro de tu plaza no se pudo hacer.';

  @override
  String feeFailedUntil(String date) {
    return 'Actualiza tu tarjeta antes del $date.';
  }

  @override
  String seatFailedUntil(String date) {
    return 'Actualiza tu tarjeta antes del $date para no perder la plaza.';
  }

  @override
  String get feeActUpdateCard => 'Actualizar tarjeta';

  @override
  String get cancelReactivate => 'Reactivar la renovación';

  @override
  String get seatReactivate => 'Reactivar la plaza';

  @override
  String get seatActJoinFirst => 'Hazte socio para pedir plaza';

  @override
  String get seatSentVisitor =>
      'Los socios tienen Claude Team a mitad de precio.';

  @override
  String get agendaEmptyTitle => 'No hay eventos en esta categoría';

  @override
  String get agendaEmptyBody => 'Prueba con otro filtro.';

  @override
  String get eventAddToCalendar => 'Añadir al calendario';

  @override
  String eventAttendees(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas apuntadas',
      one: '1 persona apuntada',
      zero: 'Nadie apuntado todavía',
    );
    return '$_temp0';
  }

  @override
  String get eventCatGamejam => 'GameJam';

  @override
  String get eventCatSocial => 'Social';

  @override
  String get eventCatTalk => 'Charla';

  @override
  String get eventCatRockets => 'Cohetes';

  @override
  String get eventCatWorkshop => 'Taller';

  @override
  String get eventDetailTitle => 'Evento';

  @override
  String get eventFilterAll => 'Todo';

  @override
  String get eventFilterRockets => 'Cohetes';

  @override
  String get eventFilterTalks => 'Charlas';

  @override
  String get eventFilterWorkshops => 'Talleres';

  @override
  String get eventFree => 'gratis';

  @override
  String get eventGoing => 'Apuntarme';

  @override
  String get eventGoingRemove => 'Apuntado, quitar';

  @override
  String get eventNotFound => 'Este evento no existe.';

  @override
  String get eventSignupEventbrite => 'Inscribirme en Eventbrite';

  @override
  String get juntaTitle => 'Cómo va la asociación';

  @override
  String get juntaMembers => 'socios activos';

  @override
  String get juntaRenewals => 'renuevan en 30 días';

  @override
  String juntaSeats(int total) {
    return 'de $total plazas Claude en uso';
  }

  @override
  String get juntaApprovals => 'Altas por aprobar';

  @override
  String get juntaNoApprovals => 'No hay altas pendientes.';

  @override
  String juntaPaidAgo(int hours, int left) {
    return 'Pagó hace $hours h · quedan $left h';
  }

  @override
  String get juntaReview => 'Revisar';

  @override
  String get juntaApprove => 'Aprobar alta';

  @override
  String get juntaReject => 'Rechazar y devolver el pago';

  @override
  String get juntaServices => 'Servicios de la asociación';

  @override
  String get juntaLinks => 'Enlaces de la junta';

  @override
  String get linkFavourite => 'Marcar como favorito';

  @override
  String get linkUnfavourite => 'Quitar de favoritos';

  @override
  String get minecraftTitle => 'Minecraft';

  @override
  String get minecraftKicker => 'Servidor de Minecraft';

  @override
  String get minecraftPlayers => 'jugadores conectados';

  @override
  String minecraftVersion(String version) {
    return 'Versión $version';
  }

  @override
  String get minecraftEditions => 'Java y Bedrock';

  @override
  String get minecraftCopy => 'Copiar dirección';

  @override
  String get minecraftCopied => 'Dirección copiada';

  @override
  String get minecraftSwitchNote =>
      'Nintendo Switch: usa el DNS del router que te explica la guía.';

  @override
  String get minecraftAccess => 'Tu acceso';

  @override
  String get minecraftAuthorised => 'Autorizado';

  @override
  String get minecraftNotAllowed => 'Sin acceso';

  @override
  String get minecraftDaysUnit => 'días';

  @override
  String minecraftAccessLasts(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Tu acceso vale $days días más',
      one: 'Tu acceso vale 1 día más',
      zero: 'Tu acceso caduca hoy',
    );
    return '$_temp0';
  }

  @override
  String minecraftExpires(String date) {
    return 'Caduca el $date. Al caducar, vuelves a permitir tu IP.';
  }

  @override
  String get minecraftAllowed => 'Direcciones autorizadas';

  @override
  String minecraftCount(int used, int max) {
    return '$used de $max';
  }

  @override
  String minecraftAdded(String date) {
    return 'añadida $date';
  }

  @override
  String get minecraftRemove => 'Quitar dirección';

  @override
  String get minecraftIpMissing => 'Tu IP actual no está en la lista.';

  @override
  String get minecraftIpMissingBody =>
      'Permítela para jugar desde aquí. El cambio puede tardar unos minutos.';

  @override
  String get minecraftAllowMine => 'Permitir mi IP actual';

  @override
  String get minecraftAllowNote =>
      'Se guarda 365 días. Puedes quitarla cuando quieras.';

  @override
  String get minecraftLimit =>
      'Has llegado al límite. Quita una dirección para añadir otra.';

  @override
  String get noticeTitle => 'Aviso';

  @override
  String get noticeOpen => 'Abrir documento';

  @override
  String get noticesAll => 'Todos';

  @override
  String get noticesCharges => 'Cobros';

  @override
  String get noticesEvents => 'Eventos';

  @override
  String get noticesMarkRead => 'Marcar leídos';

  @override
  String get noticesEmpty => 'No hay avisos aquí.';

  @override
  String get offlineActionsNote => 'Los botones vuelven cuando haya conexión.';

  @override
  String servicesSearchHint(int count) {
    return 'Buscar entre $count enlaces';
  }

  @override
  String get servicesNoResults => 'Ningún enlace coincide';

  @override
  String servicesClaudeSeat(String tier) {
    return 'Tu plaza $tier';
  }

  @override
  String get servicesClaudeNone => 'Sin plaza todavía';

  @override
  String servicesCloudApps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count apps desplegadas',
      one: '1 app desplegada',
      zero: 'Sin apps desplegadas',
    );
    return '$_temp0';
  }

  @override
  String get servicesCloudTitle => 'Tus apps en Cloud';

  @override
  String get servicesCloudNone => 'Todavía no has desplegado ninguna app.';

  @override
  String servicesMinecraftPlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jugadores ahora',
      one: '1 jugador ahora',
    );
    return '$_temp0';
  }

  @override
  String get servicesLibrary => 'Biblioteca';

  @override
  String servicesLibraryBooks(int books) {
    final intl.NumberFormat booksNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String booksString = booksNumberFormat.format(books);

    return '$booksString libros';
  }

  @override
  String get servicesInfoHub => 'Info hub';

  @override
  String get servicesInfoHubSub => 'Anuncios, documentos y guías para socios';

  @override
  String get servicesCommunity => 'Comunidad y novedades';

  @override
  String servicesDiscordOnline(int online) {
    return '$online socios conectados';
  }

  @override
  String get servicesDriveNews => 'Novedades en el Drive';

  @override
  String servicesDriveNewsSub(int docs) {
    return '$docs documentos nuevos esta semana';
  }

  @override
  String get servicesFavourites => 'Favoritos';

  @override
  String get servicesDirectory => 'Directorio';

  @override
  String get statusOnline => 'En línea';

  @override
  String get statusOffline => 'Sin conexión';

  @override
  String get statusDeploying => 'Desplegando';

  @override
  String get statusStopped => 'Parada';

  @override
  String get statusFailed => 'Con fallo';

  @override
  String get statusOk => 'Al día';

  @override
  String get whenToday => 'hoy';

  @override
  String whenDaysAgo(int days) {
    return 'hace $days d';
  }

  @override
  String get yoFee => 'Mi cuota y pagos';

  @override
  String yoFeeSub(String date) {
    return 'Pagada hasta $date';
  }

  @override
  String get yoApplicationPending => 'En revisión por la junta';

  @override
  String get yoApplicationApproved => 'Aprobada';

  @override
  String get yoNotices => 'Avisos';

  @override
  String get yoNoticesNone => 'Todo al día';

  @override
  String yoNoticesUnread(int unread) {
    return '$unread sin leer';
  }

  @override
  String get yoSettings => 'Ajustes';

  @override
  String get yoTheme => 'Tema';

  @override
  String get yoThemeLight => 'Claro';

  @override
  String get yoThemeSystem => 'Sistema';

  @override
  String get yoThemeDark => 'Oscuro';

  @override
  String get yoNotifyCharges => 'Cobros y renovación';

  @override
  String get yoNotifyEvents => 'Eventos nuevos';

  @override
  String get yoNotifyClaude => 'Avisos de Claude';

  @override
  String get yoHelp => 'Ayuda';

  @override
  String get yoLeave => 'Salir de Multitec';

  @override
  String get yoLeaveNote => 'Lleva a Cancelar cuota: conservas el año pagado.';

  @override
  String get yoCardMember => 'Socio de Multitec';

  @override
  String get yoCardVisitor => 'Visitante';

  @override
  String yoCardNumber(String number) {
    return 'N.º $number';
  }

  @override
  String get yoCardValidUntil => 'Válido hasta';

  @override
  String get yoCardPaid => 'Cuota pagada';

  @override
  String seatSentActiveToday(String amount) {
    return 'Cobro de $amount hoy.';
  }

  @override
  String seatTierLine(String tier) {
    return 'Modalidad $tier';
  }

  @override
  String get seatActNotify => 'Avisarme cuando haya plaza';

  @override
  String get seatWaitlistDone => 'Recibirás un aviso cuando haya plaza.';

  @override
  String get feeUnitPaidDays => 'días de cuota pagada';

  @override
  String seatManageSentence(String date) {
    return 'Mantienes la plaza hasta el $date. Cancelar son dos pasos, sin salir de la app.';
  }

  @override
  String get seatTimelineRequested => 'Solicitada';

  @override
  String get seatTimelineRequestedSub => 'Pediste la plaza.';

  @override
  String get seatTimelinePaid => 'Pago confirmado';

  @override
  String get seatTimelinePaidSub => 'El primer cobro se hizo en Stripe.';

  @override
  String get seatTimelineActive => 'Plaza activa';

  @override
  String get seatTimelineActiveSub => 'Tu cuenta de Claude Team está lista.';

  @override
  String get seatIndependentTitle => 'Es independiente de tu cuota';

  @override
  String get seatIndependentBody =>
      'Si dejas Multitec, la plaza de Claude no se cancela sola. Cancélala aquí.';

  @override
  String get seatChangeTierTitle => 'Cambiar de modalidad';

  @override
  String get seatChangeTierBody =>
      'Cancela y pide la otra modalidad. Pierdes la plaza si el programa se llena entre un paso y otro.';

  @override
  String get cancelAccountCloses =>
      'Después, tu cuenta @multitecua.com y el acceso de socio se cierran';

  @override
  String get cancelNoRefund => 'No hay devolución: el año ya está pagado';

  @override
  String get cancelClaudeSeparate =>
      'Tu plaza de Claude es independiente y sigue igual';

  @override
  String get cancelCanReturn => 'Puedes volver a ser socio cuando quieras';

  @override
  String applicationPendingLeft(int hours) {
    return 'Quedan unas $hours h.';
  }

  @override
  String get applicationApprovedHeading => 'Tu alta fue aprobada';

  @override
  String get applicationApprovedBody => 'Ya eres socio de Multitec.';

  @override
  String get applicationRejectedHeading => 'La junta no aprobó tu alta';

  @override
  String get applicationRejectedBody =>
      'El pago se devolverá a tu tarjeta en unos 3 días laborables.';

  @override
  String get applicationRefundedHeading => 'Pago devuelto';

  @override
  String get applicationRefundedBody =>
      'El dinero ya volvió a tu tarjeta. Puedes pedir el alta otra vez cuando quieras.';

  @override
  String yoApplicationApprovedOn(String date) {
    return 'Aprobada el $date';
  }

  @override
  String get yoApplicationRejected => 'No aprobada';

  @override
  String get yoApplicationRefunded => 'Pago devuelto';

  @override
  String get notFoundTitle => 'Página no encontrada';

  @override
  String get notFoundHeading => 'No se encontró la página';

  @override
  String get notFoundBody => 'La página que buscas no existe o ha sido movida.';

  @override
  String get notFoundHome => 'Ir al inicio';

  @override
  String get eventGoingShort => 'Apuntado';

  @override
  String get seatTimelineTitle => 'Tu plaza paso a paso';

  @override
  String get cancelHeadingKeeps => 'Cuando termine tu año';

  @override
  String get offlineBannerFresh => 'Sin conexión. Datos de hace un momento.';

  @override
  String renewIntroExpiringPlain(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días',
      one: '1 día',
      zero: 'menos de un día',
    );
    return 'Tu cuota caduca en $_temp0 y no tiene renovación automática.';
  }

  @override
  String get renewNewYearHeader => 'Tu nueva cuota';

  @override
  String get renewStartsOnPayment => 'La nueva cuota empieza el día que pagas.';

  @override
  String get eventMoreInfo => 'Ver el evento';

  @override
  String get minecraftManageOnWeb => 'Gestionar mis conexiones';

  @override
  String get minecraftManageOnWebHint =>
      'Autorizar o quitar una conexión se hace en minecraft.multitecua.com.';

  @override
  String get errorResumeInstead =>
      'Tu cuota sigue en marcha. Reactívala desde Gestionar cuota, sin pagar de nuevo.';

  @override
  String get errorNotAvailable =>
      'Esta acción todavía no está disponible aquí.';

  @override
  String eventDateRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get agendaPastTitle => 'Ya pasaron';

  @override
  String get inStripeTitle => 'Termina en Stripe';

  @override
  String get inStripeOpen => 'Abrir Stripe';

  @override
  String get inStripeNotOpened => '¿No se ha abierto? Pulsa Abrir Stripe.';

  @override
  String get inStripeCancelFeeBody =>
      'La cancelación se confirma en la página de Stripe, en otra pestaña. Hasta que la confirmes allí, tu cuota se sigue renovando.';

  @override
  String get inStripeResumeFeeBody =>
      'La renovación se activa en la página de Stripe, en otra pestaña. Hasta que la confirmes allí, tu cuota no se renueva.';

  @override
  String get inStripeCancelSeatBody =>
      'La cancelación se confirma en la página de Stripe, en otra pestaña. Hasta que la confirmes allí, tu plaza se sigue cobrando.';

  @override
  String get inStripeResumeSeatBody =>
      'Mantener la plaza se confirma en la página de Stripe, en otra pestaña. Hasta que lo confirmes allí, la plaza se cancela en la fecha prevista.';

  @override
  String get seatCancelIntro =>
      'Tu cuota de socio no cambia. Esto es lo que ocurre con Claude.';

  @override
  String seatCancelRowKeeps(String date) {
    return 'Mantienes la plaza hasta el $date.';
  }

  @override
  String seatCancelRowKeepsDetail(String amount) {
    return 'El día antes del próximo cobro de $amount.';
  }

  @override
  String get seatCancelRowKeepsDetailNoAmount =>
      'El día antes del próximo cobro.';

  @override
  String get seatCancelRowCharges => 'No habrá más cobros.';

  @override
  String seatCancelRowChargesDetail(String date) {
    return 'El $date no se cobra y no se reembolsa lo ya pagado.';
  }

  @override
  String get seatCancelRowAccess =>
      'Ese día pierdes el acceso al equipo de Claude.';

  @override
  String get seatCancelRowAccessDetail => 'Guarda antes lo que necesites.';

  @override
  String get seatCancelRowPlan =>
      'Para cambiar de plan, cancela y pide el otro.';

  @override
  String get seatCancelRowPlanDetail =>
      'Si el programa se llena entre un paso y otro, pierdes la plaza.';

  @override
  String get seatCancelRowFree => 'Tu plaza queda libre para otro socio.';

  @override
  String get seatCancelRowFreeDetail =>
      'Si vuelves, depende de las plazas libres.';

  @override
  String get seatCancelContinue => 'Seguir con la cancelación';

  @override
  String get seatCancelRowSeat => 'Plaza';

  @override
  String get seatCancelRowUntil => 'Mantienes la plaza hasta';

  @override
  String seatCancelPlanName(String tier) {
    return 'Claude Team $tier';
  }

  @override
  String get seatCancelAfterLabel => 'Después.';

  @override
  String seatCancelAfter(String date) {
    return 'La plaza pasa a \"Se cancela el $date\" en la tarjeta de Planes y puedes mantenerla hasta ese día.';
  }

  @override
  String get seatReqMonthly => 'Cada mes';

  @override
  String get seatReqFirstNote =>
      'Se cobra el día 28. El primer cobro es solo la parte del mes hasta ese día, y lo ves en la página de pago antes de pagar.';

  @override
  String get seatReqPriceOnPage =>
      'El precio se muestra en la página de pago antes de pagar.';

  @override
  String get feePaymentsUnavailable =>
      'Ahora no se pueden mostrar tus recibos aquí. Están en Stripe, en Cambiar tarjeta.';

  @override
  String get seatStatusUnknown => 'Sin datos';
}
