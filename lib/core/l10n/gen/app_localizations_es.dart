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
  String get privacyPolicyPrefix => 'Al continuar aceptas nuestra ';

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
  String get subActionRequestSeat => 'Pedir un puesto';

  @override
  String get subActionCancelSeat => 'Cancelar mi puesto';

  @override
  String get subActionChangeTier => 'Cambiar de plan';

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
      'Tu puesto de Claude es otra suscripción y no se cancela.';

  @override
  String get subBenefitMemberAccess => 'Acceso de socio';

  @override
  String get subBenefitWorkspace => 'Tu cuenta @multitecua.com';

  @override
  String get subBenefitDrive => 'Tus archivos de Drive';

  @override
  String get subBenefitEvents => 'Eventos para socios';

  @override
  String get subBenefitClaudeSeat => 'Tu puesto de Claude';

  @override
  String get subClaudeStateNone => 'Sin puesto';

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
    return '$free de $total puestos libres';
  }

  @override
  String get subClaudeFull => 'No quedan puestos libres.';

  @override
  String subClaudePerMonth(String amount) {
    return '$amount al mes';
  }

  @override
  String subClaudeCancellingUntil(String date) {
    return 'Tu puesto funciona hasta el $date.';
  }

  @override
  String get subClaudeNoneSentence => 'Pide un puesto y empieza hoy.';

  @override
  String subUpdatedAgo(int minutes) {
    return 'Actualizado hace $minutes min';
  }

  @override
  String get subStaleNotice =>
      'No se ha podido actualizar. Se muestran los últimos datos.';

  @override
  String get subLoadError => 'No se han podido cargar tus suscripciones.';
}
