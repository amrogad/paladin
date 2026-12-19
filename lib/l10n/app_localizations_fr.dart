// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get notNow => 'Pas maintenant';

  @override
  String get cancel => 'Annuler';

  @override
  String get back => 'Retour';

  @override
  String get continueButton => 'Continuer';

  @override
  String get remove => 'Retirer';

  @override
  String get delete => 'Supprimer';

  @override
  String get keepIt => 'La garder';

  @override
  String get yesDoIt => 'Oui, vas-y';

  @override
  String get stop => 'Arrêter';

  @override
  String get pause => 'Mettre en pause';

  @override
  String get save => 'Enregistrer';

  @override
  String get pair => 'Associer';

  @override
  String get show => 'Afficher';

  @override
  String get ask => 'Demander';

  @override
  String get copy => 'Copier';

  @override
  String get copied => 'Copié';

  @override
  String get tryAgain => 'Réessayer';

  @override
  String get done => 'Terminé';

  @override
  String get unblock => 'Débloquer';

  @override
  String get block => 'Bloquer';

  @override
  String get pick => 'Choisir';

  @override
  String get set => 'Définir';

  @override
  String get rename => 'Renommer';

  @override
  String get next => 'Suivant';

  @override
  String get skip => 'Passer';

  @override
  String get getStarted => 'Commencer';

  @override
  String get help => 'Aide';

  @override
  String get wrongPin => 'Ce code n\'est pas le bon.';

  @override
  String get didntWork => 'Ça n\'a pas marché. Rien n\'a changé ; réessaie.';

  @override
  String get on => 'activé';

  @override
  String get off => 'désactivé';

  @override
  String get never => 'jamais';

  @override
  String get thisPhone => 'ce téléphone';

  @override
  String get cantReadSettings => 'Paladin n\'a pas pu lire ses réglages.';

  @override
  String get starting => 'Démarrage…';

  @override
  String get protectionStaysOn => 'La protection reste active. Réessaie, ou redémarre le téléphone.';

  @override
  String get navHome => 'Accueil';

  @override
  String get navRules => 'Règles';

  @override
  String get navApps => 'Apps';

  @override
  String get navPending => 'En attente';

  @override
  String get navMore => 'Plus';

  @override
  String get thisDevice => 'Cet appareil';

  @override
  String get otherDevicesNote => 'Associe le téléphone d\'un enfant';

  @override
  String stepOf(int step, int total) {
    return 'Étape $step sur $total';
  }

  @override
  String get beta => 'Bêta';

  @override
  String get footer => 'Fonctionne hors ligne. Sans compte.';

  @override
  String get protectionOn => 'La protection est active';

  @override
  String get looseningNeedsPin => 'Verrouillé par le code parental';

  @override
  String get paused => 'En pause';

  @override
  String get pausedNote => 'Tout est coupé jusqu\'à ce que tu le réactives.';

  @override
  String get offForPass => 'Coupé pour un pass';

  @override
  String passNote(String when) {
    return 'Tout se réactive $when.';
  }

  @override
  String get somethingNeedsYou => 'Actif, mais quelque chose t\'attend';

  @override
  String get turnBackOn => 'Tout réactiver';

  @override
  String get stopProtectingPhone => 'Ne plus protéger ce téléphone';

  @override
  String get removePaladin => 'Retirer Paladin';

  @override
  String get turnOnProtection => 'Activer la protection contre la désinstallation';

  @override
  String get pendingChanges => 'Changements en attente';

  @override
  String get nothingWaiting => 'Rien n\'est en attente.';

  @override
  String countingDown(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n changements en cours de décompte.', one: '1 changement en cours de décompte.');
    return '$_temp0';
  }

  @override
  String pendingSummary(int n, int r) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n changements en attente, $r prêts.', one: '1 changement en attente, $r prêt.');
    return '$_temp0';
  }

  @override
  String get seePending => 'Voir les changements en attente';

  @override
  String get areYouSure => 'Tu es sûr ?';

  @override
  String get warnRemove => 'Cela retire Paladin de ce téléphone pour de bon.';

  @override
  String get warnRemoveNotes => 'Désinstaller Paladin supprime tes notes verrouillées.';

  @override
  String get warnPause => 'Cela coupe tout jusqu\'à ce que tu reprennes.';

  @override
  String get removeTitle => 'Retirer Paladin ?';

  @override
  String get removeBody => 'Paladin arrête de protéger ce téléphone maintenant, et tu peux le désinstaller.';

  @override
  String get removeBodyNotes =>
      'Paladin arrête de protéger ce téléphone maintenant, et tu peux le désinstaller. Le désinstaller supprime tes notes verrouillées : ouvre d\'abord celles dont tu as encore besoin.';

  @override
  String stopManagingTitle(String who) {
    return 'Arrêter de gérer $who ?';
  }

  @override
  String get stopManagingBody => 'Ce téléphone garde ses règles. Associe-le à nouveau pour le gérer.';

  @override
  String pauseWho(String who) {
    return 'Mettre $who en pause ?';
  }

  @override
  String get childPausedNote => 'Tout est coupé sur ce téléphone jusqu\'à ce que tu le réactives.';

  @override
  String get stopProtectingTitle => 'Ne plus protéger ce téléphone ?';

  @override
  String get stopProtectingBody => 'Le blocage s\'arrête ici. Tu gères toujours les téléphones de tes enfants.';

  @override
  String get stopProtecting => 'Ne plus protéger';

  @override
  String get yourPhone => 'Ton téléphone';

  @override
  String get sharesYourRules => 'Partage tes règles';

  @override
  String get childsPhone => 'Téléphone d\'enfant';

  @override
  String get nonePaired => 'Aucun appareil associé pour le moment.';

  @override
  String get childrensPhones => 'Téléphones des enfants';

  @override
  String get addChildPhone => '+  Ajouter le téléphone d\'un enfant';

  @override
  String get unpair => 'Dissocier';

  @override
  String unpairTitle(String name) {
    return 'Dissocier $name ?';
  }

  @override
  String get unpairBody => 'Les deux gardent leurs règles. Dissocie aussi sur l\'autre téléphone.';

  @override
  String get changePin => 'Changer le code parental';

  @override
  String get newPinTitle => 'Choisis un nouveau code';

  @override
  String get pinsDidntMatchNothing => 'Les deux codes ne correspondent pas. Rien n\'a changé.';

  @override
  String get protectThisToo => 'Protéger aussi cet appareil';

  @override
  String get reportProblem => 'Signaler un problème';

  @override
  String get noBrowser => 'Aucun navigateur ne l\'a ouvert. Va sur github.com/amrogad/paladin/issues.';

  @override
  String get parentsPhones => 'Téléphones des parents';

  @override
  String get pairWithParent => 'Associer au téléphone d\'un parent';

  @override
  String get pausePaladin => 'Mettre Paladin en pause';

  @override
  String get needsPin => 'Demande le code parental';

  @override
  String waitsTime(String time) {
    return 'Attend $time';
  }

  @override
  String get stopManaging => 'Arrêter de gérer ce téléphone';

  @override
  String get blocking => 'Blocage';

  @override
  String get blockNewApps => 'Bloquer les nouvelles apps';

  @override
  String get filterAdultSites => 'Filtrer les sites pour adultes';

  @override
  String get adultFilter => 'Filtre de contenu adulte';

  @override
  String get dnsFilterRow => 'Filtre DNS';

  @override
  String get filterBlocksNote => 'Les apps VPN et certains navigateurs restent bloqués.';

  @override
  String get timeLock => 'Verrou temporel';

  @override
  String timeLockIs(String time) {
    return 'Verrou temporel : $time';
  }

  @override
  String timeLockNote(String time) {
    return 'Plus long : tout de suite. Plus court : dans $time.';
  }

  @override
  String get protectedApps => 'Apps protégées';

  @override
  String get protectedNote => 'Impossible de les désinstaller ou de les réinitialiser.';

  @override
  String get protectedNoteChild => 'Impossible de les désinstaller ou de les réinitialiser sur ce téléphone-là.';

  @override
  String get protectApp => '+  Protéger une app';

  @override
  String get pickAppToProtect => 'Choisis une app à protéger';

  @override
  String get allowedApps => 'Apps autorisées';

  @override
  String get allowedNote => 'Les apps que Paladin laisse passer.';

  @override
  String get allowApp => '+  Autoriser une app';

  @override
  String get pickAppToAllow => 'Autoriser une app';

  @override
  String get stopAllowing => 'Retirer de la liste';

  @override
  String get notInstalled => 'Pas encore installée';

  @override
  String get blockedApps => 'Apps bloquées';

  @override
  String get appsShowOnceSync => 'Ses apps s\'affichent ici dès qu\'il se synchronise via le Wi-Fi de la maison.';

  @override
  String get nothingYet => 'Rien pour le moment.';

  @override
  String get browser => 'Navigateur';

  @override
  String get vpnApp => 'App VPN';

  @override
  String get unblockNeedsPin => 'Débloquer demande le code parental';

  @override
  String get blockAnApp => '+  Bloquer une app';

  @override
  String get blockedSites => 'Sites bloqués';

  @override
  String get blockSite => '+  Bloquer un site';

  @override
  String get sitesNeedStrong => 'Bloquer des sites demande le mode Fort.';

  @override
  String get removalPending => 'Retrait en attente';

  @override
  String get lockedNotes => 'Notes verrouillées';

  @override
  String get lockedNotesNote => 'Lisibles seulement après une attente que tu choisis.';

  @override
  String get notesBroken => 'Notes illisibles pour l\'instant. Rien n\'est supprimé ; rouvre Paladin.';

  @override
  String noteOpensIn(String time) {
    return 'S\'ouvre dans $time';
  }

  @override
  String noteOpenFor(String time) {
    return 'Ouverte pendant $time';
  }

  @override
  String noteLockedWaits(String time) {
    return 'Verrouillée · attend $time';
  }

  @override
  String get deleteNoteTip => 'Supprimer la note';

  @override
  String get lockNote => '+  Verrouiller une note';

  @override
  String deleteNoteTitle(String title) {
    return 'Supprimer « $title » ?';
  }

  @override
  String get deleteNoteBody => 'Personne ne pourra la lire après. Garde une copie papier si besoin.';

  @override
  String get noteLockedAgain => 'Cette note est de nouveau verrouillée.';

  @override
  String get lockItAgain => 'La reverrouiller';

  @override
  String get lockNoteTitle => 'Verrouiller une note';

  @override
  String get noteNameHint => 'Nom, par exemple Mot de passe Instagram';

  @override
  String get noteTextHint => 'Le texte à verrouiller';

  @override
  String get showTyping => 'Afficher ce que tu tapes';

  @override
  String get hideTyping => 'Masquer ce que tu tapes';

  @override
  String get readingWaits => 'La lire attend';

  @override
  String get noteStays => 'Reste uniquement sur ce téléphone. Retirer Paladin la supprime.';

  @override
  String get lockNoteButton => 'Verrouiller la note';

  @override
  String get readyNow => 'Prêt';

  @override
  String timeLeft(String time) {
    return 'Encore $time';
  }

  @override
  String get doIt => 'Le faire';

  @override
  String get notHeardYet => 'Ses apps s\'affichent ici dès qu\'il se synchronise par ton Wi-Fi.';

  @override
  String get changesApplyAtOnce => 'Les changements faits ici s\'appliquent tout de suite.';

  @override
  String get pauseThisPhone => 'Mettre ce téléphone en pause';

  @override
  String get siteFilter => 'Filtre de sites';

  @override
  String get agreeTurnOn => 'Accepter et activer';

  @override
  String get guardTitle => 'La garde de Paladin';

  @override
  String get guardDisclosure =>
      'Paladin utilise le service d\'accessibilité d\'Android uniquement pour arrêter les écrans de Paramètres qui le désactiveraient ou changeraient son DNS privé.';

  @override
  String get guardIsOn => 'La garde est active.';

  @override
  String get turnOnGuard => 'Activer la garde de Paladin';

  @override
  String get disclosurePrivacy => 'Elle ne lit que ces écrans de Paramètres, sur ce téléphone. Rien n\'est enregistré ni envoyé.';

  @override
  String get greyedOut => 'Grisé ? Infos de l\'app, ⋮, puis Autoriser les paramètres restreints.';

  @override
  String get dnsStrongBody => 'Le DNS privé est verrouillé sur un filtre qui bloque les sites adultes.';

  @override
  String get dnsStandardBody => 'Choisis un filtre, puis mets-le en DNS privé dans les réglages Android.';

  @override
  String get dnsRecommended => 'Recommandé';

  @override
  String get dnsSafe => 'Filtres sûrs';

  @override
  String get dnsSafeNote => 'Tous gratuits. Passer de l\'un à l\'autre s\'applique tout de suite.';

  @override
  String get dnsNoteCleanBrowsing => 'Bloque les sites pour adultes. Aussi certains sites de piratage et de streaming.';

  @override
  String get dnsNoteDns4eu => 'Bloque les sites pour adultes et les logiciels malveillants. Géré par l\'UE.';

  @override
  String get dnsNoteCloudflare => 'Bloque les sites pour adultes et les logiciels malveillants. Aussi certains sites de piratage.';

  @override
  String get dnsNoteAdguard => 'Bloque sites adultes, pubs, traqueurs et certains sites de piratage.';

  @override
  String get dnsOwn => 'En saisir un autre';

  @override
  String get dnsOwnNote => 'Il doit bloquer les sites adultes. Paladin vérifie d\'abord.';

  @override
  String get dnsHowTo => 'Cherche DNS dans Paramètres, choisis Nom d\'hôte du fournisseur DNS privé, colle et enregistre.';

  @override
  String get openSettings => 'Ouvrir les paramètres';

  @override
  String dnsIsSet(String host) {
    return 'Le DNS privé est réglé sur $host.';
  }

  @override
  String get setPrivateDns => 'Régler le DNS privé';

  @override
  String get privateDns => 'DNS privé';

  @override
  String get howFirm => 'Quelle fermeté pour Paladin ?';

  @override
  String get standard => 'Standard';

  @override
  String get standardNote => 'Se configure ici en une minute. Plus facile à contourner.';

  @override
  String get strong => 'Fort';

  @override
  String get strongNote => 'Bien plus difficile à contourner. Demande un ordinateur une fois.';

  @override
  String get tierRow => 'Standard ou Fort';

  @override
  String thisPhoneUses(String tier) {
    return 'Ce téléphone utilise $tier.';
  }

  @override
  String get tierStandardNote => 'Se configure sur le téléphone. Plus facile à contourner.';

  @override
  String get switchToStrong => 'Pour passer en Fort';

  @override
  String get inUse => 'Utilisé';

  @override
  String get toStandard => 'Pour revenir : pause, retire Paladin, réinstalle-le et choisis Standard.';

  @override
  String get uninstallProtection => 'Protection contre la désinstallation';

  @override
  String get uninstallBody => 'Paladin ne peut être désinstallé qu’après sa mise en pause.';

  @override
  String get uninstallBodyChild => 'Paladin ne peut être désinstallé qu’avec le code parental.';

  @override
  String get uninstallOn => 'La protection contre la désinstallation est active.';

  @override
  String get turnItOn => 'L\'activer';

  @override
  String get strongTitle => 'Le mode fort demande un ordinateur une fois';

  @override
  String get strongBody => 'Android ne le permet que par une configuration unique.';

  @override
  String get fromComputer => 'Depuis un ordinateur';

  @override
  String get strongStep1 => '1. Retire tous les comptes (Paramètres, Comptes). Rajoute-les après.';

  @override
  String get strongStep2 => '2. Active le débogage USB (Options pour les développeurs) et branche le téléphone.';

  @override
  String get strongStepAdb => '3. Installe adb, l\'outil qui parle au téléphone :';

  @override
  String get adbWindows => 'Windows : télécharge Platform Tools chez Google, décompresse-le, ouvre un terminal dedans.';

  @override
  String get adbMac => 'Mac, avec Homebrew :';

  @override
  String get adbLinux => 'Linux (Ubuntu, Debian ; sur Fedora : sudo dnf install android-tools) :';

  @override
  String get strongStep3 => '4. Sur l\'ordinateur, lance :';

  @override
  String get adbFromFolder => 'Depuis le dossier décompressé ? Utilise ./adb (Mac, Linux) ou .\\adb (PowerShell).';

  @override
  String get strongStep4 => '5. Rouvre Paladin pour continuer.';

  @override
  String get welcome => 'Bienvenue dans Paladin';

  @override
  String get intro1Body => 'Paladin bloque les sites pour adultes sur ce téléphone.';

  @override
  String get intro1Limit => 'Sans compte. Paladin ne voit jamais ce que tu consultes.';

  @override
  String get intro2Title => 'Bloque maintenant, débloque plus tard';

  @override
  String get intro2Body => 'Bloquer est immédiat. Débloquer attend, pour qu\'un moment de faiblesse passe.';

  @override
  String get intro2Limit => 'Sur le téléphone de quelqu\'un d\'autre, débloquer demande ton code.';

  @override
  String get intro3Title => 'Change d\'avis quand tu veux';

  @override
  String get intro3Body => 'Vois et annule ce qui attend dans En attente. La pause attend aussi.';

  @override
  String get intro3Limit => 'Tu ne peux retirer Paladin que pendant une pause.';

  @override
  String get intro4Title => 'Les téléphones dont tu t\'occupes aussi';

  @override
  String get intro4Body => 'Configure son téléphone avec Pour quelqu\'un d\'autre, puis associe-le au tien.';

  @override
  String get intro4Limit => 'Les deux téléphones doivent être sur le même Wi-Fi pour rester synchronisés.';

  @override
  String get tourAtStart => 'Afficher cette visite à l\'ouverture de Paladin';

  @override
  String get showTour => 'Voir la visite';

  @override
  String get howUse => 'Comment vas-tu utiliser Paladin ici ?';

  @override
  String get forMe => 'Pour moi';

  @override
  String get forMeNote => 'Débloquer attend le temps que tu choisis.';

  @override
  String get forOthers => 'Pour quelqu\'un d\'autre';

  @override
  String get forOthersNote => 'Quelqu\'un dont tu t\'occupes.';

  @override
  String get whosePhone => 'Est-ce son téléphone ou le tien ?';

  @override
  String get theirPhone => 'Son téléphone';

  @override
  String get theirPhoneNote => 'Protégé, et verrouillé par un code que tu choisis.';

  @override
  String get myPhone => 'Mon téléphone';

  @override
  String get myPhoneNote => 'Rien n\'est bloqué ici. Tu gères leurs téléphones d\'ici.';

  @override
  String get setPin => 'Choisis un code parental';

  @override
  String get setPinNote => 'Nécessaire pour débloquer quelque chose ou retirer Paladin.';

  @override
  String get samePinAgain => 'Saisis le même code à nouveau';

  @override
  String get pinsDidntMatch => 'Les deux codes ne correspondent pas. Recommence.';

  @override
  String get parentPin => 'Code parental';

  @override
  String get enterParentPin => 'Saisis le code parental pour continuer.';

  @override
  String get enterPin => 'Saisis un code à 4 chiffres';

  @override
  String get pinWriteDown => 'Note-le en lieu sûr. Paladin ne peut pas le réinitialiser.';

  @override
  String get stricterAtOnce => 'Bloquer est immédiat. Débloquer attend ce temps-là.';

  @override
  String get whatToBlock => 'Quoi bloquer';

  @override
  String get protectApps => 'Protéger des apps';

  @override
  String get pickApps => 'Choisir des apps';

  @override
  String get pickOtherApps => 'Choisir d\'autres apps';

  @override
  String get whatPaladinHides => 'Ce que Paladin cache';

  @override
  String get hidesBody => 'Elles pourraient contourner le filtre. Décoche-en une pour l\'autoriser.';

  @override
  String get hidesBrowser => 'Un navigateur que Paladin ne peut pas régler';

  @override
  String get hidesVpn => 'Une app de VPN';

  @override
  String get hidesLater => 'Plus tard, autoriser l\'une d\'elles attend le verrou temporel.';

  @override
  String get hidesLaterChild => 'Plus tard, autoriser l\'une d\'elles demande le code.';

  @override
  String get yourBrowser => 'Ton navigateur';

  @override
  String get browserBody => 'Choisis le navigateur des liens. Ceux-ci gardent le filtre actif.';

  @override
  String get browserBodyStandard => 'Choisis-en un dans les réglages Android, avec son DNS sécurisé désactivé.';

  @override
  String get noBrowserHere => 'Aucun installé (Quetta, Chrome, Brave, Vivaldi, Kiwi, Cromite). Autorise-en un plus tard dans Apps.';

  @override
  String get chooseInAndroid => 'Choisir dans Android';

  @override
  String get readyTitle => 'Prêt quand tu veux';

  @override
  String get readyBody => 'Tu peux tout changer plus tard dans Règles et Plus.';

  @override
  String get readyBodyChild => 'Ensuite, associe-le à ton téléphone : Plus, puis Associer au téléphone d\'un parent.';

  @override
  String get looserChanges => 'Débloquer';

  @override
  String get needPin => 'Demandent le code parental';

  @override
  String get turnPaladinOn => 'Activer Paladin';

  @override
  String get pairIntro => 'Les deux téléphones sur le même Wi-Fi.';

  @override
  String get addChildTitle => 'Ajouter le téléphone d\'un enfant';

  @override
  String get addChildStep1 => '1. Sur son téléphone, installe Paladin : Pour quelqu\'un d\'autre, puis Son téléphone.';

  @override
  String get addChildStep2 => '2. Là, ouvre Plus et touche Associer au téléphone d\'un parent.';

  @override
  String get addChildStep3 => '3. Touche-le ci-dessous et tape le code qu\'il affiche.';

  @override
  String get parentPairBody => 'Sur le téléphone du parent, touche Ajouter le téléphone d\'un enfant, puis tape ce code.';

  @override
  String pairWithName(String name) {
    return 'Associer à $name';
  }

  @override
  String get codeHint => 'Le code à 6 chiffres affiché';

  @override
  String get pairing => 'Association…';

  @override
  String get phonesShowing => 'Téléphones qui affichent un code';

  @override
  String get looking => 'Recherche…';

  @override
  String get showCode => 'Afficher un code';

  @override
  String get newCode => 'Nouveau code';

  @override
  String get notPairedAnyMore => 'Ce téléphone n\'est plus associé à celui-ci.';

  @override
  String get managesThisPhone => 'Gère ce téléphone';

  @override
  String get changeReaches => 'Un changement sur l\'un arrive sur l\'autre par Wi-Fi.';

  @override
  String get blockAnAppTitle => 'Bloquer une app';

  @override
  String get blockSiteTitle => 'Bloquer un site';

  @override
  String blockAnAppFor(String who) {
    return 'Bloquer une app pour $who';
  }

  @override
  String blockSiteFor(String who) {
    return 'Bloquer un site pour $who';
  }

  @override
  String get appHint => 'Nom de l\'app, comme Snapchat';

  @override
  String get pickAnApp => 'Choisis une app';

  @override
  String get ruleNoteLock => 'Débloquer attend le verrou temporel. La pause le lève.';

  @override
  String get searchApps => 'Rechercher des apps';

  @override
  String get noApps => 'Aucune app à choisir.';

  @override
  String get noAppMatch => 'Aucune app ne correspond.';

  @override
  String get searchOrType => 'Cherche, ou tape un nom de paquet ou un lien Play';

  @override
  String typedApp(String pkg) {
    return 'Utiliser $pkg';
  }

  @override
  String get searchOrWord => 'Cherche une app ou tape un mot';

  @override
  String anyAppWith(String word) {
    return 'Toute app avec « $word » dans son nom';
  }

  @override
  String get unitInstant => 'immédiat';

  @override
  String get unitMinutes => 'minutes';

  @override
  String get unitHours => 'heures';

  @override
  String get unitDays => 'jours';

  @override
  String get instant => 'Immédiat';

  @override
  String minutes(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n minutes', one: '1 minute');
    return '$_temp0';
  }

  @override
  String hours(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n heures', one: '1 heure');
    return '$_temp0';
  }

  @override
  String days(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n jours', one: '1 jour');
    return '$_temp0';
  }

  @override
  String weeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n semaines', one: '1 semaine');
    return '$_temp0';
  }

  @override
  String minShort(int n) {
    return '$n min';
  }

  @override
  String twoParts(String a, String b) {
    return '$a et $b';
  }

  @override
  String inTime(String time) {
    return 'dans $time';
  }

  @override
  String get now => 'maintenant';

  @override
  String get notSynced => 'Pas synchronisé depuis le démarrage de Paladin';

  @override
  String get syncedNow => 'Synchronisé à l\'instant';

  @override
  String syncedAgo(String time) {
    return 'Synchronisé il y a $time';
  }

  @override
  String get notHeard => 'Pas encore de nouvelles';

  @override
  String get heardNow => 'Nouvelles à l\'instant';

  @override
  String heardAgo(String time) {
    return 'Nouvelles il y a $time';
  }

  @override
  String reqUnblock(String name) {
    return 'Débloquer $name';
  }

  @override
  String reqRule(String name, String wait) {
    return 'Règle $name : $wait';
  }

  @override
  String reqReadNote(String title) {
    return 'Lire la note : $title';
  }

  @override
  String reqTimeLock(String time) {
    return 'Verrou temporel : $time';
  }

  @override
  String get reqRemove => 'Retirer Paladin';

  @override
  String get reqPair => 'Associer un autre de tes téléphones';

  @override
  String get reqPause => 'Pause';

  @override
  String get reqStopBlockingNew => 'Ne plus bloquer les nouvelles apps';

  @override
  String reqStopProtecting(String name) {
    return 'Ne plus protéger $name';
  }

  @override
  String get reqSiteFilterOff => 'Filtre de sites désactivé';

  @override
  String get reqSiteFilterOn => 'Filtre de sites activé';

  @override
  String reqAllowList(String name) {
    return 'Ajouter $name aux apps autorisées';
  }

  @override
  String reqDns(String host) {
    return 'Filtre DNS : $host';
  }

  @override
  String get helpBlocksTitle => 'Ce que bloque Paladin';

  @override
  String get helpBlocksBody => 'Les sites pour adultes sur tout le téléphone, via un filtre DNS. En Fort, aussi tes sites et apps bloqués, et SafeSearch.';

  @override
  String get helpLockBody => 'Bloquer est immédiat. Débloquer, désactiver et mettre en pause attendent le verrou temporel. Règle-le dans Règles.';

  @override
  String get helpPendingBody => 'Ce qui attend et le temps restant. Annule avant, sinon ça s\'applique tout seul.';

  @override
  String get helpPauseTitle => 'Pause et retrait';

  @override
  String get helpPauseBody => 'Mets en pause dans Plus. En pause, l\'Accueil affiche Retirer Paladin. Reprendre est immédiat.';

  @override
  String get helpAppsBody =>
      'Les nouvelles apps restent masquées jusqu\'à autorisation. Les apps protégées ne se désinstallent ni ne se réinitialisent. Il faut Fort.';

  @override
  String get helpNotesBody => 'Mets sous clé un mot de passe, par exemple. Le lire attend le temps choisi. Ça reste sur ce téléphone.';

  @override
  String get helpFamilyBody => 'Configure son téléphone avec Pour quelqu\'un d\'autre et un code, puis associe-le depuis Téléphones des enfants.';

  @override
  String get helpTierBody => 'Standard se configure en une minute, mais se contourne plus facilement. Fort demande un ordinateur une fois.';

  @override
  String get helpPrivacyTitle => 'Ta vie privée';

  @override
  String get helpPrivacyBody =>
      'Paladin ne voit jamais ce que tu consultes. Le filtre DNS voit les noms des sites, selon sa politique. Le téléphone d\'un enfant montre ses apps à ses parents. Ni compte ni serveur.';

  @override
  String get rOn => 'Paladin est actif.';

  @override
  String get rPinDigits => 'Choisis un code d’au moins 4 chiffres.';

  @override
  String get rAlreadyProtected => 'Ce téléphone est déjà protégé.';

  @override
  String get rPauseFirstStop => 'Mets d\'abord Paladin en pause. Une fois en pause, ce téléphone pourra arrêter de se protéger.';

  @override
  String get rNotProtectedAnyMore => 'Ce téléphone n\'est plus protégé. Il gère toujours les téléphones de tes enfants.';

  @override
  String rAllowed(String name) {
    return '$name est autorisée.';
  }

  @override
  String rAllowedSync(String name) {
    return '$name est autorisée. Elle apparaîtra sur ce téléphone à la prochaine synchronisation.';
  }

  @override
  String rNoLongerAllowed(String name) {
    return '$name n\'est plus autorisée.';
  }

  @override
  String get rParentPairsChildren => 'Le téléphone d\'un parent s\'associe seulement à des téléphones d\'enfants.';

  @override
  String get rPairOpenHour => 'L\'association est ouverte pendant l\'heure qui vient.';

  @override
  String get rPairOwnOpenHour => 'L\'association de tes téléphones est ouverte pendant l\'heure qui vient.';

  @override
  String rPairOwnOpenFor(String time) {
    return 'L\'association de tes téléphones est ouverte pendant $time.';
  }

  @override
  String get rNeedsPin => 'Il faut le code parental.';

  @override
  String rWaitingHappens(String time) {
    return 'En attente : ça se fera dans $time. Tu peux l\'annuler d\'ici là.';
  }

  @override
  String rAlreadyWaitingNoReset(String time) {
    return 'Déjà en attente, dans $time. Redemander ne remet pas le compteur à zéro.';
  }

  @override
  String get rUnknownSetting => 'Réglage inconnu.';

  @override
  String get rNothingToChange => 'Rien à changer.';

  @override
  String get rNewAppsBlocked => 'Les nouvelles apps sont bloquées jusqu\'à ce que tu les autorises.';

  @override
  String get rNewAppsNotBlocked => 'Les nouvelles apps ne sont plus bloquées.';

  @override
  String rProtected(String name) {
    return '$name est protégée.';
  }

  @override
  String rNoLongerProtected(String name) {
    return '$name n\'est plus protégée.';
  }

  @override
  String get rPauseFirstRemove => 'Mets d\'abord Paladin en pause. Une fois en pause, tu pourras le retirer.';

  @override
  String get rLetGo => 'Paladin a arrêté de protéger ce téléphone. Tu peux le désinstaller maintenant.';

  @override
  String get rLetGoNotes =>
      'Paladin a arrêté de protéger ce téléphone. Tu peux le désinstaller maintenant. Le désinstaller supprime tes notes verrouillées : ouvre d\'abord celles dont tu as encore besoin.';

  @override
  String rNeverUnblocks(String name) {
    return 'Non. Ta propre règle dit que $name ne se débloque jamais.';
  }

  @override
  String get rAppRulesHere => 'Avec la configuration de ce téléphone, les règles d’apps suivent tes autres appareils mais ne peuvent pas bloquer d’apps ici.';

  @override
  String get rCancelled => 'Annulé.';

  @override
  String rNotYetIn(String time) {
    return 'Pas encore : dans $time.';
  }

  @override
  String get rLapsed => 'Cette demande est restée prête plus d’un jour, elle a expiré. Redemande-la si tu la veux toujours.';

  @override
  String get rDone => 'Fait.';

  @override
  String get rNoSuchRequest => 'Cette demande n\'existe pas.';

  @override
  String rRuleWaitsLonger(String name, String time) {
    return 'Pas encore : ta règle pour $name le fait attendre plus, dans $time.';
  }

  @override
  String get rSharedRulesBroken => 'Les règles partagées de Paladin ne se sont pas ouvertes, il applique donc ses réglages les plus stricts en attendant.';

  @override
  String get rGuardNotRunning => 'La garde de Paladin ne tourne pas. Elle redémarre d\'elle-même sous 15 minutes, ou quand tu rouvres Paladin.';

  @override
  String get rNewerPeer => 'Un autre téléphone a un Paladin plus récent. Mets celui-ci à jour pour qu\'ils restent synchronisés.';

  @override
  String get rStdProtectionOff => 'La protection contre la désinstallation est coupée, donc Paladin peut être désinstallé tout de suite.';

  @override
  String get rNothingToResume => 'Rien à reprendre : Paladin est actif.';

  @override
  String get rBackOn => 'Tout est réactivé.';

  @override
  String get rRuleName => 'Une règle vise une app ou un site, nommé avec des lettres, chiffres, points ou tirets.';

  @override
  String get rNoRule => 'Il n\'y a pas de règle pour ça.';

  @override
  String get rAlreadyBlocked => 'C\'est déjà bloqué.';

  @override
  String rRuleRemoved(String name) {
    return 'Ta règle pour $name est retirée.';
  }

  @override
  String rRuleNowWaits(String name, String time) {
    return '$name attend maintenant $time avant déblocage.';
  }

  @override
  String rRuleNever(String name) {
    return '$name ne se débloque plus jamais.';
  }

  @override
  String rAlreadyWaitingApplies(String time) {
    return 'Déjà en attente, s\'applique dans $time.';
  }

  @override
  String rAlreadyWaitingLeft(String time) {
    return 'Déjà en attente, encore $time.';
  }

  @override
  String rRemovingRuleWaits(String name, String time) {
    return 'Retirer ta règle pour $name attend $time. Tu peux l’annuler dans En attente.';
  }

  @override
  String rThatWaits(String time) {
    return 'Ça attend $time. Tu peux l’annuler dans En attente.';
  }

  @override
  String rSettingNow(String setting, String value) {
    return '$setting : maintenant $value.';
  }

  @override
  String rSettingAlready(String setting, String value) {
    return '$setting : déjà $value.';
  }

  @override
  String rSettingGoes(String setting, String from, String to, String time) {
    return '$setting passe de $from à $to dans $time, tout seul. Tu peux l’annuler dans En attente.';
  }

  @override
  String rRuleAlready(String wait) {
    return 'Cette règle est déjà de $wait.';
  }

  @override
  String rShorteningRuleWaits(String name, String wait, String time) {
    return 'Raccourcir ta règle pour $name à $wait attend $time. Tu peux l’annuler dans En attente.';
  }

  @override
  String rCancelledWhat(String what) {
    return 'Annulé : $what.';
  }

  @override
  String get rAlreadyPaused => 'Déjà en pause.';

  @override
  String get rPausedNow => 'En pause : tout est coupé jusqu\'à la reprise.';

  @override
  String rAlreadyWaitingReady(String time) {
    return 'Déjà en attente, prêt dans $time.';
  }

  @override
  String rPauseWaiting(String time) {
    return 'La pause est en attente, prête dans $time. Elle démarre toute seule et te prévient.';
  }

  @override
  String rNotYetReady(String time) {
    return 'Pas encore. Prêt dans $time.';
  }

  @override
  String get rAppliesByItself => 'Celui-là s\'applique tout seul.';

  @override
  String get rUpdateBoth => 'Mets Paladin à jour sur les deux téléphones, puis associe-les à nouveau.';

  @override
  String get rBothChild => 'Les deux téléphones sont configurés pour un enfant. Associe plutôt chacun au téléphone d\'un parent.';

  @override
  String get rPairOwnWaits => 'Seul le téléphone d\'un enfant peut s\'associer à celui-ci.';

  @override
  String rPairedShareWith(String name) {
    return 'Associé à $name. Les deux téléphones partagent maintenant leurs règles.';
  }

  @override
  String get rPairedShare => 'Associés. Les deux téléphones partagent maintenant leurs règles.';

  @override
  String rPairedManagedBy(String name) {
    return 'Associé. $name peut maintenant gérer les règles de ce téléphone.';
  }

  @override
  String rPairedYouManage(String name) {
    return 'Associé. Tu gères maintenant $name depuis ce téléphone.';
  }

  @override
  String get rCodeNoMatch => 'Ce code ne correspond pas. Vérifie-le et réessaie.';

  @override
  String get rPairFailed => 'Ça n\'a pas marché. Réessaie l\'association.';

  @override
  String get rUpdateOther => 'Mets Paladin à jour sur l\'autre téléphone, puis associe-les à nouveau.';

  @override
  String get rCoreNotOpen => 'Le cœur de Paladin n\'est pas ouvert.';

  @override
  String get rNoLongerManages => 'Ce téléphone ne gère plus ce téléphone-là.';

  @override
  String get rSharedNoAnswer => 'Les règles partagées de Paladin n\'ont pas répondu. Rien n\'a changé.';

  @override
  String get rStoppedSyncing => 'Cet appareil ne se synchronise plus. Ses règles restent telles quelles.';

  @override
  String get rNoteNeedsText => 'Une note a besoin d\'un peu de texte.';

  @override
  String get rNoteTooLong => 'Une note contient 4000 caractères au plus.';

  @override
  String get rKeystore => 'Le coffre de clés du téléphone n\'a pas répondu, rien n\'a été verrouillé. Réessaie dans un instant.';

  @override
  String get rLockCheck => 'Le verrouillage n\'a pas pu être vérifié, rien n\'a été verrouillé. Réessaie.';

  @override
  String rNoteLocked(String time) {
    return 'Verrouillée. La lire attend $time à partir de ta demande.';
  }

  @override
  String get rNoteOpenNow => 'Elle est ouverte.';

  @override
  String get rNoteAsked => 'Demandé. Elle s\'ouvre à la fin de l\'attente. Tu peux l\'annuler dans En attente.';

  @override
  String get rNoteIsLocked => 'La note est verrouillée.';

  @override
  String get rNoteKeyGone =>
      'Cette note n\'est plus lisible sur ce téléphone : la clé qui l\'a verrouillée a disparu. Utilise ta copie papier, puis supprime cette note.';

  @override
  String get rRenamed => 'Renommé.';

  @override
  String get rNotPairedAnyMore => 'Ce téléphone n\'est plus associé à celui-ci.';

  @override
  String get rDidntWork => 'Ça n\'a pas marché. Rien n\'a changé.';

  @override
  String get rUnmanaged => 'Ce téléphone ne le gère plus. Ses règles restent telles quelles.';

  @override
  String get rAlreadyDone => 'Déjà fait.';

  @override
  String get rWentWrong => 'Un problème est survenu.';

  @override
  String rBlockedAgain(String name) {
    return '$name est de nouveau bloquée.';
  }

  @override
  String rBlocked(String name) {
    return 'Bloqué : $name.';
  }

  @override
  String rListed(String name) {
    return '$name est dans tes apps autorisées.';
  }

  @override
  String rUnlisted(String name) {
    return '$name n\'est plus dans tes apps autorisées.';
  }

  @override
  String rDnsNow(String host) {
    return 'Le filtre DNS est maintenant $host.';
  }

  @override
  String get rDnsNoFilter =>
      'Ce DNS ne bloque pas les sites pour adultes, il ne peut donc pas servir de filtre de contenu adulte. Choisis-en un dans la liste, ou un autre DNS qui les bloque.';

  @override
  String get rDnsUnreachable => 'Paladin n\'a pas pu joindre ce DNS pour le vérifier. Vérifie le nom et la connexion, puis réessaie.';

  @override
  String rBrowserSet(String name) {
    return '$name ouvre les liens maintenant.';
  }

  @override
  String get rNotDns => 'Ce n\'est pas une adresse DNS. Ça ressemble à dns.example.com.';

  @override
  String rDnsNotYet(String host) {
    return 'Le DNS privé n\'est pas encore sur $host, donc les sites pour adultes ne sont pas filtrés. Paladin continue d\'essayer ; si ça dure, vérifie l\'adresse dans Règles.';
  }

  @override
  String rStdDnsUnset(String host) {
    return 'Le DNS privé n\'est pas réglé sur $host, donc les sites pour adultes ne sont pas filtrés. Règle-le dans les paramètres d\'Android.';
  }

  @override
  String get rGuardOff =>
      'La garde de Paladin est coupée dans les paramètres d\'accessibilité d\'Android, donc Paladin peut être désactivé depuis les Paramètres.';

  @override
  String get rAlreadySetUp => 'Paladin est déjà configuré.';

  @override
  String get rOnlySelf => 'Seul un téléphone configuré pour toi peut faire ça.';

  @override
  String get rPinChanged => 'Le code parental a été changé.';
}
