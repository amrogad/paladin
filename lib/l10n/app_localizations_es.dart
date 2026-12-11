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
  String get next => 'Siguiente';

  @override
  String get skip => 'Saltar';

  @override
  String get getStarted => 'Empezar';

  @override
  String get help => 'Ayuda';

  @override
  String get wrongPin => 'Ese PIN no es correcto.';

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
  String get otherDevicesNote => 'Vincula otro teléfono tuyo o el de un niño';

  @override
  String stepOf(int step, int total) {
    return 'Paso $step de $total';
  }

  @override
  String get beta => 'Beta';

  @override
  String get footer => 'Funciona sin conexión. Sin cuenta.';

  @override
  String get protectionOn => 'La protección está activa';

  @override
  String looserWaitTime(String time) {
    return 'Los cambios menos estrictos esperan $time.';
  }

  @override
  String get looseningNeedsPin => 'Los cambios menos estrictos necesitan el PIN parental.';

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
  String get removeBody => 'Paladin deja de proteger este teléfono ahora y puedes desinstalarlo.';

  @override
  String get removeBodyNotes =>
      'Paladin deja de proteger este teléfono ahora y puedes desinstalarlo. Desinstalarlo borra tus notas bloqueadas, así que abre antes las que aún necesites.';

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
  String get stopProtectingBody =>
      'Paladin deja de bloquear en este teléfono y de compartir reglas con tus otros teléfonos. Sigue gestionando los teléfonos de tus hijos.';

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
  String get childrensPhones => 'Teléfonos de los niños';

  @override
  String get addChildPhone => '+  Añadir el teléfono de un niño';

  @override
  String get addOwnPhone => '+  Añadir otro teléfono tuyo';

  @override
  String get unpair => 'Desvincular';

  @override
  String unpairTitle(String name) {
    return '¿Desvincular $name?';
  }

  @override
  String get unpairBody => 'Este teléfono deja de compartir reglas con él. Haz lo mismo en ese teléfono. Los dos conservan las reglas que tienen ahora.';

  @override
  String get changePin => 'Cambiar el PIN parental';

  @override
  String get newPinTitle => 'Elige un PIN nuevo';

  @override
  String get pinsDidntMatchNothing => 'Los dos PIN no coinciden. No se cambió nada.';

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
  String get adultFilter => 'Filtro de contenido adulto';

  @override
  String get dnsFilterRow => 'Filtro DNS';

  @override
  String get filterBlocksNote => 'Mientras está activo, las apps de VPN y algunos navegadores siguen bloqueados hasta que los permitas en Apps.';

  @override
  String get timeLock => 'Bloqueo temporal';

  @override
  String get looserWait => 'Los cambios menos estrictos esperan';

  @override
  String timeLockNote(String time) {
    return 'Subirlo se aplica ya. Bajarlo espera $time.';
  }

  @override
  String get protectedApps => 'Apps protegidas';

  @override
  String get protectedNote => 'No se pueden desinstalar ni restablecer.';

  @override
  String get protectedNoteChild => 'No se pueden desinstalar ni restablecer en ese teléfono.';

  @override
  String get protectApp => '+  Proteger una app';

  @override
  String get pickAppToProtect => 'Elige una app para proteger';

  @override
  String get allowedApps => 'Apps permitidas';

  @override
  String get allowedNote =>
      'Estas no se bloquean como apps nuevas. Mientras el filtro de contenido adulto esté activo, las apps de VPN y algunos navegadores también tienen que estar aquí.';

  @override
  String get allowApp => '+  Permitir una app';

  @override
  String get pickAppToAllow => 'Permitir una app';

  @override
  String get stopAllowing => 'Quitar de la lista';

  @override
  String get notInstalled => 'Aún no instalada';

  @override
  String get blockedApps => 'Apps bloqueadas';

  @override
  String get appsShowOnceSync => 'Sus apps aparecen aquí cuando se sincronice por el Wi-Fi de casa.';

  @override
  String get nothingYet => 'Nada todavía.';

  @override
  String get browser => 'Navegador';

  @override
  String get vpnApp => 'App de VPN';

  @override
  String get unblockNeedsPin => 'Desbloquear necesita el PIN parental';

  @override
  String unblockWaits(String time) {
    return 'Desbloquear tarda $time';
  }

  @override
  String get blockAnApp => '+  Bloquear una app';

  @override
  String get blockedSites => 'Sitios bloqueados';

  @override
  String get blockSite => '+  Bloquear un sitio';

  @override
  String get sitesNeedStrong => 'Bloquear sitios necesita Fuerte.';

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
  String get noteNameHint => 'Nombre, como Contraseña de Instagram';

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
  String get guardTitle => 'La guardia de Paladin';

  @override
  String get guardDisclosure =>
      'Paladin usa el servicio de accesibilidad de Android solo para frenar las pantallas de Ajustes que lo apagarían o cambiarían su DNS privado.';

  @override
  String get guardIsOn => 'La guardia está activa.';

  @override
  String get turnOnGuard => 'Activar la guardia de Paladin';

  @override
  String get disclosurePrivacy => 'Solo lee esas pantallas de Ajustes, en este teléfono. No se guarda ni se envía nada.';

  @override
  String get greyedOut => '¿Aparece en gris? En la información de la app Paladin, toca los tres puntos y luego Permitir ajustes restringidos.';

  @override
  String get dnsStrongBody =>
      'Paladin apunta el DNS privado de este teléfono a un DNS que bloquea los sitios para adultos y lo deja fijo ahí. Cubre todos los navegadores y apps.';

  @override
  String get dnsStandardBody =>
      'El filtro de contenido adulto es el DNS privado de Android, apuntado a un DNS que bloquea los sitios para adultos. Elige uno y configúralo en los ajustes de Android.';

  @override
  String get dnsRecommended => 'Recomendado';

  @override
  String get dnsRecommendedNote => 'Bloquea sitios para adultos, apuestas, anuncios y rastreadores. Mullvad piensa cerrarlo.';

  @override
  String get dnsSafe => 'Filtros seguros';

  @override
  String get dnsSafeNote => 'Todos gratis. Cambiar entre ellos se aplica al momento.';

  @override
  String get dnsNoteCleanBrowsing => 'Bloquea sitios para adultos. También algunos de piratería y streaming.';

  @override
  String get dnsNoteDns4eu => 'Bloquea sitios para adultos y malware. Lo gestiona la UE.';

  @override
  String get dnsNoteCloudflare => 'Bloquea sitios para adultos y malware. También algunos de piratería.';

  @override
  String get dnsNoteAdguard => 'Bloquea sitios para adultos, anuncios y rastreadores. También algunos de piratería.';

  @override
  String get dnsOwn => 'Escribir otro';

  @override
  String get dnsOwnNote => 'Tiene que bloquear los sitios para adultos por sí mismo. Paladin no puede comprobarlo.';

  @override
  String get dnsHowTo =>
      'En los ajustes de Android, busca DNS privado (busca DNS si no lo ves), elige Nombre de host del proveedor de DNS privado, pega la dirección y guarda.';

  @override
  String get openSettings => 'Abrir ajustes';

  @override
  String dnsIsSet(String host) {
    return 'El DNS privado está configurado en $host.';
  }

  @override
  String get setPrivateDns => 'Configurar el DNS privado';

  @override
  String get privateDns => 'DNS privado';

  @override
  String get howFirm => '¿Qué tan firme debe ser Paladin?';

  @override
  String get standard => 'Estándar';

  @override
  String get standardNote => 'Se configura aquí en un minuto. Más fácil de esquivar.';

  @override
  String get strong => 'Fuerte';

  @override
  String get strongNote => 'Mucho más difícil de esquivar. Necesita un ordenador una vez.';

  @override
  String get tierRow => 'Estándar o Fuerte';

  @override
  String thisPhoneUses(String tier) {
    return 'Este teléfono usa $tier.';
  }

  @override
  String get tierStandardNote => 'Se configura en este teléfono. Quien sepa cómo puede esquivarlo.';

  @override
  String get switchToStrong => 'Para pasar a Fuerte';

  @override
  String get inUse => 'En uso';

  @override
  String get toStandard => 'Para volver a Estándar, pausa Paladin y quítalo; luego instálalo de nuevo y elige Estándar.';

  @override
  String get uninstallProtection => 'Protección contra desinstalación';

  @override
  String get uninstallBody => 'Paladin solo se puede desinstalar después de pausarlo.';

  @override
  String get uninstallBodyChild => 'Paladin solo se puede desinstalar con el PIN parental.';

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
  String get strongStepAdb => '3. Consigue adb, la herramienta que habla con el teléfono:';

  @override
  String get adbWindows => 'Windows: descarga Platform Tools desde la página de Google, descomprímelo y abre una terminal en esa carpeta.';

  @override
  String get adbMac => 'Mac, con Homebrew:';

  @override
  String get adbLinux => 'Linux (Ubuntu, Debian; en Fedora: sudo dnf install android-tools):';

  @override
  String get strongStep3 => '4. En el ordenador, ejecuta:';

  @override
  String get adbFromFolder => '¿Lo ejecutas desde la carpeta descomprimida? Empieza con ./adb en Mac o Linux, o .\\adb en PowerShell.';

  @override
  String get strongStep4 => '5. Abre Paladin de nuevo para seguir.';

  @override
  String get welcome => 'Te damos la bienvenida a Paladin';

  @override
  String get intro1Body => 'Paladin bloquea los sitios para adultos en este teléfono.';

  @override
  String get intro1Limit => 'Sin cuenta. Paladin nunca ve lo que navegas.';

  @override
  String get intro2Title => 'Más estricto ya, menos estricto después';

  @override
  String get intro2Body => 'Bloquear más funciona al instante. Desbloquear espera el tiempo que elijas, como un día, para que un momento de debilidad pase.';

  @override
  String get intro2Limit => 'En un teléfono configurado para otra persona, desbloquear necesita tu PIN en lugar de esperar.';

  @override
  String get intro3Title => 'Cambia de idea cuando quieras';

  @override
  String get intro3Body =>
      'Todo lo que espera aparece en Pendientes, donde puedes cancelarlo. La pausa apaga Paladin hasta que lo vuelvas a activar, y también espera.';

  @override
  String get intro3Limit => 'Solo puedes quitar Paladin mientras está en pausa.';

  @override
  String get intro4Title => 'También los teléfonos que cuidas';

  @override
  String get intro4Body => 'Configura Paladin en su teléfono con Para otra persona y vincúlalo con el tuyo. Luego cambias sus reglas desde tu teléfono.';

  @override
  String get intro4Limit => 'Los dos teléfonos necesitan el mismo Wi-Fi para mantenerse sincronizados.';

  @override
  String get tourAtStart => 'Mostrar este recorrido al abrir Paladin';

  @override
  String get showTour => 'Ver el recorrido';

  @override
  String get howUse => '¿Cómo usarás Paladin aquí?';

  @override
  String get forMe => 'Para mí';

  @override
  String get forMeNote => 'Los cambios menos estrictos esperan el tiempo que elijas.';

  @override
  String get forOthers => 'Para otra persona';

  @override
  String get forOthersNote => 'Alguien a quien cuidas.';

  @override
  String get whosePhone => '¿Es su teléfono o el tuyo?';

  @override
  String get theirPhone => 'Su teléfono';

  @override
  String get theirPhoneNote => 'Protegido y bloqueado con un PIN que eliges.';

  @override
  String get myPhone => 'Mi teléfono';

  @override
  String get myPhoneNote => 'Aquí no se bloquea nada. Desde él cuidas sus teléfonos.';

  @override
  String get setPin => 'Crea un PIN parental';

  @override
  String get setPinNote => 'Hace falta para desbloquear cosas o quitar Paladin.';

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
  String get stricterAtOnce => 'Hacerlo más estricto siempre funciona al instante.';

  @override
  String get whatToBlock => 'Qué bloquear';

  @override
  String get protectApps => 'Proteger apps';

  @override
  String get pickApps => 'Elegir apps';

  @override
  String get pickOtherApps => 'Elegir otras apps';

  @override
  String get whatPaladinHides => 'Lo que Paladin oculta';

  @override
  String get hidesBody =>
      'Estas apps podrían saltarse el filtro de contenido adulto, así que Paladin las oculta. Desmarca la que necesites y pasará a tus apps permitidas.';

  @override
  String get hidesBrowser => 'Un navegador que Paladin no puede configurar';

  @override
  String get hidesVpn => 'Una app de VPN';

  @override
  String get hidesLater => 'Más adelante, permitir una de estas espera el bloqueo temporal.';

  @override
  String get hidesLaterChild => 'Más adelante, permitir una de estas necesita el PIN.';

  @override
  String get yourBrowser => 'Tu navegador';

  @override
  String get browserBody =>
      'Elige el navegador que abre los enlaces. Paladin configura estos, así que en ellos no se puede saltar el filtro de contenido adulto.';

  @override
  String get browserBodyStandard =>
      'Elige en los ajustes de Android el navegador que abre los enlaces. Deja su DNS seguro desactivado para que el filtro de contenido adulto funcione en él.';

  @override
  String get noBrowserHere =>
      'En este teléfono no hay ninguno de los navegadores que Paladin configura: Quetta, Chrome, Brave, Vivaldi, Kiwi o Cromite. Después de configurarlo, puedes permitir uno desde Apps.';

  @override
  String get chooseInAndroid => 'Elegir en Android';

  @override
  String get readyTitle => 'Listo cuando quieras';

  @override
  String get readyBody => 'Puedes cambiar todo esto luego en Reglas y Más.';

  @override
  String get readyBodyChild => 'Después, vincúlalo con tu teléfono: Más y luego Vincular con el teléfono de un padre.';

  @override
  String get looserChanges => 'Cambios menos estrictos';

  @override
  String get needPin => 'Necesitan el PIN parental';

  @override
  String get turnPaladinOn => 'Activar Paladin';

  @override
  String get pairIntro => 'Ambos teléfonos en el mismo Wi-Fi.';

  @override
  String get addChildTitle => 'Añadir el teléfono de un niño';

  @override
  String get addChildStep1 => '1. En su teléfono, configura Paladin y elige Para otra persona y luego Su teléfono.';

  @override
  String get addChildStep2 => '2. En ese teléfono, abre Más y toca Vincular con el teléfono de un padre.';

  @override
  String get addChildStep3 => '3. Tócalo abajo y escribe el código que muestra.';

  @override
  String get addOwnTitle => 'Añadir otro teléfono tuyo';

  @override
  String get addOwnBody => 'Los dos teléfonos compartirán las mismas reglas.';

  @override
  String addOwnWaits(String time) {
    return 'Vincular espera $time primero. Pídelo en los dos teléfonos; se abre solo cuando esté listo.';
  }

  @override
  String get addOwnAsk => 'Pídelo en los dos teléfonos y toca Hacerlo en Pendientes.';

  @override
  String get addOwnOpen => 'Muestra un código en un teléfono y escríbelo en el otro.';

  @override
  String get parentPairBody => 'En el teléfono del padre o la madre, toca Añadir el teléfono de un niño y escribe este código.';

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
  String get looking => 'Buscando…';

  @override
  String get showCode => 'Mostrar un código';

  @override
  String get newCode => 'Código nuevo';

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
  String get blockSiteTitle => 'Bloquear un sitio';

  @override
  String blockAnAppFor(String who) {
    return 'Bloquear una app para $who';
  }

  @override
  String blockSiteFor(String who) {
    return 'Bloquear un sitio para $who';
  }

  @override
  String get appHint => 'Nombre de la app, como Snapchat';

  @override
  String get pickAnApp => 'Elige una app';

  @override
  String get unblockingWaits => 'Desbloquear tarda';

  @override
  String get ruleNoteLock => 'Desbloquear tarda lo que tu bloqueo temporal. Una pausa también lo quita.';

  @override
  String get ruleNoteKept => 'Sigue activo aunque Paladin esté en pausa. Solo lo quita desbloquearlo, tras su espera.';

  @override
  String get onInPause => 'Sigue activo en pausa';

  @override
  String get offInPause => 'Se quita en pausa';

  @override
  String get searchApps => 'Buscar apps';

  @override
  String get noApps => 'No hay apps para elegir.';

  @override
  String get noAppMatch => 'Ninguna app coincide.';

  @override
  String get searchOrType => 'Busca o escribe un nombre de paquete o un enlace de Play';

  @override
  String typedApp(String pkg) {
    return 'Usar $pkg';
  }

  @override
  String get searchOrWord => 'Busca apps o escribe una palabra';

  @override
  String anyAppWith(String word) {
    return 'Cualquier app con \"$word\" en su nombre';
  }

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
  String get reqPair => 'Vincular otro teléfono tuyo';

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
  String reqAllowList(String name) {
    return 'Añadir $name a las apps permitidas';
  }

  @override
  String reqDns(String host) {
    return 'Filtro DNS: $host';
  }

  @override
  String get helpBlocksTitle => 'Qué bloquea Paladin';

  @override
  String get helpBlocksBody =>
      'Los sitios para adultos, en todo el teléfono, mediante un DNS que los filtra. En Fuerte, también los sitios que añadas en Reglas, SafeSearch de Google en tus navegadores y las apps que bloquees.';

  @override
  String get helpLockBody =>
      'Todo lo que hace Paladin menos estricto espera el bloqueo temporal: desbloquear, apagar algo, pausar. Hacerlo más estricto funciona al instante. Cambia el bloqueo temporal en Reglas.';

  @override
  String get helpPendingBody =>
      'Todo lo que espera aparece ahí con el tiempo que falta. Cancela lo que sea antes de que pase. Cuando llega su hora, pasa solo y recibes una notificación.';

  @override
  String get helpPauseTitle => 'Pausar y quitar';

  @override
  String get helpPauseBody => 'Pausa Paladin en Más. Una vez en pausa, Inicio muestra Quitar Paladin. Volver a activarlo todo funciona al instante.';

  @override
  String get helpAppsBody =>
      'Bloquear apps nuevas mantiene ocultas las apps nuevas hasta que las desbloquees. Las apps protegidas no se pueden desinstalar ni restablecer. Las apps permitidas nunca se bloquean por ser nuevas, y mientras el filtro de contenido adulto esté activo, las apps de VPN y algunos navegadores tienen que estar permitidos. Todo esto necesita Fuerte.';

  @override
  String get helpNotesBody =>
      'Guarda bajo llave algo que no quieras tener a mano por impulso, como una contraseña. Leerlo espera el tiempo que elegiste. Se queda solo en este teléfono.';

  @override
  String get helpFamilyBody =>
      'Configura su teléfono con Para otra persona y luego Su teléfono, y elige un PIN. Vincúlalo con tu teléfono desde Otros dispositivos. Los cambios desde tu teléfono se aplican al instante; en su teléfono, los cambios menos estrictos necesitan el PIN.';

  @override
  String get helpTierBody =>
      'Estándar se configura en el teléfono en un minuto, y quien sepa cómo puede esquivarlo. Fuerte necesita un ordenador una vez y es mucho más difícil de esquivar. Más y luego Estándar o Fuerte explica cómo cambiar.';

  @override
  String get helpPrivacyTitle => 'Tu privacidad';

  @override
  String get helpPrivacyBody =>
      'Paladin nunca ve lo que navegas. El filtro de contenido adulto es un servicio DNS: como cualquier DNS, ve los nombres de los sitios que abre el teléfono, según su propia política de privacidad. Los teléfonos vinculados comparten reglas por tu Wi-Fi, y el teléfono de un niño muestra sus apps a sus padres. Paladin no tiene cuenta ni servidor.';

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
  String get rLetGo => 'Paladin dejó de proteger este teléfono. Ya puedes desinstalarlo.';

  @override
  String get rLetGoNotes =>
      'Paladin dejó de proteger este teléfono. Ya puedes desinstalarlo. Desinstalarlo borra tus notas bloqueadas, así que abre antes las que aún necesites.';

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
  String get rSharedRulesBroken => 'Las reglas compartidas de Paladin no se abrieron, así que usa su configuración más estricta hasta que lo hagan.';

  @override
  String get rGuardNotRunning => 'La guardia de Paladin no está funcionando. Se reinicia sola en 15 minutos o al volver a abrir Paladin.';

  @override
  String get rNewerPeer => 'Otro teléfono tiene un Paladin más nuevo. Actualiza este para que sigan sincronizándose.';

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
    return 'La pausa está en espera, lista en $time. Empieza sola y te avisa.';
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
  String rBlockedAgain(String name) {
    return '$name vuelve a estar bloqueada.';
  }

  @override
  String rBlocked(String name) {
    return 'Bloqueado: $name.';
  }

  @override
  String rListed(String name) {
    return '$name está en tus apps permitidas.';
  }

  @override
  String rUnlisted(String name) {
    return '$name ya no está en tus apps permitidas.';
  }

  @override
  String rDnsNow(String host) {
    return 'El filtro DNS ahora es $host.';
  }

  @override
  String get rDnsNoFilter =>
      'Ese DNS no bloquea los sitios para adultos, así que no puede ser el filtro de contenido adulto. Elige uno de la lista u otro DNS que los bloquee.';

  @override
  String get rDnsUnreachable => 'Paladin no pudo contactar con ese DNS para comprobarlo. Revisa el nombre y la conexión e inténtalo de nuevo.';

  @override
  String rBrowserSet(String name) {
    return '$name abre los enlaces ahora.';
  }

  @override
  String get rNotDns => 'Eso no es una dirección DNS. Se parece a dns.example.com.';

  @override
  String rDnsNotYet(String host) {
    return 'El DNS privado aún no está en $host, así que los sitios para adultos no se filtran. Paladin sigue intentándolo; si esto sigue, revisa la dirección en Reglas.';
  }

  @override
  String rStdDnsUnset(String host) {
    return 'El DNS privado no está configurado en $host, así que los sitios para adultos no se filtran. Configúralo en los ajustes de Android.';
  }

  @override
  String get rGuardOff => 'La guardia de Paladin está apagada en los ajustes de accesibilidad de Android, así que Paladin se puede apagar desde Ajustes.';

  @override
  String get rAlreadySetUp => 'Paladin ya está configurado.';

  @override
  String get rOnlySelf => 'Solo un teléfono configurado para ti puede hacerlo.';

  @override
  String get rPinChanged => 'El PIN parental se cambió.';
}
