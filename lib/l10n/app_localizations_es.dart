// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get notNow => 'Ahora no';

  @override
  String get cancel => 'Cancelar';

  @override
  String get back => 'Atrás';

  @override
  String get continueButton => 'Continuar';

  @override
  String get remove => 'Quitar';

  @override
  String get delete => 'Eliminar';

  @override
  String get keepIt => 'Conservarla';

  @override
  String get yesDoIt => 'Sí, hazlo';

  @override
  String get stop => 'Dejar';

  @override
  String get pause => 'Pausar';

  @override
  String get save => 'Guardar';

  @override
  String get pair => 'Vincular';

  @override
  String get show => 'Mostrar';

  @override
  String get ask => 'Pedir';

  @override
  String get copy => 'Copiar';

  @override
  String get copied => 'Copiado';

  @override
  String get tryAgain => 'Reintentar';

  @override
  String get done => 'Hecho';

  @override
  String get unblock => 'Desbloquear';

  @override
  String get block => 'Bloquear';

  @override
  String get pick => 'Elegir';

  @override
  String get set => 'Fijar';

  @override
  String get rename => 'Cambiar nombre';

  @override
  String get didntWork => 'No funcionó. No se cambió nada; inténtalo de nuevo.';

  @override
  String get on => 'activado';

  @override
  String get off => 'desactivado';

  @override
  String get never => 'nunca';

  @override
  String get thisPhone => 'este teléfono';

  @override
  String get cantReadSettings => 'Paladin no pudo leer su configuración.';

  @override
  String get starting => 'Iniciando…';

  @override
  String get protectionStaysOn => 'La protección sigue activa mientras tanto. Inténtalo de nuevo o reinicia el teléfono si se repite.';

  @override
  String get navHome => 'Inicio';

  @override
  String get navRules => 'Reglas';

  @override
  String get navApps => 'Apps';

  @override
  String get navPending => 'Pendientes';

  @override
  String get navMore => 'Más';

  @override
  String get thisDevice => 'Este dispositivo';

  @override
  String get otherDevices => 'Otros dispositivos';

  @override
  String stepOf(int step, int total) {
    return 'Paso $step de $total';
  }

  @override
  String get footer => 'Funciona sin conexión. Nada sale de este teléfono.';

  @override
  String get protectionOn => 'La protección está activa';

  @override
  String looserWaitTime(String time) {
    return 'Los cambios que aflojan esperan $time.';
  }

  @override
  String get looseningNeedsPin => 'Aflojar necesita el PIN parental.';

  @override
  String get paused => 'En pausa';

  @override
  String get pausedNote => 'Todo está apagado hasta que lo vuelvas a activar.';

  @override
  String get offForPass => 'Apagado por un pase';

  @override
  String passNote(String when) {
    return 'Todo vuelve a activarse $when.';
  }

  @override
  String get somethingNeedsYou => 'Activo, pero algo necesita tu atención';

  @override
  String get turnBackOn => 'Volver a activar todo';

  @override
  String get stopProtectingPhone => 'Dejar de proteger este teléfono';

  @override
  String get removePaladin => 'Quitar Paladin';

  @override
  String get turnOnFilter => 'Activar el filtro de sitios';

  @override
  String get turnOnProtection => 'Activar la protección contra desinstalación';

  @override
  String get pendingChanges => 'Cambios pendientes';

  @override
  String get nothingWaiting => 'No hay nada pendiente.';

  @override
  String countingDown(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n cambios en cuenta atrás.', one: '1 cambio en cuenta atrás.');
    return '$_temp0';
  }

  @override
  String pendingSummary(int n, int r) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n cambios pendientes, $r listos ya.', one: '1 cambio pendiente, $r listo ya.');
    return '$_temp0';
  }

  @override
  String get seePending => 'Ver cambios pendientes';

  @override
  String get areYouSure => '¿Seguro?';

  @override
  String get warnRemove => 'Esto quita Paladin de este teléfono para siempre.';

  @override
  String get warnRemoveNotes => 'Esto quita Paladin de este teléfono para siempre. Desinstalarlo borra tus notas bloqueadas.';

  @override
  String get warnPause => 'Esto apaga todo hasta que lo reanudes.';

  @override
  String get removeTitle => '¿Quitar Paladin?';

  @override
  String get removeBody => 'Paladin suelta este teléfono ahora y puedes desinstalarlo.';

  @override
  String get removeBodyNotes =>
      'Paladin suelta este teléfono ahora y puedes desinstalarlo. Desinstalarlo borra tus notas bloqueadas, así que abre antes las que aún necesites.';

  @override
  String stopManagingTitle(String who) {
    return '¿Dejar de gestionar $who?';
  }

  @override
  String get stopManagingBody => 'Ese teléfono conserva sus reglas. Para volver a gestionarlo, vincula de nuevo los dos teléfonos.';

  @override
  String pauseWho(String who) {
    return '¿Pausar $who?';
  }

  @override
  String get childPausedNote => 'Todo está apagado en ese teléfono hasta que lo vuelvas a activar.';

  @override
  String get stopProtectingTitle => '¿Dejar de proteger este teléfono?';

  @override
  String get stopProtectingBody => 'Paladin suelta este teléfono y deja las reglas de tus otros teléfonos. Sigue gestionando los teléfonos de tus hijos.';

  @override
  String get stopProtecting => 'Dejar de proteger';

  @override
  String get yourPhone => 'Tu teléfono';

  @override
  String get sharesYourRules => 'Comparte tus reglas';

  @override
  String get childsPhone => 'Teléfono de un hijo';

  @override
  String get nonePaired => 'Aún no hay ninguno vinculado.';

  @override
  String get pairDevice => '+  Vincular un dispositivo';

  @override
  String get protectThisToo => 'Proteger también este dispositivo';

  @override
  String get reportProblem => 'Informar de un problema';

  @override
  String get noBrowser => 'Ningún navegador lo abrió. Ve a github.com/amrogad/paladin/issues.';

  @override
  String get parentsPhones => 'Teléfonos de los padres';

  @override
  String get pairWithParent => 'Vincular con el teléfono de un padre';

  @override
  String get pausePaladin => 'Pausar Paladin';

  @override
  String get needsPin => 'Necesita el PIN parental';

  @override
  String waitsTime(String time) {
    return 'Espera $time';
  }

  @override
  String get stopManaging => 'Dejar de gestionar este teléfono';

  @override
  String get blocking => 'Bloqueo';

  @override
  String get blockNewApps => 'Bloquear apps nuevas';

  @override
  String get filterAdultSites => 'Filtrar sitios para adultos';

  @override
  String get timeLock => 'Bloqueo temporal';

  @override
  String get looserWait => 'Los cambios que aflojan esperan';

  @override
  String timeLockNote(String time) {
    return 'Subirlo se aplica ya. Bajarlo espera $time.';
  }

  @override
  String get protectedApps => 'Apps protegidas';

  @override
  String get protectedNote => 'No se pueden borrar, detener ni desinstalar.';

  @override
  String get protectedNoteChild => 'No se pueden borrar, detener ni desinstalar en ese teléfono.';

  @override
  String get protectApp => '+  Proteger una app';

  @override
  String get trustedApps => 'Apps de confianza';

  @override
  String get trustedNote => 'Las reinstalaciones del mismo desarrollador pasan al instante.';

  @override
  String get stopTrusting => 'Dejar de confiar';

  @override
  String get trustApp => '+  Confiar en una app';

  @override
  String get pickAppToTrust => 'Elige una app de confianza';

  @override
  String get pickAppToProtect => 'Elige una app para proteger';

  @override
  String get blockedApps => 'Apps bloqueadas';

  @override
  String get blockedSitesWords => 'Sitios y palabras bloqueados';

  @override
  String get appsShowOnceSync => 'Sus apps aparecen aquí cuando se sincronice por el Wi-Fi de casa.';

  @override
  String get nothingYet => 'Nada todavía.';

  @override
  String get browser => 'Navegador';

  @override
  String get unblockNeedsPin => 'Desbloquear necesita el PIN parental';

  @override
  String unblockWaits(String time) {
    return 'Desbloquear tarda $time';
  }

  @override
  String get blockAnApp => '+  Bloquear una app';

  @override
  String get blockSiteOrWord => '+  Bloquear un sitio o una palabra';

  @override
  String get removalPending => 'Eliminación pendiente';

  @override
  String get lockedNotes => 'Notas bloqueadas';

  @override
  String get lockedNotesNote => 'Solo se leen tras una espera que eliges.';

  @override
  String get notesBroken => 'Ahora no se pueden leer tus notas bloqueadas. No se borró nada; vuelve a abrir Paladin para reintentarlo.';

  @override
  String noteOpensIn(String time) {
    return 'Se abre en $time';
  }

  @override
  String noteOpenFor(String time) {
    return 'Abierta durante $time';
  }

  @override
  String noteLockedWaits(String time) {
    return 'Bloqueada · espera $time';
  }

  @override
  String get deleteNoteTip => 'Eliminar nota';

  @override
  String get lockNote => '+  Bloquear una nota';

  @override
  String deleteNoteTitle(String title) {
    return '¿Eliminar \"$title\"?';
  }

  @override
  String get deleteNoteBody => 'Se borra para siempre y nadie podrá leerla después. Guarda una copia en papel de lo que no puedas perder.';

  @override
  String get noteLockedAgain => 'Esa nota vuelve a estar bloqueada.';

  @override
  String get lockItAgain => 'Volver a bloquear';

  @override
  String get lockNoteTitle => 'Bloquear una nota';

  @override
  String get noteNameHint => 'Nombre, como Clave de firma';

  @override
  String get noteTextHint => 'El texto a bloquear';

  @override
  String get showTyping => 'Mostrar lo que escribes';

  @override
  String get hideTyping => 'Ocultar lo que escribes';

  @override
  String get readingWaits => 'Leerla espera';

  @override
  String get noteStays => 'Se queda solo en este teléfono. Quitar Paladin la borra.';

  @override
  String get lockNoteButton => 'Bloquear nota';

  @override
  String get readyNow => 'Listo ya';

  @override
  String timeLeft(String time) {
    return 'Quedan $time';
  }

  @override
  String get doIt => 'Hacerlo';

  @override
  String get notHeardYet => 'Aún no se ha sabido nada de él. Sus apps aparecen aquí cuando se sincronice por el Wi-Fi de casa.';

  @override
  String get changesApplyAtOnce => 'Los cambios que hagas aquí se aplican al instante.';

  @override
  String get pauseThisPhone => 'Pausar este teléfono';

  @override
  String get siteFilter => 'Filtro de sitios';

  @override
  String get agreeTurnOn => 'Aceptar y activar';

  @override
  String get disclosure =>
      'Paladin usa el servicio de accesibilidad de Android para leer la barra de direcciones de tu navegador y bloquear sitios y búsquedas para adultos.';

  @override
  String get disclosureStandard =>
      'Paladin usa el servicio de accesibilidad de Android para leer la barra de direcciones de tu navegador y bloquear sitios y búsquedas para adultos, y para frenar las pantallas de Ajustes que lo apagarían.';

  @override
  String get disclosurePrivacy => 'Se comprueba en este teléfono. No se guarda ni se envía nada.';

  @override
  String get filterIsOn => 'El filtro de sitios está activo.';

  @override
  String get greyedOut => '¿Aparece en gris? En la información de la app Paladin, toca los tres puntos y luego Permitir ajustes restringidos.';

  @override
  String get howFirm => '¿Qué tan firme debe ser Paladin?';

  @override
  String get standard => 'Estándar';

  @override
  String get standardNote => 'Se configura aquí. Se puede apagar en Ajustes.';

  @override
  String get strong => 'Fuerte';

  @override
  String get strongNote => 'No se puede apagar ni desinstalar por un impulso. Necesita un ordenador una vez.';

  @override
  String get uninstallProtection => 'Protección contra desinstalación';

  @override
  String get uninstallBody => 'Paladin solo se puede desinstalar después de pausarlo.';

  @override
  String get uninstallOn => 'La protección contra desinstalación está activa.';

  @override
  String get turnItOn => 'Activarla';

  @override
  String get strongTitle => 'El modo fuerte necesita un ordenador una vez';

  @override
  String get strongBody => 'Android solo lo permite con una configuración única.';

  @override
  String get fromComputer => 'Desde un ordenador';

  @override
  String get strongStep1 => '1. Quita todas las cuentas de este teléfono (Ajustes, Cuentas). Puedes volver a añadirlas después.';

  @override
  String get strongStep2 => '2. Activa la depuración USB (Ajustes, Opciones de desarrollador) y conecta el teléfono.';

  @override
  String get strongStep3 => '3. En el ordenador, ejecuta:';

  @override
  String get strongStep4 => '4. Abre Paladin de nuevo para seguir.';

  @override
  String get welcome => 'Te damos la bienvenida a Paladin';

  @override
  String get welcomeBody => 'Bloquea el contenido para adultos. Sin conexión, sin cuenta.';

  @override
  String get howUse => '¿Cómo usarás Paladin aquí?';

  @override
  String get forMe => 'Para mí';

  @override
  String get forMeNote => 'Los cambios que aflojan esperan un bloqueo temporal.';

  @override
  String get forChild => 'Para mi hijo o hija';

  @override
  String get forChildNote => 'Bloqueado con un PIN parental.';

  @override
  String get manageChildren => 'Para gestionar a mis hijos';

  @override
  String get manageChildrenNote => 'No se bloquea nada en este teléfono.';

  @override
  String get setPin => 'Crea un PIN parental';

  @override
  String get setPinNote => 'Hace falta para aflojar reglas o quitar Paladin.';

  @override
  String get samePinAgain => 'Introduce el mismo PIN otra vez';

  @override
  String get pinsDidntMatch => 'Los dos PIN no coinciden. Empieza de nuevo.';

  @override
  String get parentPin => 'PIN parental';

  @override
  String get enterParentPin => 'Introduce el PIN parental para continuar.';

  @override
  String get enterPin => 'Introduce un PIN de 4 cifras';

  @override
  String get pinWriteDown => 'Apúntalo en un lugar seguro. Paladin no puede restablecerlo.';

  @override
  String get stricterAtOnce => 'Los cambios más estrictos siempre se aplican al instante.';

  @override
  String get whatToBlock => 'Qué bloquear';

  @override
  String get protectApps => 'Proteger apps';

  @override
  String get pickApps => 'Elegir apps';

  @override
  String get pickOtherApps => 'Elegir otras apps';

  @override
  String get readyTitle => 'Listo cuando quieras';

  @override
  String get readyBody => 'Puedes hacerlo más estricto cuando quieras.';

  @override
  String get looserChanges => 'Cambios que aflojan';

  @override
  String get needPin => 'Necesitan el PIN parental';

  @override
  String get turnPaladinOn => 'Activar Paladin';

  @override
  String get pairDeviceTitle => 'Vincular un dispositivo';

  @override
  String get pairIntroChild => 'Necesita el PIN parental. Ambos teléfonos en el mismo Wi-Fi.';

  @override
  String get pairIntro => 'Ambos teléfonos en el mismo Wi-Fi.';

  @override
  String get roleChild => 'El teléfono de un hijo';

  @override
  String get roleParent => 'El teléfono de un padre';

  @override
  String get roleSelf => 'Configurado para su dueño';

  @override
  String get roleUnknown => 'Mostrando un código';

  @override
  String pairWithName(String name) {
    return 'Vincular con $name';
  }

  @override
  String get codeHint => 'El código de 6 cifras que muestra';

  @override
  String get pairing => 'Vinculando…';

  @override
  String get phonesShowing => 'Teléfonos mostrando un código';

  @override
  String get tapShowCode => 'Toca Mostrar un código en el otro teléfono.';

  @override
  String get looking => 'Buscando…';

  @override
  String get orShowCode => 'O muestra un código aquí';

  @override
  String get showCode => 'Mostrar un código';

  @override
  String get newCode => 'Código nuevo';

  @override
  String get anotherPhone => 'Otro teléfono tuyo';

  @override
  String get pairOpenNow => 'Abierto ahora. Vincúlalo de la misma forma.';

  @override
  String pairSharesWaits(String time) {
    return 'Comparte tus reglas, así que vincularlo espera $time. Pídelo en ambos teléfonos.';
  }

  @override
  String get pairSharesAsk => 'Comparte tus reglas. Pídelo en ambos teléfonos.';

  @override
  String get askPairOwn => 'Pedir vincular mi propio teléfono';

  @override
  String get notPairedAnyMore => 'Este teléfono ya no está vinculado con este.';

  @override
  String get managesThisPhone => 'Gestiona este teléfono';

  @override
  String get changeReaches => 'Un cambio en cualquiera llega al otro por Wi-Fi.';

  @override
  String get blockAnAppTitle => 'Bloquear una app';

  @override
  String get blockSiteOrWordTitle => 'Bloquear un sitio o una palabra';

  @override
  String blockAnAppFor(String who) {
    return 'Bloquear una app para $who';
  }

  @override
  String blockSiteOrWordFor(String who) {
    return 'Bloquear un sitio o una palabra para $who';
  }

  @override
  String get anApp => 'Una app';

  @override
  String get aSite => 'Un sitio';

  @override
  String get aWord => 'Una palabra';

  @override
  String get appHint => 'Nombre de la app, como Snapchat';

  @override
  String get wordHint => 'casino';

  @override
  String get pickAnApp => 'Elige una app';

  @override
  String get wordNote => 'Se bloquea en direcciones web y búsquedas.';

  @override
  String get unblockingWaits => 'Desbloquear tarda';

  @override
  String get searchApps => 'Buscar apps';

  @override
  String get noApps => 'No hay apps para elegir.';

  @override
  String get noAppMatch => 'Ninguna app coincide.';

  @override
  String get unitInstant => 'al instante';

  @override
  String get unitMinutes => 'minutos';

  @override
  String get unitHours => 'horas';

  @override
  String get unitDays => 'días';

  @override
  String get instant => 'Al instante';

  @override
  String minutes(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n minutos', one: '1 minuto');
    return '$_temp0';
  }

  @override
  String hours(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n horas', one: '1 hora');
    return '$_temp0';
  }

  @override
  String days(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n días', one: '1 día');
    return '$_temp0';
  }

  @override
  String weeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n semanas', one: '1 semana');
    return '$_temp0';
  }

  @override
  String minShort(int n) {
    return '$n min';
  }

  @override
  String twoParts(String a, String b) {
    return '$a y $b';
  }

  @override
  String inTime(String time) {
    return 'en $time';
  }

  @override
  String get now => 'ahora';

  @override
  String get notSynced => 'Sin sincronizar desde que se inició Paladin';

  @override
  String get syncedNow => 'Sincronizado ahora mismo';

  @override
  String syncedAgo(String time) {
    return 'Sincronizado hace $time';
  }

  @override
  String get notHeard => 'Aún sin noticias';

  @override
  String get heardNow => 'Con noticias ahora mismo';

  @override
  String heardAgo(String time) {
    return 'Con noticias hace $time';
  }

  @override
  String reqUnblock(String name) {
    return 'Desbloquear $name';
  }

  @override
  String reqRule(String name, String wait) {
    return 'Regla de $name: $wait';
  }

  @override
  String reqReadNote(String title) {
    return 'Leer nota: $title';
  }

  @override
  String reqTimeLock(String time) {
    return 'Bloqueo temporal: $time';
  }

  @override
  String get reqRemove => 'Quitar Paladin';

  @override
  String get reqPair => 'Vincular un teléfono';

  @override
  String get reqPause => 'Pausa';

  @override
  String get reqStopBlockingNew => 'Dejar de bloquear apps nuevas';

  @override
  String reqStopProtecting(String name) {
    return 'Dejar de proteger $name';
  }

  @override
  String get reqSiteFilterOff => 'Filtro de sitios desactivado';

  @override
  String get reqSiteFilterOn => 'Filtro de sitios activado';

  @override
  String get rOn => 'Paladin está activo.';

  @override
  String get rPinDigits => 'Elige un PIN de al menos 4 cifras.';

  @override
  String get rAlreadyProtected => 'Este teléfono ya está protegido.';

  @override
  String get rPauseFirstStop => 'Pausa Paladin primero. Cuando esté en pausa, este teléfono podrá dejar de protegerse.';

  @override
  String get rNotProtectedAnyMore => 'Este teléfono ya no está protegido. Sigue gestionando los teléfonos de tus hijos.';

  @override
  String rAllowed(String name) {
    return '$name está permitida.';
  }

  @override
  String rAllowedSync(String name) {
    return '$name está permitida. Aparecerá en ese teléfono cuando se sincronicen.';
  }

  @override
  String rNoLongerAllowed(String name) {
    return '$name ya no está permitida.';
  }

  @override
  String get rParentPairsChildren => 'El teléfono de un padre solo se vincula con teléfonos de hijos.';

  @override
  String get rPairOpenHour => 'La vinculación está abierta durante la próxima hora.';

  @override
  String get rPairOwnOpenHour => 'Vincular tus propios teléfonos está abierto durante la próxima hora.';

  @override
  String rPairOwnOpenFor(String time) {
    return 'Vincular tus propios teléfonos está abierto durante $time.';
  }

  @override
  String get rNeedsPin => 'Eso necesita el PIN parental.';

  @override
  String rWaitingHappens(String time) {
    return 'En espera: ocurrirá en $time. Puedes cancelarlo hasta entonces.';
  }

  @override
  String rAlreadyWaitingNoReset(String time) {
    return 'Ya está en espera, en $time. Pedirlo otra vez no reinicia el reloj.';
  }

  @override
  String get rUnknownSetting => 'Ajuste desconocido.';

  @override
  String get rNothingToChange => 'No hay nada que cambiar.';

  @override
  String get rNewAppsBlocked => 'Las apps nuevas quedan bloqueadas hasta que las permitas.';

  @override
  String get rNewAppsNotBlocked => 'Las apps nuevas ya no se bloquean.';

  @override
  String rProtected(String name) {
    return '$name está protegida.';
  }

  @override
  String rNoLongerProtected(String name) {
    return '$name ya no está protegida.';
  }

  @override
  String get rPauseFirstRemove => 'Pausa Paladin primero. Cuando esté en pausa, podrás quitarlo.';

  @override
  String get rLetGo => 'Paladin soltó este teléfono. Ya puedes desinstalarlo.';

  @override
  String get rLetGoNotes =>
      'Paladin soltó este teléfono. Ya puedes desinstalarlo. Desinstalarlo borra tus notas bloqueadas, así que abre antes las que aún necesites.';

  @override
  String rNeverUnblocks(String name) {
    return 'No. Tu propia regla dice que $name nunca se desbloquea.';
  }

  @override
  String get rAppRulesHere => 'Con la configuración de este teléfono, las reglas de apps siguen a tus otros dispositivos pero no pueden bloquear apps aquí.';

  @override
  String get rCancelled => 'Cancelado.';

  @override
  String rNotYetIn(String time) {
    return 'Todavía no: en $time.';
  }

  @override
  String get rLapsed => 'Esa petición estuvo lista más de un día y caducó. Pídela otra vez si aún la quieres.';

  @override
  String get rDone => 'Hecho.';

  @override
  String get rNoSuchRequest => 'No existe esa petición.';

  @override
  String rRuleWaitsLonger(String name, String time) {
    return 'Todavía no: tu regla para $name hace que espere más, en $time.';
  }

  @override
  String get rFilterOffHidden => 'El filtro de sitios está apagado, así que los navegadores están ocultos hasta que vuelva.';

  @override
  String get rSharedRulesBroken => 'Las reglas compartidas de Paladin no se abrieron, así que usa su configuración más estricta hasta que lo hagan.';

  @override
  String get rGuardNotRunning => 'La guardia de Paladin no está funcionando. Se reinicia sola en 15 minutos o al volver a abrir Paladin.';

  @override
  String get rNewerPeer => 'Otro teléfono tiene un Paladin más nuevo. Actualiza este para que sigan sincronizándose.';

  @override
  String get rStdFilterOff => 'El filtro de sitios está apagado en los ajustes de accesibilidad de Android, así que Paladin no bloquea sitios.';

  @override
  String get rStdProtectionOff => 'La protección contra desinstalación está apagada, así que Paladin se puede desinstalar al instante.';

  @override
  String get rNothingToResume => 'No hay nada que reanudar: Paladin está activo.';

  @override
  String get rBackOn => 'Todo vuelve a estar activo.';

  @override
  String get rRuleName => 'Una regla es para una app o un sitio, con letras, cifras, puntos o guiones.';

  @override
  String get rNoRule => 'No hay ninguna regla para eso.';

  @override
  String rRuleRemoved(String name) {
    return 'Tu regla de $name se ha quitado.';
  }

  @override
  String rRuleNowWaits(String name, String time) {
    return '$name ahora espera $time para desbloquearse.';
  }

  @override
  String rRuleNever(String name) {
    return '$name ahora no se desbloquea nunca.';
  }

  @override
  String rAlreadyWaitingApplies(String time) {
    return 'Ya está en espera, se aplica en $time.';
  }

  @override
  String rAlreadyWaitingLeft(String time) {
    return 'Ya está en espera, quedan $time.';
  }

  @override
  String rRemovingRuleWaits(String name, String time) {
    return 'Quitar tu regla de $name espera $time. Puedes cancelarlo en Pendientes.';
  }

  @override
  String rThatWaits(String time) {
    return 'Eso espera $time. Puedes cancelarlo en Pendientes.';
  }

  @override
  String rSettingNow(String setting, String value) {
    return '$setting: ahora $value.';
  }

  @override
  String rSettingAlready(String setting, String value) {
    return '$setting: ya $value.';
  }

  @override
  String rSettingGoes(String setting, String from, String to, String time) {
    return '$setting pasa de $from a $to en $time, por sí solo. Puedes cancelarlo en Pendientes.';
  }

  @override
  String rRuleAlready(String wait) {
    return 'Esa regla ya es de $wait.';
  }

  @override
  String rShorteningRuleWaits(String name, String wait, String time) {
    return 'Acortar tu regla de $name a $wait espera $time. Puedes cancelarlo en Pendientes.';
  }

  @override
  String rCancelledWhat(String what) {
    return 'Cancelado: $what.';
  }

  @override
  String get rAlreadyPaused => 'Ya está en pausa.';

  @override
  String get rPausedNow => 'En pausa: todo está apagado hasta que se reanude.';

  @override
  String rAlreadyWaitingReady(String time) {
    return 'Ya está en espera, listo en $time.';
  }

  @override
  String rPauseWaiting(String time) {
    return 'La pausa está en espera, lista en $time. Luego iníciala desde Pendientes.';
  }

  @override
  String rNotYetReady(String time) {
    return 'Todavía no. Listo en $time.';
  }

  @override
  String get rAppliesByItself => 'Ese se aplica solo.';

  @override
  String get rUpdateBoth => 'Actualiza Paladin en ambos teléfonos y vuelve a vincularlos.';

  @override
  String get rBothChild => 'Ambos teléfonos están configurados para un hijo. Vincula cada uno con el teléfono de un padre.';

  @override
  String get rPairOwnWaits =>
      'Vincular dos teléfonos tuyos espera el bloqueo temporal. En cada teléfono, toca Pedir vincular mi propio teléfono y vincúlalos cuando ambos estén listos.';

  @override
  String rPairedShareWith(String name) {
    return 'Vinculado con $name. Los dos teléfonos ahora comparten sus reglas.';
  }

  @override
  String get rPairedShare => 'Vinculados. Los dos teléfonos ahora comparten sus reglas.';

  @override
  String rPairedManagedBy(String name) {
    return 'Vinculado. $name ya puede gestionar las reglas de este teléfono.';
  }

  @override
  String rPairedYouManage(String name) {
    return 'Vinculado. Ahora gestionas $name desde este teléfono.';
  }

  @override
  String get rCodeNoMatch => 'Ese código no coincide. Revísalo y vuelve a intentarlo.';

  @override
  String get rPairFailed => 'No funcionó. Intenta vincular de nuevo.';

  @override
  String get rUpdateOther => 'Actualiza Paladin en el otro teléfono y vuelve a vincularlos.';

  @override
  String get rCoreNotOpen => 'El núcleo de Paladin no está abierto.';

  @override
  String get rNoLongerManages => 'Este teléfono ya no gestiona ese teléfono.';

  @override
  String get rSharedNoAnswer => 'Las reglas compartidas de Paladin no respondieron. No se cambió nada.';

  @override
  String get rStoppedSyncing => 'Este dispositivo dejó de sincronizarse. Sus reglas se quedan como están.';

  @override
  String get rNoteNeedsText => 'Una nota necesita algo de texto.';

  @override
  String get rNoteTooLong => 'Una nota admite 4000 caracteres como máximo.';

  @override
  String get rKeystore => 'El almacén de claves del teléfono no respondió, así que no se bloqueó nada. Inténtalo en un momento.';

  @override
  String get rLockCheck => 'El bloqueo no se pudo comprobar, así que no se bloqueó nada. Inténtalo de nuevo.';

  @override
  String rNoteLocked(String time) {
    return 'Bloqueada. Leerla espera $time desde que lo pidas.';
  }

  @override
  String get rNoteOpenNow => 'Ya está abierta.';

  @override
  String get rNoteAsked => 'Pedido. Se abre cuando termine la espera. Puedes cancelarlo en Pendientes.';

  @override
  String get rNoteIsLocked => 'La nota está bloqueada.';

  @override
  String get rNoteKeyGone =>
      'Esta nota ya no se puede leer en este teléfono: la clave que la bloqueó ya no existe. Usa tu copia en papel y luego borra esta nota.';

  @override
  String get rRenamed => 'Nombre cambiado.';

  @override
  String get rNotPairedAnyMore => 'Ese teléfono ya no está vinculado con este.';

  @override
  String get rDidntWork => 'No funcionó. No se cambió nada.';

  @override
  String get rUnmanaged => 'Este teléfono ya no lo gestiona. Sus reglas se quedan como están.';

  @override
  String get rAlreadyDone => 'Ya está hecho.';

  @override
  String get rWentWrong => 'Algo salió mal.';

  @override
  String rCantTrust(String name) {
    return '$name está bloqueada, así que no puede ser de confianza. Permítela primero.';
  }

  @override
  String rNotOnPhone(String name) {
    return '$name no está en este teléfono.';
  }

  @override
  String rTrusted(String name) {
    return '$name es de confianza: las reinstalaciones firmadas con la misma clave pasan al instante.';
  }

  @override
  String rNoLongerTrusted(String name) {
    return '$name ya no es de confianza.';
  }

  @override
  String rBlockedAgain(String name) {
    return '$name vuelve a estar bloqueada.';
  }

  @override
  String get rAlreadySetUp => 'Paladin ya está configurado.';

  @override
  String get rOnlySelf => 'Solo un teléfono configurado para ti puede hacerlo.';
}
