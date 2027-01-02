// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get tray_photo => 'Zdjęcie';

  @override
  String get photo_settingsTitle => 'Zdjęcia';

  @override
  String photo_enableHint(String size) {
    return 'Wysyłaj i oglądaj zdjęcia przez radio. Wymaga modelu do zdjęć ($size) na tym telefonie.';
  }

  @override
  String photo_sendTitle(String channel) {
    return 'Zdjęcie do $channel';
  }

  @override
  String get photo_squareIntro =>
      'Wybierz zdjęcie, a potem kwadrat do wysłania.';

  @override
  String get photo_takePhoto => 'Zrób zdjęcie';

  @override
  String get photo_choosePhoto => 'Wybierz zdjęcie';

  @override
  String get photo_chooseAnother => 'Wybierz inne zdjęcie';

  @override
  String get photo_cropHint =>
      'Przesuwaj i przybliżaj, aż to, co ważne, wypełni kwadrat.';

  @override
  String get photo_preview => 'Podgląd';

  @override
  String get photo_changeCrop => 'Zmień kadr';

  @override
  String get photo_checkingAndCoding => 'Sprawdzanie i kodowanie zdjęcia…';

  @override
  String get photo_modelMissing =>
      'Na tym urządzeniu nie ma modelu do zdjęć. Aby go pobrać, włącz „Zdjęcia” w Ustawieniach aplikacji, w sekcji Wiadomości.';

  @override
  String get photo_previewNoMemory =>
      'Za mało pamięci, żeby pokazać tu, co zobaczą inni. Nadal możesz je wysłać.';

  @override
  String get photo_rebuildingPreview =>
      'Rekonstruowanie tego, co zobaczą inni… około 20 sekund';

  @override
  String photo_prepareFailed(String error) {
    return 'Nie udało się przygotować zdjęcia: $error';
  }

  @override
  String get photo_flaggedNotSent =>
      'Tego zdjęcia nie można wysłać: kontrola bezpieczeństwa je oznaczyła.';

  @override
  String get photo_tagTitle => 'Etykieta (opcjonalnie)';

  @override
  String get photo_blurFaces => 'Rozmyj twarze';

  @override
  String photo_facesBlurred(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rozmyto $count twarzy',
      many: 'Rozmyto $count twarzy',
      few: 'Rozmyto $count twarze',
      one: 'Rozmyto 1 twarz',
    );
    return '$_temp0';
  }

  @override
  String photo_facesDarkened(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Zakryto na szaro $count twarzy: po rozmyciu zdjęcie nie przeszło kontroli bezpieczeństwa',
      many:
          'Zakryto na szaro $count twarzy: po rozmyciu zdjęcie nie przeszło kontroli bezpieczeństwa',
      few:
          'Zakryto na szaro $count twarze: po rozmyciu zdjęcie nie przeszło kontroli bezpieczeństwa',
      one: 'Zakryto na szaro 1 twarz: po rozmyciu zdjęcie nie przeszło kontroli bezpieczeństwa',
    );
    return '$_temp0';
  }

  @override
  String get photo_includePosition => 'Dołącz lokalizację';

  @override
  String get photo_noPosition => 'Twoje radio nie ma lokalizacji';

  @override
  String get photo_distance10km => '10 km';

  @override
  String get photo_distance600m => '600 m';

  @override
  String get photo_distance40m => '40 m';

  @override
  String get photo_distance2m => '2 m';

  @override
  String photo_positionAt(String position, String distance) {
    return '$position, z dokładnością do ok. $distance';
  }

  @override
  String get photo_zeroHop => 'Zero-hop';

  @override
  String get photo_subjectOnly => 'Tylko obiekt';

  @override
  String get photo_autoCrop => 'Autokadrowanie';

  @override
  String get photo_tapWhatMatters =>
      'Stuknij to, co ważne. Stuknij kolejne rzeczy, aby je dodać.';

  @override
  String get photo_outlining => 'Obrysowywanie…';

  @override
  String get photo_clearTaps => 'Wyczyść';

  @override
  String get photo_nothingThere =>
      'Nie ma tu czego obrysować. Stuknij środek obiektu.';

  @override
  String get photo_zeroHopNearbyOnly =>
      'Ten kanał ma ustawienie „Tylko w pobliżu”';

  @override
  String get photo_repairPacket => 'Pakiet naprawczy';

  @override
  String photo_sendFigures(int packets, String sendTime) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '$packets pakietu',
      many: '$packets pakietów',
      few: '$packets pakiety',
      one: '1 pakiet',
    );
    return '$_temp0 · wysyłanie ok. $sendTime';
  }

  @override
  String photo_seconds(String seconds) {
    return '$seconds s';
  }

  @override
  String photo_blockedWaitRepeaters(int packets, int gap, int minutes) {
    return 'Na częstotliwościach MeshCore radio wysyła jedno zdjęcie przez przekaźniki co $gap minut. Kolejne przez przekaźniki możesz wysłać za $minutes min albo jedno w trybie zero-hop już teraz.';
  }

  @override
  String get photo_send => 'Wyślij';

  @override
  String get photo_sending => 'Wysyłanie…';

  @override
  String photo_sendingPacket(int sent, int total) {
    return 'Pakiet $sent z $total';
  }

  @override
  String photo_sendingRepairPacket(int sent, int total) {
    return 'Pakiet $sent z $total (naprawczy)';
  }

  @override
  String photo_sendingPacketAgain(int sent, int total) {
    return 'Pakiet $sent z $total ponownie';
  }

  @override
  String photo_askingObservers(int sent, int total) {
    return 'Pakiet $sent z $total: zapytanie do obserwatorów';
  }

  @override
  String photo_waitingForHearer(int sent, int total) {
    return 'Pakiet $sent z $total: oczekiwanie na przekaźnik, który słyszy to radio';
  }

  @override
  String photo_waitTitle(int minutes) {
    return 'Następne zdjęcie przez przekaźniki za $minutes min';
  }

  @override
  String photo_waitBody(int packets, int gap) {
    return 'Na częstotliwościach MeshCore zdjęcia dzielą eter ze wszystkimi: po zdjęciu z $packets pakietów wysłanym przez przekaźniki następne czeka $gap minut. Zdjęcie zero-hop dociera tylko do radiów w pobliżu i może pójść od razu.';
  }

  @override
  String get photo_zeroHopWaiting =>
      'Zdjęcia przez przekaźniki czekają po Twoim ostatnim';

  @override
  String photo_getPhotosHint(String size) {
    return 'Aby je zobaczyć, ten telefon potrzebuje modelu do zdjęć: $size.';
  }

  @override
  String get photo_photosOffHint => 'Zdjęcia są wyłączone na tym telefonie.';

  @override
  String get photo_getPhotos => 'Włącz zdjęcia';

  @override
  String get photo_noPhotos => 'No photos';

  @override
  String get photo_noPhotosDone =>
      'Photos from others are hidden. Change it in App settings, Messaging.';

  @override
  String get photo_hideOthers => 'Hide photos from others';

  @override
  String get photo_hideOthersHint =>
      'Chats show nothing when someone sends a photo.';

  @override
  String get photo_getPhotosTitle => 'Włączyć zdjęcia?';

  @override
  String photo_getPhotosBody(String size) {
    return 'MeshTrax pobierze model do zdjęć, $size, aby móc pokazywać odebrane zdjęcia. Nie zamykaj MeshTrax, dopóki pobieranie się nie zakończy; postęp widać też w Ustawieniach aplikacji, w sekcji Wiadomości, Zdjęcia.';
  }

  @override
  String get photo_getPhotosWifi => 'Pobieranie czeka na Wi‑Fi.';

  @override
  String photo_receivingFacts(String id, int got, int total) {
    return '$id · $got z $total pakietów';
  }

  @override
  String photo_receivingLost(int lost) {
    String _temp0 = intl.Intl.pluralLogic(
      lost,
      locale: localeName,
      other: '$lost utraconych',
      many: '$lost utraconych',
      few: '$lost utracone',
      one: '$lost utracony',
    );
    return '$_temp0';
  }

  @override
  String get photo_askForRest => 'Poproś o resztę';

  @override
  String photo_askIn(String time) {
    return 'Poproś za $time';
  }

  @override
  String photo_askedFor(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Poproszono o $count pakietu',
      many: 'Poproszono o $count pakietów',
      few: 'Poproszono o $count pakiety',
      one: 'Poproszono o 1 pakiet',
    );
    return '$_temp0';
  }

  @override
  String get photo_asking => 'Wysyłanie prośby…';

  @override
  String get photo_othersAsked => 'Ktoś już poprosił; oczekiwanie';

  @override
  String get photo_askFailed => 'Nie udało się poprosić o resztę';

  @override
  String get photo_waitingToSend => 'Czeka na wysłanie';

  @override
  String photo_passedOnSome(int heard, int total) {
    return 'Wysłano · przekaźniki przekazały dalej $heard z $total pakietów';
  }

  @override
  String get photo_stopSending => 'Zatrzymaj wysyłanie';

  @override
  String get photo_sendStopped => 'Zatrzymano';

  @override
  String photo_notSent(String error) {
    return 'Nie wysłano: $error';
  }

  @override
  String get photo_errorNotConnected => 'brak połączenia z radiem';

  @override
  String get photo_errorNoAnswer => 'radio nie odpowiedziało';

  @override
  String get photo_errorUnheard => 'żaden przekaźnik nie usłyszał tego radia';

  @override
  String photo_errorRefused(int code) {
    return 'radio odrzuciło pakiet (błąd $code)';
  }

  @override
  String get photo_confirmTitle => 'Wyślij zdjęcie';

  @override
  String photo_openChannelTitle(String channel) {
    return 'Zdjęcia na kanale $channel';
  }

  @override
  String get photo_openChannelNotEveryone =>
      'Większość osób tutaj go nie zobaczy: zdjęcia pokazuje tylko MeshTrax.';

  @override
  String photo_openChannelAirtime(String airtime, int messages) {
    return 'To zdjęcie zajmuje $airtime w eterze, co odpowiada $messages wiadomościom tekstowym.';
  }

  @override
  String get photo_openChannelRepeaters =>
      'Każdy przekaźnik, który przekazuje je dalej, wysyła je całe jeszcze raz, na częstotliwości wspólnej dla wszystkich wokół Ciebie.';

  @override
  String get photo_openChannelBetter =>
      'Lepiej: zero-hop, gdy odbiorcy są blisko, albo prywatny kanał z osobami, które chcą zdjęć. Kadruj ciasno: prostszy obraz to mniej pakietów.';

  @override
  String get photo_dontShowAgain => 'Nie pokazuj ponownie';

  @override
  String photo_confirmAirtime(int packets, String airtime, int messages) {
    return 'Pakiety: $packets, czas w eterze: $airtime, co odpowiada $messages wiadomościom tekstowym.';
  }

  @override
  String photo_confirmOpenChannel(String channel) {
    return 'Każdy na kanale $channel, kto używa MeshTrax, może je zobaczyć. Inne aplikacje nie pokazują zdjęć.';
  }

  @override
  String get photo_confirmFlood =>
      'Każdy przekaźnik, który je usłyszy, wyśle je ponownie.';

  @override
  String get photo_confirmZeroHop =>
      'Zero-hop: dostaną je tylko radia w bezpośrednim zasięgu.';

  @override
  String get photo_label => 'Zrekonstruowane przez AI';

  @override
  String get photo_tapToView => 'Stuknij, aby zobaczyć';

  @override
  String get photo_enhance => 'Powiększ 4×';

  @override
  String get photo_enhancing => 'Powiększanie…';

  @override
  String get photo_save => 'Zapisz';

  @override
  String get photo_saved => 'Zapisano w galerii';

  @override
  String get photo_saveFailed => 'Nie udało się zapisać zdjęcia.';

  @override
  String get photo_details => 'O tym zdjęciu';

  @override
  String photo_caption(int bytes) {
    return 'Zrekonstruowane przez model AI z $bytes bajtów. Drobne szczegóły są wygenerowane, a nie przesłane: znaki i napisy nie dotrą. To nie jest zapis tego, co tam było.';
  }

  @override
  String get photo_enlargedNote =>
      'Powiększone 4× na tym telefonie: drobne szczegóły mogą być zmyślone.';

  @override
  String get photo_enlargeNoMemory =>
      'Za mało wolnej pamięci, by teraz je powiększyć. Zamknij inne aplikacje i spróbuj ponownie.';

  @override
  String get photo_enlargeFlagged =>
      'Powiększony obraz nie przeszedł kontroli bezpieczeństwa, więc nie jest wyświetlany.';

  @override
  String get photo_enlargeFailed => 'Nie udało się powiększyć zdjęcia.';

  @override
  String get photo_enlargeAutomatically => 'Automatycznie powiększaj zdjęcia';

  @override
  String get photo_enlargeAutomaticallyHint =>
      'Wyłączone: stuknij zdjęcie na pełnym ekranie, aby powiększyć je 4×. Włączone: powiększa się przy otwarciu.';

  @override
  String get photo_liftWaits => 'Awaryjnie: bez czekania między zdjęciami';

  @override
  String get photo_liftWaitsHint =>
      'Przez godzinę Twoje zdjęcia idą przez przekaźniki bez czekania po Twoim ostatnim. Potem znów trzeba czekać.';

  @override
  String photo_liftWaitsLeft(int minutes) {
    return 'Włączone: jeszcze $minutes min, potem znów trzeba czekać';
  }

  @override
  String get photo_liftWaitsTitle => 'Znieść czekanie między zdjęciami?';

  @override
  String get photo_liftWaitsBody =>
      'Na częstotliwościach MeshCore zdjęcia dzielą eter ze wszystkimi, a czekanie między nimi zostawia miejsce na wiadomości. Znieś je tylko w sytuacji awaryjnej: przez najbliższą godzinę Twoje zdjęcia idą przez przekaźniki bez czekania. Potem znów trzeba czekać.';

  @override
  String get photo_liftWaitsOn => 'Włącz';

  @override
  String get photo_rebuilding => 'Rekonstruowanie… około 20 s';

  @override
  String get photo_hiddenFlagged =>
      'Obraz ukryty: oznaczony jako nieodpowiedni';

  @override
  String get photo_hiddenReported => 'Zdjęcie ukryte: zgłoszone przez Ciebie';

  @override
  String get photo_noMemory =>
      'Za mało pamięci, żeby teraz zrekonstruować to zdjęcie. Zamknij inne aplikacje lub uruchom ponownie MeshTrax, a potem spróbuj jeszcze raz.';

  @override
  String get photo_rebuildFailed =>
      'Nie udało się zrekonstruować tego zdjęcia.';

  @override
  String get photo_report => 'Zgłoś';

  @override
  String photo_block(String name) {
    return 'Zablokuj $name';
  }

  @override
  String photo_blockedSender(String name) {
    return 'Zablokowano: $name';
  }

  @override
  String get photo_reportTitle => 'Zgłoś to zdjęcie';

  @override
  String get photo_reportBody =>
      'Zdjęcie zostanie od razu i na stałe ukryte na tym telefonie, a aplikacja wyśle zgłoszenie do twórcy MeshTrax, teraz albo gdy pojawi się internet. Nic więcej z Twojego telefonu nie jest wysyłane.';

  @override
  String get photo_reportInclude => 'Dołącz zdjęcie';

  @override
  String get photo_reportIncludeHint =>
      'Jego kod, kilkaset bajtów, z którego można je zrekonstruować. Nie sam obraz.';

  @override
  String get photo_reportReason => 'Co jest nie tak? (opcjonalnie)';

  @override
  String get photo_reportedSent =>
      'Zdjęcie ukryte, zgłoszenie wysłane. Dziękujemy.';

  @override
  String get photo_reportedQueued =>
      'Zdjęcie ukryte. Zgłoszenie zostanie wysłane, gdy pojawi się internet.';

  @override
  String photo_reportPending(String name) {
    return 'Zgłoszenie zdjęcia: $name';
  }

  @override
  String get photo_reportPendingHint => 'Czeka na internet, by je wysłać';

  @override
  String get photo_reportStillWaiting =>
      'Nadal brak internetu. Zostanie wysłane później.';

  @override
  String get photo_autoRebuild => 'Automatycznie rekonstruuj odebrane zdjęcia';

  @override
  String get photo_autoRebuildHint =>
      'Wyłączone: stuknij zdjęcie, aby je zrekonstruować. Włączone: każde zdjęcie jest rekonstruowane zaraz po odebraniu, gdy aplikacja MeshTrax jest otwarta, a telefon ma dość pamięci.';

  @override
  String get photo_modelTitle => 'Model do zdjęć';

  @override
  String photo_modelProgress(String done, String total) {
    return '$done z $total';
  }

  @override
  String get photo_modelChecking => 'Sprawdzanie pobranych plików…';

  @override
  String get photo_modelRetrying => 'Ponawianie…';

  @override
  String get photo_modelPaused => 'Wstrzymane';

  @override
  String get photo_modelWaitingWifi => 'Oczekiwanie: pobieranie czeka na Wi‑Fi';

  @override
  String get photo_modelWaiting => 'Oczekiwanie…';

  @override
  String photo_modelInstalled(String size) {
    return 'Na tym urządzeniu ($size)';
  }

  @override
  String photo_modelFailed(String error) {
    return 'Pobieranie nie powiodło się: $error';
  }

  @override
  String get photo_modelNoReason => 'nie podano przyczyny';

  @override
  String photo_modelNeeded(String size) {
    return 'Potrzebny do wysyłania i rekonstruowania zdjęć: $size';
  }

  @override
  String get photo_keepOpen =>
      'Nie zamykaj MeshTrax, dopóki pobieranie się nie zakończy. Postęp widać też w Mapach offline.';

  @override
  String photo_licencesLink(String poweredBy) {
    return '$poweredBy · Licencje';
  }

  @override
  String get photo_cancelDownload => 'Anuluj pobieranie';

  @override
  String get photo_downloadModel => 'Pobierz model do zdjęć';

  @override
  String get photo_tryAgain => 'Spróbuj ponownie';

  @override
  String get photo_deleteModel => 'Usuń model do zdjęć';

  @override
  String get photo_downloadLicences => 'Pobierz teksty licencji';

  @override
  String get photo_deleteModelTitle => 'Usunąć model do zdjęć?';

  @override
  String photo_deleteModelBody(String size) {
    return 'Do czasu ponownego pobrania ($size) nie będzie można wysyłać ani rekonstruować zdjęć.';
  }

  @override
  String get photo_keep => 'Zachowaj';

  @override
  String photo_downloadName(int index, int count) {
    return 'Model do zdjęć ($index z $count)';
  }

  @override
  String photo_downloadLicenceName(int index, int count) {
    return 'Licencja modelu do zdjęć ($index z $count)';
  }

  @override
  String get photo_licencesTitle => 'Licencje modelu do zdjęć';

  @override
  String get photo_licencesIntro =>
      'Model, który rekonstruuje zdjęcia, jest zbudowany na SD-Turbo od Stability AI, z kodekiem obrazu AEIC i dekoderem z AdcSR; kontrola bezpieczeństwa używa klasyfikatora obrazów zbudowanego na SwiftFormer. Oto nota prawna i licencje, które są do nich dołączone.';

  @override
  String get photo_licencesMissing =>
      'Teksty licencji pobierają się razem z modelem do zdjęć.';

  @override
  String photo_message(String id) {
    return '📷 Zdjęcie $id';
  }

  @override
  String photo_messageWithTag(String id, String tag) {
    return '📷 Zdjęcie $id · $tag';
  }

  @override
  String photo_incomplete(String id, int got, int total) {
    return '📷 Zdjęcie $id niekompletne: $got z $total pakietów';
  }

  @override
  String get photo_incompleteTitle => 'Niekompletne zdjęcie';

  @override
  String photo_unreadable(String id) {
    return '📷 Nie udało się odczytać zdjęcia $id';
  }

  @override
  String photo_needsNewer(String id) {
    return '📷 Zdjęcie $id wymaga nowszej wersji MeshTrax';
  }

  @override
  String photo_unknownSender(String id) {
    return 'Węzeł $id';
  }

  @override
  String get photo_chatPhoto => '📷 Zdjęcie';

  @override
  String get photo_cameraDenied =>
      'MeshTrax nie może używać aparatu. Możesz na to zezwolić w ustawieniach telefonu.';

  @override
  String photo_pickFailed(String error) {
    return 'Brak zdjęcia: $error';
  }

  @override
  String get appTitle => 'MeshTrax';

  @override
  String get nav_chats => 'Czaty';

  @override
  String get chats_title => 'Czaty';

  @override
  String get newChat_title => 'Wybierz kontakt';

  @override
  String newChat_contactCount(int count) {
    return 'Kontakty: $count';
  }

  @override
  String get newChat_myContacts => 'Moje kontakty';

  @override
  String get newChat_discovered => 'Odkryte';

  @override
  String get repeaters_title => 'Zarządzaj przekaźnikami';

  @override
  String repeaters_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count przekaźnika',
      many: '$count przekaźników',
      few: '$count przekaźniki',
      one: '1 przekaźnik',
    );
    return '$_temp0';
  }

  @override
  String repeaters_countOf(int shown, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count przekaźnika',
      many: '$count przekaźników',
      few: '$count przekaźników',
      one: '1 przekaźnika',
    );
    return '$shown z $_temp0';
  }

  @override
  String get repeaters_deleteTitle => 'Usuń przekaźniki';

  @override
  String get repeaters_olderThan => 'Starsze niż';

  @override
  String get repeaters_anyAge => 'Dowolny wiek';

  @override
  String repeaters_age(int hours, int days) {
    return '$hours godz. ($days dni)';
  }

  @override
  String get repeaters_favoritesKept => 'Ulubione zostaną zachowane.';

  @override
  String repeaters_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Usunięto $count przekaźnika',
      many: 'Usunięto $count przekaźników',
      few: 'Usunięto $count przekaźniki',
      one: 'Usunięto 1 przekaźnik',
    );
    return '$_temp0';
  }

  @override
  String get nav_contacts => 'Kontakty';

  @override
  String get nav_channels => 'Kanały';

  @override
  String get nav_map => 'Mapa';

  @override
  String get common_cancel => 'Anuluj';

  @override
  String get common_syncing_device_info => 'Odczyt informacji o urządzeniu...';

  @override
  String get common_syncing_contacts => 'Odczyt kontaktów...';

  @override
  String get common_syncing_channels => 'Odczyt kanałów...';

  @override
  String get common_syncing_messages => 'Odczyt wiadomości...';

  @override
  String get common_ok => 'OK';

  @override
  String get common_experimental => 'EKSPERYMENTALNE';

  @override
  String get common_connect => 'Połącz';

  @override
  String get common_unknownDevice => 'Nieznane urządzenie';

  @override
  String get common_save => 'Zapisz';

  @override
  String get common_delete => 'Usuń';

  @override
  String get common_deleteAll => 'Usuń wszystko';

  @override
  String get common_close => 'Zamknij';

  @override
  String get common_edit => 'Edytuj';

  @override
  String get common_add => 'Dodaj';

  @override
  String get common_settings => 'Ustawienia';

  @override
  String get common_disconnect => 'Odłącz';

  @override
  String get common_connected => 'Połączono';

  @override
  String get common_disconnected => 'Odłączony';

  @override
  String get common_connectionLost =>
      'Utracono połączenie. Ponowne łączenie...';

  @override
  String get common_reconnecting => 'Ponowne łączenie...';

  @override
  String get common_create => 'Utwórz';

  @override
  String get common_continue => 'Kontynuuj';

  @override
  String get common_share => 'Udostępnij';

  @override
  String get common_copy => 'Kopiuj';

  @override
  String get common_retry => 'Ponów';

  @override
  String get common_hide => 'Ukryj';

  @override
  String get common_remove => 'Usuń';

  @override
  String get common_enable => 'Włącz';

  @override
  String get common_disable => 'Wyłącz';

  @override
  String get common_reboot => 'Uruchom ponownie';

  @override
  String get common_loading => 'Ładowanie...';

  @override
  String get common_notAvailable => '—';

  @override
  String common_voltageValue(String volts) {
    return '$volts V';
  }

  @override
  String common_percentValue(int percent) {
    return '$percent%';
  }

  @override
  String get scanner_title => 'MeshTrax';

  @override
  String get connectionChoiceUsbLabel => 'USB';

  @override
  String get connectionChoiceBluetoothLabel => 'Bluetooth';

  @override
  String get connectionChoiceTcpLabel => 'TCP';

  @override
  String get tcpScreenTitle => 'Połącz się za pomocą protokołu TCP';

  @override
  String get tcpHostLabel => 'Adres IP';

  @override
  String get tcpHostHint => '192.168.40.10';

  @override
  String get tcpPortLabel => 'Port';

  @override
  String get tcpPortHint => '5000';

  @override
  String get tcpStatus_notConnected => 'Wprowadź adres URL i połącz';

  @override
  String tcpStatus_connectingTo(String endpoint) {
    return 'Połączenie z $endpoint...';
  }

  @override
  String get tcpErrorHostRequired => 'Wymagana jest adresa IP.';

  @override
  String get tcpErrorPortInvalid =>
      'Numer portu musi mieścić się w zakresie od 1 do 65535.';

  @override
  String get tcpErrorUnsupported =>
      'Transport TCP nie jest obsługiwany na tej platformie.';

  @override
  String get tcpErrorTimedOut =>
      'Połączenie TCP zakończyło się bez powodzenia.';

  @override
  String tcpConnectionFailed(String error) {
    return 'Błąd połączenia TCP: $error';
  }

  @override
  String get usbScreenTitle => 'Połącz przez USB';

  @override
  String get usbScreenSubtitle =>
      'Wybierz wykryte urządzenie szeregowe i połącz się bezpośrednio ze swoim węzłem MeshCore.';

  @override
  String get usbScreenStatus => 'Wybierz urządzenie USB';

  @override
  String get usbScreenNote =>
      'Port szeregowy USB jest aktywny na urządzeniach z systemem Android i platformach stacjonarnych, które go obsługują.';

  @override
  String get usbScreenEmptyState =>
      'Nie znaleziono żadnych urządzeń USB. Podłącz jedno i zaktualizuj.';

  @override
  String get usbErrorPermissionDenied =>
      'Zostało odrzucone żądanie dostępu przez USB.';

  @override
  String get usbErrorDeviceMissing =>
      'Wybór urządzenia USB już nie jest dostępny.';

  @override
  String get usbErrorInvalidPort => 'Wybierz prawidłowe urządzenie USB.';

  @override
  String get usbErrorBusy =>
      'Kolejne żądanie połączenia przez USB jest już w trakcie realizacji.';

  @override
  String get usbErrorNotConnected => 'Brak podłączonego urządzenia USB.';

  @override
  String get usbErrorOpenFailed =>
      'Nie udało się otworzyć wybranego urządzenia USB.';

  @override
  String get usbErrorConnectFailed =>
      'Nie udało się połączyć z wybranym urządzeniem USB.';

  @override
  String get usbErrorUnsupported =>
      'Port szeregowy USB nie jest obsługiwany na tym urządzeniu.';

  @override
  String get usbErrorNativeLibraryMissing =>
      'W tej wersji brakuje biblioteki portu szeregowego USB, więc nie można otworzyć urządzeń USB. Zainstaluj MeshTrax ponownie lub zgłoś tę wersję jako uszkodzoną.';

  @override
  String get usbErrorBrowserUnsupported =>
      'Ta przeglądarka nie obsługuje Web Serial. Użyj Chrome lub Edge przez HTTPS (lub localhost).';

  @override
  String get usbErrorAlreadyActive => 'Połączenie USB jest już aktywne.';

  @override
  String get usbErrorNoDeviceSelected =>
      'Nie został wybrany żaden urządzenie USB.';

  @override
  String get usbErrorPortClosed => 'Połączenie USB nie jest aktywne.';

  @override
  String get usbErrorConnectTimedOut =>
      'Połączenie nie zostało nawiązane. Upewnij się, że urządzenie posiada oprogramowanie \"USB Companion\".';

  @override
  String get usbFallbackDeviceName => 'Urządzenie szeregowe USB';

  @override
  String get usbStatus_notConnected => 'Wybierz urządzenie USB';

  @override
  String get usbStatus_connecting => 'Połączenie z urządzeniem USB...';

  @override
  String get usbStatus_searching => 'Wyszukiwanie urządzeń USB...';

  @override
  String usbConnectionFailed(String error) {
    return 'Błąd połączenia USB: $error';
  }

  @override
  String get scanner_scanning => 'Skanowanie urządzeń...';

  @override
  String get scanner_connecting => 'Łączenie...';

  @override
  String get scanner_disconnecting => 'Odłączanie...';

  @override
  String get scanner_notConnected => 'Nie połączono';

  @override
  String scanner_connectedTo(String deviceName) {
    return 'Połączono z $deviceName';
  }

  @override
  String get scanner_showAllDevices => 'Pokaż wszystkie urządzenia Bluetooth';

  @override
  String get scanner_showMeshCoreOnly => 'Pokaż tylko radia MeshCore';

  @override
  String get scanner_radioNotResponding =>
      'Radio nie odpowiada. Może wymagać sparowania: otwórz ustawienia Bluetooth, dodaj radio i wpisz jego PIN, a potem spróbuj ponownie.';

  @override
  String get scanner_pairingFailed =>
      'Parowanie Bluetooth zostało anulowane lub się nie powiodło. Upewnij się, że nic innego (np. Twój telefon) nie jest połączone z radiem, a potem spróbuj ponownie i wpisz jego PIN.';

  @override
  String scanner_connectionFailed(String error) {
    return 'Połączenie nieudane: $error';
  }

  @override
  String get scanner_stop => 'Zatrzymaj';

  @override
  String get scanner_scan => 'Przeskanuj';

  @override
  String get scanner_scanFromImage => 'Skanuj z obrazu';

  @override
  String get scanner_noQrFoundInImage =>
      'Nie znaleziono prawidłowego kodu QR na obrazie';

  @override
  String get scanner_bluetoothOff => 'Bluetooth jest wyłączony';

  @override
  String get scanner_bluetoothOffMessage =>
      'Prosimy włączyć Bluetooth, aby przeskanować urządzenia.';

  @override
  String get scanner_chromeRequired => 'Wymagana przeglądarka Chrome';

  @override
  String get scanner_chromeRequiredMessage =>
      'Ta aplikacja internetowa wymaga przeglądarki Google Chrome lub opartej na Chromium do obsługi Bluetooth.';

  @override
  String get scanner_enableBluetooth => 'Włącz Bluetooth';

  @override
  String get device_quickSwitch => 'Szybka zmiana';

  @override
  String get device_meshcore => 'MeshCore';

  @override
  String get healthCheck_title => 'Kontrola stanu';

  @override
  String get healthCheck_subtitle => 'Sprawdź ustawienia aplikacji i radia';

  @override
  String get healthCheck_running => 'Sprawdzanie ustawień…';

  @override
  String get healthCheck_waitingForSync =>
      'Radio nadal się synchronizuje. Kontrola rozpocznie się po jej zakończeniu.';

  @override
  String get healthCheck_noRadio =>
      'Nie połączono radia, więc jego ustawienia nie zostały sprawdzone.';

  @override
  String get healthCheck_partial =>
      'Nie udało się odczytać niektórych ustawień radia, więc te wyniki mogą być nieaktualne. Sprawdź ponownie za chwilę.';

  @override
  String get healthCheck_allClear => 'Wszystko wygląda dobrze.';

  @override
  String get healthCheck_problems => 'Problemy';

  @override
  String get healthCheck_suggestions => 'Sugestie';

  @override
  String get healthCheck_tips => 'Wskazówki';

  @override
  String healthCheck_passed(int count) {
    return 'Zaliczone testy: $count';
  }

  @override
  String get healthCheck_runAgain => 'Sprawdź ponownie';

  @override
  String get healthCheck_fix => 'Napraw';

  @override
  String get healthCheck_fixFailed =>
      'Zmiana nie została zastosowana. Sprawdź połączenie z radiem i spróbuj ponownie.';

  @override
  String get healthCheck_openFailed =>
      'Nie udało się otworzyć tej strony ustawień. Zmień to w ustawieniach urządzenia.';

  @override
  String get healthCheck_hide => 'Nie pokazuj ponownie';

  @override
  String healthCheck_showHidden(int count) {
    return 'Pokaż ukryte wyniki: $count';
  }

  @override
  String healthCheck_fixAll(int count) {
    return 'Napraw wszystko ($count)';
  }

  @override
  String get healthCheck_fixAllConfirm => 'Wprowadzić te zmiany?';

  @override
  String get healthCheck_promptTitle => 'Uruchomić kontrolę stanu?';

  @override
  String get healthCheck_promptBody =>
      'Zobacz, co może działać lepiej w ustawieniach aplikacji i radia, w tym jak otrzymywać mniej powiadomień.';

  @override
  String get healthCheck_promptBodyDesktop =>
      'Zobacz, co może działać lepiej w ustawieniach aplikacji i radia.';

  @override
  String get healthCheck_promptRun => 'Uruchom kontrolę';

  @override
  String get healthCheck_promptLater => 'Nie teraz';

  @override
  String get settings_title => 'Ustawienia';

  @override
  String get trax_title => 'TRAX';

  @override
  String get trax_isOn => 'Tryb TRAX jest włączony';

  @override
  String get trax_isOff => 'Tryb TRAX jest wyłączony';

  @override
  String get trax_intro =>
      'Przełącza radio na częstotliwość grupy. Zwykła sieć mesh cię nie słyszy, dopóki nie wyjdziesz.';

  @override
  String get trax_now => 'Teraz';

  @override
  String get trax_inTrax => 'W trybie TRAX';

  @override
  String get trax_repeatOn => '„Powtórzenie: Niezależne od sieci” włączone';

  @override
  String get trax_savedNote => '„Opuść TRAX” przywraca twoje ustawienia.';

  @override
  String trax_until(String time) {
    return 'Do $time';
  }

  @override
  String get trax_noEnd => 'Ustaw koniec wyprawy w ustawieniach TRAX.';

  @override
  String get trax_tellsNot => 'Nie informuje grupy.';

  @override
  String get trax_noChannel =>
      'Wybierz kanał wyprawy w ustawieniach TRAX albo wyłącz „Poinformuj grupę”.';

  @override
  String get trax_trailhead =>
      'Przełącz w punkcie startowym, gdy radio ma pozycję GPS.';

  @override
  String get trax_settings => 'Ustawienia TRAX';

  @override
  String get trax_switch => 'Przełącz na TRAX';

  @override
  String trax_heard(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Słyszani na TRAX ($count): $names',
      zero: 'Jeszcze nikogo nie słychać na TRAX',
    );
    return '$_temp0';
  }

  @override
  String get trax_checkAgain => 'Sprawdź ponownie';

  @override
  String get trax_noSaved =>
      'Brak zapisanych ustawień na tym telefonie: „Opuść TRAX” zapyta, do którego ustawienia wrócić.';

  @override
  String get trax_leave => 'Opuść TRAX';

  @override
  String get trax_unsupported =>
      'Oprogramowanie tego radia nie potrafi przekazywać dalej dla innych. Zaktualizuj je, aby używać trybu TRAX.';

  @override
  String get trax_stepTelling => 'Informowanie grupy…';

  @override
  String get trax_stepSwitching => 'Przełączanie…';

  @override
  String get trax_stepChecking => 'Wysyłanie sprawdzenia grupy…';

  @override
  String get trax_stepLeaving => 'Opuszczanie…';

  @override
  String get trax_errorBusy =>
      'Radio jest jeszcze zajęte. Spróbuj ponownie za chwilę.';

  @override
  String get trax_errorRefused =>
      'Radio nie przyjęło ustawień. Nic się nie zmieniło.';

  @override
  String trax_errorNotAllowed(String mhz) {
    return 'To radio nie może przekazywać dalej na $mhz MHz.';
  }

  @override
  String get trax_unconfirmed =>
      'Wiadomość TRAX niepotwierdzona. Poinformuj grupę w inny sposób.';

  @override
  String get trax_preset => 'Ustawienie wstępne';

  @override
  String get trax_presetMesh => 'To z sieci mesh';

  @override
  String get trax_presetLongRange => 'Duży zasięg';

  @override
  String get trax_presetLongRangeHint =>
      'Sięga nieco dalej; wiadomości idą ~3× dłużej.';

  @override
  String get trax_tripChannel => 'Kanał wyprawy';

  @override
  String get trax_tripChannelHint => 'Tylko kanały prywatne';

  @override
  String get trax_none => 'Brak';

  @override
  String get trax_tripEnds => 'Koniec wyprawy';

  @override
  String get trax_notSet => 'Nie ustawiono';

  @override
  String get trax_tellGroup => 'Poinformuj grupę';

  @override
  String get trax_tellGroupHint =>
      'Publikuje na kanale wyprawy; inni dołączają jednym dotknięciem.';

  @override
  String get trax_keepTrack => 'Przechowuj mój ślad';

  @override
  String get trax_keepTrackHint =>
      'Jak daleko wstecz sięga Twoja linia, u Ciebie i u uczestników wyprawy. Starsze fragmenty są usuwane na każdym telefonie.';

  @override
  String trax_keepTrackHours(int hours) {
    return '$hours godz.';
  }

  @override
  String get trax_keepTrackWeek => '1 tydzień';

  @override
  String get trax_icon => 'Twoja ikona';

  @override
  String get trax_iconHint => 'Tak widzą Cię na mapie uczestnicy wyprawy.';

  @override
  String get trax_iconHike => 'Wędrówka';

  @override
  String get trax_iconVehicle => 'Pojazd';

  @override
  String get trax_iconBoat => 'Łódź';

  @override
  String get trax_iconMotorcycle => 'Motocykl';

  @override
  String get trax_iconBicycle => 'Rower';

  @override
  String get trax_iconAircraft => 'Samolot';

  @override
  String get trax_iconCamp => 'Obóz';

  @override
  String trax_followBody(String name, String time) {
    return '$name przełączył(a) się na tryb TRAX do $time. Też przełączyć?';
  }

  @override
  String trax_followDetail(String settings) {
    return 'Przełącza radio na $settings. Zwykła sieć mesh cię nie słyszy, dopóki nie wyjdziesz.';
  }

  @override
  String get trax_switchToo => 'Też przełącz';

  @override
  String get trax_notNow => 'Nie teraz';

  @override
  String trax_leaveBody(String name) {
    return '$name opuszcza tryb TRAX. Też opuścić?';
  }

  @override
  String get trax_leaveToo => 'Też opuść';

  @override
  String get trax_stillOn => 'Nadal w trybie TRAX. Opuścić?';

  @override
  String get trax_pickPreset => 'Wrócić do którego ustawienia?';

  @override
  String get trax_pickPresetHint =>
      'Ten telefon nie ma zapisanych ustawień tego radia: przełączył je inny telefon.';

  @override
  String trax_cardOn(String name) {
    return '$name przełączył(a) się na tryb TRAX';
  }

  @override
  String trax_cardOff(String name) {
    return '$name opuszcza tryb TRAX';
  }

  @override
  String get trax_cardYouOn => 'Przełączono cię na tryb TRAX';

  @override
  String get trax_cardYouOff => 'Opuszczono tryb TRAX';

  @override
  String get trax_youreOn => 'Jesteś na TRAX';

  @override
  String get trax_ended => 'Zakończono';

  @override
  String get trax_notificationText =>
      'Zwykła sieć mesh cię nie słyszy. Otwórz MeshTrax, aby opuścić tryb.';

  @override
  String get trax_endedTitle => 'Twoja wyprawa się zakończyła';

  @override
  String get trax_endedText =>
      'Nadal w trybie TRAX: zwykła sieć mesh cię nie słyszy.';

  @override
  String get trip_members => 'Uczestnicy wyprawy';

  @override
  String get trip_pickChannel =>
      'Wybierz kanał wyprawy: każdy, kto tam pisze, jest uczestnikiem.';

  @override
  String get trip_noPosts => 'Nikt jeszcze nie pisał na kanale wyprawy.';

  @override
  String get trip_notContact => 'Nie jest kontaktem w tym radiu';

  @override
  String get trip_canAsk => 'Może zapytać Twoje radio';

  @override
  String get trip_addMember => 'Dodaj uczestnika';

  @override
  String get trip_askMyRadio => 'Uczestnicy mogą pytać moje radio';

  @override
  String get trip_askMyRadioHint =>
      'Gdzie jest i jego bateria. Włącza GPS. Kończy się, gdy opuścisz TRAX po wyprawie.';

  @override
  String trip_shareOff(String setting) {
    return '„$setting” jest wyłączone: uczestnicy nie mogą pytać.';
  }

  @override
  String get trip_advertsHint =>
      'W trybie TRAX. Każdy w zasięgu może ją odczytać.';

  @override
  String get trip_sosTitle => 'Czy SOS ma dzwonić mimo trybu Nie przeszkadzać?';

  @override
  String trip_onTrax(int on, int total) {
    return '$on z $total na TRAX';
  }

  @override
  String trip_notHeardYet(String name) {
    return '$name: jeszcze nie słychać';
  }

  @override
  String trip_asking(String name) {
    return '$name: pytanie radia…';
  }

  @override
  String trip_noAnswer(String name) {
    return '$name: brak odpowiedzi';
  }

  @override
  String trax_sendingEvery(String minutes) {
    return 'Twoja lokalizacja trafia do wyprawy co $minutes min.';
  }

  @override
  String get trax_meshIsOn => 'TRAX on the mesh';

  @override
  String trip_heardCount(int on, int total) {
    return '$on of $total heard';
  }

  @override
  String get trax_modeOffGrid => 'Off-grid';

  @override
  String get trax_modeOnMesh => 'On the mesh';

  @override
  String get trax_meshNote => 'Your location goes only when someone asks.';

  @override
  String get trax_sendNow => 'Send my location now';

  @override
  String trax_sentAt(String time) {
    return 'Sent $time';
  }

  @override
  String get trax_notSent => 'Not sent. Try again.';

  @override
  String get trax_goOffGrid => 'Go off-grid';

  @override
  String trax_followBodyMesh(String name, String time) {
    return '$name switched to TRAX on the mesh until $time. Switch too?';
  }

  @override
  String get trax_followDetailMesh =>
      'Your radio stays on the mesh. Your location goes only when someone asks.';

  @override
  String get trax_meshNotificationText => 'Your location goes only when asked.';

  @override
  String get trax_noChannelData =>
      'Oprogramowanie tego radia nie może wysłać Twojej lokalizacji do wyprawy. Zaktualizuj je.';

  @override
  String get trax_locationsNoChannel =>
      'Wybierz kanał wyprawy w ustawieniach TRAX, aby udostępniać lokalizacje.';

  @override
  String trax_memberNoLocation(String name) {
    return '$name: jeszcze brak lokalizacji';
  }

  @override
  String trax_updateToSee(String name) {
    return 'Zaktualizuj MeshTrax, aby zobaczyć $name';
  }

  @override
  String get trax_updateToSeeSomeone =>
      'Zaktualizuj MeshTrax, aby zobaczyć kogoś z tej wyprawy';

  @override
  String get trax_mayBeOld => 'może być nieaktualna';

  @override
  String get trax_askTrack => 'Poproś o ślad';

  @override
  String trax_trackAsked(String time) {
    return 'Prośba o ślad: $time';
  }

  @override
  String get trax_group => 'Grupa TRAX';

  @override
  String get trax_tripChannelLocation =>
      'W trybie TRAX Twoja lokalizacja trafia na ten kanał.';

  @override
  String get map_lastHeard => 'Ostatnio słyszane';

  @override
  String get map_fromYou => 'Od Ciebie';

  @override
  String get map_heading => 'Kierunek';

  @override
  String get map_speed => 'Prędkość';

  @override
  String get map_notMoving => 'Bez ruchu';

  @override
  String map_notMovingSince(String time, int minutes) {
    return 'od $time ($minutes min)';
  }

  @override
  String map_stoppedFor(int minutes) {
    return 'Bez ruchu od $minutes min';
  }

  @override
  String get map_elevation => 'Wysokość';

  @override
  String get map_radioBattery => 'Bateria radia';

  @override
  String get settings_deviceInfo => 'Informacje o urządzeniu';

  @override
  String get settings_appSettings => 'Ustawienia aplikacji';

  @override
  String get settings_appSettingsSubtitle =>
      'Powiadomienia, wiadomości i preferencje mapy';

  @override
  String get settings_nodeSettings => 'Ustawienia węzła';

  @override
  String get settings_nodeName => 'Nazwa węzła';

  @override
  String get settings_nodeNameNotSet => 'Nie ustawione';

  @override
  String get settings_nodeNameHint => 'Wprowadź nazwę węzła';

  @override
  String get settings_nodeNameUpdated => 'Nazwa zaktualizowana';

  @override
  String get blePin_title => 'PIN Bluetooth';

  @override
  String get blePin_default => 'Domyślny PIN radia';

  @override
  String get blePin_defaultSubtitle =>
      'Losowy z jego ekranu albo 123456, jeśli nie ma ekranu';

  @override
  String get blePin_fixed => 'Stały PIN';

  @override
  String get blePin_hint => '6 cyfr';

  @override
  String get blePin_noLeadingZero => 'Nie może zaczynać się od 0';

  @override
  String get blePin_rebootNote => 'Radio użyje go po ponownym uruchomieniu.';

  @override
  String get blePin_saved =>
      'PIN zapisany. Radio użyje go po ponownym uruchomieniu.';

  @override
  String get blePin_failed => 'Nie udało się zapisać PIN-u';

  @override
  String get bleName_title => 'Nazwa Bluetooth';

  @override
  String get bleName_label => 'Nazwa';

  @override
  String get bleName_help =>
      'Nazwa, którą to radio pokazuje, gdy szukasz go przez Bluetooth. Zostaw puste, aby zostawić domyślną nazwę radia. Radio użyje jej po ponownym uruchomieniu. Radio z nadaną nazwą pojawia się w wyszukiwaniu tylko przy włączonym przycisku filtra.';

  @override
  String get bleName_badChars =>
      'Nazwa nie może zawierać znaków [ ] \\ : , ? ani *';

  @override
  String get bleName_tooLong => 'Ta nazwa jest za długa';

  @override
  String get bleName_saved =>
      'Nazwa zapisana. Radio użyje jej po ponownym uruchomieniu.';

  @override
  String get bleName_failed => 'Radio nie przyjęło nazwy';

  @override
  String get buzzer_title => 'Brzęczyk';

  @override
  String get buzzer_subtitle =>
      'Radio piszczy przy wiadomości, gdy nie jest połączona z nim żadna aplikacja';

  @override
  String get buzzer_failed => 'Radio nie zmieniło ustawienia brzęczyka';

  @override
  String get settings_radioSettings => 'Ustawienia radia';

  @override
  String get settings_radioSettingsSubtitle =>
      'Częstotliwość, moc, współczynnik rozpraszania';

  @override
  String get settings_traxSettingsSubtitle =>
      'Pozasieciowe ustawienie wstępne, kanał i koniec wyprawy';

  @override
  String get settings_radioSettingsUpdated =>
      'Ustawienia radia zostały zaktualizowane';

  @override
  String get settings_location => 'Lokalizacja';

  @override
  String get settings_locationSubtitle => 'Koordynaty GPS';

  @override
  String get settings_locationUpdated => 'Lokalizacja zaktualizowana';

  @override
  String get settings_locationBothRequired =>
      'Wprowadź zarówno szerokość, jak i długość geograficzną.';

  @override
  String get settings_locationInvalid =>
      'Nieprawidłowa szerokość geograficzna lub długość geograficzna.';

  @override
  String get settings_locationGPSEnable => 'Włącz GPS';

  @override
  String get settings_locationGPSEnableSubtitle =>
      'Włącza automatyczne aktualizowanie pozycji za pomocą GPS.';

  @override
  String get settings_latitude => 'Szerokość';

  @override
  String get settings_longitude => 'Długość';

  @override
  String get settings_contactSettings => 'Ustawienia kontaktów';

  @override
  String get settings_contactSettingsSubtitle =>
      'Ustawienia dotyczące sposobu dodawania kontaktów';

  @override
  String get settings_privacyMode => 'Tryb prywatności';

  @override
  String get settings_privacyModeSubtitle =>
      'Ukryj imię/lokalizację w rozgłoszeniach';

  @override
  String get settings_privacyModeToggle =>
      'Włącz tryb prywatności, aby ukryć swoje imię i lokalizację w rozgłoszeniach.';

  @override
  String get settings_privacyModeEnabled => 'Tryb prywatności włączony';

  @override
  String get settings_privacyModeDisabled => 'Tryb prywatności wyłączony';

  @override
  String get settings_privacy => 'Ustawienia prywatności';

  @override
  String get settings_privacySubtitle =>
      'Kontroluj jakie informacje są udostępniane.';

  @override
  String get settings_privacySettingsDescription =>
      'Wybierz jakie informacje urządzenie udostępni innym.';

  @override
  String get settings_denyAll => 'Odmów wszystkim';

  @override
  String get settings_allowByContact => 'Zezwalaj według flag kontaktowych';

  @override
  String get settings_allowAll => 'Zezwalaj na wszystko';

  @override
  String get settings_telemetryBaseMode => 'Tryb podstawowy telemetrii';

  @override
  String get settings_telemetryLocationMode => 'Tryb położenia telemetrycznego';

  @override
  String get settings_telemetryEnvironmentMode =>
      'Tryb środowiska telemetrycznego';

  @override
  String get settings_advertLocation => 'Lokalizacja reklamowa';

  @override
  String get settings_advertLocationSubtitle =>
      'Uwzględnij lokalizację w ogłoszeniu';

  @override
  String get settings_telemetryModeUpdated =>
      'Tryb telemetryczny zaktualizowany';

  @override
  String get settings_actions => 'Działania';

  @override
  String get settings_sendAdvertisement => 'Wyślij rozgłoszenie';

  @override
  String get settings_sendAdvertisementSubtitle => 'Nadaj obecność teraz';

  @override
  String get settings_advertisementSent => 'Rozgłoszenie wysłane';

  @override
  String get settings_syncTime => 'Synchronizacja czasu';

  @override
  String get settings_syncTimeSubtitle =>
      'Ustaw zegar urządzenia na czas telefonu.';

  @override
  String get settings_timeSynchronized => 'Czas zsynchronizowany';

  @override
  String get settings_refreshContacts => 'Odśwież Kontakty';

  @override
  String get settings_refreshContactsSubtitle =>
      'Odśwież listę kontaktów z urządzenia';

  @override
  String get settings_rebootDevice => 'Zrestartuj Urządzenie';

  @override
  String get settings_rebootDeviceSubtitle => 'Zrestartuj urządzenie MeshCore';

  @override
  String get settings_rebootDeviceConfirm =>
      'Czy na pewno chcesz zrestartować urządzenie? Będziesz odłączony.';

  @override
  String get settings_debug => 'Debug';

  @override
  String get settings_bleDebugLog => 'Dziennik debugowania BLE';

  @override
  String get settings_bleDebugLogSubtitle =>
      'Polecenia BLE, odpowiedzi i surowe dane';

  @override
  String get settings_appDebugLog => 'Dziennik debugowania aplikacji';

  @override
  String get settings_appDebugLogSubtitle => 'Komunikaty debugowania aplikacji';

  @override
  String get settings_exportDatabase => 'Eksportuj bazę wiadomości';

  @override
  String get settings_exportDatabaseSubtitle =>
      'Kopia wszystkich czatów i kontaktów do debugowania. Zachowaj ją prywatnie.';

  @override
  String settings_exportDatabaseSaved(String path) {
    return 'Baza zapisana w: $path';
  }

  @override
  String settings_exportDatabaseFailed(String error) {
    return 'Eksport nie powiódł się: $error';
  }

  @override
  String get settings_about => 'O aplikacji';

  @override
  String get remoteBench_pill => 'Zdalne testowanie';

  @override
  String settings_aboutVersion(String version) {
    return 'MeshTrax v$version';
  }

  @override
  String get settings_aboutLegalese => 'Projekt MeshTrax Source 2026';

  @override
  String get settings_aboutDescription =>
      'Otwartoźródłowy klient Flutter dla urządzeń MeshCore LoRa do sieci mesh.';

  @override
  String get settings_reportBug => 'Zgłoś błąd';

  @override
  String get settings_reportBugSubtitle =>
      'Otwiera zgłoszenie błędu na GitHubie';

  @override
  String get settings_infoName => 'Nazwa';

  @override
  String get settings_infoId => 'ID';

  @override
  String get settings_infoStatus => 'Status';

  @override
  String get settings_infoBattery => 'Bateria';

  @override
  String get settings_infoPublicKey => 'Klucz Publiczny';

  @override
  String get settings_infoContactsCount => 'Liczba kontaktów';

  @override
  String get settings_infoChannelCount => 'Liczba kanałów';

  @override
  String get settings_presets => 'Presety';

  @override
  String get settings_presetSaveAs => 'Zapisz jako preset';

  @override
  String get settings_presetName => 'Nazwa';

  @override
  String get settings_presetNameTaken => 'Preset o tej nazwie już istnieje';

  @override
  String get settings_presetDelete => 'Usuń preset';

  @override
  String get settings_frequency => 'Częstotliwość (MHz)';

  @override
  String get settings_frequencyHelper => '300,0 - 2500,0';

  @override
  String get settings_frequencyInvalid =>
      'Nieprawidłowa częstotliwość (300-2500 MHz)';

  @override
  String get settings_bandwidth => 'Przepustowość';

  @override
  String get settings_spreadingFactor => 'Współczynnik rozpraszania';

  @override
  String get settings_codingRate => 'Współczynnik kodowania';

  @override
  String get settings_txPower => 'Moc TX (dBm)';

  @override
  String get settings_txPowerInvalid => 'Nieprawidłowa moc TX';

  @override
  String get settings_clientRepeat => 'Powtórzenie: Niezależne od sieci';

  @override
  String get settings_clientRepeatSubtitle =>
      'Pozwól temu urządzeniu powtarzać pakiety danych dla innych urządzeń.';

  @override
  String get settings_clientRepeatFreqWarning =>
      'Powtórka poza siecią wymaga częstotliwości 433, 869 lub 918 MHz.';

  @override
  String settings_error(String message) {
    return 'Błąd: $message';
  }

  @override
  String get appSettings_title => 'Ustawienia aplikacji';

  @override
  String get appSettings_appearance => 'Wygląd';

  @override
  String get appSettings_theme => 'Motyw';

  @override
  String get appSettings_themeSystem => 'Domyślne ustawienia systemu';

  @override
  String get appSettings_themeLight => 'Jasne';

  @override
  String get appSettings_themeDark => 'Ciemny';

  @override
  String get appSettings_language => 'Język';

  @override
  String get appSettings_languageSystem => 'Domyślny systemowy';

  @override
  String get appSettings_languageEn => 'English';

  @override
  String get appSettings_languageFr => 'Français';

  @override
  String get appSettings_languageEs => 'Español';

  @override
  String get appSettings_languageDe => 'Deutsch';

  @override
  String get appSettings_languagePl => 'Polski';

  @override
  String get appSettings_languageSl => 'Slovenščina';

  @override
  String get appSettings_languagePt => 'Português';

  @override
  String get appSettings_languageIt => 'Italiano';

  @override
  String get appSettings_languageZh => '中文';

  @override
  String get appSettings_languageSv => 'Svenska';

  @override
  String get appSettings_languageNl => 'Nederlands';

  @override
  String get appSettings_languageSk => 'Slovenčina';

  @override
  String get appSettings_languageBg => 'Български';

  @override
  String get appSettings_languageRu => 'Rosyjski';

  @override
  String get appSettings_languageUk => 'Ukraińska';

  @override
  String get appSettings_enableMessageTracing => 'Włącz śledzenie wiadomości';

  @override
  String get appSettings_enableMessageTracingSubtitle =>
      'Pokaż szczegółowe metadane trasowania i czasu dla wiadomości';

  @override
  String get appSettings_senderNameColors => 'Kolorowe nazwy nadawców';

  @override
  String get appSettings_senderNameColorsSubtitle =>
      'Każdy nadawca na kanale dostaje własny kolor nazwy. Po wyłączeniu wszyscy mają kolor motywu.';

  @override
  String get appSettings_mutedCount =>
      'Licznik nieprzeczytanych na wyciszonych czatach';

  @override
  String get colorName_red => 'Czerwony';

  @override
  String get colorName_grey => 'Szary';

  @override
  String get colorName_blue => 'Niebieski';

  @override
  String get colorName_teal => 'Morski';

  @override
  String get colorName_green => 'Zielony';

  @override
  String get colorName_amber => 'Bursztynowy';

  @override
  String get colorName_orange => 'Pomarańczowy';

  @override
  String get colorName_pink => 'Różowy';

  @override
  String get colorName_purple => 'Fioletowy';

  @override
  String get colorName_indigo => 'Indygo';

  @override
  String get colorName_brown => 'Brązowy';

  @override
  String get appSettings_showTextFormatting => 'Pokaż formatowanie tekstu';

  @override
  String get appSettings_showTextFormattingSubtitle =>
      'Markdown w wiadomościach: **pogrubienie**, *kursywa*, ||spoilery||, nagłówki, listy i linki. Inne aplikacje MeshCore pokazują surowe znaki.';

  @override
  String get appSettings_notifications => 'Powiadomienia';

  @override
  String get appSettings_enableNotifications => 'Włącz Powiadomienia';

  @override
  String get appSettings_enableNotificationsSubtitle =>
      'Otrzymuj powiadomienia o wiadomościach i rozgłoszeniach.';

  @override
  String get appSettings_notificationPermissionDenied =>
      'Odmowa zezwolenia na powiadomienia';

  @override
  String get appSettings_notificationsEnabled => 'Powiadomienia włączone';

  @override
  String get appSettings_notificationsDisabled => 'Powiadomienia wyłączone';

  @override
  String get appSettings_messageNotifications =>
      'Powiadomienia o wiadomościach';

  @override
  String get appSettings_messageNotificationsSubtitle =>
      'Pokaż powiadomienie przy otrzymywaniu nowych wiadomości';

  @override
  String get appSettings_channelMessageNotifications =>
      'Powiadomienia o Wiadomościach na Kanałach';

  @override
  String get appSettings_channelMessageNotificationsSubtitle =>
      'Pokaż powiadomienie przy odbieraniu wiadomości z kanału';

  @override
  String get appSettings_advertisementNotifications =>
      'Powiadomienia o rozgłoszeniach';

  @override
  String get appSettings_advertisementNotificationsSubtitle =>
      'Wyświetl powiadomienie, gdy zostaną wykryte nowe węzły.';

  @override
  String get appSettings_messaging => 'Wiadomości';

  @override
  String get appSettings_maxDirectMessageTries =>
      'Maks. prób wiadomości bezpośredniej';

  @override
  String get appSettings_maxDirectMessageTriesSubtitle =>
      'Liczba prób wysłania, po których wiadomość bezpośrednia lub wpis w pokoju zostaje oznaczony jako nieudany. Pierwsze próby idą znanymi trasami, reszta zalewem.';

  @override
  String get appSettings_messageWaitLimit => 'Czekanie na przekaźnik';

  @override
  String get appSettings_messageWaitLimitSubtitle =>
      'Jak długo wiadomość bezpośrednia czeka na przekaźnik, który słyszy Twoje radio, zanim zostanie oznaczona jako nieudana.';

  @override
  String appSettings_waitMinutes(int count) {
    return '$count min';
  }

  @override
  String appSettings_waitHours(int count) {
    return '$count godz.';
  }

  @override
  String get appSettings_maxChannelMessageRetries =>
      'Maks. ponowień wiadomości na kanale';

  @override
  String get appSettings_maxChannelMessageRetriesSubtitle =>
      'Ponawia tyle razy, aż usłyszy co najmniej jedno powtórzenie';

  @override
  String get appSettings_heardCheck => 'Sprawdzaj wysyłki u obserwatorów';

  @override
  String get appSettings_heardCheckSubtitle =>
      'Przed ponownym wysłaniem wiadomości na kanale zapytaj serwer obserwatorów, czy została usłyszana';

  @override
  String get appSettings_heardServer => 'Serwer obserwatorów';

  @override
  String get appSettings_heardServerNotSet => 'Nie ustawiono';

  @override
  String get appSettings_heardServerAbout =>
      'Obserwatorzy to radiostacje, które zgłaszają serwerowi to, co słyszą. MeshTrax wysyła temu serwerowi odcisk każdej wiadomości wysłanej na kanale, nigdy jej tekst. Serwer widzi Twój adres internetowy i czas wysłania.';

  @override
  String get appSettings_heardServerOther => 'Inny adres';

  @override
  String get appSettings_heardServerAddress => 'Adres serwera';

  @override
  String get appSettings_heardServerChecking => 'Sprawdzanie serwera…';

  @override
  String get appSettings_heardServerNoAnswer => 'Brak odpowiedzi z tego adresu';

  @override
  String get appSettings_heardServerSaveAnyway => 'Zapisz mimo to';

  @override
  String get appSettings_heardServerAnswered => 'Serwer odpowiedział';

  @override
  String get appSettings_heardServerMovedTitle =>
      'Zmieniono serwer obserwatorów';

  @override
  String appSettings_heardServerMoved(String server) {
    return 'Serwer obserwatorów dla północnej Kalifornii przeniósł się na $server. MeshTrax sprawdza teraz tam Twoje wysłane wiadomości. Nic więcej się nie zmienia.';
  }

  @override
  String chat_heardBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Usłyszało $count obserwatora',
      many: 'Usłyszało $count obserwatorów',
      few: 'Usłyszało $count obserwatorów',
      one: 'Usłyszał 1 obserwator',
    );
    return '$_temp0';
  }

  @override
  String get chat_heardDirect => 'bezpośrednio';

  @override
  String chat_heardVia(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'przez $count przekaźnika',
      many: 'przez $count przekaźników',
      few: 'przez $count przekaźniki',
      one: 'przez 1 przekaźnik',
    );
    return '$_temp0';
  }

  @override
  String get appSettings_battery => 'Bateria';

  @override
  String get appSettings_batteryChemistry => 'Chemia Baterii';

  @override
  String appSettings_batteryChemistryPerDevice(String deviceName) {
    return 'Ustaw dla urządzenia ($deviceName)';
  }

  @override
  String get appSettings_batteryChemistryConnectFirst =>
      'Połącz się z urządzeniem, aby wybrać';

  @override
  String get appSettings_batteryNmc => '18650 NMC (3,0-4,2V)';

  @override
  String get appSettings_batteryLifepo4 => 'LiFePO4 (2,6-3,65 V)';

  @override
  String get appSettings_batteryLipo => 'LiPo (3,0-4,2V)';

  @override
  String get appSettings_mapDisplay => 'Wyświetlanie mapy';

  @override
  String get appSettings_showRepeaters => 'Pokaż przekaźniki';

  @override
  String get appSettings_showRepeatersSubtitle =>
      'Wyświetl węzły przekaźników na mapie';

  @override
  String get appSettings_showChatNodes => 'Pokaż Węzły Rozmowy';

  @override
  String get appSettings_showChatNodesSubtitle =>
      'Wyświetl węzły czatu na mapie';

  @override
  String get appSettings_showOtherNodes => 'Pokaż inne węzły';

  @override
  String get appSettings_showOtherNodesSubtitle =>
      'Wyświetl inne typy węzłów na mapie';

  @override
  String get appSettings_timeFilter => 'Filtrowanie Czasu';

  @override
  String get appSettings_timeFilterShowAll => 'Pokaż wszystkie węzły';

  @override
  String appSettings_timeFilterShowLast(int hours) {
    return 'Pokaż węzły z ostatnich $hours godzin';
  }

  @override
  String get appSettings_mapTimeFilter => 'Filtr czasu mapy';

  @override
  String get appSettings_showNodesDiscoveredWithin => 'Pokaż węzły odkryte w:';

  @override
  String get appSettings_allTime => 'Cały czas';

  @override
  String get appSettings_lastHour => 'Ostatnia godzina';

  @override
  String get appSettings_last6Hours => 'Ostatnie 6 godzin';

  @override
  String get appSettings_last24Hours => 'Ostatnie 24 godziny';

  @override
  String get appSettings_lastWeek => 'Ostatni tydzień';

  @override
  String get appSettings_unitsTitle => 'Jednostki';

  @override
  String get appSettings_unitsMetric => 'Metryczne (m / km)';

  @override
  String get appSettings_unitsImperial => 'Imperialne (ft / mi)';

  @override
  String get appSettings_debugCard => 'Debug';

  @override
  String get appSettings_appDebugLogging => 'Logowanie Debugowania Aplikacji';

  @override
  String get appSettings_appDebugLoggingSubtitle =>
      'Rejestruj komunikaty debugowania aplikacji w celu diagnozowania problemów.';

  @override
  String get appSettings_appDebugLoggingEnabled =>
      'Logowanie debugowania aplikacji włączone';

  @override
  String get appSettings_appDebugLoggingDisabled =>
      'Logowanie debugowania aplikacji wyłączone.';

  @override
  String get appSettings_incrementalContactSync =>
      'Przyrostowa synchronizacja kontaktów';

  @override
  String get appSettings_incrementalContactSyncSubtitle =>
      'Po ponownym połączeniu pobieraj z radia tylko kontakty zmienione od ostatniego razu';

  @override
  String get contacts_title => 'Kontakty';

  @override
  String get contacts_noContacts => 'Brak jeszcze kontaktów.';

  @override
  String get contacts_shareMyQrCode => 'Udostępnij mój kod QR';

  @override
  String get contacts_shareQrCodeDesc =>
      'Pozwól innym go zeskanować, by dodali Cię jako kontakt';

  @override
  String get contacts_contactsWillAppear =>
      'Kontakty będą wyświetlane, gdy urządzenia nadają rozgłoszenia.';

  @override
  String get contacts_unread => 'Nieprzeczytane';

  @override
  String get contacts_searchContactsNoNumber => 'Wyszukaj kontakty...';

  @override
  String contacts_searchContacts(int number, String str) {
    String _temp0 = intl.Intl.pluralLogic(
      number,
      locale: localeName,
      other: 'kontaktu',
      many: 'kontaktów',
      few: 'kontakty',
      one: 'kontakt',
    );
    return 'Wyszukaj $number$str $_temp0...';
  }

  @override
  String contacts_searchFavorites(int number, String str) {
    return 'Wyszukaj $number$str ulubione...';
  }

  @override
  String contacts_searchUsers(int number, String str) {
    return 'Wyszukaj $number$str Użytkowników...';
  }

  @override
  String contacts_searchRepeaters(int number, String str) {
    return 'Wyszukaj $number$str przekaźników...';
  }

  @override
  String contacts_searchRoomServers(int number, String str) {
    return 'Wyszukaj $number$str serwerów Room...';
  }

  @override
  String get contacts_noUnreadContacts => 'Brak nieprzeczytanych kontaktów';

  @override
  String get contacts_noContactsFound =>
      'Brak znalezionych kontaktów ani grup.';

  @override
  String get contacts_deleteContact => 'Usuń Kontakt';

  @override
  String contacts_deleteContactConfirm(String contactName) {
    return 'Czy na pewno chcesz usunąć $contactName?';
  }

  @override
  String contacts_contactDeleted(String contactName) {
    return 'Usunięto kontakt $contactName.';
  }

  @override
  String contacts_contactDeleteFailed(String contactName) {
    return 'Nie udało się usunąć $contactName.';
  }

  @override
  String get contacts_noMatchingContacts =>
      'Żaden kontakt nie pasuje do filtra.';

  @override
  String contacts_removeConfirm(String contactName) {
    return 'Usunąć $contactName z kontaktów?';
  }

  @override
  String get contacts_manageRepeater => 'Zarządzaj przekaźnikiem';

  @override
  String get contacts_manageRoom => 'Zarządzaj Serwerem Pokoju';

  @override
  String get contacts_roomLogin => 'Logowanie do pokoju';

  @override
  String get contacts_openChat => 'Otwórz czat';

  @override
  String get contacts_editGroup => 'Edytuj Grupę';

  @override
  String get contacts_deleteGroup => 'Usuń Grupę';

  @override
  String contacts_deleteGroupConfirm(String groupName) {
    return 'Usuń \"$groupName\"?';
  }

  @override
  String get contacts_newGroup => 'Nowa Grupa';

  @override
  String get contacts_groupName => 'Nazwa grupy';

  @override
  String get contacts_groupNameRequired => 'Nazwa grupy jest wymagana';

  @override
  String get contacts_groupNameReserved => 'Ta nazwa grupy jest zastrzeżona';

  @override
  String contacts_groupAlreadyExists(String name) {
    return 'Grupa \"$name\" już istnieje';
  }

  @override
  String get contacts_filterContacts => 'Filtruj kontakty...';

  @override
  String get contacts_noContactsMatchFilter =>
      'Brak pasujących kontaktów do Twojego filtra';

  @override
  String get contacts_noMembers => 'Brak członków';

  @override
  String get contacts_lastSeenNow => 'niedawno';

  @override
  String contacts_lastSeenMinsAgo(int minutes) {
    return '~ $minutes min';
  }

  @override
  String get contacts_lastSeenHourAgo => '~ 1 godz.';

  @override
  String contacts_lastSeenHoursAgo(int hours) {
    return '~ $hours godz.';
  }

  @override
  String get contacts_lastSeenDayAgo => '~ 1 dzień';

  @override
  String contacts_lastSeenDaysAgo(int days) {
    return '~ $days dni';
  }

  @override
  String get contact_info => 'Informacje kontaktowe';

  @override
  String get contact_settings => 'Ustawienia kontaktowe';

  @override
  String get contact_telemetry => 'Telemetryka';

  @override
  String radioAsk_title(String name) {
    return 'Zapytaj radio $name';
  }

  @override
  String get radioAsk_menuSubtitle => 'Działa przy wyłączonym telefonie';

  @override
  String get radioAsk_waiting => 'Czeka na inne zapytanie';

  @override
  String radioAsk_asking(int attempt, int count) {
    return 'Pytanie… $attempt/$count';
  }

  @override
  String radioAsk_checkingAgain(int attempt, int count) {
    return 'Ponowne sprawdzanie… $attempt/$count';
  }

  @override
  String radioAsk_checkAgainAt(String time) {
    return 'Ponowne sprawdzenie o $time';
  }

  @override
  String radioAsk_where(String name, String time) {
    return 'Radio $name · $time';
  }

  @override
  String radioAsk_volts(String volts) {
    return '$volts V';
  }

  @override
  String get radioAsk_noPosition => 'Brak pozycji GPS';

  @override
  String get radioAsk_noFix => 'Może być nieaktualna: brak fixu GPS';

  @override
  String get radioAsk_unchanged =>
      'Może być nieaktualna: bez zmian przez 1 min';

  @override
  String get radioAsk_notChecked => 'Drugie zapytanie nie powiodło się';

  @override
  String get radioAsk_noAnswer => 'Brak odpowiedzi';

  @override
  String get radioAsk_showOnMap => 'Pokaż na mapie';

  @override
  String get radioAsk_askAgain => 'Zapytaj ponownie';

  @override
  String get radioAsk_trackAsked =>
      'Poproszono też telefon tej osoby o jej ślad; pojawi się na mapie.';

  @override
  String radioAsk_mapLabel(String name, String time) {
    return 'Radio $name · $time';
  }

  @override
  String get contact_nickname => 'Pseudonim';

  @override
  String get contact_fullName => 'Imię i nazwisko';

  @override
  String get contact_note => 'Notatka';

  @override
  String get contact_nameAndNoteHint =>
      'Przechowywane na tym urządzeniu i w kopiach zapasowych radia. Nigdy nie jest wysyłane.';

  @override
  String get contact_lastSeen => 'Ostatnio widziany';

  @override
  String get contact_clearChat => 'Wyczyść czat';

  @override
  String get contact_teleBase => 'Baza telemetryczna';

  @override
  String get contact_teleBaseSubtitle =>
      'Pozwól na udostępnianie poziomu naładowania baterii i podstawowych danych telemetrycznych';

  @override
  String get contact_teleLoc => 'Lokalizacja telemetryczna';

  @override
  String get contact_teleLocSubtitle =>
      'Zezwalaj na udostępnianie danych lokalizacji';

  @override
  String get contact_teleEnv => 'Środowisko telemetryczne';

  @override
  String get contact_teleEnvSubtitle =>
      'Zezwalaj na udostępnianie danych czujników środowiskowych';

  @override
  String get contacts_publicKey => 'Klucz publiczny';

  @override
  String get channels_title => 'Kanały';

  @override
  String get channels_noChannelsConfigured => 'Brak skonfigurowanych kanałów';

  @override
  String get channels_addPublicChannel => 'Dodaj kanał publiczny';

  @override
  String get channels_searchChannels => 'Wyszukaj kanały...';

  @override
  String get channels_noChannelsFound => 'Brak znalezionych kanałów';

  @override
  String channels_channelIndex(int index) {
    return 'Kanał $index';
  }

  @override
  String get channels_hashtagChannel => 'Kanał hashtagów';

  @override
  String get channels_public => 'Publiczny';

  @override
  String get channels_private => 'Prywatny';

  @override
  String get channels_publicChannel => 'Kanał publiczny';

  @override
  String get channels_privateChannel => 'Prywatny kanał';

  @override
  String get channels_editChannel => 'Edytuj kanał';

  @override
  String get channels_shareChannel => 'Udostępnij kanał';

  @override
  String get channels_shareChannelInstructions =>
      'Zeskanuj kod QR, aby dodać kanał.';

  @override
  String get channels_secretKey => 'Tajny klucz';

  @override
  String get channels_meshcoreUri => 'URI MeshCore';

  @override
  String get channels_shareChannelWarning =>
      'Uwaga: każdy, kto zeskanuje ten kod QR, uzyska dostęp do tego kanału.';

  @override
  String get channels_muteChannel => 'Wycisz kanał';

  @override
  String get channels_unmuteChannel => 'Wyłącz wyciszenie kanału';

  @override
  String get channels_deleteChannel => 'Usuń kanał';

  @override
  String channels_deleteChannelConfirm(String name) {
    return 'Usunąć \"$name\" i wszystkie jego wiadomości? Nie można tego cofnąć.';
  }

  @override
  String channels_channelDeleteFailed(String name) {
    return 'Nie udało się usunąć kanału \"$name\"';
  }

  @override
  String channels_channelDeleted(String name) {
    return 'Kanał \"$name\" usunięto';
  }

  @override
  String get channels_addChannel => 'Dodaj Kanał';

  @override
  String get channels_channelIndexLabel => 'Indeks kanału';

  @override
  String get channels_channelName => 'Nazwa kanału';

  @override
  String get channels_usePublicChannel => 'Użyj kanału publicznego';

  @override
  String get channels_standardPublicPsk => 'Standardowy publiczny PSK';

  @override
  String get channels_generateRandomPsk => 'Wygeneruj losowy klucz PSK';

  @override
  String get channels_addChannelConfirmation => 'Czy chcesz dodać ten kanał?';

  @override
  String get channels_noAvailableChannelSlots =>
      'Brak wolnych miejsc na kanały.';

  @override
  String get appSettings_mentionNotifications => 'Powiadomienia o wzmiankach';

  @override
  String get appSettings_mentionNotificationsSubtitle =>
      'Gdy ktoś Cię wspomni lub Ci odpowie — nawet na wyciszonych kanałach';

  @override
  String notification_mentionIn(String channelName) {
    return 'Wzmianka w $channelName';
  }

  @override
  String channels_channelAdded(String name) {
    return 'Kanał \"$name\" dodany';
  }

  @override
  String channels_editChannelTitle(int index) {
    return 'Edytuj Kanał $index';
  }

  @override
  String get channels_smazCompression => 'Kompresja SMAZ';

  @override
  String channels_channelUpdated(String name) {
    return 'Kanał \"$name\" został zaktualizowany';
  }

  @override
  String get channels_sortBy => 'Sortuj po';

  @override
  String get channels_sortManual => 'Ręczna';

  @override
  String get channels_sortAZ => 'A-Z';

  @override
  String get channels_sortLatestMessages => 'Najnowsze wiadomości';

  @override
  String get channels_sortUnread => 'Nieprzeczytane';

  @override
  String get channels_createPrivateChannel => 'Utwórz Prywatny Kanał';

  @override
  String get channels_createPrivateChannelDesc =>
      'Zabezpieczone kluczem szyfrowym.';

  @override
  String get channels_joinPublicChannel => 'Dołącz do kanału publicznego.';

  @override
  String get channels_joinPublicChannelDesc =>
      'Każdy może dołączyć do tego kanału.';

  @override
  String get channels_scanQrCode => 'Skanuj kod QR';

  @override
  String get channels_scanQrCodeComingSoon => 'Wkrótce';

  @override
  String get channels_keepCapitals => 'Zachowaj wielkie litery';

  @override
  String get chat_noMessages => 'Brak jeszcze wiadomości';

  @override
  String get chat_sendMessage => 'Wyślij wiadomość';

  @override
  String chat_sendMessageTo(String contactName) {
    return 'Wyślij wiadomość do $contactName';
  }

  @override
  String get chat_sendMessageToStart => 'Wyślij wiadomość, aby rozpocząć.';

  @override
  String get chat_originalMessageNotFound =>
      'Błąd: Nie znaleziono oryginalnego komunikatu';

  @override
  String chat_replyingTo(String name) {
    return 'Odpowiadanie na $name';
  }

  @override
  String chat_replyTo(String name) {
    return 'Odpowiedz do $name';
  }

  @override
  String get chat_location => 'Lokalizacja';

  @override
  String get common_copiedToClipboard => 'Skopiowano do schowka';

  @override
  String get common_copyToClipboard => 'Kopiuj do schowka';

  @override
  String get chat_typeMessage => 'Wpisz wiadomość...';

  @override
  String get chat_searchMessages => 'Szukaj wiadomości';

  @override
  String get chat_searchNoMatches => 'Brak wyników';

  @override
  String chat_messageTooLong(int maxBytes) {
    return 'Wiadomość jest za długa (maksymalnie $maxBytes bajtów).';
  }

  @override
  String get chat_messageCopied => 'Wiadomość skopiowana';

  @override
  String get chat_copyPath => 'Kopiuj ścieżkę';

  @override
  String chat_pathCopyLine(String sender, int count, String path) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count skoku',
      many: '$count skoków',
      few: '$count skoki',
      one: '1 skok',
    );
    return '$sender → mnie, $_temp0: $path';
  }

  @override
  String chat_pathCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Skopiowano ścieżkę ($count skoku)',
      many: 'Skopiowano ścieżkę ($count skoków)',
      few: 'Skopiowano ścieżkę ($count skoki)',
      one: 'Skopiowano ścieżkę (1 skok)',
    );
    return '$_temp0';
  }

  @override
  String get chat_selectText => 'Zaznacz tekst';

  @override
  String get chat_messageDeleted => 'Wiadomość usunięta';

  @override
  String get chat_sendGif => 'Wyślij GIF';

  @override
  String get chat_reply => 'Odpowiedz';

  @override
  String get chat_newMessages => 'NOWE WIADOMOŚCI';

  @override
  String get chat_addReaction => 'Dodaj Reakcję';

  @override
  String get chat_mention => 'Wspomnij';

  @override
  String get dmChannel_menuLabel => 'Wiadomość prywatna';

  @override
  String dmChannel_pickerTitle(String name) {
    return 'Wyślij DM do $name';
  }

  @override
  String get dmChannel_pickerHint =>
      'Sprawdź klucz i kiedy ostatnio był widziany — nazwy nie są unikalne.';

  @override
  String get dmChannel_warningTitle => 'Czy to na pewno ta osoba?';

  @override
  String get dmChannel_warningBody =>
      'Nazwy na kanałach każdy wybiera sam i każdy może je podrobić. Przy czymkolwiek poufnym najpierw sprawdź klucz publiczny tego kontaktu w inny sposób.';

  @override
  String get dmChannel_dontShowAgain => 'Nie pokazuj ponownie';

  @override
  String get batterySleep_title => 'Utrzymaj działanie MeshTrax';

  @override
  String get batterySleep_bodySamsung =>
      'Telefony Samsung usypiają aplikacje, by oszczędzać baterię, co odcina Twoje radio. Otwórz Ustawienia → Aplikacje → MeshTrax → Bateria i wybierz Bez ograniczeń. Sprawdź też Bateria → Limity użycia w tle i upewnij się, że MeshTrax nie ma na liście Uśpione aplikacje ani Aplikacje w głębokim uśpieniu.';

  @override
  String get batterySleep_bodyGeneric =>
      'Telefon może zatrzymywać MeshTrax w tle, by oszczędzać baterię, co odcina Twoje radio. Otwórz ustawienia baterii i ustaw dla MeshTrax Bez ograniczeń (lub Brak ograniczeń). Na niektórych telefonach trzeba też włączyć Autostart dla MeshTrax.';

  @override
  String get batterySleep_openSettings => 'Otwórz ustawienia';

  @override
  String get batterySleep_notNow => 'Nie teraz';

  @override
  String get batterySleep_settingsTile => 'Utrzymuj MeshTrax w działaniu w tle';

  @override
  String get batterySleep_settingsTileSubtitle =>
      'Nie pozwól oszczędzaniu baterii usypiać MeshTrax';

  @override
  String dmChannel_noMatchTitle(String name) {
    return 'Nie można jeszcze wysłać DM do $name';
  }

  @override
  String get dmChannel_noMatchBody =>
      'Nie masz jeszcze klucza tej osoby, a ona potrzebuje Twojego, by odpowiedzieć — klucze krążą tylko w rozgłoszeniach. \"Wyślij moje rozgłoszenie\" nadaje Twoje stąd. \"Zapytaj na kanale\" wpisuje prośbę do pola wiadomości, a Ty ją wysyłasz.';

  @override
  String get dmChannel_askInChannel => 'Zapytaj na kanale';

  @override
  String get dmChannel_sendMyAdvert => 'Wyślij moje rozgłoszenie';

  @override
  String get dmChannel_askText =>
      'proszę o rozgłoszenie, chcę napisać do Ciebie DM';

  @override
  String get dmChannel_watching =>
      'Czekam na rozgłoszenie tej osoby — gdy dotrze, zapytam Cię tutaj.';

  @override
  String dmChannel_advertHeard(String name) {
    return 'Kontakt $name jest już osiągalny';
  }

  @override
  String get dmChannel_openDm => 'DM';

  @override
  String get appSettings_zoomLevel => 'Poziom powiększenia';

  @override
  String get common_reset => 'Resetuj';

  @override
  String get chat_reactionsTitle => 'Reakcje';

  @override
  String get chat_reactionUnknownSender => 'Nieznany';

  @override
  String chat_reactionTargetMissing(String sender) {
    return '$sender: reakcja na wiadomość, której nie ma w tym czacie';
  }

  @override
  String get chat_me => 'Ja';

  @override
  String get emojiCategorySmileys => 'Emoji';

  @override
  String get emojiCategoryGestures => 'Gesty';

  @override
  String get emojiCategoryHearts => 'Serca';

  @override
  String get emojiCategoryObjects => 'Obiekty';

  @override
  String get gifPicker_title => 'Wybierz GIF';

  @override
  String get gifPicker_searchHint => 'Wyszukaj GIF-y...';

  @override
  String get gifPicker_poweredBy => 'Zasilane przez GIPHY';

  @override
  String get gifPicker_noGifsFound => 'Nie znaleziono GIF-ów';

  @override
  String get gifPicker_failedLoad => 'Nie udało się załadować GIF-ów';

  @override
  String get gifPicker_failedSearch => 'Nie udało się znaleźć GIF-ów';

  @override
  String get gifPicker_noInternet => 'Brak połączenia internetowego';

  @override
  String get debugLog_appTitle => 'Log Wykonywania Aplikacji';

  @override
  String get debugLog_bleTitle => 'Log błędów BLE';

  @override
  String get debugLog_copyLog => 'Kopiuj log';

  @override
  String get debugLog_saveLog => 'Zapisz log do pliku';

  @override
  String get debugLog_saved => 'Log zapisany';

  @override
  String get debugLog_saveCancelled => 'Zapisywanie anulowane';

  @override
  String get debugLog_filterAll => 'Wszystko';

  @override
  String get debugLog_filterWarnings => 'Ostrzeżenia';

  @override
  String get debugLog_filterErrors => 'Błędy';

  @override
  String get debugLog_clearLog => 'Wyczyść dziennik';

  @override
  String get debugLog_copied => 'Skopiowano dziennik debugowania';

  @override
  String get debugLog_bleCopied => 'Skopiowany log BLE';

  @override
  String get debugLog_noEntries => 'Nie ma jeszcze żadnych logów debugowania.';

  @override
  String get debugLog_enableInSettings =>
      'Włącz logowanie debugowania aplikacji w ustawieniach';

  @override
  String get debugLog_frames => 'Ramki';

  @override
  String get debugLog_rawLogRx => 'Surowy log RX';

  @override
  String get debugLog_noBleActivity => 'Brak aktywności BLE.';

  @override
  String debugFrame_length(int count) {
    return 'Długość ramy: $count bajtów';
  }

  @override
  String debugFrame_command(String value) {
    return 'Polecenie: 0x$value';
  }

  @override
  String get debugFrame_textMessageHeader => 'Wiadomość tekstowa:';

  @override
  String debugFrame_destinationPubKey(String pubKey) {
    return '- Docelowy klucz publiczny: $pubKey';
  }

  @override
  String debugFrame_timestamp(int timestamp) {
    return '- Znacznik czasu: $timestamp';
  }

  @override
  String debugFrame_flags(String value) {
    return '- Flagi: 0x$value';
  }

  @override
  String debugFrame_textType(int type, String label) {
    return '- Typ tekstu: $type ($label)';
  }

  @override
  String get debugFrame_textTypeCli => 'CLI';

  @override
  String get debugFrame_textTypeCliCommand => 'Polecenie CLI';

  @override
  String get debugFrame_textTypePlain => 'Zwykły';

  @override
  String debugFrame_text(String text) {
    return '- Tekst: \"$text\"';
  }

  @override
  String get debugFrame_hexDump => 'Zrzut hex:';

  @override
  String get chat_hopSingular => 'skok';

  @override
  String get chat_hopPlural => 'skoki';

  @override
  String chat_hopsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'skoków',
      many: 'skoków',
      few: 'skoki',
      one: 'skok',
    );
    return '$count $_temp0';
  }

  @override
  String get chat_setCustomPath => 'Ustaw ścieżkę niestandardową';

  @override
  String get chat_fullPath => 'Pełna ścieżka';

  @override
  String get chat_pathDetailsNotAvailable =>
      'Szczegóły ścieżki jeszcze niedostępne. Spróbuj wysłać wiadomość, aby odświeżyć.';

  @override
  String get chat_type => 'Typ';

  @override
  String get chat_path => 'Ścieżka';

  @override
  String get chat_publicKey => 'Klucz Publiczny';

  @override
  String get chat_compressOutgoingMessages => 'Kompresuj wychodzące wiadomości';

  @override
  String get chat_floodForced => 'Zalew (wymuszony)';

  @override
  String get chat_directForced => 'Bezpośrednio (wymuszono)';

  @override
  String chat_hopsForced(int count) {
    return '$count skoków (wymuszonych)';
  }

  @override
  String get chat_floodAuto => 'Zalew (automatyczny)';

  @override
  String get chat_direct => 'Bezpośrednio';

  @override
  String get chat_poiShared => 'Wspólny POI';

  @override
  String chat_unread(int count) {
    return 'Nieprzeczytane: $count';
  }

  @override
  String get chat_openLink => 'Otworzyć link?';

  @override
  String get chat_openLinkConfirmation =>
      'Czy chcesz otworzyć ten link w przeglądarce?';

  @override
  String get chat_open => 'Otwórz';

  @override
  String chat_couldNotOpenLink(String url) {
    return 'Nie można otworzyć linku: $url';
  }

  @override
  String get chat_invalidLink => 'Nieprawidłowy format linku';

  @override
  String get map_noNodesWithLocation => 'Brak węzłów z danymi lokalizacyjnymi';

  @override
  String get map_nodesNeedGps =>
      'Na mapie widać tylko węzły, które udostępniają GPS';

  @override
  String map_nodesCount(int count) {
    return 'Węzły: $count';
  }

  @override
  String map_pinsCount(int count) {
    return 'Pinezki: $count';
  }

  @override
  String get map_chat => 'Rozmowa';

  @override
  String get map_repeater => 'Przekaźnik';

  @override
  String get map_room => 'Pokój';

  @override
  String get map_sensor => 'Czujnik';

  @override
  String get map_pinDm => 'Pinezka (DM)';

  @override
  String get map_pinPrivate => 'Pinezka (prywatna)';

  @override
  String get map_pinPublic => 'Pinezka (publiczna)';

  @override
  String get map_lastSeen => 'Ostatni raz widziany';

  @override
  String get map_disconnectConfirm =>
      'Czy na pewno chcesz się odłączyć od tego urządzenia?';

  @override
  String get map_from => 'Od';

  @override
  String get map_source => 'Źródło';

  @override
  String get map_flags => 'Flagi';

  @override
  String get map_shareMarkerHere => 'Udostępnij znacznik tutaj';

  @override
  String get map_lastKnown => 'Ostatnia pozycja';

  @override
  String map_lastKnownAt(String time) {
    return 'Ostatnia pozycja · $time';
  }

  @override
  String get route_fromLastKnown =>
      'Start: Twoja ostatnia znana pozycja, może być nieaktualna';

  @override
  String route_fromLastKnownAt(String time) {
    return 'Start: Twoja ostatnia znana pozycja ($time), może być nieaktualna';
  }

  @override
  String route_fromWhereYouWere(String time) {
    return 'Start: Twoja pozycja o $time';
  }

  @override
  String route_startsOffPath(String distance) {
    return 'Zaczyna się $distance od punktu startu, poza zmapowanymi drogami';
  }

  @override
  String get route_conditionsCaveat =>
      'MeshTrax nie wie o zamknięciach, podmyciach ani o tym, które drogi wymagają 4x4. Przed wyjazdem sprawdź aktualne warunki.';

  @override
  String route_dataDate(String date) {
    return 'Dane mapy z $date';
  }

  @override
  String get gps_lastKnown =>
      'Twoja ostatnia znana pozycja, może być nieaktualna';

  @override
  String gps_lastKnownAt(String time) {
    return 'Twoja ostatnia znana pozycja ($time), może być nieaktualna';
  }

  @override
  String get map_setAsMyLocation => 'Ustaw jako moją lokalizację';

  @override
  String get map_pinLabel => 'Etykieta pinezki';

  @override
  String get map_label => 'Etykieta';

  @override
  String get map_pointOfInterest => 'Punkt zainteresowań';

  @override
  String get map_sendToContact => 'Wyślij do kontaktu';

  @override
  String get map_sendToChannel => 'Wyślij do kanału';

  @override
  String get map_noChannelsAvailable => 'Brak dostępnych kanałów';

  @override
  String get map_publicLocationShare => 'Udostępnij lokalizację publicznie';

  @override
  String map_publicLocationShareConfirm(String channelLabel) {
    return 'Udostępnić lokalizację w $channelLabel? To kanał publiczny: każdy ją zobaczy.';
  }

  @override
  String get map_connectToShareMarkers =>
      'Połącz się z urządzeniem, aby udostępniać znaczniki.';

  @override
  String get map_filterNodes => 'Filtruj Węzły';

  @override
  String get map_chatNodes => 'Węzły czatu';

  @override
  String get map_repeaters => 'Przekaźniki';

  @override
  String get map_otherNodes => 'Inne węzły';

  @override
  String get map_showOverlaps => 'Nakładające się klucze przekaźników';

  @override
  String get map_keyPrefix => 'Prefiks klucza';

  @override
  String get map_filterByKeyPrefix => 'Filtruj po prefiksie klucza';

  @override
  String get map_publicKeyPrefix => 'Prefiks klucza publicznego';

  @override
  String get map_showDiscoveryContacts => 'Pokaż odkryte kontakty';

  @override
  String get map_guessedLocation => 'Przypuszczalna lokalizacja';

  @override
  String get map_whichOne => 'Który z nich?';

  @override
  String get map_lastSeenTime => 'Ostatni raz widziany';

  @override
  String get map_timeFilterPins =>
      'Ukryj pinezki starsze niż „Ostatni raz widziany”';

  @override
  String get map_sharedPin => 'Udostępniona pinezka';

  @override
  String get map_joinRoom => 'Dołącz do pokoju';

  @override
  String get map_manageRepeater => 'Zarządzaj przekaźnikiem';

  @override
  String get map_tapToAdd => 'Kliknij na węzły, aby dodać je do ścieżki.';

  @override
  String get map_runTrace => 'Uruchom ślad ścieżki';

  @override
  String get map_runTraceWithReturnPath => 'Wróć tą samą ścieżką';

  @override
  String get map_removeLast => 'Usuń ostatni';

  @override
  String get map_pathTraceCancelled => 'Śledzenie ścieżki anulowano.';

  @override
  String get time_justNow => 'Właśnie teraz';

  @override
  String time_minutesAgo(int minutes) {
    return '$minutes minut temu';
  }

  @override
  String time_hoursAgo(int hours) {
    return '${hours}h temu';
  }

  @override
  String time_daysAgo(int days) {
    return '$days dni temu';
  }

  @override
  String get time_hour => 'godzina';

  @override
  String get time_hours => 'godziny';

  @override
  String get time_day => 'dzień';

  @override
  String get time_days => 'dni';

  @override
  String get time_week => 'tydzień';

  @override
  String get time_weeks => 'tygodnie';

  @override
  String get time_month => 'miesiąc';

  @override
  String get time_months => 'miesiące';

  @override
  String get time_minutes => 'minuty';

  @override
  String get time_allTime => 'Cały czas';

  @override
  String get dialog_disconnect => 'Odłącz';

  @override
  String get dialog_disconnectConfirm =>
      'Czy na pewno chcesz się odłączyć od tego urządzenia?';

  @override
  String get login_repeaterLogin => 'Logowanie do przekaźnika';

  @override
  String get login_roomLogin => 'Logowanie do pokoju';

  @override
  String get login_password => 'Hasło';

  @override
  String get login_enterPassword => 'Wprowadź hasło';

  @override
  String get login_savePassword => 'Zapisz hasło';

  @override
  String get login_autoLogin => 'Automatyczne logowanie';

  @override
  String get login_autoLoggingIn => 'Logowanie zapisanym hasłem…';

  @override
  String get login_cancelAutoLogin => 'Anuluj automatyczne logowanie';

  @override
  String get login_savePasswordSubtitle =>
      'Hasło będzie bezpiecznie przechowywane na tym urządzeniu.';

  @override
  String get login_repeaterDescription =>
      'Wprowadź hasło do przekaźnika, aby uzyskać dostęp do ustawień i stanu.';

  @override
  String get login_roomDescription =>
      'Wprowadź hasło do pokoju, aby uzyskać dostęp do ustawień i statusu.';

  @override
  String get login_login => 'Zaloguj się';

  @override
  String request_tryLogin(String route, int current, int max) {
    return 'Logging in $route, try $current of $max';
  }

  @override
  String request_tryAsk(String route, int current, int max) {
    return 'Asking $route, try $current of $max';
  }

  @override
  String get request_routeDirect => 'direct';

  @override
  String get request_routeFlood => 'by flood';

  @override
  String request_routeVia(String path) {
    return 'via $path';
  }

  @override
  String request_noAnswer(int max) {
    return 'No answer after $max tries';
  }

  @override
  String login_attempt(int current, int max) {
    return 'Próba $current/$max';
  }

  @override
  String repeater_loggingIn(int current, int max) {
    return 'Logowanie… $current/$max';
  }

  @override
  String get repeater_loggedIn => 'Zalogowano';

  @override
  String get repeater_noAnswer => 'Brak odpowiedzi';

  @override
  String login_failed(String error) {
    return 'Zalogowanie się nie powiodło: $error';
  }

  @override
  String get login_failedMessage =>
      'Logowanie nie powiodło się. Hasło jest nieprawidłowe albo przekaźnik jest nieosiągalny.';

  @override
  String get common_reload => 'Odśwież';

  @override
  String get common_clear => 'Wyczyść';

  @override
  String get path_hexPrefixInstructions =>
      'Wprowadź 2-znakowe prefiksy szesnastkowe dla każdego skoku, oddzielone przecinkami.';

  @override
  String get path_hexPrefixExample =>
      'A1,F2,3C (każdy węzeł używa pierwszego bajtu swojego klucza publicznego)';

  @override
  String get path_helperMaxHops =>
      'Maksymalnie 64 skoki. Każdy prefiks ma 2 znaki szesnastkowe (1 bajt).';

  @override
  String get repeater_management => 'Zarządzanie przekaźnikami';

  @override
  String get room_management => 'Zarządzanie Serwerem Pokoju';

  @override
  String get repeater_guest => 'Informacje dotyczące urządzenia powtarzającego';

  @override
  String get repeater_readOnly => 'Informacje o przekaźniku, tylko do odczytu';

  @override
  String get room_guest => 'Informacje o serwerze';

  @override
  String get repeater_managementTools => 'Narzędzia Zarządzania';

  @override
  String get repeater_guestTools => 'Narzędzia dla gości';

  @override
  String get repeater_status => 'Status';

  @override
  String get repeater_statusSubtitle =>
      'Wyświetl status przekaźnika, statystyki i sąsiadów.';

  @override
  String get repeater_telemetry => 'Telemetria';

  @override
  String get repeater_telemetrySubtitle =>
      'Wyświetl dane telemetryczne z czujników i statystyki systemu';

  @override
  String get repeater_cli => 'CLI';

  @override
  String get repeater_cliSubtitle => 'Wyślij polecenia do przekaźnika';

  @override
  String get repeater_neighbors => 'Sąsiedzi';

  @override
  String get repeater_neighborsSubtitle => 'Wyświetl sąsiadów zero-hop.';

  @override
  String get repeater_settings => 'Ustawienia';

  @override
  String get repeater_settingsSubtitle => 'Skonfiguruj parametry przekaźnika';

  @override
  String get repeater_clockSyncAfterLogin =>
      'Synchronizacja zegara po zalogowaniu';

  @override
  String get repeater_clockSyncAfterLoginSubtitle =>
      'Automatycznie wysyłaj powiadomienie \"synchronizacja zegara\" po pomyślnym zalogowaniu.';

  @override
  String get repeater_statusTitle => 'Status przekaźnika';

  @override
  String get repeater_refresh => 'Odśwież';

  @override
  String get repeater_statusRequestTimeout =>
      'Przekroczono czas oczekiwania na status.';

  @override
  String repeater_errorLoadingStatus(String error) {
    return 'Błąd podczas ładowania statusu: $error';
  }

  @override
  String get repeater_systemInformation => 'Informacje o systemie';

  @override
  String get repeater_battery => 'Bateria';

  @override
  String get repeater_clockAtLogin => 'Godzina (przy logowaniu)';

  @override
  String get repeater_uptime => 'Czas pracy';

  @override
  String get repeater_queueLength => 'Długość kolejki';

  @override
  String get repeater_debugFlags => 'Opcje debugowania';

  @override
  String get repeater_radioStatistics => 'Statystyki Radia';

  @override
  String get repeater_lastRssi => 'Ostatni RSSI';

  @override
  String get repeater_lastSnr => 'Ostatnie SNR';

  @override
  String get repeater_noiseFloor => 'Poziom Szumów';

  @override
  String get repeater_txAirtime => 'Czas nadawania TX';

  @override
  String get repeater_rxAirtime => 'Czas odbioru RX';

  @override
  String get repeater_packetStatistics => 'Statystyki pakietów';

  @override
  String get repeater_sent => 'Wysłane';

  @override
  String get repeater_received => 'Otrzymano';

  @override
  String get repeater_duplicates => 'Powtórzenia';

  @override
  String repeater_daysHoursMinsSecs(
    int days,
    int hours,
    int minutes,
    int seconds,
  ) {
    return '$days dni ${hours}h ${minutes}m ${seconds}s';
  }

  @override
  String repeater_packetTxTotal(int total, String flood, String direct) {
    return 'Razem: $total, Zalew: $flood, Bezpośrednio: $direct';
  }

  @override
  String repeater_packetRxTotal(int total, String flood, String direct) {
    return 'Razem: $total, Zalew: $flood, Bezpośrednio: $direct';
  }

  @override
  String repeater_duplicatesFloodDirect(String flood, String direct) {
    return 'Zalew: $flood, Bezpośrednie: $direct';
  }

  @override
  String repeater_duplicatesTotal(int total) {
    return 'Razem: $total';
  }

  @override
  String get repeater_settingsTitle => 'Ustawienia przekaźnika';

  @override
  String get repeater_basicSettings => 'Podstawowe Ustawienia';

  @override
  String get repeater_repeaterName => 'Nazwa przekaźnika';

  @override
  String get repeater_repeaterNameHelper => 'Wyświetl nazwę tego przekaźnika';

  @override
  String get repeater_ownerInfo => 'Dane właściciela';

  @override
  String get repeater_ownerInfoHelper =>
      'Kto go prowadzi i jak się z nim skontaktować';

  @override
  String get repeater_ownerInfoUnsupported =>
      'Wymaga oprogramowania 1.12 lub nowszego';

  @override
  String get repeater_adminPassword => 'Hasło Administracyjne';

  @override
  String get repeater_adminPasswordHelper => 'Hasło z pełnym dostępem';

  @override
  String get repeater_guestPassword => 'Hasło gościa';

  @override
  String get repeater_guestPasswordHelper => 'Hasło tylko do odczytu';

  @override
  String get repeater_guestPasswordHelperRoom =>
      'Członkowie logują się i piszą przy użyciu tego hasła';

  @override
  String get repeater_radioSettings => 'Ustawienia radia';

  @override
  String get repeater_frequencyMhz => 'Częstotliwość (MHz)';

  @override
  String get repeater_frequencyHelper => '300-2500 MHz';

  @override
  String get repeater_txPower => 'Moc TX';

  @override
  String get repeater_txPowerHelper => '-9 – 30 dBm';

  @override
  String get repeater_bandwidth => 'Przepustowość';

  @override
  String get repeater_spreadingFactor => 'Współczynnik rozpraszania';

  @override
  String get repeater_codingRate => 'Współczynnik kodowania';

  @override
  String get repeater_locationSettings => 'Ustawienia Lokalizacji';

  @override
  String get repeater_latitude => 'Szerokość';

  @override
  String get repeater_latitudeHelper => 'Stopnie dziesiętne (np. 37.7749)';

  @override
  String get repeater_longitude => 'Długość';

  @override
  String get repeater_longitudeHelper => 'Stopnie dziesiętne (np. -122,4194)';

  @override
  String get repeater_setOnMap => 'Set on map';

  @override
  String get repeater_setOnMapHint => 'Tap the map where the repeater is.';

  @override
  String get repeater_features => 'Funkcje';

  @override
  String get repeater_packetForwarding => 'Przekierowanie pakietów';

  @override
  String get repeater_packetForwardingSubtitle =>
      'Włącz przekaźnik, aby przekazywać pakiety.';

  @override
  String get repeater_guestAccess => 'Dostęp dla gości';

  @override
  String get repeater_guestAccessSubtitle =>
      'Umożliw dostęp tylko do odczytu dla gości.';

  @override
  String get repeater_privacyMode => 'Tryb prywatności';

  @override
  String get repeater_privacyModeSubtitle =>
      'Ukryj imię/lokalizację w rozgłoszeniach';

  @override
  String get repeater_advertisementSettings => 'Ustawienia rozgłoszeń';

  @override
  String get repeater_localAdvertInterval => 'Interwał rozgłoszenia lokalnego';

  @override
  String repeater_localAdvertIntervalMinutes(int minutes) {
    return '$minutes minut';
  }

  @override
  String get repeater_floodAdvertInterval => 'Interwał rozgłoszenia zalewowego';

  @override
  String repeater_floodAdvertIntervalHours(int hours) {
    return '$hours godzin';
  }

  @override
  String get repeater_encryptedAdvertInterval =>
      'Interwał Zaszyfrowanego Rozgłoszenia';

  @override
  String get repeater_dangerZone => 'Strefa Zagrożeń';

  @override
  String get repeater_rebootRepeater => 'Zrestartuj Przekaźnik';

  @override
  String get repeater_rebootRepeaterSubtitle => 'Zrestartuj przekaźnik.';

  @override
  String get repeater_rebootRepeaterConfirm =>
      'Czy na pewno chcesz zrestartować ten przekaźnik?';

  @override
  String get repeater_radioChangeTitle => 'Zmienić ustawienia radia?';

  @override
  String get repeater_radioChangeBody =>
      'Zaczną działać po ponownym uruchomieniu przekaźnika. Potem to radio dotrze do niego tylko na tych samych ustawieniach.';

  @override
  String get repeater_regenerateIdentityKey => 'Wygeneruj klucz tożsamości';

  @override
  String get repeater_regenerateIdentityKeySubtitle =>
      'Wygeneruj nową parę kluczy publicznych/prywatnych';

  @override
  String get repeater_regenerateIdentityKeyConfirm =>
      'Zostanie wygenerowana nowa tożsamość dla przekaźnika. Kontynuować?';

  @override
  String get repeater_eraseFileSystem => 'Wyczyść System Plików';

  @override
  String get repeater_eraseFileSystemSubtitle =>
      'Sformatuj system plików przekaźnika';

  @override
  String get repeater_eraseFileSystemConfirm =>
      'OSTRZEŻENIE: To spowoduje usunięcie wszystkich danych z przekaźnika. Nie da się tego cofnąć!';

  @override
  String get repeater_eraseSerialOnly =>
      'Usunięcie jest dostępne tylko przez konsolę szeregową.';

  @override
  String repeater_commandSent(String command) {
    return 'Polecenie wysłane: $command';
  }

  @override
  String repeater_errorSendingCommand(String error) {
    return 'Błąd podczas wysyłania polecenia: $error';
  }

  @override
  String get repeater_confirm => 'Potwierdź';

  @override
  String get repeater_settingsSaved => 'Ustawienia zostały pomyślnie zapisane.';

  @override
  String repeater_errorSavingSettings(String error) {
    return 'Błąd zapisu ustawień: $error';
  }

  @override
  String get repeater_refreshBasicSettings => 'Odśwież Podstawowe Ustawienia';

  @override
  String get repeater_refreshRadioSettings => 'Odśwież ustawienia radia';

  @override
  String get repeater_refreshTxPower => 'Odśwież moc TX';

  @override
  String get repeater_refreshLocationSettings =>
      'Odśwież Ustawienia Lokalizacji';

  @override
  String get repeater_refreshPacketForwarding => 'Odśwież trasowanie pakietów';

  @override
  String get repeater_refreshGuestAccess => 'Odśwież dostęp gościa';

  @override
  String get repeater_refreshPrivacyMode => 'Odśwież Tryb Prywatności';

  @override
  String get repeater_refreshAdvertisementSettings =>
      'Odśwież ustawienia rozgłoszeń';

  @override
  String repeater_refreshed(String label) {
    return '$label odświeżone';
  }

  @override
  String repeater_errorRefreshing(String label) {
    return 'Błąd podczas odświeżania $label';
  }

  @override
  String get repeater_cliTitle => 'Przekaźnik CLI';

  @override
  String get repeater_debugNextCommand => 'Debug Następną Komendę';

  @override
  String get repeater_commandHelp => 'Pomoc';

  @override
  String get repeater_clearHistory => 'Wyczyść historię';

  @override
  String get repeater_noCommandsSent => 'Nie wysłano jeszcze żadnych poleceń';

  @override
  String get repeater_typeCommandOrUseQuick =>
      'Wprowadź polecenie poniżej lub użyj szybkich poleceń';

  @override
  String get repeater_enterCommandHint => 'Wprowadź polecenie...';

  @override
  String get repeater_previousCommand => 'Poprzednia komenda';

  @override
  String get repeater_nextCommand => 'Następna komenda';

  @override
  String get repeater_enterCommandFirst => 'Wprowadź najpierw polecenie';

  @override
  String get repeater_cliCommandFrameTitle => 'Ramka polecenia CLI';

  @override
  String repeater_cliCommandError(String error) {
    return 'Błąd: $error';
  }

  @override
  String get repeater_cliQuickGetName => 'Pobierz nazwę';

  @override
  String get repeater_cliQuickGetRadio => 'Pobierz radio';

  @override
  String get repeater_cliQuickGetTx => 'Pobierz TX';

  @override
  String get repeater_cliQuickNeighbors => 'Sąsiedzi';

  @override
  String get repeater_cliQuickVersion => 'Wersja';

  @override
  String get repeater_cliQuickAdvertise => 'Rozgłoś';

  @override
  String get repeater_cliQuickClock => 'Godzina';

  @override
  String get repeater_cliQuickClockSync => 'Synchronizacja zegara';

  @override
  String get repeater_cliQuickDiscovery => 'Odkryj Sąsiadów';

  @override
  String get repeater_cliQuickRepeatOn => 'Włącz przekazywanie';

  @override
  String get repeater_cliQuickRepeatOff => 'Wyłącz przekazywanie';

  @override
  String get repeater_cliHelpAdvert => 'Wysyła pakiet rozgłoszeniowy';

  @override
  String get repeater_cliHelpReboot =>
      'Zresetuj urządzenie. (Uwaga, może pojawić się \'Timeout\', co jest normalne)';

  @override
  String get repeater_cliHelpClock =>
      'Wyświetla aktualny czas zgodnie z zegarem urządzenia.';

  @override
  String get repeater_cliHelpPassword =>
      'Ustawia nowe hasło administratora dla urządzenia.';

  @override
  String get repeater_cliHelpVersion =>
      'Wyświetla wersję urządzenia i datę budowy oprogramowania.';

  @override
  String get repeater_cliHelpClearStats =>
      'Resetuje różne wskaźniki statystyk do zera.';

  @override
  String get repeater_cliHelpSetAf => 'Ustawia czynnik czasu powietrznego.';

  @override
  String get repeater_cliHelpSetRepeat =>
      'Włącza lub wyłącza rolę przekaźnika dla tego węzła.';

  @override
  String get repeater_cliHelpSetAllowReadOnly =>
      '(Serwer pokoju) Jeśli \'włączone\', to logowanie z pustym hasłem będzie dozwolone, ale nie można publikować w pokoju (tylko czytać).';

  @override
  String get repeater_cliHelpSetFloodMax =>
      'Ustawia maksymalną liczbę skoków pakietu zalewowego (jeśli >= max, pakiet nie jest przekierowywany)';

  @override
  String get repeater_cliHelpSetIntThresh =>
      'Ustawia Próg Interferencji (w dB). Domyślnie wynosi 14. Ustaw na 0, aby wyłączyć wykrywanie zakłóceń kanału.';

  @override
  String get repeater_cliHelpSetAgcResetInterval =>
      'Ustawia interwał do zresetowania automatycznego wzmocnienia (AGC). Ustaw na 0, aby wyłączyć.';

  @override
  String get repeater_cliHelpSetMultiAcks =>
      'Włącza lub wyłącza funkcję \'podwójnych potwierdzeń\'.';

  @override
  String get repeater_cliHelpSetAdvertInterval =>
      'Ustawia interwał timera w minutach do wysyłania pakietu rozgłoszenia lokalnego (bezpośredniego). Ustaw na 0, aby wyłączyć.';

  @override
  String get repeater_cliHelpSetFloodAdvertInterval =>
      'Ustawia interwał timera w godzinach do wysłania pakietu rozgłoszeniowego typu \"flood\". Ustaw na 0, aby wyłączyć.';

  @override
  String get repeater_cliHelpSetGuestPassword =>
      'Ustawia/aktualizuje hasło gościa. (dla przekaźników loginy gości mogą wysyłać żądanie \"Get Stats\")';

  @override
  String get repeater_cliHelpSetName => 'Ustawia nazwę rozgłoszenia.';

  @override
  String get repeater_cliHelpSetLat =>
      'Ustawia współrzędną geograficzną (w stopniach dziesiętnych) mapy rozgłoszeń.';

  @override
  String get repeater_cliHelpSetLon =>
      'Ustawia współrzędną długościową mapy rozgłoszeń. (stopnie dziesiętne)';

  @override
  String get repeater_cliHelpSetRadio =>
      'Ustawia nowe parametry radia i zapisuje je w preferencjach. Wymaga polecenia \"reboot\" do zastosowania.';

  @override
  String get repeater_cliHelpSetRxDelay =>
      'Ustawienia (eksperymentalne) bazowe (muszą być > 1, aby działać) do stosowania lekkiego opóźnienia dla odebranych pakietów, w oparciu o siłę sygnału/wynik. Ustaw na 0, aby wyłączyć.';

  @override
  String get repeater_cliHelpSetTxDelay =>
      'Ustawia czynnik mnożony przez czas utrzymania w trybie zalewowym dla pakietu oraz z wykorzystaniem losowego systemu slotów, aby opóźnić jego przesyłanie (zmniejszając prawdopodobieństwo kolizji).';

  @override
  String get repeater_cliHelpSetDirectTxDelay =>
      'Taki sam jak txdelay, ale dla stosowania losowej opóźnienia przy przekazywaniu pakietów w trybie bezpośrednim.';

  @override
  String get repeater_cliHelpSetBridgeEnabled => 'Włącz/Wyłącz mostek.';

  @override
  String get repeater_cliHelpSetBridgeDelay =>
      'Ustaw czas opóźnienia przed ponownym wysyłaniem pakietów.';

  @override
  String get repeater_cliHelpSetBridgeSource =>
      'Wybierz, czy most będzie ponownie transmitował otrzymywane pakiety, czy też wysyłane.';

  @override
  String get repeater_cliHelpSetBridgeBaud =>
      'Ustaw prędkość transmisji magistrali szeregowej dla mostów rs232.';

  @override
  String get repeater_cliHelpSetBridgeSecret =>
      'Ustaw sekret dla mostów ESPNOW.';

  @override
  String get repeater_cliHelpSetAdcMultiplier =>
      'Ustawia niestandardowy współczynnik do korekty zgłaszanego napięcia baterii (obsługa tylko na wybranych płytach).';

  @override
  String get repeater_cliHelpTempRadio =>
      'Ustawia tymczasowe parametry radia na podany czas trwania w minutach, a następnie powraca do oryginalnych parametrów radia. (nie zapisuje zmian w preferencjach).';

  @override
  String get repeater_cliHelpSetPerm =>
      'Modyfikuje ACL. Usuwa dopasowaną wpis (z prefiksem pubkey), jeśli \"permissions\" wynosi zero. Dodaje nowy wpis, jeśli pubkey-hex ma pełną długość i nie znajduje się obecnie w ACL. Aktualizuje wpis, dopasowując prefiks pubkey. Bit uprawnień zależy od roli firmware, ale dolne 2 bity to: 0 (Gość), 1 (tylko odczyt), 2 (odczyt i zapis), 3 (administrator).';

  @override
  String get repeater_cliHelpGetBridgeType =>
      'Pobiera typ mostka: brak, rs232, espnow';

  @override
  String get repeater_cliHelpLogStart =>
      'Rozpoczyna się logowanie pakietów do systemu plików.';

  @override
  String get repeater_cliHelpLogStop =>
      'Zatrzymuje logowanie pakietów do systemu plików.';

  @override
  String get repeater_cliHelpLogErase =>
      'Usuwa logi pakietów z systemu plików.';

  @override
  String get repeater_cliHelpNeighbors =>
      'Wyświetla listę innych węzłów przekaźnikowych usłyszanych przez rozgłoszenia zero-hop. Każda linia to: id-prefix-hex:timestamp:snr-times-4';

  @override
  String get repeater_cliHelpNeighborRemove =>
      'Usuwa pierwszy pasujący wpis (z prefiksem pubkey (hex)) z listy sąsiadów.';

  @override
  String get repeater_cliHelpRegionLoad =>
      'UWAGA: to jest specjalne wywołanie wielokomendowe. Każda następna komenda jest nazwą regionu (wcięta spacjami, aby wskazywać hierarchię nadrzędną, z minimum jedną spacją). Zakończona wysłaniem pustej linii/komendy.';

  @override
  String get repeater_cliHelpRegionGet =>
      'Wyszukuje region o podanej nazwie prefiksu (lub \"\" dla zakresu globalnego). Odpowiada \"-> region-name (parent-name) \'F\'\"';

  @override
  String get repeater_cliHelpRegionPut =>
      'Dodaje lub aktualizuje definicję regionu z podaną nazwą.';

  @override
  String get repeater_cliHelpRegionRemove =>
      'Usuwa definicję regionu o podanej nazwie. (musi się dokładnie zgadzać i nie może mieć podregionów).';

  @override
  String get repeater_cliHelpRegionAllowf =>
      'Ustawia uprawnienia \'F\' (zalewowe) dla podanego regionu. (\'\' dla zakresu globalnego/starszego)';

  @override
  String get repeater_cliHelpRegionDenyf =>
      'Usuwa uprawnienie \'F\' (zalewowe) dla podanej strefy. (ZALECANE: na tym etapie NIE zaleca się używania tego na globalnym/starszym zakresie!!).';

  @override
  String get repeater_cliHelpRegionHome =>
      'Odpowiada z aktualnej \'home\' region. (Uwaga: nie zostało jeszcze zastosowane, zarezerwowane na przyszłość).';

  @override
  String get repeater_cliHelpRegionHomeSet => 'Ustawia region \'domowe\'.';

  @override
  String get repeater_cliHelpRegionSave =>
      'Zapisuje listę/mapę regionów do pamięci.';

  @override
  String get repeater_cliHelpGps =>
      'Wyświetla status GPS. Jeśli GPS jest wyłączony, odpowiada tylko \"off\", jeśli jest włączony, odpowiada z \"on\", \"status\", \"fix\", liczbą satelitów.';

  @override
  String get repeater_cliHelpGpsOnOff => 'Włącza/wyłącza nawigację GPS.';

  @override
  String get repeater_cliHelpGpsSync =>
      'Synchronizuje czas węzła z zegarem GPS.';

  @override
  String get repeater_cliHelpGpsSetLoc =>
      'Ustawia pozycję węzła na współrzędne GPS i zapisuje preferencje.';

  @override
  String get repeater_cliHelpGpsAdvert =>
      'Udostępnia konfigurację rozgłoszeń lokalizacji węzła:\n- brak: nie uwzględniaj lokalizacji w rozgłoszeniach\n- udostępnia: udostępnia lokalizację GPS (z SensorManager)\n- ustawienia: rozgłaszaj lokalizację przechowywaną w ustawieniach';

  @override
  String get repeater_cliHelpGpsAdvertSet =>
      'Ustawia konfigurację rozgłoszeń lokalizacji.';

  @override
  String get repeater_cliHelpIntro =>
      'Stuknij polecenie, aby wstawić je do pola, a potem zastąp części w nawiasach klamrowych. Stuknij przycisk get, aby odczytać to ustawienie. To polecenia oprogramowania 1.18; starsze oprogramowanie może nie mieć ich wszystkich.';

  @override
  String get repeater_cliSectionRadio => 'Radio';

  @override
  String get repeater_cliSectionPower => 'Zasilanie';

  @override
  String get repeater_cliSectionRegions => 'Regiony';

  @override
  String get repeater_cliSectionSensors => 'Czujniki';

  @override
  String get repeater_cliSectionRoom => 'Serwer pokoju';

  @override
  String get repeater_cliHelpAdvertZeroHop =>
      'Wysyła rozgłoszenie, które słyszą tylko radia w bezpośrednim zasięgu. Przekaźniki nie przekazują go dalej.';

  @override
  String get repeater_cliHelpClockSync =>
      'Ustawia zegar urządzenia na czas Twojego telefonu. Zegar można przestawić tylko do przodu.';

  @override
  String get repeater_cliHelpTime =>
      'Ustawia zegar na czas Unix w sekundach. Zegar można przestawić tylko do przodu.';

  @override
  String get repeater_cliHelpBoard => 'Pokazuje producenta i model płytki.';

  @override
  String get repeater_cliHelpGetRole =>
      'Pokazuje rolę oprogramowania, np. przekaźnik lub serwer pokoju.';

  @override
  String get repeater_cliHelpGetPublicKey =>
      'Pokazuje klucz publiczny urządzenia.';

  @override
  String get repeater_cliHelpClkReboot =>
      'Cofa zegar do maja 2024 i uruchamia urządzenie ponownie. Użyj, gdy zegar się spieszy, a potem wykonaj clock sync.';

  @override
  String get repeater_cliHelpPowerOff =>
      'Wyłącza urządzenie do czasu naciśnięcia jego przycisku albo odłączenia i ponownego podłączenia zasilania. shutdown działa tak samo.';

  @override
  String get repeater_cliHelpStartOta =>
      'Uruchamia bezprzewodową aktualizację oprogramowania na płytkach, które ją obsługują. Odpowiedź podaje, jak się połączyć.';

  @override
  String get repeater_cliHelpRoomPost =>
      'Publikuje wiadomość w pokoju w imieniu samego serwera pokoju.';

  @override
  String get repeater_cliHelpGetFreq => 'Pokazuje częstotliwość radia w MHz.';

  @override
  String get repeater_cliHelpSetTxPower =>
      'Ustawia moc nadawania LoRa w dBm. Działa od razu.';

  @override
  String get repeater_cliHelpSetDutyCycle =>
      'Ustawia, jaką część czasu radio może poświęcić na nadawanie, w procentach. To współczynnik czasu nadawania w innych jednostkach.';

  @override
  String get repeater_cliHelpSetCad =>
      'Włącza lub wyłącza wykrywanie aktywności kanału: radio przed nadawaniem nasłuchuje innych sygnałów LoRa.';

  @override
  String get repeater_cliHelpSetRxGain =>
      'Włącza lub wyłącza zwiększone wzmocnienie odbioru w radiach, które je mają.';

  @override
  String get repeater_cliHelpSetExtraSf =>
      'Tylko radia LR2021: nasłuchuje też do trzech dodatkowych współczynników rozpraszania.';

  @override
  String get repeater_cliHelpSetOwnerInfo =>
      'Ustawia dane właściciela, które urządzenie podaje na zapytanie razem ze swoją nazwą i wersją. Użyj | jako nowej linii.';

  @override
  String get repeater_cliHelpSetFloodMaxUnscoped =>
      'Jak flood.max, ale dla pakietów zalewowych wysłanych bez regionu.';

  @override
  String get repeater_cliHelpSetFloodMaxAdvert =>
      'Jak flood.max, ale dla rozgłoszeń. Domyślnie 8.';

  @override
  String get repeater_cliHelpSetLoopDetect =>
      'Ustawia, jak rygorystycznie przekaźnik odrzuca pakiety zalewowe krążące w pętli. Domyślnie minimal.';

  @override
  String get repeater_cliHelpSetPathHashMode =>
      'Ustawia, ile bajtów każdy skok dodaje do ścieżki pakietu: 0 to 1 bajt, 1 to 2 bajty, 2 to 3 bajty.';

  @override
  String get repeater_cliHelpSetPrvKey =>
      'Zastępuje tożsamość urządzenia tym kluczem prywatnym. Uruchom ponownie, aby zastosować. Stara tożsamość przepadnie, chyba że zapisano jej klucz.';

  @override
  String get repeater_cliHelpPower =>
      'Pokazuje napięcie baterii oraz to, czy podłączone jest zasilanie z USB, słoneczne lub inne zewnętrzne.';

  @override
  String get repeater_cliHelpPowerSaving =>
      'Pokazuje, czy oszczędzanie energii jest włączone.';

  @override
  String get repeater_cliHelpPowerSavingSet =>
      'Włącza lub wyłącza oszczędzanie energii. Płytki nRF52 zaczynają oszczędzać od razu, płytki ESP32 po 2 minutach.';

  @override
  String get repeater_cliHelpGetPwrmgtSupport =>
      'Pokazuje, czy płytka ma zarządzanie zasilaniem.';

  @override
  String get repeater_cliHelpGetPwrmgtSource =>
      'Pokazuje, czy urządzenie działa na zasilaniu zewnętrznym, czy na baterii.';

  @override
  String get repeater_cliHelpGetPwrmgtBootReason =>
      'Pokazuje, dlaczego urządzenie ostatnio się uruchomiło i dlaczego ostatnio się wyłączyło.';

  @override
  String get repeater_cliHelpGetPwrmgtBootMv =>
      'Pokazuje napięcie baterii przy ostatnim uruchomieniu urządzenia.';

  @override
  String get repeater_cliHelpGetBootloaderVer =>
      'Pokazuje wersję bootloadera na płytkach nRF52.';

  @override
  String get repeater_cliHelpDiscoverNeighbors =>
      'Prosi pobliskie przekaźniki o odpowiedź, aby wypełnić listę sąsiadów.';

  @override
  String get repeater_cliHelpRegions =>
      'Wyświetla regiony i to, w których z nich dozwolony jest zalew (F).';

  @override
  String get repeater_cliHelpRegionDef =>
      'Dodaje regiony jednym poleceniem: każda nazwa trafia pod poprzednią. Napisz name|parent, aby zamiast tego umieścić następną nazwę pod tym regionem nadrzędnym.';

  @override
  String get repeater_cliHelpRegionList =>
      'Wyświetla regiony, w których zalew jest dozwolony (allowed) albo nie (denied).';

  @override
  String get repeater_cliHelpRegionDefault =>
      'Pokazuje domyślny region: ten, w którym wychodzą własne pakiety zalewowe tego urządzenia.';

  @override
  String get repeater_cliHelpRegionDefaultSet =>
      'Ustawia domyślny region albo <null>, by nie było żadnego. Nowa nazwa zostaje dodana jako region. Zapisywane od razu.';

  @override
  String get repeater_cliHelpGpsDiag =>
      'Pokazuje szczegóły GPS pomocne w szukaniu problemów.';

  @override
  String get repeater_cliHelpSensorList =>
      'Wyświetla ustawienia czujników płytki. Dodaj liczbę, aby zacząć dalej na liście.';

  @override
  String get repeater_cliHelpSensorGet => 'Pokazuje jedno ustawienie czujnika.';

  @override
  String get repeater_cliHelpSensorSet => 'Zmienia jedno ustawienie czujnika.';

  @override
  String get repeater_cliHelpSetBridgeChannel =>
      'Ustawia kanał Wi-Fi dla mostów ESP-NOW.';

  @override
  String get repeater_commandsListTitle => 'Lista poleceń';

  @override
  String get repeater_commandsListNote =>
      'UWAGA: dla różnych poleceń \"set ...\" istnieje również polecenie \"get ...\".';

  @override
  String get repeater_general => 'Ogólne';

  @override
  String get repeater_settingsCategory => 'Ustawienia';

  @override
  String get repeater_bridge => 'Most';

  @override
  String get repeater_logging => 'Rejestrowanie';

  @override
  String get repeater_neighborsRepeaterOnly => 'Sąsiedzi (tylko przekaźnik)';

  @override
  String get repeater_regionNote =>
      'Wprowadzono komendy regionalne w celu zarządzania definicjami i uprawnieniami regionów.';

  @override
  String get repeater_gpsManagement => 'Zarządzanie GPS';

  @override
  String get repeater_gpsNote =>
      'Polecenie GPS zostało wprowadzone w celu zarządzania tematami związanymi z lokalizacją.';

  @override
  String get telemetry_requestTimeout =>
      'Przekroczono czas oczekiwania na telemetrię.';

  @override
  String telemetry_errorLoading(String error) {
    return 'Błąd podczas ładowania telemetrii: $error';
  }

  @override
  String get telemetry_noData => 'Brak dostępnych danych telemetrycznych.';

  @override
  String telemetry_updated(String time) {
    return 'Zaktualizowano $time';
  }

  @override
  String get telemetry_thisRepeater => 'Ten przekaźnik';

  @override
  String telemetry_sensor(int channel) {
    return 'Czujnik $channel';
  }

  @override
  String get telemetry_humidityLabel => 'Wilgotność';

  @override
  String get telemetry_pressureLabel => 'Ciśnienie';

  @override
  String get telemetry_lightLabel => 'Światło';

  @override
  String get telemetry_batteryLabel => 'Bateria';

  @override
  String get telemetry_voltageLabel => 'Napięcie';

  @override
  String get telemetry_mcuTemperatureLabel => 'Temperatura MCU';

  @override
  String get telemetry_temperatureLabel => 'Temperatura';

  @override
  String get telemetry_currentLabel => 'Prąd';

  @override
  String telemetry_voltageValue(String volts) {
    return '${volts}V';
  }

  @override
  String telemetry_currentValue(String amps) {
    return '${amps}A';
  }

  @override
  String telemetry_temperatureValue(String celsius, String fahrenheit) {
    return '$celsius°C / $fahrenheit°F';
  }

  @override
  String get neighbors_receivedData => 'Otrzymano dane sąsiedztwa';

  @override
  String get neighbors_requestTimedOut =>
      'Sąsiedzi proszą o wyłączenie timingu.';

  @override
  String neighbors_errorLoading(String error) {
    return 'Błąd podczas ładowania sąsiadów: $error';
  }

  @override
  String get neighbors_repeatersNeighbors => 'Sąsiedzi przekaźników';

  @override
  String get neighbors_noData => 'Brak danych dotyczących sąsiadów.';

  @override
  String neighbors_unknownContact(String pubkey) {
    return 'Nieznana $pubkey';
  }

  @override
  String neighbors_heardAgo(String time) {
    return 'Usłyszano: $time temu';
  }

  @override
  String get channelPath_title => 'Ścieżka pakietu';

  @override
  String get channelPath_viewMap => 'Wyświetl mapę';

  @override
  String get channelPath_otherObservedPaths => 'Inne zaobserwowane ścieżki';

  @override
  String get channelPath_repeaterHops => 'Skoki przekaźników';

  @override
  String get channelPath_noHopDetails =>
      'Szczegóły dotyczące tego pakietu nie zostały podane.';

  @override
  String get channelPath_messageDetails => 'Szczegóły wiadomości';

  @override
  String get channelPath_senderLabel => 'Nadawca';

  @override
  String get channelPath_timeLabel => 'Czas';

  @override
  String get channelPath_repeatsLabel => 'Powtórzenia';

  @override
  String channelPath_pathLabel(int index) {
    return 'Ścieżka $index';
  }

  @override
  String get channelPath_observedLabel => 'Obserwowane';

  @override
  String channelPath_observedPathTitle(int index, String hops) {
    return 'Obserwowana ścieżka $index • $hops';
  }

  @override
  String get channelPath_noLocationData => 'Brak danych lokalizacyjnych';

  @override
  String get channelPath_unknownPath => 'Nieznane';

  @override
  String get channelPath_floodPath => 'Zalew';

  @override
  String get channelPath_directPath => 'Bezpośrednio';

  @override
  String chat_meshTraxBytesLeft(int count) {
    return 'pozostało: $count';
  }

  @override
  String get chat_meshTraxTooLong =>
      'Za długa na MeshTrax: pójdzie jako standardowa wiadomość';

  @override
  String get chat_standardMode => 'Standard';

  @override
  String get chat_switchToStandard =>
      'Wysyłaj standardowe wiadomości do tego kontaktu';

  @override
  String get chat_switchToMeshTrax =>
      'Wysyłaj wiadomości MeshTrax do tego kontaktu';

  @override
  String get chat_sentStandard => 'Standardowa wiadomość';

  @override
  String channelPath_pickedUpOnItsWay(String hops) {
    return 'Odebrane po drodze, pozostało: $hops';
  }

  @override
  String channelPath_observedZeroOf(int total) {
    return '0 z $total skoków';
  }

  @override
  String channelPath_observedSomeOf(int observed, int total) {
    return '$observed z $total skoków';
  }

  @override
  String get channelPath_mapTitle => 'Mapa ścieżek';

  @override
  String get channelPath_noRepeaterLocations =>
      'Brak dostępnych lokalizacji przekaźników dla tej ścieżki.';

  @override
  String channelPath_primaryPath(int index) {
    return 'Ścieżka $index (Główna)';
  }

  @override
  String get channelPath_pathLabelTitle => 'Ścieżka';

  @override
  String get channelPath_observedPathHeader => 'Obserwowana ścieżka';

  @override
  String channelPath_selectedPathLabel(String label, String prefixes) {
    return '$label • $prefixes';
  }

  @override
  String get channelPath_noHopDetailsAvailable =>
      'Brak dostępnych szczegółów hopa dla tego pakietu.';

  @override
  String get channelPath_unknownRepeater => 'Nieznany Przekaźnik';

  @override
  String get community_title => 'Społeczność';

  @override
  String get community_create => 'Utwórz Społeczność';

  @override
  String get community_createDesc =>
      'Utwórz nową społeczność i udostępnij za pomocą kodu QR.';

  @override
  String get community_join => 'Dołącz';

  @override
  String get community_joinTitle => 'Dołącz do społeczności';

  @override
  String community_joinConfirmation(String name) {
    return 'Czy chcesz dołączyć do społeczności \"$name\"?';
  }

  @override
  String get community_scanQr => 'Skanuj QR kod społeczności';

  @override
  String get community_scanInstructions =>
      'Skieruj kamerę w kierunku kodu QR społeczności.';

  @override
  String get community_showQr => 'Pokaż kod QR';

  @override
  String get community_publicChannel => 'Społeczność Publiczna';

  @override
  String get community_hashtagChannel => 'Hashtag Społeczności';

  @override
  String get community_name => 'Nazwa Społeczności';

  @override
  String get community_enterName => 'Wprowadź nazwę społeczności';

  @override
  String community_created(String name) {
    return 'Społeczność \"$name\" została utworzona';
  }

  @override
  String community_joined(String name) {
    return 'Dołączył do społeczności \"$name\"';
  }

  @override
  String get community_qrTitle => 'Dziel się Społecznością';

  @override
  String community_qrInstructions(String name) {
    return 'Skanuj ten kod QR, aby dołączyć $name';
  }

  @override
  String get community_hashtagPrivacyHint =>
      'Kanały hashtagowe społeczności są dostępne tylko dla członków społeczności';

  @override
  String get community_invalidQrCode => 'Nieprawidłowy kod QR społeczności.';

  @override
  String get community_alreadyMember => 'Już jesteś członkiem.';

  @override
  String community_alreadyMemberMessage(String name) {
    return 'Jesteś już członkiem \"$name\".';
  }

  @override
  String get community_addPublicChannel => 'Dodaj Kanał Publiczny Społeczności';

  @override
  String get community_addPublicChannelHint =>
      'Automatycznie dodaj kanał publiczny dla tej społeczności.';

  @override
  String get community_noCommunities =>
      'Nie dołączono jeszcze żadnych społeczności.';

  @override
  String get community_scanOrCreate =>
      'Skanuj kod QR lub utwórz społeczność, aby zacząć.';

  @override
  String get community_manageCommunities => 'Zarządzaj Grupami';

  @override
  String get community_delete => 'Opuszczenie Społeczności';

  @override
  String community_deleteConfirm(String name) {
    return 'Opuścić \"$name\"?';
  }

  @override
  String community_deleteChannelsWarning(int count) {
    return 'Spowoduje to również usunięcie $count kanału/kanałów i ich wiadomości.';
  }

  @override
  String community_deleted(String name) {
    return 'Opuszczono społeczność \"$name\"';
  }

  @override
  String get community_regenerateSecret => 'Zregeneruj sekret';

  @override
  String community_regenerateSecretConfirm(String name) {
    return 'Regeneruj tajny klucz dla \"$name\"? Wszyscy członkowie będą musieli zeskanować nowy kod QR, aby kontynuować komunikację.';
  }

  @override
  String get community_regenerate => 'Zregeneruj';

  @override
  String community_secretRegenerated(String name) {
    return 'Hasło ponownie wygenerowane dla \"$name\"';
  }

  @override
  String get community_updateSecret => 'Zaktualizuj tajny klucz';

  @override
  String community_secretUpdated(String name) {
    return 'Hasło zaktualizowane dla \"$name\"';
  }

  @override
  String community_scanToUpdateSecret(String name) {
    return 'Skanuj nowy kod QR, aby zaktualizować sekret dla \"$name\"';
  }

  @override
  String get community_addHashtagChannel => 'Dodaj hashtag społeczności';

  @override
  String get community_addHashtagChannelDesc =>
      'Dodaj kanał z hashtagiem dla tej społeczności';

  @override
  String get community_selectCommunity => 'Wybierz społeczność';

  @override
  String get community_regularHashtag => 'Hashtag regular';

  @override
  String get community_regularHashtagDesc =>
      'Publiczny hashtag (każdy może dołączyć)';

  @override
  String get community_communityHashtag => 'Hashtag Społeczności';

  @override
  String get community_communityHashtagDesc =>
      'Dostępne tylko dla członków społeczności';

  @override
  String community_forCommunity(String name) {
    return 'Dla $name';
  }

  @override
  String get listFilter_tooltip => 'Filtruj i sortuj';

  @override
  String get listFilter_sortBy => 'Sortuj po';

  @override
  String get listFilter_latestMessages => 'Najnowsze wiadomości';

  @override
  String get listFilter_heardRecently => 'Słyszano niedawno';

  @override
  String get listFilter_az => 'A-Z';

  @override
  String get listFilter_filters => 'Filtry';

  @override
  String get listFilter_source => 'Źródło';

  @override
  String get listFilter_saved => 'Zapisane';

  @override
  String get listFilter_discovered => 'Odkryte';

  @override
  String get listFilter_all => 'Wszystko';

  @override
  String get listFilter_favorites => 'Ulubione';

  @override
  String get listFilter_addToFavorites => 'Dodaj do ulubionych';

  @override
  String get listFilter_removeFromFavorites => 'Usuń z ulubionych';

  @override
  String get listFilter_users => 'Użytkownicy';

  @override
  String get listFilter_repeaters => 'Przekaźniki';

  @override
  String get listFilter_roomServers => 'Serwery pokoju';

  @override
  String get listFilter_unreadOnly => 'Tylko nieprzeczytane';

  @override
  String get listFilter_newGroup => 'Nowa grupa';

  @override
  String get pathTrace_you => 'Ty';

  @override
  String get pathTrace_failed => 'Śledzenie ścieżki nie powiodło się.';

  @override
  String get pathTrace_notAvailable => 'Ścieżka śledzenia niedostępna.';

  @override
  String get pathTrace_refreshTooltip => 'Odśwież ścieżkę.';

  @override
  String get pathTrace_someHopsNoLocation =>
      'Jeden lub więcej z chmieli nie ma określonej lokalizacji!';

  @override
  String get pathTrace_clearTooltip => 'Wyczyść ścieżkę';

  @override
  String get pathTrace_tapDestination =>
      'Stuknij przekaźnik, do którego chcesz dotrzeć.';

  @override
  String get pathTrace_pathfinderPicked =>
      'Pathfinder wybrał trasę. Stuknij Śledź, aby ją sprawdzić.';

  @override
  String get pathTrace_pickWay => 'Stuknij lub wpisz przekaźniki po kolei.';

  @override
  String get pathTrace_pickNext =>
      'Stuknij lub wpisz następny przekaźnik albo stuknij Śledź.';

  @override
  String pathTrace_noWayToPick(String name) {
    return 'Pathfinder nie zna jeszcze trasy do $name. Stuknij lub wpisz przekaźniki po kolei.';
  }

  @override
  String get pathTrace_to => 'Do';

  @override
  String get pathTrace_out => 'Tam';

  @override
  String get pathTrace_back => 'Z powrotem';

  @override
  String get pathTrace_backIsGuess =>
      'Z powrotem tą samą trasą: trasa powrotna nie jest jeszcze znana.';

  @override
  String pathTrace_pathfinderWay(int n) {
    return 'Trasa $n Pathfindera';
  }

  @override
  String pathTrace_likely(int percent) {
    return '$percent% szans';
  }

  @override
  String pathTrace_outByWay(int n, int count) {
    return 'Tam trasą $n z $count';
  }

  @override
  String pathTrace_backByWay(int n, int count) {
    return 'Z powrotem trasą $n z $count';
  }

  @override
  String get pathTrace_otherWays => 'Inne trasy';

  @override
  String get pathTrace_trace => 'Śledź';

  @override
  String get pathTrace_chooseMyself => 'Wybierz trasę samodzielnie';

  @override
  String get pathTrace_letPathfinder => 'Niech wybierze Pathfinder';

  @override
  String pathTrace_noWayShort(String name) {
    return 'Pathfinder nie zna jeszcze trasy do $name.';
  }

  @override
  String customPath_to(String name) {
    return 'Do $name';
  }

  @override
  String customPath_full(int n) {
    return 'Ścieżka mieści najwyżej $n przekaźników.';
  }

  @override
  String get repeaterBox_label => 'Dodaj po kodzie lub nazwie';

  @override
  String repeaterBox_codeLength(int chars) {
    return 'Liczba znaków w kodzie: $chars.';
  }

  @override
  String get repeaterBox_noSuchName => 'Żaden przekaźnik nie ma takiej nazwy.';

  @override
  String repeaterBox_codeUnknown(String code) {
    return 'Żaden kontakt nie ma kodu $code. + i tak go doda.';
  }

  @override
  String get pathTrace_backSameWay => 'Powrót tą samą trasą';

  @override
  String get pathTrace_levelStrong => 'Silny';

  @override
  String get pathTrace_levelGood => 'Dobry';

  @override
  String get pathTrace_levelFair => 'Średni';

  @override
  String get pathTrace_levelWeak => 'Słaby';

  @override
  String get pathTrace_levelVeryWeak => 'Kiepski';

  @override
  String get pathTrace_waiting => 'Wysłano. Oczekiwanie na powrót.';

  @override
  String get pathTrace_notSent => 'Nie wysłano';

  @override
  String get pathTrace_showOnMap => 'Pokaż na mapie';

  @override
  String get repeaterPing_pinging => 'Pingowanie…';

  @override
  String get repeaterPing_again => 'Pinguj ponownie';

  @override
  String pathTrace_notSentWidth(int width) {
    return 'Śledzenie wymaga 1- lub 2-bajtowych kodów przekaźników. Ta trasa jest zapisana kodami $width-bajtowymi.';
  }

  @override
  String get pathTrace_notSentRefused => 'Radio nie przyjęło śledzenia.';

  @override
  String get pathTrace_notSentOffline => 'Brak połączenia z radiem.';

  @override
  String get pathTrace_tracing => 'Śledzenie…';

  @override
  String pathTrace_tryOf(int n, int total) {
    return 'Próba $n z $total';
  }

  @override
  String get pathTrace_tryingAgain => 'Ponowna próba';

  @override
  String get pathTrace_noAnswerSoFar =>
      'Jeszcze brak odpowiedzi. Każdy przekaźnik wysyła śledzenie tylko raz, więc wystarczy jedna chwila zajętego kanału, by przepadło.';

  @override
  String get pathTrace_reached => 'Dotarło';

  @override
  String get pathTrace_noAnswer => 'Brak odpowiedzi';

  @override
  String pathTrace_tookFirstTry(String seconds) {
    return '$seconds s · pierwsza próba';
  }

  @override
  String pathTrace_tookTry(String seconds, int n) {
    return '$seconds s · próba $n';
  }

  @override
  String get pathTrace_cameLate => 'Wróciło już po zakończeniu prób.';

  @override
  String pathTrace_triesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n próby',
      many: '$n prób',
      few: '$n próby',
      one: '1 próba',
    );
    return '$_temp0';
  }

  @override
  String get pathTrace_thereAndBack => 'Tam i z powrotem.';

  @override
  String pathTrace_weakestLink(String from, String to) {
    return 'Najsłabsze połączenie: $from – $to.';
  }

  @override
  String get pathTrace_didNotComeBack => 'Śledzenie nie wróciło.';

  @override
  String get pathTrace_didNotComeBackEither =>
      'Śledzenie nie wróciło, również drugą najlepszą trasą Pathfindera.';

  @override
  String get pathTrace_again => 'Śledź ponownie';

  @override
  String get pathTrace_changeWay => 'Zmień trasę';

  @override
  String get contacts_pathTrace => 'Śledzenie Ścieżek';

  @override
  String get contacts_ping => 'Pingować';

  @override
  String get contacts_showOnMap => 'Pokaż na mapie';

  @override
  String get contacts_repeaterPathTrace => 'Śledzenie ścieżki do przekaźnika';

  @override
  String get contacts_repeaterPing => 'Ping przekaźnika';

  @override
  String get contacts_roomPathTrace =>
      'Śledzenie ścieżki do serwera pokojowego';

  @override
  String get contacts_roomPing => 'Pinguj serwer pokoju';

  @override
  String get contacts_chatTraceRoute => 'Śledź trasę promienia';

  @override
  String contacts_pathTraceTo(String name) {
    return 'Śledź trasę do $name';
  }

  @override
  String get contacts_clipboardEmpty => 'Schowek jest pusty.';

  @override
  String get contacts_invalidAdvertFormat => 'Nieprawidłowe dane kontaktowe';

  @override
  String get contacts_contactImported => 'Kontakt został zaimportowany.';

  @override
  String get contacts_contactImportFailed =>
      'Kontakt nie został zaimportowany.';

  @override
  String contacts_alreadyInContacts(String name) {
    return '$name jest już w Twoich kontaktach.';
  }

  @override
  String get contacts_zeroHopAdvert => 'Rozgłoszenie zero-hop';

  @override
  String get contacts_floodAdvert => 'Rozgłoszenie zalewowe';

  @override
  String get contacts_copyAdvertToClipboard => 'Kopiuj rozgłoszenie do schowka';

  @override
  String get contacts_addContactFromClipboard => 'Dodaj kontakt z schowka';

  @override
  String get contacts_ShareContactZeroHop =>
      'Udostępnij kontakt przez rozgłoszenie';

  @override
  String get contacts_shareByAdvertFailed =>
      'Radio nie mogło udostępnić tego kontaktu. Najpierw musi usłyszeć jego rozgłoszenie.';

  @override
  String get contacts_zeroHopContactAdvertSent =>
      'Wysłano kontakt przez rozgłoszenie.';

  @override
  String get contacts_zeroHopContactAdvertFailed =>
      'Nie udało się wysłać kontaktu.';

  @override
  String get contacts_contactAdvertCopyFailed =>
      'Kopiowanie rozgłoszenia do schowka nie powiodło się.';

  @override
  String get contacts_addContact => 'Dodaj kontakt';

  @override
  String get notification_activityTitle => 'Aktywność MeshCore';

  @override
  String notification_messagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'wiadomości',
      many: 'wiadomości',
      few: 'wiadomości',
      one: 'wiadomość',
    );
    return '$count $_temp0';
  }

  @override
  String notification_channelMessagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'wiadomości kanału',
      many: 'wiadomości kanału',
      few: 'wiadomości kanału',
      one: 'wiadomość kanału',
    );
    return '$count $_temp0';
  }

  @override
  String notification_newNodesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'nowych węzłów',
      many: 'nowych węzłów',
      few: 'nowe węzły',
      one: 'nowy węzeł',
    );
    return '$count $_temp0';
  }

  @override
  String notification_newTypeDiscovered(String contactType) {
    return 'Nowy $contactType wykryty';
  }

  @override
  String get notification_receivedNewMessage => 'Otrzymano nową wiadomość';

  @override
  String get settings_gpxExportRepeaters =>
      'Eksportuj przekaźniki / roomservery do GPX';

  @override
  String get settings_gpxExportRepeatersSubtitle =>
      'Eksportuje przekaźniki / roomservery z lokalizacją do pliku GPX.';

  @override
  String get settings_gpxExportContacts => 'Eksportuj towarzyszy do GPX';

  @override
  String get settings_gpxExportContactsSubtitle =>
      'Eksportuje towarzyszy z lokalizacją do pliku GPX.';

  @override
  String get settings_gpxExportAll => 'Eksportuj wszystkie kontakty do GPX';

  @override
  String get settings_gpxExportAllSubtitle =>
      'Eksportuje wszystkie kontakty z lokalizacją do pliku GPX.';

  @override
  String get settings_gpxExportSuccess => 'Pomyślnie wyeksportowano plik GPX.';

  @override
  String get settings_gpxExportNoContacts =>
      'Brak kontaktów do wyeksportowania.';

  @override
  String get settings_gpxExportNotAvailable =>
      'Nie obsługiwane na Twoim urządzeniu/systemie operacyjnym';

  @override
  String get settings_gpxExportError => 'Wystąpił błąd podczas eksportowania.';

  @override
  String get settings_gpxExportRepeatersRoom =>
      'Lokalizacje przekaźników i roomserverów';

  @override
  String get settings_gpxExportChat => 'Lokalizacje towarzyszy';

  @override
  String get settings_gpxExportAllContacts => 'Wszystkie lokalizacje kontaktów';

  @override
  String get settings_gpxExportShareText =>
      'Dane mapy wyeksportowane z MeshTrax';

  @override
  String get settings_gpxExportShareSubject =>
      'Eksport danych mapy GPX MeshTrax';

  @override
  String get snrIndicator_nearByRepeaters => 'Pobliskie przekaźniki';

  @override
  String get channelLoad_title => 'Obciążenie kanału przy tym radiu';

  @override
  String get channelLoad_measuring => 'Pomiar, około 2 minut...';

  @override
  String channelLoad_figure(int busy, int errors) {
    return '$busy% zajętości · $errors% błędów';
  }

  @override
  String channelLoad_minutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get nearbyHelp_tooltip => 'O tej liście';

  @override
  String get nearbyHelp_intro =>
      'Przekaźniki, które Twoje radio słyszy bezpośrednio, i te z nich, które słyszą Ciebie. Twoje wiadomości wchodzą do sieci przez jeden z nich.';

  @override
  String get nearbyHelp_discoverHead => 'Discover';

  @override
  String get nearbyHelp_discover =>
      'Prosi każdy przekaźnik w zasięgu o odpowiedź. Te, które odpowiedzą, słyszą Cię w tej chwili. Przekaźnik odpowiada najwyżej 4 razy na 2 minuty.';

  @override
  String get nearbyHelp_listHead => 'Lista';

  @override
  String get nearbyHelp_answered =>
      'Odpowiedział na ostatnie Discover: słyszy Cię.';

  @override
  String get nearbyHelp_answeredBefore =>
      'Odpowiedział na wcześniejsze Discover, nie na ostatnie.';

  @override
  String get nearbyHelp_heardOnly =>
      'Tylko słyszany: Twoje radio go słyszy, ale on nie odpowiedział.';

  @override
  String get nearbyHelp_shared =>
      'Usłyszany po krótkim kodzie, który ma kilka kontaktów. Nazwa kursywą należy do najbliższego z nich. Stuknij wiersz, aby zobaczyć wszystkie.';

  @override
  String get nearbyHelp_location => 'Jego lokalizacja jest znana.';

  @override
  String get nearbyHelp_regions =>
      'Regiony, które przekazuje dalej, sprawdzane po Discover uruchomionym przez Ciebie.';

  @override
  String get nearbyHelp_up =>
      'W górę: jak dobrze Cię słyszał. SNR w dB, im wyżej, tym lepiej.';

  @override
  String get nearbyHelp_down =>
      'W dół: jak dobrze Ty go słyszysz. SNR w dB, im wyżej, tym lepiej.';

  @override
  String get nearbyHelp_tap =>
      'Stuknij przekaźnik, aby się do niego zalogować.';

  @override
  String get channelLoad_helpTitle => 'Obciążenie kanału';

  @override
  String get channelLoad_helpBusy =>
      'Zajętość to część czasu, w której to radio słyszy, że kanał jest używany.';

  @override
  String get channelLoad_helpTick =>
      'Pasek pokazuje ostatnie 5 minut. Kreska w poprzek pokazuje ostatnią godzinę.';

  @override
  String get channelLoad_helpLimit =>
      'Radia w sieci mesh nie czekają na swoją kolej, więc pakiety zaczynają się zderzać na długo przed zapełnieniem kanału. Powyżej 25% sieć zwalnia. Powyżej 40% wiele wiadomości ginie.';

  @override
  String get channelLoad_helpErrors =>
      'Błędy to pakiety, które to radio usłyszało, ale nie mogło odczytać, głównie przez kolizje lub słabe sygnały.';

  @override
  String get channelLoad_helpHere =>
      'Wszystko to jest widok z Twojego radia, z miejsca, w którym jest teraz. Miejsce ma znaczenie: przenieś je, a lista i obciążenie się zmienią. Przekaźnik na wzgórzu słyszy więcej sieci i może być dużo bardziej obciążony.';

  @override
  String get snrIndicator_lastSeen => 'Ostatnio widziany';

  @override
  String get contactsSettings_title => 'Ustawienia kontaktów';

  @override
  String get contactsSettings_autoAddTitle => 'Automatyczne odnajdywanie';

  @override
  String get contactsSettings_otherTitle =>
      'Inne ustawienia związane z kontaktami';

  @override
  String get contactsSettings_autoAddUsersTitle =>
      'Automatycznie dodaj użytkowników';

  @override
  String get contactsSettings_autoAddUsersSubtitle =>
      'Pozwól towarzyszowi automatycznie dodawać znalezione użytkowników.';

  @override
  String get contactsSettings_autoAddRepeatersTitle =>
      'Automatyczne dodawanie przekaźników';

  @override
  String get contactsSettings_autoAddRepeatersSubtitle =>
      'Zezwól towarzyszowi na automatyczne dodawanie odkrytych przekaźników.';

  @override
  String get contactsSettings_autoAddRoomServersTitle =>
      'Automatycznie dodaj roomservery';

  @override
  String get contactsSettings_autoAddRoomServersSubtitle =>
      'Zezwól towarzyszowi na automatyczne dodawanie znalezionych roomserverów.';

  @override
  String get contactsSettings_autoAddSensorsTitle =>
      'Automatycznie dodaj czujniki';

  @override
  String get contactsSettings_autoAddSensorsSubtitle =>
      'Zezwól towarzyszowi na automatyczne dodawanie wykrytych czujników.';

  @override
  String get contactsSettings_overwriteOldestTitle => 'Nadpisz najstarszy';

  @override
  String get contactsSettings_overwriteOldestSubtitle =>
      'Gdy lista kontaktów jest pełna, najstarszy nieulubiony kontakt zostanie zastąpiony.';

  @override
  String get discoveredContacts_Title => 'Odkryte Kontakty';

  @override
  String get discoveredContacts_noMatching => 'Brak pasujących kontaktów';

  @override
  String get listFilter_searchHint => 'Szukaj...';

  @override
  String get discoveredContacts_searchHint => 'Wyszukaj odkryte kontakty';

  @override
  String get discoveredContacts_contactAdded => 'Kontakt dodany';

  @override
  String get discoveredContacts_addContact => 'Dodaj kontakt';

  @override
  String get discoveredContacts_deleteContact => 'Usuń kontakt';

  @override
  String get discoveredContacts_deleteContactAll => 'Usuń odkryte kontakty';

  @override
  String get discoveredContacts_deleteContactAllContent =>
      'Czy na pewno chcesz usunąć wszystkie znalezione kontakty?';

  @override
  String get chat_sendCooldown =>
      'Prosimy o chwilowe oczekiwanie przed ponownym wysłaniem.';

  @override
  String get chat_notConnected =>
      'Brak połączenia z radiem. Wiadomość nie została wysłana.';

  @override
  String get appSettings_jumpToOldestUnread =>
      'Przejdź do najstarszego nieodczytanej wiadomości';

  @override
  String get appSettings_jumpToOldestUnreadSubtitle =>
      'Przy otwieraniu czatu z nieodczytanymi wiadomościami, przewijaj, aby przejść do pierwszej nieodczytanej wiadomości, zamiast do najnowszej.';

  @override
  String get appSettings_languageHu => 'Węgierski';

  @override
  String get appSettings_languageJa => 'Japoński';

  @override
  String get appSettings_languageKo => 'Koreański';

  @override
  String get radioStats_screenTitle => 'Statystyki radiowe';

  @override
  String get radioStats_notConnected =>
      'Połącz się z urządzeniem, aby wyświetlić statystyki radiowe.';

  @override
  String get radioStats_firmwareTooOld =>
      'Statystyki radiowe wymagają towarzyszącej oprogramowania w wersji 8 lub nowszej.';

  @override
  String get radioStats_waiting => 'Czekam na dane…';

  @override
  String radioStats_noiseFloor(int noiseDbm) {
    return 'Poziom szumów: $noiseDbm dBm';
  }

  @override
  String radioStats_lastRssi(int rssiDbm) {
    return 'Ostatni poziom RSSI: $rssiDbm dBm';
  }

  @override
  String radioStats_lastSnr(String snr) {
    return 'Ostatni poziom SNR: $snr dB';
  }

  @override
  String radioStats_txAir(int seconds) {
    return 'Czas emisji w stacji TX (całkowity): $seconds s';
  }

  @override
  String radioStats_rxAir(int seconds) {
    return 'Czas wykorzystania kanału RX (całkowity): $seconds s';
  }

  @override
  String get radioStats_chartCaption =>
      'Poziom szumów (dBm) w ostatnich próbkach.';

  @override
  String radioStats_stripNoise(int noiseDbm) {
    return 'Poziom szumów: $noiseDbm dBm';
  }

  @override
  String get radioStats_stripWaiting => 'Pobieranie danych dotyczących radia…';

  @override
  String get radioStats_settingsTile => 'Statystyki radiowe';

  @override
  String get radioStats_settingsSubtitle =>
      'Szum tła, RSSI, SNR oraz czas dostępny';

  @override
  String get translation_title => 'Tłumaczenie';

  @override
  String get translation_enableTitle => 'Włącz tłumaczenie';

  @override
  String get translation_enableSubtitle =>
      'Tłumaczenie otrzymywanych wiadomości oraz umożliwienie tłumaczenia przed wysłaniem.';

  @override
  String get translation_composerTitle => 'Przekład przed wysłaniem';

  @override
  String get translation_composerSubtitle =>
      'Kontroluje domyślny stan ikony tłumaczenia w edytorze.';

  @override
  String get translation_targetLanguage => 'Język docelowy';

  @override
  String get translation_useAppLanguage => 'Użyj języka aplikacji';

  @override
  String get translation_downloadedModelLabel => 'Pobudowany model';

  @override
  String get translation_presetModelLabel => 'Wspólny model Hugging Face';

  @override
  String get translation_manualUrlLabel => 'Adres URL do wersji manualnej';

  @override
  String get translation_downloadModel => 'Pobierz model';

  @override
  String get translation_downloading => 'Pobieranie...';

  @override
  String get translation_working => 'Praca...';

  @override
  String get translation_stop => 'Zatrzymaj się';

  @override
  String get translation_mergingChunks =>
      'Scalanie pobranych fragmentów w jeden plik końcowy...';

  @override
  String get translation_downloadedModels => 'Pobrane modele';

  @override
  String get translation_deleteModel => 'Usuń model';

  @override
  String get translation_modelDownloaded => 'Model tłumaczenia został pobrany.';

  @override
  String get translation_downloadStopped => 'Pobieranie zakończone.';

  @override
  String translation_downloadFailed(String error) {
    return 'Nie udało się pobrać: $error';
  }

  @override
  String get translation_enterUrlFirst => 'Najpierw wprowadź adres URL modelu.';

  @override
  String get scanner_linuxPairingShowPin => 'Pokaż PIN';

  @override
  String get scanner_linuxPairingHidePin => 'Ukryj PIN';

  @override
  String get scanner_linuxPairingPinTitle => 'Kod PIN parowania Bluetooth';

  @override
  String scanner_linuxPairingPinPrompt(String deviceName) {
    return 'Wprowadź kod PIN dla $deviceName (pozostaw puste, jeśli brak).';
  }

  @override
  String get translation_messageTranslation => 'Tłumaczenie wiadomości';

  @override
  String get translation_translateBeforeSending => 'Przekład przed wysłaniem';

  @override
  String get translation_composerEnabledHint =>
      'Komunikaty zostaną przetłumaczone przed wysłaniem.';

  @override
  String get translation_composerDisabledHint =>
      'Wysyłaj wiadomości w oryginalnym, wpisanym formacie.';

  @override
  String translation_translateTo(String language) {
    return 'Tłumacz na $language';
  }

  @override
  String get translation_translationOptions => 'Opcje tłumaczenia';

  @override
  String get translation_systemLanguage => 'Język systemu';

  @override
  String get routing_title => 'Trasowanie';

  @override
  String routing_route(String route) {
    return 'Zapisana ścieżka: $route';
  }

  @override
  String get routing_noRoute =>
      'jeszcze brak — następna wiadomość pójdzie zalewem i ją pozna';

  @override
  String get routing_noRoutePathfinder => 'jeszcze brak';

  @override
  String get routing_auto => 'Automatycznie';

  @override
  String get routing_autoSubtitle =>
      'Używa ścieżki zapisanej w radiu. Zalecane.';

  @override
  String get routing_pathfinderOn =>
      'Pathfinder włączony: najpierw próbuje poznanych tras';

  @override
  String get routing_flood => 'Zawsze zalewem';

  @override
  String get routing_floodSubtitle => 'Każda wiadomość trafia do całej sieci';

  @override
  String get routing_custom => 'Własna ścieżka';

  @override
  String get routing_customSubtitle => 'Wybierz przekaźniki samodzielnie';

  @override
  String get routing_forget => 'Resetuj ścieżkę';

  @override
  String get routing_forgetDone =>
      'Ścieżka zresetowana. Następna wiadomość pójdzie zalewem i pozna nową.';

  @override
  String get routing_forgetDonePathfinder => 'Ścieżka zresetowana.';

  @override
  String get routing_pathfinder => 'Co wie Pathfinder';

  @override
  String get routing_pathfinderSubtitle =>
      'Przekaźniki, które słyszą Ciebie i ten kontakt, oraz poznane trasy tam i z powrotem';

  @override
  String get path_direct => 'Bezpośrednio — bez przekaźników';

  @override
  String get path_directSubtitle =>
      'Tylko gdy kontakt słyszy to radio bezpośrednio';

  @override
  String get chat_kindFlood => 'zalewem';

  @override
  String get chat_kindDirect => 'bezpośrednio';

  @override
  String chat_kindRoute(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'skoków',
      many: 'skoków',
      few: 'skoki',
      one: 'skok',
    );
    return 'trasą ($count $_temp0)';
  }

  @override
  String get chat_statusQueued => 'W kolejce';

  @override
  String get chat_channelNoSign => 'Wysłano · brak znaku, kto odebrał';

  @override
  String chat_sentByItsClock(String time) {
    return 'wysłano $time wg zegara nadawcy';
  }

  @override
  String chat_narrowHashNotice(String name) {
    return 'Radio $name wysyła krótkie kody przekaźników (1 bajt). Pathfinder nie pozna tras do tego kontaktu, dopóki jego radio nie przejdzie na kody 2-bajtowe.';
  }

  @override
  String chat_statusSending(String kind) {
    return 'Wysyłanie · $kind';
  }

  @override
  String chat_statusRetrying(int attempt, int max, String kind) {
    return 'Ponawianie · $kind · próba $attempt z $max';
  }

  @override
  String chat_statusDelivered(String kind, String secs) {
    return 'Odebrano · $kind · $secs s';
  }

  @override
  String chat_statusDeliveredAttempt(int attempt, String kind, String secs) {
    return 'Odebrano w próbie $attempt · $kind · $secs s';
  }

  @override
  String chat_statusDeliveredLate(String kind, String secs) {
    return 'Odebrano z opóźnieniem · $kind · $secs s';
  }

  @override
  String chat_statusDeliveredShort(String secs) {
    return 'Odebrano · $secs s';
  }

  @override
  String chat_statusFailed(int attempts) {
    String _temp0 = intl.Intl.pluralLogic(
      attempts,
      locale: localeName,
      other: 'próbach',
      many: 'próbach',
      few: 'próbach',
      one: 'próbie',
    );
    return 'Niepowodzenie po $attempts $_temp0 · stuknij, by wysłać ponownie';
  }

  @override
  String get chat_statusFailedShort =>
      'Niepowodzenie · stuknij, by wysłać ponownie';

  @override
  String get chat_resending => 'Ponowne wysyłanie';

  @override
  String get pathfinderHelp_title => 'Co robi Pathfinder';

  @override
  String get pathfinderHelp_what =>
      'Twoje radio pamięta jedną trasę do każdego kontaktu. Gdy wiadomość na tej trasie zawiedzie, MeshTrax wysyła ją zamiast tego zalewem do całej sieci. Pathfinder słucha wszystkiego, co słyszy radio: rozgłoszeń przekaźników, rozmów na kanałach, wiadomości innych osób. Na tej podstawie buduje mapę: które przekaźniki słyszą się nawzajem, które słyszą Ciebie, a które każdego z Twoich kontaktów.';

  @override
  String get pathfinderHelp_how =>
      'Gdy wysyłasz wiadomość, Pathfinder najpierw próbuje swojej najlepszej trasy, potem następnej w kolejności, a po zalew sięga dopiero w ostateczności. Bursztynowa ikona ścieżki oznacza wiadomość wysłaną trasą Pathfindera.';

  @override
  String get pathfinderHelp_learning =>
      'Potrzebuje czasu. Nowa mapa nic jeszcze nie wie, więc na początku Twoje wiadomości są wysyłane zalewem, dopóki nie pozna trasy. Po kilku godzinach nasłuchu w jednym miejscu zaczyna proponować trasy, a każde dostarczenie lub niepowodzenie uczy go czegoś nowego. Pierwszego dnia nie spodziewaj się po nim zbyt wiele, a w każdym nowym miejscu — znowu mniej.';

  @override
  String get pathfinderHelp_discover =>
      'Gdy Pathfinder nie jest pewien, które przekaźniki słyszą Cię tutaj, wysyła jedno krótkie zapytanie Discover (nie częściej niż co 10 minut i tylko po nieudanej wysyłce). Jeśli radio ma GPS, zapamiętuje też na tym telefonie, które przekaźniki słyszały Cię w każdym obszarze o rozmiarze około 500 m, ale nigdy nie zapisuje Twojej dokładnej lokalizacji.';

  @override
  String get pathfinderHelp_off =>
      'Po wyłączeniu Pathfindera radio wyznacza trasy dokładnie tak samo jak wcześniej.';

  @override
  String get pathfinderHelp_dontShowAgain => 'Nie pokazuj ponownie';

  @override
  String get pathfinderHelp_ok => 'OK';

  @override
  String get settings_pathGraph => 'Pathfinder';

  @override
  String get settings_pathGraphSubtitle =>
      'Uczy się tras ze wszystkiego, co słyszy radio, i przy wysyłaniu DM najpierw próbuje najlepszych. Bursztynowa ikona ścieżki oznacza wiadomość wysłaną trasą Pathfindera.';

  @override
  String get map_routeAndTrace => 'Trasa i śledzenie';

  @override
  String get map_pathfinderTrace => 'Śledzenie tam i z powrotem';

  @override
  String get map_pathfinderTraceSubtitle =>
      'Tam najlepszą trasą Pathfindera, z powrotem jego najlepszą trasą powrotną';

  @override
  String get map_routeBackMirrored =>
      'Trasa powrotna jeszcze nieznana — powrót tą samą drogą';

  @override
  String get map_traceHelpTitle => 'Przyciski śledzenia ścieżki';

  @override
  String get map_traceHelpCustom =>
      'Wpisz lub wybierz przekaźniki samodzielnie.';

  @override
  String get map_traceHelpRun =>
      'Wysyła śledzenie przez stuknięte przekaźniki, w jedną stronę.';

  @override
  String get map_traceHelpThereAndBack => 'Tam i z powrotem';

  @override
  String get map_traceHelpThereAndBackSubtitle =>
      'Wysyła śledzenie tam, a potem z powrotem przez te same przekaźniki w odwrotnej kolejności.';

  @override
  String get map_traceHelpPathfinder =>
      'Pathfinder wybiera najlepszą trasę przez dwa ostatnio stuknięte przekaźniki i najlepszą trasę z powrotem do Ciebie. Wynik uczy Pathfindera, które połączenia naprawdę działają. Wymaga stuknięcia dwóch przekaźników.';

  @override
  String get map_traceHelpRemoveLast => 'Usuwa ostatni przekaźnik ze ścieżki.';

  @override
  String get map_traceHelpCancel =>
      'Przerywa budowanie śledzenia. Widoczny, zanim stukniesz jakikolwiek przekaźnik.';

  @override
  String get chat_resendingByRoute => 'Ponowne wysyłanie ustawioną trasą';

  @override
  String get room_mute => 'Wycisz pokój';

  @override
  String get room_unmute => 'Wyłącz wyciszenie pokoju';

  @override
  String get room_roleAdmin => 'administrator';

  @override
  String get room_roleMember => 'członek';

  @override
  String get room_roleReadOnly => 'tylko odczyt';

  @override
  String room_clockOff(int minutes) {
    return 'Zegar pokoju różni się o około $minutes min — czasy wiadomości mogą być błędne';
  }

  @override
  String get room_fixClock => 'Ustaw zegar';

  @override
  String get room_clockSyncSent => 'Wysłano synchronizację zegara do pokoju';

  @override
  String get room_readOnlyNotice =>
      'Tylko odczyt: pokój nie przyjął Twojego hasła, Twoje wiadomości nie dotrą do innych członków.';

  @override
  String get room_postAnnouncement => 'Opublikuj ogłoszenie';

  @override
  String get room_postAnnouncementSubtitle =>
      'Wyślij wiadomość w imieniu pokoju do wszystkich członków';

  @override
  String get room_announcementSent => 'Ogłoszenie opublikowane';

  @override
  String get room_announcementFailed =>
      'Publikacja ogłoszenia nie powiodła się';

  @override
  String get room_users => 'Użytkownicy pokoju';

  @override
  String get room_usersSubtitle => 'Zobacz administratorów i ustaw role';

  @override
  String get room_usersAdminsNote =>
      'Pokój pokazuje tylko administratorów. Członkowie z hasłem pokoju nie są wyświetlani.';

  @override
  String get room_usersLoadFailed =>
      'Nie udało się wczytać listy administratorów';

  @override
  String get room_setUserRole => 'Ustaw rolę';

  @override
  String get room_removeAccess => 'Usuń dostęp';

  @override
  String get room_removeOnlyUnknown =>
      'Tego użytkownika nie ma w kontaktach — można go tylko usunąć, nie zmienić.';

  @override
  String get room_roleUpdated => 'Rola zaktualizowana';

  @override
  String get room_roleUpdateFailed => 'Zmiana roli nie powiodła się';

  @override
  String get room_postsStored => 'Zapisane wpisy';

  @override
  String get room_postsDelivered => 'Dostarczone wpisy';

  @override
  String get room_reloadPosts => 'Wczytaj ponownie ostatnie wpisy';

  @override
  String get room_reloadPostsExplain =>
      'Prosi pokój o ponowne wysłanie ostatnich wpisów (przechowuje do 32). Zostaniesz poproszony o hasło pokoju. Posiadane wiadomości zostaną zachowane.';

  @override
  String get room_reloadFailed => 'Nie udało się zresetować pokoju w radiu';

  @override
  String get companionCli_title => 'Wiersz poleceń';

  @override
  String get companionCli_settingsSubtitle =>
      'Wpisuj polecenia tekstowe dla tego radia';

  @override
  String get companionCli_rebooting => 'Ponowne uruchamianie radia…';

  @override
  String get companionCli_cancelled => 'Anulowano';

  @override
  String get companionCli_poweringOff => 'Wyłączanie radia…';

  @override
  String get companionCli_noReply =>
      'Brak odpowiedzi z radia. Spróbuj ponownie.';

  @override
  String get companionCli_powerOffTitle => 'Wyłączyć radio?';

  @override
  String get companionCli_powerOffBody =>
      'Pozostanie wyłączone, dopóki nie naciśniesz jego przycisku lub go nie podłączysz.';

  @override
  String get companionCli_powerOff => 'Wyłącz';

  @override
  String get companionCli_quickBoard => 'Płytka';

  @override
  String get companionCli_quickWifiStatus => 'Stan WiFi';

  @override
  String get companionCli_quickWifiAddress => 'Adres WiFi';

  @override
  String get companionCli_helpBoard => 'Pokazuje producenta i model płytki.';

  @override
  String get companionCli_helpReboot => 'Uruchamia radio ponownie.';

  @override
  String get companionCli_helpPowerOff => 'Wyłącza radio.';

  @override
  String get companionCli_helpSetPin =>
      'Ustawia PIN parowania Bluetooth. Działa po ponownym uruchomieniu.';

  @override
  String get companionCli_helpSetTzOffset =>
      'Ustawia liczbę godzin dodawaną do UTC dla zegara na ekranie radia (-12 do +14).';

  @override
  String get companionCli_helpSetTx =>
      'Ustawia moc nadawania w dBm. Działa od razu.';

  @override
  String get companionCli_helpSetIntThresh =>
      'Ustawia próg zakłóceń w dB. 0 wyłącza wykrywanie zakłóceń.';

  @override
  String get companionCli_helpSetCad =>
      'Nasłuchuje innych radiów przed nadawaniem (wykrywanie aktywności kanału).';

  @override
  String get companionCli_helpSetRxGain =>
      'Zwiększone wzmocnienie odbioru w radiach SX126x.';

  @override
  String get companionCli_helpSetPathHashMode =>
      'Bajty na przekaźnik w trasie: 0 = 1 bajt, 1 = 2 bajty, 2 = 3 bajty.';

  @override
  String get companionCli_helpWifiStatus =>
      'Pokazuje, czy radio jest w sieci WiFi.';

  @override
  String get companionCli_helpWifiIp => 'Pokazuje adres radia w sieci WiFi.';

  @override
  String get companionCli_helpWifiSsid =>
      'Ustawia nazwę sieci WiFi. Działa po ponownym uruchomieniu.';

  @override
  String get companionCli_helpWifiPwd =>
      'Ustawia hasło WiFi. Działa po ponownym uruchomieniu.';

  @override
  String get companionCli_helpWifiEnabled =>
      'Włącza (1) lub wyłącza (0) WiFi. Działa po ponownym uruchomieniu.';

  @override
  String get companionCli_helpWifiClear =>
      'Zapomina sieć WiFi. Działa po ponownym uruchomieniu.';

  @override
  String get companionCli_remoteNoReply =>
      'Brak odpowiedzi. Drugie radio potrzebuje oprogramowania 1.18 lub nowszego i musi pozwalać Ci korzystać ze swojego wiersza poleceń.';

  @override
  String get companionCli_remoteSentNoAnswer =>
      'Wysłano. Radio nie odpowiada na ponowne uruchomienie ani wyłączenie.';

  @override
  String companionCli_blocked(String name, String command) {
    return '$name: próba użycia wiersza poleceń Twojego radia: \"$command\". Odmówiono.';
  }

  @override
  String companionCli_blockedBody(String command) {
    return 'Próba użycia wiersza poleceń Twojego radia: \"$command\". Odmówiono.';
  }

  @override
  String get contact_remoteCli => 'Zezwól na zdalny wiersz poleceń';

  @override
  String get contact_remoteCliSubtitle =>
      'Pozwala temu kontaktowi wykonywać polecenia na Twoim radiu';

  @override
  String contact_remoteCliWarningTitle(String name) {
    return 'Pozwolić $name sterować Twoim radiem?';
  }

  @override
  String contact_remoteCliWarning(String name) {
    return 'Kontakt $name będzie mógł zmieniać ustawienia Twojego radia, odczytać hasło WiFi, zmienić nazwę radia oraz je zrestartować lub wyłączyć. Zezwalaj tylko komuś, komu ufasz całkowicie.';
  }

  @override
  String get contact_remoteCliAllow => 'Zezwól';

  @override
  String get connection_secondApp =>
      'Inna aplikacja jest połączona z tym radiem. Wiadomości i ustawienia mogą się pomieszać. Zamknij tę drugą aplikację.';

  @override
  String get wifi_title => 'WiFi';

  @override
  String get wifi_settingsSubtitle => 'Sieć, hasło i połączenie';

  @override
  String get wifi_use => 'Używaj WiFi';

  @override
  String get wifi_networkName => 'Nazwa sieci';

  @override
  String get wifi_password => 'Hasło';

  @override
  String get wifi_passwordUnchanged => 'Bez zmian';

  @override
  String get wifi_showPassword => 'Pokaż hasło';

  @override
  String get wifi_nameMissing => 'Wpisz nazwę sieci';

  @override
  String get wifi_nameTooLong =>
      'Nazwa sieci jest za długa (maksymalnie 32 bajty)';

  @override
  String get wifi_passwordTooLong =>
      'Hasło jest za długie (maksymalnie 63 bajty)';

  @override
  String get wifi_savedRestart =>
      'Zapisano. Zmiany WiFi zadziałają po ponownym uruchomieniu radia.';

  @override
  String get wifi_forget => 'Zapomnij sieć';

  @override
  String get wifi_forgetConfirm =>
      'Zapomnieć tę sieć WiFi? Radio przestanie używać WiFi po ponownym uruchomieniu.';

  @override
  String wifi_notAccepted(String reply) {
    return 'Radio nie przyjęło tego: $reply';
  }

  @override
  String get wifi_noReply => 'Brak odpowiedzi z radia. Spróbuj ponownie.';

  @override
  String get wifi_restartTitle => 'Uruchomić radio ponownie?';

  @override
  String get wifi_later => 'Później';

  @override
  String get wifi_loadFailed => 'Nie udało się odczytać ustawień WiFi z radia.';

  @override
  String wifi_connectedTo(String address) {
    return 'Połączono · $address';
  }

  @override
  String get wifi_notConnected => 'Brak połączenia z WiFi';

  @override
  String wifi_portNote(int port) {
    return 'Aplikacje w tej samej sieci mogą łączyć się na porcie $port';
  }

  @override
  String get wifi_connectOverWifi => 'Połącz przez WiFi';

  @override
  String wifi_connectOverWifiBody(String address, int port) {
    return 'MeshTrax odłączy się od tego radia i otworzy ekran TCP z wypełnionym adresem $address i portem $port. Stuknij tam \"Połącz\".';
  }

  @override
  String get wifi_noteRestart =>
      'Zmiany zadziałają po ponownym uruchomieniu radia.';

  @override
  String get wifi_noteSecurity =>
      'Każdy w Twojej sieci WiFi może połączyć się z radiem na porcie 5000. Nie ma do tego hasła.';

  @override
  String get wifi_noteBattery =>
      'WiFi nie pozwala radiu zasnąć, więc bateria rozładowuje się szybciej.';

  @override
  String get wifi_noteWrongPassword =>
      'Jeśli hasło jest błędne, radio próbuje ponownie co kilka sekund. Bluetooth nadal działa.';

  @override
  String get room_selfDemoteWarning =>
      'Zmieniasz własny dostęp. Jeśli utracisz rolę administratora, przywrócić ją może tylko konsola pokoju.';

  @override
  String get scanner_offlineMaps => 'Mapy offline';

  @override
  String get appSettings_offlineMaps => 'Mapy offline';

  @override
  String get appSettings_offlineMapsNone => 'Nic nie pobrano';

  @override
  String appSettings_offlineMapsRegions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count regionów',
      many: '$count regionów',
      few: '$count regiony',
      one: '$count region',
    );
    return '$_temp0';
  }

  @override
  String appSettings_offlineMapsChartAreas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count obszarów map morskich',
      many: '$count obszarów map morskich',
      few: '$count obszary map morskich',
      one: '$count obszar map morskich',
    );
    return '$_temp0';
  }

  @override
  String appSettings_offlineMapsUpdates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dostępnych $count aktualizacji',
      many: 'Dostępnych $count aktualizacji',
      few: 'Dostępne $count aktualizacje',
      one: 'Dostępna $count aktualizacja',
    );
    return '$_temp0';
  }

  @override
  String get appSettings_mapDownloadsWifiOnly => 'Pobieraj tylko przez Wi‑Fi';

  @override
  String get appSettings_mapDownloadsWifiOnlySubtitle =>
      'Pobieranie czeka na Wi‑Fi';

  @override
  String get offlineMaps_title => 'Mapy offline';

  @override
  String get offlineMaps_tabMaps => 'Mapy';

  @override
  String get offlineMaps_tabCharts => 'Mapy morskie';

  @override
  String get offlineMaps_chartsNotice => 'Nie do nawigacji · Dlaczego?';

  @override
  String offlineMaps_chartsSuggested(String coast) {
    return 'Sugerowane · $coast';
  }

  @override
  String get offlineMaps_chartsByCoast => 'Obszary map według wybrzeża';

  @override
  String offlineMaps_chartsCoastSummary(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count obszarów',
      many: '$count obszarów',
      few: '$count obszary',
      one: '$count obszar',
    );
    return '$_temp0 · $size';
  }

  @override
  String offlineMaps_chartsDownloadedCount(int count) {
    return 'Pobrano: $count';
  }

  @override
  String offlineMaps_chartsSelectedCount(int count) {
    return 'Wybrano: $count';
  }

  @override
  String get offlineMaps_selectAll => 'Zaznacz wszystko';

  @override
  String get offlineMaps_clearSelection => 'Wyczyść';

  @override
  String offlineMaps_chartsAlsoIn(String coasts) {
    return 'Także w: $coasts';
  }

  @override
  String get offlineMaps_chartsNotAvailable => 'Jeszcze niedostępne';

  @override
  String get offlineMaps_chartsHint =>
      'Mapy morskie NOAA wybiera się według wybrzeża, na karcie \"Mapy morskie\".';

  @override
  String offlineMaps_chartsName(String area) {
    return 'Mapy morskie NOAA – $area';
  }

  @override
  String offlineMaps_chartsAreaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count obszarów',
      many: '$count obszarów',
      few: '$count obszary',
      one: '$count obszar',
    );
    return '$_temp0';
  }

  @override
  String get offlineMaps_tabDownloaded => 'Pobrane';

  @override
  String get offlineMaps_refresh => 'Sprawdź nowe mapy';

  @override
  String get offlineMaps_loading => 'Wczytywanie dostępnych map…';

  @override
  String get offlineMaps_serverError => 'Brak połączenia z serwerem map';

  @override
  String get offlineMaps_unavailable => 'Brak dostępnych map';

  @override
  String get offlineMaps_unavailableHint => 'Sprawdź ponownie później.';

  @override
  String get offlineMaps_chartsUnavailable =>
      'Brak dostępnych map morskich NOAA';

  @override
  String offlineMaps_cachedFrom(String date) {
    return 'Lista z dnia $date';
  }

  @override
  String get offlineMaps_needsNewerApp =>
      'Zaktualizuj MeshTrax, aby pobrać najnowsze mapy.';

  @override
  String get offlineMaps_world => 'Świat';

  @override
  String get offlineMaps_suggested => 'Sugerowane';

  @override
  String get offlineMaps_regions => 'Regiony';

  @override
  String offlineMaps_regionsIn(String name) {
    return 'Regiony: $name';
  }

  @override
  String offlineMaps_inside(int count) {
    return 'W środku: $count';
  }

  @override
  String offlineMaps_storageUsed(String size) {
    return '$size map offline na tym urządzeniu';
  }

  @override
  String offlineMaps_storageUsedCard(String size) {
    return '$size map offline na karcie SD';
  }

  @override
  String get offlineMaps_storeOn => 'Miejsce zapisu map';

  @override
  String get offlineMaps_storeOnCard => 'Karta SD';

  @override
  String get offlineMaps_storeOnPhone => 'Ten telefon';

  @override
  String offlineMaps_spaceFree(String size) {
    return 'Wolne: $size';
  }

  @override
  String get offlineMaps_cardNotIn => 'Brak w telefonie';

  @override
  String offlineMaps_moveToCardProgress(String done, String total) {
    return 'Przenoszenie map na kartę SD: $done z $total';
  }

  @override
  String offlineMaps_moveToPhoneProgress(String done, String total) {
    return 'Przenoszenie map na ten telefon: $done z $total';
  }

  @override
  String get offlineMaps_moveCopied =>
      'Mapy są skopiowane. Zamknij MeshTrax i otwórz go ponownie, aby dokończyć przenoszenie.';

  @override
  String get offlineMaps_moveWaiting =>
      'Mapy są skopiowane. Aby dokończyć przenoszenie, poczekaj na koniec pobierania map lub je anuluj, a potem zamknij MeshTrax i otwórz go ponownie.';

  @override
  String get offlineMaps_moveReopen =>
      'Zamknij MeshTrax i otwórz go ponownie, aby przechowywać mapy na tym telefonie.';

  @override
  String offlineMaps_moveNoRoom(String needed, String free) {
    return 'Za mało miejsca, by przenieść mapy: potrzeba $needed, wolne $free.';
  }

  @override
  String offlineMaps_downloadNoRoom(String needed, String free) {
    return 'Za mało miejsca, by pobrać: potrzeba $needed, wolne $free.';
  }

  @override
  String offlineMaps_moveFailed(String error) {
    return 'Przenoszenie map zostało przerwane: $error';
  }

  @override
  String get offlineMaps_cardOut =>
      'Karty SD z Twoimi mapami nie ma w telefonie. Włóż ją z powrotem i ponownie otwórz MeshTrax albo przechowuj mapy na tym telefonie.';

  @override
  String get offlineMaps_cardTakenOut =>
      'Karta SD z Twoimi mapami została wyjęta. Włóż ją z powrotem, a potem zamknij MeshTrax i otwórz go ponownie.';

  @override
  String get offlineMaps_cardBack =>
      'Karta SD wróciła. Zamknij MeshTrax i otwórz go ponownie, aby używać zapisanych na niej map.';

  @override
  String get offlineMaps_downloadsWaitCard =>
      'Pobieranie czeka: karta SD z Twoimi mapami jest wyjęta.';

  @override
  String offlineMaps_updates(int count) {
    return 'Aktualizacje ($count)';
  }

  @override
  String offlineMaps_updateAll(String size) {
    return 'Aktualizuj wszystko ($size)';
  }

  @override
  String get offlineMaps_downloading => 'Pobieranie';

  @override
  String get offlineMaps_update => 'Aktualizuj';

  @override
  String offlineMaps_downloadedOn(String date) {
    return 'Pobrano $date';
  }

  @override
  String get offlineMaps_updateAvailable => 'Dostępna aktualizacja';

  @override
  String get offlineMaps_otherFiles => 'Inne pliki map';

  @override
  String get offlineMaps_emptyTitle => 'Brak map offline';

  @override
  String get offlineMaps_emptyBody =>
      'Pobierz region, aby korzystać z mapy bez połączenia.';

  @override
  String get offlineMaps_findMaps => 'Znajdź mapy';

  @override
  String offlineMaps_deleteTitle(String name) {
    return 'Usunąć $name?';
  }

  @override
  String offlineMaps_deleteBody(String size) {
    return 'Zwolni to $size. Możesz go później pobrać ponownie.';
  }

  @override
  String offlineMaps_deleteOtherBody(String size) {
    return 'Zwolni to $size. Nie ma go w katalogu map, więc nie da się go pobrać ponownie.';
  }

  @override
  String offlineMaps_deleted(String name) {
    return 'Usunięto $name';
  }

  @override
  String offlineMaps_bytesProgress(String done, String total) {
    return '$done z $total';
  }

  @override
  String get offlineMaps_kindMap => 'Mapa';

  @override
  String get offlineMaps_kindMapDetail =>
      'Ulice, szlaki i miejsca z OpenStreetMap';

  @override
  String get offlineMaps_kindContours => 'Poziomice';

  @override
  String get offlineMaps_kindContoursDetail =>
      'Linie wysokości, używane też do linii widoczności';

  @override
  String get offlineMaps_kindUsgs => 'Mapa topograficzna USGS';

  @override
  String get offlineMaps_kindUsgsDetail => 'Szlaki, cieki, rezerwaty';

  @override
  String get offlineMaps_kindTerrain => 'Cieniowanie rzeźby';

  @override
  String get offlineMaps_kindTerrainDetail =>
      'Wzgórza i góry, cieniowane pod mapą';

  @override
  String get offlineMaps_kindCharts => 'Mapy morskie NOAA';

  @override
  String get offlineMaps_usOnly => 'Tylko Stany Zjednoczone';

  @override
  String offlineMaps_download(String size) {
    return 'Pobierz $size';
  }

  @override
  String get offlineMaps_downloadTotal => 'Pobierz';

  @override
  String offlineMaps_largeDownload(String size) {
    return 'Duże pobieranie ($size). Użyj Wi‑Fi i podłącz urządzenie do ładowania.';
  }

  @override
  String get offlineMaps_waiting => 'Oczekiwanie…';

  @override
  String get offlineMaps_checking => 'Sprawdzanie pobranego pliku…';

  @override
  String get offlineMaps_retrying => 'Ponawianie…';

  @override
  String offlineMaps_failed(String error) {
    return 'Pobieranie nie powiodło się: $error';
  }

  @override
  String get offlineMaps_pause => 'Wstrzymaj';

  @override
  String get offlineMaps_resume => 'Wznów';

  @override
  String get offlineMaps_deleteRegion => 'Usuń region';

  @override
  String get offlineMaps_notInCatalogue => 'Niedostępne dla tego regionu';

  @override
  String get offlineMaps_notificationRunning => 'Pobieranie';

  @override
  String get offlineMaps_notificationPaused => 'Pobieranie wstrzymane';

  @override
  String get offlineMaps_notificationFailed => 'Pobieranie nie powiodło się';

  @override
  String get map_notForNavigation => 'Nie do nawigacji';

  @override
  String get map_chartsNoticeIntro =>
      'MeshTrax rysuje te mapy z danych NOAA, aby pomóc Ci zobaczyć wodę wokół Twoich radiów i planować. To nie są oficjalne mapy. Nie nawiguj według nich.';

  @override
  String get map_chartsNoticeWhy => 'Dlaczego:';

  @override
  String get map_chartsNoticeOutOfDate =>
      'Dezaktualizują się. NOAA stale poprawia swoje mapy; pobrana mapa pozostaje bez zmian, dopóki nie zaktualizujesz jej w \"Mapy offline\".';

  @override
  String get map_chartsNoticeLeftOut =>
      'Pomijają szczegóły. Wiele symboli, sektorów świateł i uwag nie jest rysowanych, a niektóre opisy pojawiają się dopiero po przybliżeniu.';

  @override
  String get map_chartsNoticePositions =>
      'Pozycje mogą być błędne lub nieaktualne. GPS może się mylić o 10 m (30 ft) lub więcej, a węzeł jest tylko tam, gdzie ostatnio się zgłosił.';

  @override
  String get map_chartsNoticeNotPlotter =>
      'MeshTrax nie jest certyfikowanym ploterem nawigacyjnym.';

  @override
  String get map_chartsNoticeUse =>
      'Do nawigacji używaj oficjalnych, aktualnych map NOAA (papierowych lub NOAA ENC w certyfikowanym ploterze) z najnowszymi Wiadomościami Żeglarskimi.';

  @override
  String get map_downloadForDetail => 'Pobierz region, by zobaczyć szczegóły';

  @override
  String get map_noCharts => 'Brak map morskich w tym miejscu';

  @override
  String get map_myLocation => 'Moja lokalizacja';

  @override
  String get map_zoomIn => 'Przybliż';

  @override
  String get map_zoomOut => 'Oddal';

  @override
  String get gps_on => 'GPS włączony';

  @override
  String get gps_off => 'GPS wyłączony';

  @override
  String get gps_noPosition =>
      'Brak pozycji. Na zewnątrz pierwsza może zająć kilka minut.';

  @override
  String get gps_position => 'Pozycja';

  @override
  String get gps_altitude => 'Wysokość';

  @override
  String get gps_turnOnTitle => 'Włączyć GPS?';

  @override
  String get gps_turnOnBody =>
      'GPS radia jest wyłączony. Ustalenie pozycji może potrwać kilka minut.';

  @override
  String get gps_turnOn => 'Włącz';

  @override
  String get gps_notNow => 'Nie teraz';

  @override
  String get map_zoomInForCharts => 'Przybliż, aby zobaczyć mapy morskie';

  @override
  String map_downloadRegion(String region, String size) {
    return 'Pobierz $region · $size';
  }

  @override
  String get mapLayers_title => 'Warstwy mapy';

  @override
  String get mapLayers_mapType => 'Typ mapy';

  @override
  String get mapLayers_standard => 'Standardowa';

  @override
  String get mapLayers_usgs => 'Topograficzna USGS';

  @override
  String get mapLayers_charts => 'Mapy morskie';

  @override
  String get mapLayers_notDownloaded => 'Nie pobrano';

  @override
  String get mapLayers_details => 'Szczegóły mapy';

  @override
  String get mapLayers_contours => 'Poziomice';

  @override
  String get mapLayers_hillShading => 'Cieniowanie rzeźby';

  @override
  String get mapLayers_places => 'Miejsca';

  @override
  String get mapLayers_parks => 'Parki';

  @override
  String get mapLayers_dark => 'Ciemna mapa';

  @override
  String get mapLayers_downloadedAreas => 'Pobrane obszary';

  @override
  String get mapLayers_nodes => 'Węzły';

  @override
  String get mapLayers_pins => 'Pinezki';

  @override
  String get mapLayers_guessed => 'Przypuszczalne';

  @override
  String get mapLayers_moreFilters => 'Więcej filtrów';

  @override
  String get mapLayers_moreFiltersDetail =>
      'Ostatnio widziane, prefiks klucza, nakładanie się';

  @override
  String get map_legend => 'Legenda';

  @override
  String get scanner_map => 'Mapa';

  @override
  String get structured_openMap => 'Otwórz mapę';

  @override
  String get structured_addToCalendar => 'Dodaj do kalendarza';

  @override
  String get structured_details => 'Szczegóły';

  @override
  String get structured_sos => 'SOS';

  @override
  String get structured_event => 'Wydarzenie';

  @override
  String get structured_notice => 'Ogłoszenie';

  @override
  String get structured_repeaterStatus => 'Stan przekaźników';

  @override
  String get repeaterStatus_stateCritical => 'krytyczny';

  @override
  String get repeaterStatus_stateVeryLow => 'bardzo niski';

  @override
  String get repeaterStatus_stateLow => 'niski';

  @override
  String get repeaterStatus_stateOk => 'OK';

  @override
  String get repeaterStatus_waiting => 'czeka na swoje ogłoszenie';

  @override
  String get repeaterStatus_unreachable => 'nieosiągalny';

  @override
  String get repeaterStatus_noReading => 'brak odczytu';

  @override
  String repeaterStatus_tx(String value) {
    return 'TX $value';
  }

  @override
  String get repeaterStatus_repeatOn => 'przekazywanie wł.';

  @override
  String get repeaterStatus_repeatOff => 'przekazywanie wył.';

  @override
  String repeaterStatus_minutes(int count) {
    return '$count min';
  }

  @override
  String repeaterStatus_hours(int count) {
    return '$count godz.';
  }

  @override
  String repeaterStatus_days(int count) {
    return '$count dn.';
  }

  @override
  String repeaterStatus_ago(String time) {
    return '$time temu';
  }

  @override
  String repeaterStatus_nextPoll(String time) {
    return 'następny odczyt za $time';
  }

  @override
  String repeaterStatus_missed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nieudanego odczytu',
      many: '$count nieudanych odczytów',
      few: '$count nieudane odczyty',
      one: '$count nieudany odczyt',
    );
    return '$_temp0';
  }

  @override
  String repeaterStatus_was(String state) {
    return 'był $state';
  }

  @override
  String repeaterStatus_lastStage(String state) {
    return 'ostatni poziom $state';
  }

  @override
  String repeaterStatus_for(String name) {
    return 'dla $name';
  }

  @override
  String repeaterStatus_readingIgnored(String value) {
    return 'odczyt $value pominięty';
  }

  @override
  String repeaterStatus_page(int page, int pages) {
    return 'Strona $page z $pages';
  }

  @override
  String get repeaterStatus_dryRun => 'Tylko symulacja';

  @override
  String get structured_allDay => 'Cały dzień';

  @override
  String get structured_calendarFailed => 'Nie udało się otworzyć kalendarza';

  @override
  String get structured_today => 'Dziś';

  @override
  String get structured_tomorrow => 'Jutro';

  @override
  String structured_inDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Za $count dni',
      many: 'Za $count dni',
      few: 'Za $count dni',
      one: 'Za $count dzień',
    );
    return '$_temp0';
  }

  @override
  String get structured_past => 'Minione';

  @override
  String structured_dayOfDays(int day, int total) {
    return 'Dzień $day z $total';
  }

  @override
  String structured_days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dni',
      many: '$count dni',
      few: '$count dni',
      one: '$count dzień',
    );
    return '$_temp0';
  }

  @override
  String get dialog_eventEndDate => 'Data zakończenia';

  @override
  String get dialog_eventSameDay => 'Ten sam dzień';

  @override
  String get structured_map => 'Mapa';

  @override
  String get structured_navigate => 'Nawiguj';

  @override
  String get route_otherApp => 'Otwórz w innej aplikacji';

  @override
  String get navigate_otherApp => 'Inna aplikacja';

  @override
  String get navigate_showDownload => 'Pokaż pobieranie';

  @override
  String get navigate_pickStart => 'Wybierz start';

  @override
  String navigate_routingMissing(String region) {
    return 'Trasy offline dla $region nie są na tym telefonie.';
  }

  @override
  String navigate_routingSize(String size) {
    return 'Pobieranie ma $size.';
  }

  @override
  String get navigate_noRoutingHere =>
      'Dla tego obszaru nie ma jeszcze tras offline.';

  @override
  String get navigate_noPosition =>
      'Brak pozycji GPS. Wybierz start na mapie lub użyj innej aplikacji.';

  @override
  String get structured_channel => 'Kanał';

  @override
  String get structured_contact => 'Kontakt';

  @override
  String get structured_room => 'Pokój';

  @override
  String get structured_repeater => 'Przekaźnik';

  @override
  String get structured_sensor => 'Czujnik';

  @override
  String get structured_joinChannel => 'Dołącz do kanału';

  @override
  String get structured_addContact => 'Dodaj kontakt';

  @override
  String get structured_addRoom => 'Dodaj pokój';

  @override
  String get structured_addRepeater => 'Dodaj przekaźnik';

  @override
  String get structured_addSensor => 'Dodaj czujnik';

  @override
  String get structured_open => 'Otwórz czat';

  @override
  String get structured_added => 'Dodano';

  @override
  String get tray_add => 'Dodaj';

  @override
  String get tray_myLocation => 'Moja lokalizacja';

  @override
  String get tray_pointOnMap => 'Punkt na mapie';

  @override
  String get tray_sos => 'SOS';

  @override
  String get tray_event => 'Wydarzenie';

  @override
  String get tray_notice => 'Ogłoszenie';

  @override
  String get tray_noRadioPosition =>
      'Twoje radio nie ma jeszcze pozycji. Wybierz ją na mapie.';

  @override
  String get location_sendPositionOnly => 'Tylko pozycja';

  @override
  String get location_sendWithMotion =>
      'Pozycja, kierunek, prędkość i wysokość';

  @override
  String get location_time => 'Data i godzina';

  @override
  String get location_timeNow => 'Teraz';

  @override
  String get location_motionNotKnown =>
      'Kierunek i prędkość nie są jeszcze znane';

  @override
  String get add_title => 'Nowy kanał lub kontakt';

  @override
  String get add_or => 'Lub';

  @override
  String get add_hashtagRow => 'Dołącz do kanału z hashtagiem';

  @override
  String get add_hashtagRowHelp => 'Wpisz jego nazwę po #';

  @override
  String get add_keyRow => 'Wpisz nazwę i klucz';

  @override
  String get add_keyRowHelp =>
      'Tajny klucz kanału lub klucz publiczny kontaktu';

  @override
  String get add_name => 'Nazwa';

  @override
  String get add_key => 'Klucz';

  @override
  String get add_keyInvalid => 'Klucz kanału ma 32 znaki, klucz kontaktu 64.';

  @override
  String get add_typePerson => 'Osoba';

  @override
  String get add_box => 'Wklej lub wpisz';

  @override
  String get add_boxHint =>
      'Link meshcore://, <key:type:name>, #hashtag lub klucz';

  @override
  String get add_paste => 'Wklej';

  @override
  String get add_clipboardEmpty => 'Nie ma nic do wklejenia.';

  @override
  String get add_unreadableTitle => 'Na razie nie ma czego dodać';

  @override
  String get add_unreadable =>
      'Dla kontaktu: link meshcore://, <key:type:name>, wizytówka kontaktu lub 64-znakowy klucz. Dla kanału: link meshcore://, #hashtag albo 32-znakowy tajny klucz z nazwą kanału.';

  @override
  String get add_contactName => 'Nazwa (opcjonalnie)';

  @override
  String get add_scanInstructions => 'Zeskanuj kod QR kontaktu lub kanału';

  @override
  String get add_scanUnreadable =>
      'Ten kod QR nie jest ani kontaktem, ani kanałem.';

  @override
  String get copy_link => 'Kopiuj link';

  @override
  String get copy_asText => 'Kopiuj jako tekst';

  @override
  String get share_asText => 'Jako tekst';

  @override
  String get dialog_insert => 'Wstaw';

  @override
  String get dialog_eventTitle => 'Tytuł';

  @override
  String get dialog_eventDate => 'Data';

  @override
  String get dialog_eventStart => 'Początek';

  @override
  String get dialog_eventEnd => 'Koniec';

  @override
  String get dialog_eventNoEnd => 'Bez godziny zakończenia';

  @override
  String get dialog_eventPlace => 'Miejsce (opcjonalnie)';

  @override
  String get dialog_pickOnMap => 'Wybierz na mapie';

  @override
  String get dialog_sosTitle => 'Wyślij SOS';

  @override
  String get dialog_sosText => 'Co się stało?';

  @override
  String get sos_alsoPublic => 'Wyślij też na Public';

  @override
  String get sos_alsoPublicHint =>
      'Każdy w zasięgu może to przeczytać, też twoją pozycję. Wysyłane raz.';

  @override
  String get sos_askingRadio => 'Pytanie radia o pozycję…';

  @override
  String sos_positionFrom(String time, String age) {
    return 'Pozycja radia z $time ($age)';
  }

  @override
  String sos_positionNotNew(String time, String age) {
    return 'Brak nowej pozycji. Ostatnia znana z $time ($age).';
  }

  @override
  String get sos_positionAgeUnknown =>
      'Ostatnia znana pozycja, nie wiadomo z kiedy.';

  @override
  String get sos_positionTyped =>
      'Twoja własna pozycja: każde powtórzenie ją wysyła.';

  @override
  String get sos_repeats =>
      'Powtarza co 2 min z twoją pozycją, aż anulujesz; co 5 min po „Przyjęte”.';

  @override
  String get sos_publicOnce => 'Na Public idzie raz.';

  @override
  String get sos_traxOnly => 'Tryb TRAX: słyszą go tylko radia TRAX.';

  @override
  String sos_replacesOther(String chat) {
    return 'To anuluje twój SOS w $chat.';
  }

  @override
  String get sos_active => 'Twój SOS jest aktywny';

  @override
  String sos_lastSent(String time) {
    return 'Ostatnio wysłano $time';
  }

  @override
  String get sos_waitingForRadio => 'Czeka na radio, aby je wysłać';

  @override
  String sos_gotItBy(int count, String names) {
    return 'Przyjęte ($count): $names';
  }

  @override
  String get sos_noGotIt => 'Jeszcze brak „Przyjęte”';

  @override
  String get sos_cancel => 'Anuluj SOS';

  @override
  String sos_cancelBody(String chat) {
    return 'Wszyscy w $chat dostaną „SOS cancelled”.';
  }

  @override
  String get sos_keep => 'Zostaw SOS';

  @override
  String get sos_cancelPending =>
      'SOS anulowany. Wyjdzie, gdy radio się połączy.';

  @override
  String sos_stopped(String time) {
    return 'SOS zatrzymany, gdy MeshTrax się zamknął. Ostatnio wysłano $time.';
  }

  @override
  String get sos_sendAgain => 'Wyślij ponownie';

  @override
  String get sos_gotIt => 'Przyjęte';

  @override
  String sos_updated(String time) {
    return 'Zaktualizowano $time';
  }

  @override
  String sos_cancelledAt(String time) {
    return 'Anulowano $time';
  }

  @override
  String sos_sentAt(String time) {
    return 'Wysłano $time';
  }

  @override
  String sos_activeLastSent(String time) {
    return 'Twój SOS jest aktywny · ostatnio wysłano $time';
  }

  @override
  String get sos_activeWaiting => 'Twój SOS jest aktywny · czeka na radio';

  @override
  String get sos_stoppedSendAgain => 'Twój SOS zatrzymał się · Wyślij ponownie';

  @override
  String get sos_cancelledWaiting => 'SOS anulowany · czeka na radio';

  @override
  String get sos_dndStepsSamsung =>
      'Ustawienia otworzą się na stronie „Nie przeszkadzać”. Stuknij „Powiadomienia aplikacji”, potem „Dodaj aplikacje”, wybierz MeshTrax i włącz tylko „Alarmy SOS”.';

  @override
  String get sos_dndStepsOther =>
      'Ustawienia otworzą się na stronie „Alarmy SOS”: włącz „Zastąp tryb Nie przeszkadzać”. Jeśli Twój telefon nie ma tam takiego przełącznika, otwórz „Nie przeszkadzać”, znajdź aplikacje, które mogą przerywać, dodaj MeshTrax i włącz „Alarmy SOS”.';

  @override
  String get notification_sosChannel => 'Alarmy SOS';

  @override
  String get notification_sosChannelDescription =>
      'SOS wysłany do ciebie lub na czat, w którym jesteś';

  @override
  String notification_sosFrom(String name) {
    return 'SOS od $name';
  }

  @override
  String notification_sosCancelledBy(String name) {
    return '$name anulował(a) SOS';
  }

  @override
  String get notification_mySosChannel => 'Twój SOS';

  @override
  String get notification_mySosChannelDescription =>
      'Twój własny SOS, dopóki jest aktywny';

  @override
  String get appSettings_sosAlerts => 'Alarmy SOS';

  @override
  String get appSettings_sosAlways =>
      'SOS zawsze alarmuje, nawet na wyciszonym czacie lub przy wyłączonych powiadomieniach o wiadomościach.';

  @override
  String get appSettings_sosThroughDnd =>
      'Dzwoni też w trybie Nie przeszkadzać.';

  @override
  String get appSettings_sosLetThroughDnd =>
      'Tryb Nie przeszkadzać go wycisza. Dotknij, aby go przepuścić.';

  @override
  String get appSettings_sosBlocked =>
      'Telefon ma wyłączone alarmy SOS. Dotknij, aby je włączyć.';

  @override
  String get appSettings_sosApple =>
      'Tryby skupienia i tryb cichy nadal mogą go wyciszyć na tym urządzeniu.';

  @override
  String get appSettings_sosOff =>
      'Powiadomienia są wyłączone, więc alarmy SOS też.';

  @override
  String get dialog_noticeTitle => 'Ogłoszenie';

  @override
  String get dialog_noticeText => 'Co wszyscy powinni wiedzieć?';

  @override
  String get dialog_labelTitle => 'Punkt na mapie';

  @override
  String get dialog_note => 'Notatka (opcjonalnie)';

  @override
  String get paste_convertLocation =>
      'To wygląda na link do map. Zamienić na lokalizację?';

  @override
  String get paste_convertEvent =>
      'To wygląda na wydarzenie udostępnione z kalendarza. Zamienić na wydarzenie?';

  @override
  String get paste_convert => 'Zamień';

  @override
  String get paste_resolveFailed => 'Nie udało się rozwinąć linku';

  @override
  String get paste_shortLinkNoPosition =>
      'Ten krótki link nie zawiera pozycji. Otwórz go w aplikacji z mapami i skopiuj współrzędne.';

  @override
  String get pinned_dismiss => 'Zamknij';

  @override
  String get tray_gif => 'GIF';

  @override
  String link_joinChannelBody(String name) {
    return 'Dołączyć do kanału $name?';
  }

  @override
  String link_addContactBody(String name) {
    return 'Dodać $name do kontaktów?';
  }

  @override
  String link_alreadyJoined(String name) {
    return 'Jesteś już w $name';
  }

  @override
  String link_channelJoined(String name) {
    return 'Dołączono do $name';
  }

  @override
  String get map_pickPositionHint => 'Stuknij mapę, aby wybrać pozycję';

  @override
  String get map_legendMesh => 'Sieć mesh';

  @override
  String get chartLegend_title => 'Symbole map morskich';

  @override
  String get chartLegend_sectionBuoys => 'Pławy i stawy';

  @override
  String get chartLegend_sectionLights => 'Światła';

  @override
  String get chartLegend_sectionHazards => 'Niebezpieczeństwa';

  @override
  String get chartLegend_sectionTides => 'Pływy i prądy';

  @override
  String get chartLegend_sectionDepths => 'Głębokości i dno';

  @override
  String get chartLegend_sectionAreas => 'Obszary, tory i linie';

  @override
  String get chartLegend_sectionLandmarks => 'Obiekty orientacyjne';

  @override
  String get chartLegend_sectionAbbreviations => 'Skróty';

  @override
  String get chartLegend_chartNo1 => 'Wszystkie symbole: U.S. Chart No. 1';

  @override
  String get chartLegend_portBuoy => 'Zielona pława walcowa';

  @override
  String get chartLegend_portBuoyHint =>
      'Zostaw ją po lewej, wchodząc od morza';

  @override
  String get chartLegend_starboardBuoy => 'Czerwona pława stożkowa';

  @override
  String get chartLegend_starboardBuoyHint =>
      'Zostaw ją po prawej, wchodząc: czerwona po prawej, gdy wracasz z morza';

  @override
  String get chartLegend_junctionBuoy => 'Pława w poziome pasy';

  @override
  String get chartLegend_junctionBuoyHint =>
      'Rozwidlenie toru: traktuj ją jak kolor jej górnego pasa';

  @override
  String get chartLegend_safeWaterBuoy => 'Pasy czerwono-białe';

  @override
  String get chartLegend_safeWaterBuoyHint =>
      'Bezpieczna woda dookoła, często u wejścia do toru';

  @override
  String get chartLegend_isolatedDangerBuoy => 'Pasy czarno-czerwone';

  @override
  String get chartLegend_isolatedDangerBuoyHint =>
      'Małe niebezpieczeństwo z bezpieczną wodą wokół: trzymaj się z dala';

  @override
  String get chartLegend_specialBuoy => 'Żółta pława';

  @override
  String get chartLegend_specialBuoyHint =>
      'Znak specjalny, nie do prowadzenia nawigacji: kotwicowisko, kabel, badania';

  @override
  String get chartLegend_cardinalBuoy => 'Czarno-żółta';

  @override
  String get chartLegend_cardinalBuoyHint =>
      'Znak kardynalny: mijaj go od strony, którą wskazuje jego nazwa (rzadki w USA)';

  @override
  String get chartLegend_mooringBuoy => 'Pława cumownicza';

  @override
  String get chartLegend_portBeacon => 'Zielona stawa kwadratowa';

  @override
  String get chartLegend_portBeaconHint =>
      'Jak zielona pława: zostaw ją po lewej, wchodząc';

  @override
  String get chartLegend_starboardBeacon => 'Czerwona stawa trójkątna';

  @override
  String get chartLegend_starboardBeaconHint =>
      'Jak czerwona pława: zostaw ją po prawej, wchodząc';

  @override
  String get chartLegend_otherBeacon => 'Stawa rombowa';

  @override
  String get chartLegend_otherBeaconHint =>
      'Informacja lub ostrzeżenie, nie strona toru';

  @override
  String get chartLegend_beaconTower => 'Wieża świetlna lub konstrukcja stawy';

  @override
  String get chartLegend_topmark => 'Znak szczytowy';

  @override
  String get chartLegend_topmarkHint =>
      'Kształt na szczycie znaku uzupełnia jego znaczenie';

  @override
  String get chartLegend_light => 'Światło';

  @override
  String get chartLegend_lightHint =>
      'Purpurowy rozbłysk oznacza światło; jego opis mówi, jak błyska';

  @override
  String get chartLegend_lightExample => 'Błyskowe zielone, co 4 sekundy';

  @override
  String get chartLegend_lightExampleHint =>
      'Opis światła: rytm, kolor, potem okres';

  @override
  String get chartLegend_lightFixed => 'Stałe';

  @override
  String get chartLegend_lightFixedHint => 'Światło ciągłe';

  @override
  String get chartLegend_lightFlashing => 'Błyskowe';

  @override
  String get chartLegend_lightFlashingHint =>
      'Krótkie błyski, dłuższa ciemność pomiędzy';

  @override
  String get chartLegend_lightGroup => 'Grupowe błyskowe';

  @override
  String get chartLegend_lightGroupHint =>
      'Błyski w grupach, tu po 2, potem ciemność';

  @override
  String get chartLegend_lightComposite => 'Złożone grupowe';

  @override
  String get chartLegend_lightCompositeHint =>
      '2 błyski, potem 1: oznacza rozwidlenie toru';

  @override
  String get chartLegend_lightQuick => 'Szybkobłyskowe';

  @override
  String get chartLegend_lightQuickHint => 'Około jednego błysku na sekundę';

  @override
  String get chartLegend_lightIsophase => 'Izofazowe';

  @override
  String get chartLegend_lightIsophaseHint => 'Tyle samo światła co ciemności';

  @override
  String get chartLegend_lightOcculting => 'Przerywane';

  @override
  String get chartLegend_lightOccultingHint => 'Świeci dłużej, niż jest ciemne';

  @override
  String get chartLegend_lightMorse => 'Alfabet Morse\'a A';

  @override
  String get chartLegend_lightMorseHint => 'Krótki, długi: bezpieczna woda';

  @override
  String get chartLegend_lightAlternating => 'Zmienne';

  @override
  String get chartLegend_lightAlternatingHint => 'Zmienia kolor';

  @override
  String get chartLegend_lightColours => 'Białe, czerwone, zielone, żółte';

  @override
  String get chartLegend_lightPeriod => 'Okres';

  @override
  String get chartLegend_lightPeriodHint => 'Sekundy na jeden pełny cykl';

  @override
  String get chartLegend_rock => 'Skała podwodna';

  @override
  String get chartLegend_rockHint => 'Zawsze pod wodą, ale może być płytko';

  @override
  String get chartLegend_rockAwash => 'Skała na poziomie wody';

  @override
  String get chartLegend_rockAwashHint =>
      'Tuż przy powierzchni przy niskiej wodzie';

  @override
  String get chartLegend_rockCovers => 'Skała odsłaniająca się';

  @override
  String get chartLegend_rockCoversHint =>
      'Widoczna przy odpływie, zakryta przy przypływie';

  @override
  String get chartLegend_wreckDangerous => 'Niebezpieczny wrak';

  @override
  String get chartLegend_wreckDangerousHint =>
      'Na tyle płytko, że można w niego uderzyć';

  @override
  String get chartLegend_wreck => 'Wrak';

  @override
  String get chartLegend_wreckHint =>
      'Na tyle głęboko, że łodzie przepłyną nad nim; nie kotwicz';

  @override
  String get chartLegend_wreckShowing => 'Wrak wystający';

  @override
  String get chartLegend_wreckShowingHint => 'Część wystaje nad wodę';

  @override
  String get chartLegend_obstruction => 'Przeszkoda';

  @override
  String get chartLegend_obstructionHint =>
      'Coś na dnie; głębokość, jeśli jest znana';

  @override
  String get chartLegend_foulGround => 'Nieczyste dno';

  @override
  String get chartLegend_foulGroundHint =>
      'Można nad nim przepłynąć, ale nie kotwicz ani nie trałuj';

  @override
  String get chartLegend_hazardArea => 'Granica obszaru niebezpiecznego';

  @override
  String get chartLegend_hazardAreaHint =>
      'W środku skały, wraki lub przeszkody';

  @override
  String get chartLegend_pile => 'Pal lub słupek';

  @override
  String get chartLegend_floodStream => 'Prąd przypływu';

  @override
  String get chartLegend_floodStreamHint => 'Prąd pływowy, gdy woda przybiera';

  @override
  String get chartLegend_ebbStream => 'Prąd odpływu';

  @override
  String get chartLegend_ebbStreamHint => 'Prąd pływowy, gdy woda opada';

  @override
  String get chartLegend_current => 'Prąd';

  @override
  String get chartLegend_currentHint =>
      'Płynie w tę samą stronę niezależnie od pływu';

  @override
  String get chartLegend_rips => 'Sulój lub wiry';

  @override
  String get chartLegend_ripsHint => 'Wzburzona, wirująca woda';

  @override
  String get chartLegend_breakers => 'Przybój';

  @override
  String get chartLegend_breakersHint => 'Fale łamiące się na płyciznach';

  @override
  String get chartLegend_sounding => 'Głębokość';

  @override
  String get chartLegend_soundingHint =>
      'Głębokość przy średniej niskiej wodzie';

  @override
  String get chartLegend_depthContour => 'Izobata';

  @override
  String get chartLegend_depthContourHint => 'Jej opis podaje głębokość';

  @override
  String get chartLegend_drying => 'Osycha przy odpływie';

  @override
  String get chartLegend_dredged => 'Tor pogłębiany';

  @override
  String get chartLegend_dredgedHint => 'Utrzymywany na podanej głębokości';

  @override
  String get chartLegend_swept => 'Obszar wytrałowany';

  @override
  String get chartLegend_sweptHint =>
      'Sprawdzony jako wolny do podanej głębokości';

  @override
  String get chartLegend_unsurveyed => 'Niezbadane';

  @override
  String get chartLegend_unsurveyedHint => 'Głębokości nie zmierzono';

  @override
  String get chartLegend_weed => 'Wodorosty';

  @override
  String get chartLegend_restricted => 'Obszar zastrzeżony';

  @override
  String get chartLegend_restrictedHint =>
      'Wejście ograniczone; ząbki wskazują do środka';

  @override
  String get chartLegend_regulatedLimit => 'Granica obszaru regulowanego';

  @override
  String get chartLegend_regulatedLimitHint =>
      'Kotwicowisko, obszar kablowy, strzelnica i inne: zobacz opis';

  @override
  String get chartLegend_greyLimit => 'Klapowisko, łowisko lub hodowla';

  @override
  String get chartLegend_anchorage => 'Kotwicowisko';

  @override
  String get chartLegend_anchorBerth => 'Stanowisko kotwiczne';

  @override
  String get chartLegend_noAnchoring => 'Zakaz kotwiczenia';

  @override
  String get chartLegend_caution => 'Obszar ostrzegawczy';

  @override
  String get chartLegend_cautionHint => 'Zachowaj tu szczególną ostrożność';

  @override
  String get chartLegend_trafficLane => 'Tor ruchu';

  @override
  String get chartLegend_trafficLaneHint =>
      'Duże statki, w jedną stronę: przecinaj pod kątem prostym';

  @override
  String get chartLegend_separationZone => 'Strefa rozgraniczenia';

  @override
  String get chartLegend_separationZoneHint =>
      'Między torami ruchu: nie wpływaj';

  @override
  String get chartLegend_precautionary => 'Rejon szczególnej ostrożności';

  @override
  String get chartLegend_precautionaryHint => 'Statki się zbiegają: uważaj';

  @override
  String get chartLegend_fairway => 'Tor wodny';

  @override
  String get chartLegend_fairwayHint => 'Główny tor';

  @override
  String get chartLegend_track => 'Zalecana trasa';

  @override
  String get chartLegend_ferry => 'Trasa promu';

  @override
  String get chartLegend_leadingLine => 'Nabieżnik';

  @override
  String get chartLegend_leadingLineHint =>
      'Ustaw jego dwa znaki w jednej linii, aby pozostać w torze';

  @override
  String get chartLegend_cable => 'Kabel podmorski';

  @override
  String get chartLegend_cableHint => 'Nie kotwicz';

  @override
  String get chartLegend_pipeline => 'Rurociąg podmorski';

  @override
  String get chartLegend_pipelineHint => 'Nie kotwicz';

  @override
  String get chartLegend_overhead => 'Kabel napowietrzny';

  @override
  String get chartLegend_overheadHint => 'Jego prześwit jest oznaczony VC';

  @override
  String get chartLegend_tower => 'Wieża';

  @override
  String get chartLegend_windTurbine => 'Turbina wiatrowa';

  @override
  String get chartLegend_chimney => 'Komin';

  @override
  String get chartLegend_mast => 'Maszt lub antena';

  @override
  String get chartLegend_church => 'Kościół lub iglica';

  @override
  String get chartLegend_flagstaff => 'Maszt flagowy';

  @override
  String get chartLegend_dome => 'Kopuła';

  @override
  String get chartLegend_landmark => 'Inny obiekt orientacyjny';

  @override
  String get chartLegend_abbrAnch => 'Kotwicowisko';

  @override
  String get chartLegend_abbrWk => 'Wrak';

  @override
  String get chartLegend_abbrBr => 'Przybój';

  @override
  String get chartLegend_abbrWd => 'Wodorosty';

  @override
  String get chartLegend_abbrVar => 'Deklinacja magnetyczna';

  @override
  String get chartLegend_abbrVc => 'Prześwit pionowy pod mostem lub kablem';

  @override
  String get chartLegend_abbrTr => 'Wieża';

  @override
  String get chartLegend_abbrCh => 'Kościół';

  @override
  String get chartLegend_abbrChy => 'Komin';

  @override
  String get chartLegend_abbrFs => 'Maszt flagowy';

  @override
  String get chartLegend_abbrTk => 'Zbiornik';

  @override
  String get chartLegend_abbrRBn => 'Radiolatarnia';

  @override
  String get chartLegend_abbrCg => 'Stacja Straży Przybrzeżnej';

  @override
  String get chartLegend_abbrRacon =>
      'Radarowy znak odzewowy: widoczny na radarze';

  @override
  String get chartLegend_abbrFog =>
      'Sygnał mgłowy: tyfon, dzwon, gong, gwizd lub syrena';

  @override
  String get chartLegend_abbrVAis => 'Znak wirtualny: widoczny tylko w AIS';

  @override
  String chartLegend_depthRange(String from, String to) {
    return 'od $from do $to';
  }

  @override
  String chartLegend_depthOver(String depth) {
    return 'Głębiej niż $depth';
  }

  @override
  String get parkLegend_title => 'Symbole parków i szlaków';

  @override
  String get parkLegend_campsite => 'Pole namiotowe';

  @override
  String get parkLegend_picnicSite => 'Miejsce na piknik';

  @override
  String get parkLegend_shelter => 'Wiata';

  @override
  String get parkLegend_toilets => 'Toalety';

  @override
  String get parkLegend_drinkingWater => 'Woda pitna';

  @override
  String get parkLegend_parking => 'Parking';

  @override
  String get parkLegend_viewpoint => 'Punkt widokowy';

  @override
  String get parkLegend_attraction => 'Atrakcja';

  @override
  String get parkLegend_gate => 'Brama';

  @override
  String get parkLegend_telephone => 'Telefon';

  @override
  String get parkLegend_information => 'Tablica informacyjna';

  @override
  String get parkLegend_guidepost => 'Drogowskaz';

  @override
  String get roadLegend_title => 'Drogi, szlaki i linie';

  @override
  String get roadLegend_freeway => 'Autostrada';

  @override
  String get roadLegend_majorRoad => 'Droga główna';

  @override
  String get roadLegend_road => 'Droga';

  @override
  String get roadLegend_track => 'Droga gruntowa lub polna';

  @override
  String get roadLegend_trail => 'Szlak';

  @override
  String get roadLegend_walkway => 'Chodnik lub ścieżka rowerowa';

  @override
  String get roadLegend_interstate => 'Autostrada międzystanowa';

  @override
  String get roadLegend_usRoute => 'Droga federalna (US)';

  @override
  String get roadLegend_stateRoute => 'Droga stanowa';

  @override
  String get roadLegend_autobahn => 'Autobahn (Germany)';

  @override
  String get roadLegend_bundesstrasse => 'Bundesstraße (Germany)';

  @override
  String get roadLegend_railway => 'Linia kolejowa';

  @override
  String get roadLegend_stream => 'Rzeka lub strumień';

  @override
  String get roadLegend_contour => 'Poziomica';

  @override
  String get roadLegend_park => 'Granica parku';

  @override
  String get roadLegend_wilderness =>
      'Obszar dzikiej przyrody lub las narodowy';

  @override
  String get roadLegend_boundary => 'Granica stanu lub hrabstwa';

  @override
  String get dialog_noticeExpires => 'Wygasa';

  @override
  String get dialog_noticeNoExpiry => 'Nigdy';

  @override
  String get dialog_noticeExpiryRequired => 'Wybierz datę (wymagane w pokoju)';

  @override
  String get dialog_noticeExpiryTime => 'Godzina';

  @override
  String get dialog_noticeEndOfDay => 'Koniec dnia';

  @override
  String structured_until(String when) {
    return 'Do $when';
  }

  @override
  String get structured_expired => 'Wygasło';

  @override
  String get structured_announcement => 'Komunikat';

  @override
  String structured_locationOf(String name) {
    return 'Lokalizacja: $name';
  }

  @override
  String get reaction_searchHint => 'Szukaj emoji';

  @override
  String get reaction_noResults => 'Nie znaleziono emoji';

  @override
  String get share_qrAndLink => 'Udostępnij kod QR i link';

  @override
  String get share_roomTitle => 'Udostępnij pokój';

  @override
  String get share_contactTitle => 'Udostępnij kontakt';

  @override
  String get share_roomInstructions =>
      'Zeskanuj kod QR, aby dodać ten pokój. Do zalogowania potrzebne będzie jego hasło.';

  @override
  String get share_contactInstructions =>
      'Zeskanuj kod QR, aby dodać ten kontakt.';

  @override
  String get clearChat_body =>
      'Usuń wiadomości tego czatu z tego urządzenia. Nowe wiadomości nadal będą tu przychodzić.';

  @override
  String get clearChat_olderThanDay => 'Starsze niż 1 dzień';

  @override
  String get clearChat_olderThanWeek => 'Starsze niż 1 tydzień';

  @override
  String get clearChat_olderThanMonth => 'Starsze niż 1 miesiąc';

  @override
  String get clearChat_everything => 'Wszystkie wiadomości';

  @override
  String get chats_markAllRead => 'Oznacz wszystkie jako przeczytane';

  @override
  String chats_markAllReadBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Oznaczyć $count czatów jako przeczytane?',
      many: 'Oznaczyć $count czatów jako przeczytane?',
      few: 'Oznaczyć $count czaty jako przeczytane?',
      one: 'Oznaczyć $count czat jako przeczytany?',
    );
    return '$_temp0';
  }

  @override
  String get chats_markRead => 'Oznacz';

  @override
  String get chats_nothingUnread => 'Brak nieprzeczytanych wiadomości';

  @override
  String chats_markShownReadBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Oznaczyć $count widocznych czatów jako przeczytane?',
      many: 'Oznaczyć $count widocznych czatów jako przeczytane?',
      few: 'Oznaczyć $count widoczne czaty jako przeczytane?',
      one: 'Oznaczyć 1 widoczny czat jako przeczytany?',
    );
    return '$_temp0';
  }

  @override
  String get chats_filterAll => 'Wszystkie';

  @override
  String get chats_filterUnread => 'Nieprzeczytane';

  @override
  String get chats_filterChannels => 'Kanały';

  @override
  String get chats_filterPeople => 'Osoby';

  @override
  String get chats_filterRooms => 'Pokoje';

  @override
  String chats_filterEmpty(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'channels': 'Brak kanałów',
      'people': 'Brak czatów z osobami',
      'rooms': 'Brak pokoi',
      'other': 'Brak czatów',
    });
    return '$_temp0';
  }

  @override
  String chats_filterEmptyUnread(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'channels': 'Brak nieprzeczytanych kanałów',
      'people': 'Brak nieprzeczytanych czatów z osobami',
      'rooms': 'Brak nieprzeczytanych pokoi',
      'other': 'Brak nieprzeczytanych czatów',
    });
    return '$_temp0';
  }

  @override
  String get chats_filterShowAll => 'Pokaż wszystkie';

  @override
  String get chats_draft => 'Szkic';

  @override
  String get chats_traxLabel => 'TRAX';

  @override
  String get chats_muted => 'Wyciszony';

  @override
  String get chats_pin => 'Przypnij';

  @override
  String get chats_unpin => 'Odepnij';

  @override
  String get chats_pinned => 'Przypięty';

  @override
  String chats_pinLimit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Możesz przypiąć maksymalnie $count czatów',
      many: 'Możesz przypiąć maksymalnie $count czatów',
      few: 'Możesz przypiąć maksymalnie $count czaty',
      one: 'Możesz przypiąć 1 czat',
    );
    return '$_temp0';
  }

  @override
  String get chatIcon_change => 'Zmień ikonę';

  @override
  String get chatIcon_onlyHere => 'Tylko na tym telefonie';

  @override
  String get chatIcon_emoji => 'Emoji';

  @override
  String get chatIcon_icons => 'Ikony';

  @override
  String get chatIcon_photo => 'Zdjęcie';

  @override
  String get chatIcon_moreEmoji => 'Więcej emoji';

  @override
  String get chatIcon_pickEmoji => 'Wybierz emoji';

  @override
  String get chatIcon_choosePhoto => 'Wybierz zdjęcie';

  @override
  String get chatIcon_takePhoto => 'Zrób zdjęcie';

  @override
  String get chatIcon_remove => 'Usuń ikonę';

  @override
  String get chatIcon_cropTitle => 'Przesuń i skaluj';

  @override
  String get chatIcon_usePhoto => 'Użyj zdjęcia';

  @override
  String get chatIconName_trax => 'MeshTrax';

  @override
  String get chatIconName_tower => 'Maszt';

  @override
  String get chatIconName_radio => 'Radio';

  @override
  String get chatIconName_test => 'Test';

  @override
  String get chatIconName_signal => 'Sygnał';

  @override
  String get chatIconName_bot => 'Bot';

  @override
  String get chatIconName_sos => 'SOS';

  @override
  String get chatIconName_alert => 'Ostrzeżenie';

  @override
  String get chatIconName_medical => 'Medycyna';

  @override
  String get chatIconName_fire => 'Ogień';

  @override
  String get chatIconName_quake => 'Trzęsienie ziemi';

  @override
  String get chatIconName_power => 'Prąd';

  @override
  String get chatIconName_weather => 'Pogoda';

  @override
  String get chatIconName_sun => 'Słońce';

  @override
  String get chatIconName_snow => 'Śnieg';

  @override
  String get chatIconName_mountain => 'Góry';

  @override
  String get chatIconName_forest => 'Las';

  @override
  String get chatIconName_water => 'Woda';

  @override
  String get chatIconName_map => 'Mapa';

  @override
  String get chatIconName_flag => 'Flaga';

  @override
  String get chatIconName_camp => 'Obóz';

  @override
  String get chatIconName_waves => 'Fale';

  @override
  String get chatIconName_sailing => 'Żeglarstwo';

  @override
  String get chatIconName_anchor => 'Kotwica';

  @override
  String get chatIconName_hike => 'Wędrówki';

  @override
  String get chatIconName_vehicle => 'Pojazd';

  @override
  String get chatIconName_motorcycle => 'Motocykl';

  @override
  String get chatIconName_bicycle => 'Rower';

  @override
  String get chatIconName_boat => 'Łódź';

  @override
  String get chatIconName_aircraft => 'Samolot';

  @override
  String get chatIconName_city => 'Miasto';

  @override
  String get chatIconName_home => 'Dom';

  @override
  String get chatIconName_group => 'Grupa';

  @override
  String get chatIconName_family => 'Rodzina';

  @override
  String get chatIconName_heart => 'Serce';

  @override
  String get chatIconName_star => 'Gwiazda';

  @override
  String get chatIconName_chat => 'Czat';

  @override
  String get chatIconName_news => 'Aktualności';

  @override
  String get chatIconName_event => 'Wydarzenie';

  @override
  String get chatIconName_fun => 'Zabawa';

  @override
  String get chatIconName_book => 'Książka';

  @override
  String get chatIconName_code => 'Kod';

  @override
  String get contact_teleBlockedTitle => 'Zablokowane przez Twoje radio';

  @override
  String contact_teleBlockedBody(String name) {
    return 'Ustawienia prywatności Twojego radia nie udostępniają tego nikomu, więc $name tego nie otrzyma. Zmienić je, aby otrzymywały to kontakty, którym pozwolisz?';
  }

  @override
  String get contact_teleNotNow => 'Nie teraz';

  @override
  String contact_teleRadioDenies(String mode) {
    return 'Twoje radio nie udostępnia tego nikomu ($mode)';
  }

  @override
  String contact_teleRadioAllowsAll(String mode) {
    return 'Twoje radio udostępnia to wszystkim ($mode)';
  }

  @override
  String get contact_sharesPosition => 'Może pobrać Twoją lokalizację';

  @override
  String get pathfinder_meshTitle => 'Inna sieć?';

  @override
  String pathfinder_meshSwitchBody(String other, String graph) {
    return 'Większość przekaźników usłyszanych od połączenia jest na mapie Pathfindera „$other”, a nie „$graph”. Przełączyć na nią?';
  }

  @override
  String get pathfinder_meshSwitch => 'Przełącz';

  @override
  String get pathfinder_meshKeep => 'Zostaw tę';

  @override
  String get pathfinder_graphNameTitle => 'Nazwa nowej mapy';

  @override
  String get pathfinder_graphNameHint => 'Na przykład Waszyngton';

  @override
  String get pathfinder_graphCreate => 'Utwórz';

  @override
  String get route_pathPaved => 'Asfalt';

  @override
  String get route_pathDirt => 'Szuter';

  @override
  String get route_pathHiking => 'Pieszo';

  @override
  String route_minutes(int minutes) {
    return '$minutes min';
  }

  @override
  String route_hoursMinutes(int hours, int minutes) {
    return '$hours godz. $minutes min';
  }

  @override
  String route_to(String destination) {
    return 'Cel: $destination';
  }

  @override
  String get route_clear => 'Wyczyść trasę';

  @override
  String get route_finding => 'Wyznaczanie trasy…';

  @override
  String get route_none => 'Nie znaleziono trasy';

  @override
  String route_endsShortPaved(String distance, String destination) {
    return 'Trasa kończy się $distance przed celem ($destination), bo dalej nie ma asfaltu.';
  }

  @override
  String route_endsShortDirt(String distance, String destination) {
    return 'Trasa kończy się $distance przed celem ($destination), bo dalej nie ma drogi.';
  }

  @override
  String route_endsShortHiking(String distance, String destination) {
    return 'Trasa kończy się $distance przed celem ($destination), bo dalej nie ma szlaków.';
  }

  @override
  String get route_directions => 'Wskazówki';

  @override
  String get route_here => 'Trasa do tego miejsca';

  @override
  String route_destinationNow(String destination) {
    return 'Obecny cel: $destination';
  }

  @override
  String route_startNow(String start) {
    return 'Obecny start: $start';
  }

  @override
  String get route_startNowYou => 'Obecny start: Twoja pozycja';

  @override
  String route_from(String start) {
    return 'Start: $start';
  }

  @override
  String get route_fromYou => 'Start: Twoja pozycja';

  @override
  String get route_useMyPosition => 'Użyj mojej pozycji';

  @override
  String get route_noHeights => 'Brak danych o wysokości dla tego obszaru.';

  @override
  String get route_noHeightsHiking =>
      'Brak danych o wysokości dla tego obszaru, więc czas nie uwzględnia podejść.';

  @override
  String get route_options => 'Opcje trasy';

  @override
  String get route_optionsReset => 'Resetuj';

  @override
  String get route_prefer => 'Preferuj';

  @override
  String get route_dirtFastest => 'Najszybsza';

  @override
  String get route_dirtBalanced => 'Wyważona';

  @override
  String get route_dirtDirect => 'Najkrótsza';

  @override
  String get route_dirtFastestHelp =>
      'Drogi gruntowe tylko tam, gdzie są szybsze.';

  @override
  String get route_dirtBalancedHelp =>
      'Droga gruntowa, gdy wyraźnie skraca trasę.';

  @override
  String get route_dirtDirectHelp =>
      'Najkrótsza trasa, nawet po najwolniejszych drogach gruntowych.';

  @override
  String get route_avoid => 'Unikaj';

  @override
  String get route_avoidHighways => 'Autostrady';

  @override
  String get route_avoidTolls => 'Drogi płatne';

  @override
  String get route_avoidFerries => 'Promy';

  @override
  String get route_hardestTrail => 'Najtrudniejszy szlak';

  @override
  String get route_trailT1 => 'T1 Wędrówka';

  @override
  String get route_trailT2 => 'T2 Wędrówka górska';

  @override
  String get route_trailT3 => 'T3 Wymagająca wędrówka górska';

  @override
  String get route_trailT4 => 'T4 Wędrówka alpejska';

  @override
  String get route_trailT5 => 'T5 Wymagająca wędrówka alpejska';

  @override
  String get route_trailT6 => 'T6 Trudna wędrówka alpejska';

  @override
  String get route_climbs => 'Podejścia';

  @override
  String get route_climbsAvoid => 'Unikaj';

  @override
  String get route_climbsSome => 'Trochę';

  @override
  String get route_climbsAny => 'Obojętnie';

  @override
  String get route_pace => 'Tempo';

  @override
  String get route_paceSlow => 'Wolne';

  @override
  String get route_paceNormal => 'Normalne';

  @override
  String get route_paceFast => 'Szybkie';

  @override
  String get place_nrhp => 'Narodowy Rejestr Miejsc Historycznych';

  @override
  String get place_textCredit => 'Tekst: Wikipedia, CC BY-SA 4.0';

  @override
  String get place_readOnWikipedia => 'Czytaj w Wikipedii';

  @override
  String place_photoCredit(String author, String licence) {
    return 'Zdjęcie: $author, $licence';
  }

  @override
  String get search_hint => 'Szukaj miejsc, adresów lub współrzędnych';

  @override
  String get search_noPlaces =>
      'Pobierz \"Ciekawe miejsca\", aby wyszukiwać miejsca. Współrzędne działają i bez tego.';

  @override
  String get search_noResults => 'Brak wyników';

  @override
  String search_near(String name) {
    return 'w pobliżu $name';
  }

  @override
  String get coordFormat_decimalDegrees => 'Stopnie dziesiętne';

  @override
  String get coordFormat_degreesMinutes => 'Stopnie i minuty';

  @override
  String get coordFormat_dms => 'Stopnie, minuty, sekundy';

  @override
  String get coordFormat_utm => 'UTM';

  @override
  String get coordFormat_mgrs => 'MGRS / USNG';

  @override
  String get coordFormat_maidenhead => 'Lokator Maidenhead';

  @override
  String get coordFormat_geohash => 'Geohash';

  @override
  String get poiKind_peak => 'Szczyt';

  @override
  String get poiKind_volcano => 'Wulkan';

  @override
  String get poiKind_saddle => 'Siodło';

  @override
  String get poiKind_pass => 'Przełęcz';

  @override
  String get poiKind_spring => 'Źródło';

  @override
  String get poiKind_hotSpring => 'Gorące źródło';

  @override
  String get poiKind_waterfall => 'Wodospad';

  @override
  String get poiKind_cave => 'Jaskinia';

  @override
  String get poiKind_arch => 'Łuk skalny';

  @override
  String get poiKind_glacier => 'Lodowiec';

  @override
  String get poiKind_rock => 'Skała';

  @override
  String get poiKind_cliff => 'Urwisko';

  @override
  String get poiKind_beach => 'Plaża';

  @override
  String get poiKind_trailhead => 'Początek szlaku';

  @override
  String get poiKind_campground => 'Pole namiotowe';

  @override
  String get poiKind_picnicSite => 'Miejsce na piknik';

  @override
  String get poiKind_hut => 'Chata';

  @override
  String get poiKind_shelter => 'Wiata';

  @override
  String get poiKind_drinkingWater => 'Woda pitna';

  @override
  String get poiCaveat_spring => 'Może być wyschnięte lub niebezpieczne';

  @override
  String get poiCaveat_drinkingWater => 'Może być zakręcona';

  @override
  String get poiKind_toilets => 'Toalety';

  @override
  String get poiKind_viewpoint => 'Punkt widokowy';

  @override
  String get poiKind_attraction => 'Atrakcja';

  @override
  String get poiKind_observatory => 'Obserwatorium';

  @override
  String get poiKind_zoo => 'Ogród zoologiczny';

  @override
  String get poiKind_themePark => 'Park rozrywki';

  @override
  String get poiKind_placeOfWorship => 'Place of worship';

  @override
  String get poiKind_mine => 'Kopalnia';

  @override
  String get poiKind_mineShaft => 'Szyb górniczy';

  @override
  String get poiKind_adit => 'Sztolnia';

  @override
  String get poiKind_ghostTown => 'Miasto widmo';

  @override
  String get poiKind_ruins => 'Ruiny';

  @override
  String get poiKind_monument => 'Pomnik';

  @override
  String get poiKind_memorial => 'Miejsce pamięci';

  @override
  String get poiKind_fort => 'Fortyfikacja';

  @override
  String get poiKind_historic => 'Miejsce historyczne';

  @override
  String get poiKind_rangerStation => 'Posterunek strażników';

  @override
  String get poiKind_visitorCenter => 'Centrum dla zwiedzających';

  @override
  String get poiKind_hospital => 'Szpital';

  @override
  String get poiKind_police => 'Policja';

  @override
  String get poiKind_fireStation => 'Straż pożarna';

  @override
  String get poiKind_emergencyPhone => 'Telefon alarmowy';

  @override
  String get poiKind_fuel => 'Stacja paliw';

  @override
  String get poiKind_restArea => 'Miejsce odpoczynku';

  @override
  String get poiKind_travelCenter => 'Miejsce obsługi podróżnych';

  @override
  String get poiKind_museum => 'Muzeum';

  @override
  String get poiKind_city => 'Miasto';

  @override
  String get poiKind_town => 'Miejscowość';

  @override
  String get poiKind_locality => 'Obszar';

  @override
  String get poiKind_lake => 'Jezioro';

  @override
  String get poiKind_river => 'Rzeka';

  @override
  String get poiKind_valley => 'Dolina';

  @override
  String get poiKind_range => 'Pasmo górskie';

  @override
  String get poiKind_trail => 'Szlak';

  @override
  String get poiKind_dirtRoad => 'Droga gruntowa';

  @override
  String get poiKind_road => 'Droga';

  @override
  String get poiKind_address => 'Adres';

  @override
  String get poiKind_place => 'Miejsce';

  @override
  String get offlineMaps_kindRouting => 'Planowanie tras';

  @override
  String get offlineMaps_kindRoutingDetail =>
      'Trasy po szlakach, drogach gruntowych i asfaltowych';

  @override
  String get offlineMaps_kindPoi => 'Ciekawe miejsca';

  @override
  String get offlineMaps_kindPoiDetail =>
      'Miejsca do wyszukiwania, z Wikipedią';

  @override
  String get offlineMaps_kindAddresses => 'Adresy';

  @override
  String get offlineMaps_kindAddressesDetail => 'Adresy domów do wyszukiwania';

  @override
  String get offlineMaps_useDrive => 'Użyj nośnika';

  @override
  String offlineMaps_onDrive(String name, String date) {
    return 'Mapy z nośnika $name, z $date';
  }

  @override
  String get offlineMaps_backToInternet => 'Wróć do internetu';

  @override
  String get offlineMaps_keepOpen =>
      'Instalowanie z nośnika. Nie zamykaj MeshTrax.';

  @override
  String get offlineMaps_driveRemoved =>
      'Nośnik został odłączony. Znowu widać mapy z internetu.';

  @override
  String get offlineMaps_readingDrive => 'Odczytywanie nośnika…';

  @override
  String get offlineMaps_noMapsOnDrive =>
      'Brak tam map MeshTrax. Wybierz folder MeshTrax-maps na nośniku.';

  @override
  String offlineMaps_driveError(String error) {
    return 'Nie można odczytać nośnika: $error';
  }

  @override
  String get offlineMaps_stopDriveTitle => 'Przerwać instalowanie z nośnika?';

  @override
  String get offlineMaps_stopDriveBody =>
      'To, co już zainstalowano, zostanie na tym urządzeniu.';

  @override
  String get offlineMaps_stopDrive => 'Przerwij';

  @override
  String get offlineMaps_keepInstalling => 'Kontynuuj';

  @override
  String offlineMaps_install(String size) {
    return 'Zainstaluj $size';
  }

  @override
  String get offlineMaps_installTotal => 'Zainstaluj';

  @override
  String get offlineMaps_routingDriveOlder =>
      'To urządzenie ma nowsze dane tras niż nośnik.';

  @override
  String get offlineMaps_routingDriveIncomplete =>
      'Dane tras na nośniku nie obejmują wszystkich regionów tego urządzenia.';

  @override
  String get offlineMaps_kindWaterRouting => 'Planowanie tras po wodzie';

  @override
  String get offlineMaps_kindWaterRoutingDetail => 'Trasy po wodzie';

  @override
  String get offlineMaps_waterRoutingWithChart =>
      'Trasy po wodzie. Pobierze się też mapa morska tego obszaru.';

  @override
  String get offlineMaps_waterRoutingUpdatesChart =>
      'Trasy po wodzie. Mapa morska tego obszaru też się zaktualizuje.';

  @override
  String get offlineMaps_waterRoutingRebuilding =>
      'W przebudowie dla nowych map morskich';

  @override
  String get map_search => 'Szukaj';

  @override
  String get map_fullScreen => 'Pełny ekran';

  @override
  String get map_leaveFullScreen => 'Wyjdź z pełnego ekranu';

  @override
  String get map_fullScreenHintBack =>
      'Aby wyjść z pełnego ekranu, naciśnij Wstecz lub stuknij ten sam przycisk.';

  @override
  String get map_fullScreenHintTap =>
      'Aby wyjść z pełnego ekranu, stuknij ten sam przycisk.';

  @override
  String get map_fullScreenHintKey =>
      'Aby wyjść z pełnego ekranu, naciśnij Esc lub kliknij ten sam przycisk.';

  @override
  String get route_fromHere => 'Trasa z tego miejsca';

  @override
  String get route_startSet => 'Ustawiono start trasy. Teraz wybierz cel.';

  @override
  String get route_noStart =>
      'Brak punktu startowego. Naciśnij i przytrzymaj mapę, a potem wybierz \"Trasa z tego miejsca\".';

  @override
  String get route_noData =>
      'Pobierz \"Planowanie tras\" dla tego regionu w Mapach offline.';

  @override
  String get route_pin => 'Upuszczona pinezka';

  @override
  String get water_yourBoat => 'Twoja łódź';

  @override
  String get water_yourBoatIntro =>
      'Każda trasa po wodzie uwzględnia te ustawienia. Możesz je później zmienić w Opcjach trasy.';

  @override
  String water_boatDraft(String draft, String keel) {
    return 'zanurzenie $draft + $keel';
  }

  @override
  String water_boatOffLand(String distance) {
    return '$distance od lądu';
  }

  @override
  String water_boatMast(String height) {
    return 'maszt $height';
  }

  @override
  String get water_classRestricted => 'Obszar zastrzeżony';

  @override
  String get water_classCaution => 'Obszar ostrzegawczy';

  @override
  String get water_classMilitary => 'Obszar wojskowy';

  @override
  String get water_classAnchorage => 'Kotwicowisko';

  @override
  String get water_classDumping => 'Klapowisko';

  @override
  String get water_classTrafficLane => 'Tor ruchu';

  @override
  String get water_classSeparation => 'Strefa rozgraniczenia';

  @override
  String get water_classPrecautionary => 'Rejon szczególnej ostrożności';

  @override
  String get water_classInshoreTraffic => 'Strefa ruchu przybrzeżnego';

  @override
  String get water_classMarineFarm => 'Hodowla morska';

  @override
  String get water_classBridge => 'Most';

  @override
  String get water_classCable => 'Kabel napowietrzny';

  @override
  String get water_classPipe => 'Rurociąg napowietrzny';

  @override
  String get water_classConveyor => 'Przenośnik';

  @override
  String get water_classGate => 'Wrota';

  @override
  String get water_movedLand =>
      'ten punkt jest na lądzie lub poza mapami morskimi';

  @override
  String get water_movedShallow => 'jest tam za płytko';

  @override
  String get water_movedHazard =>
      'w pobliżu jest przeszkoda, nad którą jest za płytko dla łodzi';

  @override
  String get water_movedNoEntry => 'wpływanie jest tam zabronione';

  @override
  String get water_movedMast => 'coś tam jest niżej niż maszt';

  @override
  String water_startMoved(String distance, String why) {
    return 'Trasa zaczyna się $distance od wybranego punktu: $why.';
  }

  @override
  String water_endMoved(String distance, String why) {
    return 'Trasa kończy się $distance od wybranego punktu: $why.';
  }

  @override
  String water_endsShortDepth(
    String distance,
    String destination,
    String band,
    String draft,
  ) {
    return 'Trasa kończy się $distance przed celem ($destination): głębokość według mapy $band. Przepłyną łodzie o zanurzeniu do $draft.';
  }

  @override
  String water_endsShortTooShallow(
    String distance,
    String destination,
    String band,
  ) {
    return 'Trasa kończy się $distance przed celem ($destination): głębokość według mapy $band, za płytko, by przepłynąć.';
  }

  @override
  String water_endsShortMast(
    String distance,
    String destination,
    String objects,
  ) {
    return 'Trasa kończy się $distance przed celem ($destination): za nisko dla masztu – $objects.';
  }

  @override
  String water_endsShortNoWater(String distance, String destination) {
    return 'Trasa kończy się $distance przed celem ($destination): na mapach nie ma wody, która by je łączyła.';
  }

  @override
  String water_endsShortTooLong(String distance, String destination) {
    return 'Trasa kończy się $distance przed celem ($destination): to za daleko na jedną trasę. Zaplanuj ją w częściach.';
  }

  @override
  String water_leastDepth(String depth) {
    return 'Najmniejsza głębokość: $depth według mapy';
  }

  @override
  String water_lowestClearance(String height) {
    return 'Najniższy prześwit $height';
  }

  @override
  String water_lowestClearanceUnder(String height, String name) {
    return 'Najniższy prześwit $height, $name';
  }

  @override
  String water_shallower(String depth) {
    return 'Płycej niż $depth';
  }

  @override
  String get water_poorSurvey => 'Słabo zbadane';

  @override
  String get water_needsOpening => 'wymaga otwarcia';

  @override
  String get water_magneticModelOld =>
      'Namiary z modelu magnetycznego ważnego do 2030 r.';

  @override
  String water_couldntKeep(String distance) {
    return 'Bliżej niż $distance od lądu';
  }

  @override
  String get water_onTheWay => 'Po drodze';

  @override
  String water_stretch(String length, String from) {
    return '$length, po $from od startu';
  }

  @override
  String get water_speed => 'Prędkość';

  @override
  String get water_draft => 'Zanurzenie';

  @override
  String get water_underKeel => 'Zapas pod kilem';

  @override
  String get water_preferDepth => 'Preferowana głębokość';

  @override
  String get water_none => 'Brak';

  @override
  String get water_mastHeight => 'Wysokość masztu';

  @override
  String get water_offLand => 'Odległość od lądu';

  @override
  String get water_avoidLanes => 'Tory ruchu';

  @override
  String get water_avoidSecurity => 'Strefy bezpieczeństwa';

  @override
  String get water_avoidOpening => 'Mosty ruchome';

  @override
  String get water_notForNavigation => 'Nie do nawigacji';

  @override
  String get water_noData =>
      'Pobierz „Planowanie tras po wodzie” dla tego obszaru map morskich w Mapach offline.';

  @override
  String water_routingMissing(String area) {
    return 'Planowania tras po wodzie dla $area nie ma na tym telefonie.';
  }

  @override
  String get route_onLand => 'Trasa po lądzie';

  @override
  String get route_onWater => 'Trasa po wodzie';

  @override
  String get water_noTiles => 'Tu nie ma planowania tras po wodzie';

  @override
  String get water_mixedBuilds =>
      'Zaktualizuj planowanie tras po wodzie w Mapach offline: jego obszary pochodzą z różnych wersji.';

  @override
  String get water_noWater => 'Tu nie ma wody, po której łódź może płynąć';

  @override
  String water_unchartedSpans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pod $count przęsłami bez prześwitu podanego na mapie',
      many: 'Pod $count przęsłami bez prześwitu podanego na mapie',
      few: 'Pod $count przęsłami bez prześwitu podanego na mapie',
      one: 'Pod 1 przęsłem bez prześwitu podanego na mapie',
    );
    return '$_temp0';
  }

  @override
  String get appSettings_coordinateFormat => 'Format współrzędnych';

  @override
  String get map_copyPosition => 'Kopiuj pozycję';

  @override
  String get sheet_copyKey => 'Kopiuj klucz';

  @override
  String get poiKind_park => 'Park';

  @override
  String get poiKind_protectedArea => 'Obszar chroniony';

  @override
  String get common_more => 'Więcej';

  @override
  String get common_less => 'Mniej';

  @override
  String get locationSharing_noPosition =>
      'Twoje radio nie ma jeszcze lokalizacji, więc nikt jej nie widzi';

  @override
  String get locationSharing_adverts => 'Lokalizacja w ogłoszeniach';

  @override
  String get dialog_positionHint => 'Wklej współrzędne lub link do mapy';

  @override
  String get dialog_positionUnreadable => 'Nie można tu odczytać pozycji';

  @override
  String get locationSharing_share => 'Udostępniaj moją lokalizację';

  @override
  String get chats_advertise => 'Ogłoszenie';

  @override
  String get tray_drawing => 'Rysunek';

  @override
  String get drawing_tabDraw => 'Rysuj';

  @override
  String get drawing_tabPaste => 'Wklej';

  @override
  String get drawing_toolPen => 'Pióro';

  @override
  String get drawing_toolLine => 'Linia';

  @override
  String get drawing_toolRect => 'Prostokąt';

  @override
  String get drawing_toolCircle => 'Okrąg';

  @override
  String get drawing_toolEllipse => 'Elipsa';

  @override
  String get drawing_toolArrow => 'Strzałka';

  @override
  String get drawing_undo => 'Cofnij';

  @override
  String get drawing_caption => 'Podpis';

  @override
  String get drawing_captionHint => 'Opcjonalny, widoczny pod rysunkiem';

  @override
  String drawing_bytes(int used, int max) {
    return 'Bajty: $used / $max';
  }

  @override
  String drawing_points(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count punktów',
      many: '$count punktów',
      few: '$count punkty',
      one: '$count punkt',
    );
    return '$_temp0';
  }

  @override
  String get drawing_keptAll => 'Zachowano wszystkie narysowane punkty.';

  @override
  String drawing_simplified(String percent) {
    return 'Uproszczono: linie odbiegają od oryginału najwyżej o $percent% rozmiaru rysunku.';
  }

  @override
  String get drawing_tooDetailed =>
      'Nawet po uproszczeniu rysunek jest zbyt szczegółowy, by zmieścić się w jednej wiadomości. Cofnij kreskę albo użyj kształtów, które zajmują znacznie mniej miejsca.';

  @override
  String get drawing_empty => 'Rysuj palcem albo wybierz kształt.';

  @override
  String get drawing_pasteHint =>
      'Wklej plik SVG lub dane ścieżki, np. M10 10h80v80H10z';

  @override
  String get drawing_pasteUse => 'Użyj tego SVG';

  @override
  String get drawing_pasteNote =>
      'Kolory i wypełnienia nie są przesyłane: odbiorca zobaczy tylko linie w kolorze swojego pióra.';

  @override
  String get drawing_pasteEmpty => 'Najpierw wklej kod SVG lub dane ścieżki.';

  @override
  String get drawing_pasteTooBig =>
      'To jest zbyt duże lub zbyt szczegółowe do odczytania. Wklej mniejszy plik SVG.';

  @override
  String get drawing_pasteUnreadable =>
      'To nie jest SVG, które aplikacja potrafi odczytać.';

  @override
  String get drawing_pasteNothing =>
      'W tym SVG nie ma nic widocznego do narysowania.';

  @override
  String get drawing_copySvg => 'Kopiuj SVG';

  @override
  String get appSettings_drawings => 'Rysunki';

  @override
  String get appSettings_drawingsSubtitle =>
      'Obrazki wysyłane jako SVG i to, jak tu wyglądają';

  @override
  String get drawingSettings_show => 'Pokaż rysunki';

  @override
  String get drawingSettings_showSubtitle =>
      'Po wyłączeniu zamiast nich widać kod SVG';

  @override
  String get drawingSettings_penColor => 'Kolor pióra';

  @override
  String get drawingSettings_colorCode => 'Kod koloru';

  @override
  String get drawingSettings_lineWidth => 'Grubość linii';

  @override
  String get drawingSettings_glow => 'Poświata';

  @override
  String get drawingSettings_scanlines => 'Linie skanowania';

  @override
  String get drawing_toolRoute => 'Trasa';

  @override
  String get drawing_toolX => 'Krzyżyk';

  @override
  String get drawing_routeHint =>
      'Stukaj, aby dodawać punkty. Stuknij ostatni jeszcze raz, aby zakończyć.';

  @override
  String get drawing_mapNone => 'Bez mapy';

  @override
  String get drawing_mapUsgs => 'USGS';

  @override
  String get drawing_drawHere => 'Rysuj tutaj';

  @override
  String get drawing_moveMap => 'Przesuń mapę';

  @override
  String get drawing_mapHint =>
      'Przesuń i przybliż mapę do wybranego miejsca, a potem stuknij „Rysuj tutaj”.';

  @override
  String drawing_mapAcross(String map, String distance) {
    return '$map, $distance wszerz';
  }

  @override
  String get drawing_mapNotDownloaded => 'Ten obszar nie został pobrany';

  @override
  String get listFilter_hopsAway => 'Liczba skoków';

  @override
  String get listFilter_lastHeard => 'Ostatnio słyszane';

  @override
  String get listFilter_heardAnyTime => 'Dowolny czas';

  @override
  String get listFilter_heardHour => 'Ostatnia godzina';

  @override
  String get listFilter_heardTwoDays => 'Ostatnie 48 godzin';

  @override
  String get listFilter_heardWeek => 'Ostatnie 7 dni';

  @override
  String settings_radioFirmware(String version) {
    return 'Firmware radia $version';
  }

  @override
  String get settings_locationTapMap =>
      'Dotknij mapy, aby ustawić pozycję, lub wpisz liczby.';

  @override
  String get settings_locationGpsNote =>
      'Przy włączonym GPS radio zastępuje tę pozycję, gdy tylko GPS ustali położenie.';

  @override
  String get settings_gpsSleep => 'Uśpienie GPS';

  @override
  String get settings_gpsSleepAlwaysOn => 'Zawsze włączony';

  @override
  String settings_gpsSleepMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Budzi się co $count minuty',
      many: 'Budzi się co $count minut',
      few: 'Budzi się co $count minuty',
      one: 'Budzi się co minutę',
    );
    return '$_temp0';
  }

  @override
  String settings_gpsSleepHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Budzi się co $count godziny',
      many: 'Budzi się co $count godzin',
      few: 'Budzi się co $count godziny',
      one: 'Budzi się co godzinę',
    );
    return '$_temp0';
  }

  @override
  String get settings_gpsSleepNote =>
      'Oszczędza energię. Pozycja może być tak stara.';

  @override
  String get settings_gpsSleepFailed => 'Radio nie zmieniło uśpienia GPS';

  @override
  String get settings_gpsSleepTrax =>
      'TRAX utrzymuje go włączonym, dopóki nie wyjdziesz';

  @override
  String contacts_hopsAway(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count skoku',
      many: '$count skoków',
      few: '$count skoki',
      one: '1 skok',
      zero: 'Bezpośrednio',
    );
    return '$_temp0';
  }

  @override
  String get los_lineOfSight => 'Linia widoczności';

  @override
  String get los_reachFromMe => 'Zasięg radia z mojej pozycji';

  @override
  String get los_lineFromMe => 'Linia widoczności z mojej pozycji';

  @override
  String get los_reachFromHere => 'Zasięg radia stąd';

  @override
  String los_reachFrom(String name) {
    return 'Zasięg radia: $name';
  }

  @override
  String get los_reach => 'Zasięg radia';

  @override
  String get los_clear => 'Czysto';

  @override
  String get los_marginal => 'Na granicy';

  @override
  String get los_blocked => 'Zasłonięte';

  @override
  String get los_cantTell => 'Nie wiadomo';

  @override
  String get los_checking => 'Sprawdzanie…';

  @override
  String get los_failed => 'Nie udało się tu wyznaczyć linii widoczności.';

  @override
  String get los_pickTarget => 'Stuknij osobę lub miejsce na mapie.';

  @override
  String get los_noPosition =>
      'Twoja pozycja nie jest jeszcze znana. Stuknij mapę, aby zacząć stamtąd.';

  @override
  String get los_nothingInWay => 'Brak przeszkód.';

  @override
  String los_groundAbove(String distance, String height) {
    return 'Teren w odległości $distance od ciebie jest $height nad linią.';
  }

  @override
  String los_groundAboveStart(String distance, String height) {
    return 'Teren w odległości $distance od startu jest $height nad linią.';
  }

  @override
  String los_groundWithin(String distance, String height) {
    return 'Teren w odległości $distance od ciebie zbliża się do linii na $height.';
  }

  @override
  String los_groundWithinStart(String distance, String height) {
    return 'Teren w odległości $distance od startu zbliża się do linii na $height.';
  }

  @override
  String get los_higherHelps => 'Pomoże wyższe miejsce lub wyższa antena.';

  @override
  String los_noContours(String length) {
    return 'Brak poziomic na $length tej linii.';
  }

  @override
  String los_noContoursIn(String length, String regions) {
    return 'Brak poziomic na $length tej linii ($regions).';
  }

  @override
  String get los_noContoursArea => 'Brak poziomic dla części tego obszaru.';

  @override
  String los_noContoursAreaIn(String regions) {
    return 'Brak poziomic dla części tego obszaru ($regions).';
  }

  @override
  String get los_noHeightData =>
      'Brak jeszcze danych o wysokości dla tego obszaru.';

  @override
  String los_downloadContours(String regions, String size) {
    return 'Pobierz poziomice: $regions ($size)';
  }

  @override
  String get los_downloadBeforeTrip =>
      'Pobierz tu poziomice przed wyjazdem (wymaga internetu).';

  @override
  String get los_spotBelowLowest => 'Poniżej poziomu morza: wysokość nieznana.';

  @override
  String los_nameBelowLowest(String name) {
    return '$name jest poniżej poziomu morza: wysokość nieznana.';
  }

  @override
  String get los_youBelowLowest =>
      'Jesteś poniżej poziomu morza: wysokość nieznana. Z włączonym GPS używana jest wysokość radia.';

  @override
  String get los_noLinesNear =>
      'Brak poziomic przy tym końcu: wysokość nieznana.';

  @override
  String get los_from => 'Od';

  @override
  String get los_to => 'Do';

  @override
  String get los_thisRadio => 'To radio';

  @override
  String get los_me => 'Ja';

  @override
  String los_meAgo(String age) {
    return 'Ja, $age';
  }

  @override
  String get los_meByHand => 'Ja, pozycja ustawiona ręcznie';

  @override
  String get los_meNotYetGps => 'Ja, pozycja jeszcze bez aktualizacji z GPS';

  @override
  String los_nameAgo(String name, String age) {
    return '$name, $age';
  }

  @override
  String get los_antenna => 'Antena';

  @override
  String get los_handHeld => 'Ręczna';

  @override
  String get los_vehicle => 'Pojazd';

  @override
  String get los_raised => 'Podwyższona';

  @override
  String get los_raisedTitle => 'Podwyższona antena';

  @override
  String get los_raisedLabel => 'Wysokość nad ziemią';

  @override
  String get los_terrainOnly => 'Tylko teren, z pobranych poziomic.';

  @override
  String los_credits(String credits) {
    return 'Wysokości: $credits';
  }

  @override
  String get los_aboutTitle => 'O linii widoczności';

  @override
  String get los_helpBody =>
      'Odpowiedź opiera się wyłącznie na terenie odczytanym z pobranych poziomic. Nie uwzględnia drzew, budynków, ludzi, linii energetycznych ani innych anten, a szczyt wzgórza może być wyższy, niż pokazano, nawet o jedną poziomicę.\n\n„Czysto” oznacza, że teren nie przeszkadza. Nie gwarantuje to, że wiadomość dotrze. „Na granicy” oznacza, że teren zbliża się do linii. „Zasłonięte” oznacza, że teren przeszkadza: wiadomość może jeszcze przejść nad jednym niskim grzbietem, ale nie licz na to.\n\nPrzetestuj to w terenie z własnymi radiami, zanim zaczniesz na tym polegać.';

  @override
  String los_reachShaded(String distance) {
    return 'Zacieniowane: teren nie zasłania radia ręcznego, do $distance.';
  }

  @override
  String get los_reachUnknownPart =>
      'Części terenu nie da się obliczyć (poniżej poziomu morza), więc nie jest zacieniowana.';

  @override
  String get los_reachTapHint =>
      'Stuknij mapę lub nazwę, aby zobaczyć linię widoczności do tego miejsca.';

  @override
  String get los_positionGuessed => 'Przypuszczalna pozycja';

  @override
  String los_positionGuessedVia(String names) {
    return 'Przypuszczalna pozycja (przez $names)';
  }

  @override
  String los_lookFurther(String distance) {
    return 'Sprawdź dalej ($distance)';
  }

  @override
  String los_nobodyWithin(String distance) {
    return 'Nikogo z pozycją w promieniu $distance.';
  }

  @override
  String get offlineMaps_losContours => 'Poziomice do linii widoczności';

  @override
  String get contacts_deleteComesBack =>
      'Radio samo zapisuje ten rodzaj kontaktu, więc wróci, gdy następnym razem zostanie usłyszany.';

  @override
  String get tray_contact => 'Kontakt';

  @override
  String get shareContact_title => 'Udostępnij kontakt';

  @override
  String get shareContact_myContact => 'Mój kontakt';

  @override
  String get regions_title => 'Regiony';

  @override
  String get regions_settingsSubtitle =>
      'Wiadomości kanału tylko w jednym obszarze';

  @override
  String get regions_intro =>
      'Region utrzymuje wiadomości kanału na przekaźnikach obsługujących jeden obszar. Przekaźnik, który nie zna regionu, nie przekaże wiadomości, więc używaj nazw, których używają przekaźniki w twojej okolicy.';

  @override
  String get regions_yourRegions => 'Twoje regiony';

  @override
  String get regions_empty =>
      'Nie ma jeszcze regionów. Dodaj nazwę, której używają przekaźniki w twojej okolicy.';

  @override
  String get regions_add => 'Dodaj region';

  @override
  String get regions_nameLabel => 'Nazwa regionu';

  @override
  String get regions_nameHelp =>
      'Wielkość liter ma znaczenie: SF i sf to dwa różne regiony.';

  @override
  String get regions_nameBadCharacter =>
      'Spacje, kropki, przecinki i większość znaków interpunkcyjnych są niedozwolone.';

  @override
  String get regions_nameTooLong => 'Za długa: najwyżej 30 bajtów.';

  @override
  String get regions_nameExists => 'Już jest na twojej liście.';

  @override
  String regions_usedBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Używa go $count kanału',
      many: 'Używa go $count kanałów',
      few: 'Używają go $count kanały',
      one: 'Używa go 1 kanał',
      zero: 'Żaden kanał go nie używa',
    );
    return '$_temp0';
  }

  @override
  String regions_deleteTitle(String name) {
    return 'Usunąć $name?';
  }

  @override
  String regions_deleteInUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kanału używa tego regionu. Zostaną bez regionu.',
      many: '$count kanałów używa tego regionu. Zostaną bez regionu.',
      few: '$count kanały używają tego regionu. Zostaną bez regionu.',
      one: '1 kanał używa tego regionu. Zostanie bez regionu.',
    );
    return '$_temp0';
  }

  @override
  String get regions_radioDefault => 'Domyślny region radia';

  @override
  String get regions_radioDefaultHelp =>
      'Zapisany w radiu. Używają go kanały bez własnego regionu, wiadomości bezpośrednie i adverty, z każdej aplikacji.';

  @override
  String get regions_none => 'Brak';

  @override
  String get regions_radioNoAnswer =>
      'Radio nie przyjęło zmiany. Spróbuj ponownie.';

  @override
  String get regions_inQr => 'Region w kodach QR kanałów';

  @override
  String get regions_inQrSubtitle =>
      'Włączone: kod QR kanału zawiera jego region, a zeskanowany kod ustawia region, który zawiera.';

  @override
  String get regions_unsupported =>
      'Oprogramowanie tego radia jest za stare na regiony.';

  @override
  String get channelRegion_title => 'Region';

  @override
  String channelRegion_noneWithDefault(String name) {
    return 'Brak (domyślny radia: $name)';
  }

  @override
  String get channelRegion_everywhere => 'Wszędzie (bez regionu)';

  @override
  String get channelRegion_help =>
      'Wiadomości tego kanału idą tylko przez przekaźniki, które znają jego region.';

  @override
  String get channelRegion_manage => 'Zarządzaj regionami';

  @override
  String channelRegion_qrLine(String name) {
    return 'Region: $name';
  }

  @override
  String get repeaterRegions_subtitle =>
      'Które regiony ten przekaźnik przekazuje';

  @override
  String get repeaterRegions_reading => 'Odczytywanie regionów przekaźnika…';

  @override
  String get repeaterRegions_tooOld =>
      'Oprogramowanie tego przekaźnika jest za stare, by zarządzać tu jego regionami. Potrzebna jest wersja 1.15 lub nowsza.';

  @override
  String get repeaterRegions_noAnswer =>
      'Przekaźnik nie odpowiedział. Spróbuj ponownie.';

  @override
  String get repeaterRegions_noRegion => 'Powtarzaj wiadomości bez regionu';

  @override
  String get repeaterRegions_noRegionHelp =>
      'Większość osób wysyła bez regionu. Po wyłączeniu ten przekaźnik przestaje przekazywać ich wiadomości.';

  @override
  String get repeaterRegions_noRegionOffTitle =>
      'Przestać powtarzać wiadomości bez regionu?';

  @override
  String get repeaterRegions_noRegionOffBody =>
      'Nikt w pobliżu, kto nie używa regionu, nie będzie już powtarzany przez ten przekaźnik.';

  @override
  String get repeaterRegions_turnOff => 'Wyłącz';

  @override
  String get repeaterRegions_own => 'Własny region przekaźnika';

  @override
  String get repeaterRegions_ownHelp =>
      'Używają go jego adverty, a także jego odpowiedzi, gdy nie wie, w jakim regionie przyszło zapytanie.';

  @override
  String get repeaterRegions_onRepeater => 'Regiony na tym przekaźniku';

  @override
  String get repeaterRegions_empty =>
      'Nie ma jeszcze regionów. Wiadomość z regionem jest tu powtarzana dopiero po dodaniu jej regionu.';

  @override
  String get repeaterRegions_mayBeIncomplete =>
      'Lista przekaźnika jest długa i jego odpowiedź została ucięta, więc może tu brakować regionów.';

  @override
  String get repeaterRegions_repeated => 'Powtarzany';

  @override
  String get repeaterRegions_notRepeated => 'Niepowtarzany';

  @override
  String repeaterRegions_removeTitle(String name) {
    return 'Usunąć $name z przekaźnika?';
  }

  @override
  String get repeaterRegions_hasChildren =>
      'Przekaźnik ma jeszcze regiony pod tym regionem. Najpierw je usuń.';

  @override
  String repeaterRegions_refused(String reply) {
    return 'Przekaźnik odpowiedział: $reply';
  }

  @override
  String get repeaterRegions_fromYours => 'Z twoich regionów';

  @override
  String get repeaterRegions_alreadyThere => 'Już jest na tym przekaźniku.';

  @override
  String channelRegion_qrInclude(String name) {
    return 'Dołącz region $name';
  }

  @override
  String get channelRegion_nearbyOption => 'Tylko w pobliżu (bez przekaźników)';

  @override
  String get channelRegion_nearby => 'Tylko w pobliżu';

  @override
  String get channelRegion_nearbyHelp =>
      'Słyszą to tylko radia w zasięgu. Wysłane raz, bez ponowień.';

  @override
  String get channelRegion_nearbyTrip =>
      'Raporty TRAX na tym kanale nie będą przekazywane dalej przez inne radia.';

  @override
  String nearbyRegions_withPlain(String names) {
    return 'Regiony: $names oraz wiadomości bez regionu';
  }

  @override
  String nearbyRegions_only(String names) {
    return 'Regiony: tylko $names, bez wiadomości bez regionu';
  }

  @override
  String get nearbyRegions_noneButPlain => 'Brak regionów';

  @override
  String get nearbyRegions_nothing =>
      'Nic nie powtarza: ani regionów, ani wiadomości bez regionu';

  @override
  String nearbyRegions_old(String line, String ago) {
    return '$line · $ago temu';
  }

  @override
  String channelRegion_carriers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count przekaźnika w pobliżu',
      many: '$count przekaźników w pobliżu',
      few: '$count przekaźniki w pobliżu',
      one: '1 przekaźnik w pobliżu',
    );
    return '$_temp0';
  }

  @override
  String get channelRegion_noCarrier =>
      'Żaden przekaźnik w pobliżu go nie obsługuje';

  @override
  String get regions_heardNearby => 'Usłyszane od przekaźników w pobliżu';

  @override
  String regions_nearbySpelling(String name) {
    return 'Przekaźniki w pobliżu piszą go $name';
  }

  @override
  String get regions_useSpelling => 'Użyj';

  @override
  String channelPath_regionUnknown(String code) {
    return 'Nieznany ci (kod $code)';
  }

  @override
  String chat_channelNoSignRegion(String region) {
    return 'Wysłano w $region · brak śladu, kto to dostał. Przekaźniki, które nie znają $region, je odrzucają.';
  }

  @override
  String get myLocation_title => 'Moja lokalizacja';

  @override
  String get myLocation_onlyYou => 'Tylko Ty';

  @override
  String get myLocation_people => 'Osoby wybrane przez Ciebie mogą zapytać';

  @override
  String get myLocation_everyone => 'Każdy zapisany w Twoim radiu może zapytać';

  @override
  String get myLocation_adverts => 'W Twoich rozgłoszeniach';

  @override
  String get myLocation_gpsNoFix => 'GPS włączony, jeszcze bez pozycji';

  @override
  String get myLocation_radioGps => 'GPS radia';

  @override
  String myLocation_fix(String ago, String position) {
    return 'Pozycja sprzed $ago · $position';
  }

  @override
  String get myLocation_noFix => 'Jeszcze bez pozycji.';

  @override
  String get myLocation_offSaves => 'Wyłączenie oszczędza baterię.';

  @override
  String myLocation_lastFix(String time) {
    return 'Ostatnia pozycja: $time.';
  }

  @override
  String get myLocation_inAdverts => 'W moich rozgłoszeniach';

  @override
  String get myLocation_advertsHint => 'Każdy, kto słyszy Twoje radio';

  @override
  String get myLocation_advertsInfo =>
      'Twoje rozgłoszenia przekazują Twoją lokalizację każdemu, kto je usłyszy: pozycję z GPS, a przy wyłączonym GPS ostatnią ustaloną pozycję lub wpisaną lokalizację. Wychodzą tylko wtedy, gdy wyślesz rozgłoszenie albo gdy zrobi to TRAX.';

  @override
  String get myLocation_peopleWho => 'Osoby, które mogą zapytać';

  @override
  String get myLocation_nobody => 'Nikt';

  @override
  String myLocation_allSaved(int count) {
    return 'Wszyscy zapisani w Twoim radiu ($count)';
  }

  @override
  String get myLocation_pickPeople => 'Zamiast tego wybierz osoby';

  @override
  String get myLocation_batterySensors => 'Bateria i czujniki';

  @override
  String get myLocation_peopleHint =>
      'Mogą zapytać Twoje radio, gdzie jest, oraz o jego baterię.';

  @override
  String get myLocation_addSomeone => 'Dodaj kogoś';

  @override
  String myLocation_search(int count) {
    return 'Szukaj w kontaktach ($count)';
  }

  @override
  String get myLocation_recent => 'Ostatnie wiadomości';

  @override
  String get myLocation_canAsk => 'Może zapytać';

  @override
  String get myLocation_gpsFix => 'Pozycja GPS';

  @override
  String get myLocation_fix3d => 'Pozycja 3D';

  @override
  String get myLocation_fix2d => 'Pozycja 2D';

  @override
  String get myLocation_fixNow => 'Ustalona';

  @override
  String get myLocation_noFixNow => 'Brak pozycji';

  @override
  String get myLocation_satellitesLabel => 'Używane satelity';

  @override
  String myLocation_satellites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count satelity',
      many: '$count satelitów',
      few: '$count satelity',
      one: '1 satelita',
    );
    return '$_temp0';
  }

  @override
  String get myLocation_searchingLabel => 'Szukanie pozycji';

  @override
  String myLocation_searching(String time) {
    return 'Szuka od $time';
  }

  @override
  String get myLocation_gpsPeriod => 'Okres GPS';

  @override
  String myLocation_every(String time) {
    return 'Co $time';
  }

  @override
  String get myLocation_nextFixLabel => 'Następna pozycja';

  @override
  String myLocation_nextFix(String time) {
    return 'Następna pozycja za $time';
  }

  @override
  String get myLocation_gpsSwitch => 'Przełącznik GPS';

  @override
  String get myLocation_switchedOff => 'Wyłączony w radiu';

  @override
  String get myLocation_locateNow => 'Zlokalizuj teraz';

  @override
  String get myLocation_locateFailed => 'GPS się nie wybudził';

  @override
  String get iconHelp_title => 'Co oznaczają ikony';

  @override
  String get iconHelp_tap => 'Stuknij ikonę na pasku, aby ją otworzyć.';

  @override
  String get iconHelp_radio => 'Radio';

  @override
  String get iconHelp_battery => 'Bateria radia';

  @override
  String get iconHelp_batteryText => 'Stuknij, aby zobaczyć napięcie.';

  @override
  String get iconHelp_signal => 'Sygnał';

  @override
  String get iconHelp_signalText =>
      'Jak dobrze Twoje radio słyszy najlepszy przekaźnik w pobliżu. Stuknij, aby zobaczyć listę.';

  @override
  String get iconHelp_repeaters => 'Słyszane przekaźniki';

  @override
  String get iconHelp_repeatersText => 'Ile · kod najlepszego · jak dawno';

  @override
  String get iconHelp_traxOff => 'Tryb TRAX wyłączony';

  @override
  String get iconHelp_traxOn => 'Tryb TRAX włączony';

  @override
  String get iconHelp_traxOnText => 'Twoje radio jest na częstotliwości grupy.';

  @override
  String get iconHelp_who => 'Moja lokalizacja: kto ją widzi';

  @override
  String get iconHelp_people => 'Osoby wybrane przez Ciebie';

  @override
  String get iconHelp_peopleText => 'Mogą zapytać Twoje radio, gdzie jest.';

  @override
  String get iconHelp_advertsText => 'Każdy, kto słyszy Twoje radio.';

  @override
  String get iconHelp_gps => 'Moja lokalizacja: GPS radia';

  @override
  String get iconHelp_filled => 'Wypełniona: GPS włączony';

  @override
  String get iconHelp_outline => 'Kontur: GPS wyłączony';

  @override
  String get iconHelp_dashed => 'Przerywana: jeszcze bez pozycji GPS';

  @override
  String get iconHelp_red => 'Czerwona: brak pozycji, a ktoś ją widzi';

  @override
  String get traxGuide_title => 'Jak działa TRAX';

  @override
  String get traxGuide_lead =>
      'TRAX udostępnia położenie wszystkich wyłącznie przez Wasze radia: bez zasięgu komórkowego, bez przekaźników. Załóżmy, że idziesz na przedzie, znajomi są za Tobą, a jutro dołączą kolejni.';

  @override
  String get traxGuide_beforeTitle => 'Przed wyjściem';

  @override
  String get traxGuide_before =>
      'Utwórz prywatny kanał dla wyprawy. Każdy do niego dołącza, dodaje pozostałych do kontaktów i raz coś na nim pisze.';

  @override
  String get traxGuide_trailheadTitle => 'W punkcie startowym';

  @override
  String get traxGuide_trailhead =>
      'Gdy radio ma już pozycję GPS, stuknij odcisk buta i „Przełącz na TRAX”. Twoje radio przechodzi na częstotliwość grupy, a pozostali dostają pytanie „Też przełączyć?”.';

  @override
  String get traxGuide_trailTitle => 'Na szlaku';

  @override
  String get traxGuide_trail =>
      'Każdy telefon co minutę lub dwie wysyła na kanał wyprawy lokalizację swojego radia, a od czasu do czasu także swój ślad. Przycisk z trzema osobami na mapie pokazuje wszystkich: jak daleko, w którą stronę, kiedy ich słyszano.';

  @override
  String get traxGuide_behindTitle => 'Znajomi za Tobą';

  @override
  String get traxGuide_behind =>
      'Każde radio przekazuje dalej wiadomości pozostałych, więc ich wiadomości docierają na przód przez Ciebie. Widzą Cię na mapie jako Twoją ikonę; stuknięcie pokazuje Twój ślad, którym mogą podążać.';

  @override
  String get traxGuide_quietTitle => 'Ktoś milczy?';

  @override
  String get traxGuide_quiet =>
      'Karta tej osoby pokazuje, kiedy ostatnio ją słyszano. Zapytaj jej radio: odpowie samo, nawet przy wyłączonym telefonie.';

  @override
  String get traxGuide_joinTitle => 'Dołączenie następnego dnia';

  @override
  String get traxGuide_join =>
      'Dodaj kanał wyprawy. W ustawieniach TRAX wybierz go oraz koniec wyprawy, a także „Duży zasięg”, jeśli grupa go używa. Potem przełącz. Ślady wszystkich z ostatnich 2 dni docierają stopniowo.';

  @override
  String get traxGuide_sosTitle => 'SOS';

  @override
  String get traxGuide_sos =>
      'W czacie wyprawy stuknij +, a potem SOS. Grupa dostaje Twoją lokalizację co 2 minuty, dopóki tego nie anulujesz.';

  @override
  String get traxGuide_endTitle => 'Gdy wyprawa się kończy';

  @override
  String get traxGuide_end =>
      'MeshTrax poprosi Cię o opuszczenie trybu TRAX. Dopóki tego nie zrobisz, zwykła sieć mesh Cię nie słyszy.';

  @override
  String get traxGuide_iconsTitle => 'Ikony';

  @override
  String get traxGuide_member => 'Uczestnik z wybraną przez siebie ikoną';

  @override
  String get traxGuide_memberText => 'Swoją wybierzesz w ustawieniach TRAX.';

  @override
  String get traxGuide_old => 'Szara: pozycja GPS może być nieaktualna';

  @override
  String get traxGuide_you => 'Ty';

  @override
  String get traxGuide_yourTrack => 'Twój ślad';

  @override
  String get traxGuide_theirTrack =>
      'Ślad innej osoby, gdy jej karta jest otwarta';

  @override
  String get traxGuide_tripChannel => 'Kanał wyprawy';

  @override
  String get traxGuide_tripChannelText =>
      'Pierwszy w Czatach, gdy TRAX jest włączony.';

  @override
  String get traxGuide_dontShowAgain => 'Nie pokazuj ponownie';

  @override
  String get trex_title => 'TREX';

  @override
  String get trex_import => 'Importuj';

  @override
  String get trex_importing => 'Importowanie…';

  @override
  String get trex_empty => 'Nie ma jeszcze TREX';

  @override
  String get trex_emptyHint =>
      'Zaimportuj pliki GPX lub ich archiwum zip, aby zobaczyć je na mapie i nimi podążać.';

  @override
  String get trex_search => 'Szukaj TREX';

  @override
  String get trex_sort => 'Sortuj';

  @override
  String get trex_sortNearMe => 'Najbliżej mnie';

  @override
  String get trex_sortName => 'Nazwa';

  @override
  String get trex_sortNewest => 'Najnowsze';

  @override
  String get trex_sortLength => 'Długość';

  @override
  String trex_importAdded(int count) {
    return 'Zaimportowano TREX: $count';
  }

  @override
  String trex_importDuplicates(int count) {
    return 'Już w TREX: $count';
  }

  @override
  String trex_importPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Przywrócono $count zdjęcia',
      many: 'Przywrócono $count zdjęć',
      few: 'Przywrócono $count zdjęcia',
      one: 'Przywrócono 1 zdjęcie',
    );
    return '$_temp0';
  }

  @override
  String trex_importPhotosLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nie udało się odczytać $count zdjęcia',
      many: 'Nie udało się odczytać $count zdjęć',
      few: 'Nie udało się odczytać $count zdjęć',
      one: 'Nie udało się odczytać 1 zdjęcia',
    );
    return '$_temp0';
  }

  @override
  String trex_importEmpty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pliku bez linii',
      many: '$count plików bez linii',
      few: '$count pliki bez linii',
      one: '1 plik bez linii',
    );
    return '$_temp0';
  }

  @override
  String trex_importUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nie udało się odczytać $count pliku',
      many: 'Nie udało się odczytać $count plików',
      few: 'Nie udało się odczytać $count plików',
      one: 'Nie udało się odczytać 1 pliku',
    );
    return '$_temp0';
  }

  @override
  String get trex_importNothing => 'Nie ma nic do zaimportowania';

  @override
  String trex_away(String distance) {
    return '$distance stąd';
  }

  @override
  String trex_climbFact(String height) {
    return 'podejście $height';
  }

  @override
  String get trex_descent => 'Zejście';

  @override
  String trex_atLeast(String value) {
    return 'co najmniej $value';
  }

  @override
  String get trex_noContours => 'Brak wysokości: nie pobrano tu poziomic.';

  @override
  String get trex_downloadContours => 'Pobierz poziomice';

  @override
  String get trex_workingOutHeights => 'Obliczanie wysokości…';

  @override
  String get trex_caveat =>
      'MeshTrax nie wie o zamknięciach, podmyciach ani o tym, które drogi gruntowe wymagają 4x4.';

  @override
  String get trex_waypoints => 'Punkty trasy';

  @override
  String trex_offLine(String distance) {
    return '$distance poza TREX';
  }

  @override
  String get trex_follow => 'Podążaj';

  @override
  String get trex_stopFollowing => 'Przestań podążać';

  @override
  String get trex_exportGpx => 'Eksportuj GPX';

  @override
  String get trex_showOnMap => 'Pokaż na mapie';

  @override
  String get trex_rename => 'Zmień nazwę';

  @override
  String get trex_colour => 'Kolor';

  @override
  String get trex_select => 'Zaznacz';

  @override
  String trex_selected(int count) {
    return 'Zaznaczono: $count';
  }

  @override
  String trex_deleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Usunąć $count TREX?',
      one: 'Usunąć ten TREX?',
    );
    return '$_temp0';
  }

  @override
  String get trex_deleteBody => 'Tego nie można cofnąć.';

  @override
  String trex_deleteBodyPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zdjęcia też zostanie usunięte. Tego nie można cofnąć.',
      many: '$count zdjęć też zostanie usuniętych. Tego nie można cofnąć.',
      few: '$count zdjęcia też zostaną usunięte. Tego nie można cofnąć.',
      one: 'Jego zdjęcie też zostanie usunięte. Tego nie można cofnąć.',
    );
    return '$_temp0';
  }

  @override
  String get trex_exportFailed => 'Nie wyeksportowano';

  @override
  String get mapLayers_trex => 'TREX';

  @override
  String get trex_followReversed => 'Podążaj od końca';

  @override
  String get trex_turnAround => 'Zawróć';

  @override
  String get trex_waitingForPosition =>
      'Oczekiwanie na pozycję z GPS radia. Potrzebuje ono odkrytego nieba.';

  @override
  String get trex_offWarning => 'Ostrzegaj po zejściu z TREX';

  @override
  String trex_offWarningHint(String distance) {
    return 'Dźwięk, wibracja i powiadomienie, gdy przez 30 s jesteś dalej niż $distance od niego';
  }

  @override
  String trex_backOnTrexAlert(String name) {
    return 'Z powrotem na trasie: $name';
  }

  @override
  String trex_noMap(String distance) {
    return 'Brak pobranej mapy dla $distance tego TREX';
  }

  @override
  String trex_noContoursFor(String distance) {
    return 'Brak poziomic dla $distance tego TREX';
  }

  @override
  String get trex_download => 'Pobierz';

  @override
  String get trex_saveMyTrack => 'Zapisz mój ślad jako TREX';

  @override
  String get trex_saveTrackTitle => 'Zapisać Twój ślad jako TREX?';

  @override
  String get trex_saveTrackText =>
      'Linia za Tobą, by znów nią podążać albo ją udostępnić. Przerwy w niej zostają lukami.';

  @override
  String get trex_sinceTrax => 'Od włączenia trybu TRAX';

  @override
  String trex_lastHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Ostatnie $hours godziny',
      many: 'Ostatnie $hours godzin',
      few: 'Ostatnie $hours godziny',
      one: 'Ostatnia godzina',
    );
    return '$_temp0';
  }

  @override
  String trex_allKept(int hours) {
    return 'Całość, ostatnie $hours godz.';
  }

  @override
  String get trex_noTrackYet => 'Nie ma jeszcze śladu do zapisania';

  @override
  String trex_trackName(String when) {
    return 'Ślad $when';
  }

  @override
  String get trex_alreadyKept => 'Już jest w TREX';

  @override
  String trex_savedAs(String name) {
    return 'Zapisano jako $name';
  }

  @override
  String get trex_open => 'Otwórz';

  @override
  String get trex_fromTrax => 'Z Twojego śladu TRAX';

  @override
  String get trex_edit => 'Edytuj';

  @override
  String get trex_editTitle => 'Edytuj TREX';

  @override
  String get trex_undo => 'Cofnij';

  @override
  String get trex_redo => 'Ponów';

  @override
  String get trex_editHint =>
      'Stuknij punkt, aby go zmienić, stuknij linię, aby dodać nowy, albo przytrzymaj, aby dodać punkt trasy.';

  @override
  String get trex_pointHint => 'Stuknij mapę, aby przenieść ten punkt.';

  @override
  String get trex_startHere => 'Początek tutaj';

  @override
  String get trex_endHere => 'Koniec tutaj';

  @override
  String get trex_splitHere => 'Podziel tutaj';

  @override
  String get trex_deletePoint => 'Usuń punkt';

  @override
  String get trex_keepTwoPoints => 'Linia potrzebuje dwóch punktów';

  @override
  String trex_splitTitle(String name) {
    return 'Podzielić $name tutaj?';
  }

  @override
  String get trex_splitText =>
      'Część za tym punktem stanie się osobnym TREX. Dotychczasowe zmiany zostaną przy tym zapisane i potem nie da się ich cofnąć.';

  @override
  String get trex_split => 'Podziel';

  @override
  String trex_splitPartName(String name) {
    return '$name, część 2';
  }

  @override
  String get trex_splitDone => 'Podzielono na dwa';

  @override
  String get trex_join => 'Dołącz inny TREX';

  @override
  String trex_joinTitle(String name) {
    return 'Dołączyć $name na końcu?';
  }

  @override
  String get trex_joinStraight => 'Z prostym odcinkiem pomiędzy';

  @override
  String get trex_joinGap => 'Z przerwą pomiędzy';

  @override
  String get trex_joinButton => 'Dołącz';

  @override
  String get trex_waypoint => 'Punkt trasy';

  @override
  String get trex_waypointName => 'Nazwa';

  @override
  String get trex_waypointNote => 'Notatka';

  @override
  String get trex_change => 'Zmień';

  @override
  String get trex_move => 'Przenieś';

  @override
  String get trex_waypointMoveHint =>
      'Stuknij mapę tam, gdzie ma być punkt trasy.';

  @override
  String get trex_leaveTitle => 'Wyjść bez zapisywania?';

  @override
  String trex_leaveText(String name) {
    return 'Zmiany w $name przepadną.';
  }

  @override
  String get trex_keepEditing => 'Edytuj dalej';

  @override
  String get trex_leave => 'Wyjdź';

  @override
  String get trex_new => 'Nowy TREX';

  @override
  String get trex_newTitle => 'Nowy TREX';

  @override
  String get trex_newName => 'Nowy TREX';

  @override
  String get trex_nameTitle => 'Nazwij ten TREX';

  @override
  String get trex_noRouteHere => 'Brak drogi tutaj: prosty odcinek';

  @override
  String get trex_findingWay => 'Szukanie drogi…';

  @override
  String get trex_buildFirstHint => 'Stuknij mapę tam, gdzie się zaczyna.';

  @override
  String get trex_buildNextHint => 'Stuknij mapę, aby dodać następny punkt.';

  @override
  String get trex_noRoutingData =>
      'Nie pobrano danych do planowania tras, więc odcinki są proste.';

  @override
  String trex_offPaths(String distance) {
    return '$distance poza drogami';
  }

  @override
  String get trex_straight => 'Prosto';

  @override
  String get trex_backToStart => 'Powrót do startu';

  @override
  String get trex_returnSameWay => 'Powrót tą samą drogą';

  @override
  String get trex_saveFailed => 'Nie udało się zapisać TREX. Spróbuj ponownie.';

  @override
  String trex_redoLastAs(String type) {
    return 'Ostatni odcinek ponownie: $type';
  }

  @override
  String get trex_leaveNewText => 'Ten nowy TREX przepadnie.';

  @override
  String get trex_saveRoute => 'Zapisz jako TREX';

  @override
  String trex_routeName(String destination) {
    return 'Cel: $destination';
  }

  @override
  String get trex_buildModeHint =>
      'Przyciski poniżej wybierają, jak tam dotrzeć.';

  @override
  String get trex_share => 'Udostępnij';

  @override
  String get trex_shareOn => 'Udostępnij na kanale';

  @override
  String trex_shareTitle(String name, String channel) {
    return 'Udostępnić $name na $channel?';
  }

  @override
  String trex_shareText(int packets) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '$packets pakietu',
      many: '$packets pakietów',
      few: '$packets pakiety',
      one: '1 pakiet',
    );
    return '$_temp0, mniej więcej jak zdjęcie. Każdy na kanale, kto ma MeshTrax, może go zapisać. Jego notatki i zdjęcia zostają na tym telefonie.';
  }

  @override
  String trex_shareHashtagChannel(String channel) {
    return '$channel to kanał z hashtagiem: każdy, kto zna jego nazwę, może odczytać tę trasę razem z jej początkiem, końcem i punktami trasy. Pokazuje ją tylko MeshTrax, więc większość osób na kanale jej nie zobaczy, ale każdy przekaźnik wysyła ją całą jeszcze raz.';
  }

  @override
  String get trex_noChannel =>
      'TREX udostępnia się na kanałach prywatnych i kanałach z hashtagiem. Dodaj taki kanał, aby udostępnić.';

  @override
  String trex_shareWaypointsLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Ostatnie $count punktu trasy się nie mieszczą, więc nie zostaną wysłane.',
      many:
          'Ostatnich $count punktów trasy się nie mieści, więc nie zostaną wysłane.',
      few:
          'Ostatnie $count punkty trasy się nie mieszczą, więc nie zostaną wysłane.',
      one: 'Ostatni punkt trasy się nie mieści, więc nie zostanie wysłany.',
    );
    return '$_temp0';
  }

  @override
  String get trex_notConnected => 'Połącz radio, aby udostępnić';

  @override
  String get trex_radioTooOld =>
      'Oprogramowanie tego radia jest za stare, by udostępnić TREX. Wymaga wersji 1.15 lub nowszej.';

  @override
  String trex_sendingPacket(int packet, int packets) {
    return 'Pakiet $packet z $packets';
  }

  @override
  String get trex_notSent => 'Nie wysłano';

  @override
  String trex_waypointCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count punktu trasy',
      many: '$count punktów trasy',
      few: '$count punkty trasy',
      one: '1 punkt trasy',
    );
    return '$_temp0';
  }

  @override
  String trex_fromSender(String name) {
    return 'Od $name';
  }

  @override
  String get trex_saved => 'Zapisano';

  @override
  String get trex_cantRead => 'Nie można odczytać tego TREX';

  @override
  String get trex_waitTitle => 'Poczekaj z udostępnieniem';

  @override
  String trex_waitText(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Poczekaj $minutes minuty',
      many: 'Poczekaj $minutes minut',
      few: 'Poczekaj $minutes minuty',
      one: 'Poczekaj minutę',
    );
    return '$_temp0: na częstotliwościach MeshCore zdjęcia i TREX wysyłane przez przekaźniki dzielą eter.';
  }

  @override
  String trex_incoming(String name, int have, int count) {
    return 'TREX od $name: $have z $count';
  }

  @override
  String trex_aheadOfYou(String distance) {
    return '$distance przed Tobą na TREX';
  }

  @override
  String trex_behindYou(String distance) {
    return '$distance za Tobą na TREX';
  }

  @override
  String get trex_withYou => 'Z Tobą na TREX';

  @override
  String get trex_gpsOff => 'GPS radia jest wyłączony, więc nie ma postępu';

  @override
  String get trex_notConnectedFollow => 'Połącz radio, aby podążać';

  @override
  String trex_notConnectedLastKnown(String time) {
    return 'Radio niepołączone · ostatnia pozycja: $time';
  }

  @override
  String trex_lastKnown(String time) {
    return 'Ostatnia pozycja: $time';
  }

  @override
  String trex_toGo(String distance) {
    return '$distance do celu';
  }

  @override
  String trex_doneSoFar(String distance) {
    return '$distance za Tobą';
  }

  @override
  String trex_nextAt(String distance, String name) {
    return '$name za $distance';
  }

  @override
  String trex_itsTo(String direction) {
    return 'Kierunek: $direction';
  }

  @override
  String trex_offTrexAlertWay(String distance, String name, String direction) {
    return 'Poza TREX: $distance od $name. Kierunek: $direction.';
  }

  @override
  String trex_stoppedFollowing(String name) {
    return 'Koniec podążania: $name';
  }

  @override
  String trex_followingOtherWay(String name) {
    return 'Podążasz w drugą stronę: $name';
  }

  @override
  String trex_followingName(String name) {
    return 'Podążasz: $name';
  }

  @override
  String get trex_whatIs => 'TRAX to ślady za Tobą. TREX to trasy przed Tobą.';

  @override
  String get trexGuide_title => 'Jak działa TREX';

  @override
  String get trexGuide_lead =>
      'TRAX to ślady, które ludzie zostawiają za sobą. TREX to trasy, którymi podążają: linia na mapie, jej punkty trasy i wysokości.';

  @override
  String get trexGuide_getTitle => 'Skąd go wziąć';

  @override
  String get trexGuide_get =>
      'Zaimportuj pliki GPX lub ich archiwum zip, zapisz swój ślad TRAX, zbuduj go punkt po punkcie przyciskiem „Nowy TREX” albo zapisz TREX udostępniony przez znajomego na czacie.';

  @override
  String get trexGuide_followTitle => 'Podążanie';

  @override
  String get trexGuide_follow =>
      'Stuknij TREX, potem „Podążaj”. Pasek nad mapą pokazuje, ile zostało, i następny punkt trasy. „Podążaj od końca” prowadzi w drugą stronę.';

  @override
  String get trexGuide_offTitle => 'Poza TREX';

  @override
  String trexGuide_off(String distance) {
    return 'Gdy przez 30 s jesteś dalej niż $distance od niego, telefon Cię ostrzega i mówi, w którą stronę wrócić. Działa według GPS radia: przy wyłączonym GPS albo starej pozycji pasek to mówi i nie ostrzega.';
  }

  @override
  String get trexGuide_straightTitle => 'Odcinki przerywane';

  @override
  String get trexGuide_straight =>
      'Przerywany odcinek biegnie prosto, poza drogami: przez suche koryto, wydmy albo otwarty teren. Nic nie mówi, że da się tamtędy przejść.';

  @override
  String get trexGuide_heightsTitle => 'Wysokości';

  @override
  String get trexGuide_shareOn =>
      '„Udostępnij” wysyła TREX przez radio na kanale prywatnym lub kanale z hashtagiem, w kilku pakietach, w tempie zdjęcia. Na kanale z hashtagiem trasę może odczytać każdy, kto zna jego nazwę.';

  @override
  String get trexGuide_heights =>
      'Podejście i profil wysokości pochodzą z Twoich pobranych poziomic, a nie z pliku, więc każdy TREX jest mierzony tak samo.';

  @override
  String get trexGuide_shareTitle => 'Udostępnianie';

  @override
  String get trexGuide_photosTitle => 'Zdjęcia';

  @override
  String get trexGuide_photos =>
      'Dodawaj zdjęcia do TREX z jego karty, w miejscach, gdzie zostały zrobione. Zdjęcie zrobione w MeshTrax trafia też do zdjęć w telefonie. Zdjęcia nie wchodzą do kopii zapasowych: eksport GPX ze zdjęciami zachowuje je razem z TREX.';

  @override
  String get trex_sendAgain => 'Wyślij ponownie';

  @override
  String trex_incomingLost(String name, int have, int count) {
    return 'TREX od $name nie dotarł w całości ($have z $count)';
  }

  @override
  String get tray_trex => 'TREX';

  @override
  String get trex_pickToShare => 'Udostępnij TREX';

  @override
  String get trex_openTrex => 'Otwórz TREX';

  @override
  String trex_waypointAlong(String distance, String name) {
    return '$name: $distance wzdłuż trasy';
  }

  @override
  String get trex_selectAll => 'Zaznacz wszystko';

  @override
  String trex_importCouldntRead(String names) {
    return 'Nie udało się odczytać: $names';
  }

  @override
  String get trex_symbolPlace => 'Miejsce';

  @override
  String get trex_symbolFlag => 'Flaga';

  @override
  String get trex_symbolCamp => 'Obóz';

  @override
  String get trex_symbolWater => 'Woda';

  @override
  String get trex_symbolLodge => 'Schronisko lub chata';

  @override
  String get trex_symbolMine => 'Kopalnia';

  @override
  String get trex_symbolInfo => 'Informacja';

  @override
  String get trex_colourPurple => 'Fioletowy';

  @override
  String get trex_colourPink => 'Różowy';

  @override
  String get trex_colourTeal => 'Morski';

  @override
  String get trex_colourBrown => 'Brązowy';

  @override
  String get trex_colourOlive => 'Oliwkowy';

  @override
  String get trex_colourIndigo => 'Indygo';

  @override
  String get trex_photos => 'Zdjęcia';

  @override
  String get trex_addPhoto => 'Dodaj zdjęcie';

  @override
  String get trex_photoUntitled => 'Zdjęcie';

  @override
  String get trex_openPhoto => 'Otwórz zdjęcie';

  @override
  String get trex_takePhoto => 'Zrób zdjęcie';

  @override
  String get trex_fromPhotos => 'Z Twoich zdjęć';

  @override
  String get trex_placePhotoTitle => 'Gdzie zostało zrobione?';

  @override
  String get trex_placeTaken => 'Z danych zdjęcia';

  @override
  String get trex_placeHere => 'Tam, gdzie jestem';

  @override
  String get trex_placeOnMap => 'Wybierz na mapie';

  @override
  String trex_alongTrex(String distance) {
    return '$distance wzdłuż TREX';
  }

  @override
  String get trex_photoCaption => 'Podpis';

  @override
  String get trex_add => 'Dodaj';

  @override
  String get trex_next => 'Dalej';

  @override
  String get trex_photoBackupHint =>
      'Zdjęcia nie trafiają do kopii zapasowych: zachowuje je eksport GPX ze zdjęciami.';

  @override
  String trex_photoAddedOn(String date) {
    return 'Dodano $date';
  }

  @override
  String trex_photoLabel(String name, String distance) {
    return '$name, $distance wzdłuż trasy';
  }

  @override
  String get trex_photoAdded => 'Dodano zdjęcie';

  @override
  String get trex_photoAddedSaved =>
      'Dodano zdjęcie i zapisano je w zdjęciach telefonu';

  @override
  String get trex_photoNotKept => 'Nie udało się zachować zdjęcia';

  @override
  String get trex_photoMissing => 'Zdjęcia nie ma na tym telefonie';

  @override
  String get trex_photoMissingHint =>
      'Zdjęcia nie trafiają do kopii zapasowych. Zachowuje je eksport GPX ze zdjęciami.';

  @override
  String get trex_photoBringBack =>
      'Aby je przywrócić, zaimportuj zip z eksportu GPX ze zdjęciami.';

  @override
  String get trex_coverSet => 'Ustaw jako okładkę';

  @override
  String get trex_coverIs => 'Zdjęcie okładkowe';

  @override
  String get trex_movePhoto => 'Przenieś';

  @override
  String get trex_deletePhotoTitle => 'Usunąć to zdjęcie?';

  @override
  String get trex_deletePhotoBody => 'Zniknie z TREX i z tego telefonu.';

  @override
  String get trex_placePickHint => 'Stuknij mapę tam, gdzie zrobiono zdjęcie.';

  @override
  String get trex_placeHereButton => 'Umieść tutaj';

  @override
  String get trex_exportGpxOnly => 'Tylko GPX';

  @override
  String get trex_exportWithPhotos => 'GPX ze zdjęciami';

  @override
  String trex_photoAt(String distance, String name, String time) {
    return '$name: $distance wzdłuż trasy · dodano $time';
  }

  @override
  String channelRegion_observers(String region) {
    return 'Sprawdzaj u obserwatorów w regionie $region';
  }

  @override
  String get channelRegion_observersOn =>
      'Pyta obserwatorów, czy każda wysyłka tutaj została usłyszana';

  @override
  String get channelRegion_observersOff =>
      'Bez sprawdzania u obserwatorów i bez dodatkowej wysyłki, gdy usłyszał ją tylko jeden przekaźnik';

  @override
  String channelRegion_observersQuiet(int count, String when) {
    return 'Żaden obserwator nie usłyszał tu ostatnich $count wysyłek. Kolejna próba: $when';
  }

  @override
  String get appSettings_youTubeThumbnails => 'Miniatury YouTube';

  @override
  String get appSettings_youTubeThumbnailsSubtitle =>
      'Pokazuje obraz dla linków do YouTube w czatach, pobrany z YouTube';

  @override
  String get appSettings_autoPlayGifs => 'Automatyczne odtwarzanie GIF-ów';

  @override
  String get appSettings_autoPlayGifsSubtitle =>
      'Wyłączone: GIF pokazuje pierwszą klatkę, dopóki go nie stukniesz';

  @override
  String get alert_warning => 'Ostrzeżenie pogodowe';

  @override
  String get alert_watch => 'Prognoza zagrożeń pogodowych';

  @override
  String get alert_advisory => 'Uwaga pogodowa';

  @override
  String get alert_statement => 'Komunikat pogodowy';

  @override
  String get alert_general => 'Ostrzeżenie';

  @override
  String alert_updated(String time) {
    return 'Zaktualizowano $time';
  }

  @override
  String alert_cancelledAt(String time) {
    return 'Anulowano $time';
  }

  @override
  String alert_cancelNotVerified(String name) {
    return 'Anulowanie od $name, niezweryfikowane';
  }

  @override
  String alert_updateNotVerified(String name) {
    return 'Aktualizacja od $name, niezweryfikowana';
  }

  @override
  String get alert_test => 'Test';

  @override
  String alert_relayedFrom(String source) {
    return 'Źródło: $source · przekazane dalej';
  }

  @override
  String get alert_relayed => 'Ostrzeżenie przekazane dalej';

  @override
  String get weather_report => 'Pogoda';

  @override
  String weather_forecast(String period) {
    return 'Prognoza · $period';
  }

  @override
  String weather_sky(String sky) {
    String _temp0 = intl.Intl.selectLogic(sky, {
      'clear': 'bezchmurnie',
      'sunny': 'słonecznie',
      'fair': 'pogodnie',
      'partly': 'częściowe zachmurzenie',
      'cloudy': 'pochmurno',
      'overcast': 'całkowite zachmurzenie',
      'fog': 'mgła',
      'frz_fog': 'marznąca mgła',
      'mist': 'zamglenie',
      'haze': 'zmętnienie',
      'smoke': 'dym',
      'dust': 'pył',
      'sand': 'piasek',
      'ash': 'popiół',
      'drizzle': 'mżawka',
      'rain': 'deszcz',
      'showers': 'przelotne opady',
      'tstorm': 'burza',
      'snow': 'śnieg',
      'blsnow': 'zamieć śnieżna',
      'sleet': 'deszcz ze śniegiem',
      'frz_rain': 'marznący deszcz',
      'hail': 'grad',
      'wind': 'wiatr',
      'funnel': 'lej kondensacyjny',
      'other': '$sky',
    });
    return '$_temp0';
  }

  @override
  String weather_light(String sky) {
    return '$sky o słabym natężeniu';
  }

  @override
  String weather_heavy(String sky) {
    return '$sky o silnym natężeniu';
  }

  @override
  String get weather_skyLabel => 'Niebo';

  @override
  String get weather_temperature => 'Temperatura';

  @override
  String weather_feelsLike(String value) {
    return 'Odczuwalna $value';
  }

  @override
  String weather_dewPoint(String value) {
    return 'Punkt rosy $value';
  }

  @override
  String weather_high(String value) {
    return 'Maks. $value';
  }

  @override
  String weather_low(String value) {
    return 'Min. $value';
  }

  @override
  String weather_sea(String value) {
    return 'Morze $value';
  }

  @override
  String get weather_humidity => 'Wilgotność';

  @override
  String get weather_wind => 'Wiatr';

  @override
  String weather_gusts(String speed) {
    return 'porywy $speed';
  }

  @override
  String get weather_pressure => 'Ciśnienie';

  @override
  String get weather_visibility => 'Widzialność';

  @override
  String get weather_cloud => 'Zachmurzenie';

  @override
  String get weather_rain => 'Deszcz';

  @override
  String get weather_snow => 'Śnieg';

  @override
  String get weather_rainChance => 'Prawdopodobieństwo opadów';

  @override
  String get weather_uv => 'Indeks UV';

  @override
  String get weather_airQuality => 'Jakość powietrza';

  @override
  String get weather_lightning =>
      'Najbliższe wyładowanie w ostatnich 15 minutach';

  @override
  String get weather_waves => 'Fale';

  @override
  String get weather_tide => 'Pływ';

  @override
  String get weather_river => 'Stan rzeki / stan alarmowy';

  @override
  String get weather_space => 'Pogoda kosmiczna';

  @override
  String get weather_sun => 'Wschód i zachód słońca';

  @override
  String get weather_station => 'Stacja';

  @override
  String get weather_alertInForce => 'Obowiązujące ostrzeżenie';

  @override
  String get tray_voice => 'Wiadomość głosowa';

  @override
  String get voice_settingsTitle => 'Wiadomości głosowe';

  @override
  String voice_enableHint(String size) {
    return 'Nagrywaj, wysyłaj i odtwarzaj wiadomości głosowe przez radio. Wymaga modelu głosowego ($size) na tym telefonie.';
  }

  @override
  String get voice_modelTitle => 'Model głosowy';

  @override
  String voice_modelNeeded(String size) {
    return 'Potrzebny do nagrywania i odtwarzania wiadomości głosowych: $size';
  }

  @override
  String get voice_downloadModel => 'Pobierz model głosowy';

  @override
  String get voice_deleteModel => 'Usuń model głosowy';

  @override
  String get voice_deleteModelTitle => 'Usunąć model głosowy?';

  @override
  String voice_deleteModelBody(String size) {
    return 'Do czasu ponownego pobrania ($size) nie będzie można nagrywać ani odtwarzać wiadomości głosowych.';
  }

  @override
  String voice_downloadName(int index, int count) {
    return 'Model głosowy ($index z $count)';
  }

  @override
  String voice_downloadLicenceName(int index, int count) {
    return 'Licencja modelu głosowego ($index z $count)';
  }

  @override
  String voice_licencesLink(String credit) {
    return '$credit · Licencje';
  }

  @override
  String get voice_licencesTitle => 'Licencje modelu głosowego';

  @override
  String get voice_licencesIntro =>
      'Wiadomości głosowe są kodowane przez Mimi od Kyutai (CC BY 4.0), a RNNoise od Xiph (BSD-3-Clause) usuwa z nich szum tła. Oto noty prawne i licencje, które są do nich dołączone.';

  @override
  String get voice_licencesMissing =>
      'Teksty licencji pobierają się razem z modelem głosowym.';

  @override
  String get voice_noiseFilter => 'Filtr szumów';

  @override
  String get voice_noiseFilterHint =>
      'Usuwa szum tła przed wysłaniem wiadomości';

  @override
  String get voice_quality => 'Jakość dźwięku';

  @override
  String get voice_qualityLow => 'Niska';

  @override
  String get voice_qualityMedium => 'Średnia';

  @override
  String get voice_qualityHigh => 'Wysoka';

  @override
  String get voice_qualityDrops =>
      'Dłuższa wiadomość dostaje niższą jakość, żeby się zmieściła';

  @override
  String voice_qualityPerPacket(String seconds) {
    return 'Około $seconds s mowy w każdym pakiecie';
  }

  @override
  String get voice_title => 'Wiadomość głosowa';

  @override
  String get voice_cantRead => 'Nie można odczytać tej wiadomości głosowej';

  @override
  String get voice_newer =>
      'Ta wiadomość głosowa wymaga nowszej wersji MeshTrax';

  @override
  String get voice_playOnPhone => 'Odtwórz ją na telefonie';

  @override
  String get voice_getVoice => 'Włącz wiadomości głosowe';

  @override
  String voice_getVoiceHint(String size) {
    return 'Aby ją odtworzyć, ten telefon potrzebuje modelu głosowego: $size.';
  }

  @override
  String get voice_offHint =>
      'Wiadomości głosowe są wyłączone na tym telefonie.';

  @override
  String get voice_getVoiceTitle => 'Włączyć wiadomości głosowe?';

  @override
  String voice_getVoiceBody(String size) {
    return 'MeshTrax pobierze model głosowy, $size, aby móc nagrywać i odtwarzać wiadomości głosowe. Nie zamykaj MeshTrax, dopóki pobieranie się nie zakończy; postęp widać też w Ustawieniach aplikacji, w sekcji Wiadomości, Wiadomości głosowe.';
  }

  @override
  String get voice_play => 'Odtwórz';

  @override
  String get voice_stop => 'Zatrzymaj';

  @override
  String get voice_preparing => 'Przygotowywanie…';

  @override
  String voice_partial(int have, int count) {
    return '$have z $count pakietów';
  }

  @override
  String get voice_noMemory =>
      'Za mało wolnej pamięci. Zamknij inne aplikacje i spróbuj ponownie.';

  @override
  String get voice_playFailed => 'Nie udało się jej odtworzyć';

  @override
  String voice_incoming(String name, int have, int count) {
    return 'Wiadomość głosowa od $name: $have z $count';
  }

  @override
  String voice_incomingLost(String name, int have, int count) {
    return 'Wiadomość głosowa od $name nie dotarła w całości ($have z $count)';
  }

  @override
  String get voice_playWhatCame => 'Odtwórz to, co dotarło';

  @override
  String get voice_notConnected => 'Połącz radio, aby wysłać wiadomość głosową';

  @override
  String get voice_radioTooOld =>
      'Oprogramowanie tego radia jest za stare, by wysyłać wiadomości głosowe. Wymaga wersji 1.15 lub nowszej.';

  @override
  String get voice_waitTitle => 'Poczekaj z wysłaniem';

  @override
  String voice_waitText(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Poczekaj $minutes minuty',
      many: 'Poczekaj $minutes minut',
      few: 'Poczekaj $minutes minuty',
      one: 'Poczekaj minutę',
    );
    return '$_temp0: na częstotliwościach MeshCore zdjęcia, TREX i wiadomości głosowe wysyłane przez przekaźniki dzielą eter.';
  }

  @override
  String get voice_starting => 'Przygotowywanie…';

  @override
  String get voice_recording => 'Nagrywanie';

  @override
  String voice_recorded(String speech, String left) {
    return '$speech · zostało ok. $left';
  }

  @override
  String get voice_recordHint =>
      'Pauzy są skracane. Nagrywanie zatrzyma się samo, gdy wiadomość będzie pełna.';

  @override
  String get voice_finishing => 'Kończenie…';

  @override
  String get voice_full => 'Wiadomość jest pełna';

  @override
  String voice_droppedTo(String quality) {
    return '$quality jakość, żeby się zmieściła';
  }

  @override
  String voice_ready(String length, int packets) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '$packets pakietu',
      many: '$packets pakietach',
      few: '$packets pakietach',
      one: '1 pakiecie',
    );
    return '$length w $_temp0 + pakiet naprawczy';
  }

  @override
  String voice_waitAfter(int minutes) {
    return 'Potem zdjęcia, TREX i wiadomości głosowe wysyłane przez przekaźniki czekają $minutes min';
  }

  @override
  String voice_openChannel(String channel) {
    return 'Kanał $channel jest otwarty: każdy, kto do niego dołączy, może to usłyszeć.';
  }

  @override
  String get voice_send => 'Wyślij';

  @override
  String get voice_listen => 'Odsłuchaj';

  @override
  String get voice_again => 'Nagraj ponownie';

  @override
  String get voice_nothingHeard => 'Nie wykryto mowy';

  @override
  String get voice_noMicrophone =>
      'MeshTrax nie może używać mikrofonu. Zezwól na to w ustawieniach telefonu.';

  @override
  String get voice_failed => 'Nagrywanie zostało przerwane';

  @override
  String get repair_settingsTitle => 'Pomagaj innym otrzymać resztę';

  @override
  String get repair_settingsHint =>
      'Gdy komuś brakuje części zdjęcia, wiadomości głosowej lub TREX, które masz, Twój telefon może mu ją wysłać. Najpierw wysyła telefon najbliżej tej osoby.';

  @override
  String get repair_offerTitle => 'Pomagać innym otrzymać resztę?';

  @override
  String repair_offerBody(String channel) {
    return 'Zdjęcia, wiadomości głosowe i TREX wędrują przez sieć mesh w małych kawałkach. Czasem kawałek się gubi, a osoba, której go brakuje, stuka Poproś o resztę.\n\nKtoś na $channel właśnie o to poprosił, a Twój telefon ma brakujące kawałki.\n\nWłącz to, a Twój telefon będzie mógł wysłać jej te kawałki. Najpierw wysyła telefon najbliżej tej osoby, więc zwykle wysyła tylko jeden.\n\nOd czasu do czasu zajmuje to trochę czasu nadawania Twojego radia. Możesz to zmienić w każdej chwili w Ustawieniach.';
  }

  @override
  String get repair_notNow => 'Nie teraz';

  @override
  String get repair_turnOn => 'Włącz';

  @override
  String keyClash_strip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kontaktu w radiu ma ten sam początek klucza',
      many: '$count kontaktów w radiu ma ten sam początek klucza',
      few: '$count kontakty w radiu mają ten sam początek klucza',
    );
    return '$_temp0';
  }

  @override
  String get keyClash_title => 'Konflikt kluczy w radiu';

  @override
  String get keyClash_risk =>
      'Standardowe DM mogą trafić do niewłaściwego kontaktu lub pojawić się w niewłaściwym czacie';

  @override
  String keyClash_messaged(String when) {
    return 'Ostatnio wysłano: $when';
  }

  @override
  String get keyClash_neverMessaged => 'Nigdy nie wysłano wiadomości';

  @override
  String get keyClash_removeOthers => 'Usuń pozostałe z radia';

  @override
  String keyClash_removeConfirm(String names) {
    return 'Usunąć $names z radia? Twoje czaty z nimi też zostaną usunięte.';
  }

  @override
  String keyClash_with(String names) {
    return 'Konflikt klucza z $names';
  }

  @override
  String get gif_cantLoad => 'Nie można wczytać GIF-a\nStuknij, aby ponowić';

  @override
  String get gif_tapToLoad => 'Stuknij, aby wczytać GIF-a';

  @override
  String get contacts_clockCorrected =>
      'Zegar nadawcy jest błędny — pokazano czas odebrania';

  @override
  String get appSettings_privacy => 'Prywatność';

  @override
  String get appSettings_termsOfUse => 'Warunki korzystania';

  @override
  String get appSettings_noBlocked =>
      'Brak zablokowanych użytkowników. Przytrzymaj wiadomość, aby zablokować lub zgłosić nadawcę.';

  @override
  String get appSettings_blockedContact => 'Zablokowany kontakt';

  @override
  String get appSettings_blockedChannelSender =>
      'Zablokowany nadawca na kanale';

  @override
  String get appSettings_unblock => 'Odblokuj';

  @override
  String get appSettings_connection => 'Połączenie';

  @override
  String get appSettings_autoConnect => 'Łącz automatycznie przy uruchomieniu';

  @override
  String get appSettings_autoConnectSubtitle =>
      'Po otwarciu aplikacji automatycznie łączy się z ostatnim urządzeniem Bluetooth. Rozłącz się w menu, aby wybrać inne urządzenie.';

  @override
  String get appSettings_autoFavorite =>
      'Automatycznie dodawaj do ulubionych przy czacie';

  @override
  String get appSettings_autoFavoriteSubtitle =>
      'Automatycznie oznacza kontakt jako ulubiony, gdy zaczynasz z nim czat. Radio może nadpisać kontakt, który nie jest ulubiony, dlatego zaleca się pozostawienie tej opcji włączonej.';

  @override
  String get appSettings_autoFavoriteOn => 'Automatyczne ulubione włączone';

  @override
  String get appSettings_autoFavoriteOff => 'Automatyczne ulubione wyłączone';

  @override
  String get appSettings_inlineGifs => 'GIF-y w czacie';

  @override
  String get appSettings_inlineGifsSubtitle =>
      'Wyświetla linki Giphy jako animowane GIF-y w czacie';

  @override
  String get appSettings_gifsAsLinks => 'Wysyłaj GIF-y jako linki';

  @override
  String get appSettings_gifsAsLinksSubtitle =>
      'Wysyła link https do Giphy zamiast kodu g:. Osoby, których aplikacje nie odczytują kodów g:, mogą stuknąć link, aby zobaczyć GIF-a.';

  @override
  String get signal_wait => 'Czekaj';

  @override
  String notification_reacted(String emoji) {
    return 'Zareagowano: $emoji';
  }

  @override
  String get notification_sentGif => 'Wysłano GIF-a';

  @override
  String get notification_sentDrawing => 'Wysłano rysunek';

  @override
  String get background_title => 'MeshTrax działa';

  @override
  String get background_text => 'Utrzymuje połączenie z radiem';

  @override
  String get background_channelName => 'MeshTrax w tle';

  @override
  String get background_channelDescription =>
      'Utrzymuje działanie MeshTrax w tle.';

  @override
  String get discoveredContacts_deleteSubtitle =>
      'Usuwa odkryte kontakty z tego urządzenia.';

  @override
  String get discoveredContacts_includeRepeaters => 'Uwzględnij przekaźniki';

  @override
  String discoveredContacts_olderThan(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Starsze niż $days dnia',
      many: 'Starsze niż $days dni',
      few: 'Starsze niż $days dni',
      one: 'Starsze niż 1 dzień',
    );
    return '$_temp0';
  }

  @override
  String discoveredContacts_deletedOlderThan(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Usunięto odkryte kontakty starsze niż $days dnia.',
      many: 'Usunięto odkryte kontakty starsze niż $days dni.',
      few: 'Usunięto odkryte kontakty starsze niż $days dni.',
      one: 'Usunięto odkryte kontakty starsze niż 1 dzień.',
    );
    return '$_temp0';
  }

  @override
  String get discoveredContacts_all => 'Wszystkie odkryte kontakty';

  @override
  String get discoveredContacts_deletedAll =>
      'Usunięto wszystkie odkryte kontakty.';

  @override
  String repeater_settingsFailedCount(int failed, int total, String first) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: 'Nie powiodło się $failed z $total: $first',
      many: 'Nie powiodło się $failed z $total: $first',
      few: 'Nie powiodły się $failed z $total: $first',
      one: 'Nie powiodło się 1 z $total: $first',
    );
    return '$_temp0';
  }

  @override
  String chat_retryingCount(int attempt, int max) {
    return 'Ponawianie ($attempt/$max)';
  }

  @override
  String chat_via(String path) {
    return 'przez $path';
  }

  @override
  String chat_unknownAuthor(String id) {
    return 'Nieznany [$id]';
  }

  @override
  String get map_publicKeyPrefixHint => 'np. ab12';

  @override
  String get common_unknown => 'Nieznany';

  @override
  String get backup_abortedNotConnected =>
      'Kopia zapasowa przerwana: radio nie jest połączone';

  @override
  String backup_abortedTimeout(String step) {
    return 'Kopia zapasowa przerwana: $step nie zakończyła się na czas';
  }

  @override
  String get backup_stepChannelSync => 'synchronizacja kanałów';

  @override
  String get backup_stepContactSync => 'synchronizacja kontaktów';

  @override
  String get backup_stepFullContactSync => 'pełna synchronizacja kontaktów';

  @override
  String get restore_identityNotAccepted =>
      'Klucz tożsamości radia nie został przyjęty';

  @override
  String restore_notAccepted(String what) {
    return 'Nie przyjęto: $what';
  }

  @override
  String restore_commandNotAccepted(String command) {
    return 'Nie przyjęto polecenia „$command”';
  }

  @override
  String restore_commandNoReply(String command) {
    return 'Brak odpowiedzi na polecenie „$command”';
  }

  @override
  String restore_channelNotAccepted(String name) {
    return 'Nie przyjęto kanału „$name”';
  }

  @override
  String restore_channelSlotNotAccepted(int slot) {
    return 'Nie przyjęto kanału w miejscu $slot';
  }

  @override
  String restore_channelSlotNotCleared(int slot) {
    return 'Nie wyczyszczono miejsca na kanał $slot';
  }

  @override
  String restore_contactNotAccepted(String name) {
    return 'Nie przyjęto kontaktu „$name”';
  }

  @override
  String get restore_identityNotConfirmed =>
      'Radio nie potwierdziło na czas przywróconej tożsamości';

  @override
  String get restore_contactsStillSyncing =>
      'Lista kontaktów wciąż się synchronizowała, gdy przywracanie się zakończyło';

  @override
  String channelHealth_noName(int slot) {
    return 'Miejsce $slot ma klucz, ale nie ma nazwy.';
  }

  @override
  String channelHealth_duplicate(String slots, String name) {
    return 'Zduplikowany kanał: miejsca $slots mają ten sam klucz ($name). Usuń zbędne miejsce.';
  }

  @override
  String channelHealth_sharedHash(String names) {
    return 'Kanały $names mają ten sam hash w eterze — dostarczanie nadal działa, ale dekodowanie jest wolniejsze, a dla podsłuchujących ruch wygląda tak samo.';
  }

  @override
  String get restore_whyNotInBackup => 'brak w kopii zapasowej';

  @override
  String get restore_whyUnsupported =>
      'nieobsługiwane przez oprogramowanie tego radia';

  @override
  String get restore_whyOnOffOnly =>
      'to radio może je tylko włączyć lub wyłączyć, a kopia zapasowa zezwala na niektóre typy, ale nie na inne';

  @override
  String get restore_whyNoWifi => 'to radio nie ma WiFi';

  @override
  String restore_settingNote(String what, String why) {
    return '$what ($why)';
  }

  @override
  String get restore_repeatTurnedOff =>
      'Przekazywanie przez klienta zostało wyłączone: zapisana częstotliwość nie pozwala na przekazywanie';

  @override
  String get restore_wifiPasswordNote =>
      'Hasło WiFi (kopie zapasowe nigdy go nie przechowują: wpisz je w ustawieniach WiFi, a potem uruchom radio ponownie)';

  @override
  String get restore_labelRadioSettings => 'Ustawienia radia';

  @override
  String get restore_labelTxPower => 'Moc nadawania';

  @override
  String get restore_labelPathHashSize => 'Rozmiar hasha ścieżki';

  @override
  String get restore_labelTelemetryAdvert => 'Ustawienia telemetrii i ogłoszeń';

  @override
  String get restore_labelAutoAddSettings =>
      'Ustawienia automatycznego dodawania kontaktów';

  @override
  String get restore_labelFloodScope => 'Domyślny region pakietów zalewowych';

  @override
  String get restore_labelTuning => 'Ustawienia strojenia';

  @override
  String restore_labelSetting(String key) {
    return 'Ustawienie $key';
  }

  @override
  String get restore_labelClientRepeat => 'Przekazywanie przez klienta';

  @override
  String get restore_labelTelemetrySharing => 'Udostępnianie telemetrii';

  @override
  String get restore_labelAutoAdd => 'Automatyczne dodawanie kontaktów';

  @override
  String get restore_labelAutoAddHops =>
      'Limit skoków dla automatycznego dodawania';

  @override
  String restore_labelRadioSettingsNamed(String names) {
    return 'Ustawienia radia $names';
  }

  @override
  String get restore_labelCliSettings => 'Ustawienia wiersza poleceń';

  @override
  String get restore_labelWifi => 'WiFi';

  @override
  String get backup_notSavedTelemetry => 'udostępnianie telemetrii';

  @override
  String get backup_notSavedAdvertLocation => 'lokalizacja w ogłoszeniach';

  @override
  String get backup_notSavedMultiAcks => 'wielokrotne potwierdzenia';

  @override
  String get backup_notSavedAutoAdd => 'automatyczne dodawanie kontaktów';

  @override
  String get backup_notSavedAutoAddHops =>
      'limit skoków dla automatycznego dodawania';

  @override
  String get backup_notSavedClientRepeat => 'przekazywanie przez klienta';

  @override
  String get backup_notSavedPathHash => 'rozmiar hasha ścieżki';

  @override
  String get backup_notSavedFloodScope => 'domyślny region pakietów zalewowych';

  @override
  String get backup_notSavedTuning => 'strojenie';

  @override
  String get backup_notSavedCli => 'ustawienia wiersza poleceń';

  @override
  String get settings_infoFirmwareVersion => 'Wersja oprogramowania';

  @override
  String get settings_infoProtocolVersion => 'Wersja protokołu';

  @override
  String get settings_infoTransportType => 'Rodzaj połączenia';

  @override
  String get settings_infoCurrentTxPower => 'Bieżąca moc nadawania';

  @override
  String get settings_infoMaxTxPower => 'Maksymalna moc nadawania';

  @override
  String get settings_infoFrequency => 'Częstotliwość';

  @override
  String get settings_infoSpreadingFactor => 'Współczynnik rozpraszania (SF)';

  @override
  String get settings_infoCodingRate => 'Współczynnik kodowania (CR)';

  @override
  String get settings_pathHashSize => 'Rozmiar hasha ścieżki';

  @override
  String get settings_pathHashSizeSubtitle =>
      'Ustaw rozmiar hasha ścieżki (1–2 bajty)';

  @override
  String get settings_forgetRoutes => 'Zapomnij wszystkie trasy';

  @override
  String get settings_forgetRoutesSubtitle =>
      'Uczy się każdej trasy od nowa przy obecnym rozmiarze hasha ścieżki. Następna wiadomość do każdego kontaktu raz pójdzie zalewowo.';

  @override
  String get settings_purgeContacts => 'Wyczyść kontakty';

  @override
  String get settings_purgeContactsSubtitle =>
      'Usuń z urządzenia kontakty spoza ulubionych';

  @override
  String get settings_backUp => 'Utwórz kopię zapasową tego radia';

  @override
  String get settings_backUpSubtitle =>
      'Zapisz do pliku tożsamość, ustawienia, kanały i kontakty radia oraz ustawienia aplikacji';

  @override
  String get settings_restore => 'Przywróć to radio';

  @override
  String get settings_restoreSubtitle =>
      'Skonfiguruj radio z pliku kopii zapasowej';

  @override
  String get settings_noLearnedRoutes => 'Radio nie ma wyuczonych tras.';

  @override
  String settings_forgetRoutesConfirm(int routes, int bytes) {
    String _temp0 = intl.Intl.pluralLogic(
      routes,
      locale: localeName,
      other: 'Radio przechowuje $routes wyuczonej trasy',
      many: 'Radio przechowuje $routes wyuczonych tras',
      few: 'Radio przechowuje $routes wyuczone trasy',
      one: 'Radio przechowuje 1 wyuczoną trasę',
    );
    String _temp1 = intl.Intl.pluralLogic(
      bytes,
      locale: localeName,
      other: '$bytes bajta',
      many: '$bytes bajtach',
      few: '$bytes bajtach',
      one: '1 bajcie',
    );
    return '$_temp0, każdą z rozmiarem hasha, z jakim została wyuczona. Po ich zapomnieniu następna wiadomość do każdego kontaktu raz pójdzie zalewowo i nauczy się trasy od nowa przy $_temp1.';
  }

  @override
  String get settings_forget => 'Zapomnij';

  @override
  String get settings_forgettingRoutes => 'Zapominanie tras…';

  @override
  String settings_forgotRoutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zapomniano $count trasy.',
      many: 'Zapomniano $count tras.',
      few: 'Zapomniano $count trasy.',
      one: 'Zapomniano 1 trasę.',
    );
    return '$_temp0';
  }

  @override
  String get settings_pathHashSizeHelp =>
      'Wybierz liczbę bajtów na skok. Większy hash zmniejsza liczbę kolizji, ale też maksymalną liczbę skoków (1 bajt ≈ 64 skoki, 2 bajty ≈ 32 skoki).';

  @override
  String settings_pathHashBytes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bajta',
      many: '$count bajtów',
      few: '$count bajty',
      one: '1 bajt',
    );
    return '$_temp0';
  }

  @override
  String get settings_pathHashSizeUpdated =>
      'Zaktualizowano rozmiar hasha ścieżki.';

  @override
  String get settings_purgeContactsConfirm =>
      'Spowoduje to usunięcie kontaktów z pamięci urządzenia. Bez kopii zapasowej nie da się tego cofnąć.';

  @override
  String get settings_purgeIncludeFavorites => 'Uwzględnij ulubione';

  @override
  String get settings_purgeIncludeFavoritesSubtitle =>
      'Po zaznaczeniu zostaną usunięte także kontakty oznaczone gwiazdką.';

  @override
  String get settings_purge => 'Wyczyść';

  @override
  String get settings_backUpConfirmTitle =>
      'Utworzyć kopię zapasową tego radia?';

  @override
  String get settings_backUpConfirm =>
      'Kopia zapasowa zapisuje tożsamość, nazwę, ustawienia radiowe, kanały i kontakty radia oraz ustawienia tej aplikacji.\n\nPlik zawiera klucz prywatny radia, klucze kanałów i zapisane hasła przekaźników. Każdy, kto ma ten plik, może czytać twoje wiadomości i wysyłać jako to radio, więc przechowuj go w bezpiecznym miejscu.\n\nZapisywane są tylko ustawienia, które zgłasza oprogramowanie tego radia. Ustawienia dostępne tylko na własnym ekranie radia (np. brzęczyk) nie są uwzględniane.';

  @override
  String get settings_backUpAction => 'Utwórz kopię';

  @override
  String get settings_backupReadingSettings => 'Odczytywanie ustawień radia...';

  @override
  String get settings_backingUp => 'Tworzenie kopii zapasowej';

  @override
  String settings_backupReadingContact(int done, int total) {
    return 'Odczytywanie kontaktu $done z $total...';
  }

  @override
  String settings_backupFailed(String error) {
    return 'Tworzenie kopii zapasowej nie powiodło się: $error';
  }

  @override
  String settings_backupSavedTo(String path) {
    return 'Kopię zapasową zapisano w: $path';
  }

  @override
  String get settings_backupUnknownFirmware => 'nieznana wersja';

  @override
  String get settings_backupSavedNoKey =>
      'Kopię zapasową zapisano bez klucza tożsamości';

  @override
  String get settings_backupSaved => 'Kopię zapasową zapisano';

  @override
  String get settings_backupNoKeyExplained =>
      'Oprogramowanie tego radia nie pozwala wyeksportować klucza tożsamości. Przywrócenie tej kopii ustawi radio z nową tożsamością, a twoje kontakty będą musiały je najpierw usłyszeć, zanim będą mogły do niego pisać.';

  @override
  String settings_backupNotSaved(String firmware, String settings) {
    return 'Oprogramowanie tego radia ($firmware) nie zgłasza tych ustawień, więc nie zostały zapisane: $settings. Przywrócenie tej kopii pozostawi je takie, jakie są w radiu.';
  }

  @override
  String get settings_backupParseFailed =>
      'Nie udało się odczytać danych kopii zapasowej. Upewnij się, że to prawidłowy plik kopii zapasowej MeshTrax.';

  @override
  String settings_restoringContacts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Przywracanie $count kontaktu...',
      many: 'Przywracanie $count kontaktów...',
      few: 'Przywracanie $count kontaktów...',
      one: 'Przywracanie 1 kontaktu...',
    );
    return '$_temp0';
  }

  @override
  String get settings_contactsRestored => 'Kontakty zostały przywrócone.';

  @override
  String get settings_restoreConfirmTitle => 'Przywrócić to radio?';

  @override
  String settings_restoreBackupOf(String name, int contacts, int channels) {
    String _temp0 = intl.Intl.pluralLogic(
      contacts,
      locale: localeName,
      other: '$contacts kontaktu',
      many: '$contacts kontaktami',
      few: '$contacts kontaktami',
      one: '1 kontaktem',
    );
    String _temp1 = intl.Intl.pluralLogic(
      channels,
      locale: localeName,
      other: '$channels kanału',
      many: '$channels kanałami',
      few: '$channels kanałami',
      one: '1 kanałem',
    );
    return 'Kopia zapasowa „$name” z $_temp0 i $_temp1.';
  }

  @override
  String settings_restoreBackupOfMade(
    String name,
    String made,
    int contacts,
    int channels,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      contacts,
      locale: localeName,
      other: '$contacts kontaktu',
      many: '$contacts kontaktami',
      few: '$contacts kontaktami',
      one: '1 kontaktem',
    );
    String _temp1 = intl.Intl.pluralLogic(
      channels,
      locale: localeName,
      other: '$channels kanału',
      many: '$channels kanałami',
      few: '$channels kanałami',
      one: '1 kanałem',
    );
    return 'Kopia zapasowa „$name” z $made, z $_temp0 i $_temp1.';
  }

  @override
  String get settings_restoreReplaces =>
      'To zastąpi wszystko w połączonym radiu — tożsamość, nazwę, ustawienia radiowe, kanały i kontakty. Nie można tego cofnąć.';

  @override
  String get settings_restoreReplacesOrApp =>
      'To zastąpi wszystko w połączonym radiu — tożsamość, nazwę, ustawienia radiowe, kanały i kontakty. Możesz też nadpisać ustawienia tej aplikacji tymi z kopii zapasowej. Nie można tego cofnąć.';

  @override
  String get settings_restoreNoIdentity =>
      'Ta kopia zapasowa nie ma klucza tożsamości, więc radio zachowa obecną tożsamość.';

  @override
  String settings_restoreNewerFirmware(String backup, String radio) {
    return 'Kopia pochodzi z radia z nowszym oprogramowaniem ($backup) niż to ($radio). Ustawienia, których to radio nie ma, pozostaną bez zmian.';
  }

  @override
  String get settings_restoreRadioOnly => 'Tylko radio';

  @override
  String get settings_restoreRadioAndApp => 'Radio + ustawienia aplikacji';

  @override
  String get settings_restoreAction => 'Przywróć';

  @override
  String get settings_restoreStarting => 'Rozpoczynanie...';

  @override
  String get settings_restoring => 'Przywracanie';

  @override
  String get settings_restoreStepIdentity => 'Przywracanie tożsamości...';

  @override
  String settings_restoreStepSettings(int done, int total) {
    return 'Zapisywanie ustawień ($done z $total)...';
  }

  @override
  String settings_restoreStepChannels(int done, int total) {
    return 'Zapisywanie kanałów ($done z $total)...';
  }

  @override
  String settings_restoreStepRemoveContacts(int done, int total) {
    return 'Usuwanie kontaktów spoza kopii zapasowej ($done z $total)...';
  }

  @override
  String settings_restoreStepContacts(int done, int total) {
    return 'Zapisywanie kontaktów ($done z $total)...';
  }

  @override
  String get settings_restoreStepResync => 'Ponowne odczytywanie radia...';

  @override
  String settings_restoreFailed(String error) {
    return 'Przywracanie nie powiodło się: $error';
  }

  @override
  String settings_restoreSummaryCounts(int contacts, int channels) {
    String _temp0 = intl.Intl.pluralLogic(
      contacts,
      locale: localeName,
      other: '$contacts kontaktu',
      many: '$contacts kontaktów',
      few: '$contacts kontakty',
      one: '1 kontakt',
    );
    String _temp1 = intl.Intl.pluralLogic(
      channels,
      locale: localeName,
      other: '$channels kanału',
      many: '$channels kanałów',
      few: '$channels kanały',
      one: '1 kanał',
    );
    return 'Przywrócono $_temp0 i $_temp1.';
  }

  @override
  String get settings_restoreIdentityRestored =>
      'Radio używa teraz tożsamości z kopii zapasowej. Jeśli pierwotne radio nadal jest skonfigurowane, trzymaj włączone tylko jedno z nich.';

  @override
  String get settings_restoreIdentityUnsupported =>
      'Oprogramowanie tego radia nie pozwala zaimportować klucza tożsamości, więc zachowuje ono własną tożsamość.';

  @override
  String get settings_restoreIdentityMissing =>
      'Kopia zapasowa nie ma klucza tożsamości, więc radio zachowuje własną tożsamość.';

  @override
  String settings_restoreContactsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Z radia usunięto $count kontaktu spoza kopii zapasowej.',
      many: 'Z radia usunięto $count kontaktów spoza kopii zapasowej.',
      few: 'Z radia usunięto $count kontakty spoza kopii zapasowej.',
      one: 'Z radia usunięto 1 kontakt spoza kopii zapasowej.',
    );
    return '$_temp0';
  }

  @override
  String settings_restoreChannelsDropped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count kanału nie zmieściło się w tym radiu i zostało pominiętych.',
      many:
          '$count kanałów nie zmieściło się w tym radiu i zostało pominiętych.',
      few: '$count kanały nie zmieściły się w tym radiu i zostały pominięte.',
      one: '1 kanał nie zmieścił się w tym radiu i został pominięty.',
    );
    return '$_temp0';
  }

  @override
  String settings_restoreProblems(String list) {
    return 'Problemy:\n$list';
  }

  @override
  String settings_restoreLeftUnchanged(String list) {
    return 'Bez zmian:\n$list';
  }

  @override
  String get settings_restoreRestartApp =>
      'Uruchom aplikację ponownie, aby zastosować wszystkie przywrócone ustawienia.';

  @override
  String get settings_restoreFinishedWithProblems =>
      'Przywracanie zakończone z problemami';

  @override
  String get settings_restoreComplete => 'Przywracanie zakończone';

  @override
  String get settings_restoreRestartRadio => 'Uruchom radio ponownie';

  @override
  String get settings_restoreDone => 'Gotowe';

  @override
  String get nearby_listening => 'Nasłuchiwanie...';

  @override
  String get nearby_repeater => 'Przekaźnik';

  @override
  String get nearby_up => '↑ W górę';

  @override
  String get nearby_down => '↓ W dół';

  @override
  String get nearby_waiting => 'Oczekiwanie na odpowiedzi...';

  @override
  String get nearby_noneHeard => 'Nie usłyszano jeszcze żadnego przekaźnika.';

  @override
  String get nearby_asking => 'Pytanie przekaźników, które cię słyszą...';

  @override
  String nearby_answeredSoFar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Na razie odpowiedziało $count przekaźnika...',
      many: 'Na razie odpowiedziało $count przekaźników...',
      few: 'Na razie odpowiedziały $count przekaźniki...',
      one: 'Na razie odpowiedział 1 przekaźnik...',
    );
    return '$_temp0';
  }

  @override
  String get nearby_tapDiscover =>
      'Stuknij Discover, aby zapytać, które przekaźniki słyszą cię w tej chwili.';

  @override
  String nearby_noAnswer(String ago) {
    return 'Żaden przekaźnik nie odpowiedział ($ago temu). Przekaźniki odpowiadają najwyżej 4 razy na 2 minuty, więc spróbuj ponownie za chwilę.';
  }

  @override
  String nearby_answeredAgo(int count, String ago) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Odpowiedziało $count przekaźnika ($ago temu)',
      many: 'Odpowiedziało $count przekaźników ($ago temu)',
      few: 'Odpowiedziały $count przekaźniki ($ago temu)',
      one: 'Odpowiedział 1 przekaźnik ($ago temu)',
    );
    return '$_temp0';
  }

  @override
  String nearby_rowAnswered(String ago) {
    return 'odpowiedział $ago temu';
  }

  @override
  String nearby_rowHeard(String ago) {
    return 'słyszany $ago temu';
  }

  @override
  String nearby_shareCode(int count, String code) {
    return '$count ma kod $code';
  }

  @override
  String nearby_nearest(String distance) {
    return 'najbliższy $distance';
  }

  @override
  String get nearby_noPosition => 'brak pozycji';

  @override
  String get nearby_notInContacts => 'Brak w kontaktach';

  @override
  String nearby_ambiguous(int count) {
    return 'Ten kod ma $count kontaktów — nie wiadomo który';
  }

  @override
  String get nearby_codeOnly =>
      'Znany jest tylko jego kod — użyj Discover, aby się zalogować';

  @override
  String contacts_autoAdded(String name) {
    return '$name automatycznie dodano do kontaktów.';
  }

  @override
  String contacts_couldNotSave(String name) {
    return 'Nie udało się zapisać $name w kontaktach.';
  }

  @override
  String get qr_cameraNotSupported =>
      'Aparat nie jest obsługiwany.\nUżyj przycisku galerii.';

  @override
  String get qr_cameraPermissionDenied =>
      'Odmówiono dostępu do aparatu.\nWłącz dostęp do aparatu w ustawieniach.';

  @override
  String get qr_cameraUnsupportedDevice =>
      'Aparat nie jest obsługiwany na tym urządzeniu.';

  @override
  String qr_cameraFailed(String details) {
    return 'Nie udało się uruchomić aparatu.\n$details';
  }

  @override
  String get map_failedToLoad => 'Nie udało się wczytać mapy.';

  @override
  String get offlineMaps_startFailed => 'Nie udało się rozpocząć pobierania';

  @override
  String get offlineMaps_restartFailed => 'Nie udało się wznowić pobierania';

  @override
  String get offlineMaps_installFailed => 'Nie udało się zainstalować mapy';

  @override
  String get offlineMaps_copyDriveRemoved => 'Nośnik został odłączony';

  @override
  String get terms_title => 'Zasady społeczności';

  @override
  String get terms_body =>
      'MeshTrax pozwala wymieniać wiadomości przez zdecentralizowaną sieć LoRa mesh. Kontynuując, akceptujesz nasze Warunki korzystania:\n\n• Żadnych treści niestosownych, obraźliwych, nękających ani nielegalnych.\n• Wobec takich treści i zachowań obowiązuje zero tolerancji.\n• Z każdej wiadomości możesz zgłosić treść i zablokować użytkownika.\n\nTreści przechodzą bezpośrednio między urządzeniami; deweloper ich nie przechowuje ani nie kontroluje, ale reaguje na zgłoszenia. Pełne warunki znajdziesz w Ustawienia → Prywatność.';

  @override
  String get terms_decline => 'Odrzuć';

  @override
  String get terms_agree => 'Akceptuję';

  @override
  String get report_noEmailApp =>
      'Brak aplikacji pocztowej do wysłania zgłoszenia.';

  @override
  String get offlineMaps_fileMissing => 'Brak pobranego pliku';

  @override
  String get offlineMaps_checkFailed => 'Plik nie przeszedł sprawdzenia';

  @override
  String get offlineMaps_notOnDrive => 'Pliku nie ma na nośniku';

  @override
  String get offlineMaps_copyFailed => 'Nie udało się skopiować z nośnika';

  @override
  String get offlineMaps_couldNotCheck =>
      'Nie udało się sprawdzić pobranego pliku';

  @override
  String get offlineMaps_noConnection => 'Brak połączenia z serwerem';

  @override
  String get offlineMaps_storageOrNetworkError => 'Błąd pamięci lub sieci';

  @override
  String get offlineMaps_badAddress => 'Nieprawidłowy adres pobierania';

  @override
  String get offlineMaps_resumeFailed =>
      'Nie udało się kontynuować pobierania od miejsca, w którym zostało przerwane';

  @override
  String get offlineMaps_unknownError => 'Nieznany błąd';

  @override
  String get offlineMaps_fileInstallFailed =>
      'Nie udało się zainstalować pobranego pliku';

  @override
  String get healthRule_radioNameTitle => 'Radio wciąż ma domyślną nazwę';

  @override
  String get healthRule_radioNameWhy =>
      'Twoje radio wciąż używa domyślnej nazwy, ciągu liter i cyfr, więc nikt nie wie, kim jesteś.';

  @override
  String get healthRule_radioFrequencyTitle =>
      'Radio nie korzysta z regionalnego presetu';

  @override
  String get healthRule_radioFrequencyWhy =>
      'Ustawienia radia nie pasują do żadnego regionalnego presetu w aplikacji. Jeśli twoja lokalna sieć korzysta z presetu, możesz jej nie słyszeć albo ona może nie słyszeć ciebie.';

  @override
  String get healthRule_radioFactorySettingsTitle =>
      'Radio wciąż ma fabryczną częstotliwość';

  @override
  String get healthRule_radioFactorySettingsWhy =>
      'Poza UE, Wielką Brytanią i Szwajcarią wybierz preset swojego regionu, żeby słyszeć lokalną sieć i być przez nią słyszanym. Jeśli to już pasuje do twojej lokalnej sieci, dotknij „Nie pokazuj ponownie”.';

  @override
  String get healthRule_radioPositionTitle => 'Radio nie ma pozycji';

  @override
  String get healthRule_radioGpsTitle => 'GPS jest wyłączony';

  @override
  String get healthRule_radioGpsFix => 'Włącz GPS.';

  @override
  String get healthRule_radioAutoAddUsersTitle =>
      'Automatyczne dodawanie użytkowników jest wyłączone';

  @override
  String get healthRule_radioAutoAddUsersWhy =>
      'Osoby, które słyszysz, nie są zapisywane w radiu, a ono może czytać wiadomości bezpośrednie tylko od zapisanych kontaktów. Ktoś nowy nie dotrze do ciebie, dopóki go nie dodasz.';

  @override
  String get healthRule_radioAutoAddUsersFix =>
      'Włącz automatyczne dodawanie użytkowników.';

  @override
  String get healthRule_radioAutoAddRepeatersTitle =>
      'Automatyczne dodawanie przekaźników jest włączone';

  @override
  String get healthRule_radioAutoAddRepeatersWhy =>
      'Każdy słyszany przekaźnik zajmuje miejsce na ograniczonej liście kontaktów radia, więc zostaje mniej miejsca dla ludzi. Aplikacja i tak pokazuje te, które słyszy, więc możesz dodać jeden, gdy będzie potrzebny.';

  @override
  String get healthRule_radioAutoAddRepeatersFix =>
      'Wyłącz automatyczne dodawanie przekaźników.';

  @override
  String get healthRule_radioAutoAddRoomsTitle =>
      'Automatyczne dodawanie serwerów pokoi jest włączone';

  @override
  String get healthRule_radioAutoAddRoomsWhy =>
      'Każdy słyszany serwer pokoju zajmuje miejsce na ograniczonej liście kontaktów radia, więc zostaje mniej miejsca dla ludzi. Aplikacja i tak pokazuje te, które słyszy, więc możesz dodać te, z których korzystasz.';

  @override
  String get healthRule_radioAutoAddRoomsFix =>
      'Wyłącz automatyczne dodawanie serwerów pokoi.';

  @override
  String get healthRule_radioAutoAddSensorsTitle =>
      'Automatyczne dodawanie czujników jest włączone';

  @override
  String get healthRule_radioAutoAddSensorsWhy =>
      'Każdy słyszany czujnik zajmuje miejsce na ograniczonej liście kontaktów radia, więc zostaje mniej miejsca dla ludzi. Aplikacja i tak pokazuje te, które słyszy, więc możesz dodać te, z których korzystasz.';

  @override
  String get healthRule_radioAutoAddSensorsFix =>
      'Wyłącz automatyczne dodawanie czujników.';

  @override
  String get healthRule_radioAutoAddOverwriteOldestTitle =>
      'Nadpisywanie najstarszego kontaktu jest wyłączone';

  @override
  String get healthRule_radioAutoAddOverwriteOldestWhy =>
      'Gdy lista kontaktów jest pełna, nowe kontakty nie są zapisywane. To ustawienie robi miejsce, zastępując najstarszy kontakt, który nie jest ulubiony. Zastąpiony kontakt znika z czatów, gdy jego wiadomości zostaną przeczytane, a same wiadomości zostają. Odpowiedź dodaje go z powrotem.';

  @override
  String get healthRule_radioAutoAddOverwriteOldestFix =>
      'Włącz nadpisywanie najstarszego kontaktu.';

  @override
  String get healthRule_radioClientRepeatTitle =>
      'To radio powtarza ruch innych osób';

  @override
  String get healthRule_radioClientRepeatWhy =>
      'Powtarzanie przez klienta jest włączone. Radio połączone z telefonem, które powtarza, dodaje szumu w sieci i szybciej rozładowuje baterię.';

  @override
  String get healthRule_radioPathHashWidthTitle =>
      'Radio używa 1-bajtowych kodów przekaźników';

  @override
  String get healthRule_radioPathHashWidthWhy =>
      'Pathfinder nie może uczyć się z kodów 1-bajtowych, bo zbyt wiele przekaźników ma ten sam kod, więc nie będzie działać poprawnie. Przejdź na kody 2-bajtowe. Przekaźniki z oprogramowaniem starszym niż 1.14 ich nie przekazują.';

  @override
  String get healthRule_radioPathHashWidthFix =>
      'Przełącz to radio na 2-bajtowe kody przekaźników.';

  @override
  String healthRule_radioFirmwareTitle(String version) {
    return 'Oprogramowanie radia jest starsze niż $version';
  }

  @override
  String get healthRule_radioFirmwareWhy =>
      'Nowsze oprogramowanie poprawia błędy i dodaje funkcje, z których ta aplikacja może korzystać. Do aktualizacji potrzebny jest komputer z Chrome lub Edge.';

  @override
  String get healthRule_firmwareFlasher =>
      'Otwórz narzędzie do wgrywania oprogramowania';

  @override
  String get healthRule_radioTraxFirmwareTitle =>
      'To radio nie może przekazywać dalej, więc tryb TRAX nie zadziała';

  @override
  String get healthRule_radioTraxFirmwareWhy =>
      'Tryb TRAX wymaga, żeby radio przekazywało dalej dla grupy, a do tego potrzebne jest oprogramowanie 1.13 lub nowsze. W terenie nie ma internetu do aktualizacji, więc zaktualizuj je przed wyjazdem.';

  @override
  String get healthRule_radioClockTitle => 'Zegar radia mocno się rozjechał';

  @override
  String get healthRule_radioClockWhy =>
      'Radio umieszcza własny czas w swoich ogłoszeniach i w informacji, kiedy ostatnio słyszało każdy kontakt. Gdy zegar mocno się rozjechał, inne radia mogą pokazywać dla ciebie zły czas i mogą ignorować twoje ogłoszenia.';

  @override
  String get healthRule_radioClockFix =>
      'Ustaw zegar radia według tego urządzenia.';

  @override
  String get healthRule_radioClockAhead =>
      'Zegar radia spieszy się względem tego urządzenia. Oprogramowanie nie cofa zegara, więc aplikacja nie może tego naprawić.';

  @override
  String get healthRule_radioContactsFullTitle =>
      'Tabela kontaktów jest prawie pełna';

  @override
  String get healthRule_radioContactsFullWhy =>
      'Gdy lista kontaktów radia jest pełna, nie może ono dodać nikogo nowego, chyba że nadpisze najstarszy kontakt, który nie jest ulubiony.';

  @override
  String get healthRule_radioStorageFullTitle =>
      'Pamięć radia jest prawie pełna';

  @override
  String get healthRule_radioStorageFullWhy =>
      'Radio trzyma kontakty i ustawienia w małej pamięci flash. Gdy się zapełni, zapisywanie może się nie udać.';

  @override
  String get healthRule_radioBatteryLowTitle => 'Bateria radia jest słaba';

  @override
  String get healthRule_radioChannelsTitle => 'Miejsca kanałów wymagają uwagi';

  @override
  String get healthRule_radioChannelsWhy =>
      'Dwa miejsca mają ten sam klucz, miejsce z kluczem nie ma nazwy albo dwa kanały wyglądają w eterze tak samo. Szczegóły są poniżej.';

  @override
  String get healthRule_radioSecondAppTitle =>
      'Inna aplikacja chyba korzysta z tego radia';

  @override
  String get healthRule_radioSecondAppWhy =>
      'Wiadomości i ustawienia mogą się pomieszać. Zamknij drugą aplikację. To ostrzeżenie zostaje do ponownego połączenia.';

  @override
  String get healthRule_regionsNoPlainNearbyTitle =>
      'Pobliskie przekaźniki powtarzają tylko wiadomości z regionem';

  @override
  String get healthRule_regionsNoPlainNearbyWhy =>
      'Przekaźniki, które ostatnio odpowiedziały na twoje Discover, nie przekazują wiadomości bez regionu, takich jak Public. Umieść swoje kanały w regionie, który przenoszą: Ustawienia → Regiony je pokazują.';

  @override
  String get healthRule_regionsChannelNotCarriedTitle =>
      'Region kanału nie jest przenoszony w pobliżu';

  @override
  String get healthRule_regionsChannelNotCarriedWhy =>
      'Żaden przekaźnik, który ostatnio odpowiedział na twoje Discover, nie przenosi tych regionów, więc wiadomości tych kanałów nie docierają dalej niż do radiów w zasięgu.';

  @override
  String get healthRule_appMapWifiOnlyTitle =>
      'Pobieranie dozwolone przez dane komórkowe';

  @override
  String get healthRule_appMapWifiOnlyFix => 'Pobieraj tylko przez Wi-Fi.';

  @override
  String get healthRule_appMapThemeTitle => 'Motyw mapy';

  @override
  String get healthRule_appMapThemeFix => 'Używaj jasnego motywu mapy.';

  @override
  String get healthRule_appNotificationsOffTitle =>
      'Powiadomienia są wyłączone';

  @override
  String get healthRule_appNotificationsOffWhy =>
      'Nie dowiesz się o nowych wiadomościach, jeśli aplikacja nie jest otwarta.';

  @override
  String get healthRule_appNotificationsOffFix => 'Włącz powiadomienia.';

  @override
  String get healthRule_appNotificationsBlockedTitle =>
      'To urządzenie blokuje powiadomienia';

  @override
  String get healthRule_appNotificationsBlockedWhy =>
      'Powiadomienia są włączone w MeshTrax, ale to urządzenie nie pozwala na wszystkie, więc część albo wszystkie się nie pojawią.';

  @override
  String get healthRule_appSosDndTitle =>
      'Alerty SOS nie przechodzą przez tryb Nie przeszkadzać';

  @override
  String get healthRule_appSosDndWhy =>
      'Jeśli ktoś z twojej grupy wyśle SOS w nocy, gdy ten telefon jest w trybie Nie przeszkadzać, telefon wycisza je albo w ogóle go nie pokazuje, więc cię nie obudzi. Pozwól alertom SOS omijać tryb Nie przeszkadzać.';

  @override
  String get healthRule_appSosAlarmVolumeTitle =>
      'Głośność alarmu jest wyłączona lub niska';

  @override
  String get healthRule_appSosAlarmVolumeWhy =>
      'Alert SOS dzwoni z głośnością alarmu tego telefonu, tą samą co budzik, a nie z głośnością dzwonka czy multimediów. Gdy jest wyłączona lub niska, SOS w nocy może cię nie obudzić.';

  @override
  String get healthRule_appNotifyDmTitle =>
      'Powiadomienia o wiadomościach bezpośrednich są wyłączone';

  @override
  String get healthRule_appNotifyDmWhy =>
      'Nie dowiesz się, że ktoś wysłał ci wiadomość bezpośrednią, jeśli aplikacja nie jest otwarta.';

  @override
  String get healthRule_appNotifyDmFix =>
      'Włącz powiadomienia o wiadomościach bezpośrednich.';

  @override
  String get healthRule_appNotifyChannelTitle =>
      'Powiadomienia o wiadomościach na kanałach są wyłączone';

  @override
  String get healthRule_appNotifyChannelWhy =>
      'Nie dowiesz się o nowych wiadomościach na swoich kanałach, jeśli aplikacja nie jest otwarta. Jeśli kanał jest zbyt ruchliwy, wycisz raczej ten kanał.';

  @override
  String get healthRule_appNotifyChannelFix =>
      'Włącz powiadomienia o wiadomościach na kanałach.';

  @override
  String get healthRule_appNotifyMentionTitle =>
      'Powiadomienia o wzmiankach są wyłączone';

  @override
  String get healthRule_appNotifyMentionWhy =>
      'Nie dowiesz się, gdy ktoś o tobie wspomni lub ci odpowie. Gdy są włączone, dowiesz się o tym nawet na kanałach, które wyciszyłeś.';

  @override
  String get healthRule_appNotifyMentionFix =>
      'Włącz powiadomienia o wzmiankach.';

  @override
  String get healthRule_appNotifyAdvertTitle =>
      'Powiadomienia o ogłoszeniach są włączone';

  @override
  String get healthRule_appNotifyAdvertWhy =>
      'Dostajesz powiadomienie za każdym razem, gdy słychać nowe radio lub przekaźnik, a w ruchliwej sieci szybko się to sumuje.';

  @override
  String get healthRule_appNotifyAdvertFix =>
      'Wyłącz powiadomienia o ogłoszeniach.';

  @override
  String get healthRule_appNotifyPublicChannelTitle =>
      'Kanał Public wysyła ci powiadomienia';

  @override
  String get healthRule_appNotifyPublicChannelWhy =>
      'Każdy w sieci może pisać na Public, więc może on często cię powiadamiać. Wycisz go i zostaw włączone powiadomienia o wzmiankach: nadal będziesz wiedzieć, gdy ktoś mówi do ciebie albo o tobie.';

  @override
  String get healthRule_appNotifyPublicChannelFix => 'Wycisz kanał Public.';

  @override
  String get healthRule_appMessageTracingTitle =>
      'Śledzenie wiadomości jest wyłączone';

  @override
  String get healthRule_appMessageTracingFix => 'Włącz śledzenie wiadomości.';

  @override
  String get healthRule_appDmRetriesTitle =>
      'Wiadomości bezpośrednie mają za mało prób';

  @override
  String get healthRule_appDmRetriesWhy =>
      'Przy mniej niż 4 próbach wiadomość bezpośrednia dostaje jedną próbę trasą, zanim aplikacja wyśle ją zalewem do całej sieci. Przy 4 lub 5 może najpierw dostać drugą próbę trasą, jeśli aplikacja ma jakąś do wypróbowania, więc więcej wiadomości dociera bez zalewania. Jeśli nie ma, dodatkowa próba idzie zalewem.';

  @override
  String get healthRule_appDmRetriesFix =>
      'Ustaw liczbę prób wiadomości bezpośrednich na 4.';

  @override
  String get healthRule_appChannelRetriesTitle =>
      'Ponowne próby wiadomości na kanałach';

  @override
  String get healthRule_appChannelRetriesFix =>
      'Ustaw ponowne próby wiadomości na kanałach na 1.';

  @override
  String get healthRule_appChannelRetriesObserversTitle =>
      'Daj więcej prób niesłyszanym wiadomościom na kanałach';

  @override
  String get healthRule_appChannelRetriesObserversWhy =>
      'Gdy twoje radio nie słyszy żadnego przekaźnika, który przekazałby wiadomość na kanale, MeshTrax wysyła ją ponownie najwyżej raz. Przy włączonym „Sprawdzaj wysyłki u obserwatorów” aplikacja najpierw pyta serwer obserwatorów i nigdy nie wysyła ponownie wiadomości, którą obserwator usłyszał, więc dodatkowe próby idą tylko do wiadomości, które naprawdę nie wyszły. „Napraw” ustawia ponowne próby na kanałach na 2.';

  @override
  String get healthRule_appChannelRetriesObserversFix =>
      'Ustaw ponowne próby wiadomości na kanałach na 2.';

  @override
  String get healthRule_appAutoFavoriteTitle =>
      'Nowe czaty nie są oznaczane jako ulubione';

  @override
  String get healthRule_appAutoFavoriteWhy =>
      'Gdy lista kontaktów jest pełna, radio może nadpisać kontakt, który nie jest ulubiony. Oznaczanie osób jako ulubionych przy rozpoczęciu czatu zatrzymuje je w radiu.';

  @override
  String get healthRule_appAutoFavoriteFix =>
      'Automatycznie oznaczaj nowe czaty jako ulubione.';

  @override
  String get healthRule_appJumpToOldestUnreadTitle =>
      'Czaty otwierają się na najnowszej wiadomości';

  @override
  String get healthRule_appJumpToOldestUnreadWhy =>
      'Czat z nieprzeczytanymi wiadomościami otwiera się na najnowszej, więc możesz przegapić wcześniejsze. Przejście do najstarszej nieprzeczytanej zaczyna od pierwszej, której nie przeczytałeś.';

  @override
  String get healthRule_appJumpToOldestUnreadFix =>
      'Włącz przejście do najstarszej nieprzeczytanej.';

  @override
  String get healthRule_appSenderNameColorsTitle =>
      'Wszyscy nadawcy na kanale mają ten sam kolor nazwy';

  @override
  String get healthRule_appSenderNameColorsWhy =>
      'Gdy każdy nadawca ma własny kolor, łatwiej zobaczyć, kto co powiedział na ruchliwym kanale.';

  @override
  String get healthRule_appSenderNameColorsFix =>
      'Włącz kolorowe nazwy nadawców.';

  @override
  String get healthRule_appTextFormattingTitle =>
      'Formatowanie tekstu jest wyłączone';

  @override
  String get healthRule_appTextFormattingWhy =>
      'Wiadomości pokazują surowe znaki, np. **pogrubienie**, zamiast formatowania, które oznaczają.';

  @override
  String get healthRule_appTextFormattingFix => 'Włącz formatowanie tekstu.';

  @override
  String get healthRule_appAutoConnectTitle =>
      'Automatyczne łączenie z ostatnim radiem jest wyłączone';

  @override
  String get healthRule_appAutoConnectFix =>
      'Włącz automatyczne łączenie z ostatnim radiem.';

  @override
  String get healthRule_appIncrementalSyncTitle =>
      'Kontakty są pobierane w całości przy każdym połączeniu';

  @override
  String get healthRule_appIncrementalSyncWhy =>
      'Przy każdym połączeniu aplikacja pobiera całą listę kontaktów, co przy kilkuset kontaktach może trwać 25 sekund. Synchronizacja przyrostowa pyta tylko o zmiany, więc ponowne łączenie jest dużo szybsze.';

  @override
  String get healthRule_appIncrementalSyncFix =>
      'Włącz przyrostową synchronizację kontaktów.';

  @override
  String get healthRule_appPathfinderTitle => 'Pathfinder jest wyłączony';

  @override
  String get healthRule_appPathfinderWhy =>
      'Twoje radio pamięta jedną trasę do każdego kontaktu i zalewa całą sieć, gdy ta trasa zawiedzie. Pathfinder uczy się tras ze wszystkiego, co słyszy radio, najpierw próbuje najlepszych i zalewa sieć tylko w ostateczności. Potrzebuje kilku godzin słuchania, zanim zacznie pomagać, a dopóki nie nauczy się trasy, wiadomości do tego kontaktu idą zalewem.';

  @override
  String get healthRule_appPathfinderFix => 'Włącz Pathfinder.';

  @override
  String get healthRule_appDebugLogTitle =>
      'Dziennik debugowania aplikacji jest włączony';

  @override
  String get healthRule_appDebugLogWhy =>
      'Dziennik debugowania przechowuje do 20 000 wierszy, w pamięci i w pliku. Wyłącz go, chyba że szukasz przyczyny problemu.';

  @override
  String get healthRule_appDebugLogFix => 'Wyłącz dziennik debugowania.';

  @override
  String get healthRule_appBatterySleepTitle => 'Telefon może usypiać MeshTrax';

  @override
  String get healthRule_appBatterySleepWhy =>
      'Ten telefon może zatrzymywać aplikacje w tle, żeby oszczędzać baterię, co odcina twoje radio. Przy wyłączonym ekranie wiadomości mogą przestać przychodzić.';
}
