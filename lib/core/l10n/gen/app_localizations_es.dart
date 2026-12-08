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
  String get errorAuthenticationGeneric =>
      'Ha habido un problema de autenticación.';

  @override
  String get errorInvalidCredentials => 'Credenciales inválidas.';

  @override
  String get errorUserNotFound => 'Usuario no encontrado.';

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
  String get signInNetworkError =>
      'Sin conexión. Comprueba tu red y vuelve a intentarlo.';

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
  String get retry => 'Reintentar';

  @override
  String get events => 'eventos';

  @override
  String get signInWelcomeTitle => 'Entra en Multitec';

  @override
  String get signInWelcomeDescription =>
      'Tu cuota, tus cuentas de Claude, la agenda y los servicios de la asociación, en el móvil.';

  @override
  String get domainRestrictionNotice =>
      'Solo con tu cuenta @multitecua.com. Las cuentas personales de Gmail no sirven.';

  @override
  String get signInWithGoogle => 'Continuar con Google';

  @override
  String get signInHelpContent =>
      'Entra con la cuenta de Google de la asociación, la que acaba en @multitecua.com. La tienes desde que pagaste la cuota.\n\nSi no la recuerdas o no te funciona, escribe a direccion@multitecua.com.';

  @override
  String get understood => 'Entendido';

  @override
  String get needHelpQuestion => '¿Necesitas ayuda?';

  @override
  String get signInDomainError =>
      'Esa cuenta no es de Multitec. Vuelve a intentarlo y elige tu cuenta @multitecua.com.';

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
  String get reportBugEmailSubject => 'App Multitec UA: error o idea';

  @override
  String get reportBugEmailBody =>
      'Hola,\n\nQué ha pasado o qué idea tienes:\n\n\nSi es un error, pasos para verlo:\n1.\n2.\n\nQué esperabas que pasara:\n\n\nDispositivo y navegador o sistema:\n\n\nGracias.';

  @override
  String get subStateNotMember => 'No eres socio';

  @override
  String get subNotMemberSentence =>
      'Hazte socio por 12 € al año y entra en Multitec.';

  @override
  String subUpdatedAgo(int minutes) {
    return 'Actualizado hace $minutes min';
  }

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
  String get homeNextEventTitle => 'Próximo evento';

  @override
  String get homeLatestNoticeTitle => 'Último aviso';

  @override
  String get homeNotifications => 'Avisos';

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
  String get feeManageTitle => 'Mi cuota';

  @override
  String get feeCancelBtn => 'Cancelar cuota';

  @override
  String get feeCancelNote =>
      'Conservas el año pagado. Dos pasos, sin salir de la app.';

  @override
  String get feeCancelCardTitle => 'Cancelar la renovación';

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
  String get feeYearToday => 'hoy';

  @override
  String get renewTitle => 'Renovar';

  @override
  String get renewHeading => 'Renueva tu cuota';

  @override
  String renewRunning(String date) {
    return 'Tu año actual sigue hasta el $date. La nueva cuota empieza ese día.';
  }

  @override
  String get renewEnded => 'Tu cuota ya caducó. La nueva cuota empieza hoy.';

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
  String get cancelUnaffectedTitle => 'No cambia';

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
  String get feeFailedHint => 'Actualiza tu tarjeta para no perder la cuota.';

  @override
  String get demoSwitchTitle => 'Escenario de demostración';

  @override
  String get demoSwitchHint => 'Cambia quién eres para ver cada estado.';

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
  String get cancelRowUntil => 'Sigues como socio hasta';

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
  String get feeStatusFailed => 'Cobro fallido';

  @override
  String get feeSentFailed => 'El último cobro no se pudo hacer.';

  @override
  String feeFailedUntil(String date) {
    return 'Actualiza tu tarjeta antes del $date.';
  }

  @override
  String get feeActUpdateCard => 'Actualizar tarjeta';

  @override
  String get cancelReactivate => 'Reactivar la renovación';

  @override
  String get agendaEmptyTitle => 'No hay eventos en esta categoría';

  @override
  String get agendaEmptyBody => 'Prueba con otro filtro.';

  @override
  String get eventDateTbc => 'Fecha por confirmar';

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
  String get juntaSeatsInUse => 'cuentas de Claude en uso';

  @override
  String get juntaApprovals => 'Altas por aprobar';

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
  String get statusOnline => 'En línea';

  @override
  String get statusOffline => 'Sin conexión';

  @override
  String get statusFailed => 'Con fallo';

  @override
  String get statusOk => 'Al día';

  @override
  String get whenToday => 'hoy';

  @override
  String get whenTomorrow => 'mañana';

  @override
  String whenDaysAgo(int days) {
    return 'hace $days d';
  }

  @override
  String get yoApplicationPending => 'En revisión por la junta';

  @override
  String get yoApplicationApproved => 'Aprobada';

  @override
  String get yoNotices => 'Avisos';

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
  String get yoLeave => 'Salir de Multitec';

  @override
  String get yoCardVisitor => 'Visitante';

  @override
  String get yoCardValidUntil => 'Válido hasta';

  @override
  String get seatWaitlistDone =>
      'Recibirás un aviso cuando quede una cuenta libre.';

  @override
  String get feeUnitPaidDays => 'días de cuota pagada';

  @override
  String get cancelAccountCloses =>
      'Después, tu cuenta @multitecua.com y el acceso de socio se cierran';

  @override
  String get cancelNoRefund => 'No hay devolución: el año ya está pagado';

  @override
  String get cancelClaudeSeparate =>
      'Tus cuentas de Claude son aparte y siguen igual';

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
  String get notFoundBody => 'La página que buscas no existe o ha sido movida.';

  @override
  String get notFoundHome => 'Ir al inicio';

  @override
  String get eventGoingShort => 'Apuntado';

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
  String get errorNotMember =>
      'Tu cuenta todavía no figura como socia de Multitec. Si acabas de hacerte socio, prueba de nuevo más tarde.';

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
  String get feePaymentsUnavailable =>
      'Ahora no se pueden mostrar tus recibos aquí. Están en Stripe, en Cambiar tarjeta.';

  @override
  String get plTitle => 'Planes';

  @override
  String get plLede => 'Lo que pagas en Multitec y cuándo.';

  @override
  String get plUpcoming => 'Próximos cobros';

  @override
  String get plFeeTitle => 'Cuota de socio';

  @override
  String plFeeRenewal(String year) {
    return 'Renovación automática, $year';
  }

  @override
  String get plAgenda => 'Agenda';

  @override
  String get plAll => 'Todos';

  @override
  String get plSeeEvent => 'Ver el evento';

  @override
  String get plNoNotices => 'Sin avisos nuevos';

  @override
  String get plNoNoticesSub => 'Aquí verás lo que publique la junta.';

  @override
  String plChargeThen(String workspace, String day) {
    return '$workspace, luego cada día $day';
  }

  @override
  String plChargeDue(String tier) {
    return 'Claude $tier, pendiente';
  }

  @override
  String get plChargeDueSub =>
      'Falló. Stripe lo reintenta en los próximos días.';

  @override
  String get clKicker => 'Claude para socios';

  @override
  String get clSellTitle => 'Claude y Claude Code, con precio de socio';

  @override
  String get clTierStandard => 'Claude Estándar';

  @override
  String get clTierPremium => 'Claude Premium';

  @override
  String get clTierWordStandard => 'Estándar';

  @override
  String get clTierWordPremium => 'Premium';

  @override
  String clUsage(String times) {
    return '$times veces el uso de Claude Pro';
  }

  @override
  String clUsageSession(String times) {
    return '$times veces el uso de Claude Pro por sesión';
  }

  @override
  String get clPerMonth => 'al mes';

  @override
  String clPerMonthShort(String amount) {
    return '$amount/mes';
  }

  @override
  String get clChoose => 'Elegir mi cuenta de Claude';

  @override
  String clSellNote(String free) {
    return 'Un cobro al mes, siempre el mismo día. Cancelas cuando quieras. Quedan $free cuentas libres.';
  }

  @override
  String get clSellNoteNoCount =>
      'Un cobro al mes, siempre el mismo día. Cancelas cuando quieras.';

  @override
  String get clYourAccount => 'Tu cuenta de Claude';

  @override
  String get clYourAccounts => 'Tus cuentas de Claude';

  @override
  String clRowSub(String workspace, String date) {
    return '$workspace · cobro el $date';
  }

  @override
  String clRowSubEnds(String workspace, String date) {
    return '$workspace · activa hasta el $date';
  }

  @override
  String clRowSubFailed(String workspace, String date) {
    return '$workspace · falló el $date';
  }

  @override
  String clRowSubRequested(String workspace) {
    return '$workspace · alta a mano en menos de 24 h';
  }

  @override
  String get clStateActive => 'Activa';

  @override
  String get clStateRequested => 'Solicitada';

  @override
  String get clStateFailed => 'Cobro fallido';

  @override
  String clStateEnds(String date) {
    return 'Termina $date';
  }

  @override
  String clStateEndsOn(String date) {
    return 'Termina el $date';
  }

  @override
  String get clNoCharges => 'sin cobros';

  @override
  String get clMonthTotal => 'Total al mes';

  @override
  String clNextOne(String date, String amount) {
    return 'Próximo cobro: $date, $amount.';
  }

  @override
  String clNextMany(String list) {
    return 'Próximos cobros: $list.';
  }

  @override
  String clDateAmount(String date, String amount) {
    return '$date, $amount';
  }

  @override
  String get clAnd => 'y';

  @override
  String clNoMore(String tier) {
    return 'La $tier no se cobra más.';
  }

  @override
  String get clManage => 'Gestionar';

  @override
  String get clAdd => 'Añadir cuenta';

  @override
  String get clFullNote =>
      'Tienes una cuenta en cada espacio de Claude, el máximo por socio.';

  @override
  String clFullEndsNote(String tier, String date) {
    return 'Tienes una cuenta en cada espacio. Cuando la $tier termine el $date, podrás añadir otra.';
  }

  @override
  String get clProgrammeFullTitle => 'Ahora no quedan cuentas libres';

  @override
  String get clProgrammeFullNote => 'No quedan cuentas libres ahora.';

  @override
  String clProgrammeFullBodyWaitlist(String total) {
    return 'Las $total cuentas del programa están en uso. Recibes un aviso cuando quede una.';
  }

  @override
  String clProgrammeFullBody(String total) {
    return 'Las $total cuentas del programa están en uso. Vuelve a mirar más adelante.';
  }

  @override
  String get clNotifyMe => 'Avisarme';

  @override
  String get clNoWorkspaceTitle => 'Ahora mismo no se puede añadir una cuenta';

  @override
  String get clNoWorkspaceBody =>
      'El espacio de trabajo todavía no está listo. No se te ha cobrado nada. Prueba más tarde.';

  @override
  String get clNoWorkspaceNote =>
      'Ahora no hay ningún espacio de Claude con sitio. Vuelve a mirar más adelante.';

  @override
  String get clNotMemberNote =>
      'Las cuentas de Claude son para socios. Hazte socio primero.';

  @override
  String clSvcSub(String tiers, String amount) {
    return '$tiers · $amount al mes';
  }

  @override
  String clActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count activas',
      one: '1 activa',
    );
    return '$_temp0';
  }

  @override
  String get clFailedLead => 'Cobro fallido';

  @override
  String clFailedBody(String name, String amount, String date) {
    return 'No se pudo cobrar tu cuenta $name ($amount) el $date. Cambia la tarjeta y Stripe lo vuelve a intentar.';
  }

  @override
  String get clChangeCard => 'Cambiar tarjeta';

  @override
  String get clScreenTitle => 'Claude';

  @override
  String clCountTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cuentas de Claude',
      one: 'Tu cuenta de Claude',
    );
    return '$_temp0';
  }

  @override
  String clSumActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count activas',
      one: '1 activa',
    );
    return '$_temp0';
  }

  @override
  String clSumRequested(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count solicitadas',
      one: '1 solicitada',
    );
    return '$_temp0';
  }

  @override
  String clSumFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count con cobro fallido',
      one: '1 con cobro fallido',
    );
    return '$_temp0';
  }

  @override
  String clSumEnds(String date) {
    return '1 termina el $date';
  }

  @override
  String clSumEndsMany(String count) {
    return '$count terminan';
  }

  @override
  String get clManageNoteMany =>
      'Un cobro por cuenta, cada una el día de su espacio.';

  @override
  String get clManageNoteOne => 'Un cobro al mes, el día de su espacio.';

  @override
  String clAccountsSection(String count) {
    return 'Tus cuentas ($count)';
  }

  @override
  String get clAccountSection => 'Tu cuenta';

  @override
  String clCardWorkspace(String workspace, String day) {
    return 'Espacio $workspace, cobra el día $day';
  }

  @override
  String clCardWorkspaceNoDay(String workspace) {
    return 'Espacio $workspace';
  }

  @override
  String get clPrice => 'Precio al mes';

  @override
  String get clNextCharge => 'Próximo cobro';

  @override
  String get clCard => 'Tarjeta';

  @override
  String get clLastDay => 'Último día';

  @override
  String get clNone => 'Ninguno';

  @override
  String get clAmountDue => 'Pendiente de cobro';

  @override
  String get clSetup => 'Alta';

  @override
  String get clSetupValue => 'A mano, en menos de 24 h';

  @override
  String get clInviteLead =>
      'Te llega una invitación a tu correo @multitecua.com.';

  @override
  String get clInviteText => 'Al unirte, elige «Keep both accounts».';

  @override
  String get clCardReceipts => 'Tarjeta y recibos';

  @override
  String get clReceipts => 'Recibos';

  @override
  String get clCancelThis => 'Cancelar esta cuenta';

  @override
  String get clResume => 'Reactivar';

  @override
  String get clAddAnother => 'Añadir otra cuenta';

  @override
  String clAddAnotherSub(String standard, String premium) {
    return 'Estándar $standard o Premium $premium al mes, con su propio cobro.';
  }

  @override
  String get clInfoSeparateLead => 'Cada cuenta es una suscripción distinta.';

  @override
  String get clInfoSeparateText =>
      'Puedes cambiar la tarjeta, ver los recibos o cancelar una sin tocar la otra.';

  @override
  String get clInfoUpgradeLead => 'Para pasar de Estándar a Premium:';

  @override
  String get clInfoUpgradeText =>
      'cancela la Estándar. Cuando termine, añade una Premium. Es otra cuenta, sin los chats de la anterior.';

  @override
  String clCancelConfirmTitle(String name) {
    return '¿Cancelar tu $name?';
  }

  @override
  String clCancelConfirmBody(String date) {
    return 'No se cobra más. La usas hasta el $date. Tus otras cuentas no cambian.';
  }

  @override
  String get clCancelConfirmBodyNoDate =>
      'No se cobra más. Tus otras cuentas no cambian.';

  @override
  String get clKeep => 'Mantenerla';

  @override
  String clCancelledSnack(String date) {
    return 'Cancelada. La usas hasta el $date.';
  }

  @override
  String get clCancelledSnackNoDate => 'Cancelada.';

  @override
  String get clResumedSnack => 'Reactivada. Se cobra como antes.';

  @override
  String get clChooseTitle => 'Elige tu cuenta';

  @override
  String get clChooseLede =>
      'Las dos incluyen Claude y Claude Code con tu correo de Multitec. Solo cambia cuánto puedes usarlo.';

  @override
  String get clAddTitle => 'Añadir otra cuenta';

  @override
  String clAddLede(String workspace, String day) {
    return 'Ya tienes una. La nueva va al espacio $workspace, que cobra el día $day, con su propio cobro.';
  }

  @override
  String get clNewType => 'Tipo de la cuenta nueva';

  @override
  String get clCodeIncluded => 'Claude Code incluido';

  @override
  String get clDailyUse => 'Para uso diario y moderado';

  @override
  String clListPrice(String list, String pct) {
    return '$list si lo compraras por tu cuenta: pagas un $pct menos';
  }

  @override
  String get clMoreUse => 'Más uso';

  @override
  String get clContinueSeats => 'Continuar en claude.multitecua.com';

  @override
  String clSeatsNote(String tier, String amount) {
    return 'Allí eliges $tier otra vez y pagas $amount con Stripe.';
  }

  @override
  String clSeatsNoteAdd(String tier, String amount, String current) {
    return 'Allí eliges $tier otra vez y pagas $amount con Stripe. Tu cuenta $current no cambia.';
  }

  @override
  String get clPayToday => 'Hoy pagas';

  @override
  String clFreeUntil(String date) {
    return 'Gratis hasta el $date';
  }

  @override
  String get clUnavailable => 'Próximamente';

  @override
  String get clWhatYouPay => 'Qué pagas';

  @override
  String clTodayRange(String from, String to) {
    return 'Hoy, del $from al $to';
  }

  @override
  String clAfterEvery(String day, String workspace) {
    return 'Después, cada día $day (el día de tu espacio, $workspace)';
  }

  @override
  String get clCancelRow => 'Cancelar';

  @override
  String get clCancelAnytime => 'Cuando quieras';

  @override
  String clSetupNote(String free) {
    return 'La cuenta se da de alta a mano en menos de 24 horas. Quedan $free cuentas libres.';
  }

  @override
  String get clYourTotal => 'Tu total al mes';

  @override
  String get clNowTotal => 'Ahora';

  @override
  String clNowOnDay(String day) {
    return 'Ahora, el día $day';
  }

  @override
  String get clWithNew => 'Con la cuenta nueva';

  @override
  String clTodayOnlyNew(String from, String to) {
    return 'Hoy pagas solo la nueva, del $from al $to';
  }

  @override
  String clAfterNew(String day) {
    return 'Después, la nueva cada día $day';
  }

  @override
  String get clBefore => 'Antes de añadirla';

  @override
  String get clB1Title => 'Mismo correo, cuentas distintas';

  @override
  String get clB1Sub =>
      'Cambias de espacio desde el menú de tu cuenta en Claude.';

  @override
  String get clB2Title => 'Al unirte, elige «Keep both accounts»';

  @override
  String get clB2Sub => 'La otra opción borra tu cuenta personal de Claude.';

  @override
  String get clB3Title => 'Chats y proyectos separados';

  @override
  String get clB3Sub => 'Lo que hagas en una cuenta no aparece en la otra.';

  @override
  String get clCheckoutOpened => 'Termina el pago en Stripe y vuelve aquí.';

  @override
  String get clCannotChoose => 'No se puede pedir una cuenta.';

  @override
  String get clCannotAdd => 'No se puede añadir otra cuenta.';

  @override
  String get svTitle => 'Servicios';

  @override
  String get svLede => 'Todo lo que tienes por ser socio, en un sitio.';

  @override
  String svSearch(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Buscar en $count servicios',
      one: 'Buscar en 1 servicio',
    );
    return '$_temp0';
  }

  @override
  String get svSearchPlain => 'Buscar servicios';

  @override
  String get svAll => 'Todo';

  @override
  String get svChipMultitec => 'Multitec';

  @override
  String get svChipGoogle => 'Google';

  @override
  String get svChipCommunity => 'Comunidad';

  @override
  String get svGroupSubs => 'Tus suscripciones';

  @override
  String get svGroupMultitec => 'Servicios Multitec';

  @override
  String get svGroupGoogle => 'Google Workspace';

  @override
  String get svGroupCommunity => 'Comunidad';

  @override
  String get svGroupBoard => 'Junta';

  @override
  String svFeeSub(String date) {
    return 'Activa hasta el $date';
  }

  @override
  String get svFeeSubNone => 'Hazte socio';

  @override
  String get svNoResults => 'Ningún servicio coincide';

  @override
  String svMinecraftOnline(String count) {
    return 'En línea, $count jugadores';
  }

  @override
  String get svMinecraftOffline => 'Sin conexión ahora';

  @override
  String get svMinecraftSub => 'El servidor de la asociación';

  @override
  String svBooksCount(String count) {
    return '$count libros para leer';
  }

  @override
  String get svBooksSub => 'Libros para leer';

  @override
  String get svInfoTitle => 'Info de Multitec';

  @override
  String get svInfoSub => 'Guías y documentación para socios';

  @override
  String get svPortalTitle => 'Portal de socios';

  @override
  String get svPortalSub => 'El panel de socios de siempre';

  @override
  String get svMailTitle => 'Correo';

  @override
  String get svMailSub => 'Tu cuenta @multitecua.com';

  @override
  String get svCalendarTitle => 'Calendario';

  @override
  String get svCalendarSub => 'Eventos y reuniones';

  @override
  String get svDriveTitle => 'Tu Drive';

  @override
  String get svDriveSub => '1 TB con tu cuenta @multitecua.com';

  @override
  String get svChatTitle => 'Google Chat';

  @override
  String get svChatSub => 'El chat de la asociación';

  @override
  String get svDirectoryTitle => 'Directorio de socios';

  @override
  String get svDirectorySub => 'Quién es quién en Multitec';

  @override
  String svDiscordOnline(String count) {
    return '$count conectados · voz y canales';
  }

  @override
  String get svDiscordSub => 'Voz y canales';

  @override
  String get svWebSub => 'La web pública y la agenda';

  @override
  String get svClaudeBoardTitle => 'Claude: vista de junta';

  @override
  String get svClaudeBoardSub => 'Cuentas libres y solicitudes';

  @override
  String get svCmsTitle => 'Gestor de la web';

  @override
  String get svCmsSub => 'Contenidos de multitecua.com';

  @override
  String get svLibraryTitle => 'Biblioteca';

  @override
  String get yoMemberKicker => 'Socio de Multitec';

  @override
  String get yoChangePhoto => 'Cambiar foto';

  @override
  String get yoChangePhotoSub => 'Se abre tu cuenta de Google';

  @override
  String get yoNumberLabel => 'Nº de socio';

  @override
  String get yoNotifyChargesSub => 'Antes de cada cobro y si un pago falla.';

  @override
  String get yoNotifyEventsSub => 'Cuando se publica un evento en la agenda.';

  @override
  String get yoNotifyClaudeSub => 'Altas, bajas y cambios de tus cuentas.';

  @override
  String get yoNotifySaveFailed =>
      'No se pudo guardar el aviso. Inténtalo de nuevo.';

  @override
  String get yoAppearance => 'Apariencia';

  @override
  String get yoLanguage => 'Idioma';

  @override
  String get yoAccountSection => 'Tu cuenta';

  @override
  String get yoPayments => 'Mis pagos';

  @override
  String get yoPaymentsSub => 'Tu cuota y sus recibos';

  @override
  String get yoApplicationTitle => 'Mi solicitud';

  @override
  String get yoHelpTitle => 'Ayuda y sugerencias';

  @override
  String get yoHelpSub => 'Avisa de un fallo o propón una idea';

  @override
  String get yoSignOut => 'Cerrar sesión';

  @override
  String get yoSignOutSub => 'Sales de la app en este dispositivo';

  @override
  String get yoLeaveNote2 =>
      'Te lleva a Cancelar cuota. Conservas los días ya pagados.';

  @override
  String get yoLeaveCardTitle => 'Dejar la asociación';

  @override
  String get phNoPhotoTitle => 'Sin foto de perfil';

  @override
  String get phPhotoTitle => 'Tu foto de perfil';

  @override
  String get phBody =>
      'La app usa la foto de tu cuenta de Google @multitecua.com. Cuando la cambies allí, aparece aquí sola.';

  @override
  String get phButton => 'Cambiar foto en Google';

  @override
  String get phNote => 'Se abre myaccount.google.com, fuera de la app.';

  @override
  String get phClose => 'Cerrar';

  @override
  String avatarLabel(String name) {
    return 'Tu perfil: $name';
  }

  @override
  String railMember(String number) {
    return 'Socio nº $number';
  }

  @override
  String get navNotices => 'Avisos';

  @override
  String get clFullNoteMember =>
      'Ya estás en todos los espacios de Claude, así que no queda ninguno para otra cuenta.';

  @override
  String get hlBody =>
      'Cuéntale a la junta un fallo o una idea. Se abre tu correo con el mensaje preparado.';

  @override
  String get hlMail => 'Escribir a la junta';

  @override
  String get hlGuides => 'Ver las guías para socios';

  @override
  String get mcVisitorTitle => 'Minecraft es para socios.';

  @override
  String get mcVisitorBody =>
      'Hazte socio para jugar en el servidor de la asociación.';

  @override
  String get mcNoAccessTitle => 'Todavía no has autorizado ninguna conexión.';

  @override
  String get mcNoAccessBody =>
      'Hazlo en minecraft.multitecua.com para poder jugar.';

  @override
  String get mcNoAccessBodyApp => 'Permite tu IP actual para jugar desde aquí.';

  @override
  String get yoCardNoName => 'Aún no eres socio';

  @override
  String get plYourPlans => 'Tus planes';

  @override
  String get agendaLede => 'Eventos, talleres y quedadas de Multitec.';

  @override
  String get noticesLede => 'Cobros, eventos y avisos de la junta.';

  @override
  String get yoLede => 'Tu carné, tus avisos y tu cuenta.';

  @override
  String get yoThemeSub => 'Sistema sigue el modo de tu ordenador.';

  @override
  String get yoLanguageSub => 'El de la app, no el del navegador.';

  @override
  String get agendaUpcoming => 'Próximos';

  @override
  String get agendaPast => 'Ya pasaron';

  @override
  String get eventWhen => 'Cuándo';

  @override
  String get eventWhere => 'Dónde';

  @override
  String get eventPrice => 'Precio';

  @override
  String get eventAttending => 'Apuntados';

  @override
  String get juntaNoPending =>
      'No hay altas pendientes. Cuando llegue una, la revisas aquí.';
}
