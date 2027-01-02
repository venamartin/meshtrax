// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bg.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_hu.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_nl.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_sk.dart';
import 'app_localizations_sl.dart';
import 'app_localizations_sv.dart';
import 'app_localizations_uk.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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
    Locale('bg'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('hu'),
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('nl'),
    Locale('pl'),
    Locale('pt'),
    Locale('ru'),
    Locale('sk'),
    Locale('sl'),
    Locale('sv'),
    Locale('uk'),
    Locale('zh'),
  ];

  /// No description provided for @tray_photo.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get tray_photo;

  /// No description provided for @photo_settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get photo_settingsTitle;

  /// No description provided for @photo_enableHint.
  ///
  /// In en, this message translates to:
  /// **'Send and see photos over the radio. Needs the {size} photo model on this phone.'**
  String photo_enableHint(String size);

  /// No description provided for @photo_sendTitle.
  ///
  /// In en, this message translates to:
  /// **'Photo to {channel}'**
  String photo_sendTitle(String channel);

  /// No description provided for @photo_squareIntro.
  ///
  /// In en, this message translates to:
  /// **'Pick a photo, then choose the square to send.'**
  String get photo_squareIntro;

  /// No description provided for @photo_takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get photo_takePhoto;

  /// No description provided for @photo_choosePhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose a photo'**
  String get photo_choosePhoto;

  /// No description provided for @photo_chooseAnother.
  ///
  /// In en, this message translates to:
  /// **'Choose another photo'**
  String get photo_chooseAnother;

  /// No description provided for @photo_cropHint.
  ///
  /// In en, this message translates to:
  /// **'Move and zoom until what matters fills the square. Close up, it comes through much clearer.'**
  String get photo_cropHint;

  /// No description provided for @photo_preview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get photo_preview;

  /// No description provided for @photo_changeCrop.
  ///
  /// In en, this message translates to:
  /// **'Change crop'**
  String get photo_changeCrop;

  /// No description provided for @photo_checkingAndCoding.
  ///
  /// In en, this message translates to:
  /// **'Checking and coding the photo…'**
  String get photo_checkingAndCoding;

  /// No description provided for @photo_modelMissing.
  ///
  /// In en, this message translates to:
  /// **'The photo model isn\'t on this device. Turn on Photos in App settings, Messaging, to download it.'**
  String get photo_modelMissing;

  /// No description provided for @photo_previewNoMemory.
  ///
  /// In en, this message translates to:
  /// **'Not enough memory here to show what they will see. You can still send it.'**
  String get photo_previewNoMemory;

  /// No description provided for @photo_rebuildingPreview.
  ///
  /// In en, this message translates to:
  /// **'Rebuilding what they will see… about 20 seconds'**
  String get photo_rebuildingPreview;

  /// No description provided for @photo_prepareFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t prepare the photo: {error}'**
  String photo_prepareFailed(String error);

  /// No description provided for @photo_flaggedNotSent.
  ///
  /// In en, this message translates to:
  /// **'This photo can\'t be sent: the safety check flagged it.'**
  String get photo_flaggedNotSent;

  /// No description provided for @photo_tagTitle.
  ///
  /// In en, this message translates to:
  /// **'Tag (optional)'**
  String get photo_tagTitle;

  /// No description provided for @photo_blurFaces.
  ///
  /// In en, this message translates to:
  /// **'Blur faces'**
  String get photo_blurFaces;

  /// No description provided for @photo_facesBlurred.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 face blurred} other{{count} faces blurred}}'**
  String photo_facesBlurred(int count);

  /// No description provided for @photo_facesDarkened.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 face covered in grey: blurred, the photo didn\'t pass the safety check} other{{count} faces covered in grey: blurred, the photo didn\'t pass the safety check}}'**
  String photo_facesDarkened(int count);

  /// No description provided for @photo_includePosition.
  ///
  /// In en, this message translates to:
  /// **'Include location'**
  String get photo_includePosition;

  /// No description provided for @photo_noPosition.
  ///
  /// In en, this message translates to:
  /// **'Your radio has no location'**
  String get photo_noPosition;

  /// No description provided for @photo_distance10km.
  ///
  /// In en, this message translates to:
  /// **'10 km'**
  String get photo_distance10km;

  /// No description provided for @photo_distance600m.
  ///
  /// In en, this message translates to:
  /// **'600 m'**
  String get photo_distance600m;

  /// No description provided for @photo_distance40m.
  ///
  /// In en, this message translates to:
  /// **'40 m'**
  String get photo_distance40m;

  /// No description provided for @photo_distance2m.
  ///
  /// In en, this message translates to:
  /// **'2 m'**
  String get photo_distance2m;

  /// No description provided for @photo_positionAt.
  ///
  /// In en, this message translates to:
  /// **'{position}, to about {distance}'**
  String photo_positionAt(String position, String distance);

  /// No description provided for @photo_zeroHop.
  ///
  /// In en, this message translates to:
  /// **'Zero hop'**
  String get photo_zeroHop;

  /// Option under the photo being prepared: only what the sender taps is sent, the rest made black, so the photo takes fewer packets.
  ///
  /// In en, this message translates to:
  /// **'Subject only'**
  String get photo_subjectOnly;

  /// Button under the photo being prepared: crops the square around what the sender taps.
  ///
  /// In en, this message translates to:
  /// **'Auto crop'**
  String get photo_autoCrop;

  /// Hint under the photo while the sender picks the subject for Subject only or Auto crop.
  ///
  /// In en, this message translates to:
  /// **'Tap what matters. Tap more things to add them.'**
  String get photo_tapWhatMatters;

  /// Shown while the app outlines what the sender just tapped.
  ///
  /// In en, this message translates to:
  /// **'Outlining…'**
  String get photo_outlining;

  /// Forgets what the sender tapped, to tap again.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get photo_clearTaps;

  /// The tap found no object to outline.
  ///
  /// In en, this message translates to:
  /// **'Nothing to outline there. Tap the middle of it.'**
  String get photo_nothingThere;

  /// Under the Zero hop switch, which is on and can't be turned off, when the channel is set to Nearby only.
  ///
  /// In en, this message translates to:
  /// **'This channel is Nearby only'**
  String get photo_zeroHopNearbyOnly;

  /// No description provided for @photo_repairPacket.
  ///
  /// In en, this message translates to:
  /// **'Repair packet'**
  String get photo_repairPacket;

  /// No description provided for @photo_sendFigures.
  ///
  /// In en, this message translates to:
  /// **'{packets, plural, =1{1 packet} other{{packets} packets}} · about {sendTime} to send'**
  String photo_sendFigures(int packets, String sendTime);

  /// No description provided for @photo_seconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s'**
  String photo_seconds(String seconds);

  /// No description provided for @photo_blockedWaitRepeaters.
  ///
  /// In en, this message translates to:
  /// **'On MeshCore frequencies, a photo of {packets} packets goes through repeaters {gap} minutes after your last one. Send it in {minutes} min, or zero hop now.'**
  String photo_blockedWaitRepeaters(int packets, int gap, int minutes);

  /// No description provided for @photo_send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get photo_send;

  /// No description provided for @photo_sending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get photo_sending;

  /// No description provided for @photo_sendingPacket.
  ///
  /// In en, this message translates to:
  /// **'Packet {sent} of {total}'**
  String photo_sendingPacket(int sent, int total);

  /// No description provided for @photo_sendingRepairPacket.
  ///
  /// In en, this message translates to:
  /// **'Packet {sent} of {total} (repair)'**
  String photo_sendingRepairPacket(int sent, int total);

  /// No repeater was heard passing this packet on, so it goes out once more.
  ///
  /// In en, this message translates to:
  /// **'Packet {sent} of {total} again'**
  String photo_sendingPacketAgain(int sent, int total);

  /// Under a photo of mine in the chat: only one repeater was heard passing this packet on, so MeshTrax asks the observers whether they heard it before the next packet goes.
  ///
  /// In en, this message translates to:
  /// **'Packet {sent} of {total}: asking observers'**
  String photo_askingObservers(int sent, int total);

  /// Under a photo of mine in the chat: no repeater passed this packet on and no observer heard it, every time it went, so the photo waits until a repeater is heard hearing this radio before it goes on.
  ///
  /// In en, this message translates to:
  /// **'Packet {sent} of {total}: waiting for a repeater that hears this radio'**
  String photo_waitingForHearer(int sent, int total);

  /// Shown as soon as the user taps Photo, on MeshCore frequencies, while the wait after their last photo through repeaters isn't over.
  ///
  /// In en, this message translates to:
  /// **'Next photo through repeaters in {minutes} min'**
  String photo_waitTitle(int minutes);

  /// No description provided for @photo_waitBody.
  ///
  /// In en, this message translates to:
  /// **'On MeshCore frequencies, photos share the air with everyone: after a photo of {packets} packets through repeaters, the next waits {gap} minutes. A zero hop photo reaches only the radios near you, and can go now.'**
  String photo_waitBody(int packets, int gap);

  /// Under the Zero hop switch, locked on, when the user chose zero hop because their next photo through repeaters must still wait.
  ///
  /// In en, this message translates to:
  /// **'Photos through repeaters wait after your last one'**
  String get photo_zeroHopWaiting;

  /// On a received photo that can't be shown: photos are off, or the photo model isn't on the phone.
  ///
  /// In en, this message translates to:
  /// **'To see it, this phone needs the photo model: {size}.'**
  String photo_getPhotosHint(String size);

  /// No description provided for @photo_photosOffHint.
  ///
  /// In en, this message translates to:
  /// **'Photos are off on this phone.'**
  String get photo_photosOffHint;

  /// Button on a received photo that can't be shown yet: turns photos on and downloads the photo model.
  ///
  /// In en, this message translates to:
  /// **'Turn on photos'**
  String get photo_getPhotos;

  /// Button under Turn on photos, on a received photo that can't be shown: from now on, photos others send show nothing on this phone.
  ///
  /// In en, this message translates to:
  /// **'No photos'**
  String get photo_noPhotos;

  /// No description provided for @photo_noPhotosDone.
  ///
  /// In en, this message translates to:
  /// **'Photos from others are hidden. Change it in App settings, Messaging.'**
  String get photo_noPhotosDone;

  /// Switch under the Photos switch while photos are off.
  ///
  /// In en, this message translates to:
  /// **'Hide photos from others'**
  String get photo_hideOthers;

  /// No description provided for @photo_hideOthersHint.
  ///
  /// In en, this message translates to:
  /// **'Chats show nothing when someone sends a photo.'**
  String get photo_hideOthersHint;

  /// No description provided for @photo_getPhotosTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn on photos?'**
  String get photo_getPhotosTitle;

  /// No description provided for @photo_getPhotosBody.
  ///
  /// In en, this message translates to:
  /// **'MeshTrax downloads the photo model, {size}, so it can show the photos you receive. Keep MeshTrax open until it finishes; it also shows in App settings, Messaging, Photos.'**
  String photo_getPhotosBody(String size);

  /// Added to the photo model download question when downloads are set to Wi-Fi only.
  ///
  /// In en, this message translates to:
  /// **'It waits for Wi‑Fi.'**
  String get photo_getPhotosWifi;

  /// Under the sender's name above the message box while a photo comes in, packet by packet.
  ///
  /// In en, this message translates to:
  /// **'{id} · {got} of {total} packets'**
  String photo_receivingFacts(String id, int got, int total);

  /// After a photo's packet count above the message box, in red, when some of its packets are lost: a later packet came, or nothing came for 3 minutes. A no-break space keeps it on one line.
  ///
  /// In en, this message translates to:
  /// **'{lost} lost'**
  String photo_receivingLost(int lost);

  /// Button beside a photo coming in with lost packets: asks its sender, once, to send those packets again.
  ///
  /// In en, this message translates to:
  /// **'Ask for the rest'**
  String get photo_askForRest;

  /// Greyed button beside a photo or TREX coming in with packets still missing: Ask for the rest becomes possible at the end of this countdown if no more packets come. {time} counts down, minutes and seconds: 2:10.
  ///
  /// In en, this message translates to:
  /// **'Ask in {time}'**
  String photo_askIn(String time);

  /// Beside a photo coming in, after the user asked its sender for its lost packets.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Asked for 1 packet} other{Asked for {count} packets}}'**
  String photo_askedFor(int count);

  /// Beside a photo coming in, for a few seconds after a tap on Ask for the rest: the phone waits in case someone else missing the same packets asks first.
  ///
  /// In en, this message translates to:
  /// **'Asking…'**
  String get photo_asking;

  /// Beside a photo coming in: someone else already asked its sender for the packets this phone lost, so it waits for that answer instead of asking too.
  ///
  /// In en, this message translates to:
  /// **'Someone asked; waiting'**
  String get photo_othersAsked;

  /// Snack bar when the radio didn't take the request for a photo's lost packets.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t ask for the rest'**
  String get photo_askFailed;

  /// Under a photo of mine in the chat: it goes once the photo sent before it is done.
  ///
  /// In en, this message translates to:
  /// **'Waiting to send'**
  String get photo_waitingToSend;

  /// Long-press text of the amber check on a sent photo: repeaters were heard passing on only some of its packets.
  ///
  /// In en, this message translates to:
  /// **'Sent · repeaters passed on {heard} of its {total} packets'**
  String photo_passedOnSome(int heard, int total);

  /// Long-press menu of a photo of mine whose packets are still going: no more of them go.
  ///
  /// In en, this message translates to:
  /// **'Stop sending'**
  String get photo_stopSending;

  /// Under a photo of mine in the chat: the user stopped sending it.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get photo_sendStopped;

  /// No description provided for @photo_notSent.
  ///
  /// In en, this message translates to:
  /// **'Not sent: {error}'**
  String photo_notSent(String error);

  /// No description provided for @photo_errorNotConnected.
  ///
  /// In en, this message translates to:
  /// **'not connected to a radio'**
  String get photo_errorNotConnected;

  /// No description provided for @photo_errorNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'the radio didn\'t answer'**
  String get photo_errorNoAnswer;

  /// Why a photo of mine wasn't sent, after 'Not sent: ': no repeater was heard hearing this radio while the photo could still go.
  ///
  /// In en, this message translates to:
  /// **'no repeater heard this radio'**
  String get photo_errorUnheard;

  /// No description provided for @photo_errorRefused.
  ///
  /// In en, this message translates to:
  /// **'the radio refused a packet (error {code})'**
  String photo_errorRefused(int code);

  /// No description provided for @photo_confirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Send photo'**
  String get photo_confirmTitle;

  /// No description provided for @photo_openChannelTitle.
  ///
  /// In en, this message translates to:
  /// **'Photos on {channel}'**
  String photo_openChannelTitle(String channel);

  /// No description provided for @photo_openChannelNotEveryone.
  ///
  /// In en, this message translates to:
  /// **'Most people here won\'t see it: only MeshTrax shows photos.'**
  String get photo_openChannelNotEveryone;

  /// No description provided for @photo_openChannelAirtime.
  ///
  /// In en, this message translates to:
  /// **'This photo takes {airtime} on air, as much as {messages} text messages.'**
  String photo_openChannelAirtime(String airtime, int messages);

  /// No description provided for @photo_openChannelRepeaters.
  ///
  /// In en, this message translates to:
  /// **'Each repeater that passes it on sends all of it again, on a frequency everyone around you shares.'**
  String get photo_openChannelRepeaters;

  /// No description provided for @photo_openChannelBetter.
  ///
  /// In en, this message translates to:
  /// **'Better: zero hop when the people are close, or a private channel with the people who want photos. Crop tight: a simpler picture is fewer packets.'**
  String get photo_openChannelBetter;

  /// No description provided for @photo_dontShowAgain.
  ///
  /// In en, this message translates to:
  /// **'Don\'t show this again'**
  String get photo_dontShowAgain;

  /// No description provided for @photo_confirmAirtime.
  ///
  /// In en, this message translates to:
  /// **'{packets} packets, {airtime} on air: as much as {messages} text messages.'**
  String photo_confirmAirtime(int packets, String airtime, int messages);

  /// No description provided for @photo_confirmOpenChannel.
  ///
  /// In en, this message translates to:
  /// **'Anyone on {channel} using MeshTrax can see it. Other apps don\'t show photos.'**
  String photo_confirmOpenChannel(String channel);

  /// No description provided for @photo_confirmFlood.
  ///
  /// In en, this message translates to:
  /// **'Each repeater that hears it sends it again.'**
  String get photo_confirmFlood;

  /// No description provided for @photo_confirmZeroHop.
  ///
  /// In en, this message translates to:
  /// **'Zero hop: only radios in direct range get it.'**
  String get photo_confirmZeroHop;

  /// No description provided for @photo_label.
  ///
  /// In en, this message translates to:
  /// **'AI reconstructed'**
  String get photo_label;

  /// No description provided for @photo_tapToView.
  ///
  /// In en, this message translates to:
  /// **'Tap to view'**
  String get photo_tapToView;

  /// No description provided for @photo_enhance.
  ///
  /// In en, this message translates to:
  /// **'Enhance 4×'**
  String get photo_enhance;

  /// No description provided for @photo_enhancing.
  ///
  /// In en, this message translates to:
  /// **'Enhancing…'**
  String get photo_enhancing;

  /// No description provided for @photo_save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get photo_save;

  /// No description provided for @photo_saved.
  ///
  /// In en, this message translates to:
  /// **'Saved to your photos'**
  String get photo_saved;

  /// No description provided for @photo_saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the photo.'**
  String get photo_saveFailed;

  /// No description provided for @photo_details.
  ///
  /// In en, this message translates to:
  /// **'About this photo'**
  String get photo_details;

  /// No description provided for @photo_caption.
  ///
  /// In en, this message translates to:
  /// **'Rebuilt by an AI model from {bytes} bytes. Fine detail is generated, not sent: signs and text won\'t come through. Not a record of what was there.'**
  String photo_caption(int bytes);

  /// No description provided for @photo_enlargedNote.
  ///
  /// In en, this message translates to:
  /// **'Enhanced 4× on this phone: fine detail may be made up.'**
  String get photo_enlargedNote;

  /// No description provided for @photo_enlargeNoMemory.
  ///
  /// In en, this message translates to:
  /// **'Not enough free memory to enlarge it now. Close other apps, then try again.'**
  String get photo_enlargeNoMemory;

  /// No description provided for @photo_enlargeFlagged.
  ///
  /// In en, this message translates to:
  /// **'The enlarged picture didn\'t pass the safety check, so it isn\'t shown.'**
  String get photo_enlargeFlagged;

  /// No description provided for @photo_enlargeFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t enlarge the photo.'**
  String get photo_enlargeFailed;

  /// No description provided for @photo_enlargeAutomatically.
  ///
  /// In en, this message translates to:
  /// **'Enlarge photos automatically'**
  String get photo_enlargeAutomatically;

  /// No description provided for @photo_enlargeAutomaticallyHint.
  ///
  /// In en, this message translates to:
  /// **'Off: tap a photo full screen to enlarge it 4×. On: it enlarges as it opens.'**
  String get photo_enlargeAutomaticallyHint;

  /// Photo settings switch: for one hour, photos through repeaters on MeshCore frequencies skip the wait after the last one.
  ///
  /// In en, this message translates to:
  /// **'Emergency: no wait between photos'**
  String get photo_liftWaits;

  /// No description provided for @photo_liftWaitsHint.
  ///
  /// In en, this message translates to:
  /// **'For one hour, your photos go through repeaters without the wait after your last one. Then the wait is back.'**
  String get photo_liftWaitsHint;

  /// No description provided for @photo_liftWaitsLeft.
  ///
  /// In en, this message translates to:
  /// **'On: {minutes} more min, then the wait is back'**
  String photo_liftWaitsLeft(int minutes);

  /// No description provided for @photo_liftWaitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Lift the photo waits?'**
  String get photo_liftWaitsTitle;

  /// No description provided for @photo_liftWaitsBody.
  ///
  /// In en, this message translates to:
  /// **'On MeshCore frequencies, photos share the air with everyone, and the wait between them keeps it clear for messages. Lift it only in an emergency: for the next hour, your photos go through repeaters without waiting. Then the wait is back.'**
  String get photo_liftWaitsBody;

  /// No description provided for @photo_liftWaitsOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get photo_liftWaitsOn;

  /// No description provided for @photo_rebuilding.
  ///
  /// In en, this message translates to:
  /// **'Rebuilding… about 20 s'**
  String get photo_rebuilding;

  /// No description provided for @photo_hiddenFlagged.
  ///
  /// In en, this message translates to:
  /// **'Image hidden: flagged as inappropriate'**
  String get photo_hiddenFlagged;

  /// No description provided for @photo_hiddenReported.
  ///
  /// In en, this message translates to:
  /// **'Photo hidden: you reported it'**
  String get photo_hiddenReported;

  /// No description provided for @photo_noMemory.
  ///
  /// In en, this message translates to:
  /// **'Not enough memory to rebuild this photo right now. Close other apps or restart MeshTrax, then try again.'**
  String get photo_noMemory;

  /// No description provided for @photo_rebuildFailed.
  ///
  /// In en, this message translates to:
  /// **'This photo couldn\'t be rebuilt.'**
  String get photo_rebuildFailed;

  /// No description provided for @photo_report.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get photo_report;

  /// No description provided for @photo_block.
  ///
  /// In en, this message translates to:
  /// **'Block {name}'**
  String photo_block(String name);

  /// No description provided for @photo_blockedSender.
  ///
  /// In en, this message translates to:
  /// **'Blocked {name}'**
  String photo_blockedSender(String name);

  /// No description provided for @photo_reportTitle.
  ///
  /// In en, this message translates to:
  /// **'Report this photo'**
  String get photo_reportTitle;

  /// No description provided for @photo_reportBody.
  ///
  /// In en, this message translates to:
  /// **'The photo is hidden on this phone straight away, for good, and a report goes to the MeshTrax developer from the app, now or when there\'s internet. Nothing else from your phone is sent.'**
  String get photo_reportBody;

  /// No description provided for @photo_reportInclude.
  ///
  /// In en, this message translates to:
  /// **'Include the photo'**
  String get photo_reportInclude;

  /// No description provided for @photo_reportIncludeHint.
  ///
  /// In en, this message translates to:
  /// **'Its code, a few hundred bytes, from which it can be rebuilt. Not the picture itself.'**
  String get photo_reportIncludeHint;

  /// No description provided for @photo_reportReason.
  ///
  /// In en, this message translates to:
  /// **'What\'s wrong? (optional)'**
  String get photo_reportReason;

  /// No description provided for @photo_reportedSent.
  ///
  /// In en, this message translates to:
  /// **'Photo hidden, and the report is sent. Thank you.'**
  String get photo_reportedSent;

  /// No description provided for @photo_reportedQueued.
  ///
  /// In en, this message translates to:
  /// **'Photo hidden. The report will be sent when there\'s internet.'**
  String get photo_reportedQueued;

  /// No description provided for @photo_reportPending.
  ///
  /// In en, this message translates to:
  /// **'Photo report: {name}'**
  String photo_reportPending(String name);

  /// No description provided for @photo_reportPendingHint.
  ///
  /// In en, this message translates to:
  /// **'Waiting for internet to send'**
  String get photo_reportPendingHint;

  /// No description provided for @photo_reportStillWaiting.
  ///
  /// In en, this message translates to:
  /// **'Still no internet. It will be sent later.'**
  String get photo_reportStillWaiting;

  /// No description provided for @photo_autoRebuild.
  ///
  /// In en, this message translates to:
  /// **'Rebuild received photos automatically'**
  String get photo_autoRebuild;

  /// No description provided for @photo_autoRebuildHint.
  ///
  /// In en, this message translates to:
  /// **'Off: tap a photo to rebuild it. On: each photo rebuilds as it arrives, while MeshTrax is open and the phone has the memory.'**
  String get photo_autoRebuildHint;

  /// No description provided for @photo_modelTitle.
  ///
  /// In en, this message translates to:
  /// **'Photo model'**
  String get photo_modelTitle;

  /// No description provided for @photo_modelProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String photo_modelProgress(String done, String total);

  /// No description provided for @photo_modelChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking the download…'**
  String get photo_modelChecking;

  /// No description provided for @photo_modelRetrying.
  ///
  /// In en, this message translates to:
  /// **'Retrying…'**
  String get photo_modelRetrying;

  /// No description provided for @photo_modelPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get photo_modelPaused;

  /// No description provided for @photo_modelWaitingWifi.
  ///
  /// In en, this message translates to:
  /// **'Waiting: downloads wait for Wi‑Fi'**
  String get photo_modelWaitingWifi;

  /// No description provided for @photo_modelWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting…'**
  String get photo_modelWaiting;

  /// No description provided for @photo_modelInstalled.
  ///
  /// In en, this message translates to:
  /// **'On this device ({size})'**
  String photo_modelInstalled(String size);

  /// No description provided for @photo_modelFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed: {error}'**
  String photo_modelFailed(String error);

  /// No description provided for @photo_modelNoReason.
  ///
  /// In en, this message translates to:
  /// **'no reason given'**
  String get photo_modelNoReason;

  /// No description provided for @photo_modelNeeded.
  ///
  /// In en, this message translates to:
  /// **'Needed to send and rebuild photos: {size}'**
  String photo_modelNeeded(String size);

  /// No description provided for @photo_keepOpen.
  ///
  /// In en, this message translates to:
  /// **'Keep MeshTrax open until the download finishes. Progress also shows in Offline maps.'**
  String get photo_keepOpen;

  /// No description provided for @photo_licencesLink.
  ///
  /// In en, this message translates to:
  /// **'{poweredBy} · Licences'**
  String photo_licencesLink(String poweredBy);

  /// No description provided for @photo_cancelDownload.
  ///
  /// In en, this message translates to:
  /// **'Cancel download'**
  String get photo_cancelDownload;

  /// No description provided for @photo_downloadModel.
  ///
  /// In en, this message translates to:
  /// **'Download photo model'**
  String get photo_downloadModel;

  /// No description provided for @photo_tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get photo_tryAgain;

  /// No description provided for @photo_deleteModel.
  ///
  /// In en, this message translates to:
  /// **'Delete photo model'**
  String get photo_deleteModel;

  /// No description provided for @photo_downloadLicences.
  ///
  /// In en, this message translates to:
  /// **'Download the licence texts'**
  String get photo_downloadLicences;

  /// No description provided for @photo_deleteModelTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete the photo model?'**
  String get photo_deleteModelTitle;

  /// No description provided for @photo_deleteModelBody.
  ///
  /// In en, this message translates to:
  /// **'Photos can\'t be sent or rebuilt until it\'s downloaded again ({size}).'**
  String photo_deleteModelBody(String size);

  /// No description provided for @photo_keep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get photo_keep;

  /// No description provided for @photo_downloadName.
  ///
  /// In en, this message translates to:
  /// **'Photo model ({index} of {count})'**
  String photo_downloadName(int index, int count);

  /// No description provided for @photo_downloadLicenceName.
  ///
  /// In en, this message translates to:
  /// **'Photo model licence ({index} of {count})'**
  String photo_downloadLicenceName(int index, int count);

  /// No description provided for @photo_licencesTitle.
  ///
  /// In en, this message translates to:
  /// **'Photo model licences'**
  String get photo_licencesTitle;

  /// No description provided for @photo_licencesIntro.
  ///
  /// In en, this message translates to:
  /// **'The model that rebuilds photos is built on Stability AI\'s SD-Turbo, with the AEIC image codec and AdcSR\'s decoder; the safety check uses an image classifier built on SwiftFormer. These are the notice and licences that come with them.'**
  String get photo_licencesIntro;

  /// No description provided for @photo_licencesMissing.
  ///
  /// In en, this message translates to:
  /// **'The licence texts download with the photo model.'**
  String get photo_licencesMissing;

  /// No description provided for @photo_message.
  ///
  /// In en, this message translates to:
  /// **'📷 Photo {id}'**
  String photo_message(String id);

  /// No description provided for @photo_messageWithTag.
  ///
  /// In en, this message translates to:
  /// **'📷 Photo {id} · {tag}'**
  String photo_messageWithTag(String id, String tag);

  /// No description provided for @photo_incomplete.
  ///
  /// In en, this message translates to:
  /// **'📷 Photo {id} incomplete: {got} of {total} packets'**
  String photo_incomplete(String id, int got, int total);

  /// Bold title of the chat card for a photo that came incomplete, over its id and packets ("3a · 2 of 4 packets") and Ask for the rest.
  ///
  /// In en, this message translates to:
  /// **'Photo incomplete'**
  String get photo_incompleteTitle;

  /// No description provided for @photo_unreadable.
  ///
  /// In en, this message translates to:
  /// **'📷 Photo {id} couldn\'t be read'**
  String photo_unreadable(String id);

  /// No description provided for @photo_needsNewer.
  ///
  /// In en, this message translates to:
  /// **'📷 Photo {id} needs a newer MeshTrax'**
  String photo_needsNewer(String id);

  /// No description provided for @photo_unknownSender.
  ///
  /// In en, this message translates to:
  /// **'Node {id}'**
  String photo_unknownSender(String id);

  /// No description provided for @photo_chatPhoto.
  ///
  /// In en, this message translates to:
  /// **'📷 Photo'**
  String get photo_chatPhoto;

  /// No description provided for @photo_cameraDenied.
  ///
  /// In en, this message translates to:
  /// **'MeshTrax can\'t use the camera. You can allow it in the phone\'s settings.'**
  String get photo_cameraDenied;

  /// No description provided for @photo_pickFailed.
  ///
  /// In en, this message translates to:
  /// **'No photo: {error}'**
  String photo_pickFailed(String error);

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'MeshTrax'**
  String get appTitle;

  /// No description provided for @nav_chats.
  ///
  /// In en, this message translates to:
  /// **'Chats'**
  String get nav_chats;

  /// No description provided for @chats_title.
  ///
  /// In en, this message translates to:
  /// **'Chats'**
  String get chats_title;

  /// No description provided for @newChat_title.
  ///
  /// In en, this message translates to:
  /// **'Select contact'**
  String get newChat_title;

  /// No description provided for @newChat_contactCount.
  ///
  /// In en, this message translates to:
  /// **'{count} contacts'**
  String newChat_contactCount(int count);

  /// No description provided for @newChat_myContacts.
  ///
  /// In en, this message translates to:
  /// **'My Contacts'**
  String get newChat_myContacts;

  /// No description provided for @newChat_discovered.
  ///
  /// In en, this message translates to:
  /// **'Discovered'**
  String get newChat_discovered;

  /// No description provided for @repeaters_title.
  ///
  /// In en, this message translates to:
  /// **'Manage Repeaters'**
  String get repeaters_title;

  /// No description provided for @repeaters_count.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 repeater} other{{count} repeaters}}'**
  String repeaters_count(int count);

  /// No description provided for @repeaters_countOf.
  ///
  /// In en, this message translates to:
  /// **'{shown} of {count, plural, =1{1 repeater} other{{count} repeaters}}'**
  String repeaters_countOf(int shown, int count);

  /// No description provided for @repeaters_deleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete repeaters'**
  String get repeaters_deleteTitle;

  /// No description provided for @repeaters_olderThan.
  ///
  /// In en, this message translates to:
  /// **'Older than'**
  String get repeaters_olderThan;

  /// No description provided for @repeaters_anyAge.
  ///
  /// In en, this message translates to:
  /// **'Any age'**
  String get repeaters_anyAge;

  /// No description provided for @repeaters_age.
  ///
  /// In en, this message translates to:
  /// **'{hours} h ({days} days)'**
  String repeaters_age(int hours, int days);

  /// No description provided for @repeaters_favoritesKept.
  ///
  /// In en, this message translates to:
  /// **'Favorites are kept.'**
  String get repeaters_favoritesKept;

  /// No description provided for @repeaters_deleted.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Deleted 1 repeater} other{Deleted {count} repeaters}}'**
  String repeaters_deleted(int count);

  /// No description provided for @nav_contacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get nav_contacts;

  /// No description provided for @nav_channels.
  ///
  /// In en, this message translates to:
  /// **'Channels'**
  String get nav_channels;

  /// No description provided for @nav_map.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get nav_map;

  /// No description provided for @common_cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get common_cancel;

  /// No description provided for @common_syncing_device_info.
  ///
  /// In en, this message translates to:
  /// **'Reading device info...'**
  String get common_syncing_device_info;

  /// No description provided for @common_syncing_contacts.
  ///
  /// In en, this message translates to:
  /// **'Reading contacts...'**
  String get common_syncing_contacts;

  /// No description provided for @common_syncing_channels.
  ///
  /// In en, this message translates to:
  /// **'Reading channels...'**
  String get common_syncing_channels;

  /// No description provided for @common_syncing_messages.
  ///
  /// In en, this message translates to:
  /// **'Reading messages...'**
  String get common_syncing_messages;

  /// No description provided for @common_ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get common_ok;

  /// Tag after the titles of photos and TRAX mode while they are new. One short word, in capitals.
  ///
  /// In en, this message translates to:
  /// **'EXPERIMENTAL'**
  String get common_experimental;

  /// No description provided for @common_connect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get common_connect;

  /// No description provided for @common_unknownDevice.
  ///
  /// In en, this message translates to:
  /// **'Unknown Device'**
  String get common_unknownDevice;

  /// No description provided for @common_save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get common_save;

  /// No description provided for @common_delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get common_delete;

  /// No description provided for @common_deleteAll.
  ///
  /// In en, this message translates to:
  /// **'Delete All'**
  String get common_deleteAll;

  /// No description provided for @common_close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get common_close;

  /// No description provided for @common_edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get common_edit;

  /// No description provided for @common_add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get common_add;

  /// No description provided for @common_settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get common_settings;

  /// No description provided for @common_disconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get common_disconnect;

  /// No description provided for @common_connected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get common_connected;

  /// No description provided for @common_disconnected.
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get common_disconnected;

  /// No description provided for @common_connectionLost.
  ///
  /// In en, this message translates to:
  /// **'Connection lost. Reconnecting...'**
  String get common_connectionLost;

  /// No description provided for @common_reconnecting.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting...'**
  String get common_reconnecting;

  /// No description provided for @common_create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get common_create;

  /// No description provided for @common_continue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get common_continue;

  /// No description provided for @common_share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get common_share;

  /// No description provided for @common_copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get common_copy;

  /// No description provided for @common_retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get common_retry;

  /// No description provided for @common_hide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get common_hide;

  /// No description provided for @common_remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get common_remove;

  /// No description provided for @common_enable.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get common_enable;

  /// No description provided for @common_disable.
  ///
  /// In en, this message translates to:
  /// **'Disable'**
  String get common_disable;

  /// No description provided for @common_reboot.
  ///
  /// In en, this message translates to:
  /// **'Reboot'**
  String get common_reboot;

  /// No description provided for @common_loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get common_loading;

  /// No description provided for @common_notAvailable.
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get common_notAvailable;

  /// No description provided for @common_voltageValue.
  ///
  /// In en, this message translates to:
  /// **'{volts} V'**
  String common_voltageValue(String volts);

  /// No description provided for @common_percentValue.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String common_percentValue(int percent);

  /// No description provided for @scanner_title.
  ///
  /// In en, this message translates to:
  /// **'MeshTrax'**
  String get scanner_title;

  /// No description provided for @connectionChoiceUsbLabel.
  ///
  /// In en, this message translates to:
  /// **'USB'**
  String get connectionChoiceUsbLabel;

  /// No description provided for @connectionChoiceBluetoothLabel.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth'**
  String get connectionChoiceBluetoothLabel;

  /// No description provided for @connectionChoiceTcpLabel.
  ///
  /// In en, this message translates to:
  /// **'TCP'**
  String get connectionChoiceTcpLabel;

  /// No description provided for @tcpScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect over TCP'**
  String get tcpScreenTitle;

  /// No description provided for @tcpHostLabel.
  ///
  /// In en, this message translates to:
  /// **'IP Address'**
  String get tcpHostLabel;

  /// No description provided for @tcpHostHint.
  ///
  /// In en, this message translates to:
  /// **'192.168.40.10'**
  String get tcpHostHint;

  /// No description provided for @tcpPortLabel.
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get tcpPortLabel;

  /// No description provided for @tcpPortHint.
  ///
  /// In en, this message translates to:
  /// **'5000'**
  String get tcpPortHint;

  /// No description provided for @tcpStatus_notConnected.
  ///
  /// In en, this message translates to:
  /// **'Enter endpoint and connect'**
  String get tcpStatus_notConnected;

  /// No description provided for @tcpStatus_connectingTo.
  ///
  /// In en, this message translates to:
  /// **'Connecting to {endpoint}...'**
  String tcpStatus_connectingTo(String endpoint);

  /// No description provided for @tcpErrorHostRequired.
  ///
  /// In en, this message translates to:
  /// **'IP address is required.'**
  String get tcpErrorHostRequired;

  /// No description provided for @tcpErrorPortInvalid.
  ///
  /// In en, this message translates to:
  /// **'Port must be between 1 and 65535.'**
  String get tcpErrorPortInvalid;

  /// No description provided for @tcpErrorUnsupported.
  ///
  /// In en, this message translates to:
  /// **'TCP transport is not supported on this platform.'**
  String get tcpErrorUnsupported;

  /// No description provided for @tcpErrorTimedOut.
  ///
  /// In en, this message translates to:
  /// **'TCP connection timed out.'**
  String get tcpErrorTimedOut;

  /// No description provided for @tcpConnectionFailed.
  ///
  /// In en, this message translates to:
  /// **'TCP connection failed: {error}'**
  String tcpConnectionFailed(String error);

  /// No description provided for @usbScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect over USB'**
  String get usbScreenTitle;

  /// No description provided for @usbScreenSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a detected serial device and connect directly to your MeshCore node.'**
  String get usbScreenSubtitle;

  /// No description provided for @usbScreenStatus.
  ///
  /// In en, this message translates to:
  /// **'Select a USB device'**
  String get usbScreenStatus;

  /// No description provided for @usbScreenNote.
  ///
  /// In en, this message translates to:
  /// **'USB serial is active on supported Android devices and desktop platforms.'**
  String get usbScreenNote;

  /// No description provided for @usbScreenEmptyState.
  ///
  /// In en, this message translates to:
  /// **'No USB devices found. Plug one in and refresh.'**
  String get usbScreenEmptyState;

  /// No description provided for @usbErrorPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'USB permission was denied.'**
  String get usbErrorPermissionDenied;

  /// No description provided for @usbErrorDeviceMissing.
  ///
  /// In en, this message translates to:
  /// **'The selected USB device is no longer available.'**
  String get usbErrorDeviceMissing;

  /// No description provided for @usbErrorInvalidPort.
  ///
  /// In en, this message translates to:
  /// **'Select a valid USB device.'**
  String get usbErrorInvalidPort;

  /// No description provided for @usbErrorBusy.
  ///
  /// In en, this message translates to:
  /// **'Another USB connection request is already in progress.'**
  String get usbErrorBusy;

  /// No description provided for @usbErrorNotConnected.
  ///
  /// In en, this message translates to:
  /// **'No USB device is connected.'**
  String get usbErrorNotConnected;

  /// No description provided for @usbErrorOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to open the selected USB device.'**
  String get usbErrorOpenFailed;

  /// No description provided for @usbErrorConnectFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to connect to the selected USB device.'**
  String get usbErrorConnectFailed;

  /// No description provided for @usbErrorUnsupported.
  ///
  /// In en, this message translates to:
  /// **'USB serial is not supported on this platform.'**
  String get usbErrorUnsupported;

  /// No description provided for @usbErrorNativeLibraryMissing.
  ///
  /// In en, this message translates to:
  /// **'This build is missing its USB serial library, so USB devices cannot be opened. Please reinstall MeshTrax or report this build as broken.'**
  String get usbErrorNativeLibraryMissing;

  /// No description provided for @usbErrorBrowserUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This browser does not support Web Serial. Use Chrome or Edge over HTTPS (or localhost).'**
  String get usbErrorBrowserUnsupported;

  /// No description provided for @usbErrorAlreadyActive.
  ///
  /// In en, this message translates to:
  /// **'A USB connection is already active.'**
  String get usbErrorAlreadyActive;

  /// No description provided for @usbErrorNoDeviceSelected.
  ///
  /// In en, this message translates to:
  /// **'No USB device was selected.'**
  String get usbErrorNoDeviceSelected;

  /// No description provided for @usbErrorPortClosed.
  ///
  /// In en, this message translates to:
  /// **'The USB connection is not open.'**
  String get usbErrorPortClosed;

  /// No description provided for @usbErrorConnectTimedOut.
  ///
  /// In en, this message translates to:
  /// **'Connection timed out. Make sure the device has USB Companion firmware.'**
  String get usbErrorConnectTimedOut;

  /// No description provided for @usbFallbackDeviceName.
  ///
  /// In en, this message translates to:
  /// **'USB Serial Device'**
  String get usbFallbackDeviceName;

  /// No description provided for @usbStatus_notConnected.
  ///
  /// In en, this message translates to:
  /// **'Select a USB device'**
  String get usbStatus_notConnected;

  /// No description provided for @usbStatus_connecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting to USB device...'**
  String get usbStatus_connecting;

  /// No description provided for @usbStatus_searching.
  ///
  /// In en, this message translates to:
  /// **'Searching for USB devices...'**
  String get usbStatus_searching;

  /// No description provided for @usbConnectionFailed.
  ///
  /// In en, this message translates to:
  /// **'USB connection failed: {error}'**
  String usbConnectionFailed(String error);

  /// No description provided for @scanner_scanning.
  ///
  /// In en, this message translates to:
  /// **'Scanning for devices...'**
  String get scanner_scanning;

  /// No description provided for @scanner_connecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting...'**
  String get scanner_connecting;

  /// No description provided for @scanner_disconnecting.
  ///
  /// In en, this message translates to:
  /// **'Disconnecting...'**
  String get scanner_disconnecting;

  /// No description provided for @scanner_notConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get scanner_notConnected;

  /// No description provided for @scanner_connectedTo.
  ///
  /// In en, this message translates to:
  /// **'Connected to {deviceName}'**
  String scanner_connectedTo(String deviceName);

  /// No description provided for @scanner_showAllDevices.
  ///
  /// In en, this message translates to:
  /// **'Show all Bluetooth devices'**
  String get scanner_showAllDevices;

  /// No description provided for @scanner_showMeshCoreOnly.
  ///
  /// In en, this message translates to:
  /// **'Show MeshCore radios only'**
  String get scanner_showMeshCoreOnly;

  /// No description provided for @scanner_radioNotResponding.
  ///
  /// In en, this message translates to:
  /// **'The radio isn\'t responding. It may need to be paired: open Bluetooth settings, add the radio and enter its PIN, then try again.'**
  String get scanner_radioNotResponding;

  /// No description provided for @scanner_pairingFailed.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth pairing was cancelled or failed. Make sure nothing else (like your phone) is connected to the radio, then try again and enter its PIN.'**
  String get scanner_pairingFailed;

  /// No description provided for @scanner_connectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Connection failed: {error}'**
  String scanner_connectionFailed(String error);

  /// No description provided for @scanner_stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get scanner_stop;

  /// No description provided for @scanner_scan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get scanner_scan;

  /// No description provided for @scanner_scanFromImage.
  ///
  /// In en, this message translates to:
  /// **'Scan from image'**
  String get scanner_scanFromImage;

  /// No description provided for @scanner_noQrFoundInImage.
  ///
  /// In en, this message translates to:
  /// **'No valid QR code found in image'**
  String get scanner_noQrFoundInImage;

  /// No description provided for @scanner_bluetoothOff.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth is off'**
  String get scanner_bluetoothOff;

  /// No description provided for @scanner_bluetoothOffMessage.
  ///
  /// In en, this message translates to:
  /// **'Please turn on Bluetooth to scan for devices'**
  String get scanner_bluetoothOffMessage;

  /// No description provided for @scanner_chromeRequired.
  ///
  /// In en, this message translates to:
  /// **'Chrome Browser Required'**
  String get scanner_chromeRequired;

  /// No description provided for @scanner_chromeRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'This web application requires Google Chrome or a Chromium-based browser for Bluetooth support.'**
  String get scanner_chromeRequiredMessage;

  /// No description provided for @scanner_enableBluetooth.
  ///
  /// In en, this message translates to:
  /// **'Enable Bluetooth'**
  String get scanner_enableBluetooth;

  /// No description provided for @device_quickSwitch.
  ///
  /// In en, this message translates to:
  /// **'Quick switch'**
  String get device_quickSwitch;

  /// No description provided for @device_meshcore.
  ///
  /// In en, this message translates to:
  /// **'MeshCore'**
  String get device_meshcore;

  /// No description provided for @healthCheck_title.
  ///
  /// In en, this message translates to:
  /// **'Health check'**
  String get healthCheck_title;

  /// No description provided for @healthCheck_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Check your app and radio settings'**
  String get healthCheck_subtitle;

  /// No description provided for @healthCheck_running.
  ///
  /// In en, this message translates to:
  /// **'Checking your settings…'**
  String get healthCheck_running;

  /// No description provided for @healthCheck_waitingForSync.
  ///
  /// In en, this message translates to:
  /// **'The radio is still syncing. The check will start when it finishes.'**
  String get healthCheck_waitingForSync;

  /// No description provided for @healthCheck_noRadio.
  ///
  /// In en, this message translates to:
  /// **'No radio is connected, so the radio\'s settings were not checked.'**
  String get healthCheck_noRadio;

  /// No description provided for @healthCheck_partial.
  ///
  /// In en, this message translates to:
  /// **'Some radio settings could not be read, so these results may be out of date. Check again in a moment.'**
  String get healthCheck_partial;

  /// No description provided for @healthCheck_allClear.
  ///
  /// In en, this message translates to:
  /// **'Everything looks good.'**
  String get healthCheck_allClear;

  /// No description provided for @healthCheck_problems.
  ///
  /// In en, this message translates to:
  /// **'Problems'**
  String get healthCheck_problems;

  /// No description provided for @healthCheck_suggestions.
  ///
  /// In en, this message translates to:
  /// **'Suggestions'**
  String get healthCheck_suggestions;

  /// No description provided for @healthCheck_tips.
  ///
  /// In en, this message translates to:
  /// **'Tips'**
  String get healthCheck_tips;

  /// No description provided for @healthCheck_passed.
  ///
  /// In en, this message translates to:
  /// **'Checks passed: {count}'**
  String healthCheck_passed(int count);

  /// No description provided for @healthCheck_runAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get healthCheck_runAgain;

  /// No description provided for @healthCheck_fix.
  ///
  /// In en, this message translates to:
  /// **'Fix'**
  String get healthCheck_fix;

  /// No description provided for @healthCheck_fixFailed.
  ///
  /// In en, this message translates to:
  /// **'That change did not go through. Check the radio connection and try again.'**
  String get healthCheck_fixFailed;

  /// No description provided for @healthCheck_openFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open that settings page. Change it in your device\'s settings.'**
  String get healthCheck_openFailed;

  /// No description provided for @healthCheck_hide.
  ///
  /// In en, this message translates to:
  /// **'Don\'t show again'**
  String get healthCheck_hide;

  /// No description provided for @healthCheck_showHidden.
  ///
  /// In en, this message translates to:
  /// **'Show hidden findings: {count}'**
  String healthCheck_showHidden(int count);

  /// No description provided for @healthCheck_fixAll.
  ///
  /// In en, this message translates to:
  /// **'Fix all ({count})'**
  String healthCheck_fixAll(int count);

  /// No description provided for @healthCheck_fixAllConfirm.
  ///
  /// In en, this message translates to:
  /// **'Make these changes?'**
  String get healthCheck_fixAllConfirm;

  /// No description provided for @healthCheck_promptTitle.
  ///
  /// In en, this message translates to:
  /// **'Run a health check?'**
  String get healthCheck_promptTitle;

  /// No description provided for @healthCheck_promptBody.
  ///
  /// In en, this message translates to:
  /// **'See what could work better in your app and radio settings, including ways to get fewer notifications.'**
  String get healthCheck_promptBody;

  /// No description provided for @healthCheck_promptBodyDesktop.
  ///
  /// In en, this message translates to:
  /// **'See what could work better in your app and radio settings.'**
  String get healthCheck_promptBodyDesktop;

  /// No description provided for @healthCheck_promptRun.
  ///
  /// In en, this message translates to:
  /// **'Run check'**
  String get healthCheck_promptRun;

  /// No description provided for @healthCheck_promptLater.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get healthCheck_promptLater;

  /// No description provided for @settings_title.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings_title;

  /// No description provided for @trax_title.
  ///
  /// In en, this message translates to:
  /// **'TRAX'**
  String get trax_title;

  /// No description provided for @trax_isOn.
  ///
  /// In en, this message translates to:
  /// **'TRAX mode is on'**
  String get trax_isOn;

  /// No description provided for @trax_isOff.
  ///
  /// In en, this message translates to:
  /// **'TRAX mode is off'**
  String get trax_isOff;

  /// No description provided for @trax_intro.
  ///
  /// In en, this message translates to:
  /// **'Moves your radio to the group\'s frequency. The regular mesh can\'t hear you until you leave.'**
  String get trax_intro;

  /// No description provided for @trax_now.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get trax_now;

  /// No description provided for @trax_inTrax.
  ///
  /// In en, this message translates to:
  /// **'In TRAX mode'**
  String get trax_inTrax;

  /// No description provided for @trax_repeatOn.
  ///
  /// In en, this message translates to:
  /// **'Off-Grid Repeat on'**
  String get trax_repeatOn;

  /// No description provided for @trax_savedNote.
  ///
  /// In en, this message translates to:
  /// **'Leave puts your settings back.'**
  String get trax_savedNote;

  /// No description provided for @trax_until.
  ///
  /// In en, this message translates to:
  /// **'Until {time}'**
  String trax_until(String time);

  /// No description provided for @trax_noEnd.
  ///
  /// In en, this message translates to:
  /// **'Set the trip\'s end in TRAX settings.'**
  String get trax_noEnd;

  /// No description provided for @trax_tellsNot.
  ///
  /// In en, this message translates to:
  /// **'Doesn\'t tell the group.'**
  String get trax_tellsNot;

  /// No description provided for @trax_noChannel.
  ///
  /// In en, this message translates to:
  /// **'Pick a trip channel in TRAX settings, or turn off Tell the group.'**
  String get trax_noChannel;

  /// No description provided for @trax_trailhead.
  ///
  /// In en, this message translates to:
  /// **'Switch at the trailhead, once the radio has a GPS fix.'**
  String get trax_trailhead;

  /// No description provided for @trax_settings.
  ///
  /// In en, this message translates to:
  /// **'TRAX settings'**
  String get trax_settings;

  /// No description provided for @trax_switch.
  ///
  /// In en, this message translates to:
  /// **'Switch to TRAX'**
  String get trax_switch;

  /// No description provided for @trax_heard.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nobody heard on TRAX yet} other{{count} heard on TRAX: {names}}}'**
  String trax_heard(int count, String names);

  /// No description provided for @trax_checkAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get trax_checkAgain;

  /// No description provided for @trax_noSaved.
  ///
  /// In en, this message translates to:
  /// **'No saved settings on this phone: Leave asks which preset to return to.'**
  String get trax_noSaved;

  /// No description provided for @trax_leave.
  ///
  /// In en, this message translates to:
  /// **'Leave TRAX'**
  String get trax_leave;

  /// No description provided for @trax_unsupported.
  ///
  /// In en, this message translates to:
  /// **'This radio\'s firmware can\'t relay for others. Update it to use TRAX mode.'**
  String get trax_unsupported;

  /// No description provided for @trax_stepTelling.
  ///
  /// In en, this message translates to:
  /// **'Telling the group…'**
  String get trax_stepTelling;

  /// No description provided for @trax_stepSwitching.
  ///
  /// In en, this message translates to:
  /// **'Switching…'**
  String get trax_stepSwitching;

  /// No description provided for @trax_stepChecking.
  ///
  /// In en, this message translates to:
  /// **'Sending the group check…'**
  String get trax_stepChecking;

  /// No description provided for @trax_stepLeaving.
  ///
  /// In en, this message translates to:
  /// **'Leaving…'**
  String get trax_stepLeaving;

  /// No description provided for @trax_errorBusy.
  ///
  /// In en, this message translates to:
  /// **'The radio is still busy. Try again in a moment.'**
  String get trax_errorBusy;

  /// No description provided for @trax_errorRefused.
  ///
  /// In en, this message translates to:
  /// **'The radio didn\'t take the settings. Nothing changed.'**
  String get trax_errorRefused;

  /// No description provided for @trax_errorNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'This radio can\'t relay on {mhz} MHz.'**
  String trax_errorNotAllowed(String mhz);

  /// No description provided for @trax_unconfirmed.
  ///
  /// In en, this message translates to:
  /// **'TRAX message not confirmed. Tell the group another way.'**
  String get trax_unconfirmed;

  /// No description provided for @trax_preset.
  ///
  /// In en, this message translates to:
  /// **'Preset'**
  String get trax_preset;

  /// No description provided for @trax_presetMesh.
  ///
  /// In en, this message translates to:
  /// **'The mesh\'s own'**
  String get trax_presetMesh;

  /// No description provided for @trax_presetLongRange.
  ///
  /// In en, this message translates to:
  /// **'Long range'**
  String get trax_presetLongRange;

  /// No description provided for @trax_presetLongRangeHint.
  ///
  /// In en, this message translates to:
  /// **'Reaches a bit further; messages take ~3× as long.'**
  String get trax_presetLongRangeHint;

  /// No description provided for @trax_tripChannel.
  ///
  /// In en, this message translates to:
  /// **'Trip channel'**
  String get trax_tripChannel;

  /// No description provided for @trax_tripChannelHint.
  ///
  /// In en, this message translates to:
  /// **'Private channels only'**
  String get trax_tripChannelHint;

  /// No description provided for @trax_none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get trax_none;

  /// No description provided for @trax_tripEnds.
  ///
  /// In en, this message translates to:
  /// **'Trip ends'**
  String get trax_tripEnds;

  /// No description provided for @trax_notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get trax_notSet;

  /// No description provided for @trax_tellGroup.
  ///
  /// In en, this message translates to:
  /// **'Tell the group'**
  String get trax_tellGroup;

  /// No description provided for @trax_tellGroupHint.
  ///
  /// In en, this message translates to:
  /// **'Posts on the trip channel; others follow with one tap.'**
  String get trax_tellGroupHint;

  /// No description provided for @trax_keepTrack.
  ///
  /// In en, this message translates to:
  /// **'Keep my track'**
  String get trax_keepTrack;

  /// No description provided for @trax_keepTrackHint.
  ///
  /// In en, this message translates to:
  /// **'How far back your line goes, for you and the trip. Older parts are deleted on every phone.'**
  String get trax_keepTrackHint;

  /// No description provided for @trax_keepTrackHours.
  ///
  /// In en, this message translates to:
  /// **'{hours} hours'**
  String trax_keepTrackHours(int hours);

  /// No description provided for @trax_keepTrackWeek.
  ///
  /// In en, this message translates to:
  /// **'1 week'**
  String get trax_keepTrackWeek;

  /// TRAX settings: the icon the other trip members see for you on their maps.
  ///
  /// In en, this message translates to:
  /// **'Your icon'**
  String get trax_icon;

  /// No description provided for @trax_iconHint.
  ///
  /// In en, this message translates to:
  /// **'How the trip sees you on the map.'**
  String get trax_iconHint;

  /// No description provided for @trax_iconHike.
  ///
  /// In en, this message translates to:
  /// **'Hike'**
  String get trax_iconHike;

  /// No description provided for @trax_iconVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get trax_iconVehicle;

  /// No description provided for @trax_iconBoat.
  ///
  /// In en, this message translates to:
  /// **'Boat'**
  String get trax_iconBoat;

  /// No description provided for @trax_iconMotorcycle.
  ///
  /// In en, this message translates to:
  /// **'Motorcycle'**
  String get trax_iconMotorcycle;

  /// No description provided for @trax_iconBicycle.
  ///
  /// In en, this message translates to:
  /// **'Bicycle'**
  String get trax_iconBicycle;

  /// No description provided for @trax_iconAircraft.
  ///
  /// In en, this message translates to:
  /// **'Aircraft'**
  String get trax_iconAircraft;

  /// The TRAX icon for a radio left at camp.
  ///
  /// In en, this message translates to:
  /// **'Camp'**
  String get trax_iconCamp;

  /// No description provided for @trax_followBody.
  ///
  /// In en, this message translates to:
  /// **'{name} switched to TRAX mode until {time}. Switch too?'**
  String trax_followBody(String name, String time);

  /// No description provided for @trax_followDetail.
  ///
  /// In en, this message translates to:
  /// **'Moves your radio to {settings}. The regular mesh can\'t hear you until you leave.'**
  String trax_followDetail(String settings);

  /// No description provided for @trax_switchToo.
  ///
  /// In en, this message translates to:
  /// **'Switch too'**
  String get trax_switchToo;

  /// No description provided for @trax_notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get trax_notNow;

  /// No description provided for @trax_leaveBody.
  ///
  /// In en, this message translates to:
  /// **'{name} is leaving TRAX mode. Leave too?'**
  String trax_leaveBody(String name);

  /// No description provided for @trax_leaveToo.
  ///
  /// In en, this message translates to:
  /// **'Leave too'**
  String get trax_leaveToo;

  /// No description provided for @trax_stillOn.
  ///
  /// In en, this message translates to:
  /// **'Still in TRAX mode. Leave?'**
  String get trax_stillOn;

  /// No description provided for @trax_pickPreset.
  ///
  /// In en, this message translates to:
  /// **'Return to which preset?'**
  String get trax_pickPreset;

  /// No description provided for @trax_pickPresetHint.
  ///
  /// In en, this message translates to:
  /// **'This phone has no saved settings for this radio: another phone switched it.'**
  String get trax_pickPresetHint;

  /// No description provided for @trax_cardOn.
  ///
  /// In en, this message translates to:
  /// **'{name} switched to TRAX mode'**
  String trax_cardOn(String name);

  /// No description provided for @trax_cardOff.
  ///
  /// In en, this message translates to:
  /// **'{name} is leaving TRAX mode'**
  String trax_cardOff(String name);

  /// No description provided for @trax_cardYouOn.
  ///
  /// In en, this message translates to:
  /// **'You switched to TRAX mode'**
  String get trax_cardYouOn;

  /// No description provided for @trax_cardYouOff.
  ///
  /// In en, this message translates to:
  /// **'You left TRAX mode'**
  String get trax_cardYouOff;

  /// No description provided for @trax_youreOn.
  ///
  /// In en, this message translates to:
  /// **'You\'re on TRAX'**
  String get trax_youreOn;

  /// No description provided for @trax_ended.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get trax_ended;

  /// No description provided for @trax_notificationText.
  ///
  /// In en, this message translates to:
  /// **'The regular mesh can\'t hear you. Open MeshTrax to leave.'**
  String get trax_notificationText;

  /// No description provided for @trax_endedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your trip has ended'**
  String get trax_endedTitle;

  /// No description provided for @trax_endedText.
  ///
  /// In en, this message translates to:
  /// **'Still in TRAX mode: the regular mesh can\'t hear you.'**
  String get trax_endedText;

  /// No description provided for @trip_members.
  ///
  /// In en, this message translates to:
  /// **'Trip members'**
  String get trip_members;

  /// No description provided for @trip_pickChannel.
  ///
  /// In en, this message translates to:
  /// **'Pick a trip channel: everyone who posts there is a member.'**
  String get trip_pickChannel;

  /// No description provided for @trip_noPosts.
  ///
  /// In en, this message translates to:
  /// **'Nobody has posted on the trip channel yet.'**
  String get trip_noPosts;

  /// No description provided for @trip_notContact.
  ///
  /// In en, this message translates to:
  /// **'Not a contact on this radio'**
  String get trip_notContact;

  /// No description provided for @trip_canAsk.
  ///
  /// In en, this message translates to:
  /// **'Can ask your radio'**
  String get trip_canAsk;

  /// No description provided for @trip_addMember.
  ///
  /// In en, this message translates to:
  /// **'Add a member'**
  String get trip_addMember;

  /// No description provided for @trip_askMyRadio.
  ///
  /// In en, this message translates to:
  /// **'Members can ask my radio'**
  String get trip_askMyRadio;

  /// No description provided for @trip_askMyRadioHint.
  ///
  /// In en, this message translates to:
  /// **'Where it is, and its battery. Turns GPS on. Ends when you leave TRAX after the trip.'**
  String get trip_askMyRadioHint;

  /// No description provided for @trip_shareOff.
  ///
  /// In en, this message translates to:
  /// **'{setting} is off: members can\'t ask.'**
  String trip_shareOff(String setting);

  /// No description provided for @trip_advertsHint.
  ///
  /// In en, this message translates to:
  /// **'In TRAX mode. Anyone in range can read it.'**
  String get trip_advertsHint;

  /// No description provided for @trip_sosTitle.
  ///
  /// In en, this message translates to:
  /// **'Let an SOS ring through Do Not Disturb?'**
  String get trip_sosTitle;

  /// No description provided for @trip_onTrax.
  ///
  /// In en, this message translates to:
  /// **'{on} of {total} on TRAX'**
  String trip_onTrax(int on, int total);

  /// No description provided for @trip_notHeardYet.
  ///
  /// In en, this message translates to:
  /// **'{name}: not heard yet'**
  String trip_notHeardYet(String name);

  /// No description provided for @trip_asking.
  ///
  /// In en, this message translates to:
  /// **'{name}: asking their radio…'**
  String trip_asking(String name);

  /// No description provided for @trip_noAnswer.
  ///
  /// In en, this message translates to:
  /// **'{name}: no answer'**
  String trip_noAnswer(String name);

  /// No description provided for @trax_sendingEvery.
  ///
  /// In en, this message translates to:
  /// **'Your location goes to the trip every {minutes} min.'**
  String trax_sendingEvery(String minutes);

  /// No description provided for @trax_meshIsOn.
  ///
  /// In en, this message translates to:
  /// **'TRAX on the mesh'**
  String get trax_meshIsOn;

  /// No description provided for @trip_heardCount.
  ///
  /// In en, this message translates to:
  /// **'{on} of {total} heard'**
  String trip_heardCount(int on, int total);

  /// No description provided for @trax_modeOffGrid.
  ///
  /// In en, this message translates to:
  /// **'Off-grid'**
  String get trax_modeOffGrid;

  /// No description provided for @trax_modeOnMesh.
  ///
  /// In en, this message translates to:
  /// **'On the mesh'**
  String get trax_modeOnMesh;

  /// No description provided for @trax_meshNote.
  ///
  /// In en, this message translates to:
  /// **'Your location goes only when someone asks.'**
  String get trax_meshNote;

  /// No description provided for @trax_sendNow.
  ///
  /// In en, this message translates to:
  /// **'Send my location now'**
  String get trax_sendNow;

  /// No description provided for @trax_sentAt.
  ///
  /// In en, this message translates to:
  /// **'Sent {time}'**
  String trax_sentAt(String time);

  /// No description provided for @trax_notSent.
  ///
  /// In en, this message translates to:
  /// **'Not sent. Try again.'**
  String get trax_notSent;

  /// No description provided for @trax_goOffGrid.
  ///
  /// In en, this message translates to:
  /// **'Go off-grid'**
  String get trax_goOffGrid;

  /// No description provided for @trax_followBodyMesh.
  ///
  /// In en, this message translates to:
  /// **'{name} switched to TRAX on the mesh until {time}. Switch too?'**
  String trax_followBodyMesh(String name, String time);

  /// No description provided for @trax_followDetailMesh.
  ///
  /// In en, this message translates to:
  /// **'Your radio stays on the mesh. Your location goes only when someone asks.'**
  String get trax_followDetailMesh;

  /// No description provided for @trax_meshNotificationText.
  ///
  /// In en, this message translates to:
  /// **'Your location goes only when asked.'**
  String get trax_meshNotificationText;

  /// No description provided for @trax_noChannelData.
  ///
  /// In en, this message translates to:
  /// **'This radio\'s firmware can\'t send your location to the trip. Update it.'**
  String get trax_noChannelData;

  /// No description provided for @trax_locationsNoChannel.
  ///
  /// In en, this message translates to:
  /// **'Pick a trip channel in TRAX settings to share locations.'**
  String get trax_locationsNoChannel;

  /// No description provided for @trax_memberNoLocation.
  ///
  /// In en, this message translates to:
  /// **'{name}: no location yet'**
  String trax_memberNoLocation(String name);

  /// Their MeshTrax sends a newer TRAX than this app reads, so their location can't be shown.
  ///
  /// In en, this message translates to:
  /// **'Update MeshTrax to see {name}'**
  String trax_updateToSee(String name);

  /// As trax_updateToSee, from someone this phone has no name for.
  ///
  /// In en, this message translates to:
  /// **'Update MeshTrax to see someone on this trip'**
  String get trax_updateToSeeSomeone;

  /// No description provided for @trax_mayBeOld.
  ///
  /// In en, this message translates to:
  /// **'may be old'**
  String get trax_mayBeOld;

  /// Asks a trip member's phone, on the trip channel, for the pieces of their track this phone lacks.
  ///
  /// In en, this message translates to:
  /// **'Ask for track'**
  String get trax_askTrack;

  /// No description provided for @trax_trackAsked.
  ///
  /// In en, this message translates to:
  /// **'Track asked {time}'**
  String trax_trackAsked(String time);

  /// No description provided for @trax_group.
  ///
  /// In en, this message translates to:
  /// **'TRAX group'**
  String get trax_group;

  /// No description provided for @trax_tripChannelLocation.
  ///
  /// In en, this message translates to:
  /// **'In TRAX mode your location goes to this channel.'**
  String get trax_tripChannelLocation;

  /// No description provided for @map_lastHeard.
  ///
  /// In en, this message translates to:
  /// **'Last heard'**
  String get map_lastHeard;

  /// No description provided for @map_fromYou.
  ///
  /// In en, this message translates to:
  /// **'From you'**
  String get map_fromYou;

  /// No description provided for @map_heading.
  ///
  /// In en, this message translates to:
  /// **'Heading'**
  String get map_heading;

  /// No description provided for @map_speed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get map_speed;

  /// No description provided for @map_notMoving.
  ///
  /// In en, this message translates to:
  /// **'Not moving'**
  String get map_notMoving;

  /// No description provided for @map_notMovingSince.
  ///
  /// In en, this message translates to:
  /// **'since {time} ({minutes} min)'**
  String map_notMovingSince(String time, int minutes);

  /// No description provided for @map_stoppedFor.
  ///
  /// In en, this message translates to:
  /// **'Stopped {minutes} min'**
  String map_stoppedFor(int minutes);

  /// No description provided for @map_elevation.
  ///
  /// In en, this message translates to:
  /// **'Elevation'**
  String get map_elevation;

  /// No description provided for @map_radioBattery.
  ///
  /// In en, this message translates to:
  /// **'Radio battery'**
  String get map_radioBattery;

  /// No description provided for @settings_deviceInfo.
  ///
  /// In en, this message translates to:
  /// **'Device Info'**
  String get settings_deviceInfo;

  /// No description provided for @settings_appSettings.
  ///
  /// In en, this message translates to:
  /// **'App Settings'**
  String get settings_appSettings;

  /// No description provided for @settings_appSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications, messaging, and map preferences'**
  String get settings_appSettingsSubtitle;

  /// No description provided for @settings_nodeSettings.
  ///
  /// In en, this message translates to:
  /// **'Node Settings'**
  String get settings_nodeSettings;

  /// No description provided for @settings_nodeName.
  ///
  /// In en, this message translates to:
  /// **'Node Name'**
  String get settings_nodeName;

  /// No description provided for @settings_nodeNameNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get settings_nodeNameNotSet;

  /// No description provided for @settings_nodeNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter node name'**
  String get settings_nodeNameHint;

  /// No description provided for @settings_nodeNameUpdated.
  ///
  /// In en, this message translates to:
  /// **'Name updated'**
  String get settings_nodeNameUpdated;

  /// No description provided for @blePin_title.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth PIN'**
  String get blePin_title;

  /// No description provided for @blePin_default.
  ///
  /// In en, this message translates to:
  /// **'Radio\'s default'**
  String get blePin_default;

  /// No description provided for @blePin_defaultSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Random on its screen, or 123456 if it has none'**
  String get blePin_defaultSubtitle;

  /// No description provided for @blePin_fixed.
  ///
  /// In en, this message translates to:
  /// **'Fixed PIN'**
  String get blePin_fixed;

  /// No description provided for @blePin_hint.
  ///
  /// In en, this message translates to:
  /// **'6 digits'**
  String get blePin_hint;

  /// No description provided for @blePin_noLeadingZero.
  ///
  /// In en, this message translates to:
  /// **'Can\'t start with 0'**
  String get blePin_noLeadingZero;

  /// No description provided for @blePin_rebootNote.
  ///
  /// In en, this message translates to:
  /// **'The radio uses it after a reboot.'**
  String get blePin_rebootNote;

  /// No description provided for @blePin_saved.
  ///
  /// In en, this message translates to:
  /// **'PIN saved. The radio uses it after a reboot.'**
  String get blePin_saved;

  /// No description provided for @blePin_failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the PIN'**
  String get blePin_failed;

  /// No description provided for @bleName_title.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth name'**
  String get bleName_title;

  /// No description provided for @bleName_label.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get bleName_label;

  /// No description provided for @bleName_help.
  ///
  /// In en, this message translates to:
  /// **'The name this radio shows when you look for it over Bluetooth. Leave it empty for the radio\'s own name. The radio uses it after a reboot. A radio with a name of its own shows in the scan only with the filter button on.'**
  String get bleName_help;

  /// No description provided for @bleName_badChars.
  ///
  /// In en, this message translates to:
  /// **'A name can\'t have [ ] \\ : , ? or * in it'**
  String get bleName_badChars;

  /// No description provided for @bleName_tooLong.
  ///
  /// In en, this message translates to:
  /// **'That name is too long'**
  String get bleName_tooLong;

  /// No description provided for @bleName_saved.
  ///
  /// In en, this message translates to:
  /// **'Name saved. The radio uses it after a reboot.'**
  String get bleName_saved;

  /// No description provided for @bleName_failed.
  ///
  /// In en, this message translates to:
  /// **'The radio didn\'t take the name'**
  String get bleName_failed;

  /// No description provided for @buzzer_title.
  ///
  /// In en, this message translates to:
  /// **'Buzzer'**
  String get buzzer_title;

  /// Under the Buzzer switch (firmware 1.19). The radio beeps for a direct or channel message only while no app is connected; there is no beep for a delivered message.
  ///
  /// In en, this message translates to:
  /// **'The radio beeps for a message while no app is connected to it'**
  String get buzzer_subtitle;

  /// No description provided for @buzzer_failed.
  ///
  /// In en, this message translates to:
  /// **'The radio didn\'t change its buzzer'**
  String get buzzer_failed;

  /// No description provided for @settings_radioSettings.
  ///
  /// In en, this message translates to:
  /// **'Radio Settings'**
  String get settings_radioSettings;

  /// No description provided for @settings_radioSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Frequency, power, spreading factor'**
  String get settings_radioSettingsSubtitle;

  /// No description provided for @settings_traxSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Off-grid preset, trip channel, trip end'**
  String get settings_traxSettingsSubtitle;

  /// No description provided for @settings_radioSettingsUpdated.
  ///
  /// In en, this message translates to:
  /// **'Radio settings updated'**
  String get settings_radioSettingsUpdated;

  /// No description provided for @settings_location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get settings_location;

  /// No description provided for @settings_locationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'GPS coordinates'**
  String get settings_locationSubtitle;

  /// No description provided for @settings_locationUpdated.
  ///
  /// In en, this message translates to:
  /// **'Location and GPS settings updated'**
  String get settings_locationUpdated;

  /// No description provided for @settings_locationBothRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter both latitude and longitude.'**
  String get settings_locationBothRequired;

  /// No description provided for @settings_locationInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid latitude or longitude.'**
  String get settings_locationInvalid;

  /// No description provided for @settings_locationGPSEnable.
  ///
  /// In en, this message translates to:
  /// **'GPS Enable'**
  String get settings_locationGPSEnable;

  /// No description provided for @settings_locationGPSEnableSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enables GPS to automatically update location.'**
  String get settings_locationGPSEnableSubtitle;

  /// No description provided for @settings_latitude.
  ///
  /// In en, this message translates to:
  /// **'Latitude'**
  String get settings_latitude;

  /// No description provided for @settings_longitude.
  ///
  /// In en, this message translates to:
  /// **'Longitude'**
  String get settings_longitude;

  /// No description provided for @settings_contactSettings.
  ///
  /// In en, this message translates to:
  /// **'Contact Settings'**
  String get settings_contactSettings;

  /// No description provided for @settings_contactSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Settings for how contacts are added.'**
  String get settings_contactSettingsSubtitle;

  /// No description provided for @settings_privacyMode.
  ///
  /// In en, this message translates to:
  /// **'Privacy Mode'**
  String get settings_privacyMode;

  /// No description provided for @settings_privacyModeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Hide name/location in advertisements'**
  String get settings_privacyModeSubtitle;

  /// No description provided for @settings_privacyModeToggle.
  ///
  /// In en, this message translates to:
  /// **'Toggle privacy mode to hide your name and location in advertisements.'**
  String get settings_privacyModeToggle;

  /// No description provided for @settings_privacyModeEnabled.
  ///
  /// In en, this message translates to:
  /// **'Privacy mode enabled'**
  String get settings_privacyModeEnabled;

  /// No description provided for @settings_privacyModeDisabled.
  ///
  /// In en, this message translates to:
  /// **'Privacy mode disabled'**
  String get settings_privacyModeDisabled;

  /// No description provided for @settings_privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Settings'**
  String get settings_privacy;

  /// No description provided for @settings_privacySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Control what information is shared.'**
  String get settings_privacySubtitle;

  /// No description provided for @settings_privacySettingsDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose what information your device shares with others.'**
  String get settings_privacySettingsDescription;

  /// No description provided for @settings_denyAll.
  ///
  /// In en, this message translates to:
  /// **'Deny all'**
  String get settings_denyAll;

  /// No description provided for @settings_allowByContact.
  ///
  /// In en, this message translates to:
  /// **'Allow by contact flags'**
  String get settings_allowByContact;

  /// No description provided for @settings_allowAll.
  ///
  /// In en, this message translates to:
  /// **'Allow all'**
  String get settings_allowAll;

  /// No description provided for @settings_telemetryBaseMode.
  ///
  /// In en, this message translates to:
  /// **'Telemetry Base Mode'**
  String get settings_telemetryBaseMode;

  /// No description provided for @settings_telemetryLocationMode.
  ///
  /// In en, this message translates to:
  /// **'Telemetry Location Mode'**
  String get settings_telemetryLocationMode;

  /// No description provided for @settings_telemetryEnvironmentMode.
  ///
  /// In en, this message translates to:
  /// **'Telemetry Environment Mode'**
  String get settings_telemetryEnvironmentMode;

  /// No description provided for @settings_advertLocation.
  ///
  /// In en, this message translates to:
  /// **'Advert Location'**
  String get settings_advertLocation;

  /// No description provided for @settings_advertLocationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Include location in advert.'**
  String get settings_advertLocationSubtitle;

  /// No description provided for @settings_telemetryModeUpdated.
  ///
  /// In en, this message translates to:
  /// **'Telemetry mode updated'**
  String get settings_telemetryModeUpdated;

  /// No description provided for @settings_actions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get settings_actions;

  /// No description provided for @settings_sendAdvertisement.
  ///
  /// In en, this message translates to:
  /// **'Send Advertisement'**
  String get settings_sendAdvertisement;

  /// No description provided for @settings_sendAdvertisementSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Broadcast presence now'**
  String get settings_sendAdvertisementSubtitle;

  /// No description provided for @settings_advertisementSent.
  ///
  /// In en, this message translates to:
  /// **'Advertisement sent'**
  String get settings_advertisementSent;

  /// No description provided for @settings_syncTime.
  ///
  /// In en, this message translates to:
  /// **'Sync Time'**
  String get settings_syncTime;

  /// No description provided for @settings_syncTimeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Set device clock to phone time'**
  String get settings_syncTimeSubtitle;

  /// No description provided for @settings_timeSynchronized.
  ///
  /// In en, this message translates to:
  /// **'Time synchronized'**
  String get settings_timeSynchronized;

  /// No description provided for @settings_refreshContacts.
  ///
  /// In en, this message translates to:
  /// **'Refresh Contacts'**
  String get settings_refreshContacts;

  /// No description provided for @settings_refreshContactsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Reload contact list from device'**
  String get settings_refreshContactsSubtitle;

  /// No description provided for @settings_rebootDevice.
  ///
  /// In en, this message translates to:
  /// **'Reboot Device'**
  String get settings_rebootDevice;

  /// No description provided for @settings_rebootDeviceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Restart the MeshCore device'**
  String get settings_rebootDeviceSubtitle;

  /// No description provided for @settings_rebootDeviceConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to reboot the device? You will be disconnected.'**
  String get settings_rebootDeviceConfirm;

  /// No description provided for @settings_debug.
  ///
  /// In en, this message translates to:
  /// **'Debug'**
  String get settings_debug;

  /// No description provided for @settings_bleDebugLog.
  ///
  /// In en, this message translates to:
  /// **'BLE Debug Log'**
  String get settings_bleDebugLog;

  /// No description provided for @settings_bleDebugLogSubtitle.
  ///
  /// In en, this message translates to:
  /// **'BLE commands, responses, and raw data'**
  String get settings_bleDebugLogSubtitle;

  /// No description provided for @settings_appDebugLog.
  ///
  /// In en, this message translates to:
  /// **'App Debug Log'**
  String get settings_appDebugLog;

  /// No description provided for @settings_appDebugLogSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Application debug messages'**
  String get settings_appDebugLogSubtitle;

  /// No description provided for @settings_exportDatabase.
  ///
  /// In en, this message translates to:
  /// **'Export message database'**
  String get settings_exportDatabase;

  /// No description provided for @settings_exportDatabaseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A copy of all chats and contacts, for debugging. Keep it private.'**
  String get settings_exportDatabaseSubtitle;

  /// No description provided for @settings_exportDatabaseSaved.
  ///
  /// In en, this message translates to:
  /// **'Database saved to: {path}'**
  String settings_exportDatabaseSaved(String path);

  /// No description provided for @settings_exportDatabaseFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed: {error}'**
  String settings_exportDatabaseFailed(String error);

  /// No description provided for @settings_about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settings_about;

  /// A warning pill on every screen of a developer's build that has the remote bench (a test port) built in. Never shown in a normal build.
  ///
  /// In en, this message translates to:
  /// **'Remote bench'**
  String get remoteBench_pill;

  /// No description provided for @settings_aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'MeshTrax v{version}'**
  String settings_aboutVersion(String version);

  /// No description provided for @settings_aboutLegalese.
  ///
  /// In en, this message translates to:
  /// **'© 2026 MeshTrax Contributors'**
  String get settings_aboutLegalese;

  /// No description provided for @settings_aboutDescription.
  ///
  /// In en, this message translates to:
  /// **'An open-source Flutter client for MeshCore LoRa mesh networking devices, based on meshcore-open.'**
  String get settings_aboutDescription;

  /// No description provided for @settings_reportBug.
  ///
  /// In en, this message translates to:
  /// **'Report a bug'**
  String get settings_reportBug;

  /// No description provided for @settings_reportBugSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Opens a bug report on GitHub'**
  String get settings_reportBugSubtitle;

  /// No description provided for @settings_infoName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get settings_infoName;

  /// No description provided for @settings_infoId.
  ///
  /// In en, this message translates to:
  /// **'ID'**
  String get settings_infoId;

  /// No description provided for @settings_infoStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get settings_infoStatus;

  /// No description provided for @settings_infoBattery.
  ///
  /// In en, this message translates to:
  /// **'Battery'**
  String get settings_infoBattery;

  /// No description provided for @settings_infoPublicKey.
  ///
  /// In en, this message translates to:
  /// **'Public Key'**
  String get settings_infoPublicKey;

  /// No description provided for @settings_infoContactsCount.
  ///
  /// In en, this message translates to:
  /// **'Contacts Count'**
  String get settings_infoContactsCount;

  /// No description provided for @settings_infoChannelCount.
  ///
  /// In en, this message translates to:
  /// **'Channel Count'**
  String get settings_infoChannelCount;

  /// No description provided for @settings_presets.
  ///
  /// In en, this message translates to:
  /// **'Presets'**
  String get settings_presets;

  /// No description provided for @settings_presetSaveAs.
  ///
  /// In en, this message translates to:
  /// **'Save as preset'**
  String get settings_presetSaveAs;

  /// No description provided for @settings_presetName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get settings_presetName;

  /// No description provided for @settings_presetNameTaken.
  ///
  /// In en, this message translates to:
  /// **'A preset has that name'**
  String get settings_presetNameTaken;

  /// No description provided for @settings_presetDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete preset'**
  String get settings_presetDelete;

  /// No description provided for @settings_frequency.
  ///
  /// In en, this message translates to:
  /// **'Frequency (MHz)'**
  String get settings_frequency;

  /// No description provided for @settings_frequencyHelper.
  ///
  /// In en, this message translates to:
  /// **'300.0 - 2500.0'**
  String get settings_frequencyHelper;

  /// No description provided for @settings_frequencyInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid frequency (300-2500 MHz)'**
  String get settings_frequencyInvalid;

  /// No description provided for @settings_bandwidth.
  ///
  /// In en, this message translates to:
  /// **'Bandwidth'**
  String get settings_bandwidth;

  /// No description provided for @settings_spreadingFactor.
  ///
  /// In en, this message translates to:
  /// **'Spreading Factor'**
  String get settings_spreadingFactor;

  /// No description provided for @settings_codingRate.
  ///
  /// In en, this message translates to:
  /// **'Coding Rate'**
  String get settings_codingRate;

  /// No description provided for @settings_txPower.
  ///
  /// In en, this message translates to:
  /// **'TX Power (dBm)'**
  String get settings_txPower;

  /// No description provided for @settings_txPowerInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid TX power'**
  String get settings_txPowerInvalid;

  /// No description provided for @settings_clientRepeat.
  ///
  /// In en, this message translates to:
  /// **'Off-Grid Repeat'**
  String get settings_clientRepeat;

  /// No description provided for @settings_clientRepeatSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Allow this device to repeat mesh packets for others'**
  String get settings_clientRepeatSubtitle;

  /// No description provided for @settings_clientRepeatFreqWarning.
  ///
  /// In en, this message translates to:
  /// **'Off-grid repeat requires 433, 869, or 918 MHz frequency'**
  String get settings_clientRepeatFreqWarning;

  /// No description provided for @settings_error.
  ///
  /// In en, this message translates to:
  /// **'Error: {message}'**
  String settings_error(String message);

  /// No description provided for @appSettings_title.
  ///
  /// In en, this message translates to:
  /// **'App Settings'**
  String get appSettings_title;

  /// No description provided for @appSettings_appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appSettings_appearance;

  /// No description provided for @appSettings_theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get appSettings_theme;

  /// No description provided for @appSettings_themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get appSettings_themeSystem;

  /// No description provided for @appSettings_themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get appSettings_themeLight;

  /// No description provided for @appSettings_themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get appSettings_themeDark;

  /// No description provided for @appSettings_language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get appSettings_language;

  /// No description provided for @appSettings_languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get appSettings_languageSystem;

  /// No description provided for @appSettings_languageEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get appSettings_languageEn;

  /// No description provided for @appSettings_languageFr.
  ///
  /// In en, this message translates to:
  /// **'Français'**
  String get appSettings_languageFr;

  /// No description provided for @appSettings_languageEs.
  ///
  /// In en, this message translates to:
  /// **'Español'**
  String get appSettings_languageEs;

  /// No description provided for @appSettings_languageDe.
  ///
  /// In en, this message translates to:
  /// **'Deutsch'**
  String get appSettings_languageDe;

  /// No description provided for @appSettings_languagePl.
  ///
  /// In en, this message translates to:
  /// **'Polski'**
  String get appSettings_languagePl;

  /// No description provided for @appSettings_languageSl.
  ///
  /// In en, this message translates to:
  /// **'Slovenščina'**
  String get appSettings_languageSl;

  /// No description provided for @appSettings_languagePt.
  ///
  /// In en, this message translates to:
  /// **'Português'**
  String get appSettings_languagePt;

  /// No description provided for @appSettings_languageIt.
  ///
  /// In en, this message translates to:
  /// **'Italiano'**
  String get appSettings_languageIt;

  /// No description provided for @appSettings_languageZh.
  ///
  /// In en, this message translates to:
  /// **'中文'**
  String get appSettings_languageZh;

  /// No description provided for @appSettings_languageSv.
  ///
  /// In en, this message translates to:
  /// **'Svenska'**
  String get appSettings_languageSv;

  /// No description provided for @appSettings_languageNl.
  ///
  /// In en, this message translates to:
  /// **'Nederlands'**
  String get appSettings_languageNl;

  /// No description provided for @appSettings_languageSk.
  ///
  /// In en, this message translates to:
  /// **'Slovenčina'**
  String get appSettings_languageSk;

  /// No description provided for @appSettings_languageBg.
  ///
  /// In en, this message translates to:
  /// **'Български'**
  String get appSettings_languageBg;

  /// No description provided for @appSettings_languageRu.
  ///
  /// In en, this message translates to:
  /// **'Русский'**
  String get appSettings_languageRu;

  /// No description provided for @appSettings_languageUk.
  ///
  /// In en, this message translates to:
  /// **'Українська'**
  String get appSettings_languageUk;

  /// No description provided for @appSettings_enableMessageTracing.
  ///
  /// In en, this message translates to:
  /// **'Enable Message Tracing'**
  String get appSettings_enableMessageTracing;

  /// No description provided for @appSettings_enableMessageTracingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show detailed routing and timing metadata for messages'**
  String get appSettings_enableMessageTracingSubtitle;

  /// No description provided for @appSettings_senderNameColors.
  ///
  /// In en, this message translates to:
  /// **'Colorful sender names'**
  String get appSettings_senderNameColors;

  /// No description provided for @appSettings_senderNameColorsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Give each channel sender their own name color. Off uses the theme color for everyone.'**
  String get appSettings_senderNameColorsSubtitle;

  /// No description provided for @appSettings_mutedCount.
  ///
  /// In en, this message translates to:
  /// **'Unread count on muted chats'**
  String get appSettings_mutedCount;

  /// No description provided for @colorName_red.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get colorName_red;

  /// No description provided for @colorName_grey.
  ///
  /// In en, this message translates to:
  /// **'Grey'**
  String get colorName_grey;

  /// No description provided for @colorName_blue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get colorName_blue;

  /// No description provided for @colorName_teal.
  ///
  /// In en, this message translates to:
  /// **'Teal'**
  String get colorName_teal;

  /// No description provided for @colorName_green.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get colorName_green;

  /// No description provided for @colorName_amber.
  ///
  /// In en, this message translates to:
  /// **'Amber'**
  String get colorName_amber;

  /// No description provided for @colorName_orange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get colorName_orange;

  /// No description provided for @colorName_pink.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get colorName_pink;

  /// No description provided for @colorName_purple.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get colorName_purple;

  /// No description provided for @colorName_indigo.
  ///
  /// In en, this message translates to:
  /// **'Indigo'**
  String get colorName_indigo;

  /// No description provided for @colorName_brown.
  ///
  /// In en, this message translates to:
  /// **'Brown'**
  String get colorName_brown;

  /// No description provided for @appSettings_showTextFormatting.
  ///
  /// In en, this message translates to:
  /// **'Show text formatting'**
  String get appSettings_showTextFormatting;

  /// No description provided for @appSettings_showTextFormattingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Markdown in messages: **bold**, *italic*, ||spoilers||, headers, lists and links. Other MeshCore apps show the raw characters.'**
  String get appSettings_showTextFormattingSubtitle;

  /// No description provided for @appSettings_notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get appSettings_notifications;

  /// No description provided for @appSettings_enableNotifications.
  ///
  /// In en, this message translates to:
  /// **'Enable Notifications'**
  String get appSettings_enableNotifications;

  /// No description provided for @appSettings_enableNotificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Receive notifications for messages and adverts'**
  String get appSettings_enableNotificationsSubtitle;

  /// No description provided for @appSettings_notificationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Notification permission denied'**
  String get appSettings_notificationPermissionDenied;

  /// No description provided for @appSettings_notificationsEnabled.
  ///
  /// In en, this message translates to:
  /// **'Notifications enabled'**
  String get appSettings_notificationsEnabled;

  /// No description provided for @appSettings_notificationsDisabled.
  ///
  /// In en, this message translates to:
  /// **'Notifications disabled'**
  String get appSettings_notificationsDisabled;

  /// No description provided for @appSettings_messageNotifications.
  ///
  /// In en, this message translates to:
  /// **'Message Notifications'**
  String get appSettings_messageNotifications;

  /// No description provided for @appSettings_messageNotificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show notification when receiving new messages'**
  String get appSettings_messageNotificationsSubtitle;

  /// No description provided for @appSettings_channelMessageNotifications.
  ///
  /// In en, this message translates to:
  /// **'Channel Message Notifications'**
  String get appSettings_channelMessageNotifications;

  /// No description provided for @appSettings_channelMessageNotificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show notification when receiving channel messages'**
  String get appSettings_channelMessageNotificationsSubtitle;

  /// No description provided for @appSettings_advertisementNotifications.
  ///
  /// In en, this message translates to:
  /// **'Advertisement Notifications'**
  String get appSettings_advertisementNotifications;

  /// No description provided for @appSettings_advertisementNotificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show notification when new nodes are discovered'**
  String get appSettings_advertisementNotificationsSubtitle;

  /// No description provided for @appSettings_messaging.
  ///
  /// In en, this message translates to:
  /// **'Messaging'**
  String get appSettings_messaging;

  /// No description provided for @appSettings_maxDirectMessageTries.
  ///
  /// In en, this message translates to:
  /// **'Max Direct Message Tries'**
  String get appSettings_maxDirectMessageTries;

  /// No description provided for @appSettings_maxDirectMessageTriesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Send attempts before a direct message or room post is marked failed. Known routes get the first tries; the rest flood.'**
  String get appSettings_maxDirectMessageTriesSubtitle;

  /// No description provided for @appSettings_messageWaitLimit.
  ///
  /// In en, this message translates to:
  /// **'Wait for a repeater'**
  String get appSettings_messageWaitLimit;

  /// No description provided for @appSettings_messageWaitLimitSubtitle.
  ///
  /// In en, this message translates to:
  /// **'How long a direct message waits for a repeater that hears your radio before it fails.'**
  String get appSettings_messageWaitLimitSubtitle;

  /// No description provided for @appSettings_waitMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String appSettings_waitMinutes(int count);

  /// No description provided for @appSettings_waitHours.
  ///
  /// In en, this message translates to:
  /// **'{count} h'**
  String appSettings_waitHours(int count);

  /// No description provided for @appSettings_maxChannelMessageRetries.
  ///
  /// In en, this message translates to:
  /// **'Max Channel Message Retries'**
  String get appSettings_maxChannelMessageRetries;

  /// No description provided for @appSettings_maxChannelMessageRetriesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'It will retry this many times until it hears at least one repeat'**
  String get appSettings_maxChannelMessageRetriesSubtitle;

  /// No description provided for @appSettings_heardCheck.
  ///
  /// In en, this message translates to:
  /// **'Check sends with observers'**
  String get appSettings_heardCheck;

  /// No description provided for @appSettings_heardCheckSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Before sending a channel message again, ask an observer server whether it was heard'**
  String get appSettings_heardCheckSubtitle;

  /// No description provided for @appSettings_heardServer.
  ///
  /// In en, this message translates to:
  /// **'Observer server'**
  String get appSettings_heardServer;

  /// No description provided for @appSettings_heardServerNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get appSettings_heardServerNotSet;

  /// No description provided for @appSettings_heardServerAbout.
  ///
  /// In en, this message translates to:
  /// **'Observers are radios that report what they hear to a server. MeshTrax sends that server a fingerprint of each channel message you send, never its text. The server sees your internet address and when you sent.'**
  String get appSettings_heardServerAbout;

  /// No description provided for @appSettings_heardServerOther.
  ///
  /// In en, this message translates to:
  /// **'Other address'**
  String get appSettings_heardServerOther;

  /// No description provided for @appSettings_heardServerAddress.
  ///
  /// In en, this message translates to:
  /// **'Server address'**
  String get appSettings_heardServerAddress;

  /// No description provided for @appSettings_heardServerChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking the server…'**
  String get appSettings_heardServerChecking;

  /// No description provided for @appSettings_heardServerNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'No answer from this address'**
  String get appSettings_heardServerNoAnswer;

  /// No description provided for @appSettings_heardServerSaveAnyway.
  ///
  /// In en, this message translates to:
  /// **'Save anyway'**
  String get appSettings_heardServerSaveAnyway;

  /// No description provided for @appSettings_heardServerAnswered.
  ///
  /// In en, this message translates to:
  /// **'The server answered'**
  String get appSettings_heardServerAnswered;

  /// Title of a popup shown once after an update, when Check sends with observers is on and the app moved the user's observer server to its new address.
  ///
  /// In en, this message translates to:
  /// **'Observer server changed'**
  String get appSettings_heardServerMovedTitle;

  /// Text of the popup shown once after an update: the observer server the user had picked moved to a new address, and the app switched to it.
  ///
  /// In en, this message translates to:
  /// **'Northern California\'s observer server has moved to {server}. MeshTrax now checks your sends there. Nothing else changes.'**
  String appSettings_heardServerMoved(String server);

  /// No description provided for @chat_heardBy.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Heard by 1 observer} other{Heard by {count} observers}}'**
  String chat_heardBy(int count);

  /// No description provided for @chat_heardDirect.
  ///
  /// In en, this message translates to:
  /// **'direct'**
  String get chat_heardDirect;

  /// No description provided for @chat_heardVia.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{via 1 repeater} other{via {count} repeaters}}'**
  String chat_heardVia(int count);

  /// No description provided for @appSettings_battery.
  ///
  /// In en, this message translates to:
  /// **'Battery'**
  String get appSettings_battery;

  /// No description provided for @appSettings_batteryChemistry.
  ///
  /// In en, this message translates to:
  /// **'Battery Chemistry'**
  String get appSettings_batteryChemistry;

  /// No description provided for @appSettings_batteryChemistryPerDevice.
  ///
  /// In en, this message translates to:
  /// **'Set per device ({deviceName})'**
  String appSettings_batteryChemistryPerDevice(String deviceName);

  /// No description provided for @appSettings_batteryChemistryConnectFirst.
  ///
  /// In en, this message translates to:
  /// **'Connect to a device to choose'**
  String get appSettings_batteryChemistryConnectFirst;

  /// No description provided for @appSettings_batteryNmc.
  ///
  /// In en, this message translates to:
  /// **'18650 NMC (3.0-4.2V)'**
  String get appSettings_batteryNmc;

  /// No description provided for @appSettings_batteryLifepo4.
  ///
  /// In en, this message translates to:
  /// **'LiFePO4 (2.6-3.65V)'**
  String get appSettings_batteryLifepo4;

  /// No description provided for @appSettings_batteryLipo.
  ///
  /// In en, this message translates to:
  /// **'LiPo (3.0-4.2V)'**
  String get appSettings_batteryLipo;

  /// No description provided for @appSettings_mapDisplay.
  ///
  /// In en, this message translates to:
  /// **'Map Display'**
  String get appSettings_mapDisplay;

  /// No description provided for @appSettings_showRepeaters.
  ///
  /// In en, this message translates to:
  /// **'Show Repeaters'**
  String get appSettings_showRepeaters;

  /// No description provided for @appSettings_showRepeatersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Display repeater nodes on the map'**
  String get appSettings_showRepeatersSubtitle;

  /// No description provided for @appSettings_showChatNodes.
  ///
  /// In en, this message translates to:
  /// **'Show Chat Nodes'**
  String get appSettings_showChatNodes;

  /// No description provided for @appSettings_showChatNodesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Display chat nodes on the map'**
  String get appSettings_showChatNodesSubtitle;

  /// No description provided for @appSettings_showOtherNodes.
  ///
  /// In en, this message translates to:
  /// **'Show Other Nodes'**
  String get appSettings_showOtherNodes;

  /// No description provided for @appSettings_showOtherNodesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Display other node types on the map'**
  String get appSettings_showOtherNodesSubtitle;

  /// No description provided for @appSettings_timeFilter.
  ///
  /// In en, this message translates to:
  /// **'Time Filter'**
  String get appSettings_timeFilter;

  /// No description provided for @appSettings_timeFilterShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all nodes'**
  String get appSettings_timeFilterShowAll;

  /// No description provided for @appSettings_timeFilterShowLast.
  ///
  /// In en, this message translates to:
  /// **'Show nodes from last {hours} hours'**
  String appSettings_timeFilterShowLast(int hours);

  /// No description provided for @appSettings_mapTimeFilter.
  ///
  /// In en, this message translates to:
  /// **'Map Time Filter'**
  String get appSettings_mapTimeFilter;

  /// No description provided for @appSettings_showNodesDiscoveredWithin.
  ///
  /// In en, this message translates to:
  /// **'Show nodes discovered within:'**
  String get appSettings_showNodesDiscoveredWithin;

  /// No description provided for @appSettings_allTime.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get appSettings_allTime;

  /// No description provided for @appSettings_lastHour.
  ///
  /// In en, this message translates to:
  /// **'Last hour'**
  String get appSettings_lastHour;

  /// No description provided for @appSettings_last6Hours.
  ///
  /// In en, this message translates to:
  /// **'Last 6 hours'**
  String get appSettings_last6Hours;

  /// No description provided for @appSettings_last24Hours.
  ///
  /// In en, this message translates to:
  /// **'Last 24 hours'**
  String get appSettings_last24Hours;

  /// No description provided for @appSettings_lastWeek.
  ///
  /// In en, this message translates to:
  /// **'Last week'**
  String get appSettings_lastWeek;

  /// No description provided for @appSettings_unitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get appSettings_unitsTitle;

  /// No description provided for @appSettings_unitsMetric.
  ///
  /// In en, this message translates to:
  /// **'Metric (m / km)'**
  String get appSettings_unitsMetric;

  /// No description provided for @appSettings_unitsImperial.
  ///
  /// In en, this message translates to:
  /// **'Imperial (ft / mi)'**
  String get appSettings_unitsImperial;

  /// No description provided for @appSettings_debugCard.
  ///
  /// In en, this message translates to:
  /// **'Debug'**
  String get appSettings_debugCard;

  /// No description provided for @appSettings_appDebugLogging.
  ///
  /// In en, this message translates to:
  /// **'App Debug Logging'**
  String get appSettings_appDebugLogging;

  /// No description provided for @appSettings_appDebugLoggingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Log app debug messages for troubleshooting'**
  String get appSettings_appDebugLoggingSubtitle;

  /// No description provided for @appSettings_appDebugLoggingEnabled.
  ///
  /// In en, this message translates to:
  /// **'App debug logging enabled'**
  String get appSettings_appDebugLoggingEnabled;

  /// No description provided for @appSettings_appDebugLoggingDisabled.
  ///
  /// In en, this message translates to:
  /// **'App debug logging disabled'**
  String get appSettings_appDebugLoggingDisabled;

  /// No description provided for @appSettings_incrementalContactSync.
  ///
  /// In en, this message translates to:
  /// **'Incremental contact sync'**
  String get appSettings_incrementalContactSync;

  /// No description provided for @appSettings_incrementalContactSyncSubtitle.
  ///
  /// In en, this message translates to:
  /// **'On reconnect, ask the radio only for contacts that changed since last time'**
  String get appSettings_incrementalContactSyncSubtitle;

  /// No description provided for @contacts_title.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get contacts_title;

  /// No description provided for @contacts_noContacts.
  ///
  /// In en, this message translates to:
  /// **'No contacts yet'**
  String get contacts_noContacts;

  /// No description provided for @contacts_shareMyQrCode.
  ///
  /// In en, this message translates to:
  /// **'Share My QR Code'**
  String get contacts_shareMyQrCode;

  /// No description provided for @contacts_shareQrCodeDesc.
  ///
  /// In en, this message translates to:
  /// **'Let others scan to add you as a contact'**
  String get contacts_shareQrCodeDesc;

  /// No description provided for @contacts_contactsWillAppear.
  ///
  /// In en, this message translates to:
  /// **'Contacts will appear when devices advertise'**
  String get contacts_contactsWillAppear;

  /// No description provided for @contacts_unread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get contacts_unread;

  /// No description provided for @contacts_searchContactsNoNumber.
  ///
  /// In en, this message translates to:
  /// **'Search Contacts...'**
  String get contacts_searchContactsNoNumber;

  /// No description provided for @contacts_searchContacts.
  ///
  /// In en, this message translates to:
  /// **'Search {number}{str} Contacts...'**
  String contacts_searchContacts(int number, String str);

  /// No description provided for @contacts_searchFavorites.
  ///
  /// In en, this message translates to:
  /// **'Search {number}{str} Favorites...'**
  String contacts_searchFavorites(int number, String str);

  /// No description provided for @contacts_searchUsers.
  ///
  /// In en, this message translates to:
  /// **'Search {number}{str} Users...'**
  String contacts_searchUsers(int number, String str);

  /// No description provided for @contacts_searchRepeaters.
  ///
  /// In en, this message translates to:
  /// **'Search {number}{str} Repeaters...'**
  String contacts_searchRepeaters(int number, String str);

  /// No description provided for @contacts_searchRoomServers.
  ///
  /// In en, this message translates to:
  /// **'Search {number}{str} Room servers...'**
  String contacts_searchRoomServers(int number, String str);

  /// No description provided for @contacts_noUnreadContacts.
  ///
  /// In en, this message translates to:
  /// **'No unread contacts'**
  String get contacts_noUnreadContacts;

  /// No description provided for @contacts_noContactsFound.
  ///
  /// In en, this message translates to:
  /// **'No contacts or groups found'**
  String get contacts_noContactsFound;

  /// No description provided for @contacts_deleteContact.
  ///
  /// In en, this message translates to:
  /// **'Delete Contact'**
  String get contacts_deleteContact;

  /// No description provided for @contacts_deleteContactConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete {contactName}?'**
  String contacts_deleteContactConfirm(String contactName);

  /// No description provided for @contacts_contactDeleted.
  ///
  /// In en, this message translates to:
  /// **'Contact {contactName} deleted.'**
  String contacts_contactDeleted(String contactName);

  /// No description provided for @contacts_contactDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete {contactName}.'**
  String contacts_contactDeleteFailed(String contactName);

  /// No description provided for @contacts_noMatchingContacts.
  ///
  /// In en, this message translates to:
  /// **'No contacts match the filter.'**
  String get contacts_noMatchingContacts;

  /// No description provided for @contacts_removeConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove {contactName} from contacts?'**
  String contacts_removeConfirm(String contactName);

  /// No description provided for @contacts_manageRepeater.
  ///
  /// In en, this message translates to:
  /// **'Manage Repeater'**
  String get contacts_manageRepeater;

  /// No description provided for @contacts_manageRoom.
  ///
  /// In en, this message translates to:
  /// **'Manage Room Server'**
  String get contacts_manageRoom;

  /// No description provided for @contacts_roomLogin.
  ///
  /// In en, this message translates to:
  /// **'Room Server Login'**
  String get contacts_roomLogin;

  /// No description provided for @contacts_openChat.
  ///
  /// In en, this message translates to:
  /// **'Open Chat'**
  String get contacts_openChat;

  /// No description provided for @contacts_editGroup.
  ///
  /// In en, this message translates to:
  /// **'Edit Group'**
  String get contacts_editGroup;

  /// No description provided for @contacts_deleteGroup.
  ///
  /// In en, this message translates to:
  /// **'Delete Group'**
  String get contacts_deleteGroup;

  /// No description provided for @contacts_deleteGroupConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{groupName}\"?'**
  String contacts_deleteGroupConfirm(String groupName);

  /// No description provided for @contacts_newGroup.
  ///
  /// In en, this message translates to:
  /// **'New Group'**
  String get contacts_newGroup;

  /// No description provided for @contacts_groupName.
  ///
  /// In en, this message translates to:
  /// **'Group name'**
  String get contacts_groupName;

  /// No description provided for @contacts_groupNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Group name is required'**
  String get contacts_groupNameRequired;

  /// No description provided for @contacts_groupNameReserved.
  ///
  /// In en, this message translates to:
  /// **'This group name is reserved'**
  String get contacts_groupNameReserved;

  /// No description provided for @contacts_groupAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'Group \"{name}\" already exists'**
  String contacts_groupAlreadyExists(String name);

  /// No description provided for @contacts_filterContacts.
  ///
  /// In en, this message translates to:
  /// **'Filter contacts...'**
  String get contacts_filterContacts;

  /// No description provided for @contacts_noContactsMatchFilter.
  ///
  /// In en, this message translates to:
  /// **'No contacts match your filter'**
  String get contacts_noContactsMatchFilter;

  /// No description provided for @contacts_noMembers.
  ///
  /// In en, this message translates to:
  /// **'No members'**
  String get contacts_noMembers;

  /// No description provided for @contacts_lastSeenNow.
  ///
  /// In en, this message translates to:
  /// **'recently'**
  String get contacts_lastSeenNow;

  /// No description provided for @contacts_lastSeenMinsAgo.
  ///
  /// In en, this message translates to:
  /// **'~ {minutes} min.'**
  String contacts_lastSeenMinsAgo(int minutes);

  /// No description provided for @contacts_lastSeenHourAgo.
  ///
  /// In en, this message translates to:
  /// **'~ 1 hour'**
  String get contacts_lastSeenHourAgo;

  /// No description provided for @contacts_lastSeenHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'~ {hours} hours'**
  String contacts_lastSeenHoursAgo(int hours);

  /// No description provided for @contacts_lastSeenDayAgo.
  ///
  /// In en, this message translates to:
  /// **'~ 1 day'**
  String get contacts_lastSeenDayAgo;

  /// No description provided for @contacts_lastSeenDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'~ {days} days'**
  String contacts_lastSeenDaysAgo(int days);

  /// No description provided for @contact_info.
  ///
  /// In en, this message translates to:
  /// **'Contact Info'**
  String get contact_info;

  /// No description provided for @contact_settings.
  ///
  /// In en, this message translates to:
  /// **'Contact Settings'**
  String get contact_settings;

  /// No description provided for @contact_telemetry.
  ///
  /// In en, this message translates to:
  /// **'Telemetry'**
  String get contact_telemetry;

  /// No description provided for @radioAsk_title.
  ///
  /// In en, this message translates to:
  /// **'Ask {name}\'s radio'**
  String radioAsk_title(String name);

  /// No description provided for @radioAsk_menuSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Works with their phone off'**
  String get radioAsk_menuSubtitle;

  /// No description provided for @radioAsk_waiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for another ask'**
  String get radioAsk_waiting;

  /// No description provided for @radioAsk_asking.
  ///
  /// In en, this message translates to:
  /// **'Asking… {attempt}/{count}'**
  String radioAsk_asking(int attempt, int count);

  /// No description provided for @radioAsk_checkingAgain.
  ///
  /// In en, this message translates to:
  /// **'Checking again… {attempt}/{count}'**
  String radioAsk_checkingAgain(int attempt, int count);

  /// No description provided for @radioAsk_checkAgainAt.
  ///
  /// In en, this message translates to:
  /// **'Checking again at {time}'**
  String radioAsk_checkAgainAt(String time);

  /// No description provided for @radioAsk_where.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s radio · {time}'**
  String radioAsk_where(String name, String time);

  /// No description provided for @radioAsk_volts.
  ///
  /// In en, this message translates to:
  /// **'{volts} V'**
  String radioAsk_volts(String volts);

  /// No description provided for @radioAsk_noPosition.
  ///
  /// In en, this message translates to:
  /// **'No GPS location'**
  String get radioAsk_noPosition;

  /// No description provided for @radioAsk_noFix.
  ///
  /// In en, this message translates to:
  /// **'May be old: no GPS fix'**
  String get radioAsk_noFix;

  /// No description provided for @radioAsk_unchanged.
  ///
  /// In en, this message translates to:
  /// **'May be old: no change in 1 min'**
  String get radioAsk_unchanged;

  /// No description provided for @radioAsk_notChecked.
  ///
  /// In en, this message translates to:
  /// **'Second ask failed'**
  String get radioAsk_notChecked;

  /// No description provided for @radioAsk_noAnswer.
  ///
  /// In en, this message translates to:
  /// **'No answer'**
  String get radioAsk_noAnswer;

  /// No description provided for @radioAsk_showOnMap.
  ///
  /// In en, this message translates to:
  /// **'Show on map'**
  String get radioAsk_showOnMap;

  /// No description provided for @radioAsk_askAgain.
  ///
  /// In en, this message translates to:
  /// **'Ask again'**
  String get radioAsk_askAgain;

  /// No description provided for @radioAsk_trackAsked.
  ///
  /// In en, this message translates to:
  /// **'Also asked their phone for their track; it shows on the map.'**
  String get radioAsk_trackAsked;

  /// No description provided for @radioAsk_mapLabel.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s radio · {time}'**
  String radioAsk_mapLabel(String name, String time);

  /// No description provided for @contact_nickname.
  ///
  /// In en, this message translates to:
  /// **'Nickname'**
  String get contact_nickname;

  /// No description provided for @contact_fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get contact_fullName;

  /// No description provided for @contact_note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get contact_note;

  /// No description provided for @contact_nameAndNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Kept on this device and in radio backups. Never sent.'**
  String get contact_nameAndNoteHint;

  /// No description provided for @contact_lastSeen.
  ///
  /// In en, this message translates to:
  /// **'Last seen'**
  String get contact_lastSeen;

  /// No description provided for @contact_clearChat.
  ///
  /// In en, this message translates to:
  /// **'Clear Chat'**
  String get contact_clearChat;

  /// No description provided for @contact_teleBase.
  ///
  /// In en, this message translates to:
  /// **'Telemetry Base'**
  String get contact_teleBase;

  /// No description provided for @contact_teleBaseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Allow sharing battery level and basic telemetry'**
  String get contact_teleBaseSubtitle;

  /// No description provided for @contact_teleLoc.
  ///
  /// In en, this message translates to:
  /// **'Telemetry Location'**
  String get contact_teleLoc;

  /// No description provided for @contact_teleLocSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Allow sharing location data'**
  String get contact_teleLocSubtitle;

  /// No description provided for @contact_teleEnv.
  ///
  /// In en, this message translates to:
  /// **'Telemetry Environment'**
  String get contact_teleEnv;

  /// No description provided for @contact_teleEnvSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Allow sharing environment sensor data'**
  String get contact_teleEnvSubtitle;

  /// No description provided for @contacts_publicKey.
  ///
  /// In en, this message translates to:
  /// **'Public Key'**
  String get contacts_publicKey;

  /// No description provided for @channels_title.
  ///
  /// In en, this message translates to:
  /// **'Channels'**
  String get channels_title;

  /// No description provided for @channels_noChannelsConfigured.
  ///
  /// In en, this message translates to:
  /// **'No channels configured'**
  String get channels_noChannelsConfigured;

  /// No description provided for @channels_addPublicChannel.
  ///
  /// In en, this message translates to:
  /// **'Add Public Channel'**
  String get channels_addPublicChannel;

  /// No description provided for @channels_searchChannels.
  ///
  /// In en, this message translates to:
  /// **'Search channels...'**
  String get channels_searchChannels;

  /// No description provided for @channels_noChannelsFound.
  ///
  /// In en, this message translates to:
  /// **'No channels found'**
  String get channels_noChannelsFound;

  /// No description provided for @channels_channelIndex.
  ///
  /// In en, this message translates to:
  /// **'Channel {index}'**
  String channels_channelIndex(int index);

  /// No description provided for @channels_hashtagChannel.
  ///
  /// In en, this message translates to:
  /// **'Hashtag channel'**
  String get channels_hashtagChannel;

  /// No description provided for @channels_public.
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get channels_public;

  /// No description provided for @channels_private.
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get channels_private;

  /// No description provided for @channels_publicChannel.
  ///
  /// In en, this message translates to:
  /// **'Public channel'**
  String get channels_publicChannel;

  /// No description provided for @channels_privateChannel.
  ///
  /// In en, this message translates to:
  /// **'Private channel'**
  String get channels_privateChannel;

  /// No description provided for @channels_editChannel.
  ///
  /// In en, this message translates to:
  /// **'Edit channel'**
  String get channels_editChannel;

  /// No description provided for @channels_shareChannel.
  ///
  /// In en, this message translates to:
  /// **'Share Channel'**
  String get channels_shareChannel;

  /// No description provided for @channels_shareChannelInstructions.
  ///
  /// In en, this message translates to:
  /// **'Scan QR code to add channel.'**
  String get channels_shareChannelInstructions;

  /// No description provided for @channels_secretKey.
  ///
  /// In en, this message translates to:
  /// **'Secret Key'**
  String get channels_secretKey;

  /// No description provided for @channels_meshcoreUri.
  ///
  /// In en, this message translates to:
  /// **'MeshCore URI'**
  String get channels_meshcoreUri;

  /// No description provided for @channels_shareChannelWarning.
  ///
  /// In en, this message translates to:
  /// **'Warning: Anyone who scans this QR code will have access to this channel.'**
  String get channels_shareChannelWarning;

  /// No description provided for @channels_muteChannel.
  ///
  /// In en, this message translates to:
  /// **'Mute channel'**
  String get channels_muteChannel;

  /// No description provided for @channels_unmuteChannel.
  ///
  /// In en, this message translates to:
  /// **'Unmute channel'**
  String get channels_unmuteChannel;

  /// No description provided for @channels_deleteChannel.
  ///
  /// In en, this message translates to:
  /// **'Delete channel'**
  String get channels_deleteChannel;

  /// No description provided for @channels_deleteChannelConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\" and all its messages? This cannot be undone.'**
  String channels_deleteChannelConfirm(String name);

  /// No description provided for @channels_channelDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete channel \"{name}\"'**
  String channels_channelDeleteFailed(String name);

  /// No description provided for @channels_channelDeleted.
  ///
  /// In en, this message translates to:
  /// **'Channel \"{name}\" deleted'**
  String channels_channelDeleted(String name);

  /// No description provided for @channels_addChannel.
  ///
  /// In en, this message translates to:
  /// **'Add Channel'**
  String get channels_addChannel;

  /// No description provided for @channels_channelIndexLabel.
  ///
  /// In en, this message translates to:
  /// **'Channel Index'**
  String get channels_channelIndexLabel;

  /// No description provided for @channels_channelName.
  ///
  /// In en, this message translates to:
  /// **'Channel Name'**
  String get channels_channelName;

  /// No description provided for @channels_usePublicChannel.
  ///
  /// In en, this message translates to:
  /// **'Use Public Channel'**
  String get channels_usePublicChannel;

  /// No description provided for @channels_standardPublicPsk.
  ///
  /// In en, this message translates to:
  /// **'Standard public PSK'**
  String get channels_standardPublicPsk;

  /// No description provided for @channels_generateRandomPsk.
  ///
  /// In en, this message translates to:
  /// **'Generate random PSK'**
  String get channels_generateRandomPsk;

  /// No description provided for @channels_addChannelConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Do you want to add the following channel?'**
  String get channels_addChannelConfirmation;

  /// No description provided for @channels_noAvailableChannelSlots.
  ///
  /// In en, this message translates to:
  /// **'No available channel slots.'**
  String get channels_noAvailableChannelSlots;

  /// No description provided for @appSettings_mentionNotifications.
  ///
  /// In en, this message translates to:
  /// **'Mention notifications'**
  String get appSettings_mentionNotifications;

  /// No description provided for @appSettings_mentionNotificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'When someone mentions or replies to you — even in muted channels'**
  String get appSettings_mentionNotificationsSubtitle;

  /// No description provided for @notification_mentionIn.
  ///
  /// In en, this message translates to:
  /// **'Mention in {channelName}'**
  String notification_mentionIn(String channelName);

  /// No description provided for @channels_channelAdded.
  ///
  /// In en, this message translates to:
  /// **'Channel \"{name}\" added'**
  String channels_channelAdded(String name);

  /// No description provided for @channels_editChannelTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Channel {index}'**
  String channels_editChannelTitle(int index);

  /// No description provided for @channels_smazCompression.
  ///
  /// In en, this message translates to:
  /// **'SMAZ compression'**
  String get channels_smazCompression;

  /// No description provided for @channels_channelUpdated.
  ///
  /// In en, this message translates to:
  /// **'Channel \"{name}\" updated'**
  String channels_channelUpdated(String name);

  /// No description provided for @channels_sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get channels_sortBy;

  /// No description provided for @channels_sortManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get channels_sortManual;

  /// No description provided for @channels_sortAZ.
  ///
  /// In en, this message translates to:
  /// **'A-Z'**
  String get channels_sortAZ;

  /// No description provided for @channels_sortLatestMessages.
  ///
  /// In en, this message translates to:
  /// **'Latest messages'**
  String get channels_sortLatestMessages;

  /// No description provided for @channels_sortUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get channels_sortUnread;

  /// No description provided for @channels_createPrivateChannel.
  ///
  /// In en, this message translates to:
  /// **'Create a Private Channel'**
  String get channels_createPrivateChannel;

  /// No description provided for @channels_createPrivateChannelDesc.
  ///
  /// In en, this message translates to:
  /// **'Secured with a secret key.'**
  String get channels_createPrivateChannelDesc;

  /// No description provided for @channels_joinPublicChannel.
  ///
  /// In en, this message translates to:
  /// **'Join the Public Channel'**
  String get channels_joinPublicChannel;

  /// No description provided for @channels_joinPublicChannelDesc.
  ///
  /// In en, this message translates to:
  /// **'Anyone can join this channel.'**
  String get channels_joinPublicChannelDesc;

  /// No description provided for @channels_scanQrCode.
  ///
  /// In en, this message translates to:
  /// **'Scan a QR Code'**
  String get channels_scanQrCode;

  /// No description provided for @channels_scanQrCodeComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get channels_scanQrCodeComingSoon;

  /// No description provided for @channels_keepCapitals.
  ///
  /// In en, this message translates to:
  /// **'Keep capitals'**
  String get channels_keepCapitals;

  /// No description provided for @chat_noMessages.
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get chat_noMessages;

  /// No description provided for @chat_sendMessage.
  ///
  /// In en, this message translates to:
  /// **'Send message'**
  String get chat_sendMessage;

  /// No description provided for @chat_sendMessageTo.
  ///
  /// In en, this message translates to:
  /// **'Send a message to {contactName}'**
  String chat_sendMessageTo(String contactName);

  /// No description provided for @chat_sendMessageToStart.
  ///
  /// In en, this message translates to:
  /// **'Send a message to get started'**
  String get chat_sendMessageToStart;

  /// No description provided for @chat_originalMessageNotFound.
  ///
  /// In en, this message translates to:
  /// **'Original message not found'**
  String get chat_originalMessageNotFound;

  /// No description provided for @chat_replyingTo.
  ///
  /// In en, this message translates to:
  /// **'Replying to {name}'**
  String chat_replyingTo(String name);

  /// No description provided for @chat_replyTo.
  ///
  /// In en, this message translates to:
  /// **'Reply to {name}'**
  String chat_replyTo(String name);

  /// No description provided for @chat_location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get chat_location;

  /// No description provided for @common_copiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get common_copiedToClipboard;

  /// No description provided for @common_copyToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copy to clipboard'**
  String get common_copyToClipboard;

  /// No description provided for @chat_typeMessage.
  ///
  /// In en, this message translates to:
  /// **'Type a message...'**
  String get chat_typeMessage;

  /// No description provided for @chat_searchMessages.
  ///
  /// In en, this message translates to:
  /// **'Search messages'**
  String get chat_searchMessages;

  /// No description provided for @chat_searchNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get chat_searchNoMatches;

  /// No description provided for @chat_messageTooLong.
  ///
  /// In en, this message translates to:
  /// **'Message too long (max {maxBytes} bytes).'**
  String chat_messageTooLong(int maxBytes);

  /// No description provided for @chat_messageCopied.
  ///
  /// In en, this message translates to:
  /// **'Message copied'**
  String get chat_messageCopied;

  /// No description provided for @chat_copyPath.
  ///
  /// In en, this message translates to:
  /// **'Copy path'**
  String get chat_copyPath;

  /// Copied by Copy path, to send back: who sent the message, how many repeaters it came through, and their hex prefixes joined by commas. Kept short, so a long path fits in a message.
  ///
  /// In en, this message translates to:
  /// **'{sender} to me, {count, plural, =1{1 hop} other{{count} hops}}:{path}'**
  String chat_pathCopyLine(String sender, int count, String path);

  /// No description provided for @chat_pathCopied.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Path copied (1 hop)} other{Path copied ({count} hops)}}'**
  String chat_pathCopied(int count);

  /// No description provided for @chat_selectText.
  ///
  /// In en, this message translates to:
  /// **'Select text'**
  String get chat_selectText;

  /// No description provided for @chat_messageDeleted.
  ///
  /// In en, this message translates to:
  /// **'Message deleted'**
  String get chat_messageDeleted;

  /// No description provided for @chat_sendGif.
  ///
  /// In en, this message translates to:
  /// **'Send GIF'**
  String get chat_sendGif;

  /// No description provided for @chat_reply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get chat_reply;

  /// No description provided for @chat_newMessages.
  ///
  /// In en, this message translates to:
  /// **'NEW MESSAGES'**
  String get chat_newMessages;

  /// No description provided for @chat_addReaction.
  ///
  /// In en, this message translates to:
  /// **'Add Reaction'**
  String get chat_addReaction;

  /// No description provided for @chat_mention.
  ///
  /// In en, this message translates to:
  /// **'Mention'**
  String get chat_mention;

  /// No description provided for @dmChannel_menuLabel.
  ///
  /// In en, this message translates to:
  /// **'Direct Message'**
  String get dmChannel_menuLabel;

  /// No description provided for @dmChannel_pickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Send DM to {name}'**
  String dmChannel_pickerTitle(String name);

  /// No description provided for @dmChannel_pickerHint.
  ///
  /// In en, this message translates to:
  /// **'Check the key and last-seen time — names are not unique.'**
  String get dmChannel_pickerHint;

  /// No description provided for @dmChannel_warningTitle.
  ///
  /// In en, this message translates to:
  /// **'Is this really them?'**
  String get dmChannel_warningTitle;

  /// No description provided for @dmChannel_warningBody.
  ///
  /// In en, this message translates to:
  /// **'Channel names are self-chosen and can be imitated by anyone. For anything sensitive, verify this contact\'s public key another way first.'**
  String get dmChannel_warningBody;

  /// No description provided for @dmChannel_dontShowAgain.
  ///
  /// In en, this message translates to:
  /// **'Don\'t show this again'**
  String get dmChannel_dontShowAgain;

  /// No description provided for @batterySleep_title.
  ///
  /// In en, this message translates to:
  /// **'Keep MeshTrax running'**
  String get batterySleep_title;

  /// No description provided for @batterySleep_bodySamsung.
  ///
  /// In en, this message translates to:
  /// **'Samsung phones put apps to sleep to save battery, which cuts off your radio. Open Settings → Apps → MeshTrax → Battery and choose Unrestricted. Also check Battery → Background usage limits and make sure MeshTrax is not in Sleeping apps or Deep sleeping apps.'**
  String get batterySleep_bodySamsung;

  /// No description provided for @batterySleep_bodyGeneric.
  ///
  /// In en, this message translates to:
  /// **'Your phone may stop MeshTrax in the background to save battery, which cuts off your radio. Open battery settings and set MeshTrax to Unrestricted (or No restrictions). On some phones you also need to turn on Autostart for MeshTrax.'**
  String get batterySleep_bodyGeneric;

  /// No description provided for @batterySleep_openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get batterySleep_openSettings;

  /// No description provided for @batterySleep_notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get batterySleep_notNow;

  /// No description provided for @batterySleep_settingsTile.
  ///
  /// In en, this message translates to:
  /// **'Keep MeshTrax running in background'**
  String get batterySleep_settingsTile;

  /// No description provided for @batterySleep_settingsTileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Stop the phone\'s battery saver from putting MeshTrax to sleep'**
  String get batterySleep_settingsTileSubtitle;

  /// No description provided for @dmChannel_noMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'Can\'t DM {name} yet'**
  String dmChannel_noMatchTitle(String name);

  /// No description provided for @dmChannel_noMatchBody.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have their key yet, and they\'ll need yours to reply — keys only travel in adverts. \"Send my advert\" broadcasts yours from right here. \"Ask in channel\" writes a request into the message box for you to send.'**
  String get dmChannel_noMatchBody;

  /// No description provided for @dmChannel_askInChannel.
  ///
  /// In en, this message translates to:
  /// **'Ask in channel'**
  String get dmChannel_askInChannel;

  /// No description provided for @dmChannel_sendMyAdvert.
  ///
  /// In en, this message translates to:
  /// **'Send my advert'**
  String get dmChannel_sendMyAdvert;

  /// No description provided for @dmChannel_askText.
  ///
  /// In en, this message translates to:
  /// **'please send an advert so I can DM you'**
  String get dmChannel_askText;

  /// No description provided for @dmChannel_watching.
  ///
  /// In en, this message translates to:
  /// **'Watching for their advert — you\'ll be asked here when it arrives.'**
  String get dmChannel_watching;

  /// No description provided for @dmChannel_advertHeard.
  ///
  /// In en, this message translates to:
  /// **'{name} is now reachable'**
  String dmChannel_advertHeard(String name);

  /// No description provided for @dmChannel_openDm.
  ///
  /// In en, this message translates to:
  /// **'DM'**
  String get dmChannel_openDm;

  /// No description provided for @appSettings_zoomLevel.
  ///
  /// In en, this message translates to:
  /// **'Zoom level'**
  String get appSettings_zoomLevel;

  /// No description provided for @common_reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get common_reset;

  /// No description provided for @chat_reactionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reactions'**
  String get chat_reactionsTitle;

  /// No description provided for @chat_reactionUnknownSender.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get chat_reactionUnknownSender;

  /// No description provided for @chat_reactionTargetMissing.
  ///
  /// In en, this message translates to:
  /// **'{sender} reacted to a message that isn\'t in this chat'**
  String chat_reactionTargetMissing(String sender);

  /// No description provided for @chat_me.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get chat_me;

  /// No description provided for @emojiCategorySmileys.
  ///
  /// In en, this message translates to:
  /// **'Smileys'**
  String get emojiCategorySmileys;

  /// No description provided for @emojiCategoryGestures.
  ///
  /// In en, this message translates to:
  /// **'Gestures'**
  String get emojiCategoryGestures;

  /// No description provided for @emojiCategoryHearts.
  ///
  /// In en, this message translates to:
  /// **'Hearts'**
  String get emojiCategoryHearts;

  /// No description provided for @emojiCategoryObjects.
  ///
  /// In en, this message translates to:
  /// **'Objects'**
  String get emojiCategoryObjects;

  /// No description provided for @gifPicker_title.
  ///
  /// In en, this message translates to:
  /// **'Choose a GIF'**
  String get gifPicker_title;

  /// No description provided for @gifPicker_searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search GIFs...'**
  String get gifPicker_searchHint;

  /// No description provided for @gifPicker_poweredBy.
  ///
  /// In en, this message translates to:
  /// **'Powered by GIPHY'**
  String get gifPicker_poweredBy;

  /// No description provided for @gifPicker_noGifsFound.
  ///
  /// In en, this message translates to:
  /// **'No GIFs found'**
  String get gifPicker_noGifsFound;

  /// No description provided for @gifPicker_failedLoad.
  ///
  /// In en, this message translates to:
  /// **'Failed to load GIFs'**
  String get gifPicker_failedLoad;

  /// No description provided for @gifPicker_failedSearch.
  ///
  /// In en, this message translates to:
  /// **'Failed to search GIFs'**
  String get gifPicker_failedSearch;

  /// No description provided for @gifPicker_noInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get gifPicker_noInternet;

  /// No description provided for @debugLog_appTitle.
  ///
  /// In en, this message translates to:
  /// **'App Debug Log'**
  String get debugLog_appTitle;

  /// No description provided for @debugLog_bleTitle.
  ///
  /// In en, this message translates to:
  /// **'BLE Debug Log'**
  String get debugLog_bleTitle;

  /// No description provided for @debugLog_copyLog.
  ///
  /// In en, this message translates to:
  /// **'Copy log'**
  String get debugLog_copyLog;

  /// No description provided for @debugLog_saveLog.
  ///
  /// In en, this message translates to:
  /// **'Save log to file'**
  String get debugLog_saveLog;

  /// No description provided for @debugLog_saved.
  ///
  /// In en, this message translates to:
  /// **'Log saved'**
  String get debugLog_saved;

  /// No description provided for @debugLog_saveCancelled.
  ///
  /// In en, this message translates to:
  /// **'Save cancelled'**
  String get debugLog_saveCancelled;

  /// No description provided for @debugLog_filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get debugLog_filterAll;

  /// No description provided for @debugLog_filterWarnings.
  ///
  /// In en, this message translates to:
  /// **'Warnings'**
  String get debugLog_filterWarnings;

  /// No description provided for @debugLog_filterErrors.
  ///
  /// In en, this message translates to:
  /// **'Errors'**
  String get debugLog_filterErrors;

  /// No description provided for @debugLog_clearLog.
  ///
  /// In en, this message translates to:
  /// **'Clear log'**
  String get debugLog_clearLog;

  /// No description provided for @debugLog_copied.
  ///
  /// In en, this message translates to:
  /// **'Debug log copied'**
  String get debugLog_copied;

  /// No description provided for @debugLog_bleCopied.
  ///
  /// In en, this message translates to:
  /// **'BLE log copied'**
  String get debugLog_bleCopied;

  /// No description provided for @debugLog_noEntries.
  ///
  /// In en, this message translates to:
  /// **'No debug logs yet'**
  String get debugLog_noEntries;

  /// No description provided for @debugLog_enableInSettings.
  ///
  /// In en, this message translates to:
  /// **'Enable app debug logging in settings'**
  String get debugLog_enableInSettings;

  /// No description provided for @debugLog_frames.
  ///
  /// In en, this message translates to:
  /// **'Frames'**
  String get debugLog_frames;

  /// No description provided for @debugLog_rawLogRx.
  ///
  /// In en, this message translates to:
  /// **'Raw Log-RX'**
  String get debugLog_rawLogRx;

  /// No description provided for @debugLog_noBleActivity.
  ///
  /// In en, this message translates to:
  /// **'No BLE activity yet'**
  String get debugLog_noBleActivity;

  /// No description provided for @debugFrame_length.
  ///
  /// In en, this message translates to:
  /// **'Frame Length: {count} bytes'**
  String debugFrame_length(int count);

  /// No description provided for @debugFrame_command.
  ///
  /// In en, this message translates to:
  /// **'Command: 0x{value}'**
  String debugFrame_command(String value);

  /// No description provided for @debugFrame_textMessageHeader.
  ///
  /// In en, this message translates to:
  /// **'Text Message Frame:'**
  String get debugFrame_textMessageHeader;

  /// No description provided for @debugFrame_destinationPubKey.
  ///
  /// In en, this message translates to:
  /// **'- Destination PubKey: {pubKey}'**
  String debugFrame_destinationPubKey(String pubKey);

  /// No description provided for @debugFrame_timestamp.
  ///
  /// In en, this message translates to:
  /// **'- Timestamp: {timestamp}'**
  String debugFrame_timestamp(int timestamp);

  /// No description provided for @debugFrame_flags.
  ///
  /// In en, this message translates to:
  /// **'- Flags: 0x{value}'**
  String debugFrame_flags(String value);

  /// No description provided for @debugFrame_textType.
  ///
  /// In en, this message translates to:
  /// **'- Text Type: {type} ({label})'**
  String debugFrame_textType(int type, String label);

  /// No description provided for @debugFrame_textTypeCli.
  ///
  /// In en, this message translates to:
  /// **'CLI'**
  String get debugFrame_textTypeCli;

  /// No description provided for @debugFrame_textTypeCliCommand.
  ///
  /// In en, this message translates to:
  /// **'CLI command'**
  String get debugFrame_textTypeCliCommand;

  /// No description provided for @debugFrame_textTypePlain.
  ///
  /// In en, this message translates to:
  /// **'Plain'**
  String get debugFrame_textTypePlain;

  /// No description provided for @debugFrame_text.
  ///
  /// In en, this message translates to:
  /// **'- Text: \"{text}\"'**
  String debugFrame_text(String text);

  /// No description provided for @debugFrame_hexDump.
  ///
  /// In en, this message translates to:
  /// **'Hex Dump:'**
  String get debugFrame_hexDump;

  /// No description provided for @chat_hopSingular.
  ///
  /// In en, this message translates to:
  /// **'hop'**
  String get chat_hopSingular;

  /// No description provided for @chat_hopPlural.
  ///
  /// In en, this message translates to:
  /// **'hops'**
  String get chat_hopPlural;

  /// No description provided for @chat_hopsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{hop} other{hops}}'**
  String chat_hopsCount(int count);

  /// No description provided for @chat_setCustomPath.
  ///
  /// In en, this message translates to:
  /// **'Set Custom Path'**
  String get chat_setCustomPath;

  /// No description provided for @chat_fullPath.
  ///
  /// In en, this message translates to:
  /// **'Full Path'**
  String get chat_fullPath;

  /// No description provided for @chat_pathDetailsNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Path details not available yet. Try sending a message to refresh.'**
  String get chat_pathDetailsNotAvailable;

  /// No description provided for @chat_type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get chat_type;

  /// No description provided for @chat_path.
  ///
  /// In en, this message translates to:
  /// **'Path'**
  String get chat_path;

  /// No description provided for @chat_publicKey.
  ///
  /// In en, this message translates to:
  /// **'Public Key'**
  String get chat_publicKey;

  /// No description provided for @chat_compressOutgoingMessages.
  ///
  /// In en, this message translates to:
  /// **'Compress outgoing messages'**
  String get chat_compressOutgoingMessages;

  /// No description provided for @chat_floodForced.
  ///
  /// In en, this message translates to:
  /// **'Flood (forced)'**
  String get chat_floodForced;

  /// No description provided for @chat_directForced.
  ///
  /// In en, this message translates to:
  /// **'Direct (forced)'**
  String get chat_directForced;

  /// No description provided for @chat_hopsForced.
  ///
  /// In en, this message translates to:
  /// **'{count} hops (forced)'**
  String chat_hopsForced(int count);

  /// No description provided for @chat_floodAuto.
  ///
  /// In en, this message translates to:
  /// **'Flood (auto)'**
  String get chat_floodAuto;

  /// No description provided for @chat_direct.
  ///
  /// In en, this message translates to:
  /// **'Direct'**
  String get chat_direct;

  /// No description provided for @chat_poiShared.
  ///
  /// In en, this message translates to:
  /// **'POI Shared'**
  String get chat_poiShared;

  /// No description provided for @chat_unread.
  ///
  /// In en, this message translates to:
  /// **'Unread: {count}'**
  String chat_unread(int count);

  /// No description provided for @chat_openLink.
  ///
  /// In en, this message translates to:
  /// **'Open Link?'**
  String get chat_openLink;

  /// No description provided for @chat_openLinkConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Do you want to open this link in your browser?'**
  String get chat_openLinkConfirmation;

  /// No description provided for @chat_open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get chat_open;

  /// No description provided for @chat_couldNotOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Could not open link: {url}'**
  String chat_couldNotOpenLink(String url);

  /// No description provided for @chat_invalidLink.
  ///
  /// In en, this message translates to:
  /// **'Invalid link format'**
  String get chat_invalidLink;

  /// No description provided for @map_noNodesWithLocation.
  ///
  /// In en, this message translates to:
  /// **'No nodes with location data'**
  String get map_noNodesWithLocation;

  /// No description provided for @map_nodesNeedGps.
  ///
  /// In en, this message translates to:
  /// **'Only nodes that share GPS show on the map'**
  String get map_nodesNeedGps;

  /// No description provided for @map_nodesCount.
  ///
  /// In en, this message translates to:
  /// **'Nodes: {count}'**
  String map_nodesCount(int count);

  /// No description provided for @map_pinsCount.
  ///
  /// In en, this message translates to:
  /// **'Pins: {count}'**
  String map_pinsCount(int count);

  /// No description provided for @map_chat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get map_chat;

  /// No description provided for @map_repeater.
  ///
  /// In en, this message translates to:
  /// **'Repeater'**
  String get map_repeater;

  /// No description provided for @map_room.
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get map_room;

  /// No description provided for @map_sensor.
  ///
  /// In en, this message translates to:
  /// **'Sensor'**
  String get map_sensor;

  /// No description provided for @map_pinDm.
  ///
  /// In en, this message translates to:
  /// **'Pin (DM)'**
  String get map_pinDm;

  /// No description provided for @map_pinPrivate.
  ///
  /// In en, this message translates to:
  /// **'Pin (Private)'**
  String get map_pinPrivate;

  /// No description provided for @map_pinPublic.
  ///
  /// In en, this message translates to:
  /// **'Pin (Public)'**
  String get map_pinPublic;

  /// No description provided for @map_lastSeen.
  ///
  /// In en, this message translates to:
  /// **'Last Seen'**
  String get map_lastSeen;

  /// No description provided for @map_disconnectConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to disconnect from this device?'**
  String get map_disconnectConfirm;

  /// No description provided for @map_from.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get map_from;

  /// No description provided for @map_source.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get map_source;

  /// No description provided for @map_flags.
  ///
  /// In en, this message translates to:
  /// **'Flags'**
  String get map_flags;

  /// No description provided for @map_shareMarkerHere.
  ///
  /// In en, this message translates to:
  /// **'Share marker here'**
  String get map_shareMarkerHere;

  /// No description provided for @map_lastKnown.
  ///
  /// In en, this message translates to:
  /// **'Last known'**
  String get map_lastKnown;

  /// No description provided for @map_lastKnownAt.
  ///
  /// In en, this message translates to:
  /// **'Last known · {time}'**
  String map_lastKnownAt(String time);

  /// No description provided for @route_fromLastKnown.
  ///
  /// In en, this message translates to:
  /// **'From your last known location, may be old'**
  String get route_fromLastKnown;

  /// No description provided for @route_fromLastKnownAt.
  ///
  /// In en, this message translates to:
  /// **'From your last known location ({time}), may be old'**
  String route_fromLastKnownAt(String time);

  /// No description provided for @route_fromWhereYouWere.
  ///
  /// In en, this message translates to:
  /// **'From where you were at {time}'**
  String route_fromWhereYouWere(String time);

  /// No description provided for @route_startsOffPath.
  ///
  /// In en, this message translates to:
  /// **'Starts {distance} from where you start, off any mapped path'**
  String route_startsOffPath(String distance);

  /// No description provided for @route_conditionsCaveat.
  ///
  /// In en, this message translates to:
  /// **'MeshTrax doesn\'t know closures, washouts or which roads need 4x4. Check current conditions before you go.'**
  String get route_conditionsCaveat;

  /// No description provided for @route_dataDate.
  ///
  /// In en, this message translates to:
  /// **'Map data from {date}'**
  String route_dataDate(String date);

  /// No description provided for @gps_lastKnown.
  ///
  /// In en, this message translates to:
  /// **'Your last known location, may be old'**
  String get gps_lastKnown;

  /// No description provided for @gps_lastKnownAt.
  ///
  /// In en, this message translates to:
  /// **'Your last known location ({time}), may be old'**
  String gps_lastKnownAt(String time);

  /// No description provided for @map_setAsMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Set as my location'**
  String get map_setAsMyLocation;

  /// No description provided for @map_pinLabel.
  ///
  /// In en, this message translates to:
  /// **'Pin label'**
  String get map_pinLabel;

  /// No description provided for @map_label.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get map_label;

  /// No description provided for @map_pointOfInterest.
  ///
  /// In en, this message translates to:
  /// **'Point of interest'**
  String get map_pointOfInterest;

  /// No description provided for @map_sendToContact.
  ///
  /// In en, this message translates to:
  /// **'Send to contact'**
  String get map_sendToContact;

  /// No description provided for @map_sendToChannel.
  ///
  /// In en, this message translates to:
  /// **'Send to channel'**
  String get map_sendToChannel;

  /// No description provided for @map_noChannelsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No channels available'**
  String get map_noChannelsAvailable;

  /// No description provided for @map_publicLocationShare.
  ///
  /// In en, this message translates to:
  /// **'Public location share'**
  String get map_publicLocationShare;

  /// No description provided for @map_publicLocationShareConfirm.
  ///
  /// In en, this message translates to:
  /// **'Share a location in {channelLabel}? It\'s public: anyone can see it.'**
  String map_publicLocationShareConfirm(String channelLabel);

  /// No description provided for @map_connectToShareMarkers.
  ///
  /// In en, this message translates to:
  /// **'Connect to a device to share markers'**
  String get map_connectToShareMarkers;

  /// No description provided for @map_filterNodes.
  ///
  /// In en, this message translates to:
  /// **'Filter Nodes'**
  String get map_filterNodes;

  /// No description provided for @map_chatNodes.
  ///
  /// In en, this message translates to:
  /// **'Chat Nodes'**
  String get map_chatNodes;

  /// No description provided for @map_repeaters.
  ///
  /// In en, this message translates to:
  /// **'Repeaters'**
  String get map_repeaters;

  /// No description provided for @map_otherNodes.
  ///
  /// In en, this message translates to:
  /// **'Other Nodes'**
  String get map_otherNodes;

  /// No description provided for @map_showOverlaps.
  ///
  /// In en, this message translates to:
  /// **'Repeater Key Overlaps'**
  String get map_showOverlaps;

  /// No description provided for @map_keyPrefix.
  ///
  /// In en, this message translates to:
  /// **'Key Prefix'**
  String get map_keyPrefix;

  /// No description provided for @map_filterByKeyPrefix.
  ///
  /// In en, this message translates to:
  /// **'Filter by key prefix'**
  String get map_filterByKeyPrefix;

  /// No description provided for @map_publicKeyPrefix.
  ///
  /// In en, this message translates to:
  /// **'Public key prefix'**
  String get map_publicKeyPrefix;

  /// No description provided for @map_showDiscoveryContacts.
  ///
  /// In en, this message translates to:
  /// **'Show Discovery Contacts'**
  String get map_showDiscoveryContacts;

  /// No description provided for @map_guessedLocation.
  ///
  /// In en, this message translates to:
  /// **'Guessed location'**
  String get map_guessedLocation;

  /// No description provided for @map_whichOne.
  ///
  /// In en, this message translates to:
  /// **'Which one?'**
  String get map_whichOne;

  /// No description provided for @map_lastSeenTime.
  ///
  /// In en, this message translates to:
  /// **'Last Seen Time'**
  String get map_lastSeenTime;

  /// Checkbox directly under the Last Seen Time slider in the map's node filter: the slider's window also hides shared pins (places sent in messages) older than it. A pin whose message has expires= goes by that instead.
  ///
  /// In en, this message translates to:
  /// **'Hide pins older than Last Seen Time'**
  String get map_timeFilterPins;

  /// No description provided for @map_sharedPin.
  ///
  /// In en, this message translates to:
  /// **'Shared pin'**
  String get map_sharedPin;

  /// No description provided for @map_joinRoom.
  ///
  /// In en, this message translates to:
  /// **'Join Room'**
  String get map_joinRoom;

  /// No description provided for @map_manageRepeater.
  ///
  /// In en, this message translates to:
  /// **'Manage Repeater'**
  String get map_manageRepeater;

  /// No description provided for @map_tapToAdd.
  ///
  /// In en, this message translates to:
  /// **'Tap on nodes to add them to the path.'**
  String get map_tapToAdd;

  /// No description provided for @map_runTrace.
  ///
  /// In en, this message translates to:
  /// **'Run path trace'**
  String get map_runTrace;

  /// No description provided for @map_runTraceWithReturnPath.
  ///
  /// In en, this message translates to:
  /// **'Return back on the same path.'**
  String get map_runTraceWithReturnPath;

  /// No description provided for @map_removeLast.
  ///
  /// In en, this message translates to:
  /// **'Remove Last'**
  String get map_removeLast;

  /// No description provided for @map_pathTraceCancelled.
  ///
  /// In en, this message translates to:
  /// **'Path trace cancelled.'**
  String get map_pathTraceCancelled;

  /// No description provided for @time_justNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get time_justNow;

  /// No description provided for @time_minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m ago'**
  String time_minutesAgo(int minutes);

  /// No description provided for @time_hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{hours}h ago'**
  String time_hoursAgo(int hours);

  /// No description provided for @time_daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{days}d ago'**
  String time_daysAgo(int days);

  /// No description provided for @time_hour.
  ///
  /// In en, this message translates to:
  /// **'hour'**
  String get time_hour;

  /// No description provided for @time_hours.
  ///
  /// In en, this message translates to:
  /// **'hours'**
  String get time_hours;

  /// No description provided for @time_day.
  ///
  /// In en, this message translates to:
  /// **'day'**
  String get time_day;

  /// No description provided for @time_days.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get time_days;

  /// No description provided for @time_week.
  ///
  /// In en, this message translates to:
  /// **'week'**
  String get time_week;

  /// No description provided for @time_weeks.
  ///
  /// In en, this message translates to:
  /// **'weeks'**
  String get time_weeks;

  /// No description provided for @time_month.
  ///
  /// In en, this message translates to:
  /// **'month'**
  String get time_month;

  /// No description provided for @time_months.
  ///
  /// In en, this message translates to:
  /// **'months'**
  String get time_months;

  /// No description provided for @time_minutes.
  ///
  /// In en, this message translates to:
  /// **'minutes'**
  String get time_minutes;

  /// No description provided for @time_allTime.
  ///
  /// In en, this message translates to:
  /// **'All Time'**
  String get time_allTime;

  /// No description provided for @dialog_disconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get dialog_disconnect;

  /// No description provided for @dialog_disconnectConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to disconnect from this device?'**
  String get dialog_disconnectConfirm;

  /// No description provided for @login_repeaterLogin.
  ///
  /// In en, this message translates to:
  /// **'Repeater Login'**
  String get login_repeaterLogin;

  /// No description provided for @login_roomLogin.
  ///
  /// In en, this message translates to:
  /// **'Room Server Login'**
  String get login_roomLogin;

  /// No description provided for @login_password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get login_password;

  /// No description provided for @login_enterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter password'**
  String get login_enterPassword;

  /// No description provided for @login_savePassword.
  ///
  /// In en, this message translates to:
  /// **'Save password'**
  String get login_savePassword;

  /// No description provided for @login_autoLogin.
  ///
  /// In en, this message translates to:
  /// **'Auto login'**
  String get login_autoLogin;

  /// No description provided for @login_autoLoggingIn.
  ///
  /// In en, this message translates to:
  /// **'Logging in with the saved password…'**
  String get login_autoLoggingIn;

  /// No description provided for @login_cancelAutoLogin.
  ///
  /// In en, this message translates to:
  /// **'Cancel auto login'**
  String get login_cancelAutoLogin;

  /// No description provided for @login_savePasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Password will be stored securely on this device'**
  String get login_savePasswordSubtitle;

  /// No description provided for @login_repeaterDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter the repeater password for guest or admin access.'**
  String get login_repeaterDescription;

  /// No description provided for @login_roomDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter the room password for guest or admin access.'**
  String get login_roomDescription;

  /// No description provided for @login_login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login_login;

  /// No description provided for @request_tryLogin.
  ///
  /// In en, this message translates to:
  /// **'Logging in {route}, try {current} of {max}'**
  String request_tryLogin(String route, int current, int max);

  /// No description provided for @request_tryAsk.
  ///
  /// In en, this message translates to:
  /// **'Asking {route}, try {current} of {max}'**
  String request_tryAsk(String route, int current, int max);

  /// No description provided for @request_routeDirect.
  ///
  /// In en, this message translates to:
  /// **'direct'**
  String get request_routeDirect;

  /// No description provided for @request_routeFlood.
  ///
  /// In en, this message translates to:
  /// **'by flood'**
  String get request_routeFlood;

  /// No description provided for @request_routeVia.
  ///
  /// In en, this message translates to:
  /// **'via {path}'**
  String request_routeVia(String path);

  /// No description provided for @request_noAnswer.
  ///
  /// In en, this message translates to:
  /// **'No answer after {max} tries'**
  String request_noAnswer(int max);

  /// No description provided for @login_attempt.
  ///
  /// In en, this message translates to:
  /// **'Attempt {current}/{max}'**
  String login_attempt(int current, int max);

  /// No description provided for @repeater_loggingIn.
  ///
  /// In en, this message translates to:
  /// **'Logging in… {current}/{max}'**
  String repeater_loggingIn(int current, int max);

  /// No description provided for @repeater_loggedIn.
  ///
  /// In en, this message translates to:
  /// **'Logged in'**
  String get repeater_loggedIn;

  /// No description provided for @repeater_noAnswer.
  ///
  /// In en, this message translates to:
  /// **'No answer'**
  String get repeater_noAnswer;

  /// No description provided for @login_failed.
  ///
  /// In en, this message translates to:
  /// **'Login failed: {error}'**
  String login_failed(String error);

  /// No description provided for @login_failedMessage.
  ///
  /// In en, this message translates to:
  /// **'Login failed. Either the password is incorrect or the repeater is unreachable.'**
  String get login_failedMessage;

  /// No description provided for @common_reload.
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get common_reload;

  /// No description provided for @common_clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get common_clear;

  /// No description provided for @path_hexPrefixInstructions.
  ///
  /// In en, this message translates to:
  /// **'Enter 2-character hex prefixes for each hop, separated by commas.'**
  String get path_hexPrefixInstructions;

  /// No description provided for @path_hexPrefixExample.
  ///
  /// In en, this message translates to:
  /// **'Example: A1,F2,3C (each node uses first byte of its public key)'**
  String get path_hexPrefixExample;

  /// No description provided for @path_helperMaxHops.
  ///
  /// In en, this message translates to:
  /// **'Max 64 hops. Each prefix is 2 hex characters (1 byte)'**
  String get path_helperMaxHops;

  /// No description provided for @repeater_management.
  ///
  /// In en, this message translates to:
  /// **'Repeater Management'**
  String get repeater_management;

  /// No description provided for @room_management.
  ///
  /// In en, this message translates to:
  /// **'Room Server Management'**
  String get room_management;

  /// No description provided for @repeater_guest.
  ///
  /// In en, this message translates to:
  /// **'Repeater Information'**
  String get repeater_guest;

  /// No description provided for @repeater_readOnly.
  ///
  /// In en, this message translates to:
  /// **'Repeater Information, read-only'**
  String get repeater_readOnly;

  /// No description provided for @room_guest.
  ///
  /// In en, this message translates to:
  /// **'Room Server Information'**
  String get room_guest;

  /// No description provided for @repeater_managementTools.
  ///
  /// In en, this message translates to:
  /// **'Management Tools'**
  String get repeater_managementTools;

  /// No description provided for @repeater_guestTools.
  ///
  /// In en, this message translates to:
  /// **'Guest Tools'**
  String get repeater_guestTools;

  /// No description provided for @repeater_status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get repeater_status;

  /// No description provided for @repeater_statusSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View repeater status, stats, and neighbors'**
  String get repeater_statusSubtitle;

  /// No description provided for @repeater_telemetry.
  ///
  /// In en, this message translates to:
  /// **'Telemetry'**
  String get repeater_telemetry;

  /// No description provided for @repeater_telemetrySubtitle.
  ///
  /// In en, this message translates to:
  /// **'View telemetry of sensors and system stats'**
  String get repeater_telemetrySubtitle;

  /// No description provided for @repeater_cli.
  ///
  /// In en, this message translates to:
  /// **'CLI'**
  String get repeater_cli;

  /// No description provided for @repeater_cliSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Send commands to the repeater'**
  String get repeater_cliSubtitle;

  /// No description provided for @repeater_neighbors.
  ///
  /// In en, this message translates to:
  /// **'Neighbors'**
  String get repeater_neighbors;

  /// No description provided for @repeater_neighborsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View zero hop neighbors.'**
  String get repeater_neighborsSubtitle;

  /// No description provided for @repeater_settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get repeater_settings;

  /// No description provided for @repeater_settingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Configure repeater parameters'**
  String get repeater_settingsSubtitle;

  /// Repeater setting: auto sync device clock after successful login
  ///
  /// In en, this message translates to:
  /// **'Clock sync after login'**
  String get repeater_clockSyncAfterLogin;

  /// Repeater setting subtitle: describes the clock sync after login behavior
  ///
  /// In en, this message translates to:
  /// **'Automatically send \"clock sync\" after a successful login'**
  String get repeater_clockSyncAfterLoginSubtitle;

  /// No description provided for @repeater_statusTitle.
  ///
  /// In en, this message translates to:
  /// **'Repeater Status'**
  String get repeater_statusTitle;

  /// No description provided for @repeater_refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get repeater_refresh;

  /// No description provided for @repeater_statusRequestTimeout.
  ///
  /// In en, this message translates to:
  /// **'Status request timed out.'**
  String get repeater_statusRequestTimeout;

  /// No description provided for @repeater_errorLoadingStatus.
  ///
  /// In en, this message translates to:
  /// **'Error loading status: {error}'**
  String repeater_errorLoadingStatus(String error);

  /// No description provided for @repeater_systemInformation.
  ///
  /// In en, this message translates to:
  /// **'System Information'**
  String get repeater_systemInformation;

  /// No description provided for @repeater_battery.
  ///
  /// In en, this message translates to:
  /// **'Battery'**
  String get repeater_battery;

  /// No description provided for @repeater_clockAtLogin.
  ///
  /// In en, this message translates to:
  /// **'Clock (at login)'**
  String get repeater_clockAtLogin;

  /// No description provided for @repeater_uptime.
  ///
  /// In en, this message translates to:
  /// **'Uptime'**
  String get repeater_uptime;

  /// No description provided for @repeater_queueLength.
  ///
  /// In en, this message translates to:
  /// **'Queue Length'**
  String get repeater_queueLength;

  /// No description provided for @repeater_debugFlags.
  ///
  /// In en, this message translates to:
  /// **'Debug Flags'**
  String get repeater_debugFlags;

  /// No description provided for @repeater_radioStatistics.
  ///
  /// In en, this message translates to:
  /// **'Radio Statistics'**
  String get repeater_radioStatistics;

  /// No description provided for @repeater_lastRssi.
  ///
  /// In en, this message translates to:
  /// **'Last RSSI'**
  String get repeater_lastRssi;

  /// No description provided for @repeater_lastSnr.
  ///
  /// In en, this message translates to:
  /// **'Last SNR'**
  String get repeater_lastSnr;

  /// No description provided for @repeater_noiseFloor.
  ///
  /// In en, this message translates to:
  /// **'Noise Floor'**
  String get repeater_noiseFloor;

  /// No description provided for @repeater_txAirtime.
  ///
  /// In en, this message translates to:
  /// **'TX Airtime'**
  String get repeater_txAirtime;

  /// No description provided for @repeater_rxAirtime.
  ///
  /// In en, this message translates to:
  /// **'RX Airtime'**
  String get repeater_rxAirtime;

  /// No description provided for @repeater_packetStatistics.
  ///
  /// In en, this message translates to:
  /// **'Packet Statistics'**
  String get repeater_packetStatistics;

  /// No description provided for @repeater_sent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get repeater_sent;

  /// No description provided for @repeater_received.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get repeater_received;

  /// No description provided for @repeater_duplicates.
  ///
  /// In en, this message translates to:
  /// **'Duplicates'**
  String get repeater_duplicates;

  /// No description provided for @repeater_daysHoursMinsSecs.
  ///
  /// In en, this message translates to:
  /// **'{days} days {hours}h {minutes}m {seconds}s'**
  String repeater_daysHoursMinsSecs(
    int days,
    int hours,
    int minutes,
    int seconds,
  );

  /// No description provided for @repeater_packetTxTotal.
  ///
  /// In en, this message translates to:
  /// **'Total: {total}, Flood: {flood}, Direct: {direct}'**
  String repeater_packetTxTotal(int total, String flood, String direct);

  /// No description provided for @repeater_packetRxTotal.
  ///
  /// In en, this message translates to:
  /// **'Total: {total}, Flood: {flood}, Direct: {direct}'**
  String repeater_packetRxTotal(int total, String flood, String direct);

  /// No description provided for @repeater_duplicatesFloodDirect.
  ///
  /// In en, this message translates to:
  /// **'Flood: {flood}, Direct: {direct}'**
  String repeater_duplicatesFloodDirect(String flood, String direct);

  /// No description provided for @repeater_duplicatesTotal.
  ///
  /// In en, this message translates to:
  /// **'Total: {total}'**
  String repeater_duplicatesTotal(int total);

  /// No description provided for @repeater_settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Repeater Settings'**
  String get repeater_settingsTitle;

  /// No description provided for @repeater_basicSettings.
  ///
  /// In en, this message translates to:
  /// **'Basic Settings'**
  String get repeater_basicSettings;

  /// No description provided for @repeater_repeaterName.
  ///
  /// In en, this message translates to:
  /// **'Repeater Name'**
  String get repeater_repeaterName;

  /// No description provided for @repeater_repeaterNameHelper.
  ///
  /// In en, this message translates to:
  /// **'Display name for this repeater'**
  String get repeater_repeaterNameHelper;

  /// No description provided for @repeater_ownerInfo.
  ///
  /// In en, this message translates to:
  /// **'Owner info'**
  String get repeater_ownerInfo;

  /// No description provided for @repeater_ownerInfoHelper.
  ///
  /// In en, this message translates to:
  /// **'Who runs it and how to reach them'**
  String get repeater_ownerInfoHelper;

  /// No description provided for @repeater_ownerInfoUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Needs firmware 1.12 or later'**
  String get repeater_ownerInfoUnsupported;

  /// No description provided for @repeater_adminPassword.
  ///
  /// In en, this message translates to:
  /// **'Admin Password'**
  String get repeater_adminPassword;

  /// No description provided for @repeater_adminPasswordHelper.
  ///
  /// In en, this message translates to:
  /// **'Full access password'**
  String get repeater_adminPasswordHelper;

  /// No description provided for @repeater_guestPassword.
  ///
  /// In en, this message translates to:
  /// **'Guest Password'**
  String get repeater_guestPassword;

  /// No description provided for @repeater_guestPasswordHelper.
  ///
  /// In en, this message translates to:
  /// **'Read-only access password'**
  String get repeater_guestPasswordHelper;

  /// Room server settings: helper under Guest Password. On a room it is the members' password; read-only guests come from Guest Access instead
  ///
  /// In en, this message translates to:
  /// **'Members log in and post with this password'**
  String get repeater_guestPasswordHelperRoom;

  /// No description provided for @repeater_radioSettings.
  ///
  /// In en, this message translates to:
  /// **'Radio Settings'**
  String get repeater_radioSettings;

  /// No description provided for @repeater_frequencyMhz.
  ///
  /// In en, this message translates to:
  /// **'Frequency (MHz)'**
  String get repeater_frequencyMhz;

  /// No description provided for @repeater_frequencyHelper.
  ///
  /// In en, this message translates to:
  /// **'300-2500 MHz'**
  String get repeater_frequencyHelper;

  /// No description provided for @repeater_txPower.
  ///
  /// In en, this message translates to:
  /// **'TX Power'**
  String get repeater_txPower;

  /// No description provided for @repeater_txPowerHelper.
  ///
  /// In en, this message translates to:
  /// **'-9 – 30 dBm'**
  String get repeater_txPowerHelper;

  /// No description provided for @repeater_bandwidth.
  ///
  /// In en, this message translates to:
  /// **'Bandwidth'**
  String get repeater_bandwidth;

  /// No description provided for @repeater_spreadingFactor.
  ///
  /// In en, this message translates to:
  /// **'Spreading Factor'**
  String get repeater_spreadingFactor;

  /// No description provided for @repeater_codingRate.
  ///
  /// In en, this message translates to:
  /// **'Coding Rate'**
  String get repeater_codingRate;

  /// No description provided for @repeater_locationSettings.
  ///
  /// In en, this message translates to:
  /// **'Location Settings'**
  String get repeater_locationSettings;

  /// No description provided for @repeater_latitude.
  ///
  /// In en, this message translates to:
  /// **'Latitude'**
  String get repeater_latitude;

  /// No description provided for @repeater_latitudeHelper.
  ///
  /// In en, this message translates to:
  /// **'Decimal degrees (e.g., 37.7749)'**
  String get repeater_latitudeHelper;

  /// No description provided for @repeater_longitude.
  ///
  /// In en, this message translates to:
  /// **'Longitude'**
  String get repeater_longitude;

  /// No description provided for @repeater_longitudeHelper.
  ///
  /// In en, this message translates to:
  /// **'Decimal degrees (e.g., -122.4194)'**
  String get repeater_longitudeHelper;

  /// Button under a repeater's latitude and longitude boxes: opens a map where a tap places the repeater.
  ///
  /// In en, this message translates to:
  /// **'Set on map'**
  String get repeater_setOnMap;

  /// No description provided for @repeater_setOnMapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the map where the repeater is.'**
  String get repeater_setOnMapHint;

  /// No description provided for @repeater_features.
  ///
  /// In en, this message translates to:
  /// **'Features'**
  String get repeater_features;

  /// No description provided for @repeater_packetForwarding.
  ///
  /// In en, this message translates to:
  /// **'Packet Forwarding'**
  String get repeater_packetForwarding;

  /// No description provided for @repeater_packetForwardingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enable repeater to forward packets'**
  String get repeater_packetForwardingSubtitle;

  /// No description provided for @repeater_guestAccess.
  ///
  /// In en, this message translates to:
  /// **'Guest Access'**
  String get repeater_guestAccess;

  /// No description provided for @repeater_guestAccessSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Allow read-only guest access'**
  String get repeater_guestAccessSubtitle;

  /// No description provided for @repeater_privacyMode.
  ///
  /// In en, this message translates to:
  /// **'Privacy Mode'**
  String get repeater_privacyMode;

  /// No description provided for @repeater_privacyModeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Hide name/location in advertisements'**
  String get repeater_privacyModeSubtitle;

  /// No description provided for @repeater_advertisementSettings.
  ///
  /// In en, this message translates to:
  /// **'Advertisement Settings'**
  String get repeater_advertisementSettings;

  /// No description provided for @repeater_localAdvertInterval.
  ///
  /// In en, this message translates to:
  /// **'Local Advertisement Interval'**
  String get repeater_localAdvertInterval;

  /// No description provided for @repeater_localAdvertIntervalMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes'**
  String repeater_localAdvertIntervalMinutes(int minutes);

  /// No description provided for @repeater_floodAdvertInterval.
  ///
  /// In en, this message translates to:
  /// **'Flood Advertisement Interval'**
  String get repeater_floodAdvertInterval;

  /// No description provided for @repeater_floodAdvertIntervalHours.
  ///
  /// In en, this message translates to:
  /// **'{hours} hours'**
  String repeater_floodAdvertIntervalHours(int hours);

  /// No description provided for @repeater_encryptedAdvertInterval.
  ///
  /// In en, this message translates to:
  /// **'Encrypted Advertisement Interval'**
  String get repeater_encryptedAdvertInterval;

  /// No description provided for @repeater_dangerZone.
  ///
  /// In en, this message translates to:
  /// **'Danger Zone'**
  String get repeater_dangerZone;

  /// No description provided for @repeater_rebootRepeater.
  ///
  /// In en, this message translates to:
  /// **'Reboot Repeater'**
  String get repeater_rebootRepeater;

  /// No description provided for @repeater_rebootRepeaterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Restart the repeater device'**
  String get repeater_rebootRepeaterSubtitle;

  /// No description provided for @repeater_rebootRepeaterConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to reboot this repeater?'**
  String get repeater_rebootRepeaterConfirm;

  /// No description provided for @repeater_radioChangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Change the radio settings?'**
  String get repeater_radioChangeTitle;

  /// No description provided for @repeater_radioChangeBody.
  ///
  /// In en, this message translates to:
  /// **'They take effect when the repeater restarts. After that, this radio reaches it only on the same settings.'**
  String get repeater_radioChangeBody;

  /// No description provided for @repeater_regenerateIdentityKey.
  ///
  /// In en, this message translates to:
  /// **'Regenerate Identity Key'**
  String get repeater_regenerateIdentityKey;

  /// No description provided for @repeater_regenerateIdentityKeySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Generate new public/private key pair'**
  String get repeater_regenerateIdentityKeySubtitle;

  /// No description provided for @repeater_regenerateIdentityKeyConfirm.
  ///
  /// In en, this message translates to:
  /// **'This will generate a new identity for the repeater. Continue?'**
  String get repeater_regenerateIdentityKeyConfirm;

  /// No description provided for @repeater_eraseFileSystem.
  ///
  /// In en, this message translates to:
  /// **'Erase File System'**
  String get repeater_eraseFileSystem;

  /// No description provided for @repeater_eraseFileSystemSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Format the repeater file system'**
  String get repeater_eraseFileSystemSubtitle;

  /// No description provided for @repeater_eraseFileSystemConfirm.
  ///
  /// In en, this message translates to:
  /// **'WARNING: This will erase all data on the repeater. This cannot be undone!'**
  String get repeater_eraseFileSystemConfirm;

  /// No description provided for @repeater_eraseSerialOnly.
  ///
  /// In en, this message translates to:
  /// **'Erase is only available over serial console.'**
  String get repeater_eraseSerialOnly;

  /// No description provided for @repeater_commandSent.
  ///
  /// In en, this message translates to:
  /// **'Command sent: {command}'**
  String repeater_commandSent(String command);

  /// No description provided for @repeater_errorSendingCommand.
  ///
  /// In en, this message translates to:
  /// **'Error sending command: {error}'**
  String repeater_errorSendingCommand(String error);

  /// No description provided for @repeater_confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get repeater_confirm;

  /// No description provided for @repeater_settingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Settings saved successfully'**
  String get repeater_settingsSaved;

  /// No description provided for @repeater_errorSavingSettings.
  ///
  /// In en, this message translates to:
  /// **'Error saving settings: {error}'**
  String repeater_errorSavingSettings(String error);

  /// No description provided for @repeater_refreshBasicSettings.
  ///
  /// In en, this message translates to:
  /// **'Refresh Basic Settings'**
  String get repeater_refreshBasicSettings;

  /// No description provided for @repeater_refreshRadioSettings.
  ///
  /// In en, this message translates to:
  /// **'Refresh Radio Settings'**
  String get repeater_refreshRadioSettings;

  /// No description provided for @repeater_refreshTxPower.
  ///
  /// In en, this message translates to:
  /// **'Refresh TX power'**
  String get repeater_refreshTxPower;

  /// No description provided for @repeater_refreshLocationSettings.
  ///
  /// In en, this message translates to:
  /// **'Refresh Location Settings'**
  String get repeater_refreshLocationSettings;

  /// No description provided for @repeater_refreshPacketForwarding.
  ///
  /// In en, this message translates to:
  /// **'Refresh Packet Forwarding'**
  String get repeater_refreshPacketForwarding;

  /// No description provided for @repeater_refreshGuestAccess.
  ///
  /// In en, this message translates to:
  /// **'Refresh Guest Access'**
  String get repeater_refreshGuestAccess;

  /// No description provided for @repeater_refreshPrivacyMode.
  ///
  /// In en, this message translates to:
  /// **'Refresh Privacy Mode'**
  String get repeater_refreshPrivacyMode;

  /// No description provided for @repeater_refreshAdvertisementSettings.
  ///
  /// In en, this message translates to:
  /// **'Refresh Advertisement Settings'**
  String get repeater_refreshAdvertisementSettings;

  /// No description provided for @repeater_refreshed.
  ///
  /// In en, this message translates to:
  /// **'{label} refreshed'**
  String repeater_refreshed(String label);

  /// No description provided for @repeater_errorRefreshing.
  ///
  /// In en, this message translates to:
  /// **'Error refreshing {label}'**
  String repeater_errorRefreshing(String label);

  /// No description provided for @repeater_cliTitle.
  ///
  /// In en, this message translates to:
  /// **'Repeater CLI'**
  String get repeater_cliTitle;

  /// No description provided for @repeater_debugNextCommand.
  ///
  /// In en, this message translates to:
  /// **'Debug Next Command'**
  String get repeater_debugNextCommand;

  /// No description provided for @repeater_commandHelp.
  ///
  /// In en, this message translates to:
  /// **'Command Help'**
  String get repeater_commandHelp;

  /// No description provided for @repeater_clearHistory.
  ///
  /// In en, this message translates to:
  /// **'Clear History'**
  String get repeater_clearHistory;

  /// No description provided for @repeater_noCommandsSent.
  ///
  /// In en, this message translates to:
  /// **'No commands sent yet'**
  String get repeater_noCommandsSent;

  /// No description provided for @repeater_typeCommandOrUseQuick.
  ///
  /// In en, this message translates to:
  /// **'Type a command below or use quick commands'**
  String get repeater_typeCommandOrUseQuick;

  /// No description provided for @repeater_enterCommandHint.
  ///
  /// In en, this message translates to:
  /// **'Enter command...'**
  String get repeater_enterCommandHint;

  /// No description provided for @repeater_previousCommand.
  ///
  /// In en, this message translates to:
  /// **'Previous command'**
  String get repeater_previousCommand;

  /// No description provided for @repeater_nextCommand.
  ///
  /// In en, this message translates to:
  /// **'Next command'**
  String get repeater_nextCommand;

  /// No description provided for @repeater_enterCommandFirst.
  ///
  /// In en, this message translates to:
  /// **'Enter a command first'**
  String get repeater_enterCommandFirst;

  /// No description provided for @repeater_cliCommandFrameTitle.
  ///
  /// In en, this message translates to:
  /// **'CLI Command Frame'**
  String get repeater_cliCommandFrameTitle;

  /// No description provided for @repeater_cliCommandError.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String repeater_cliCommandError(String error);

  /// No description provided for @repeater_cliQuickGetName.
  ///
  /// In en, this message translates to:
  /// **'Get Name'**
  String get repeater_cliQuickGetName;

  /// No description provided for @repeater_cliQuickGetRadio.
  ///
  /// In en, this message translates to:
  /// **'Get Radio'**
  String get repeater_cliQuickGetRadio;

  /// No description provided for @repeater_cliQuickGetTx.
  ///
  /// In en, this message translates to:
  /// **'Get TX'**
  String get repeater_cliQuickGetTx;

  /// No description provided for @repeater_cliQuickNeighbors.
  ///
  /// In en, this message translates to:
  /// **'Neighbors'**
  String get repeater_cliQuickNeighbors;

  /// No description provided for @repeater_cliQuickVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get repeater_cliQuickVersion;

  /// No description provided for @repeater_cliQuickAdvertise.
  ///
  /// In en, this message translates to:
  /// **'Advertise'**
  String get repeater_cliQuickAdvertise;

  /// No description provided for @repeater_cliQuickClock.
  ///
  /// In en, this message translates to:
  /// **'Clock'**
  String get repeater_cliQuickClock;

  /// No description provided for @repeater_cliQuickClockSync.
  ///
  /// In en, this message translates to:
  /// **'Clock Sync'**
  String get repeater_cliQuickClockSync;

  /// No description provided for @repeater_cliQuickDiscovery.
  ///
  /// In en, this message translates to:
  /// **'Discover Neighbors'**
  String get repeater_cliQuickDiscovery;

  /// No description provided for @repeater_cliQuickRepeatOn.
  ///
  /// In en, this message translates to:
  /// **'Repeat On'**
  String get repeater_cliQuickRepeatOn;

  /// No description provided for @repeater_cliQuickRepeatOff.
  ///
  /// In en, this message translates to:
  /// **'Repeat Off'**
  String get repeater_cliQuickRepeatOff;

  /// No description provided for @repeater_cliHelpAdvert.
  ///
  /// In en, this message translates to:
  /// **'Sends an advertisement packet'**
  String get repeater_cliHelpAdvert;

  /// No description provided for @repeater_cliHelpReboot.
  ///
  /// In en, this message translates to:
  /// **'Reboots the device. (note, you\'ll prob get \'Timeout\' which is normal)'**
  String get repeater_cliHelpReboot;

  /// No description provided for @repeater_cliHelpClock.
  ///
  /// In en, this message translates to:
  /// **'Displays current time per device\'s clock.'**
  String get repeater_cliHelpClock;

  /// No description provided for @repeater_cliHelpPassword.
  ///
  /// In en, this message translates to:
  /// **'Sets a new admin password for the device.'**
  String get repeater_cliHelpPassword;

  /// No description provided for @repeater_cliHelpVersion.
  ///
  /// In en, this message translates to:
  /// **'Shows the device version and firmware build date.'**
  String get repeater_cliHelpVersion;

  /// No description provided for @repeater_cliHelpClearStats.
  ///
  /// In en, this message translates to:
  /// **'Resets various stats counters to zero.'**
  String get repeater_cliHelpClearStats;

  /// No description provided for @repeater_cliHelpSetAf.
  ///
  /// In en, this message translates to:
  /// **'Sets the air-time-factor.'**
  String get repeater_cliHelpSetAf;

  /// No description provided for @repeater_cliHelpSetRepeat.
  ///
  /// In en, this message translates to:
  /// **'Enables or disables the repeater role for this node.'**
  String get repeater_cliHelpSetRepeat;

  /// No description provided for @repeater_cliHelpSetAllowReadOnly.
  ///
  /// In en, this message translates to:
  /// **'(Room server) If \'on\', then login in blank password will be allowed, but cannot Post to room. (just read only)'**
  String get repeater_cliHelpSetAllowReadOnly;

  /// No description provided for @repeater_cliHelpSetFloodMax.
  ///
  /// In en, this message translates to:
  /// **'Sets the maximum number of hops of inbound flood packet (if >= max, packet is not forwarded)'**
  String get repeater_cliHelpSetFloodMax;

  /// No description provided for @repeater_cliHelpSetIntThresh.
  ///
  /// In en, this message translates to:
  /// **'Sets the Interference Threshold (in DB). Default is 14. Set to 0 to disable channel interference detection.'**
  String get repeater_cliHelpSetIntThresh;

  /// No description provided for @repeater_cliHelpSetAgcResetInterval.
  ///
  /// In en, this message translates to:
  /// **'Sets the interval to reset the Auto Gain Controller. Set to 0 to disable.'**
  String get repeater_cliHelpSetAgcResetInterval;

  /// No description provided for @repeater_cliHelpSetMultiAcks.
  ///
  /// In en, this message translates to:
  /// **'Enables or disables the \'double ACKs\' feature.'**
  String get repeater_cliHelpSetMultiAcks;

  /// No description provided for @repeater_cliHelpSetAdvertInterval.
  ///
  /// In en, this message translates to:
  /// **'Sets the timer interval in minutes to send a local (zero-hop) advertisement packet. Set to 0 to disable.'**
  String get repeater_cliHelpSetAdvertInterval;

  /// No description provided for @repeater_cliHelpSetFloodAdvertInterval.
  ///
  /// In en, this message translates to:
  /// **'Sets the timer interval in hours to send a flood advertisement packet. Set to 0 to disable.'**
  String get repeater_cliHelpSetFloodAdvertInterval;

  /// No description provided for @repeater_cliHelpSetGuestPassword.
  ///
  /// In en, this message translates to:
  /// **'Sets/updates the guest password. (for repeaters, guest logins can send the \"Get Stats\" request)'**
  String get repeater_cliHelpSetGuestPassword;

  /// No description provided for @repeater_cliHelpSetName.
  ///
  /// In en, this message translates to:
  /// **'Sets the advertisement name.'**
  String get repeater_cliHelpSetName;

  /// No description provided for @repeater_cliHelpSetLat.
  ///
  /// In en, this message translates to:
  /// **'Sets the advertisement map latitude. (decimal degrees)'**
  String get repeater_cliHelpSetLat;

  /// No description provided for @repeater_cliHelpSetLon.
  ///
  /// In en, this message translates to:
  /// **'Sets the advertisement map longitude. (decimal degrees)'**
  String get repeater_cliHelpSetLon;

  /// No description provided for @repeater_cliHelpSetRadio.
  ///
  /// In en, this message translates to:
  /// **'Sets completely new radio params, and saves to preferences. Requires a \"reboot\" command to apply.'**
  String get repeater_cliHelpSetRadio;

  /// No description provided for @repeater_cliHelpSetRxDelay.
  ///
  /// In en, this message translates to:
  /// **'Sets (experimental) base (must be > 1 for effect) for applying slight delay to received packets, based on signal strength/score. Set to 0 to disable.'**
  String get repeater_cliHelpSetRxDelay;

  /// No description provided for @repeater_cliHelpSetTxDelay.
  ///
  /// In en, this message translates to:
  /// **'Sets a factor multiplied with time-on-air for a flood-mode packet and with a randomized slot system, to delay its forwarding. (to decrease likelihood of collisions)'**
  String get repeater_cliHelpSetTxDelay;

  /// No description provided for @repeater_cliHelpSetDirectTxDelay.
  ///
  /// In en, this message translates to:
  /// **'Same as txdelay, but for applying a random delay to the forwarding of direct-mode packets.'**
  String get repeater_cliHelpSetDirectTxDelay;

  /// No description provided for @repeater_cliHelpSetBridgeEnabled.
  ///
  /// In en, this message translates to:
  /// **'Enable/Disable bridge.'**
  String get repeater_cliHelpSetBridgeEnabled;

  /// No description provided for @repeater_cliHelpSetBridgeDelay.
  ///
  /// In en, this message translates to:
  /// **'Set delay before retransmitting packets.'**
  String get repeater_cliHelpSetBridgeDelay;

  /// No description provided for @repeater_cliHelpSetBridgeSource.
  ///
  /// In en, this message translates to:
  /// **'Choose whether the bridge will retransmit received packets or transmitted packets.'**
  String get repeater_cliHelpSetBridgeSource;

  /// No description provided for @repeater_cliHelpSetBridgeBaud.
  ///
  /// In en, this message translates to:
  /// **'Set serial link baudrate for rs232 bridges.'**
  String get repeater_cliHelpSetBridgeBaud;

  /// No description provided for @repeater_cliHelpSetBridgeSecret.
  ///
  /// In en, this message translates to:
  /// **'Set bridge secret for espnow bridges.'**
  String get repeater_cliHelpSetBridgeSecret;

  /// No description provided for @repeater_cliHelpSetAdcMultiplier.
  ///
  /// In en, this message translates to:
  /// **'Sets custom factor to adjust reported battery voltage (only supported on select boards).'**
  String get repeater_cliHelpSetAdcMultiplier;

  /// No description provided for @repeater_cliHelpTempRadio.
  ///
  /// In en, this message translates to:
  /// **'Sets temporary radio params for the given number of minutes, reverting to original radio params afterward. (does NOT save to preferences).'**
  String get repeater_cliHelpTempRadio;

  /// No description provided for @repeater_cliHelpSetPerm.
  ///
  /// In en, this message translates to:
  /// **'Modifies the ACL. Removes matching entry (by pubkey prefix) if \"permissions\" is zero. Adds new entry if pubkey-hex is full length and is not currently in ACL. Updates entry by matching pubkey prefix. Permission bits vary per firmware role, but low 2 bits are: 0 (Guest), 1 (Read only), 2 (Read write), 3 (Admin)'**
  String get repeater_cliHelpSetPerm;

  /// No description provided for @repeater_cliHelpGetBridgeType.
  ///
  /// In en, this message translates to:
  /// **'Gets bridge type none, rs232, espnow'**
  String get repeater_cliHelpGetBridgeType;

  /// No description provided for @repeater_cliHelpLogStart.
  ///
  /// In en, this message translates to:
  /// **'Starts packet logging to file system.'**
  String get repeater_cliHelpLogStart;

  /// No description provided for @repeater_cliHelpLogStop.
  ///
  /// In en, this message translates to:
  /// **'Stops packet logging to file system.'**
  String get repeater_cliHelpLogStop;

  /// No description provided for @repeater_cliHelpLogErase.
  ///
  /// In en, this message translates to:
  /// **'Erases the packet logs from file system.'**
  String get repeater_cliHelpLogErase;

  /// No description provided for @repeater_cliHelpNeighbors.
  ///
  /// In en, this message translates to:
  /// **'Shows a list of other repeater nodes heard via zero-hop adverts. Each line is id-prefix-hex:timestamp:snr-times-4'**
  String get repeater_cliHelpNeighbors;

  /// No description provided for @repeater_cliHelpNeighborRemove.
  ///
  /// In en, this message translates to:
  /// **'Removes first matching entry (by pubkey prefix (hex)), from neighbors list.'**
  String get repeater_cliHelpNeighborRemove;

  /// No description provided for @repeater_cliHelpRegionLoad.
  ///
  /// In en, this message translates to:
  /// **'NOTE: this is a special multi-command invocation. Each subsequent command is a region name (indented with spaces to indicate parent hierarchy, with one space at minimum). Terminated by sending a blank line/command.'**
  String get repeater_cliHelpRegionLoad;

  /// No description provided for @repeater_cliHelpRegionGet.
  ///
  /// In en, this message translates to:
  /// **'Searches for region with given name prefix (or \"*\" for the global scope). Replies with \"-> region-name (parent-name) \'F\'\"'**
  String get repeater_cliHelpRegionGet;

  /// No description provided for @repeater_cliHelpRegionPut.
  ///
  /// In en, this message translates to:
  /// **'Adds or updates a region definition with given name.'**
  String get repeater_cliHelpRegionPut;

  /// No description provided for @repeater_cliHelpRegionRemove.
  ///
  /// In en, this message translates to:
  /// **'Removes a region definition with given name. (must match exactly, and have no child regions)'**
  String get repeater_cliHelpRegionRemove;

  /// No description provided for @repeater_cliHelpRegionAllowf.
  ///
  /// In en, this message translates to:
  /// **'Sets the \'F\'lood permission for the given region. (\'*\' for the global/legacy scope)'**
  String get repeater_cliHelpRegionAllowf;

  /// No description provided for @repeater_cliHelpRegionDenyf.
  ///
  /// In en, this message translates to:
  /// **'Removes the \'F\'lood permission for the given region. (NOTE: at this stage NOT advised to use this on the global/legacy scope!!)'**
  String get repeater_cliHelpRegionDenyf;

  /// No description provided for @repeater_cliHelpRegionHome.
  ///
  /// In en, this message translates to:
  /// **'Replies with the current \'home\' region. (Not applied anywhere yet, reserved for future)'**
  String get repeater_cliHelpRegionHome;

  /// No description provided for @repeater_cliHelpRegionHomeSet.
  ///
  /// In en, this message translates to:
  /// **'Sets the \'home\' region.'**
  String get repeater_cliHelpRegionHomeSet;

  /// No description provided for @repeater_cliHelpRegionSave.
  ///
  /// In en, this message translates to:
  /// **'Persists the region list/map to storage.'**
  String get repeater_cliHelpRegionSave;

  /// No description provided for @repeater_cliHelpGps.
  ///
  /// In en, this message translates to:
  /// **'Gives status of gps. When gps is off, it replies only off, if on it replies with on, status, fix, sat count'**
  String get repeater_cliHelpGps;

  /// No description provided for @repeater_cliHelpGpsOnOff.
  ///
  /// In en, this message translates to:
  /// **'Toggles gps power state.'**
  String get repeater_cliHelpGpsOnOff;

  /// No description provided for @repeater_cliHelpGpsSync.
  ///
  /// In en, this message translates to:
  /// **'Syncs node time with gps clock.'**
  String get repeater_cliHelpGpsSync;

  /// No description provided for @repeater_cliHelpGpsSetLoc.
  ///
  /// In en, this message translates to:
  /// **'Sets node\'s location to gps coordinates and save preferences.'**
  String get repeater_cliHelpGpsSetLoc;

  /// No description provided for @repeater_cliHelpGpsAdvert.
  ///
  /// In en, this message translates to:
  /// **'Gives location advert configuration of the node:\n- none: don\'t include location in adverts\n- share: share gps location (from SensorManager)\n- prefs: advert the location stored in preferences'**
  String get repeater_cliHelpGpsAdvert;

  /// No description provided for @repeater_cliHelpGpsAdvertSet.
  ///
  /// In en, this message translates to:
  /// **'Sets location advert configuration.'**
  String get repeater_cliHelpGpsAdvertSet;

  /// No description provided for @repeater_cliHelpIntro.
  ///
  /// In en, this message translates to:
  /// **'Tap a command to put it in the box, then replace the parts in curly brackets. Tap a get button to read that setting. These are the commands of firmware 1.18; older firmware may not have them all.'**
  String get repeater_cliHelpIntro;

  /// No description provided for @repeater_cliSectionRadio.
  ///
  /// In en, this message translates to:
  /// **'Radio'**
  String get repeater_cliSectionRadio;

  /// No description provided for @repeater_cliSectionPower.
  ///
  /// In en, this message translates to:
  /// **'Power'**
  String get repeater_cliSectionPower;

  /// No description provided for @repeater_cliSectionRegions.
  ///
  /// In en, this message translates to:
  /// **'Regions'**
  String get repeater_cliSectionRegions;

  /// No description provided for @repeater_cliSectionSensors.
  ///
  /// In en, this message translates to:
  /// **'Sensors'**
  String get repeater_cliSectionSensors;

  /// No description provided for @repeater_cliSectionRoom.
  ///
  /// In en, this message translates to:
  /// **'Room Server'**
  String get repeater_cliSectionRoom;

  /// No description provided for @repeater_cliHelpAdvertZeroHop.
  ///
  /// In en, this message translates to:
  /// **'Sends an advert that only radios in direct range hear. Repeaters don\'t pass it on.'**
  String get repeater_cliHelpAdvertZeroHop;

  /// No description provided for @repeater_cliHelpClockSync.
  ///
  /// In en, this message translates to:
  /// **'Sets the device\'s clock to your phone\'s time. The clock can only move forward.'**
  String get repeater_cliHelpClockSync;

  /// No description provided for @repeater_cliHelpTime.
  ///
  /// In en, this message translates to:
  /// **'Sets the clock to a Unix time in seconds. The clock can only move forward.'**
  String get repeater_cliHelpTime;

  /// No description provided for @repeater_cliHelpBoard.
  ///
  /// In en, this message translates to:
  /// **'Shows the board\'s maker and model.'**
  String get repeater_cliHelpBoard;

  /// No description provided for @repeater_cliHelpGetRole.
  ///
  /// In en, this message translates to:
  /// **'Shows the firmware\'s role, such as repeater or room server.'**
  String get repeater_cliHelpGetRole;

  /// No description provided for @repeater_cliHelpGetPublicKey.
  ///
  /// In en, this message translates to:
  /// **'Shows the device\'s public key.'**
  String get repeater_cliHelpGetPublicKey;

  /// No description provided for @repeater_cliHelpClkReboot.
  ///
  /// In en, this message translates to:
  /// **'Sets the clock back to May 2024 and reboots. Use it when the clock is ahead, then run clock sync.'**
  String get repeater_cliHelpClkReboot;

  /// No description provided for @repeater_cliHelpPowerOff.
  ///
  /// In en, this message translates to:
  /// **'Turns the device off until its button is pressed or its power is cycled. shutdown does the same.'**
  String get repeater_cliHelpPowerOff;

  /// No description provided for @repeater_cliHelpStartOta.
  ///
  /// In en, this message translates to:
  /// **'Starts a firmware update over the air, on boards that support it. The reply says how to connect.'**
  String get repeater_cliHelpStartOta;

  /// No description provided for @repeater_cliHelpRoomPost.
  ///
  /// In en, this message translates to:
  /// **'Posts a message in the room from the room server itself.'**
  String get repeater_cliHelpRoomPost;

  /// No description provided for @repeater_cliHelpGetFreq.
  ///
  /// In en, this message translates to:
  /// **'Shows the radio frequency in MHz.'**
  String get repeater_cliHelpGetFreq;

  /// No description provided for @repeater_cliHelpSetTxPower.
  ///
  /// In en, this message translates to:
  /// **'Sets the LoRa transmit power in dBm. It takes effect at once.'**
  String get repeater_cliHelpSetTxPower;

  /// No description provided for @repeater_cliHelpSetDutyCycle.
  ///
  /// In en, this message translates to:
  /// **'Sets the share of time the radio may spend sending, in percent. It\'s the air-time factor in other units.'**
  String get repeater_cliHelpSetDutyCycle;

  /// No description provided for @repeater_cliHelpSetCad.
  ///
  /// In en, this message translates to:
  /// **'Turns channel activity detection on or off: the radio listens for other LoRa signals before it sends.'**
  String get repeater_cliHelpSetCad;

  /// No description provided for @repeater_cliHelpSetRxGain.
  ///
  /// In en, this message translates to:
  /// **'Turns boosted receive gain on or off, on radios that have it.'**
  String get repeater_cliHelpSetRxGain;

  /// No description provided for @repeater_cliHelpSetExtraSf.
  ///
  /// In en, this message translates to:
  /// **'LR2021 radios only: also listens for up to three more spreading factors.'**
  String get repeater_cliHelpSetExtraSf;

  /// No description provided for @repeater_cliHelpSetOwnerInfo.
  ///
  /// In en, this message translates to:
  /// **'Sets the owner details the device gives with its name and version when asked. Use | for a new line.'**
  String get repeater_cliHelpSetOwnerInfo;

  /// No description provided for @repeater_cliHelpSetFloodMaxUnscoped.
  ///
  /// In en, this message translates to:
  /// **'Like flood.max, but for flood packets sent without a region.'**
  String get repeater_cliHelpSetFloodMaxUnscoped;

  /// No description provided for @repeater_cliHelpSetFloodMaxAdvert.
  ///
  /// In en, this message translates to:
  /// **'Like flood.max, but for adverts. The default is 8.'**
  String get repeater_cliHelpSetFloodMaxAdvert;

  /// No description provided for @repeater_cliHelpSetLoopDetect.
  ///
  /// In en, this message translates to:
  /// **'Sets how strictly the repeater drops flood packets that go round in a loop. The default is minimal.'**
  String get repeater_cliHelpSetLoopDetect;

  /// No description provided for @repeater_cliHelpSetPathHashMode.
  ///
  /// In en, this message translates to:
  /// **'Sets how many bytes each hop adds to a packet\'s path: 0 for 1 byte, 1 for 2 bytes, 2 for 3 bytes.'**
  String get repeater_cliHelpSetPathHashMode;

  /// No description provided for @repeater_cliHelpSetPrvKey.
  ///
  /// In en, this message translates to:
  /// **'Replaces the device\'s identity with this private key. Reboot to apply. The old identity is lost unless you saved its key.'**
  String get repeater_cliHelpSetPrvKey;

  /// No description provided for @repeater_cliHelpPower.
  ///
  /// In en, this message translates to:
  /// **'Shows the battery voltage, and whether USB, solar or other external power is connected.'**
  String get repeater_cliHelpPower;

  /// No description provided for @repeater_cliHelpPowerSaving.
  ///
  /// In en, this message translates to:
  /// **'Shows whether power saving is on.'**
  String get repeater_cliHelpPowerSaving;

  /// No description provided for @repeater_cliHelpPowerSavingSet.
  ///
  /// In en, this message translates to:
  /// **'Turns power saving on or off. nRF52 boards start saving at once, ESP32 boards after 2 minutes.'**
  String get repeater_cliHelpPowerSavingSet;

  /// No description provided for @repeater_cliHelpGetPwrmgtSupport.
  ///
  /// In en, this message translates to:
  /// **'Shows whether the board has power management.'**
  String get repeater_cliHelpGetPwrmgtSupport;

  /// No description provided for @repeater_cliHelpGetPwrmgtSource.
  ///
  /// In en, this message translates to:
  /// **'Shows whether the device runs on external power or on its battery.'**
  String get repeater_cliHelpGetPwrmgtSource;

  /// No description provided for @repeater_cliHelpGetPwrmgtBootReason.
  ///
  /// In en, this message translates to:
  /// **'Shows why the device last started and why it last shut down.'**
  String get repeater_cliHelpGetPwrmgtBootReason;

  /// No description provided for @repeater_cliHelpGetPwrmgtBootMv.
  ///
  /// In en, this message translates to:
  /// **'Shows the battery voltage when the device last started.'**
  String get repeater_cliHelpGetPwrmgtBootMv;

  /// No description provided for @repeater_cliHelpGetBootloaderVer.
  ///
  /// In en, this message translates to:
  /// **'Shows the bootloader version, on nRF52 boards.'**
  String get repeater_cliHelpGetBootloaderVer;

  /// No description provided for @repeater_cliHelpDiscoverNeighbors.
  ///
  /// In en, this message translates to:
  /// **'Asks nearby repeaters to answer, to fill the neighbors list.'**
  String get repeater_cliHelpDiscoverNeighbors;

  /// No description provided for @repeater_cliHelpRegions.
  ///
  /// In en, this message translates to:
  /// **'Lists the regions and which ones may flood (F).'**
  String get repeater_cliHelpRegions;

  /// No description provided for @repeater_cliHelpRegionDef.
  ///
  /// In en, this message translates to:
  /// **'Adds regions in one command: each name goes under the one before it. Write name|parent to put the next name under that parent instead.'**
  String get repeater_cliHelpRegionDef;

  /// No description provided for @repeater_cliHelpRegionList.
  ///
  /// In en, this message translates to:
  /// **'Lists the regions that may flood (allowed) or may not (denied).'**
  String get repeater_cliHelpRegionList;

  /// No description provided for @repeater_cliHelpRegionDefault.
  ///
  /// In en, this message translates to:
  /// **'Shows the default region: the one this device\'s own flood packets go out in.'**
  String get repeater_cliHelpRegionDefault;

  /// No description provided for @repeater_cliHelpRegionDefaultSet.
  ///
  /// In en, this message translates to:
  /// **'Sets the default region, or <null> for none. A new name is added as a region. Saved at once.'**
  String get repeater_cliHelpRegionDefaultSet;

  /// No description provided for @repeater_cliHelpGpsDiag.
  ///
  /// In en, this message translates to:
  /// **'Shows GPS details for finding problems.'**
  String get repeater_cliHelpGpsDiag;

  /// No description provided for @repeater_cliHelpSensorList.
  ///
  /// In en, this message translates to:
  /// **'Lists the board\'s sensor settings. Add a number to start further down the list.'**
  String get repeater_cliHelpSensorList;

  /// No description provided for @repeater_cliHelpSensorGet.
  ///
  /// In en, this message translates to:
  /// **'Shows one sensor setting.'**
  String get repeater_cliHelpSensorGet;

  /// No description provided for @repeater_cliHelpSensorSet.
  ///
  /// In en, this message translates to:
  /// **'Changes one sensor setting.'**
  String get repeater_cliHelpSensorSet;

  /// No description provided for @repeater_cliHelpSetBridgeChannel.
  ///
  /// In en, this message translates to:
  /// **'Sets the Wi-Fi channel for ESP-NOW bridges.'**
  String get repeater_cliHelpSetBridgeChannel;

  /// No description provided for @repeater_commandsListTitle.
  ///
  /// In en, this message translates to:
  /// **'Commands List'**
  String get repeater_commandsListTitle;

  /// No description provided for @repeater_commandsListNote.
  ///
  /// In en, this message translates to:
  /// **'NOTE: for the various \"set ...\" commands, there is also a \"get ...\" command.'**
  String get repeater_commandsListNote;

  /// No description provided for @repeater_general.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get repeater_general;

  /// No description provided for @repeater_settingsCategory.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get repeater_settingsCategory;

  /// No description provided for @repeater_bridge.
  ///
  /// In en, this message translates to:
  /// **'Bridge'**
  String get repeater_bridge;

  /// No description provided for @repeater_logging.
  ///
  /// In en, this message translates to:
  /// **'Logging'**
  String get repeater_logging;

  /// No description provided for @repeater_neighborsRepeaterOnly.
  ///
  /// In en, this message translates to:
  /// **'Neighbors (Repeater only)'**
  String get repeater_neighborsRepeaterOnly;

  /// No description provided for @repeater_regionNote.
  ///
  /// In en, this message translates to:
  /// **'Region commands have been introduced to manage region definitions and permissions.'**
  String get repeater_regionNote;

  /// No description provided for @repeater_gpsManagement.
  ///
  /// In en, this message translates to:
  /// **'GPS Management'**
  String get repeater_gpsManagement;

  /// No description provided for @repeater_gpsNote.
  ///
  /// In en, this message translates to:
  /// **'gps command has been introduced to manage location related topics.'**
  String get repeater_gpsNote;

  /// No description provided for @telemetry_requestTimeout.
  ///
  /// In en, this message translates to:
  /// **'Telemetry request timed out.'**
  String get telemetry_requestTimeout;

  /// No description provided for @telemetry_errorLoading.
  ///
  /// In en, this message translates to:
  /// **'Error loading telemetry: {error}'**
  String telemetry_errorLoading(String error);

  /// No description provided for @telemetry_noData.
  ///
  /// In en, this message translates to:
  /// **'No telemetry data available.'**
  String get telemetry_noData;

  /// Above a repeater's telemetry: when it arrived.
  ///
  /// In en, this message translates to:
  /// **'Updated {time}'**
  String telemetry_updated(String time);

  /// Heading over the readings of the repeater itself (telemetry channel 1): its board temperature, current.
  ///
  /// In en, this message translates to:
  /// **'This repeater'**
  String get telemetry_thisRepeater;

  /// Heading over one sensor's readings: a telemetry channel other than 1.
  ///
  /// In en, this message translates to:
  /// **'Sensor {channel}'**
  String telemetry_sensor(int channel);

  /// No description provided for @telemetry_humidityLabel.
  ///
  /// In en, this message translates to:
  /// **'Humidity'**
  String get telemetry_humidityLabel;

  /// No description provided for @telemetry_pressureLabel.
  ///
  /// In en, this message translates to:
  /// **'Pressure'**
  String get telemetry_pressureLabel;

  /// A light sensor's reading, in lux.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get telemetry_lightLabel;

  /// No description provided for @telemetry_batteryLabel.
  ///
  /// In en, this message translates to:
  /// **'Battery'**
  String get telemetry_batteryLabel;

  /// No description provided for @telemetry_voltageLabel.
  ///
  /// In en, this message translates to:
  /// **'Voltage'**
  String get telemetry_voltageLabel;

  /// No description provided for @telemetry_mcuTemperatureLabel.
  ///
  /// In en, this message translates to:
  /// **'MCU Temperature'**
  String get telemetry_mcuTemperatureLabel;

  /// No description provided for @telemetry_temperatureLabel.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get telemetry_temperatureLabel;

  /// No description provided for @telemetry_currentLabel.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get telemetry_currentLabel;

  /// No description provided for @telemetry_voltageValue.
  ///
  /// In en, this message translates to:
  /// **'{volts}V'**
  String telemetry_voltageValue(String volts);

  /// No description provided for @telemetry_currentValue.
  ///
  /// In en, this message translates to:
  /// **'{amps}A'**
  String telemetry_currentValue(String amps);

  /// No description provided for @telemetry_temperatureValue.
  ///
  /// In en, this message translates to:
  /// **'{celsius}°C / {fahrenheit}°F'**
  String telemetry_temperatureValue(String celsius, String fahrenheit);

  /// No description provided for @neighbors_receivedData.
  ///
  /// In en, this message translates to:
  /// **'Received Neighbors Data'**
  String get neighbors_receivedData;

  /// No description provided for @neighbors_requestTimedOut.
  ///
  /// In en, this message translates to:
  /// **'Neighbors request timed out.'**
  String get neighbors_requestTimedOut;

  /// No description provided for @neighbors_errorLoading.
  ///
  /// In en, this message translates to:
  /// **'Error loading neighbors: {error}'**
  String neighbors_errorLoading(String error);

  /// No description provided for @neighbors_repeatersNeighbors.
  ///
  /// In en, this message translates to:
  /// **'Repeaters Neighbors'**
  String get neighbors_repeatersNeighbors;

  /// No description provided for @neighbors_noData.
  ///
  /// In en, this message translates to:
  /// **'No neighbors data available.'**
  String get neighbors_noData;

  /// No description provided for @neighbors_unknownContact.
  ///
  /// In en, this message translates to:
  /// **'Unknown {pubkey}'**
  String neighbors_unknownContact(String pubkey);

  /// No description provided for @neighbors_heardAgo.
  ///
  /// In en, this message translates to:
  /// **'Heard: {time} ago'**
  String neighbors_heardAgo(String time);

  /// No description provided for @channelPath_title.
  ///
  /// In en, this message translates to:
  /// **'Packet Path'**
  String get channelPath_title;

  /// No description provided for @channelPath_viewMap.
  ///
  /// In en, this message translates to:
  /// **'View map'**
  String get channelPath_viewMap;

  /// No description provided for @channelPath_otherObservedPaths.
  ///
  /// In en, this message translates to:
  /// **'Other Observed Paths'**
  String get channelPath_otherObservedPaths;

  /// No description provided for @channelPath_repeaterHops.
  ///
  /// In en, this message translates to:
  /// **'Repeater Hops'**
  String get channelPath_repeaterHops;

  /// No description provided for @channelPath_noHopDetails.
  ///
  /// In en, this message translates to:
  /// **'Hop details are not provided for this packet.'**
  String get channelPath_noHopDetails;

  /// No description provided for @channelPath_messageDetails.
  ///
  /// In en, this message translates to:
  /// **'Message Details'**
  String get channelPath_messageDetails;

  /// No description provided for @channelPath_senderLabel.
  ///
  /// In en, this message translates to:
  /// **'Sender'**
  String get channelPath_senderLabel;

  /// No description provided for @channelPath_timeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get channelPath_timeLabel;

  /// No description provided for @channelPath_repeatsLabel.
  ///
  /// In en, this message translates to:
  /// **'Repeats'**
  String get channelPath_repeatsLabel;

  /// No description provided for @channelPath_pathLabel.
  ///
  /// In en, this message translates to:
  /// **'Path {index}'**
  String channelPath_pathLabel(int index);

  /// No description provided for @channelPath_observedLabel.
  ///
  /// In en, this message translates to:
  /// **'Observed'**
  String get channelPath_observedLabel;

  /// No description provided for @channelPath_observedPathTitle.
  ///
  /// In en, this message translates to:
  /// **'Observed path {index} • {hops}'**
  String channelPath_observedPathTitle(int index, String hops);

  /// No description provided for @channelPath_noLocationData.
  ///
  /// In en, this message translates to:
  /// **'No location data'**
  String get channelPath_noLocationData;

  /// No description provided for @channelPath_unknownPath.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get channelPath_unknownPath;

  /// No description provided for @channelPath_floodPath.
  ///
  /// In en, this message translates to:
  /// **'Flood'**
  String get channelPath_floodPath;

  /// No description provided for @channelPath_directPath.
  ///
  /// In en, this message translates to:
  /// **'Direct'**
  String get channelPath_directPath;

  /// Under the message box of a contact whose phone runs MeshTrax, beside a MeshTrax mark: about how many more characters can be typed before the message no longer fits a MeshTrax message
  ///
  /// In en, this message translates to:
  /// **'{count} left'**
  String chat_meshTraxBytesLeft(int count);

  /// Under the message box of a contact whose phone runs MeshTrax, when the text no longer fits a MeshTrax message and will be sent the radio's standard way
  ///
  /// In en, this message translates to:
  /// **'Too long for MeshTrax: goes as a standard message'**
  String get chat_meshTraxTooLong;

  /// Small button under the message box of a contact whose phone runs MeshTrax, shown when the user has chosen to send them standard messages; tapping it goes back to MeshTrax messages
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get chat_standardMode;

  /// Tooltip of the small MeshTrax button under the message box: tapping it sends standard messages to this contact from now on
  ///
  /// In en, this message translates to:
  /// **'Send standard messages to this contact'**
  String get chat_switchToStandard;

  /// Tooltip of the small Standard button under the message box: tapping it sends MeshTrax messages to this contact again
  ///
  /// In en, this message translates to:
  /// **'Send MeshTrax messages to this contact'**
  String get chat_switchToMeshTrax;

  /// Small line under a sent direct message to a contact on MeshTrax that went the radio's standard way, not as a MeshTrax message
  ///
  /// In en, this message translates to:
  /// **'Standard message'**
  String get chat_sentStandard;

  /// Path line of a DM the app opened from a copy still on its route; hops = the repeaters it still had to pass, e.g. BEEF or AD77,BEEF
  ///
  /// In en, this message translates to:
  /// **'Picked up on its way, {hops} still to go'**
  String channelPath_pickedUpOnItsWay(String hops);

  /// No description provided for @channelPath_observedZeroOf.
  ///
  /// In en, this message translates to:
  /// **'0 of {total} hops'**
  String channelPath_observedZeroOf(int total);

  /// No description provided for @channelPath_observedSomeOf.
  ///
  /// In en, this message translates to:
  /// **'{observed} of {total} hops'**
  String channelPath_observedSomeOf(int observed, int total);

  /// No description provided for @channelPath_mapTitle.
  ///
  /// In en, this message translates to:
  /// **'Path Map'**
  String get channelPath_mapTitle;

  /// No description provided for @channelPath_noRepeaterLocations.
  ///
  /// In en, this message translates to:
  /// **'No repeater locations available for this path.'**
  String get channelPath_noRepeaterLocations;

  /// No description provided for @channelPath_primaryPath.
  ///
  /// In en, this message translates to:
  /// **'Path {index} (Primary)'**
  String channelPath_primaryPath(int index);

  /// No description provided for @channelPath_pathLabelTitle.
  ///
  /// In en, this message translates to:
  /// **'Path'**
  String get channelPath_pathLabelTitle;

  /// No description provided for @channelPath_observedPathHeader.
  ///
  /// In en, this message translates to:
  /// **'Observed Path'**
  String get channelPath_observedPathHeader;

  /// No description provided for @channelPath_selectedPathLabel.
  ///
  /// In en, this message translates to:
  /// **'{label} • {prefixes}'**
  String channelPath_selectedPathLabel(String label, String prefixes);

  /// No description provided for @channelPath_noHopDetailsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No hop details available for this packet.'**
  String get channelPath_noHopDetailsAvailable;

  /// No description provided for @channelPath_unknownRepeater.
  ///
  /// In en, this message translates to:
  /// **'Unknown Repeater'**
  String get channelPath_unknownRepeater;

  /// No description provided for @community_title.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get community_title;

  /// No description provided for @community_create.
  ///
  /// In en, this message translates to:
  /// **'Create Community'**
  String get community_create;

  /// No description provided for @community_createDesc.
  ///
  /// In en, this message translates to:
  /// **'Create a new community and share via QR code.'**
  String get community_createDesc;

  /// No description provided for @community_join.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get community_join;

  /// No description provided for @community_joinTitle.
  ///
  /// In en, this message translates to:
  /// **'Join Community'**
  String get community_joinTitle;

  /// No description provided for @community_joinConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Do you want to join the community \"{name}\"?'**
  String community_joinConfirmation(String name);

  /// No description provided for @community_scanQr.
  ///
  /// In en, this message translates to:
  /// **'Scan Community QR'**
  String get community_scanQr;

  /// No description provided for @community_scanInstructions.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at a community QR code'**
  String get community_scanInstructions;

  /// No description provided for @community_showQr.
  ///
  /// In en, this message translates to:
  /// **'Show QR Code'**
  String get community_showQr;

  /// No description provided for @community_publicChannel.
  ///
  /// In en, this message translates to:
  /// **'Community Public'**
  String get community_publicChannel;

  /// No description provided for @community_hashtagChannel.
  ///
  /// In en, this message translates to:
  /// **'Community Hashtag'**
  String get community_hashtagChannel;

  /// No description provided for @community_name.
  ///
  /// In en, this message translates to:
  /// **'Community Name'**
  String get community_name;

  /// No description provided for @community_enterName.
  ///
  /// In en, this message translates to:
  /// **'Enter community name'**
  String get community_enterName;

  /// No description provided for @community_created.
  ///
  /// In en, this message translates to:
  /// **'Community \"{name}\" created'**
  String community_created(String name);

  /// No description provided for @community_joined.
  ///
  /// In en, this message translates to:
  /// **'Joined community \"{name}\"'**
  String community_joined(String name);

  /// No description provided for @community_qrTitle.
  ///
  /// In en, this message translates to:
  /// **'Share Community'**
  String get community_qrTitle;

  /// No description provided for @community_qrInstructions.
  ///
  /// In en, this message translates to:
  /// **'Scan this QR code to join \"{name}\"'**
  String community_qrInstructions(String name);

  /// No description provided for @community_hashtagPrivacyHint.
  ///
  /// In en, this message translates to:
  /// **'Community hashtag channels are only joinable by members of the community'**
  String get community_hashtagPrivacyHint;

  /// No description provided for @community_invalidQrCode.
  ///
  /// In en, this message translates to:
  /// **'Invalid community QR code'**
  String get community_invalidQrCode;

  /// No description provided for @community_alreadyMember.
  ///
  /// In en, this message translates to:
  /// **'Already a Member'**
  String get community_alreadyMember;

  /// No description provided for @community_alreadyMemberMessage.
  ///
  /// In en, this message translates to:
  /// **'You are already a member of \"{name}\".'**
  String community_alreadyMemberMessage(String name);

  /// No description provided for @community_addPublicChannel.
  ///
  /// In en, this message translates to:
  /// **'Add Community Public Channel'**
  String get community_addPublicChannel;

  /// No description provided for @community_addPublicChannelHint.
  ///
  /// In en, this message translates to:
  /// **'Automatically add the public channel for this community'**
  String get community_addPublicChannelHint;

  /// No description provided for @community_noCommunities.
  ///
  /// In en, this message translates to:
  /// **'No communities joined yet'**
  String get community_noCommunities;

  /// No description provided for @community_scanOrCreate.
  ///
  /// In en, this message translates to:
  /// **'Scan a QR code or create a community to get started'**
  String get community_scanOrCreate;

  /// No description provided for @community_manageCommunities.
  ///
  /// In en, this message translates to:
  /// **'Manage Communities'**
  String get community_manageCommunities;

  /// No description provided for @community_delete.
  ///
  /// In en, this message translates to:
  /// **'Leave Community'**
  String get community_delete;

  /// No description provided for @community_deleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Leave \"{name}\"?'**
  String community_deleteConfirm(String name);

  /// No description provided for @community_deleteChannelsWarning.
  ///
  /// In en, this message translates to:
  /// **'This will also delete {count} channel(s) and their messages.'**
  String community_deleteChannelsWarning(int count);

  /// No description provided for @community_deleted.
  ///
  /// In en, this message translates to:
  /// **'Left community \"{name}\"'**
  String community_deleted(String name);

  /// No description provided for @community_regenerateSecret.
  ///
  /// In en, this message translates to:
  /// **'Regenerate Secret'**
  String get community_regenerateSecret;

  /// No description provided for @community_regenerateSecretConfirm.
  ///
  /// In en, this message translates to:
  /// **'Regenerate the secret key for \"{name}\"? All members will need to scan the new QR code to continue communicating.'**
  String community_regenerateSecretConfirm(String name);

  /// No description provided for @community_regenerate.
  ///
  /// In en, this message translates to:
  /// **'Regenerate'**
  String get community_regenerate;

  /// No description provided for @community_secretRegenerated.
  ///
  /// In en, this message translates to:
  /// **'Secret regenerated for \"{name}\"'**
  String community_secretRegenerated(String name);

  /// No description provided for @community_updateSecret.
  ///
  /// In en, this message translates to:
  /// **'Update Secret'**
  String get community_updateSecret;

  /// No description provided for @community_secretUpdated.
  ///
  /// In en, this message translates to:
  /// **'Secret updated for \"{name}\"'**
  String community_secretUpdated(String name);

  /// No description provided for @community_scanToUpdateSecret.
  ///
  /// In en, this message translates to:
  /// **'Scan the new QR code to update the secret for \"{name}\"'**
  String community_scanToUpdateSecret(String name);

  /// No description provided for @community_addHashtagChannel.
  ///
  /// In en, this message translates to:
  /// **'Add Community Hashtag'**
  String get community_addHashtagChannel;

  /// No description provided for @community_addHashtagChannelDesc.
  ///
  /// In en, this message translates to:
  /// **'Add a hashtag channel for this community'**
  String get community_addHashtagChannelDesc;

  /// No description provided for @community_selectCommunity.
  ///
  /// In en, this message translates to:
  /// **'Select Community'**
  String get community_selectCommunity;

  /// No description provided for @community_regularHashtag.
  ///
  /// In en, this message translates to:
  /// **'Regular Hashtag'**
  String get community_regularHashtag;

  /// No description provided for @community_regularHashtagDesc.
  ///
  /// In en, this message translates to:
  /// **'Public hashtag (anyone can join)'**
  String get community_regularHashtagDesc;

  /// No description provided for @community_communityHashtag.
  ///
  /// In en, this message translates to:
  /// **'Community Hashtag'**
  String get community_communityHashtag;

  /// No description provided for @community_communityHashtagDesc.
  ///
  /// In en, this message translates to:
  /// **'Private to community members'**
  String get community_communityHashtagDesc;

  /// No description provided for @community_forCommunity.
  ///
  /// In en, this message translates to:
  /// **'For {name}'**
  String community_forCommunity(String name);

  /// No description provided for @listFilter_tooltip.
  ///
  /// In en, this message translates to:
  /// **'Filter and sort'**
  String get listFilter_tooltip;

  /// No description provided for @listFilter_sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get listFilter_sortBy;

  /// No description provided for @listFilter_latestMessages.
  ///
  /// In en, this message translates to:
  /// **'Latest messages'**
  String get listFilter_latestMessages;

  /// No description provided for @listFilter_heardRecently.
  ///
  /// In en, this message translates to:
  /// **'Heard recently'**
  String get listFilter_heardRecently;

  /// No description provided for @listFilter_az.
  ///
  /// In en, this message translates to:
  /// **'A-Z'**
  String get listFilter_az;

  /// No description provided for @listFilter_filters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get listFilter_filters;

  /// No description provided for @listFilter_source.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get listFilter_source;

  /// No description provided for @listFilter_saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get listFilter_saved;

  /// No description provided for @listFilter_discovered.
  ///
  /// In en, this message translates to:
  /// **'Discovered'**
  String get listFilter_discovered;

  /// No description provided for @listFilter_all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get listFilter_all;

  /// No description provided for @listFilter_favorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get listFilter_favorites;

  /// No description provided for @listFilter_addToFavorites.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get listFilter_addToFavorites;

  /// No description provided for @listFilter_removeFromFavorites.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get listFilter_removeFromFavorites;

  /// No description provided for @listFilter_users.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get listFilter_users;

  /// No description provided for @listFilter_repeaters.
  ///
  /// In en, this message translates to:
  /// **'Repeaters'**
  String get listFilter_repeaters;

  /// No description provided for @listFilter_roomServers.
  ///
  /// In en, this message translates to:
  /// **'Room servers'**
  String get listFilter_roomServers;

  /// No description provided for @listFilter_unreadOnly.
  ///
  /// In en, this message translates to:
  /// **'Unread only'**
  String get listFilter_unreadOnly;

  /// No description provided for @listFilter_newGroup.
  ///
  /// In en, this message translates to:
  /// **'New group'**
  String get listFilter_newGroup;

  /// No description provided for @pathTrace_you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get pathTrace_you;

  /// No description provided for @pathTrace_failed.
  ///
  /// In en, this message translates to:
  /// **'Path trace failed.'**
  String get pathTrace_failed;

  /// No description provided for @pathTrace_notAvailable.
  ///
  /// In en, this message translates to:
  /// **'Path trace not available.'**
  String get pathTrace_notAvailable;

  /// No description provided for @pathTrace_refreshTooltip.
  ///
  /// In en, this message translates to:
  /// **'Refresh Path Trace.'**
  String get pathTrace_refreshTooltip;

  /// No description provided for @pathTrace_someHopsNoLocation.
  ///
  /// In en, this message translates to:
  /// **'One or more of the hops is missing a location!'**
  String get pathTrace_someHopsNoLocation;

  /// No description provided for @pathTrace_clearTooltip.
  ///
  /// In en, this message translates to:
  /// **'Clear path.'**
  String get pathTrace_clearTooltip;

  /// No description provided for @pathTrace_tapDestination.
  ///
  /// In en, this message translates to:
  /// **'Tap the repeater you want to reach.'**
  String get pathTrace_tapDestination;

  /// No description provided for @pathTrace_pathfinderPicked.
  ///
  /// In en, this message translates to:
  /// **'Pathfinder picked the way. Tap Trace to test it.'**
  String get pathTrace_pathfinderPicked;

  /// No description provided for @pathTrace_pickWay.
  ///
  /// In en, this message translates to:
  /// **'Tap or type the repeaters in order.'**
  String get pathTrace_pickWay;

  /// No description provided for @pathTrace_pickNext.
  ///
  /// In en, this message translates to:
  /// **'Tap or type the next repeater, or tap Trace.'**
  String get pathTrace_pickNext;

  /// No description provided for @pathTrace_noWayToPick.
  ///
  /// In en, this message translates to:
  /// **'Pathfinder knows no way to {name} yet. Tap or type the repeaters in order.'**
  String pathTrace_noWayToPick(String name);

  /// No description provided for @pathTrace_to.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get pathTrace_to;

  /// No description provided for @pathTrace_out.
  ///
  /// In en, this message translates to:
  /// **'Out'**
  String get pathTrace_out;

  /// No description provided for @pathTrace_back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get pathTrace_back;

  /// No description provided for @pathTrace_backIsGuess.
  ///
  /// In en, this message translates to:
  /// **'The same way back: no way back is known yet.'**
  String get pathTrace_backIsGuess;

  /// Read out for the number of a row picking one of Pathfinder's up to three ways out or back for a trace
  ///
  /// In en, this message translates to:
  /// **'Pathfinder\'s way {n}'**
  String pathTrace_pathfinderWay(int n);

  /// Beside one of Pathfinder's ways out or back in a trace: how likely Pathfinder rates a packet getting through by it, as Pathfinder's own screen says it
  ///
  /// In en, this message translates to:
  /// **'{percent}% likely'**
  String pathTrace_likely(int percent);

  /// Under a trace that came back: which of Pathfinder's ways out it went by
  ///
  /// In en, this message translates to:
  /// **'Out by way {n} of {count}'**
  String pathTrace_outByWay(int n, int count);

  /// Under a trace that came back: which of Pathfinder's ways back it came by
  ///
  /// In en, this message translates to:
  /// **'Back by way {n} of {count}'**
  String pathTrace_backByWay(int n, int count);

  /// Button under a trace's answer: back to the list of Pathfinder's ways out and back, to pick others
  ///
  /// In en, this message translates to:
  /// **'Other ways'**
  String get pathTrace_otherWays;

  /// No description provided for @pathTrace_trace.
  ///
  /// In en, this message translates to:
  /// **'Trace'**
  String get pathTrace_trace;

  /// No description provided for @pathTrace_chooseMyself.
  ///
  /// In en, this message translates to:
  /// **'Choose the way myself'**
  String get pathTrace_chooseMyself;

  /// No description provided for @pathTrace_letPathfinder.
  ///
  /// In en, this message translates to:
  /// **'Let Pathfinder choose'**
  String get pathTrace_letPathfinder;

  /// No description provided for @pathTrace_noWayShort.
  ///
  /// In en, this message translates to:
  /// **'Pathfinder knows no way to {name} yet.'**
  String pathTrace_noWayShort(String name);

  /// No description provided for @customPath_to.
  ///
  /// In en, this message translates to:
  /// **'To {name}'**
  String customPath_to(String name);

  /// No description provided for @customPath_full.
  ///
  /// In en, this message translates to:
  /// **'A path holds at most {n} repeaters.'**
  String customPath_full(int n);

  /// No description provided for @repeaterBox_label.
  ///
  /// In en, this message translates to:
  /// **'Add by code or name'**
  String get repeaterBox_label;

  /// No description provided for @repeaterBox_codeLength.
  ///
  /// In en, this message translates to:
  /// **'Each code is {chars} characters.'**
  String repeaterBox_codeLength(int chars);

  /// No description provided for @repeaterBox_noSuchName.
  ///
  /// In en, this message translates to:
  /// **'No repeater has that name.'**
  String get repeaterBox_noSuchName;

  /// No description provided for @repeaterBox_codeUnknown.
  ///
  /// In en, this message translates to:
  /// **'No contact has {code}. + adds it all the same.'**
  String repeaterBox_codeUnknown(String code);

  /// No description provided for @pathTrace_backSameWay.
  ///
  /// In en, this message translates to:
  /// **'Come back the same way'**
  String get pathTrace_backSameWay;

  /// No description provided for @pathTrace_levelStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get pathTrace_levelStrong;

  /// No description provided for @pathTrace_levelGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get pathTrace_levelGood;

  /// No description provided for @pathTrace_levelFair.
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get pathTrace_levelFair;

  /// No description provided for @pathTrace_levelWeak.
  ///
  /// In en, this message translates to:
  /// **'Weak'**
  String get pathTrace_levelWeak;

  /// No description provided for @pathTrace_levelVeryWeak.
  ///
  /// In en, this message translates to:
  /// **'Poor'**
  String get pathTrace_levelVeryWeak;

  /// No description provided for @pathTrace_waiting.
  ///
  /// In en, this message translates to:
  /// **'Sent. Waiting for it to come back.'**
  String get pathTrace_waiting;

  /// No description provided for @pathTrace_notSent.
  ///
  /// In en, this message translates to:
  /// **'Not sent'**
  String get pathTrace_notSent;

  /// No description provided for @pathTrace_showOnMap.
  ///
  /// In en, this message translates to:
  /// **'Show on map'**
  String get pathTrace_showOnMap;

  /// No description provided for @repeaterPing_pinging.
  ///
  /// In en, this message translates to:
  /// **'Pinging…'**
  String get repeaterPing_pinging;

  /// No description provided for @repeaterPing_again.
  ///
  /// In en, this message translates to:
  /// **'Ping again'**
  String get repeaterPing_again;

  /// No description provided for @pathTrace_notSentWidth.
  ///
  /// In en, this message translates to:
  /// **'A trace needs 1-byte or 2-byte repeater codes. This way is written in {width}-byte codes.'**
  String pathTrace_notSentWidth(int width);

  /// No description provided for @pathTrace_notSentRefused.
  ///
  /// In en, this message translates to:
  /// **'The radio did not take the trace.'**
  String get pathTrace_notSentRefused;

  /// No description provided for @pathTrace_notSentOffline.
  ///
  /// In en, this message translates to:
  /// **'Not connected to the radio.'**
  String get pathTrace_notSentOffline;

  /// No description provided for @pathTrace_tracing.
  ///
  /// In en, this message translates to:
  /// **'Tracing…'**
  String get pathTrace_tracing;

  /// No description provided for @pathTrace_tryOf.
  ///
  /// In en, this message translates to:
  /// **'Try {n} of {total}'**
  String pathTrace_tryOf(int n, int total);

  /// No description provided for @pathTrace_tryingAgain.
  ///
  /// In en, this message translates to:
  /// **'Trying again'**
  String get pathTrace_tryingAgain;

  /// No description provided for @pathTrace_noAnswerSoFar.
  ///
  /// In en, this message translates to:
  /// **'No answer yet. A trace is sent once at each repeater, so one busy moment loses it.'**
  String get pathTrace_noAnswerSoFar;

  /// No description provided for @pathTrace_reached.
  ///
  /// In en, this message translates to:
  /// **'Reached'**
  String get pathTrace_reached;

  /// No description provided for @pathTrace_noAnswer.
  ///
  /// In en, this message translates to:
  /// **'No answer'**
  String get pathTrace_noAnswer;

  /// No description provided for @pathTrace_tookFirstTry.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s · first try'**
  String pathTrace_tookFirstTry(String seconds);

  /// No description provided for @pathTrace_tookTry.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s · try {n}'**
  String pathTrace_tookTry(String seconds, int n);

  /// No description provided for @pathTrace_cameLate.
  ///
  /// In en, this message translates to:
  /// **'It came back after the tries were given up.'**
  String get pathTrace_cameLate;

  /// No description provided for @pathTrace_triesCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{1 try} other{{n} tries}}'**
  String pathTrace_triesCount(int n);

  /// No description provided for @pathTrace_thereAndBack.
  ///
  /// In en, this message translates to:
  /// **'There and back.'**
  String get pathTrace_thereAndBack;

  /// No description provided for @pathTrace_weakestLink.
  ///
  /// In en, this message translates to:
  /// **'The weakest link is {from} to {to}.'**
  String pathTrace_weakestLink(String from, String to);

  /// No description provided for @pathTrace_didNotComeBack.
  ///
  /// In en, this message translates to:
  /// **'The trace did not come back.'**
  String get pathTrace_didNotComeBack;

  /// No description provided for @pathTrace_didNotComeBackEither.
  ///
  /// In en, this message translates to:
  /// **'The trace did not come back, by Pathfinder’s next best way either.'**
  String get pathTrace_didNotComeBackEither;

  /// No description provided for @pathTrace_again.
  ///
  /// In en, this message translates to:
  /// **'Trace again'**
  String get pathTrace_again;

  /// No description provided for @pathTrace_changeWay.
  ///
  /// In en, this message translates to:
  /// **'Change the way'**
  String get pathTrace_changeWay;

  /// No description provided for @contacts_pathTrace.
  ///
  /// In en, this message translates to:
  /// **'Path Trace'**
  String get contacts_pathTrace;

  /// No description provided for @contacts_ping.
  ///
  /// In en, this message translates to:
  /// **'Ping'**
  String get contacts_ping;

  /// No description provided for @contacts_showOnMap.
  ///
  /// In en, this message translates to:
  /// **'Show on map'**
  String get contacts_showOnMap;

  /// No description provided for @contacts_repeaterPathTrace.
  ///
  /// In en, this message translates to:
  /// **'Path trace to repeater'**
  String get contacts_repeaterPathTrace;

  /// No description provided for @contacts_repeaterPing.
  ///
  /// In en, this message translates to:
  /// **'Ping repeater'**
  String get contacts_repeaterPing;

  /// No description provided for @contacts_roomPathTrace.
  ///
  /// In en, this message translates to:
  /// **'Path trace to room server'**
  String get contacts_roomPathTrace;

  /// No description provided for @contacts_roomPing.
  ///
  /// In en, this message translates to:
  /// **'Ping room server'**
  String get contacts_roomPing;

  /// No description provided for @contacts_chatTraceRoute.
  ///
  /// In en, this message translates to:
  /// **'Path trace route'**
  String get contacts_chatTraceRoute;

  /// No description provided for @contacts_pathTraceTo.
  ///
  /// In en, this message translates to:
  /// **'Trace route to {name}'**
  String contacts_pathTraceTo(String name);

  /// No description provided for @contacts_clipboardEmpty.
  ///
  /// In en, this message translates to:
  /// **'Clipboard is empty.'**
  String get contacts_clipboardEmpty;

  /// No description provided for @contacts_invalidAdvertFormat.
  ///
  /// In en, this message translates to:
  /// **'Invalid contact data'**
  String get contacts_invalidAdvertFormat;

  /// No description provided for @contacts_contactImported.
  ///
  /// In en, this message translates to:
  /// **'Contact has been imported.'**
  String get contacts_contactImported;

  /// No description provided for @contacts_contactImportFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to import contact.'**
  String get contacts_contactImportFailed;

  /// No description provided for @contacts_alreadyInContacts.
  ///
  /// In en, this message translates to:
  /// **'{name} is already in your contacts.'**
  String contacts_alreadyInContacts(String name);

  /// No description provided for @contacts_zeroHopAdvert.
  ///
  /// In en, this message translates to:
  /// **'Zero Hop Advert'**
  String get contacts_zeroHopAdvert;

  /// No description provided for @contacts_floodAdvert.
  ///
  /// In en, this message translates to:
  /// **'Flood Advert'**
  String get contacts_floodAdvert;

  /// No description provided for @contacts_copyAdvertToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copy Advert to Clipboard'**
  String get contacts_copyAdvertToClipboard;

  /// No description provided for @contacts_addContactFromClipboard.
  ///
  /// In en, this message translates to:
  /// **'Add Contact from Clipboard'**
  String get contacts_addContactFromClipboard;

  /// No description provided for @contacts_ShareContactZeroHop.
  ///
  /// In en, this message translates to:
  /// **'Share contact by advert'**
  String get contacts_ShareContactZeroHop;

  /// No description provided for @contacts_shareByAdvertFailed.
  ///
  /// In en, this message translates to:
  /// **'The radio could not share this contact. It has to hear the contact\'s advert first.'**
  String get contacts_shareByAdvertFailed;

  /// No description provided for @contacts_zeroHopContactAdvertSent.
  ///
  /// In en, this message translates to:
  /// **'Sent contact by advert.'**
  String get contacts_zeroHopContactAdvertSent;

  /// No description provided for @contacts_zeroHopContactAdvertFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to send contact.'**
  String get contacts_zeroHopContactAdvertFailed;

  /// No description provided for @contacts_contactAdvertCopyFailed.
  ///
  /// In en, this message translates to:
  /// **'Copying advert to Clipboard failed.'**
  String get contacts_contactAdvertCopyFailed;

  /// No description provided for @contacts_addContact.
  ///
  /// In en, this message translates to:
  /// **'Add Contact'**
  String get contacts_addContact;

  /// No description provided for @notification_activityTitle.
  ///
  /// In en, this message translates to:
  /// **'MeshCore Activity'**
  String get notification_activityTitle;

  /// No description provided for @notification_messagesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{message} other{messages}}'**
  String notification_messagesCount(int count);

  /// No description provided for @notification_channelMessagesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{channel message} other{channel messages}}'**
  String notification_channelMessagesCount(int count);

  /// No description provided for @notification_newNodesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{new node} other{new nodes}}'**
  String notification_newNodesCount(int count);

  /// No description provided for @notification_newTypeDiscovered.
  ///
  /// In en, this message translates to:
  /// **'New {contactType} discovered'**
  String notification_newTypeDiscovered(String contactType);

  /// No description provided for @notification_receivedNewMessage.
  ///
  /// In en, this message translates to:
  /// **'Received new message'**
  String get notification_receivedNewMessage;

  /// No description provided for @settings_gpxExportRepeaters.
  ///
  /// In en, this message translates to:
  /// **'Export repeaters / room server to GPX'**
  String get settings_gpxExportRepeaters;

  /// No description provided for @settings_gpxExportRepeatersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Exports repeaters / roomserver with a location to GPX file.'**
  String get settings_gpxExportRepeatersSubtitle;

  /// No description provided for @settings_gpxExportContacts.
  ///
  /// In en, this message translates to:
  /// **'Export companions to GPX'**
  String get settings_gpxExportContacts;

  /// No description provided for @settings_gpxExportContactsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Exports companions with a location to GPX file.'**
  String get settings_gpxExportContactsSubtitle;

  /// No description provided for @settings_gpxExportAll.
  ///
  /// In en, this message translates to:
  /// **'Export all contacts to GPX'**
  String get settings_gpxExportAll;

  /// No description provided for @settings_gpxExportAllSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Exports all contacts with a location to GPX file.'**
  String get settings_gpxExportAllSubtitle;

  /// No description provided for @settings_gpxExportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Successfully exported GPX file.'**
  String get settings_gpxExportSuccess;

  /// No description provided for @settings_gpxExportNoContacts.
  ///
  /// In en, this message translates to:
  /// **'No contacts to export.'**
  String get settings_gpxExportNoContacts;

  /// No description provided for @settings_gpxExportNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Not supported on your device/OS'**
  String get settings_gpxExportNotAvailable;

  /// No description provided for @settings_gpxExportError.
  ///
  /// In en, this message translates to:
  /// **'There was an error when exporting.'**
  String get settings_gpxExportError;

  /// No description provided for @settings_gpxExportRepeatersRoom.
  ///
  /// In en, this message translates to:
  /// **'Repeater & room server locations'**
  String get settings_gpxExportRepeatersRoom;

  /// No description provided for @settings_gpxExportChat.
  ///
  /// In en, this message translates to:
  /// **'Companion locations'**
  String get settings_gpxExportChat;

  /// No description provided for @settings_gpxExportAllContacts.
  ///
  /// In en, this message translates to:
  /// **'All contacts locations'**
  String get settings_gpxExportAllContacts;

  /// No description provided for @settings_gpxExportShareText.
  ///
  /// In en, this message translates to:
  /// **'Map data exported from MeshTrax'**
  String get settings_gpxExportShareText;

  /// No description provided for @settings_gpxExportShareSubject.
  ///
  /// In en, this message translates to:
  /// **'MeshTrax GPX map data export'**
  String get settings_gpxExportShareSubject;

  /// No description provided for @snrIndicator_nearByRepeaters.
  ///
  /// In en, this message translates to:
  /// **'Nearby Repeaters'**
  String get snrIndicator_nearByRepeaters;

  /// No description provided for @channelLoad_title.
  ///
  /// In en, this message translates to:
  /// **'Channel load at this radio'**
  String get channelLoad_title;

  /// No description provided for @channelLoad_measuring.
  ///
  /// In en, this message translates to:
  /// **'Measuring, about 2 minutes...'**
  String get channelLoad_measuring;

  /// No description provided for @channelLoad_figure.
  ///
  /// In en, this message translates to:
  /// **'{busy}% busy · {errors}% errors'**
  String channelLoad_figure(int busy, int errors);

  /// No description provided for @channelLoad_minutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String channelLoad_minutes(int minutes);

  /// No description provided for @nearbyHelp_tooltip.
  ///
  /// In en, this message translates to:
  /// **'About this list'**
  String get nearbyHelp_tooltip;

  /// No description provided for @nearbyHelp_intro.
  ///
  /// In en, this message translates to:
  /// **'The repeaters your radio hears directly, and which of them can hear you. Your messages enter the mesh through one of these.'**
  String get nearbyHelp_intro;

  /// No description provided for @nearbyHelp_discoverHead.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get nearbyHelp_discoverHead;

  /// No description provided for @nearbyHelp_discover.
  ///
  /// In en, this message translates to:
  /// **'Asks every repeater in range to answer. The ones that answer can hear you right now. A repeater answers at most 4 times every 2 minutes.'**
  String get nearbyHelp_discover;

  /// No description provided for @nearbyHelp_listHead.
  ///
  /// In en, this message translates to:
  /// **'The list'**
  String get nearbyHelp_listHead;

  /// No description provided for @nearbyHelp_answered.
  ///
  /// In en, this message translates to:
  /// **'Answered the latest Discover: it hears you.'**
  String get nearbyHelp_answered;

  /// No description provided for @nearbyHelp_answeredBefore.
  ///
  /// In en, this message translates to:
  /// **'Answered an earlier Discover, not the latest.'**
  String get nearbyHelp_answeredBefore;

  /// No description provided for @nearbyHelp_heardOnly.
  ///
  /// In en, this message translates to:
  /// **'Heard only: your radio hears it, but it has not answered.'**
  String get nearbyHelp_heardOnly;

  /// No description provided for @nearbyHelp_shared.
  ///
  /// In en, this message translates to:
  /// **'Heard by a short code several contacts share. The name in italics is the nearest of them. Tap the row to see them all.'**
  String get nearbyHelp_shared;

  /// No description provided for @nearbyHelp_location.
  ///
  /// In en, this message translates to:
  /// **'Its location is known.'**
  String get nearbyHelp_location;

  /// No description provided for @nearbyHelp_regions.
  ///
  /// In en, this message translates to:
  /// **'The regions it carries, asked after a Discover you start.'**
  String get nearbyHelp_regions;

  /// No description provided for @nearbyHelp_up.
  ///
  /// In en, this message translates to:
  /// **'Up: how well it heard you. SNR in dB, higher is better.'**
  String get nearbyHelp_up;

  /// No description provided for @nearbyHelp_down.
  ///
  /// In en, this message translates to:
  /// **'Down: how well you hear it. SNR in dB, higher is better.'**
  String get nearbyHelp_down;

  /// No description provided for @nearbyHelp_tap.
  ///
  /// In en, this message translates to:
  /// **'Tap a repeater to log in to it.'**
  String get nearbyHelp_tap;

  /// No description provided for @channelLoad_helpTitle.
  ///
  /// In en, this message translates to:
  /// **'Channel load'**
  String get channelLoad_helpTitle;

  /// No description provided for @channelLoad_helpBusy.
  ///
  /// In en, this message translates to:
  /// **'Busy is how much of the time this radio hears the channel in use.'**
  String get channelLoad_helpBusy;

  /// No description provided for @channelLoad_helpTick.
  ///
  /// In en, this message translates to:
  /// **'The bar shows the last 5 minutes. The tick across it shows the last hour.'**
  String get channelLoad_helpTick;

  /// No description provided for @channelLoad_helpLimit.
  ///
  /// In en, this message translates to:
  /// **'Radios on a mesh do not take turns, so packets start to collide long before the channel is full. Over 25% the mesh slows down. Over 40% many messages are lost.'**
  String get channelLoad_helpLimit;

  /// No description provided for @channelLoad_helpErrors.
  ///
  /// In en, this message translates to:
  /// **'Errors are packets this radio heard but could not read, mostly from collisions or weak signals.'**
  String get channelLoad_helpErrors;

  /// No description provided for @channelLoad_helpHere.
  ///
  /// In en, this message translates to:
  /// **'All of this is the view from your companion radio, where it is now. Location matters: move it and the list and the load change. A repeater on a hill hears more of the mesh and may be much busier.'**
  String get channelLoad_helpHere;

  /// No description provided for @snrIndicator_lastSeen.
  ///
  /// In en, this message translates to:
  /// **'Last seen'**
  String get snrIndicator_lastSeen;

  /// No description provided for @contactsSettings_title.
  ///
  /// In en, this message translates to:
  /// **'Contacts settings'**
  String get contactsSettings_title;

  /// No description provided for @contactsSettings_autoAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Automatic Discovery'**
  String get contactsSettings_autoAddTitle;

  /// No description provided for @contactsSettings_otherTitle.
  ///
  /// In en, this message translates to:
  /// **'Other contact related settings'**
  String get contactsSettings_otherTitle;

  /// No description provided for @contactsSettings_autoAddUsersTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-add users'**
  String get contactsSettings_autoAddUsersTitle;

  /// No description provided for @contactsSettings_autoAddUsersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Allow the companion to automatically add discovered users.'**
  String get contactsSettings_autoAddUsersSubtitle;

  /// No description provided for @contactsSettings_autoAddRepeatersTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-add repeaters'**
  String get contactsSettings_autoAddRepeatersTitle;

  /// No description provided for @contactsSettings_autoAddRepeatersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Allow the companion to automatically add discovered repeaters.'**
  String get contactsSettings_autoAddRepeatersSubtitle;

  /// No description provided for @contactsSettings_autoAddRoomServersTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-add room servers'**
  String get contactsSettings_autoAddRoomServersTitle;

  /// No description provided for @contactsSettings_autoAddRoomServersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Allow the companion to automatically add discovered room servers.'**
  String get contactsSettings_autoAddRoomServersSubtitle;

  /// No description provided for @contactsSettings_autoAddSensorsTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-add sensors'**
  String get contactsSettings_autoAddSensorsTitle;

  /// No description provided for @contactsSettings_autoAddSensorsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Allow the companion to automatically add discovered sensors.'**
  String get contactsSettings_autoAddSensorsSubtitle;

  /// No description provided for @contactsSettings_overwriteOldestTitle.
  ///
  /// In en, this message translates to:
  /// **'Overwrite Oldest'**
  String get contactsSettings_overwriteOldestTitle;

  /// No description provided for @contactsSettings_overwriteOldestSubtitle.
  ///
  /// In en, this message translates to:
  /// **'When the contact list is full, the oldest non-favorited contact will be replaced.'**
  String get contactsSettings_overwriteOldestSubtitle;

  /// No description provided for @discoveredContacts_Title.
  ///
  /// In en, this message translates to:
  /// **'Discovered Contacts'**
  String get discoveredContacts_Title;

  /// No description provided for @discoveredContacts_noMatching.
  ///
  /// In en, this message translates to:
  /// **'No matching contacts'**
  String get discoveredContacts_noMatching;

  /// No description provided for @listFilter_searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search...'**
  String get listFilter_searchHint;

  /// No description provided for @discoveredContacts_searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search discovered contacts'**
  String get discoveredContacts_searchHint;

  /// No description provided for @discoveredContacts_contactAdded.
  ///
  /// In en, this message translates to:
  /// **'Contact added'**
  String get discoveredContacts_contactAdded;

  /// No description provided for @discoveredContacts_addContact.
  ///
  /// In en, this message translates to:
  /// **'Add Contact'**
  String get discoveredContacts_addContact;

  /// No description provided for @discoveredContacts_deleteContact.
  ///
  /// In en, this message translates to:
  /// **'Delete Discovered Contact'**
  String get discoveredContacts_deleteContact;

  /// No description provided for @discoveredContacts_deleteContactAll.
  ///
  /// In en, this message translates to:
  /// **'Delete Discovered Contacts'**
  String get discoveredContacts_deleteContactAll;

  /// No description provided for @discoveredContacts_deleteContactAllContent.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete all discovered contacts?'**
  String get discoveredContacts_deleteContactAllContent;

  /// No description provided for @chat_sendCooldown.
  ///
  /// In en, this message translates to:
  /// **'Please wait a moment before sending again.'**
  String get chat_sendCooldown;

  /// No description provided for @chat_notConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected to a radio. Message not sent.'**
  String get chat_notConnected;

  /// No description provided for @appSettings_jumpToOldestUnread.
  ///
  /// In en, this message translates to:
  /// **'Jump to oldest unread'**
  String get appSettings_jumpToOldestUnread;

  /// No description provided for @appSettings_jumpToOldestUnreadSubtitle.
  ///
  /// In en, this message translates to:
  /// **'When opening a chat with unread messages, scroll to the first unread instead of the latest.'**
  String get appSettings_jumpToOldestUnreadSubtitle;

  /// No description provided for @appSettings_languageHu.
  ///
  /// In en, this message translates to:
  /// **'Hungarian'**
  String get appSettings_languageHu;

  /// No description provided for @appSettings_languageJa.
  ///
  /// In en, this message translates to:
  /// **'Japanese'**
  String get appSettings_languageJa;

  /// No description provided for @appSettings_languageKo.
  ///
  /// In en, this message translates to:
  /// **'Korean'**
  String get appSettings_languageKo;

  /// No description provided for @radioStats_screenTitle.
  ///
  /// In en, this message translates to:
  /// **'Radio stats'**
  String get radioStats_screenTitle;

  /// No description provided for @radioStats_notConnected.
  ///
  /// In en, this message translates to:
  /// **'Connect to a device to view radio statistics.'**
  String get radioStats_notConnected;

  /// No description provided for @radioStats_firmwareTooOld.
  ///
  /// In en, this message translates to:
  /// **'Radio statistics require companion firmware v8 or newer.'**
  String get radioStats_firmwareTooOld;

  /// No description provided for @radioStats_waiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for data…'**
  String get radioStats_waiting;

  /// No description provided for @radioStats_noiseFloor.
  ///
  /// In en, this message translates to:
  /// **'Noise floor: {noiseDbm} dBm'**
  String radioStats_noiseFloor(int noiseDbm);

  /// No description provided for @radioStats_lastRssi.
  ///
  /// In en, this message translates to:
  /// **'Last RSSI: {rssiDbm} dBm'**
  String radioStats_lastRssi(int rssiDbm);

  /// No description provided for @radioStats_lastSnr.
  ///
  /// In en, this message translates to:
  /// **'Last SNR: {snr} dB'**
  String radioStats_lastSnr(String snr);

  /// No description provided for @radioStats_txAir.
  ///
  /// In en, this message translates to:
  /// **'TX airtime (total): {seconds} s'**
  String radioStats_txAir(int seconds);

  /// No description provided for @radioStats_rxAir.
  ///
  /// In en, this message translates to:
  /// **'RX airtime (total): {seconds} s'**
  String radioStats_rxAir(int seconds);

  /// No description provided for @radioStats_chartCaption.
  ///
  /// In en, this message translates to:
  /// **'Noise floor (dBm) over recent samples.'**
  String get radioStats_chartCaption;

  /// No description provided for @radioStats_stripNoise.
  ///
  /// In en, this message translates to:
  /// **'Noise floor: {noiseDbm} dBm'**
  String radioStats_stripNoise(int noiseDbm);

  /// No description provided for @radioStats_stripWaiting.
  ///
  /// In en, this message translates to:
  /// **'Fetching radio stats…'**
  String get radioStats_stripWaiting;

  /// No description provided for @radioStats_settingsTile.
  ///
  /// In en, this message translates to:
  /// **'Radio stats'**
  String get radioStats_settingsTile;

  /// No description provided for @radioStats_settingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Noise floor, RSSI, SNR, and airtime'**
  String get radioStats_settingsSubtitle;

  /// No description provided for @translation_title.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get translation_title;

  /// No description provided for @translation_enableTitle.
  ///
  /// In en, this message translates to:
  /// **'Enable translation'**
  String get translation_enableTitle;

  /// No description provided for @translation_enableSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Translate incoming messages and allow pre-send translation.'**
  String get translation_enableSubtitle;

  /// No description provided for @translation_composerTitle.
  ///
  /// In en, this message translates to:
  /// **'Translate before sending'**
  String get translation_composerTitle;

  /// No description provided for @translation_composerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Controls the default state of the composer translation icon.'**
  String get translation_composerSubtitle;

  /// No description provided for @translation_targetLanguage.
  ///
  /// In en, this message translates to:
  /// **'Target language'**
  String get translation_targetLanguage;

  /// No description provided for @translation_useAppLanguage.
  ///
  /// In en, this message translates to:
  /// **'Use app language'**
  String get translation_useAppLanguage;

  /// No description provided for @translation_downloadedModelLabel.
  ///
  /// In en, this message translates to:
  /// **'Downloaded model'**
  String get translation_downloadedModelLabel;

  /// No description provided for @translation_presetModelLabel.
  ///
  /// In en, this message translates to:
  /// **'Preset Hugging Face model'**
  String get translation_presetModelLabel;

  /// No description provided for @translation_manualUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'Manual model URL'**
  String get translation_manualUrlLabel;

  /// No description provided for @translation_downloadModel.
  ///
  /// In en, this message translates to:
  /// **'Download model'**
  String get translation_downloadModel;

  /// No description provided for @translation_downloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading...'**
  String get translation_downloading;

  /// No description provided for @translation_working.
  ///
  /// In en, this message translates to:
  /// **'Working...'**
  String get translation_working;

  /// No description provided for @translation_stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get translation_stop;

  /// No description provided for @translation_mergingChunks.
  ///
  /// In en, this message translates to:
  /// **'Merging downloaded chunks into final file...'**
  String get translation_mergingChunks;

  /// No description provided for @translation_downloadedModels.
  ///
  /// In en, this message translates to:
  /// **'Downloaded models'**
  String get translation_downloadedModels;

  /// No description provided for @translation_deleteModel.
  ///
  /// In en, this message translates to:
  /// **'Delete model'**
  String get translation_deleteModel;

  /// No description provided for @translation_modelDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Translation model downloaded.'**
  String get translation_modelDownloaded;

  /// No description provided for @translation_downloadStopped.
  ///
  /// In en, this message translates to:
  /// **'Download stopped.'**
  String get translation_downloadStopped;

  /// No description provided for @translation_downloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed: {error}'**
  String translation_downloadFailed(String error);

  /// No description provided for @translation_enterUrlFirst.
  ///
  /// In en, this message translates to:
  /// **'Enter a model URL first.'**
  String get translation_enterUrlFirst;

  /// No description provided for @scanner_linuxPairingShowPin.
  ///
  /// In en, this message translates to:
  /// **'Show PIN'**
  String get scanner_linuxPairingShowPin;

  /// No description provided for @scanner_linuxPairingHidePin.
  ///
  /// In en, this message translates to:
  /// **'Hide PIN'**
  String get scanner_linuxPairingHidePin;

  /// No description provided for @scanner_linuxPairingPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth Pairing PIN'**
  String get scanner_linuxPairingPinTitle;

  /// No description provided for @scanner_linuxPairingPinPrompt.
  ///
  /// In en, this message translates to:
  /// **'Enter PIN for {deviceName} (leave blank if none).'**
  String scanner_linuxPairingPinPrompt(String deviceName);

  /// No description provided for @translation_messageTranslation.
  ///
  /// In en, this message translates to:
  /// **'Message translation'**
  String get translation_messageTranslation;

  /// No description provided for @translation_translateBeforeSending.
  ///
  /// In en, this message translates to:
  /// **'Translate before sending'**
  String get translation_translateBeforeSending;

  /// No description provided for @translation_composerEnabledHint.
  ///
  /// In en, this message translates to:
  /// **'Messages will be translated before send.'**
  String get translation_composerEnabledHint;

  /// No description provided for @translation_composerDisabledHint.
  ///
  /// In en, this message translates to:
  /// **'Send messages in the original typed language.'**
  String get translation_composerDisabledHint;

  /// No description provided for @translation_translateTo.
  ///
  /// In en, this message translates to:
  /// **'Translate to {language}'**
  String translation_translateTo(String language);

  /// No description provided for @translation_translationOptions.
  ///
  /// In en, this message translates to:
  /// **'Translation options'**
  String get translation_translationOptions;

  /// No description provided for @translation_systemLanguage.
  ///
  /// In en, this message translates to:
  /// **'System language'**
  String get translation_systemLanguage;

  /// No description provided for @routing_title.
  ///
  /// In en, this message translates to:
  /// **'Routing'**
  String get routing_title;

  /// No description provided for @routing_route.
  ///
  /// In en, this message translates to:
  /// **'Stored path: {route}'**
  String routing_route(String route);

  /// No description provided for @routing_noRoute.
  ///
  /// In en, this message translates to:
  /// **'none yet — the next message floods and learns one'**
  String get routing_noRoute;

  /// No description provided for @routing_noRoutePathfinder.
  ///
  /// In en, this message translates to:
  /// **'none stored'**
  String get routing_noRoutePathfinder;

  /// No description provided for @routing_auto.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get routing_auto;

  /// No description provided for @routing_autoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use the radio\'s stored path. Recommended.'**
  String get routing_autoSubtitle;

  /// No description provided for @routing_pathfinderOn.
  ///
  /// In en, this message translates to:
  /// **'Pathfinder on: tries learned routes first'**
  String get routing_pathfinderOn;

  /// No description provided for @routing_flood.
  ///
  /// In en, this message translates to:
  /// **'Always flood'**
  String get routing_flood;

  /// No description provided for @routing_floodSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Every message goes to the whole mesh'**
  String get routing_floodSubtitle;

  /// No description provided for @routing_custom.
  ///
  /// In en, this message translates to:
  /// **'Custom path'**
  String get routing_custom;

  /// No description provided for @routing_customSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the repeaters yourself'**
  String get routing_customSubtitle;

  /// No description provided for @routing_forget.
  ///
  /// In en, this message translates to:
  /// **'Reset path'**
  String get routing_forget;

  /// No description provided for @routing_forgetDone.
  ///
  /// In en, this message translates to:
  /// **'Path reset. The next message floods and learns a fresh one.'**
  String get routing_forgetDone;

  /// No description provided for @routing_forgetDonePathfinder.
  ///
  /// In en, this message translates to:
  /// **'Path reset.'**
  String get routing_forgetDonePathfinder;

  /// No description provided for @routing_pathfinder.
  ///
  /// In en, this message translates to:
  /// **'What Pathfinder knows'**
  String get routing_pathfinder;

  /// No description provided for @routing_pathfinderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Repeaters that hear you and them, and learned routes there and back'**
  String get routing_pathfinderSubtitle;

  /// No description provided for @path_direct.
  ///
  /// In en, this message translates to:
  /// **'Direct — no repeaters'**
  String get path_direct;

  /// No description provided for @path_directSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Only when the contact can hear this radio itself'**
  String get path_directSubtitle;

  /// No description provided for @chat_kindFlood.
  ///
  /// In en, this message translates to:
  /// **'flood'**
  String get chat_kindFlood;

  /// No description provided for @chat_kindDirect.
  ///
  /// In en, this message translates to:
  /// **'direct'**
  String get chat_kindDirect;

  /// No description provided for @chat_kindRoute.
  ///
  /// In en, this message translates to:
  /// **'route ({count} {count, plural, =1{hop} other{hops}})'**
  String chat_kindRoute(int count);

  /// No description provided for @chat_statusQueued.
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get chat_statusQueued;

  /// Long press on the amber check of your own channel text: the radio sent it, but no radio repeated it and no observer heard it
  ///
  /// In en, this message translates to:
  /// **'Sent · no sign of who got it'**
  String get chat_channelNoSign;

  /// Under a message the radio held after a failed read: the time its sender's own clock gave it.
  ///
  /// In en, this message translates to:
  /// **'sent {time} by its clock'**
  String chat_sentByItsClock(String time);

  /// No description provided for @chat_narrowHashNotice.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s radio sends short repeater codes (1 byte). Pathfinder cannot learn routes to them until their radio uses 2-byte codes.'**
  String chat_narrowHashNotice(String name);

  /// No description provided for @chat_statusSending.
  ///
  /// In en, this message translates to:
  /// **'Sending · {kind}'**
  String chat_statusSending(String kind);

  /// No description provided for @chat_statusRetrying.
  ///
  /// In en, this message translates to:
  /// **'Retrying · {kind} · attempt {attempt} of {max}'**
  String chat_statusRetrying(int attempt, int max, String kind);

  /// No description provided for @chat_statusDelivered.
  ///
  /// In en, this message translates to:
  /// **'Received · {kind} · {secs} s'**
  String chat_statusDelivered(String kind, String secs);

  /// No description provided for @chat_statusDeliveredAttempt.
  ///
  /// In en, this message translates to:
  /// **'Received on attempt {attempt} · {kind} · {secs} s'**
  String chat_statusDeliveredAttempt(int attempt, String kind, String secs);

  /// No description provided for @chat_statusDeliveredLate.
  ///
  /// In en, this message translates to:
  /// **'Received late · {kind} · {secs} s'**
  String chat_statusDeliveredLate(String kind, String secs);

  /// No description provided for @chat_statusDeliveredShort.
  ///
  /// In en, this message translates to:
  /// **'Received · {secs} s'**
  String chat_statusDeliveredShort(String secs);

  /// No description provided for @chat_statusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed after {attempts} {attempts, plural, =1{attempt} other{attempts}} · tap to resend'**
  String chat_statusFailed(int attempts);

  /// No description provided for @chat_statusFailedShort.
  ///
  /// In en, this message translates to:
  /// **'Failed · tap to resend'**
  String get chat_statusFailedShort;

  /// No description provided for @chat_resending.
  ///
  /// In en, this message translates to:
  /// **'Resending'**
  String get chat_resending;

  /// No description provided for @pathfinderHelp_title.
  ///
  /// In en, this message translates to:
  /// **'What Pathfinder does'**
  String get pathfinderHelp_title;

  /// No description provided for @pathfinderHelp_what.
  ///
  /// In en, this message translates to:
  /// **'Your radio remembers one route to each contact. When a message on that route fails, MeshTrax floods the whole mesh instead. Pathfinder listens to everything the radio hears: repeater announcements, channel chatter, other people\'s messages. From that it builds a map of which repeaters hear each other, which ones hear you, and which ones hear each of your contacts.'**
  String get pathfinderHelp_what;

  /// No description provided for @pathfinderHelp_how.
  ///
  /// In en, this message translates to:
  /// **'When you send a message, Pathfinder tries its best route first, then its next best, and floods only as a last resort. An amber path icon marks a message that went out on a Pathfinder route.'**
  String get pathfinderHelp_how;

  /// No description provided for @pathfinderHelp_learning.
  ///
  /// In en, this message translates to:
  /// **'It needs time. A fresh map knows nothing, so at first your messages flood the mesh until it learns a route. After some hours of listening in one place it starts to offer routes, and every delivery or failure teaches it more. Expect little from it on the first day, and less again whenever you move somewhere new.'**
  String get pathfinderHelp_learning;

  /// No description provided for @pathfinderHelp_discover.
  ///
  /// In en, this message translates to:
  /// **'When it isn\'t sure which repeaters can hear you here, Pathfinder sends one short Discover (at most every 10 minutes, only after a send has failed) and, with a GPS radio, remembers on this phone which repeaters heard you in each area of about 500 m, never your exact spot.'**
  String get pathfinderHelp_discover;

  /// No description provided for @pathfinderHelp_off.
  ///
  /// In en, this message translates to:
  /// **'Turn Pathfinder off and the radio routes exactly as it did before.'**
  String get pathfinderHelp_off;

  /// No description provided for @pathfinderHelp_dontShowAgain.
  ///
  /// In en, this message translates to:
  /// **'Don\'t show this again'**
  String get pathfinderHelp_dontShowAgain;

  /// No description provided for @pathfinderHelp_ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get pathfinderHelp_ok;

  /// No description provided for @settings_pathGraph.
  ///
  /// In en, this message translates to:
  /// **'Pathfinder'**
  String get settings_pathGraph;

  /// No description provided for @settings_pathGraphSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Learns routes from everything the radio hears and tries its best ones first when you send a DM. An amber path icon marks a message sent on a Pathfinder route.'**
  String get settings_pathGraphSubtitle;

  /// No description provided for @map_routeAndTrace.
  ///
  /// In en, this message translates to:
  /// **'Route & trace'**
  String get map_routeAndTrace;

  /// No description provided for @map_pathfinderTrace.
  ///
  /// In en, this message translates to:
  /// **'Trace there and back'**
  String get map_pathfinderTrace;

  /// No description provided for @map_pathfinderTraceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Out on Pathfinder\'s best route, back on its best route back'**
  String get map_pathfinderTraceSubtitle;

  /// No description provided for @map_routeBackMirrored.
  ///
  /// In en, this message translates to:
  /// **'No route back known yet — coming back the same way'**
  String get map_routeBackMirrored;

  /// No description provided for @map_traceHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Path trace buttons'**
  String get map_traceHelpTitle;

  /// No description provided for @map_traceHelpCustom.
  ///
  /// In en, this message translates to:
  /// **'Type or pick the repeaters yourself.'**
  String get map_traceHelpCustom;

  /// No description provided for @map_traceHelpRun.
  ///
  /// In en, this message translates to:
  /// **'Sends a trace out along the repeaters you tapped, one way.'**
  String get map_traceHelpRun;

  /// No description provided for @map_traceHelpThereAndBack.
  ///
  /// In en, this message translates to:
  /// **'There and back'**
  String get map_traceHelpThereAndBack;

  /// No description provided for @map_traceHelpThereAndBackSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sends the trace out, then back over the same repeaters in reverse.'**
  String get map_traceHelpThereAndBackSubtitle;

  /// No description provided for @map_traceHelpPathfinder.
  ///
  /// In en, this message translates to:
  /// **'Pathfinder picks the best route through the last two repeaters you tapped, and the best route back to you. The result teaches Pathfinder which links really work. Needs two repeaters tapped.'**
  String get map_traceHelpPathfinder;

  /// No description provided for @map_traceHelpRemoveLast.
  ///
  /// In en, this message translates to:
  /// **'Takes the last repeater off the path.'**
  String get map_traceHelpRemoveLast;

  /// No description provided for @map_traceHelpCancel.
  ///
  /// In en, this message translates to:
  /// **'Stops building the trace. Shown before any repeater is tapped.'**
  String get map_traceHelpCancel;

  /// No description provided for @chat_resendingByRoute.
  ///
  /// In en, this message translates to:
  /// **'Resending using your set route'**
  String get chat_resendingByRoute;

  /// No description provided for @room_mute.
  ///
  /// In en, this message translates to:
  /// **'Mute room'**
  String get room_mute;

  /// No description provided for @room_unmute.
  ///
  /// In en, this message translates to:
  /// **'Unmute room'**
  String get room_unmute;

  /// No description provided for @room_roleAdmin.
  ///
  /// In en, this message translates to:
  /// **'admin'**
  String get room_roleAdmin;

  /// No description provided for @room_roleMember.
  ///
  /// In en, this message translates to:
  /// **'member'**
  String get room_roleMember;

  /// No description provided for @room_roleReadOnly.
  ///
  /// In en, this message translates to:
  /// **'read-only'**
  String get room_roleReadOnly;

  /// No description provided for @room_clockOff.
  ///
  /// In en, this message translates to:
  /// **'Room clock is off by about {minutes} min — message times may be wrong'**
  String room_clockOff(int minutes);

  /// No description provided for @room_fixClock.
  ///
  /// In en, this message translates to:
  /// **'Fix clock'**
  String get room_fixClock;

  /// No description provided for @room_clockSyncSent.
  ///
  /// In en, this message translates to:
  /// **'Clock sync sent to the room'**
  String get room_clockSyncSent;

  /// No description provided for @room_readOnlyNotice.
  ///
  /// In en, this message translates to:
  /// **'Read-only: the room hasn\'t accepted your password, so messages you send won\'t reach other members.'**
  String get room_readOnlyNotice;

  /// No description provided for @room_postAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'Post announcement'**
  String get room_postAnnouncement;

  /// No description provided for @room_postAnnouncementSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Send a message from the room itself to all members'**
  String get room_postAnnouncementSubtitle;

  /// No description provided for @room_announcementSent.
  ///
  /// In en, this message translates to:
  /// **'Announcement posted'**
  String get room_announcementSent;

  /// No description provided for @room_announcementFailed.
  ///
  /// In en, this message translates to:
  /// **'Posting the announcement failed'**
  String get room_announcementFailed;

  /// No description provided for @room_users.
  ///
  /// In en, this message translates to:
  /// **'Room users'**
  String get room_users;

  /// No description provided for @room_usersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'See admins and set user roles'**
  String get room_usersSubtitle;

  /// No description provided for @room_usersAdminsNote.
  ///
  /// In en, this message translates to:
  /// **'The room only lists its admins. Members who joined with the room password aren\'t shown.'**
  String get room_usersAdminsNote;

  /// No description provided for @room_usersLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the admin list'**
  String get room_usersLoadFailed;

  /// No description provided for @room_setUserRole.
  ///
  /// In en, this message translates to:
  /// **'Set user role'**
  String get room_setUserRole;

  /// No description provided for @room_removeAccess.
  ///
  /// In en, this message translates to:
  /// **'Remove access'**
  String get room_removeAccess;

  /// No description provided for @room_removeOnlyUnknown.
  ///
  /// In en, this message translates to:
  /// **'This user isn\'t in your contacts, so they can only be removed, not changed.'**
  String get room_removeOnlyUnknown;

  /// No description provided for @room_roleUpdated.
  ///
  /// In en, this message translates to:
  /// **'Role updated'**
  String get room_roleUpdated;

  /// No description provided for @room_roleUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Changing the role failed'**
  String get room_roleUpdateFailed;

  /// No description provided for @room_postsStored.
  ///
  /// In en, this message translates to:
  /// **'Posts stored'**
  String get room_postsStored;

  /// No description provided for @room_postsDelivered.
  ///
  /// In en, this message translates to:
  /// **'Posts delivered'**
  String get room_postsDelivered;

  /// No description provided for @room_reloadPosts.
  ///
  /// In en, this message translates to:
  /// **'Reload recent posts'**
  String get room_reloadPosts;

  /// No description provided for @room_reloadPostsExplain.
  ///
  /// In en, this message translates to:
  /// **'Asks the room to send its recent posts again (it keeps up to 32). You\'ll be asked to log in with the room password. Messages you already have are kept.'**
  String get room_reloadPostsExplain;

  /// No description provided for @room_reloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reset the room on the radio'**
  String get room_reloadFailed;

  /// No description provided for @companionCli_title.
  ///
  /// In en, this message translates to:
  /// **'Command line'**
  String get companionCli_title;

  /// No description provided for @companionCli_settingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Type text commands for this radio'**
  String get companionCli_settingsSubtitle;

  /// No description provided for @companionCli_rebooting.
  ///
  /// In en, this message translates to:
  /// **'Restarting the radio…'**
  String get companionCli_rebooting;

  /// No description provided for @companionCli_cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get companionCli_cancelled;

  /// No description provided for @companionCli_poweringOff.
  ///
  /// In en, this message translates to:
  /// **'Turning the radio off…'**
  String get companionCli_poweringOff;

  /// No description provided for @companionCli_noReply.
  ///
  /// In en, this message translates to:
  /// **'No reply from the radio. Try again.'**
  String get companionCli_noReply;

  /// No description provided for @companionCli_powerOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn the radio off?'**
  String get companionCli_powerOffTitle;

  /// No description provided for @companionCli_powerOffBody.
  ///
  /// In en, this message translates to:
  /// **'It stays off until you press its button or plug it in.'**
  String get companionCli_powerOffBody;

  /// No description provided for @companionCli_powerOff.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get companionCli_powerOff;

  /// No description provided for @companionCli_quickBoard.
  ///
  /// In en, this message translates to:
  /// **'Board'**
  String get companionCli_quickBoard;

  /// No description provided for @companionCli_quickWifiStatus.
  ///
  /// In en, this message translates to:
  /// **'WiFi status'**
  String get companionCli_quickWifiStatus;

  /// No description provided for @companionCli_quickWifiAddress.
  ///
  /// In en, this message translates to:
  /// **'WiFi address'**
  String get companionCli_quickWifiAddress;

  /// No description provided for @companionCli_helpBoard.
  ///
  /// In en, this message translates to:
  /// **'Shows the board\'s maker and model.'**
  String get companionCli_helpBoard;

  /// No description provided for @companionCli_helpReboot.
  ///
  /// In en, this message translates to:
  /// **'Restarts the radio.'**
  String get companionCli_helpReboot;

  /// No description provided for @companionCli_helpPowerOff.
  ///
  /// In en, this message translates to:
  /// **'Turns the radio off.'**
  String get companionCli_helpPowerOff;

  /// No description provided for @companionCli_helpSetPin.
  ///
  /// In en, this message translates to:
  /// **'Sets the Bluetooth pairing PIN. Applies after a restart.'**
  String get companionCli_helpSetPin;

  /// No description provided for @companionCli_helpSetTzOffset.
  ///
  /// In en, this message translates to:
  /// **'Sets the hours added to UTC for the clock on the radio\'s own screen (-12 to +14).'**
  String get companionCli_helpSetTzOffset;

  /// No description provided for @companionCli_helpSetTx.
  ///
  /// In en, this message translates to:
  /// **'Sets the transmit power in dBm. Applies at once.'**
  String get companionCli_helpSetTx;

  /// No description provided for @companionCli_helpSetIntThresh.
  ///
  /// In en, this message translates to:
  /// **'Sets the interference threshold in dB. 0 turns interference detection off.'**
  String get companionCli_helpSetIntThresh;

  /// No description provided for @companionCli_helpSetCad.
  ///
  /// In en, this message translates to:
  /// **'Listens for other radios before sending (channel activity detection).'**
  String get companionCli_helpSetCad;

  /// No description provided for @companionCli_helpSetRxGain.
  ///
  /// In en, this message translates to:
  /// **'Boosted receive gain, on SX126x radios.'**
  String get companionCli_helpSetRxGain;

  /// No description provided for @companionCli_helpSetPathHashMode.
  ///
  /// In en, this message translates to:
  /// **'Bytes per repeater in a route: 0 = 1 byte, 1 = 2 bytes, 2 = 3 bytes.'**
  String get companionCli_helpSetPathHashMode;

  /// No description provided for @companionCli_helpWifiStatus.
  ///
  /// In en, this message translates to:
  /// **'Shows whether the radio is on the WiFi network.'**
  String get companionCli_helpWifiStatus;

  /// No description provided for @companionCli_helpWifiIp.
  ///
  /// In en, this message translates to:
  /// **'Shows the radio\'s address on the WiFi network.'**
  String get companionCli_helpWifiIp;

  /// No description provided for @companionCli_helpWifiSsid.
  ///
  /// In en, this message translates to:
  /// **'Sets the WiFi network name. Applies after a restart.'**
  String get companionCli_helpWifiSsid;

  /// No description provided for @companionCli_helpWifiPwd.
  ///
  /// In en, this message translates to:
  /// **'Sets the WiFi password. Applies after a restart.'**
  String get companionCli_helpWifiPwd;

  /// No description provided for @companionCli_helpWifiEnabled.
  ///
  /// In en, this message translates to:
  /// **'Turns WiFi on (1) or off (0). Applies after a restart.'**
  String get companionCli_helpWifiEnabled;

  /// No description provided for @companionCli_helpWifiClear.
  ///
  /// In en, this message translates to:
  /// **'Forgets the WiFi network. Applies after a restart.'**
  String get companionCli_helpWifiClear;

  /// No description provided for @companionCli_remoteNoReply.
  ///
  /// In en, this message translates to:
  /// **'No reply. The other radio needs firmware 1.18 or newer, and must allow you to use its command line.'**
  String get companionCli_remoteNoReply;

  /// No description provided for @companionCli_remoteSentNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'Sent. A radio does not answer a restart or power-off.'**
  String get companionCli_remoteSentNoAnswer;

  /// No description provided for @companionCli_blocked.
  ///
  /// In en, this message translates to:
  /// **'{name} tried to use your radio\'s command line: \"{command}\". It was not allowed.'**
  String companionCli_blocked(String name, String command);

  /// No description provided for @companionCli_blockedBody.
  ///
  /// In en, this message translates to:
  /// **'Tried to use your radio\'s command line: \"{command}\". It was not allowed.'**
  String companionCli_blockedBody(String command);

  /// No description provided for @contact_remoteCli.
  ///
  /// In en, this message translates to:
  /// **'Allow remote command line'**
  String get contact_remoteCli;

  /// No description provided for @contact_remoteCliSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Lets this contact run commands on your radio'**
  String get contact_remoteCliSubtitle;

  /// No description provided for @contact_remoteCliWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Let {name} control your radio?'**
  String contact_remoteCliWarningTitle(String name);

  /// No description provided for @contact_remoteCliWarning.
  ///
  /// In en, this message translates to:
  /// **'{name} will be able to change your radio\'s settings, read your WiFi password, rename your radio, and restart or turn it off. Only allow someone you trust completely.'**
  String contact_remoteCliWarning(String name);

  /// No description provided for @contact_remoteCliAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get contact_remoteCliAllow;

  /// No description provided for @connection_secondApp.
  ///
  /// In en, this message translates to:
  /// **'Another app is connected to this radio. Messages and settings can get mixed up. Close the other app.'**
  String get connection_secondApp;

  /// No description provided for @wifi_title.
  ///
  /// In en, this message translates to:
  /// **'WiFi'**
  String get wifi_title;

  /// No description provided for @wifi_settingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Network, password and connection'**
  String get wifi_settingsSubtitle;

  /// No description provided for @wifi_use.
  ///
  /// In en, this message translates to:
  /// **'Use WiFi'**
  String get wifi_use;

  /// No description provided for @wifi_networkName.
  ///
  /// In en, this message translates to:
  /// **'Network name'**
  String get wifi_networkName;

  /// No description provided for @wifi_password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get wifi_password;

  /// No description provided for @wifi_passwordUnchanged.
  ///
  /// In en, this message translates to:
  /// **'Unchanged'**
  String get wifi_passwordUnchanged;

  /// No description provided for @wifi_showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get wifi_showPassword;

  /// No description provided for @wifi_nameMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the network name'**
  String get wifi_nameMissing;

  /// No description provided for @wifi_nameTooLong.
  ///
  /// In en, this message translates to:
  /// **'The network name is too long (32 bytes at most)'**
  String get wifi_nameTooLong;

  /// No description provided for @wifi_passwordTooLong.
  ///
  /// In en, this message translates to:
  /// **'The password is too long (63 bytes at most)'**
  String get wifi_passwordTooLong;

  /// No description provided for @wifi_savedRestart.
  ///
  /// In en, this message translates to:
  /// **'Saved. WiFi changes apply after the radio restarts.'**
  String get wifi_savedRestart;

  /// No description provided for @wifi_forget.
  ///
  /// In en, this message translates to:
  /// **'Forget network'**
  String get wifi_forget;

  /// No description provided for @wifi_forgetConfirm.
  ///
  /// In en, this message translates to:
  /// **'Forget this WiFi network? The radio stops using WiFi after it restarts.'**
  String get wifi_forgetConfirm;

  /// No description provided for @wifi_notAccepted.
  ///
  /// In en, this message translates to:
  /// **'The radio did not accept that: {reply}'**
  String wifi_notAccepted(String reply);

  /// No description provided for @wifi_noReply.
  ///
  /// In en, this message translates to:
  /// **'No reply from the radio. Try again.'**
  String get wifi_noReply;

  /// No description provided for @wifi_restartTitle.
  ///
  /// In en, this message translates to:
  /// **'Restart the radio?'**
  String get wifi_restartTitle;

  /// No description provided for @wifi_later.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get wifi_later;

  /// No description provided for @wifi_loadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not read the WiFi settings from the radio.'**
  String get wifi_loadFailed;

  /// No description provided for @wifi_connectedTo.
  ///
  /// In en, this message translates to:
  /// **'Connected · {address}'**
  String wifi_connectedTo(String address);

  /// No description provided for @wifi_notConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected to WiFi'**
  String get wifi_notConnected;

  /// No description provided for @wifi_portNote.
  ///
  /// In en, this message translates to:
  /// **'Apps on the same network can connect on port {port}'**
  String wifi_portNote(int port);

  /// No description provided for @wifi_connectOverWifi.
  ///
  /// In en, this message translates to:
  /// **'Connect over WiFi'**
  String get wifi_connectOverWifi;

  /// No description provided for @wifi_connectOverWifiBody.
  ///
  /// In en, this message translates to:
  /// **'MeshTrax will disconnect from this radio and open the TCP screen with {address}, port {port} filled in. Tap Connect there.'**
  String wifi_connectOverWifiBody(String address, int port);

  /// No description provided for @wifi_noteRestart.
  ///
  /// In en, this message translates to:
  /// **'Changes apply after the radio restarts.'**
  String get wifi_noteRestart;

  /// No description provided for @wifi_noteSecurity.
  ///
  /// In en, this message translates to:
  /// **'Anyone on your WiFi network can connect to the radio on port 5000. There is no password for that.'**
  String get wifi_noteSecurity;

  /// No description provided for @wifi_noteBattery.
  ///
  /// In en, this message translates to:
  /// **'WiFi keeps the radio awake, so the battery runs down faster.'**
  String get wifi_noteBattery;

  /// No description provided for @wifi_noteWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'If the password is wrong, the radio keeps trying every few seconds. Bluetooth keeps working.'**
  String get wifi_noteWrongPassword;

  /// No description provided for @room_selfDemoteWarning.
  ///
  /// In en, this message translates to:
  /// **'You\'re changing your own access. If you drop your admin role, only the room\'s own console can give it back.'**
  String get room_selfDemoteWarning;

  /// No description provided for @scanner_offlineMaps.
  ///
  /// In en, this message translates to:
  /// **'Offline maps'**
  String get scanner_offlineMaps;

  /// No description provided for @appSettings_offlineMaps.
  ///
  /// In en, this message translates to:
  /// **'Offline maps'**
  String get appSettings_offlineMaps;

  /// No description provided for @appSettings_offlineMapsNone.
  ///
  /// In en, this message translates to:
  /// **'None downloaded'**
  String get appSettings_offlineMapsNone;

  /// No description provided for @appSettings_offlineMapsRegions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 region} other{{count} regions}}'**
  String appSettings_offlineMapsRegions(int count);

  /// No description provided for @appSettings_offlineMapsChartAreas.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 chart area} other{{count} chart areas}}'**
  String appSettings_offlineMapsChartAreas(int count);

  /// No description provided for @appSettings_offlineMapsUpdates.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 update available} other{{count} updates available}}'**
  String appSettings_offlineMapsUpdates(int count);

  /// No description provided for @appSettings_mapDownloadsWifiOnly.
  ///
  /// In en, this message translates to:
  /// **'Download on Wi‑Fi only'**
  String get appSettings_mapDownloadsWifiOnly;

  /// No description provided for @appSettings_mapDownloadsWifiOnlySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Downloads wait for Wi‑Fi'**
  String get appSettings_mapDownloadsWifiOnlySubtitle;

  /// No description provided for @offlineMaps_title.
  ///
  /// In en, this message translates to:
  /// **'Offline maps'**
  String get offlineMaps_title;

  /// No description provided for @offlineMaps_tabMaps.
  ///
  /// In en, this message translates to:
  /// **'Maps'**
  String get offlineMaps_tabMaps;

  /// No description provided for @offlineMaps_tabCharts.
  ///
  /// In en, this message translates to:
  /// **'Charts'**
  String get offlineMaps_tabCharts;

  /// No description provided for @offlineMaps_chartsNotice.
  ///
  /// In en, this message translates to:
  /// **'Not for navigation · Why?'**
  String get offlineMaps_chartsNotice;

  /// No description provided for @offlineMaps_chartsSuggested.
  ///
  /// In en, this message translates to:
  /// **'Suggested · {coast}'**
  String offlineMaps_chartsSuggested(String coast);

  /// No description provided for @offlineMaps_chartsByCoast.
  ///
  /// In en, this message translates to:
  /// **'Chart areas by coast'**
  String get offlineMaps_chartsByCoast;

  /// No description provided for @offlineMaps_chartsCoastSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 area} other{{count} areas}} · {size}'**
  String offlineMaps_chartsCoastSummary(int count, String size);

  /// No description provided for @offlineMaps_chartsDownloadedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} downloaded'**
  String offlineMaps_chartsDownloadedCount(int count);

  /// No description provided for @offlineMaps_chartsSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String offlineMaps_chartsSelectedCount(int count);

  /// No description provided for @offlineMaps_selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get offlineMaps_selectAll;

  /// No description provided for @offlineMaps_clearSelection.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get offlineMaps_clearSelection;

  /// No description provided for @offlineMaps_chartsAlsoIn.
  ///
  /// In en, this message translates to:
  /// **'Also in {coasts}'**
  String offlineMaps_chartsAlsoIn(String coasts);

  /// No description provided for @offlineMaps_chartsNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Not available yet'**
  String get offlineMaps_chartsNotAvailable;

  /// No description provided for @offlineMaps_chartsHint.
  ///
  /// In en, this message translates to:
  /// **'NOAA charts are picked by coast, in the Charts tab.'**
  String get offlineMaps_chartsHint;

  /// No description provided for @offlineMaps_chartsName.
  ///
  /// In en, this message translates to:
  /// **'{area} NOAA charts'**
  String offlineMaps_chartsName(String area);

  /// No description provided for @offlineMaps_chartsAreaCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 area} other{{count} areas}}'**
  String offlineMaps_chartsAreaCount(int count);

  /// No description provided for @offlineMaps_tabDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Downloaded'**
  String get offlineMaps_tabDownloaded;

  /// No description provided for @offlineMaps_refresh.
  ///
  /// In en, this message translates to:
  /// **'Check for new maps'**
  String get offlineMaps_refresh;

  /// No description provided for @offlineMaps_loading.
  ///
  /// In en, this message translates to:
  /// **'Loading available maps…'**
  String get offlineMaps_loading;

  /// No description provided for @offlineMaps_serverError.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the map server'**
  String get offlineMaps_serverError;

  /// No description provided for @offlineMaps_unavailable.
  ///
  /// In en, this message translates to:
  /// **'No maps are available yet'**
  String get offlineMaps_unavailable;

  /// No description provided for @offlineMaps_unavailableHint.
  ///
  /// In en, this message translates to:
  /// **'Check again later.'**
  String get offlineMaps_unavailableHint;

  /// No description provided for @offlineMaps_chartsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No NOAA charts are available yet'**
  String get offlineMaps_chartsUnavailable;

  /// No description provided for @offlineMaps_cachedFrom.
  ///
  /// In en, this message translates to:
  /// **'Showing the list from {date}'**
  String offlineMaps_cachedFrom(String date);

  /// No description provided for @offlineMaps_needsNewerApp.
  ///
  /// In en, this message translates to:
  /// **'Update MeshTrax to get the newest maps.'**
  String get offlineMaps_needsNewerApp;

  /// No description provided for @offlineMaps_world.
  ///
  /// In en, this message translates to:
  /// **'World'**
  String get offlineMaps_world;

  /// No description provided for @offlineMaps_suggested.
  ///
  /// In en, this message translates to:
  /// **'Suggested'**
  String get offlineMaps_suggested;

  /// No description provided for @offlineMaps_regions.
  ///
  /// In en, this message translates to:
  /// **'Regions'**
  String get offlineMaps_regions;

  /// No description provided for @offlineMaps_regionsIn.
  ///
  /// In en, this message translates to:
  /// **'Regions in {name}'**
  String offlineMaps_regionsIn(String name);

  /// No description provided for @offlineMaps_inside.
  ///
  /// In en, this message translates to:
  /// **'{count} inside'**
  String offlineMaps_inside(int count);

  /// No description provided for @offlineMaps_storageUsed.
  ///
  /// In en, this message translates to:
  /// **'{size} of offline maps on this device'**
  String offlineMaps_storageUsed(String size);

  /// No description provided for @offlineMaps_storageUsedCard.
  ///
  /// In en, this message translates to:
  /// **'{size} of offline maps on the SD card'**
  String offlineMaps_storageUsedCard(String size);

  /// No description provided for @offlineMaps_storeOn.
  ///
  /// In en, this message translates to:
  /// **'Store maps on'**
  String get offlineMaps_storeOn;

  /// No description provided for @offlineMaps_storeOnCard.
  ///
  /// In en, this message translates to:
  /// **'SD card'**
  String get offlineMaps_storeOnCard;

  /// No description provided for @offlineMaps_storeOnPhone.
  ///
  /// In en, this message translates to:
  /// **'This phone'**
  String get offlineMaps_storeOnPhone;

  /// No description provided for @offlineMaps_spaceFree.
  ///
  /// In en, this message translates to:
  /// **'{size} free'**
  String offlineMaps_spaceFree(String size);

  /// No description provided for @offlineMaps_cardNotIn.
  ///
  /// In en, this message translates to:
  /// **'Not in the phone'**
  String get offlineMaps_cardNotIn;

  /// No description provided for @offlineMaps_moveToCardProgress.
  ///
  /// In en, this message translates to:
  /// **'Moving maps to the SD card: {done} of {total}'**
  String offlineMaps_moveToCardProgress(String done, String total);

  /// No description provided for @offlineMaps_moveToPhoneProgress.
  ///
  /// In en, this message translates to:
  /// **'Moving maps to this phone: {done} of {total}'**
  String offlineMaps_moveToPhoneProgress(String done, String total);

  /// No description provided for @offlineMaps_moveCopied.
  ///
  /// In en, this message translates to:
  /// **'The maps are copied. Close MeshTrax and open it again to finish moving them.'**
  String get offlineMaps_moveCopied;

  /// No description provided for @offlineMaps_moveWaiting.
  ///
  /// In en, this message translates to:
  /// **'The maps are copied. To finish moving them, let the map downloads finish or cancel them, then close MeshTrax and open it again.'**
  String get offlineMaps_moveWaiting;

  /// No description provided for @offlineMaps_moveReopen.
  ///
  /// In en, this message translates to:
  /// **'Close MeshTrax and open it again to store maps on this phone.'**
  String get offlineMaps_moveReopen;

  /// No description provided for @offlineMaps_moveNoRoom.
  ///
  /// In en, this message translates to:
  /// **'Not enough room to move the maps: {needed} needed, {free} free.'**
  String offlineMaps_moveNoRoom(String needed, String free);

  /// When a map download, or the photo model's, won't fit: nothing starts. {needed} includes 200 MB left spare.
  ///
  /// In en, this message translates to:
  /// **'Not enough space to download: {needed} needed, {free} free.'**
  String offlineMaps_downloadNoRoom(String needed, String free);

  /// No description provided for @offlineMaps_moveFailed.
  ///
  /// In en, this message translates to:
  /// **'Moving the maps stopped: {error}'**
  String offlineMaps_moveFailed(String error);

  /// No description provided for @offlineMaps_cardOut.
  ///
  /// In en, this message translates to:
  /// **'The SD card with your maps is not in the phone. Put it back and open MeshTrax again, or store maps on this phone.'**
  String get offlineMaps_cardOut;

  /// No description provided for @offlineMaps_cardTakenOut.
  ///
  /// In en, this message translates to:
  /// **'The SD card with your maps was taken out. Put it back, then close MeshTrax and open it again.'**
  String get offlineMaps_cardTakenOut;

  /// No description provided for @offlineMaps_cardBack.
  ///
  /// In en, this message translates to:
  /// **'The SD card is back. Close MeshTrax and open it again to use its maps.'**
  String get offlineMaps_cardBack;

  /// No description provided for @offlineMaps_downloadsWaitCard.
  ///
  /// In en, this message translates to:
  /// **'Downloads wait: the SD card with your maps is out.'**
  String get offlineMaps_downloadsWaitCard;

  /// No description provided for @offlineMaps_updates.
  ///
  /// In en, this message translates to:
  /// **'Updates ({count})'**
  String offlineMaps_updates(int count);

  /// No description provided for @offlineMaps_updateAll.
  ///
  /// In en, this message translates to:
  /// **'Update all {size}'**
  String offlineMaps_updateAll(String size);

  /// No description provided for @offlineMaps_downloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading'**
  String get offlineMaps_downloading;

  /// No description provided for @offlineMaps_update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get offlineMaps_update;

  /// No description provided for @offlineMaps_downloadedOn.
  ///
  /// In en, this message translates to:
  /// **'Downloaded {date}'**
  String offlineMaps_downloadedOn(String date);

  /// No description provided for @offlineMaps_updateAvailable.
  ///
  /// In en, this message translates to:
  /// **'Update available'**
  String get offlineMaps_updateAvailable;

  /// No description provided for @offlineMaps_otherFiles.
  ///
  /// In en, this message translates to:
  /// **'Other map files'**
  String get offlineMaps_otherFiles;

  /// No description provided for @offlineMaps_emptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No offline maps yet'**
  String get offlineMaps_emptyTitle;

  /// No description provided for @offlineMaps_emptyBody.
  ///
  /// In en, this message translates to:
  /// **'Download a region to use the map without a connection.'**
  String get offlineMaps_emptyBody;

  /// No description provided for @offlineMaps_findMaps.
  ///
  /// In en, this message translates to:
  /// **'Find maps'**
  String get offlineMaps_findMaps;

  /// No description provided for @offlineMaps_deleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String offlineMaps_deleteTitle(String name);

  /// No description provided for @offlineMaps_deleteBody.
  ///
  /// In en, this message translates to:
  /// **'This frees {size}. You can download it again later.'**
  String offlineMaps_deleteBody(String size);

  /// Body of the confirm before deleting a pack under Other files on the Downloaded tab: one the map catalogue does not list (sideloaded or from a drive), so it cannot be fetched again. {size} is its size, e.g. 1.2 GB.
  ///
  /// In en, this message translates to:
  /// **'This frees {size}. It isn\'t in the map catalogue, so it can\'t be downloaded again.'**
  String offlineMaps_deleteOtherBody(String size);

  /// No description provided for @offlineMaps_deleted.
  ///
  /// In en, this message translates to:
  /// **'{name} deleted'**
  String offlineMaps_deleted(String name);

  /// No description provided for @offlineMaps_bytesProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String offlineMaps_bytesProgress(String done, String total);

  /// No description provided for @offlineMaps_kindMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get offlineMaps_kindMap;

  /// No description provided for @offlineMaps_kindMapDetail.
  ///
  /// In en, this message translates to:
  /// **'OpenStreetMap streets, trails, places'**
  String get offlineMaps_kindMapDetail;

  /// No description provided for @offlineMaps_kindContours.
  ///
  /// In en, this message translates to:
  /// **'Contours'**
  String get offlineMaps_kindContours;

  /// No description provided for @offlineMaps_kindContoursDetail.
  ///
  /// In en, this message translates to:
  /// **'Elevation lines, also used for line of sight'**
  String get offlineMaps_kindContoursDetail;

  /// No description provided for @offlineMaps_kindUsgs.
  ///
  /// In en, this message translates to:
  /// **'USGS topo map'**
  String get offlineMaps_kindUsgs;

  /// No description provided for @offlineMaps_kindUsgsDetail.
  ///
  /// In en, this message translates to:
  /// **'Trails, streams, reserves'**
  String get offlineMaps_kindUsgsDetail;

  /// No description provided for @offlineMaps_kindTerrain.
  ///
  /// In en, this message translates to:
  /// **'Hill shading'**
  String get offlineMaps_kindTerrain;

  /// No description provided for @offlineMaps_kindTerrainDetail.
  ///
  /// In en, this message translates to:
  /// **'Hills and mountains, shaded under the map'**
  String get offlineMaps_kindTerrainDetail;

  /// No description provided for @offlineMaps_kindCharts.
  ///
  /// In en, this message translates to:
  /// **'NOAA charts'**
  String get offlineMaps_kindCharts;

  /// No description provided for @offlineMaps_usOnly.
  ///
  /// In en, this message translates to:
  /// **'United States only'**
  String get offlineMaps_usOnly;

  /// No description provided for @offlineMaps_download.
  ///
  /// In en, this message translates to:
  /// **'Download {size}'**
  String offlineMaps_download(String size);

  /// No description provided for @offlineMaps_downloadTotal.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get offlineMaps_downloadTotal;

  /// No description provided for @offlineMaps_largeDownload.
  ///
  /// In en, this message translates to:
  /// **'Large download ({size}). Use Wi‑Fi and keep your device charging.'**
  String offlineMaps_largeDownload(String size);

  /// No description provided for @offlineMaps_waiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting…'**
  String get offlineMaps_waiting;

  /// No description provided for @offlineMaps_checking.
  ///
  /// In en, this message translates to:
  /// **'Checking download…'**
  String get offlineMaps_checking;

  /// No description provided for @offlineMaps_retrying.
  ///
  /// In en, this message translates to:
  /// **'Retrying…'**
  String get offlineMaps_retrying;

  /// No description provided for @offlineMaps_failed.
  ///
  /// In en, this message translates to:
  /// **'Download failed: {error}'**
  String offlineMaps_failed(String error);

  /// No description provided for @offlineMaps_pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get offlineMaps_pause;

  /// No description provided for @offlineMaps_resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get offlineMaps_resume;

  /// No description provided for @offlineMaps_deleteRegion.
  ///
  /// In en, this message translates to:
  /// **'Delete region'**
  String get offlineMaps_deleteRegion;

  /// No description provided for @offlineMaps_notInCatalogue.
  ///
  /// In en, this message translates to:
  /// **'Not available for this region'**
  String get offlineMaps_notInCatalogue;

  /// No description provided for @offlineMaps_notificationRunning.
  ///
  /// In en, this message translates to:
  /// **'Downloading'**
  String get offlineMaps_notificationRunning;

  /// No description provided for @offlineMaps_notificationPaused.
  ///
  /// In en, this message translates to:
  /// **'Download paused'**
  String get offlineMaps_notificationPaused;

  /// No description provided for @offlineMaps_notificationFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed'**
  String get offlineMaps_notificationFailed;

  /// No description provided for @map_notForNavigation.
  ///
  /// In en, this message translates to:
  /// **'Not for navigation'**
  String get map_notForNavigation;

  /// No description provided for @map_chartsNoticeIntro.
  ///
  /// In en, this message translates to:
  /// **'MeshTrax draws these charts from NOAA\'s chart data to help you see the water around your radios and plan. They are not official charts. Don\'t steer by them.'**
  String get map_chartsNoticeIntro;

  /// No description provided for @map_chartsNoticeWhy.
  ///
  /// In en, this message translates to:
  /// **'Why:'**
  String get map_chartsNoticeWhy;

  /// No description provided for @map_chartsNoticeOutOfDate.
  ///
  /// In en, this message translates to:
  /// **'They go out of date. NOAA corrects its charts all the time; a downloaded chart stays as it is until you update it in Offline maps.'**
  String get map_chartsNoticeOutOfDate;

  /// No description provided for @map_chartsNoticeLeftOut.
  ///
  /// In en, this message translates to:
  /// **'They leave things out. Many chart symbols, light sectors and notes aren\'t drawn, and some labels hide until you zoom in.'**
  String get map_chartsNoticeLeftOut;

  /// No description provided for @map_chartsNoticePositions.
  ///
  /// In en, this message translates to:
  /// **'Locations can be wrong or old. GPS can be off by 10 m (30 ft) or more, and a node is only where it last reported.'**
  String get map_chartsNoticePositions;

  /// No description provided for @map_chartsNoticeNotPlotter.
  ///
  /// In en, this message translates to:
  /// **'MeshTrax isn\'t a certified chart plotter.'**
  String get map_chartsNoticeNotPlotter;

  /// No description provided for @map_chartsNoticeUse.
  ///
  /// In en, this message translates to:
  /// **'To navigate, use official, up-to-date NOAA charts (paper, or NOAA ENCs in a certified chart plotter) with the latest Notices to Mariners.'**
  String get map_chartsNoticeUse;

  /// No description provided for @map_downloadForDetail.
  ///
  /// In en, this message translates to:
  /// **'Download a region for detail'**
  String get map_downloadForDetail;

  /// No description provided for @map_noCharts.
  ///
  /// In en, this message translates to:
  /// **'No charts here'**
  String get map_noCharts;

  /// No description provided for @map_myLocation.
  ///
  /// In en, this message translates to:
  /// **'My location'**
  String get map_myLocation;

  /// No description provided for @map_zoomIn.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get map_zoomIn;

  /// No description provided for @map_zoomOut.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get map_zoomOut;

  /// No description provided for @gps_on.
  ///
  /// In en, this message translates to:
  /// **'GPS on'**
  String get gps_on;

  /// No description provided for @gps_off.
  ///
  /// In en, this message translates to:
  /// **'GPS off'**
  String get gps_off;

  /// No description provided for @gps_noPosition.
  ///
  /// In en, this message translates to:
  /// **'No location yet. Outdoors, the first one can take a few minutes.'**
  String get gps_noPosition;

  /// No description provided for @gps_position.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get gps_position;

  /// No description provided for @gps_altitude.
  ///
  /// In en, this message translates to:
  /// **'Altitude'**
  String get gps_altitude;

  /// No description provided for @gps_turnOnTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn on GPS?'**
  String get gps_turnOnTitle;

  /// No description provided for @gps_turnOnBody.
  ///
  /// In en, this message translates to:
  /// **'The radio\'s GPS is off. A fix can take a few minutes.'**
  String get gps_turnOnBody;

  /// No description provided for @gps_turnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get gps_turnOn;

  /// No description provided for @gps_notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get gps_notNow;

  /// No description provided for @map_zoomInForCharts.
  ///
  /// In en, this message translates to:
  /// **'Zoom in to see your charts'**
  String get map_zoomInForCharts;

  /// No description provided for @map_downloadRegion.
  ///
  /// In en, this message translates to:
  /// **'Download {region} · {size}'**
  String map_downloadRegion(String region, String size);

  /// No description provided for @mapLayers_title.
  ///
  /// In en, this message translates to:
  /// **'Map layers'**
  String get mapLayers_title;

  /// No description provided for @mapLayers_mapType.
  ///
  /// In en, this message translates to:
  /// **'Map type'**
  String get mapLayers_mapType;

  /// No description provided for @mapLayers_standard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get mapLayers_standard;

  /// No description provided for @mapLayers_usgs.
  ///
  /// In en, this message translates to:
  /// **'USGS topo'**
  String get mapLayers_usgs;

  /// No description provided for @mapLayers_charts.
  ///
  /// In en, this message translates to:
  /// **'Charts'**
  String get mapLayers_charts;

  /// No description provided for @mapLayers_notDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Not downloaded'**
  String get mapLayers_notDownloaded;

  /// No description provided for @mapLayers_details.
  ///
  /// In en, this message translates to:
  /// **'Map details'**
  String get mapLayers_details;

  /// No description provided for @mapLayers_contours.
  ///
  /// In en, this message translates to:
  /// **'Contours'**
  String get mapLayers_contours;

  /// No description provided for @mapLayers_hillShading.
  ///
  /// In en, this message translates to:
  /// **'Hill shading'**
  String get mapLayers_hillShading;

  /// No description provided for @mapLayers_places.
  ///
  /// In en, this message translates to:
  /// **'Places'**
  String get mapLayers_places;

  /// No description provided for @mapLayers_parks.
  ///
  /// In en, this message translates to:
  /// **'Parks'**
  String get mapLayers_parks;

  /// No description provided for @mapLayers_dark.
  ///
  /// In en, this message translates to:
  /// **'Dark map'**
  String get mapLayers_dark;

  /// No description provided for @mapLayers_downloadedAreas.
  ///
  /// In en, this message translates to:
  /// **'Downloaded areas'**
  String get mapLayers_downloadedAreas;

  /// No description provided for @mapLayers_nodes.
  ///
  /// In en, this message translates to:
  /// **'Nodes'**
  String get mapLayers_nodes;

  /// No description provided for @mapLayers_pins.
  ///
  /// In en, this message translates to:
  /// **'Pins'**
  String get mapLayers_pins;

  /// No description provided for @mapLayers_guessed.
  ///
  /// In en, this message translates to:
  /// **'Guessed'**
  String get mapLayers_guessed;

  /// No description provided for @mapLayers_moreFilters.
  ///
  /// In en, this message translates to:
  /// **'More filters'**
  String get mapLayers_moreFilters;

  /// No description provided for @mapLayers_moreFiltersDetail.
  ///
  /// In en, this message translates to:
  /// **'Last seen, key prefix, overlaps'**
  String get mapLayers_moreFiltersDetail;

  /// No description provided for @map_legend.
  ///
  /// In en, this message translates to:
  /// **'Legend'**
  String get map_legend;

  /// No description provided for @scanner_map.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get scanner_map;

  /// No description provided for @structured_openMap.
  ///
  /// In en, this message translates to:
  /// **'Open map'**
  String get structured_openMap;

  /// No description provided for @structured_addToCalendar.
  ///
  /// In en, this message translates to:
  /// **'Add to calendar'**
  String get structured_addToCalendar;

  /// No description provided for @structured_details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get structured_details;

  /// No description provided for @structured_sos.
  ///
  /// In en, this message translates to:
  /// **'SOS'**
  String get structured_sos;

  /// No description provided for @structured_event.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get structured_event;

  /// No description provided for @structured_notice.
  ///
  /// In en, this message translates to:
  /// **'Notice'**
  String get structured_notice;

  /// No description provided for @structured_repeaterStatus.
  ///
  /// In en, this message translates to:
  /// **'Repeater status'**
  String get structured_repeaterStatus;

  /// No description provided for @repeaterStatus_stateCritical.
  ///
  /// In en, this message translates to:
  /// **'critical'**
  String get repeaterStatus_stateCritical;

  /// No description provided for @repeaterStatus_stateVeryLow.
  ///
  /// In en, this message translates to:
  /// **'very low'**
  String get repeaterStatus_stateVeryLow;

  /// No description provided for @repeaterStatus_stateLow.
  ///
  /// In en, this message translates to:
  /// **'low'**
  String get repeaterStatus_stateLow;

  /// No description provided for @repeaterStatus_stateOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get repeaterStatus_stateOk;

  /// No description provided for @repeaterStatus_waiting.
  ///
  /// In en, this message translates to:
  /// **'waiting for its advert'**
  String get repeaterStatus_waiting;

  /// No description provided for @repeaterStatus_unreachable.
  ///
  /// In en, this message translates to:
  /// **'unreachable'**
  String get repeaterStatus_unreachable;

  /// No description provided for @repeaterStatus_noReading.
  ///
  /// In en, this message translates to:
  /// **'no reading'**
  String get repeaterStatus_noReading;

  /// No description provided for @repeaterStatus_tx.
  ///
  /// In en, this message translates to:
  /// **'TX {value}'**
  String repeaterStatus_tx(String value);

  /// No description provided for @repeaterStatus_repeatOn.
  ///
  /// In en, this message translates to:
  /// **'repeat on'**
  String get repeaterStatus_repeatOn;

  /// No description provided for @repeaterStatus_repeatOff.
  ///
  /// In en, this message translates to:
  /// **'repeat off'**
  String get repeaterStatus_repeatOff;

  /// No description provided for @repeaterStatus_minutes.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String repeaterStatus_minutes(int count);

  /// No description provided for @repeaterStatus_hours.
  ///
  /// In en, this message translates to:
  /// **'{count} h'**
  String repeaterStatus_hours(int count);

  /// No description provided for @repeaterStatus_days.
  ///
  /// In en, this message translates to:
  /// **'{count} d'**
  String repeaterStatus_days(int count);

  /// No description provided for @repeaterStatus_ago.
  ///
  /// In en, this message translates to:
  /// **'{time} ago'**
  String repeaterStatus_ago(String time);

  /// No description provided for @repeaterStatus_nextPoll.
  ///
  /// In en, this message translates to:
  /// **'next poll in {time}'**
  String repeaterStatus_nextPoll(String time);

  /// No description provided for @repeaterStatus_missed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 missed poll} other{{count} missed polls}}'**
  String repeaterStatus_missed(int count);

  /// No description provided for @repeaterStatus_was.
  ///
  /// In en, this message translates to:
  /// **'was {state}'**
  String repeaterStatus_was(String state);

  /// No description provided for @repeaterStatus_lastStage.
  ///
  /// In en, this message translates to:
  /// **'last stage {state}'**
  String repeaterStatus_lastStage(String state);

  /// No description provided for @repeaterStatus_for.
  ///
  /// In en, this message translates to:
  /// **'for {name}'**
  String repeaterStatus_for(String name);

  /// No description provided for @repeaterStatus_readingIgnored.
  ///
  /// In en, this message translates to:
  /// **'reading {value} ignored'**
  String repeaterStatus_readingIgnored(String value);

  /// No description provided for @repeaterStatus_page.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {pages}'**
  String repeaterStatus_page(int page, int pages);

  /// No description provided for @repeaterStatus_dryRun.
  ///
  /// In en, this message translates to:
  /// **'Simulation only'**
  String get repeaterStatus_dryRun;

  /// No description provided for @structured_allDay.
  ///
  /// In en, this message translates to:
  /// **'All day'**
  String get structured_allDay;

  /// No description provided for @structured_calendarFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the calendar'**
  String get structured_calendarFailed;

  /// No description provided for @structured_today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get structured_today;

  /// No description provided for @structured_tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get structured_tomorrow;

  /// No description provided for @structured_inDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{In 1 day} other{In {count} days}}'**
  String structured_inDays(int count);

  /// No description provided for @structured_past.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get structured_past;

  /// No description provided for @structured_dayOfDays.
  ///
  /// In en, this message translates to:
  /// **'Day {day} of {total}'**
  String structured_dayOfDays(int day, int total);

  /// No description provided for @structured_days.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String structured_days(int count);

  /// No description provided for @dialog_eventEndDate.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get dialog_eventEndDate;

  /// No description provided for @dialog_eventSameDay.
  ///
  /// In en, this message translates to:
  /// **'Same day'**
  String get dialog_eventSameDay;

  /// No description provided for @structured_map.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get structured_map;

  /// No description provided for @structured_navigate.
  ///
  /// In en, this message translates to:
  /// **'Navigate'**
  String get structured_navigate;

  /// No description provided for @route_otherApp.
  ///
  /// In en, this message translates to:
  /// **'Open in another app'**
  String get route_otherApp;

  /// No description provided for @navigate_otherApp.
  ///
  /// In en, this message translates to:
  /// **'Another app'**
  String get navigate_otherApp;

  /// No description provided for @navigate_showDownload.
  ///
  /// In en, this message translates to:
  /// **'Show download'**
  String get navigate_showDownload;

  /// No description provided for @navigate_pickStart.
  ///
  /// In en, this message translates to:
  /// **'Pick a start'**
  String get navigate_pickStart;

  /// No description provided for @navigate_routingMissing.
  ///
  /// In en, this message translates to:
  /// **'Offline routing for {region} isn\'t on this phone.'**
  String navigate_routingMissing(String region);

  /// No description provided for @navigate_routingSize.
  ///
  /// In en, this message translates to:
  /// **'Its download is {size}.'**
  String navigate_routingSize(String size);

  /// No description provided for @navigate_noRoutingHere.
  ///
  /// In en, this message translates to:
  /// **'There\'s no offline routing for this area yet.'**
  String get navigate_noRoutingHere;

  /// No description provided for @navigate_noPosition.
  ///
  /// In en, this message translates to:
  /// **'No GPS location. Pick a start on the map, or use another app.'**
  String get navigate_noPosition;

  /// No description provided for @structured_channel.
  ///
  /// In en, this message translates to:
  /// **'Channel'**
  String get structured_channel;

  /// No description provided for @structured_contact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get structured_contact;

  /// No description provided for @structured_room.
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get structured_room;

  /// No description provided for @structured_repeater.
  ///
  /// In en, this message translates to:
  /// **'Repeater'**
  String get structured_repeater;

  /// No description provided for @structured_sensor.
  ///
  /// In en, this message translates to:
  /// **'Sensor'**
  String get structured_sensor;

  /// No description provided for @structured_joinChannel.
  ///
  /// In en, this message translates to:
  /// **'Join channel'**
  String get structured_joinChannel;

  /// No description provided for @structured_addContact.
  ///
  /// In en, this message translates to:
  /// **'Add contact'**
  String get structured_addContact;

  /// No description provided for @structured_addRoom.
  ///
  /// In en, this message translates to:
  /// **'Add room'**
  String get structured_addRoom;

  /// No description provided for @structured_addRepeater.
  ///
  /// In en, this message translates to:
  /// **'Add repeater'**
  String get structured_addRepeater;

  /// No description provided for @structured_addSensor.
  ///
  /// In en, this message translates to:
  /// **'Add sensor'**
  String get structured_addSensor;

  /// No description provided for @structured_open.
  ///
  /// In en, this message translates to:
  /// **'Open chat'**
  String get structured_open;

  /// No description provided for @structured_added.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get structured_added;

  /// No description provided for @tray_add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get tray_add;

  /// No description provided for @tray_myLocation.
  ///
  /// In en, this message translates to:
  /// **'My location'**
  String get tray_myLocation;

  /// No description provided for @tray_pointOnMap.
  ///
  /// In en, this message translates to:
  /// **'Point on map'**
  String get tray_pointOnMap;

  /// No description provided for @tray_sos.
  ///
  /// In en, this message translates to:
  /// **'SOS'**
  String get tray_sos;

  /// No description provided for @tray_event.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get tray_event;

  /// No description provided for @tray_notice.
  ///
  /// In en, this message translates to:
  /// **'Notice'**
  String get tray_notice;

  /// No description provided for @tray_noRadioPosition.
  ///
  /// In en, this message translates to:
  /// **'Your radio has no location yet. Pick one on the map.'**
  String get tray_noRadioPosition;

  /// No description provided for @location_sendPositionOnly.
  ///
  /// In en, this message translates to:
  /// **'Only the position'**
  String get location_sendPositionOnly;

  /// No description provided for @location_sendWithMotion.
  ///
  /// In en, this message translates to:
  /// **'Position, heading, speed and altitude'**
  String get location_sendWithMotion;

  /// In the My location and Point on map dialogs, and as the tooltip of a location card's time chip: when the sender was there, or will be (a date and a time).
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get location_time;

  /// The Time row's value until a time is picked: the location goes without one, as the message's own send time says when.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get location_timeNow;

  /// No description provided for @location_motionNotKnown.
  ///
  /// In en, this message translates to:
  /// **'Heading and speed aren\'t known yet'**
  String get location_motionNotKnown;

  /// No description provided for @add_title.
  ///
  /// In en, this message translates to:
  /// **'New Channel or Contact'**
  String get add_title;

  /// No description provided for @add_or.
  ///
  /// In en, this message translates to:
  /// **'Or'**
  String get add_or;

  /// No description provided for @add_hashtagRow.
  ///
  /// In en, this message translates to:
  /// **'Join a hashtag channel'**
  String get add_hashtagRow;

  /// No description provided for @add_hashtagRowHelp.
  ///
  /// In en, this message translates to:
  /// **'Type its name after the #'**
  String get add_hashtagRowHelp;

  /// No description provided for @add_keyRow.
  ///
  /// In en, this message translates to:
  /// **'Enter a name and a key'**
  String get add_keyRow;

  /// No description provided for @add_keyRowHelp.
  ///
  /// In en, this message translates to:
  /// **'A channel\'s secret key, or a contact\'s public key'**
  String get add_keyRowHelp;

  /// No description provided for @add_name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get add_name;

  /// No description provided for @add_key.
  ///
  /// In en, this message translates to:
  /// **'Key'**
  String get add_key;

  /// No description provided for @add_keyInvalid.
  ///
  /// In en, this message translates to:
  /// **'A channel\'s key is 32 characters, a contact\'s 64.'**
  String get add_keyInvalid;

  /// No description provided for @add_typePerson.
  ///
  /// In en, this message translates to:
  /// **'Person'**
  String get add_typePerson;

  /// No description provided for @add_box.
  ///
  /// In en, this message translates to:
  /// **'Paste or type'**
  String get add_box;

  /// No description provided for @add_boxHint.
  ///
  /// In en, this message translates to:
  /// **'A meshcore:// link, <key:type:name>, #hashtag or a key'**
  String get add_boxHint;

  /// No description provided for @add_paste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get add_paste;

  /// No description provided for @add_clipboardEmpty.
  ///
  /// In en, this message translates to:
  /// **'There\'s nothing to paste.'**
  String get add_clipboardEmpty;

  /// No description provided for @add_unreadableTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to add yet'**
  String get add_unreadableTitle;

  /// No description provided for @add_unreadable.
  ///
  /// In en, this message translates to:
  /// **'For a contact: a meshcore:// link, <key:type:name>, a contact card or a 64-character key. For a channel: a meshcore:// link, a #hashtag, or a 32-character secret key with its name.'**
  String get add_unreadable;

  /// No description provided for @add_contactName.
  ///
  /// In en, this message translates to:
  /// **'Name (optional)'**
  String get add_contactName;

  /// No description provided for @add_scanInstructions.
  ///
  /// In en, this message translates to:
  /// **'Scan a contact or channel QR code'**
  String get add_scanInstructions;

  /// No description provided for @add_scanUnreadable.
  ///
  /// In en, this message translates to:
  /// **'That QR code isn\'t a contact or a channel.'**
  String get add_scanUnreadable;

  /// No description provided for @copy_link.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get copy_link;

  /// No description provided for @copy_asText.
  ///
  /// In en, this message translates to:
  /// **'Copy as text'**
  String get copy_asText;

  /// No description provided for @share_asText.
  ///
  /// In en, this message translates to:
  /// **'As text'**
  String get share_asText;

  /// No description provided for @dialog_insert.
  ///
  /// In en, this message translates to:
  /// **'Insert'**
  String get dialog_insert;

  /// No description provided for @dialog_eventTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get dialog_eventTitle;

  /// No description provided for @dialog_eventDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get dialog_eventDate;

  /// No description provided for @dialog_eventStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get dialog_eventStart;

  /// No description provided for @dialog_eventEnd.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get dialog_eventEnd;

  /// No description provided for @dialog_eventNoEnd.
  ///
  /// In en, this message translates to:
  /// **'No end time'**
  String get dialog_eventNoEnd;

  /// No description provided for @dialog_eventPlace.
  ///
  /// In en, this message translates to:
  /// **'Place (optional)'**
  String get dialog_eventPlace;

  /// No description provided for @dialog_pickOnMap.
  ///
  /// In en, this message translates to:
  /// **'Pick on map'**
  String get dialog_pickOnMap;

  /// No description provided for @dialog_sosTitle.
  ///
  /// In en, this message translates to:
  /// **'Send SOS'**
  String get dialog_sosTitle;

  /// No description provided for @dialog_sosText.
  ///
  /// In en, this message translates to:
  /// **'What happened?'**
  String get dialog_sosText;

  /// No description provided for @sos_alsoPublic.
  ///
  /// In en, this message translates to:
  /// **'Also send to Public'**
  String get sos_alsoPublic;

  /// No description provided for @sos_alsoPublicHint.
  ///
  /// In en, this message translates to:
  /// **'Anyone in range can read it and your location. Sent once.'**
  String get sos_alsoPublicHint;

  /// No description provided for @sos_askingRadio.
  ///
  /// In en, this message translates to:
  /// **'Asking the radio for its location…'**
  String get sos_askingRadio;

  /// No description provided for @sos_positionFrom.
  ///
  /// In en, this message translates to:
  /// **'Radio location from {time} ({age})'**
  String sos_positionFrom(String time, String age);

  /// No description provided for @sos_positionNotNew.
  ///
  /// In en, this message translates to:
  /// **'No new location. Last known {time} ({age}).'**
  String sos_positionNotNew(String time, String age);

  /// No description provided for @sos_positionAgeUnknown.
  ///
  /// In en, this message translates to:
  /// **'Last known location, age unknown.'**
  String get sos_positionAgeUnknown;

  /// No description provided for @sos_positionTyped.
  ///
  /// In en, this message translates to:
  /// **'Your own location: every repeat sends it.'**
  String get sos_positionTyped;

  /// No description provided for @sos_repeats.
  ///
  /// In en, this message translates to:
  /// **'Repeats every 2 min with your location until you cancel; every 5 min after a Got it.'**
  String get sos_repeats;

  /// No description provided for @sos_publicOnce.
  ///
  /// In en, this message translates to:
  /// **'In Public it goes once.'**
  String get sos_publicOnce;

  /// No description provided for @sos_traxOnly.
  ///
  /// In en, this message translates to:
  /// **'TRAX mode: only TRAX radios hear it.'**
  String get sos_traxOnly;

  /// No description provided for @sos_replacesOther.
  ///
  /// In en, this message translates to:
  /// **'This cancels your SOS in {chat}.'**
  String sos_replacesOther(String chat);

  /// No description provided for @sos_active.
  ///
  /// In en, this message translates to:
  /// **'Your SOS is active'**
  String get sos_active;

  /// No description provided for @sos_lastSent.
  ///
  /// In en, this message translates to:
  /// **'Last sent {time}'**
  String sos_lastSent(String time);

  /// No description provided for @sos_waitingForRadio.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the radio to send it'**
  String get sos_waitingForRadio;

  /// No description provided for @sos_gotItBy.
  ///
  /// In en, this message translates to:
  /// **'Got it ({count}): {names}'**
  String sos_gotItBy(int count, String names);

  /// No description provided for @sos_noGotIt.
  ///
  /// In en, this message translates to:
  /// **'No Got it yet'**
  String get sos_noGotIt;

  /// No description provided for @sos_cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel SOS'**
  String get sos_cancel;

  /// No description provided for @sos_cancelBody.
  ///
  /// In en, this message translates to:
  /// **'Everyone in {chat} gets \"SOS cancelled\".'**
  String sos_cancelBody(String chat);

  /// No description provided for @sos_keep.
  ///
  /// In en, this message translates to:
  /// **'Keep SOS'**
  String get sos_keep;

  /// No description provided for @sos_cancelPending.
  ///
  /// In en, this message translates to:
  /// **'SOS cancelled. Sends when the radio connects.'**
  String get sos_cancelPending;

  /// No description provided for @sos_stopped.
  ///
  /// In en, this message translates to:
  /// **'SOS stopped when MeshTrax closed. Last sent {time}.'**
  String sos_stopped(String time);

  /// No description provided for @sos_sendAgain.
  ///
  /// In en, this message translates to:
  /// **'Send again'**
  String get sos_sendAgain;

  /// No description provided for @sos_gotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get sos_gotIt;

  /// No description provided for @sos_updated.
  ///
  /// In en, this message translates to:
  /// **'Updated {time}'**
  String sos_updated(String time);

  /// No description provided for @sos_cancelledAt.
  ///
  /// In en, this message translates to:
  /// **'Cancelled {time}'**
  String sos_cancelledAt(String time);

  /// No description provided for @sos_sentAt.
  ///
  /// In en, this message translates to:
  /// **'Sent {time}'**
  String sos_sentAt(String time);

  /// No description provided for @sos_activeLastSent.
  ///
  /// In en, this message translates to:
  /// **'Your SOS is active · last sent {time}'**
  String sos_activeLastSent(String time);

  /// No description provided for @sos_activeWaiting.
  ///
  /// In en, this message translates to:
  /// **'Your SOS is active · waiting for the radio'**
  String get sos_activeWaiting;

  /// No description provided for @sos_stoppedSendAgain.
  ///
  /// In en, this message translates to:
  /// **'Your SOS stopped · Send again'**
  String get sos_stoppedSendAgain;

  /// No description provided for @sos_cancelledWaiting.
  ///
  /// In en, this message translates to:
  /// **'SOS cancelled · waiting for the radio'**
  String get sos_cancelledWaiting;

  /// No description provided for @sos_dndStepsSamsung.
  ///
  /// In en, this message translates to:
  /// **'Settings opens on Do not disturb. Tap App notifications, then Add apps, pick MeshTrax and turn on SOS alerts only.'**
  String get sos_dndStepsSamsung;

  /// No description provided for @sos_dndStepsOther.
  ///
  /// In en, this message translates to:
  /// **'Settings opens on SOS alerts: turn on Override Do Not Disturb. If your phone has no such switch there, open Do Not Disturb, find the apps allowed to interrupt, add MeshTrax and turn on SOS alerts.'**
  String get sos_dndStepsOther;

  /// No description provided for @notification_sosChannel.
  ///
  /// In en, this message translates to:
  /// **'SOS alerts'**
  String get notification_sosChannel;

  /// No description provided for @notification_sosChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'An SOS sent to you or to a chat you are in'**
  String get notification_sosChannelDescription;

  /// No description provided for @notification_sosFrom.
  ///
  /// In en, this message translates to:
  /// **'SOS from {name}'**
  String notification_sosFrom(String name);

  /// No description provided for @notification_sosCancelledBy.
  ///
  /// In en, this message translates to:
  /// **'SOS cancelled by {name}'**
  String notification_sosCancelledBy(String name);

  /// No description provided for @notification_mySosChannel.
  ///
  /// In en, this message translates to:
  /// **'Your SOS'**
  String get notification_mySosChannel;

  /// No description provided for @notification_mySosChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Your own SOS, while it is active'**
  String get notification_mySosChannelDescription;

  /// No description provided for @appSettings_sosAlerts.
  ///
  /// In en, this message translates to:
  /// **'SOS alerts'**
  String get appSettings_sosAlerts;

  /// No description provided for @appSettings_sosAlways.
  ///
  /// In en, this message translates to:
  /// **'An SOS always alerts, even in a muted chat or with message notifications off.'**
  String get appSettings_sosAlways;

  /// No description provided for @appSettings_sosThroughDnd.
  ///
  /// In en, this message translates to:
  /// **'It sounds through Do Not Disturb.'**
  String get appSettings_sosThroughDnd;

  /// No description provided for @appSettings_sosLetThroughDnd.
  ///
  /// In en, this message translates to:
  /// **'Do Not Disturb silences it. Tap to let it through.'**
  String get appSettings_sosLetThroughDnd;

  /// No description provided for @appSettings_sosBlocked.
  ///
  /// In en, this message translates to:
  /// **'The phone has SOS alerts turned off. Tap to turn them on.'**
  String get appSettings_sosBlocked;

  /// No description provided for @appSettings_sosApple.
  ///
  /// In en, this message translates to:
  /// **'Focus and silent mode can still silence it on this device.'**
  String get appSettings_sosApple;

  /// No description provided for @appSettings_sosOff.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off, so SOS alerts are off too.'**
  String get appSettings_sosOff;

  /// No description provided for @dialog_noticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Notice'**
  String get dialog_noticeTitle;

  /// No description provided for @dialog_noticeText.
  ///
  /// In en, this message translates to:
  /// **'What should everyone know?'**
  String get dialog_noticeText;

  /// No description provided for @dialog_labelTitle.
  ///
  /// In en, this message translates to:
  /// **'Point on map'**
  String get dialog_labelTitle;

  /// No description provided for @dialog_note.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get dialog_note;

  /// No description provided for @paste_convertLocation.
  ///
  /// In en, this message translates to:
  /// **'Looks like a maps link. Convert it to a Location?'**
  String get paste_convertLocation;

  /// No description provided for @paste_convertEvent.
  ///
  /// In en, this message translates to:
  /// **'Looks like a calendar share. Convert it to an Event?'**
  String get paste_convertEvent;

  /// No description provided for @paste_convert.
  ///
  /// In en, this message translates to:
  /// **'Convert'**
  String get paste_convert;

  /// No description provided for @paste_resolveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not resolve the link'**
  String get paste_resolveFailed;

  /// No description provided for @paste_shortLinkNoPosition.
  ///
  /// In en, this message translates to:
  /// **'This short link has no location in it. Open it in your maps app and copy the coordinates.'**
  String get paste_shortLinkNoPosition;

  /// No description provided for @pinned_dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get pinned_dismiss;

  /// No description provided for @tray_gif.
  ///
  /// In en, this message translates to:
  /// **'GIF'**
  String get tray_gif;

  /// No description provided for @link_joinChannelBody.
  ///
  /// In en, this message translates to:
  /// **'Join channel {name}?'**
  String link_joinChannelBody(String name);

  /// No description provided for @link_addContactBody.
  ///
  /// In en, this message translates to:
  /// **'Add {name} to your contacts?'**
  String link_addContactBody(String name);

  /// No description provided for @link_alreadyJoined.
  ///
  /// In en, this message translates to:
  /// **'You are already in {name}'**
  String link_alreadyJoined(String name);

  /// No description provided for @link_channelJoined.
  ///
  /// In en, this message translates to:
  /// **'Joined {name}'**
  String link_channelJoined(String name);

  /// No description provided for @map_pickPositionHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the map to pick a location'**
  String get map_pickPositionHint;

  /// No description provided for @map_legendMesh.
  ///
  /// In en, this message translates to:
  /// **'Mesh'**
  String get map_legendMesh;

  /// No description provided for @chartLegend_title.
  ///
  /// In en, this message translates to:
  /// **'Chart symbols'**
  String get chartLegend_title;

  /// No description provided for @chartLegend_sectionBuoys.
  ///
  /// In en, this message translates to:
  /// **'Buoys and beacons'**
  String get chartLegend_sectionBuoys;

  /// No description provided for @chartLegend_sectionLights.
  ///
  /// In en, this message translates to:
  /// **'Lights'**
  String get chartLegend_sectionLights;

  /// No description provided for @chartLegend_sectionHazards.
  ///
  /// In en, this message translates to:
  /// **'Hazards'**
  String get chartLegend_sectionHazards;

  /// No description provided for @chartLegend_sectionTides.
  ///
  /// In en, this message translates to:
  /// **'Tides and currents'**
  String get chartLegend_sectionTides;

  /// No description provided for @chartLegend_sectionDepths.
  ///
  /// In en, this message translates to:
  /// **'Depths and seabed'**
  String get chartLegend_sectionDepths;

  /// No description provided for @chartLegend_sectionAreas.
  ///
  /// In en, this message translates to:
  /// **'Areas, lanes and lines'**
  String get chartLegend_sectionAreas;

  /// No description provided for @chartLegend_sectionLandmarks.
  ///
  /// In en, this message translates to:
  /// **'Landmarks'**
  String get chartLegend_sectionLandmarks;

  /// No description provided for @chartLegend_sectionAbbreviations.
  ///
  /// In en, this message translates to:
  /// **'Abbreviations'**
  String get chartLegend_sectionAbbreviations;

  /// No description provided for @chartLegend_chartNo1.
  ///
  /// In en, this message translates to:
  /// **'Every chart symbol: U.S. Chart No. 1'**
  String get chartLegend_chartNo1;

  /// No description provided for @chartLegend_portBuoy.
  ///
  /// In en, this message translates to:
  /// **'Green can buoy'**
  String get chartLegend_portBuoy;

  /// No description provided for @chartLegend_portBuoyHint.
  ///
  /// In en, this message translates to:
  /// **'Keep it on your left coming in from sea'**
  String get chartLegend_portBuoyHint;

  /// No description provided for @chartLegend_starboardBuoy.
  ///
  /// In en, this message translates to:
  /// **'Red nun buoy'**
  String get chartLegend_starboardBuoy;

  /// No description provided for @chartLegend_starboardBuoyHint.
  ///
  /// In en, this message translates to:
  /// **'Keep it on your right coming in: red, right, returning'**
  String get chartLegend_starboardBuoyHint;

  /// No description provided for @chartLegend_junctionBuoy.
  ///
  /// In en, this message translates to:
  /// **'Banded buoy'**
  String get chartLegend_junctionBuoy;

  /// No description provided for @chartLegend_junctionBuoyHint.
  ///
  /// In en, this message translates to:
  /// **'A channel junction: treat it as the colour of its top band'**
  String get chartLegend_junctionBuoyHint;

  /// No description provided for @chartLegend_safeWaterBuoy.
  ///
  /// In en, this message translates to:
  /// **'Red and white stripes'**
  String get chartLegend_safeWaterBuoy;

  /// No description provided for @chartLegend_safeWaterBuoyHint.
  ///
  /// In en, this message translates to:
  /// **'Safe water all around, often at a channel entrance'**
  String get chartLegend_safeWaterBuoyHint;

  /// No description provided for @chartLegend_isolatedDangerBuoy.
  ///
  /// In en, this message translates to:
  /// **'Black and red bands'**
  String get chartLegend_isolatedDangerBuoy;

  /// No description provided for @chartLegend_isolatedDangerBuoyHint.
  ///
  /// In en, this message translates to:
  /// **'A small danger with safe water around it: keep clear'**
  String get chartLegend_isolatedDangerBuoyHint;

  /// No description provided for @chartLegend_specialBuoy.
  ///
  /// In en, this message translates to:
  /// **'Yellow buoy'**
  String get chartLegend_specialBuoy;

  /// No description provided for @chartLegend_specialBuoyHint.
  ///
  /// In en, this message translates to:
  /// **'Special purpose, not for steering by: anchorage, cable, research'**
  String get chartLegend_specialBuoyHint;

  /// No description provided for @chartLegend_cardinalBuoy.
  ///
  /// In en, this message translates to:
  /// **'Black and yellow'**
  String get chartLegend_cardinalBuoy;

  /// No description provided for @chartLegend_cardinalBuoyHint.
  ///
  /// In en, this message translates to:
  /// **'Cardinal mark: pass on the side it\'s named for (rare in the US)'**
  String get chartLegend_cardinalBuoyHint;

  /// No description provided for @chartLegend_mooringBuoy.
  ///
  /// In en, this message translates to:
  /// **'Mooring buoy'**
  String get chartLegend_mooringBuoy;

  /// No description provided for @chartLegend_portBeacon.
  ///
  /// In en, this message translates to:
  /// **'Green square daybeacon'**
  String get chartLegend_portBeacon;

  /// No description provided for @chartLegend_portBeaconHint.
  ///
  /// In en, this message translates to:
  /// **'Like a green buoy: keep it on your left coming in'**
  String get chartLegend_portBeaconHint;

  /// No description provided for @chartLegend_starboardBeacon.
  ///
  /// In en, this message translates to:
  /// **'Red triangle daybeacon'**
  String get chartLegend_starboardBeacon;

  /// No description provided for @chartLegend_starboardBeaconHint.
  ///
  /// In en, this message translates to:
  /// **'Like a red buoy: keep it on your right coming in'**
  String get chartLegend_starboardBeaconHint;

  /// No description provided for @chartLegend_otherBeacon.
  ///
  /// In en, this message translates to:
  /// **'Diamond daybeacon'**
  String get chartLegend_otherBeacon;

  /// No description provided for @chartLegend_otherBeaconHint.
  ///
  /// In en, this message translates to:
  /// **'Information or a warning, not a side of the channel'**
  String get chartLegend_otherBeaconHint;

  /// No description provided for @chartLegend_beaconTower.
  ///
  /// In en, this message translates to:
  /// **'Light tower or beacon structure'**
  String get chartLegend_beaconTower;

  /// No description provided for @chartLegend_topmark.
  ///
  /// In en, this message translates to:
  /// **'Topmark'**
  String get chartLegend_topmark;

  /// No description provided for @chartLegend_topmarkHint.
  ///
  /// In en, this message translates to:
  /// **'The shape on top of a mark adds to its meaning'**
  String get chartLegend_topmarkHint;

  /// No description provided for @chartLegend_light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get chartLegend_light;

  /// No description provided for @chartLegend_lightHint.
  ///
  /// In en, this message translates to:
  /// **'The magenta flare marks a light; its label tells how it flashes'**
  String get chartLegend_lightHint;

  /// No description provided for @chartLegend_lightExample.
  ///
  /// In en, this message translates to:
  /// **'Flashing green, every 4 seconds'**
  String get chartLegend_lightExample;

  /// No description provided for @chartLegend_lightExampleHint.
  ///
  /// In en, this message translates to:
  /// **'A light\'s label: rhythm, colour, then period'**
  String get chartLegend_lightExampleHint;

  /// No description provided for @chartLegend_lightFixed.
  ///
  /// In en, this message translates to:
  /// **'Fixed'**
  String get chartLegend_lightFixed;

  /// No description provided for @chartLegend_lightFixedHint.
  ///
  /// In en, this message translates to:
  /// **'A steady light'**
  String get chartLegend_lightFixedHint;

  /// No description provided for @chartLegend_lightFlashing.
  ///
  /// In en, this message translates to:
  /// **'Flashing'**
  String get chartLegend_lightFlashing;

  /// No description provided for @chartLegend_lightFlashingHint.
  ///
  /// In en, this message translates to:
  /// **'Short flashes, longer dark between'**
  String get chartLegend_lightFlashingHint;

  /// No description provided for @chartLegend_lightGroup.
  ///
  /// In en, this message translates to:
  /// **'Group flashing'**
  String get chartLegend_lightGroup;

  /// No description provided for @chartLegend_lightGroupHint.
  ///
  /// In en, this message translates to:
  /// **'Flashes in groups, here 2, then dark'**
  String get chartLegend_lightGroupHint;

  /// No description provided for @chartLegend_lightComposite.
  ///
  /// In en, this message translates to:
  /// **'Composite group'**
  String get chartLegend_lightComposite;

  /// No description provided for @chartLegend_lightCompositeHint.
  ///
  /// In en, this message translates to:
  /// **'2 flashes, then 1: marks a channel junction'**
  String get chartLegend_lightCompositeHint;

  /// No description provided for @chartLegend_lightQuick.
  ///
  /// In en, this message translates to:
  /// **'Quick'**
  String get chartLegend_lightQuick;

  /// No description provided for @chartLegend_lightQuickHint.
  ///
  /// In en, this message translates to:
  /// **'About one flash a second'**
  String get chartLegend_lightQuickHint;

  /// No description provided for @chartLegend_lightIsophase.
  ///
  /// In en, this message translates to:
  /// **'Isophase'**
  String get chartLegend_lightIsophase;

  /// No description provided for @chartLegend_lightIsophaseHint.
  ///
  /// In en, this message translates to:
  /// **'Equal light and dark'**
  String get chartLegend_lightIsophaseHint;

  /// No description provided for @chartLegend_lightOcculting.
  ///
  /// In en, this message translates to:
  /// **'Occulting'**
  String get chartLegend_lightOcculting;

  /// No description provided for @chartLegend_lightOccultingHint.
  ///
  /// In en, this message translates to:
  /// **'On longer than off'**
  String get chartLegend_lightOccultingHint;

  /// No description provided for @chartLegend_lightMorse.
  ///
  /// In en, this message translates to:
  /// **'Morse code A'**
  String get chartLegend_lightMorse;

  /// No description provided for @chartLegend_lightMorseHint.
  ///
  /// In en, this message translates to:
  /// **'Short, long: safe water'**
  String get chartLegend_lightMorseHint;

  /// No description provided for @chartLegend_lightAlternating.
  ///
  /// In en, this message translates to:
  /// **'Alternating'**
  String get chartLegend_lightAlternating;

  /// No description provided for @chartLegend_lightAlternatingHint.
  ///
  /// In en, this message translates to:
  /// **'Changes colour'**
  String get chartLegend_lightAlternatingHint;

  /// No description provided for @chartLegend_lightColours.
  ///
  /// In en, this message translates to:
  /// **'White, red, green, yellow'**
  String get chartLegend_lightColours;

  /// No description provided for @chartLegend_lightPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get chartLegend_lightPeriod;

  /// No description provided for @chartLegend_lightPeriodHint.
  ///
  /// In en, this message translates to:
  /// **'Seconds for one full cycle'**
  String get chartLegend_lightPeriodHint;

  /// No description provided for @chartLegend_rock.
  ///
  /// In en, this message translates to:
  /// **'Underwater rock'**
  String get chartLegend_rock;

  /// No description provided for @chartLegend_rockHint.
  ///
  /// In en, this message translates to:
  /// **'Always covered, but may be shallow'**
  String get chartLegend_rockHint;

  /// No description provided for @chartLegend_rockAwash.
  ///
  /// In en, this message translates to:
  /// **'Rock awash'**
  String get chartLegend_rockAwash;

  /// No description provided for @chartLegend_rockAwashHint.
  ///
  /// In en, this message translates to:
  /// **'Near the surface at low tide'**
  String get chartLegend_rockAwashHint;

  /// No description provided for @chartLegend_rockCovers.
  ///
  /// In en, this message translates to:
  /// **'Rock that covers and uncovers'**
  String get chartLegend_rockCovers;

  /// No description provided for @chartLegend_rockCoversHint.
  ///
  /// In en, this message translates to:
  /// **'Shows at low tide, covered at high tide'**
  String get chartLegend_rockCoversHint;

  /// No description provided for @chartLegend_wreckDangerous.
  ///
  /// In en, this message translates to:
  /// **'Dangerous wreck'**
  String get chartLegend_wreckDangerous;

  /// No description provided for @chartLegend_wreckDangerousHint.
  ///
  /// In en, this message translates to:
  /// **'Shallow enough to hit'**
  String get chartLegend_wreckDangerousHint;

  /// No description provided for @chartLegend_wreck.
  ///
  /// In en, this message translates to:
  /// **'Wreck'**
  String get chartLegend_wreck;

  /// No description provided for @chartLegend_wreckHint.
  ///
  /// In en, this message translates to:
  /// **'Deep enough for boats on the surface; don\'t anchor'**
  String get chartLegend_wreckHint;

  /// No description provided for @chartLegend_wreckShowing.
  ///
  /// In en, this message translates to:
  /// **'Wreck showing'**
  String get chartLegend_wreckShowing;

  /// No description provided for @chartLegend_wreckShowingHint.
  ///
  /// In en, this message translates to:
  /// **'Part of it shows above the water'**
  String get chartLegend_wreckShowingHint;

  /// No description provided for @chartLegend_obstruction.
  ///
  /// In en, this message translates to:
  /// **'Obstruction'**
  String get chartLegend_obstruction;

  /// No description provided for @chartLegend_obstructionHint.
  ///
  /// In en, this message translates to:
  /// **'Something on the bottom; its depth when known'**
  String get chartLegend_obstructionHint;

  /// No description provided for @chartLegend_foulGround.
  ///
  /// In en, this message translates to:
  /// **'Foul ground'**
  String get chartLegend_foulGround;

  /// No description provided for @chartLegend_foulGroundHint.
  ///
  /// In en, this message translates to:
  /// **'Safe to pass over, but don\'t anchor or trawl'**
  String get chartLegend_foulGroundHint;

  /// No description provided for @chartLegend_hazardArea.
  ///
  /// In en, this message translates to:
  /// **'Edge of a danger area'**
  String get chartLegend_hazardArea;

  /// No description provided for @chartLegend_hazardAreaHint.
  ///
  /// In en, this message translates to:
  /// **'Rocks, wrecks or obstructions inside'**
  String get chartLegend_hazardAreaHint;

  /// No description provided for @chartLegend_pile.
  ///
  /// In en, this message translates to:
  /// **'Pile or post'**
  String get chartLegend_pile;

  /// No description provided for @chartLegend_floodStream.
  ///
  /// In en, this message translates to:
  /// **'Flood stream'**
  String get chartLegend_floodStream;

  /// No description provided for @chartLegend_floodStreamHint.
  ///
  /// In en, this message translates to:
  /// **'Tidal stream while the tide rises'**
  String get chartLegend_floodStreamHint;

  /// No description provided for @chartLegend_ebbStream.
  ///
  /// In en, this message translates to:
  /// **'Ebb stream'**
  String get chartLegend_ebbStream;

  /// No description provided for @chartLegend_ebbStreamHint.
  ///
  /// In en, this message translates to:
  /// **'Tidal stream while the tide falls'**
  String get chartLegend_ebbStreamHint;

  /// No description provided for @chartLegend_current.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get chartLegend_current;

  /// No description provided for @chartLegend_currentHint.
  ///
  /// In en, this message translates to:
  /// **'Flows the same way whatever the tide'**
  String get chartLegend_currentHint;

  /// No description provided for @chartLegend_rips.
  ///
  /// In en, this message translates to:
  /// **'Tide rips or eddies'**
  String get chartLegend_rips;

  /// No description provided for @chartLegend_ripsHint.
  ///
  /// In en, this message translates to:
  /// **'Rough, swirling water'**
  String get chartLegend_ripsHint;

  /// No description provided for @chartLegend_breakers.
  ///
  /// In en, this message translates to:
  /// **'Breakers'**
  String get chartLegend_breakers;

  /// No description provided for @chartLegend_breakersHint.
  ///
  /// In en, this message translates to:
  /// **'Waves breaking over shallows'**
  String get chartLegend_breakersHint;

  /// No description provided for @chartLegend_sounding.
  ///
  /// In en, this message translates to:
  /// **'Sounding'**
  String get chartLegend_sounding;

  /// No description provided for @chartLegend_soundingHint.
  ///
  /// In en, this message translates to:
  /// **'Depth at an average low tide'**
  String get chartLegend_soundingHint;

  /// No description provided for @chartLegend_depthContour.
  ///
  /// In en, this message translates to:
  /// **'Depth contour'**
  String get chartLegend_depthContour;

  /// No description provided for @chartLegend_depthContourHint.
  ///
  /// In en, this message translates to:
  /// **'Its label gives the depth'**
  String get chartLegend_depthContourHint;

  /// No description provided for @chartLegend_drying.
  ///
  /// In en, this message translates to:
  /// **'Dries at low tide'**
  String get chartLegend_drying;

  /// No description provided for @chartLegend_dredged.
  ///
  /// In en, this message translates to:
  /// **'Dredged channel'**
  String get chartLegend_dredged;

  /// No description provided for @chartLegend_dredgedHint.
  ///
  /// In en, this message translates to:
  /// **'Kept to the depth shown'**
  String get chartLegend_dredgedHint;

  /// No description provided for @chartLegend_swept.
  ///
  /// In en, this message translates to:
  /// **'Swept area'**
  String get chartLegend_swept;

  /// No description provided for @chartLegend_sweptHint.
  ///
  /// In en, this message translates to:
  /// **'Checked clear to the depth shown'**
  String get chartLegend_sweptHint;

  /// No description provided for @chartLegend_unsurveyed.
  ///
  /// In en, this message translates to:
  /// **'Unsurveyed'**
  String get chartLegend_unsurveyed;

  /// No description provided for @chartLegend_unsurveyedHint.
  ///
  /// In en, this message translates to:
  /// **'No depths measured'**
  String get chartLegend_unsurveyedHint;

  /// No description provided for @chartLegend_weed.
  ///
  /// In en, this message translates to:
  /// **'Kelp or weed'**
  String get chartLegend_weed;

  /// No description provided for @chartLegend_restricted.
  ///
  /// In en, this message translates to:
  /// **'Restricted area'**
  String get chartLegend_restricted;

  /// No description provided for @chartLegend_restrictedHint.
  ///
  /// In en, this message translates to:
  /// **'Entry limited; the ticks point inside'**
  String get chartLegend_restrictedHint;

  /// No description provided for @chartLegend_regulatedLimit.
  ///
  /// In en, this message translates to:
  /// **'Limit of a regulated area'**
  String get chartLegend_regulatedLimit;

  /// No description provided for @chartLegend_regulatedLimitHint.
  ///
  /// In en, this message translates to:
  /// **'Anchorage, cable area, firing area and more: see its label'**
  String get chartLegend_regulatedLimitHint;

  /// No description provided for @chartLegend_greyLimit.
  ///
  /// In en, this message translates to:
  /// **'Spoil ground, fishing ground or farm'**
  String get chartLegend_greyLimit;

  /// No description provided for @chartLegend_anchorage.
  ///
  /// In en, this message translates to:
  /// **'Anchorage'**
  String get chartLegend_anchorage;

  /// No description provided for @chartLegend_anchorBerth.
  ///
  /// In en, this message translates to:
  /// **'Anchor berth'**
  String get chartLegend_anchorBerth;

  /// No description provided for @chartLegend_noAnchoring.
  ///
  /// In en, this message translates to:
  /// **'No anchoring'**
  String get chartLegend_noAnchoring;

  /// No description provided for @chartLegend_caution.
  ///
  /// In en, this message translates to:
  /// **'Caution area'**
  String get chartLegend_caution;

  /// No description provided for @chartLegend_cautionHint.
  ///
  /// In en, this message translates to:
  /// **'Take extra care here'**
  String get chartLegend_cautionHint;

  /// No description provided for @chartLegend_trafficLane.
  ///
  /// In en, this message translates to:
  /// **'Traffic lane'**
  String get chartLegend_trafficLane;

  /// No description provided for @chartLegend_trafficLaneHint.
  ///
  /// In en, this message translates to:
  /// **'Big ships, one way: cross at right angles'**
  String get chartLegend_trafficLaneHint;

  /// No description provided for @chartLegend_separationZone.
  ///
  /// In en, this message translates to:
  /// **'Separation zone'**
  String get chartLegend_separationZone;

  /// No description provided for @chartLegend_separationZoneHint.
  ///
  /// In en, this message translates to:
  /// **'Between traffic lanes: keep out'**
  String get chartLegend_separationZoneHint;

  /// No description provided for @chartLegend_precautionary.
  ///
  /// In en, this message translates to:
  /// **'Precautionary area'**
  String get chartLegend_precautionary;

  /// No description provided for @chartLegend_precautionaryHint.
  ///
  /// In en, this message translates to:
  /// **'Ships converge: take care'**
  String get chartLegend_precautionaryHint;

  /// No description provided for @chartLegend_fairway.
  ///
  /// In en, this message translates to:
  /// **'Fairway'**
  String get chartLegend_fairway;

  /// No description provided for @chartLegend_fairwayHint.
  ///
  /// In en, this message translates to:
  /// **'A main channel'**
  String get chartLegend_fairwayHint;

  /// No description provided for @chartLegend_track.
  ///
  /// In en, this message translates to:
  /// **'Recommended track'**
  String get chartLegend_track;

  /// No description provided for @chartLegend_ferry.
  ///
  /// In en, this message translates to:
  /// **'Ferry route'**
  String get chartLegend_ferry;

  /// No description provided for @chartLegend_leadingLine.
  ///
  /// In en, this message translates to:
  /// **'Leading line'**
  String get chartLegend_leadingLine;

  /// No description provided for @chartLegend_leadingLineHint.
  ///
  /// In en, this message translates to:
  /// **'Line up its two marks to stay in the channel'**
  String get chartLegend_leadingLineHint;

  /// No description provided for @chartLegend_cable.
  ///
  /// In en, this message translates to:
  /// **'Submarine cable'**
  String get chartLegend_cable;

  /// No description provided for @chartLegend_cableHint.
  ///
  /// In en, this message translates to:
  /// **'Don\'t anchor'**
  String get chartLegend_cableHint;

  /// No description provided for @chartLegend_pipeline.
  ///
  /// In en, this message translates to:
  /// **'Submarine pipeline'**
  String get chartLegend_pipeline;

  /// No description provided for @chartLegend_pipelineHint.
  ///
  /// In en, this message translates to:
  /// **'Don\'t anchor'**
  String get chartLegend_pipelineHint;

  /// No description provided for @chartLegend_overhead.
  ///
  /// In en, this message translates to:
  /// **'Overhead cable'**
  String get chartLegend_overhead;

  /// No description provided for @chartLegend_overheadHint.
  ///
  /// In en, this message translates to:
  /// **'Its clearance is labelled VC'**
  String get chartLegend_overheadHint;

  /// No description provided for @chartLegend_tower.
  ///
  /// In en, this message translates to:
  /// **'Tower'**
  String get chartLegend_tower;

  /// No description provided for @chartLegend_windTurbine.
  ///
  /// In en, this message translates to:
  /// **'Wind turbine'**
  String get chartLegend_windTurbine;

  /// No description provided for @chartLegend_chimney.
  ///
  /// In en, this message translates to:
  /// **'Chimney'**
  String get chartLegend_chimney;

  /// No description provided for @chartLegend_mast.
  ///
  /// In en, this message translates to:
  /// **'Mast or antenna'**
  String get chartLegend_mast;

  /// No description provided for @chartLegend_church.
  ///
  /// In en, this message translates to:
  /// **'Church or spire'**
  String get chartLegend_church;

  /// No description provided for @chartLegend_flagstaff.
  ///
  /// In en, this message translates to:
  /// **'Flagstaff'**
  String get chartLegend_flagstaff;

  /// No description provided for @chartLegend_dome.
  ///
  /// In en, this message translates to:
  /// **'Dome'**
  String get chartLegend_dome;

  /// No description provided for @chartLegend_landmark.
  ///
  /// In en, this message translates to:
  /// **'Other landmark'**
  String get chartLegend_landmark;

  /// No description provided for @chartLegend_abbrAnch.
  ///
  /// In en, this message translates to:
  /// **'Anchorage'**
  String get chartLegend_abbrAnch;

  /// No description provided for @chartLegend_abbrWk.
  ///
  /// In en, this message translates to:
  /// **'Wreck'**
  String get chartLegend_abbrWk;

  /// No description provided for @chartLegend_abbrBr.
  ///
  /// In en, this message translates to:
  /// **'Breakers'**
  String get chartLegend_abbrBr;

  /// No description provided for @chartLegend_abbrWd.
  ///
  /// In en, this message translates to:
  /// **'Weed'**
  String get chartLegend_abbrWd;

  /// No description provided for @chartLegend_abbrVar.
  ///
  /// In en, this message translates to:
  /// **'Magnetic variation'**
  String get chartLegend_abbrVar;

  /// No description provided for @chartLegend_abbrVc.
  ///
  /// In en, this message translates to:
  /// **'Vertical clearance under a bridge or cable'**
  String get chartLegend_abbrVc;

  /// No description provided for @chartLegend_abbrTr.
  ///
  /// In en, this message translates to:
  /// **'Tower'**
  String get chartLegend_abbrTr;

  /// No description provided for @chartLegend_abbrCh.
  ///
  /// In en, this message translates to:
  /// **'Church'**
  String get chartLegend_abbrCh;

  /// No description provided for @chartLegend_abbrChy.
  ///
  /// In en, this message translates to:
  /// **'Chimney'**
  String get chartLegend_abbrChy;

  /// No description provided for @chartLegend_abbrFs.
  ///
  /// In en, this message translates to:
  /// **'Flagstaff'**
  String get chartLegend_abbrFs;

  /// No description provided for @chartLegend_abbrTk.
  ///
  /// In en, this message translates to:
  /// **'Tank'**
  String get chartLegend_abbrTk;

  /// No description provided for @chartLegend_abbrRBn.
  ///
  /// In en, this message translates to:
  /// **'Radio beacon'**
  String get chartLegend_abbrRBn;

  /// No description provided for @chartLegend_abbrCg.
  ///
  /// In en, this message translates to:
  /// **'Coast Guard station'**
  String get chartLegend_abbrCg;

  /// No description provided for @chartLegend_abbrRacon.
  ///
  /// In en, this message translates to:
  /// **'Radar beacon: shows on radar'**
  String get chartLegend_abbrRacon;

  /// No description provided for @chartLegend_abbrFog.
  ///
  /// In en, this message translates to:
  /// **'Fog signal: horn, bell, gong, whistle or siren'**
  String get chartLegend_abbrFog;

  /// No description provided for @chartLegend_abbrVAis.
  ///
  /// In en, this message translates to:
  /// **'Virtual aid: shown only on AIS'**
  String get chartLegend_abbrVAis;

  /// No description provided for @chartLegend_depthRange.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String chartLegend_depthRange(String from, String to);

  /// No description provided for @chartLegend_depthOver.
  ///
  /// In en, this message translates to:
  /// **'Deeper than {depth}'**
  String chartLegend_depthOver(String depth);

  /// No description provided for @parkLegend_title.
  ///
  /// In en, this message translates to:
  /// **'Park and trail symbols'**
  String get parkLegend_title;

  /// No description provided for @parkLegend_campsite.
  ///
  /// In en, this message translates to:
  /// **'Campsite'**
  String get parkLegend_campsite;

  /// No description provided for @parkLegend_picnicSite.
  ///
  /// In en, this message translates to:
  /// **'Picnic site'**
  String get parkLegend_picnicSite;

  /// No description provided for @parkLegend_shelter.
  ///
  /// In en, this message translates to:
  /// **'Shelter'**
  String get parkLegend_shelter;

  /// No description provided for @parkLegend_toilets.
  ///
  /// In en, this message translates to:
  /// **'Toilets'**
  String get parkLegend_toilets;

  /// No description provided for @parkLegend_drinkingWater.
  ///
  /// In en, this message translates to:
  /// **'Drinking water'**
  String get parkLegend_drinkingWater;

  /// No description provided for @parkLegend_parking.
  ///
  /// In en, this message translates to:
  /// **'Parking'**
  String get parkLegend_parking;

  /// No description provided for @parkLegend_viewpoint.
  ///
  /// In en, this message translates to:
  /// **'Viewpoint'**
  String get parkLegend_viewpoint;

  /// No description provided for @parkLegend_attraction.
  ///
  /// In en, this message translates to:
  /// **'Attraction'**
  String get parkLegend_attraction;

  /// No description provided for @parkLegend_gate.
  ///
  /// In en, this message translates to:
  /// **'Gate'**
  String get parkLegend_gate;

  /// No description provided for @parkLegend_telephone.
  ///
  /// In en, this message translates to:
  /// **'Telephone'**
  String get parkLegend_telephone;

  /// No description provided for @parkLegend_information.
  ///
  /// In en, this message translates to:
  /// **'Information board'**
  String get parkLegend_information;

  /// No description provided for @parkLegend_guidepost.
  ///
  /// In en, this message translates to:
  /// **'Guidepost'**
  String get parkLegend_guidepost;

  /// No description provided for @roadLegend_title.
  ///
  /// In en, this message translates to:
  /// **'Roads, trails and lines'**
  String get roadLegend_title;

  /// No description provided for @roadLegend_freeway.
  ///
  /// In en, this message translates to:
  /// **'Freeway'**
  String get roadLegend_freeway;

  /// No description provided for @roadLegend_majorRoad.
  ///
  /// In en, this message translates to:
  /// **'Highway or major road'**
  String get roadLegend_majorRoad;

  /// No description provided for @roadLegend_road.
  ///
  /// In en, this message translates to:
  /// **'Road'**
  String get roadLegend_road;

  /// No description provided for @roadLegend_track.
  ///
  /// In en, this message translates to:
  /// **'Dirt road or track'**
  String get roadLegend_track;

  /// No description provided for @roadLegend_trail.
  ///
  /// In en, this message translates to:
  /// **'Trail'**
  String get roadLegend_trail;

  /// No description provided for @roadLegend_walkway.
  ///
  /// In en, this message translates to:
  /// **'Walkway or bike path'**
  String get roadLegend_walkway;

  /// No description provided for @roadLegend_interstate.
  ///
  /// In en, this message translates to:
  /// **'Interstate'**
  String get roadLegend_interstate;

  /// No description provided for @roadLegend_usRoute.
  ///
  /// In en, this message translates to:
  /// **'US highway'**
  String get roadLegend_usRoute;

  /// No description provided for @roadLegend_stateRoute.
  ///
  /// In en, this message translates to:
  /// **'State route'**
  String get roadLegend_stateRoute;

  /// No description provided for @roadLegend_autobahn.
  ///
  /// In en, this message translates to:
  /// **'Autobahn (Germany)'**
  String get roadLegend_autobahn;

  /// No description provided for @roadLegend_bundesstrasse.
  ///
  /// In en, this message translates to:
  /// **'Bundesstraße (Germany)'**
  String get roadLegend_bundesstrasse;

  /// No description provided for @roadLegend_railway.
  ///
  /// In en, this message translates to:
  /// **'Railway'**
  String get roadLegend_railway;

  /// No description provided for @roadLegend_stream.
  ///
  /// In en, this message translates to:
  /// **'River or stream'**
  String get roadLegend_stream;

  /// No description provided for @roadLegend_contour.
  ///
  /// In en, this message translates to:
  /// **'Contour line'**
  String get roadLegend_contour;

  /// No description provided for @roadLegend_park.
  ///
  /// In en, this message translates to:
  /// **'Park boundary'**
  String get roadLegend_park;

  /// No description provided for @roadLegend_wilderness.
  ///
  /// In en, this message translates to:
  /// **'Wilderness or national forest'**
  String get roadLegend_wilderness;

  /// No description provided for @roadLegend_boundary.
  ///
  /// In en, this message translates to:
  /// **'State or county line'**
  String get roadLegend_boundary;

  /// No description provided for @dialog_noticeExpires.
  ///
  /// In en, this message translates to:
  /// **'Expires'**
  String get dialog_noticeExpires;

  /// No description provided for @dialog_noticeNoExpiry.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get dialog_noticeNoExpiry;

  /// No description provided for @dialog_noticeExpiryRequired.
  ///
  /// In en, this message translates to:
  /// **'Pick a date (required in a room)'**
  String get dialog_noticeExpiryRequired;

  /// No description provided for @dialog_noticeExpiryTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get dialog_noticeExpiryTime;

  /// No description provided for @dialog_noticeEndOfDay.
  ///
  /// In en, this message translates to:
  /// **'End of day'**
  String get dialog_noticeEndOfDay;

  /// No description provided for @structured_until.
  ///
  /// In en, this message translates to:
  /// **'Until {when}'**
  String structured_until(String when);

  /// No description provided for @structured_expired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get structured_expired;

  /// No description provided for @structured_announcement.
  ///
  /// In en, this message translates to:
  /// **'Announcement'**
  String get structured_announcement;

  /// No description provided for @structured_locationOf.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s location'**
  String structured_locationOf(String name);

  /// No description provided for @reaction_searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search emoji'**
  String get reaction_searchHint;

  /// No description provided for @reaction_noResults.
  ///
  /// In en, this message translates to:
  /// **'No emoji found'**
  String get reaction_noResults;

  /// No description provided for @share_qrAndLink.
  ///
  /// In en, this message translates to:
  /// **'Share QR code and link'**
  String get share_qrAndLink;

  /// No description provided for @share_roomTitle.
  ///
  /// In en, this message translates to:
  /// **'Share Room'**
  String get share_roomTitle;

  /// No description provided for @share_contactTitle.
  ///
  /// In en, this message translates to:
  /// **'Share Contact'**
  String get share_contactTitle;

  /// No description provided for @share_roomInstructions.
  ///
  /// In en, this message translates to:
  /// **'Scan to add this room. You\'ll need its password to log in.'**
  String get share_roomInstructions;

  /// No description provided for @share_contactInstructions.
  ///
  /// In en, this message translates to:
  /// **'Scan to add this contact.'**
  String get share_contactInstructions;

  /// No description provided for @clearChat_body.
  ///
  /// In en, this message translates to:
  /// **'Delete messages from this chat on this device. New messages still arrive here.'**
  String get clearChat_body;

  /// No description provided for @clearChat_olderThanDay.
  ///
  /// In en, this message translates to:
  /// **'Older than 1 day'**
  String get clearChat_olderThanDay;

  /// No description provided for @clearChat_olderThanWeek.
  ///
  /// In en, this message translates to:
  /// **'Older than 1 week'**
  String get clearChat_olderThanWeek;

  /// No description provided for @clearChat_olderThanMonth.
  ///
  /// In en, this message translates to:
  /// **'Older than 1 month'**
  String get clearChat_olderThanMonth;

  /// No description provided for @clearChat_everything.
  ///
  /// In en, this message translates to:
  /// **'All messages'**
  String get clearChat_everything;

  /// No description provided for @chats_markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get chats_markAllRead;

  /// No description provided for @chats_markAllReadBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Mark 1 chat as read?} other{Mark {count} chats as read?}}'**
  String chats_markAllReadBody(int count);

  /// No description provided for @chats_markRead.
  ///
  /// In en, this message translates to:
  /// **'Mark read'**
  String get chats_markRead;

  /// No description provided for @chats_nothingUnread.
  ///
  /// In en, this message translates to:
  /// **'No unread messages'**
  String get chats_nothingUnread;

  /// No description provided for @chats_markShownReadBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Mark the 1 chat shown as read?} other{Mark the {count} chats shown as read?}}'**
  String chats_markShownReadBody(int count);

  /// No description provided for @chats_filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get chats_filterAll;

  /// No description provided for @chats_filterUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get chats_filterUnread;

  /// No description provided for @chats_filterChannels.
  ///
  /// In en, this message translates to:
  /// **'Channels'**
  String get chats_filterChannels;

  /// No description provided for @chats_filterPeople.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get chats_filterPeople;

  /// No description provided for @chats_filterRooms.
  ///
  /// In en, this message translates to:
  /// **'Rooms'**
  String get chats_filterRooms;

  /// No description provided for @chats_filterEmpty.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, channels{No channels} people{No chats with people} rooms{No rooms} other{No chats}}'**
  String chats_filterEmpty(String kind);

  /// No description provided for @chats_filterEmptyUnread.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, channels{No unread channels} people{No unread chats with people} rooms{No unread rooms} other{No unread chats}}'**
  String chats_filterEmptyUnread(String kind);

  /// No description provided for @chats_filterShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get chats_filterShowAll;

  /// No description provided for @chats_draft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get chats_draft;

  /// After the trip channel's name in Chats while TRAX mode is on: the active TRAX channel.
  ///
  /// In en, this message translates to:
  /// **'TRAX'**
  String get chats_traxLabel;

  /// No description provided for @chats_muted.
  ///
  /// In en, this message translates to:
  /// **'Muted'**
  String get chats_muted;

  /// No description provided for @chats_pin.
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get chats_pin;

  /// No description provided for @chats_unpin.
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get chats_unpin;

  /// No description provided for @chats_pinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get chats_pinned;

  /// Snack bar when a user tries to pin a chat while the most allowed are pinned.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You can pin 1 chat} other{You can pin up to {count} chats}}'**
  String chats_pinLimit(int count);

  /// No description provided for @chatIcon_change.
  ///
  /// In en, this message translates to:
  /// **'Change icon'**
  String get chatIcon_change;

  /// Under the chat's name in the Change icon sheet: the icon is kept on this phone and nobody else sees it.
  ///
  /// In en, this message translates to:
  /// **'Only on this phone'**
  String get chatIcon_onlyHere;

  /// No description provided for @chatIcon_emoji.
  ///
  /// In en, this message translates to:
  /// **'Emoji'**
  String get chatIcon_emoji;

  /// No description provided for @chatIcon_icons.
  ///
  /// In en, this message translates to:
  /// **'Icons'**
  String get chatIcon_icons;

  /// No description provided for @chatIcon_photo.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get chatIcon_photo;

  /// No description provided for @chatIcon_moreEmoji.
  ///
  /// In en, this message translates to:
  /// **'More emoji'**
  String get chatIcon_moreEmoji;

  /// No description provided for @chatIcon_pickEmoji.
  ///
  /// In en, this message translates to:
  /// **'Pick an emoji'**
  String get chatIcon_pickEmoji;

  /// No description provided for @chatIcon_choosePhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose photo'**
  String get chatIcon_choosePhoto;

  /// No description provided for @chatIcon_takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get chatIcon_takePhoto;

  /// No description provided for @chatIcon_remove.
  ///
  /// In en, this message translates to:
  /// **'Remove icon'**
  String get chatIcon_remove;

  /// No description provided for @chatIcon_cropTitle.
  ///
  /// In en, this message translates to:
  /// **'Move and scale'**
  String get chatIcon_cropTitle;

  /// No description provided for @chatIcon_usePhoto.
  ///
  /// In en, this message translates to:
  /// **'Use photo'**
  String get chatIcon_usePhoto;

  /// Names of the icons a chat can be given, read out by screen readers and shown on a long press
  ///
  /// In en, this message translates to:
  /// **'MeshTrax'**
  String get chatIconName_trax;

  /// No description provided for @chatIconName_tower.
  ///
  /// In en, this message translates to:
  /// **'Tower'**
  String get chatIconName_tower;

  /// No description provided for @chatIconName_radio.
  ///
  /// In en, this message translates to:
  /// **'Radio'**
  String get chatIconName_radio;

  /// No description provided for @chatIconName_test.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get chatIconName_test;

  /// No description provided for @chatIconName_signal.
  ///
  /// In en, this message translates to:
  /// **'Signal'**
  String get chatIconName_signal;

  /// No description provided for @chatIconName_bot.
  ///
  /// In en, this message translates to:
  /// **'Bot'**
  String get chatIconName_bot;

  /// No description provided for @chatIconName_sos.
  ///
  /// In en, this message translates to:
  /// **'SOS'**
  String get chatIconName_sos;

  /// No description provided for @chatIconName_alert.
  ///
  /// In en, this message translates to:
  /// **'Alert'**
  String get chatIconName_alert;

  /// No description provided for @chatIconName_medical.
  ///
  /// In en, this message translates to:
  /// **'Medical'**
  String get chatIconName_medical;

  /// No description provided for @chatIconName_fire.
  ///
  /// In en, this message translates to:
  /// **'Fire'**
  String get chatIconName_fire;

  /// No description provided for @chatIconName_quake.
  ///
  /// In en, this message translates to:
  /// **'Earthquake'**
  String get chatIconName_quake;

  /// No description provided for @chatIconName_power.
  ///
  /// In en, this message translates to:
  /// **'Power'**
  String get chatIconName_power;

  /// No description provided for @chatIconName_weather.
  ///
  /// In en, this message translates to:
  /// **'Weather'**
  String get chatIconName_weather;

  /// No description provided for @chatIconName_sun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get chatIconName_sun;

  /// No description provided for @chatIconName_snow.
  ///
  /// In en, this message translates to:
  /// **'Snow'**
  String get chatIconName_snow;

  /// No description provided for @chatIconName_mountain.
  ///
  /// In en, this message translates to:
  /// **'Mountain'**
  String get chatIconName_mountain;

  /// No description provided for @chatIconName_forest.
  ///
  /// In en, this message translates to:
  /// **'Forest'**
  String get chatIconName_forest;

  /// No description provided for @chatIconName_water.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get chatIconName_water;

  /// No description provided for @chatIconName_map.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get chatIconName_map;

  /// No description provided for @chatIconName_flag.
  ///
  /// In en, this message translates to:
  /// **'Flag'**
  String get chatIconName_flag;

  /// No description provided for @chatIconName_camp.
  ///
  /// In en, this message translates to:
  /// **'Camp'**
  String get chatIconName_camp;

  /// No description provided for @chatIconName_waves.
  ///
  /// In en, this message translates to:
  /// **'Waves'**
  String get chatIconName_waves;

  /// No description provided for @chatIconName_sailing.
  ///
  /// In en, this message translates to:
  /// **'Sailing'**
  String get chatIconName_sailing;

  /// No description provided for @chatIconName_anchor.
  ///
  /// In en, this message translates to:
  /// **'Anchor'**
  String get chatIconName_anchor;

  /// No description provided for @chatIconName_hike.
  ///
  /// In en, this message translates to:
  /// **'Hiking'**
  String get chatIconName_hike;

  /// No description provided for @chatIconName_vehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get chatIconName_vehicle;

  /// No description provided for @chatIconName_motorcycle.
  ///
  /// In en, this message translates to:
  /// **'Motorcycle'**
  String get chatIconName_motorcycle;

  /// No description provided for @chatIconName_bicycle.
  ///
  /// In en, this message translates to:
  /// **'Bicycle'**
  String get chatIconName_bicycle;

  /// No description provided for @chatIconName_boat.
  ///
  /// In en, this message translates to:
  /// **'Boat'**
  String get chatIconName_boat;

  /// No description provided for @chatIconName_aircraft.
  ///
  /// In en, this message translates to:
  /// **'Aircraft'**
  String get chatIconName_aircraft;

  /// No description provided for @chatIconName_city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get chatIconName_city;

  /// No description provided for @chatIconName_home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get chatIconName_home;

  /// No description provided for @chatIconName_group.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get chatIconName_group;

  /// No description provided for @chatIconName_family.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get chatIconName_family;

  /// No description provided for @chatIconName_heart.
  ///
  /// In en, this message translates to:
  /// **'Heart'**
  String get chatIconName_heart;

  /// No description provided for @chatIconName_star.
  ///
  /// In en, this message translates to:
  /// **'Star'**
  String get chatIconName_star;

  /// No description provided for @chatIconName_chat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chatIconName_chat;

  /// No description provided for @chatIconName_news.
  ///
  /// In en, this message translates to:
  /// **'News'**
  String get chatIconName_news;

  /// No description provided for @chatIconName_event.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get chatIconName_event;

  /// No description provided for @chatIconName_fun.
  ///
  /// In en, this message translates to:
  /// **'Fun'**
  String get chatIconName_fun;

  /// No description provided for @chatIconName_book.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get chatIconName_book;

  /// No description provided for @chatIconName_code.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get chatIconName_code;

  /// No description provided for @contact_teleBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Blocked by your radio'**
  String get contact_teleBlockedTitle;

  /// No description provided for @contact_teleBlockedBody.
  ///
  /// In en, this message translates to:
  /// **'Your radio\'s privacy settings share this with nobody, so {name} won\'t get it. Change them so the contacts you allow get it?'**
  String contact_teleBlockedBody(String name);

  /// No description provided for @contact_teleNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get contact_teleNotNow;

  /// No description provided for @contact_teleRadioDenies.
  ///
  /// In en, this message translates to:
  /// **'Your radio shares this with nobody ({mode})'**
  String contact_teleRadioDenies(String mode);

  /// No description provided for @contact_teleRadioAllowsAll.
  ///
  /// In en, this message translates to:
  /// **'Your radio shares this with everyone ({mode})'**
  String contact_teleRadioAllowsAll(String mode);

  /// No description provided for @contact_sharesPosition.
  ///
  /// In en, this message translates to:
  /// **'Can get your location'**
  String get contact_sharesPosition;

  /// No description provided for @pathfinder_meshTitle.
  ///
  /// In en, this message translates to:
  /// **'A different mesh?'**
  String get pathfinder_meshTitle;

  /// No description provided for @pathfinder_meshSwitchBody.
  ///
  /// In en, this message translates to:
  /// **'Most repeaters heard since connecting are in the Pathfinder graph “{other}”, not “{graph}”. Switch to it?'**
  String pathfinder_meshSwitchBody(String other, String graph);

  /// No description provided for @pathfinder_meshSwitch.
  ///
  /// In en, this message translates to:
  /// **'Switch'**
  String get pathfinder_meshSwitch;

  /// No description provided for @pathfinder_meshKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep this one'**
  String get pathfinder_meshKeep;

  /// No description provided for @pathfinder_graphNameTitle.
  ///
  /// In en, this message translates to:
  /// **'Name the new graph'**
  String get pathfinder_graphNameTitle;

  /// No description provided for @pathfinder_graphNameHint.
  ///
  /// In en, this message translates to:
  /// **'For example, Washington'**
  String get pathfinder_graphNameHint;

  /// No description provided for @pathfinder_graphCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get pathfinder_graphCreate;

  /// No description provided for @route_pathPaved.
  ///
  /// In en, this message translates to:
  /// **'Paved'**
  String get route_pathPaved;

  /// No description provided for @route_pathDirt.
  ///
  /// In en, this message translates to:
  /// **'Dirt'**
  String get route_pathDirt;

  /// No description provided for @route_pathHiking.
  ///
  /// In en, this message translates to:
  /// **'Hiking'**
  String get route_pathHiking;

  /// No description provided for @route_minutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String route_minutes(int minutes);

  /// No description provided for @route_hoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String route_hoursMinutes(int hours, int minutes);

  /// No description provided for @route_to.
  ///
  /// In en, this message translates to:
  /// **'To {destination}'**
  String route_to(String destination);

  /// No description provided for @route_clear.
  ///
  /// In en, this message translates to:
  /// **'Clear route'**
  String get route_clear;

  /// No description provided for @route_finding.
  ///
  /// In en, this message translates to:
  /// **'Finding a route…'**
  String get route_finding;

  /// No description provided for @route_none.
  ///
  /// In en, this message translates to:
  /// **'No route found'**
  String get route_none;

  /// No description provided for @route_endsShortPaved.
  ///
  /// In en, this message translates to:
  /// **'Ends {distance} before {destination}, where the pavement ends.'**
  String route_endsShortPaved(String distance, String destination);

  /// No description provided for @route_endsShortDirt.
  ///
  /// In en, this message translates to:
  /// **'Ends {distance} before {destination}, where the road ends.'**
  String route_endsShortDirt(String distance, String destination);

  /// No description provided for @route_endsShortHiking.
  ///
  /// In en, this message translates to:
  /// **'Ends {distance} before {destination}, where the trails end.'**
  String route_endsShortHiking(String distance, String destination);

  /// No description provided for @route_directions.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get route_directions;

  /// No description provided for @route_here.
  ///
  /// In en, this message translates to:
  /// **'Route here'**
  String get route_here;

  /// No description provided for @route_destinationNow.
  ///
  /// In en, this message translates to:
  /// **'Destination now: {destination}'**
  String route_destinationNow(String destination);

  /// No description provided for @route_startNow.
  ///
  /// In en, this message translates to:
  /// **'Start now: {start}'**
  String route_startNow(String start);

  /// No description provided for @route_startNowYou.
  ///
  /// In en, this message translates to:
  /// **'Start now: your location'**
  String get route_startNowYou;

  /// No description provided for @route_from.
  ///
  /// In en, this message translates to:
  /// **'From {start}'**
  String route_from(String start);

  /// No description provided for @route_fromYou.
  ///
  /// In en, this message translates to:
  /// **'From your location'**
  String get route_fromYou;

  /// No description provided for @route_useMyPosition.
  ///
  /// In en, this message translates to:
  /// **'Use my location'**
  String get route_useMyPosition;

  /// No description provided for @route_noHeights.
  ///
  /// In en, this message translates to:
  /// **'No heights for this area.'**
  String get route_noHeights;

  /// No description provided for @route_noHeightsHiking.
  ///
  /// In en, this message translates to:
  /// **'No heights for this area, so the time leaves out climbs.'**
  String get route_noHeightsHiking;

  /// No description provided for @route_options.
  ///
  /// In en, this message translates to:
  /// **'Route options'**
  String get route_options;

  /// No description provided for @route_optionsReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get route_optionsReset;

  /// No description provided for @route_prefer.
  ///
  /// In en, this message translates to:
  /// **'Prefer'**
  String get route_prefer;

  /// No description provided for @route_dirtFastest.
  ///
  /// In en, this message translates to:
  /// **'Fastest'**
  String get route_dirtFastest;

  /// No description provided for @route_dirtBalanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get route_dirtBalanced;

  /// No description provided for @route_dirtDirect.
  ///
  /// In en, this message translates to:
  /// **'Most direct'**
  String get route_dirtDirect;

  /// No description provided for @route_dirtFastestHelp.
  ///
  /// In en, this message translates to:
  /// **'Dirt roads only where they\'re quicker.'**
  String get route_dirtFastestHelp;

  /// No description provided for @route_dirtBalancedHelp.
  ///
  /// In en, this message translates to:
  /// **'A dirt road when it saves real distance.'**
  String get route_dirtBalancedHelp;

  /// No description provided for @route_dirtDirectHelp.
  ///
  /// In en, this message translates to:
  /// **'The shortest way, however slow its tracks.'**
  String get route_dirtDirectHelp;

  /// No description provided for @route_avoid.
  ///
  /// In en, this message translates to:
  /// **'Avoid'**
  String get route_avoid;

  /// No description provided for @route_avoidHighways.
  ///
  /// In en, this message translates to:
  /// **'Highways'**
  String get route_avoidHighways;

  /// No description provided for @route_avoidTolls.
  ///
  /// In en, this message translates to:
  /// **'Tolls'**
  String get route_avoidTolls;

  /// No description provided for @route_avoidFerries.
  ///
  /// In en, this message translates to:
  /// **'Ferries'**
  String get route_avoidFerries;

  /// No description provided for @route_hardestTrail.
  ///
  /// In en, this message translates to:
  /// **'Hardest trail'**
  String get route_hardestTrail;

  /// No description provided for @route_trailT1.
  ///
  /// In en, this message translates to:
  /// **'T1 Hiking'**
  String get route_trailT1;

  /// No description provided for @route_trailT2.
  ///
  /// In en, this message translates to:
  /// **'T2 Mountain hiking'**
  String get route_trailT2;

  /// No description provided for @route_trailT3.
  ///
  /// In en, this message translates to:
  /// **'T3 Demanding mountain hiking'**
  String get route_trailT3;

  /// No description provided for @route_trailT4.
  ///
  /// In en, this message translates to:
  /// **'T4 Alpine hiking'**
  String get route_trailT4;

  /// No description provided for @route_trailT5.
  ///
  /// In en, this message translates to:
  /// **'T5 Demanding alpine hiking'**
  String get route_trailT5;

  /// No description provided for @route_trailT6.
  ///
  /// In en, this message translates to:
  /// **'T6 Difficult alpine hiking'**
  String get route_trailT6;

  /// No description provided for @route_climbs.
  ///
  /// In en, this message translates to:
  /// **'Climbs'**
  String get route_climbs;

  /// No description provided for @route_climbsAvoid.
  ///
  /// In en, this message translates to:
  /// **'Avoid'**
  String get route_climbsAvoid;

  /// No description provided for @route_climbsSome.
  ///
  /// In en, this message translates to:
  /// **'Some'**
  String get route_climbsSome;

  /// No description provided for @route_climbsAny.
  ///
  /// In en, this message translates to:
  /// **'Don\'t mind'**
  String get route_climbsAny;

  /// No description provided for @route_pace.
  ///
  /// In en, this message translates to:
  /// **'Pace'**
  String get route_pace;

  /// No description provided for @route_paceSlow.
  ///
  /// In en, this message translates to:
  /// **'Slow'**
  String get route_paceSlow;

  /// No description provided for @route_paceNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get route_paceNormal;

  /// No description provided for @route_paceFast.
  ///
  /// In en, this message translates to:
  /// **'Fast'**
  String get route_paceFast;

  /// No description provided for @place_nrhp.
  ///
  /// In en, this message translates to:
  /// **'National Register of Historic Places'**
  String get place_nrhp;

  /// No description provided for @place_textCredit.
  ///
  /// In en, this message translates to:
  /// **'Text: Wikipedia, CC BY-SA 4.0'**
  String get place_textCredit;

  /// No description provided for @place_readOnWikipedia.
  ///
  /// In en, this message translates to:
  /// **'Read on Wikipedia'**
  String get place_readOnWikipedia;

  /// No description provided for @place_photoCredit.
  ///
  /// In en, this message translates to:
  /// **'Photo: {author}, {licence}'**
  String place_photoCredit(String author, String licence);

  /// No description provided for @search_hint.
  ///
  /// In en, this message translates to:
  /// **'Search places, addresses or coordinates'**
  String get search_hint;

  /// No description provided for @search_noPlaces.
  ///
  /// In en, this message translates to:
  /// **'Download Points of interest to search places. Coordinates work without it.'**
  String get search_noPlaces;

  /// No description provided for @search_noResults.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get search_noResults;

  /// Where a place without a name is: next to a named place, park or village
  ///
  /// In en, this message translates to:
  /// **'near {name}'**
  String search_near(String name);

  /// No description provided for @coordFormat_decimalDegrees.
  ///
  /// In en, this message translates to:
  /// **'Decimal degrees'**
  String get coordFormat_decimalDegrees;

  /// No description provided for @coordFormat_degreesMinutes.
  ///
  /// In en, this message translates to:
  /// **'Degrees and minutes'**
  String get coordFormat_degreesMinutes;

  /// No description provided for @coordFormat_dms.
  ///
  /// In en, this message translates to:
  /// **'Degrees, minutes, seconds'**
  String get coordFormat_dms;

  /// No description provided for @coordFormat_utm.
  ///
  /// In en, this message translates to:
  /// **'UTM'**
  String get coordFormat_utm;

  /// No description provided for @coordFormat_mgrs.
  ///
  /// In en, this message translates to:
  /// **'MGRS / USNG'**
  String get coordFormat_mgrs;

  /// No description provided for @coordFormat_maidenhead.
  ///
  /// In en, this message translates to:
  /// **'Maidenhead grid'**
  String get coordFormat_maidenhead;

  /// No description provided for @coordFormat_geohash.
  ///
  /// In en, this message translates to:
  /// **'Geohash'**
  String get coordFormat_geohash;

  /// No description provided for @poiKind_peak.
  ///
  /// In en, this message translates to:
  /// **'Peak'**
  String get poiKind_peak;

  /// No description provided for @poiKind_volcano.
  ///
  /// In en, this message translates to:
  /// **'Volcano'**
  String get poiKind_volcano;

  /// No description provided for @poiKind_saddle.
  ///
  /// In en, this message translates to:
  /// **'Saddle'**
  String get poiKind_saddle;

  /// No description provided for @poiKind_pass.
  ///
  /// In en, this message translates to:
  /// **'Mountain pass'**
  String get poiKind_pass;

  /// No description provided for @poiKind_spring.
  ///
  /// In en, this message translates to:
  /// **'Spring'**
  String get poiKind_spring;

  /// No description provided for @poiKind_hotSpring.
  ///
  /// In en, this message translates to:
  /// **'Hot spring'**
  String get poiKind_hotSpring;

  /// No description provided for @poiKind_waterfall.
  ///
  /// In en, this message translates to:
  /// **'Waterfall'**
  String get poiKind_waterfall;

  /// No description provided for @poiKind_cave.
  ///
  /// In en, this message translates to:
  /// **'Cave'**
  String get poiKind_cave;

  /// No description provided for @poiKind_arch.
  ///
  /// In en, this message translates to:
  /// **'Arch'**
  String get poiKind_arch;

  /// No description provided for @poiKind_glacier.
  ///
  /// In en, this message translates to:
  /// **'Glacier'**
  String get poiKind_glacier;

  /// No description provided for @poiKind_rock.
  ///
  /// In en, this message translates to:
  /// **'Rock'**
  String get poiKind_rock;

  /// No description provided for @poiKind_cliff.
  ///
  /// In en, this message translates to:
  /// **'Cliff'**
  String get poiKind_cliff;

  /// No description provided for @poiKind_beach.
  ///
  /// In en, this message translates to:
  /// **'Beach'**
  String get poiKind_beach;

  /// No description provided for @poiKind_trailhead.
  ///
  /// In en, this message translates to:
  /// **'Trailhead'**
  String get poiKind_trailhead;

  /// No description provided for @poiKind_campground.
  ///
  /// In en, this message translates to:
  /// **'Campground'**
  String get poiKind_campground;

  /// No description provided for @poiKind_picnicSite.
  ///
  /// In en, this message translates to:
  /// **'Picnic site'**
  String get poiKind_picnicSite;

  /// No description provided for @poiKind_hut.
  ///
  /// In en, this message translates to:
  /// **'Hut'**
  String get poiKind_hut;

  /// No description provided for @poiKind_shelter.
  ///
  /// In en, this message translates to:
  /// **'Shelter'**
  String get poiKind_shelter;

  /// No description provided for @poiKind_drinkingWater.
  ///
  /// In en, this message translates to:
  /// **'Drinking water'**
  String get poiKind_drinkingWater;

  /// Under a spring in search results and on its place sheet. Desert springs are often dry or unsafe to drink untreated
  ///
  /// In en, this message translates to:
  /// **'May be dry or unsafe'**
  String get poiCaveat_spring;

  /// Under a drinking-water tap or water point in search results and on its place sheet. Taps out in parks are often turned off
  ///
  /// In en, this message translates to:
  /// **'May be turned off'**
  String get poiCaveat_drinkingWater;

  /// No description provided for @poiKind_toilets.
  ///
  /// In en, this message translates to:
  /// **'Toilets'**
  String get poiKind_toilets;

  /// No description provided for @poiKind_viewpoint.
  ///
  /// In en, this message translates to:
  /// **'Viewpoint'**
  String get poiKind_viewpoint;

  /// No description provided for @poiKind_attraction.
  ///
  /// In en, this message translates to:
  /// **'Attraction'**
  String get poiKind_attraction;

  /// No description provided for @poiKind_observatory.
  ///
  /// In en, this message translates to:
  /// **'Observatory'**
  String get poiKind_observatory;

  /// No description provided for @poiKind_zoo.
  ///
  /// In en, this message translates to:
  /// **'Zoo'**
  String get poiKind_zoo;

  /// No description provided for @poiKind_themePark.
  ///
  /// In en, this message translates to:
  /// **'Theme park'**
  String get poiKind_themePark;

  /// No description provided for @poiKind_placeOfWorship.
  ///
  /// In en, this message translates to:
  /// **'Place of worship'**
  String get poiKind_placeOfWorship;

  /// No description provided for @poiKind_mine.
  ///
  /// In en, this message translates to:
  /// **'Mine'**
  String get poiKind_mine;

  /// No description provided for @poiKind_mineShaft.
  ///
  /// In en, this message translates to:
  /// **'Mine shaft'**
  String get poiKind_mineShaft;

  /// No description provided for @poiKind_adit.
  ///
  /// In en, this message translates to:
  /// **'Adit'**
  String get poiKind_adit;

  /// No description provided for @poiKind_ghostTown.
  ///
  /// In en, this message translates to:
  /// **'Ghost town'**
  String get poiKind_ghostTown;

  /// No description provided for @poiKind_ruins.
  ///
  /// In en, this message translates to:
  /// **'Ruins'**
  String get poiKind_ruins;

  /// No description provided for @poiKind_monument.
  ///
  /// In en, this message translates to:
  /// **'Monument'**
  String get poiKind_monument;

  /// No description provided for @poiKind_memorial.
  ///
  /// In en, this message translates to:
  /// **'Memorial'**
  String get poiKind_memorial;

  /// No description provided for @poiKind_fort.
  ///
  /// In en, this message translates to:
  /// **'Fort'**
  String get poiKind_fort;

  /// No description provided for @poiKind_historic.
  ///
  /// In en, this message translates to:
  /// **'Historic place'**
  String get poiKind_historic;

  /// No description provided for @poiKind_rangerStation.
  ///
  /// In en, this message translates to:
  /// **'Ranger station'**
  String get poiKind_rangerStation;

  /// No description provided for @poiKind_visitorCenter.
  ///
  /// In en, this message translates to:
  /// **'Visitor center'**
  String get poiKind_visitorCenter;

  /// No description provided for @poiKind_hospital.
  ///
  /// In en, this message translates to:
  /// **'Hospital'**
  String get poiKind_hospital;

  /// No description provided for @poiKind_police.
  ///
  /// In en, this message translates to:
  /// **'Police'**
  String get poiKind_police;

  /// No description provided for @poiKind_fireStation.
  ///
  /// In en, this message translates to:
  /// **'Fire station'**
  String get poiKind_fireStation;

  /// No description provided for @poiKind_emergencyPhone.
  ///
  /// In en, this message translates to:
  /// **'Emergency phone'**
  String get poiKind_emergencyPhone;

  /// No description provided for @poiKind_fuel.
  ///
  /// In en, this message translates to:
  /// **'Fuel'**
  String get poiKind_fuel;

  /// No description provided for @poiKind_restArea.
  ///
  /// In en, this message translates to:
  /// **'Rest area'**
  String get poiKind_restArea;

  /// No description provided for @poiKind_travelCenter.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get poiKind_travelCenter;

  /// No description provided for @poiKind_museum.
  ///
  /// In en, this message translates to:
  /// **'Museum'**
  String get poiKind_museum;

  /// No description provided for @poiKind_city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get poiKind_city;

  /// No description provided for @poiKind_town.
  ///
  /// In en, this message translates to:
  /// **'Town'**
  String get poiKind_town;

  /// No description provided for @poiKind_locality.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get poiKind_locality;

  /// No description provided for @poiKind_lake.
  ///
  /// In en, this message translates to:
  /// **'Lake'**
  String get poiKind_lake;

  /// No description provided for @poiKind_river.
  ///
  /// In en, this message translates to:
  /// **'River'**
  String get poiKind_river;

  /// No description provided for @poiKind_valley.
  ///
  /// In en, this message translates to:
  /// **'Valley'**
  String get poiKind_valley;

  /// No description provided for @poiKind_range.
  ///
  /// In en, this message translates to:
  /// **'Mountain range'**
  String get poiKind_range;

  /// No description provided for @poiKind_trail.
  ///
  /// In en, this message translates to:
  /// **'Trail'**
  String get poiKind_trail;

  /// No description provided for @poiKind_dirtRoad.
  ///
  /// In en, this message translates to:
  /// **'Dirt road'**
  String get poiKind_dirtRoad;

  /// No description provided for @poiKind_road.
  ///
  /// In en, this message translates to:
  /// **'Road'**
  String get poiKind_road;

  /// No description provided for @poiKind_address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get poiKind_address;

  /// No description provided for @poiKind_place.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get poiKind_place;

  /// No description provided for @offlineMaps_kindRouting.
  ///
  /// In en, this message translates to:
  /// **'Trail routing'**
  String get offlineMaps_kindRouting;

  /// No description provided for @offlineMaps_kindRoutingDetail.
  ///
  /// In en, this message translates to:
  /// **'Routes on trails, dirt roads and paved roads'**
  String get offlineMaps_kindRoutingDetail;

  /// No description provided for @offlineMaps_kindPoi.
  ///
  /// In en, this message translates to:
  /// **'Points of interest'**
  String get offlineMaps_kindPoi;

  /// No description provided for @offlineMaps_kindPoiDetail.
  ///
  /// In en, this message translates to:
  /// **'Places to search for, with Wikipedia'**
  String get offlineMaps_kindPoiDetail;

  /// No description provided for @offlineMaps_kindAddresses.
  ///
  /// In en, this message translates to:
  /// **'Addresses'**
  String get offlineMaps_kindAddresses;

  /// No description provided for @offlineMaps_kindAddressesDetail.
  ///
  /// In en, this message translates to:
  /// **'House addresses to search for'**
  String get offlineMaps_kindAddressesDetail;

  /// No description provided for @offlineMaps_useDrive.
  ///
  /// In en, this message translates to:
  /// **'Use a drive'**
  String get offlineMaps_useDrive;

  /// No description provided for @offlineMaps_onDrive.
  ///
  /// In en, this message translates to:
  /// **'Maps on the drive {name}, from {date}'**
  String offlineMaps_onDrive(String name, String date);

  /// No description provided for @offlineMaps_backToInternet.
  ///
  /// In en, this message translates to:
  /// **'Back to internet'**
  String get offlineMaps_backToInternet;

  /// No description provided for @offlineMaps_keepOpen.
  ///
  /// In en, this message translates to:
  /// **'Installing from the drive. Keep MeshTrax open.'**
  String get offlineMaps_keepOpen;

  /// No description provided for @offlineMaps_driveRemoved.
  ///
  /// In en, this message translates to:
  /// **'The drive was removed. Showing internet maps.'**
  String get offlineMaps_driveRemoved;

  /// No description provided for @offlineMaps_readingDrive.
  ///
  /// In en, this message translates to:
  /// **'Reading the drive…'**
  String get offlineMaps_readingDrive;

  /// No description provided for @offlineMaps_noMapsOnDrive.
  ///
  /// In en, this message translates to:
  /// **'No MeshTrax maps there. Choose the MeshTrax-maps folder on the drive.'**
  String get offlineMaps_noMapsOnDrive;

  /// No description provided for @offlineMaps_driveError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read the drive: {error}'**
  String offlineMaps_driveError(String error);

  /// No description provided for @offlineMaps_stopDriveTitle.
  ///
  /// In en, this message translates to:
  /// **'Stop installing from the drive?'**
  String get offlineMaps_stopDriveTitle;

  /// No description provided for @offlineMaps_stopDriveBody.
  ///
  /// In en, this message translates to:
  /// **'What\'s already installed stays on this device.'**
  String get offlineMaps_stopDriveBody;

  /// No description provided for @offlineMaps_stopDrive.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get offlineMaps_stopDrive;

  /// No description provided for @offlineMaps_keepInstalling.
  ///
  /// In en, this message translates to:
  /// **'Keep installing'**
  String get offlineMaps_keepInstalling;

  /// No description provided for @offlineMaps_install.
  ///
  /// In en, this message translates to:
  /// **'Install {size}'**
  String offlineMaps_install(String size);

  /// No description provided for @offlineMaps_installTotal.
  ///
  /// In en, this message translates to:
  /// **'Install'**
  String get offlineMaps_installTotal;

  /// No description provided for @offlineMaps_routingDriveOlder.
  ///
  /// In en, this message translates to:
  /// **'This device has newer routing than the drive.'**
  String get offlineMaps_routingDriveOlder;

  /// No description provided for @offlineMaps_routingDriveIncomplete.
  ///
  /// In en, this message translates to:
  /// **'The drive\'s routing doesn\'t cover every region on this device.'**
  String get offlineMaps_routingDriveIncomplete;

  /// No description provided for @offlineMaps_kindWaterRouting.
  ///
  /// In en, this message translates to:
  /// **'Water routing'**
  String get offlineMaps_kindWaterRouting;

  /// No description provided for @offlineMaps_kindWaterRoutingDetail.
  ///
  /// In en, this message translates to:
  /// **'Routes on the water'**
  String get offlineMaps_kindWaterRoutingDetail;

  /// No description provided for @offlineMaps_waterRoutingWithChart.
  ///
  /// In en, this message translates to:
  /// **'Routes on the water. Its chart comes too.'**
  String get offlineMaps_waterRoutingWithChart;

  /// No description provided for @offlineMaps_waterRoutingUpdatesChart.
  ///
  /// In en, this message translates to:
  /// **'Routes on the water. Its chart updates too.'**
  String get offlineMaps_waterRoutingUpdatesChart;

  /// No description provided for @offlineMaps_waterRoutingRebuilding.
  ///
  /// In en, this message translates to:
  /// **'Being rebuilt for new charts'**
  String get offlineMaps_waterRoutingRebuilding;

  /// No description provided for @map_search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get map_search;

  /// No description provided for @map_fullScreen.
  ///
  /// In en, this message translates to:
  /// **'Full screen'**
  String get map_fullScreen;

  /// No description provided for @map_leaveFullScreen.
  ///
  /// In en, this message translates to:
  /// **'Leave full screen'**
  String get map_leaveFullScreen;

  /// No description provided for @map_fullScreenHintBack.
  ///
  /// In en, this message translates to:
  /// **'To leave full screen, press Back or tap the same button.'**
  String get map_fullScreenHintBack;

  /// No description provided for @map_fullScreenHintTap.
  ///
  /// In en, this message translates to:
  /// **'To leave full screen, tap the same button.'**
  String get map_fullScreenHintTap;

  /// No description provided for @map_fullScreenHintKey.
  ///
  /// In en, this message translates to:
  /// **'To leave full screen, press Esc or click the same button.'**
  String get map_fullScreenHintKey;

  /// No description provided for @route_fromHere.
  ///
  /// In en, this message translates to:
  /// **'Route from here'**
  String get route_fromHere;

  /// No description provided for @route_startSet.
  ///
  /// In en, this message translates to:
  /// **'Route start set. Now choose where to go.'**
  String get route_startSet;

  /// No description provided for @route_noStart.
  ///
  /// In en, this message translates to:
  /// **'No starting location. Long-press the map and choose Route from here.'**
  String get route_noStart;

  /// No description provided for @route_noData.
  ///
  /// In en, this message translates to:
  /// **'Download Trail routing for this region in Offline maps.'**
  String get route_noData;

  /// No description provided for @route_pin.
  ///
  /// In en, this message translates to:
  /// **'Dropped pin'**
  String get route_pin;

  /// No description provided for @water_yourBoat.
  ///
  /// In en, this message translates to:
  /// **'Your boat'**
  String get water_yourBoat;

  /// No description provided for @water_yourBoatIntro.
  ///
  /// In en, this message translates to:
  /// **'Every trip on the water keeps to these. Change them later in Route options.'**
  String get water_yourBoatIntro;

  /// No description provided for @water_boatDraft.
  ///
  /// In en, this message translates to:
  /// **'{draft} draft + {keel}'**
  String water_boatDraft(String draft, String keel);

  /// No description provided for @water_boatOffLand.
  ///
  /// In en, this message translates to:
  /// **'{distance} off land'**
  String water_boatOffLand(String distance);

  /// No description provided for @water_boatMast.
  ///
  /// In en, this message translates to:
  /// **'{height} mast'**
  String water_boatMast(String height);

  /// No description provided for @water_classRestricted.
  ///
  /// In en, this message translates to:
  /// **'Restricted area'**
  String get water_classRestricted;

  /// No description provided for @water_classCaution.
  ///
  /// In en, this message translates to:
  /// **'Caution area'**
  String get water_classCaution;

  /// No description provided for @water_classMilitary.
  ///
  /// In en, this message translates to:
  /// **'Military area'**
  String get water_classMilitary;

  /// No description provided for @water_classAnchorage.
  ///
  /// In en, this message translates to:
  /// **'Anchorage'**
  String get water_classAnchorage;

  /// No description provided for @water_classDumping.
  ///
  /// In en, this message translates to:
  /// **'Dumping ground'**
  String get water_classDumping;

  /// No description provided for @water_classTrafficLane.
  ///
  /// In en, this message translates to:
  /// **'Traffic lane'**
  String get water_classTrafficLane;

  /// No description provided for @water_classSeparation.
  ///
  /// In en, this message translates to:
  /// **'Separation zone'**
  String get water_classSeparation;

  /// No description provided for @water_classPrecautionary.
  ///
  /// In en, this message translates to:
  /// **'Precautionary area'**
  String get water_classPrecautionary;

  /// No description provided for @water_classInshoreTraffic.
  ///
  /// In en, this message translates to:
  /// **'Inshore traffic zone'**
  String get water_classInshoreTraffic;

  /// No description provided for @water_classMarineFarm.
  ///
  /// In en, this message translates to:
  /// **'Marine farm'**
  String get water_classMarineFarm;

  /// No description provided for @water_classBridge.
  ///
  /// In en, this message translates to:
  /// **'Bridge'**
  String get water_classBridge;

  /// No description provided for @water_classCable.
  ///
  /// In en, this message translates to:
  /// **'Overhead cable'**
  String get water_classCable;

  /// No description provided for @water_classPipe.
  ///
  /// In en, this message translates to:
  /// **'Overhead pipe'**
  String get water_classPipe;

  /// No description provided for @water_classConveyor.
  ///
  /// In en, this message translates to:
  /// **'Conveyor'**
  String get water_classConveyor;

  /// No description provided for @water_classGate.
  ///
  /// In en, this message translates to:
  /// **'Gate'**
  String get water_classGate;

  /// No description provided for @water_movedLand.
  ///
  /// In en, this message translates to:
  /// **'that point is on land or off the charts'**
  String get water_movedLand;

  /// No description provided for @water_movedShallow.
  ///
  /// In en, this message translates to:
  /// **'it\'s too shallow there'**
  String get water_movedShallow;

  /// No description provided for @water_movedHazard.
  ///
  /// In en, this message translates to:
  /// **'it\'s near a hazard too shallow for the boat'**
  String get water_movedHazard;

  /// No description provided for @water_movedNoEntry.
  ///
  /// In en, this message translates to:
  /// **'entry is prohibited there'**
  String get water_movedNoEntry;

  /// No description provided for @water_movedMast.
  ///
  /// In en, this message translates to:
  /// **'something there is lower than the mast'**
  String get water_movedMast;

  /// No description provided for @water_startMoved.
  ///
  /// In en, this message translates to:
  /// **'Starts {distance} from the point picked: {why}.'**
  String water_startMoved(String distance, String why);

  /// No description provided for @water_endMoved.
  ///
  /// In en, this message translates to:
  /// **'Ends {distance} from the point picked: {why}.'**
  String water_endMoved(String distance, String why);

  /// No description provided for @water_endsShortDepth.
  ///
  /// In en, this message translates to:
  /// **'Ends {distance} before {destination}: charted {band}. Drafts to {draft} get through.'**
  String water_endsShortDepth(
    String distance,
    String destination,
    String band,
    String draft,
  );

  /// No description provided for @water_endsShortTooShallow.
  ///
  /// In en, this message translates to:
  /// **'Ends {distance} before {destination}: charted {band}, too shallow to get through.'**
  String water_endsShortTooShallow(
    String distance,
    String destination,
    String band,
  );

  /// No description provided for @water_endsShortMast.
  ///
  /// In en, this message translates to:
  /// **'Ends {distance} before {destination}: {objects} too low for the mast.'**
  String water_endsShortMast(
    String distance,
    String destination,
    String objects,
  );

  /// No description provided for @water_endsShortNoWater.
  ///
  /// In en, this message translates to:
  /// **'Ends {distance} before {destination}: no charted water joins them.'**
  String water_endsShortNoWater(String distance, String destination);

  /// No description provided for @water_endsShortTooLong.
  ///
  /// In en, this message translates to:
  /// **'Ends {distance} before {destination}: too long for one route. Plan it in parts.'**
  String water_endsShortTooLong(String distance, String destination);

  /// No description provided for @water_leastDepth.
  ///
  /// In en, this message translates to:
  /// **'Least depth: charted {depth}'**
  String water_leastDepth(String depth);

  /// No description provided for @water_lowestClearance.
  ///
  /// In en, this message translates to:
  /// **'Lowest clearance {height}'**
  String water_lowestClearance(String height);

  /// No description provided for @water_lowestClearanceUnder.
  ///
  /// In en, this message translates to:
  /// **'Lowest clearance {height}, {name}'**
  String water_lowestClearanceUnder(String height, String name);

  /// No description provided for @water_shallower.
  ///
  /// In en, this message translates to:
  /// **'Shallower than {depth}'**
  String water_shallower(String depth);

  /// No description provided for @water_poorSurvey.
  ///
  /// In en, this message translates to:
  /// **'Poorly surveyed'**
  String get water_poorSurvey;

  /// No description provided for @water_needsOpening.
  ///
  /// In en, this message translates to:
  /// **'needs opening'**
  String get water_needsOpening;

  /// No description provided for @water_magneticModelOld.
  ///
  /// In en, this message translates to:
  /// **'Bearings from a magnetic model valid to 2030'**
  String get water_magneticModelOld;

  /// No description provided for @water_couldntKeep.
  ///
  /// In en, this message translates to:
  /// **'Closer than {distance} to land'**
  String water_couldntKeep(String distance);

  /// A row in a trip on the water that opens to the bridges and charted areas the trip passes
  ///
  /// In en, this message translates to:
  /// **'On the way'**
  String get water_onTheWay;

  /// No description provided for @water_stretch.
  ///
  /// In en, this message translates to:
  /// **'{length}, from {from} along'**
  String water_stretch(String length, String from);

  /// No description provided for @water_speed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get water_speed;

  /// No description provided for @water_draft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get water_draft;

  /// No description provided for @water_underKeel.
  ///
  /// In en, this message translates to:
  /// **'Room under the keel'**
  String get water_underKeel;

  /// No description provided for @water_preferDepth.
  ///
  /// In en, this message translates to:
  /// **'Preferred depth'**
  String get water_preferDepth;

  /// No description provided for @water_none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get water_none;

  /// No description provided for @water_mastHeight.
  ///
  /// In en, this message translates to:
  /// **'Mast height'**
  String get water_mastHeight;

  /// No description provided for @water_offLand.
  ///
  /// In en, this message translates to:
  /// **'Distance off land'**
  String get water_offLand;

  /// No description provided for @water_avoidLanes.
  ///
  /// In en, this message translates to:
  /// **'Traffic lanes'**
  String get water_avoidLanes;

  /// No description provided for @water_avoidSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security zones'**
  String get water_avoidSecurity;

  /// No description provided for @water_avoidOpening.
  ///
  /// In en, this message translates to:
  /// **'Bridges that open'**
  String get water_avoidOpening;

  /// No description provided for @water_notForNavigation.
  ///
  /// In en, this message translates to:
  /// **'Not for navigation'**
  String get water_notForNavigation;

  /// No description provided for @water_noData.
  ///
  /// In en, this message translates to:
  /// **'Download Water routing for this chart area in Offline maps.'**
  String get water_noData;

  /// No description provided for @water_routingMissing.
  ///
  /// In en, this message translates to:
  /// **'Water routing for {area} isn\'t on this phone.'**
  String water_routingMissing(String area);

  /// No description provided for @route_onLand.
  ///
  /// In en, this message translates to:
  /// **'Route on land'**
  String get route_onLand;

  /// No description provided for @route_onWater.
  ///
  /// In en, this message translates to:
  /// **'Route on the water'**
  String get route_onWater;

  /// No description provided for @water_noTiles.
  ///
  /// In en, this message translates to:
  /// **'No water routing here'**
  String get water_noTiles;

  /// No description provided for @water_mixedBuilds.
  ///
  /// In en, this message translates to:
  /// **'Update water routing in Offline maps: its areas are of different builds.'**
  String get water_mixedBuilds;

  /// No description provided for @water_noWater.
  ///
  /// In en, this message translates to:
  /// **'No water here the boat can use'**
  String get water_noWater;

  /// No description provided for @water_unchartedSpans.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Under 1 span with no charted clearance} other{Under {count} spans with no charted clearance}}'**
  String water_unchartedSpans(int count);

  /// No description provided for @appSettings_coordinateFormat.
  ///
  /// In en, this message translates to:
  /// **'Coordinate format'**
  String get appSettings_coordinateFormat;

  /// No description provided for @map_copyPosition.
  ///
  /// In en, this message translates to:
  /// **'Copy location'**
  String get map_copyPosition;

  /// No description provided for @sheet_copyKey.
  ///
  /// In en, this message translates to:
  /// **'Copy key'**
  String get sheet_copyKey;

  /// No description provided for @poiKind_park.
  ///
  /// In en, this message translates to:
  /// **'Park'**
  String get poiKind_park;

  /// No description provided for @poiKind_protectedArea.
  ///
  /// In en, this message translates to:
  /// **'Protected area'**
  String get poiKind_protectedArea;

  /// No description provided for @common_more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get common_more;

  /// No description provided for @common_less.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get common_less;

  /// No description provided for @locationSharing_noPosition.
  ///
  /// In en, this message translates to:
  /// **'Your radio has no location yet, so nobody can see it'**
  String get locationSharing_noPosition;

  /// No description provided for @locationSharing_adverts.
  ///
  /// In en, this message translates to:
  /// **'Location in adverts'**
  String get locationSharing_adverts;

  /// No description provided for @dialog_positionHint.
  ///
  /// In en, this message translates to:
  /// **'Paste coordinates or a maps link'**
  String get dialog_positionHint;

  /// No description provided for @dialog_positionUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Can\'t read a location here'**
  String get dialog_positionUnreadable;

  /// No description provided for @locationSharing_share.
  ///
  /// In en, this message translates to:
  /// **'Share my location'**
  String get locationSharing_share;

  /// No description provided for @chats_advertise.
  ///
  /// In en, this message translates to:
  /// **'Advertise'**
  String get chats_advertise;

  /// No description provided for @tray_drawing.
  ///
  /// In en, this message translates to:
  /// **'Drawing'**
  String get tray_drawing;

  /// No description provided for @drawing_tabDraw.
  ///
  /// In en, this message translates to:
  /// **'Draw'**
  String get drawing_tabDraw;

  /// No description provided for @drawing_tabPaste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get drawing_tabPaste;

  /// No description provided for @drawing_toolPen.
  ///
  /// In en, this message translates to:
  /// **'Pen'**
  String get drawing_toolPen;

  /// No description provided for @drawing_toolLine.
  ///
  /// In en, this message translates to:
  /// **'Line'**
  String get drawing_toolLine;

  /// No description provided for @drawing_toolRect.
  ///
  /// In en, this message translates to:
  /// **'Rectangle'**
  String get drawing_toolRect;

  /// No description provided for @drawing_toolCircle.
  ///
  /// In en, this message translates to:
  /// **'Circle'**
  String get drawing_toolCircle;

  /// No description provided for @drawing_toolEllipse.
  ///
  /// In en, this message translates to:
  /// **'Ellipse'**
  String get drawing_toolEllipse;

  /// No description provided for @drawing_toolArrow.
  ///
  /// In en, this message translates to:
  /// **'Arrow'**
  String get drawing_toolArrow;

  /// No description provided for @drawing_undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get drawing_undo;

  /// No description provided for @drawing_caption.
  ///
  /// In en, this message translates to:
  /// **'Caption'**
  String get drawing_caption;

  /// No description provided for @drawing_captionHint.
  ///
  /// In en, this message translates to:
  /// **'Optional, shown under the picture'**
  String get drawing_captionHint;

  /// No description provided for @drawing_bytes.
  ///
  /// In en, this message translates to:
  /// **'{used} / {max} bytes'**
  String drawing_bytes(int used, int max);

  /// No description provided for @drawing_points.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 point} other{{count} points}}'**
  String drawing_points(int count);

  /// No description provided for @drawing_keptAll.
  ///
  /// In en, this message translates to:
  /// **'Every point you drew is kept.'**
  String get drawing_keptAll;

  /// No description provided for @drawing_simplified.
  ///
  /// In en, this message translates to:
  /// **'Simplified: lines stay within {percent}% of the drawing\'s size.'**
  String drawing_simplified(String percent);

  /// No description provided for @drawing_tooDetailed.
  ///
  /// In en, this message translates to:
  /// **'Too detailed for one message, even simplified. Undo a stroke, or use shapes, which cost far less.'**
  String get drawing_tooDetailed;

  /// No description provided for @drawing_empty.
  ///
  /// In en, this message translates to:
  /// **'Draw with your finger, or pick a shape.'**
  String get drawing_empty;

  /// No description provided for @drawing_pasteHint.
  ///
  /// In en, this message translates to:
  /// **'Paste an SVG file, or path data such as M10 10h80v80H10z'**
  String get drawing_pasteHint;

  /// No description provided for @drawing_pasteUse.
  ///
  /// In en, this message translates to:
  /// **'Use this SVG'**
  String get drawing_pasteUse;

  /// No description provided for @drawing_pasteNote.
  ///
  /// In en, this message translates to:
  /// **'Colors and fills don\'t travel: it\'s sent as lines in the reader\'s pen color.'**
  String get drawing_pasteNote;

  /// No description provided for @drawing_pasteEmpty.
  ///
  /// In en, this message translates to:
  /// **'Paste some SVG or path data first.'**
  String get drawing_pasteEmpty;

  /// No description provided for @drawing_pasteTooBig.
  ///
  /// In en, this message translates to:
  /// **'That is too big or too detailed to read. Paste a smaller SVG.'**
  String get drawing_pasteTooBig;

  /// No description provided for @drawing_pasteUnreadable.
  ///
  /// In en, this message translates to:
  /// **'That isn\'t SVG the app can read.'**
  String get drawing_pasteUnreadable;

  /// No description provided for @drawing_pasteNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing visible to draw in that SVG.'**
  String get drawing_pasteNothing;

  /// No description provided for @drawing_copySvg.
  ///
  /// In en, this message translates to:
  /// **'Copy SVG'**
  String get drawing_copySvg;

  /// No description provided for @appSettings_drawings.
  ///
  /// In en, this message translates to:
  /// **'Drawings'**
  String get appSettings_drawings;

  /// No description provided for @appSettings_drawingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pictures sent as SVG, and how they look here'**
  String get appSettings_drawingsSubtitle;

  /// No description provided for @drawingSettings_show.
  ///
  /// In en, this message translates to:
  /// **'Show drawings'**
  String get drawingSettings_show;

  /// No description provided for @drawingSettings_showSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Off shows the SVG code instead'**
  String get drawingSettings_showSubtitle;

  /// No description provided for @drawingSettings_penColor.
  ///
  /// In en, this message translates to:
  /// **'Pen color'**
  String get drawingSettings_penColor;

  /// No description provided for @drawingSettings_colorCode.
  ///
  /// In en, this message translates to:
  /// **'Color code'**
  String get drawingSettings_colorCode;

  /// No description provided for @drawingSettings_lineWidth.
  ///
  /// In en, this message translates to:
  /// **'Line width'**
  String get drawingSettings_lineWidth;

  /// No description provided for @drawingSettings_glow.
  ///
  /// In en, this message translates to:
  /// **'Glow'**
  String get drawingSettings_glow;

  /// No description provided for @drawingSettings_scanlines.
  ///
  /// In en, this message translates to:
  /// **'Scanlines'**
  String get drawingSettings_scanlines;

  /// No description provided for @drawing_toolRoute.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get drawing_toolRoute;

  /// No description provided for @drawing_toolX.
  ///
  /// In en, this message translates to:
  /// **'X mark'**
  String get drawing_toolX;

  /// No description provided for @drawing_routeHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to add points. Tap the last one again to finish.'**
  String get drawing_routeHint;

  /// No description provided for @drawing_mapNone.
  ///
  /// In en, this message translates to:
  /// **'No map'**
  String get drawing_mapNone;

  /// No description provided for @drawing_mapUsgs.
  ///
  /// In en, this message translates to:
  /// **'USGS'**
  String get drawing_mapUsgs;

  /// No description provided for @drawing_drawHere.
  ///
  /// In en, this message translates to:
  /// **'Draw here'**
  String get drawing_drawHere;

  /// No description provided for @drawing_moveMap.
  ///
  /// In en, this message translates to:
  /// **'Move map'**
  String get drawing_moveMap;

  /// No description provided for @drawing_mapHint.
  ///
  /// In en, this message translates to:
  /// **'Pan and zoom to the place, then tap Draw here.'**
  String get drawing_mapHint;

  /// No description provided for @drawing_mapAcross.
  ///
  /// In en, this message translates to:
  /// **'{map}, {distance} across'**
  String drawing_mapAcross(String map, String distance);

  /// No description provided for @drawing_mapNotDownloaded.
  ///
  /// In en, this message translates to:
  /// **'This area isn\'t downloaded'**
  String get drawing_mapNotDownloaded;

  /// No description provided for @listFilter_hopsAway.
  ///
  /// In en, this message translates to:
  /// **'Hops away'**
  String get listFilter_hopsAway;

  /// No description provided for @listFilter_lastHeard.
  ///
  /// In en, this message translates to:
  /// **'Last heard'**
  String get listFilter_lastHeard;

  /// No description provided for @listFilter_heardAnyTime.
  ///
  /// In en, this message translates to:
  /// **'Any time'**
  String get listFilter_heardAnyTime;

  /// No description provided for @listFilter_heardHour.
  ///
  /// In en, this message translates to:
  /// **'Last hour'**
  String get listFilter_heardHour;

  /// No description provided for @listFilter_heardTwoDays.
  ///
  /// In en, this message translates to:
  /// **'Last 48 hours'**
  String get listFilter_heardTwoDays;

  /// No description provided for @listFilter_heardWeek.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get listFilter_heardWeek;

  /// No description provided for @settings_radioFirmware.
  ///
  /// In en, this message translates to:
  /// **'Radio firmware {version}'**
  String settings_radioFirmware(String version);

  /// No description provided for @settings_locationTapMap.
  ///
  /// In en, this message translates to:
  /// **'Tap the map to set the location, or type the numbers.'**
  String get settings_locationTapMap;

  /// No description provided for @settings_locationGpsNote.
  ///
  /// In en, this message translates to:
  /// **'With GPS on, the radio replaces this location as soon as its GPS has a fix.'**
  String get settings_locationGpsNote;

  /// No description provided for @settings_gpsSleep.
  ///
  /// In en, this message translates to:
  /// **'GPS sleep'**
  String get settings_gpsSleep;

  /// No description provided for @settings_gpsSleepAlwaysOn.
  ///
  /// In en, this message translates to:
  /// **'Always on'**
  String get settings_gpsSleepAlwaysOn;

  /// No description provided for @settings_gpsSleepMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Wakes every minute} other{Wakes every {count} minutes}}'**
  String settings_gpsSleepMinutes(int count);

  /// No description provided for @settings_gpsSleepHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Wakes every hour} other{Wakes every {count} hours}}'**
  String settings_gpsSleepHours(int count);

  /// No description provided for @settings_gpsSleepNote.
  ///
  /// In en, this message translates to:
  /// **'Saves power. The position can be this old.'**
  String get settings_gpsSleepNote;

  /// No description provided for @settings_gpsSleepFailed.
  ///
  /// In en, this message translates to:
  /// **'The radio didn\'t change its GPS sleep'**
  String get settings_gpsSleepFailed;

  /// No description provided for @settings_gpsSleepTrax.
  ///
  /// In en, this message translates to:
  /// **'TRAX keeps it on until you leave'**
  String get settings_gpsSleepTrax;

  /// No description provided for @contacts_hopsAway.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Direct} =1{1 hop} other{{count} hops}}'**
  String contacts_hopsAway(int count);

  /// No description provided for @los_lineOfSight.
  ///
  /// In en, this message translates to:
  /// **'Line of sight'**
  String get los_lineOfSight;

  /// No description provided for @los_reachFromMe.
  ///
  /// In en, this message translates to:
  /// **'Radio reach from me'**
  String get los_reachFromMe;

  /// No description provided for @los_lineFromMe.
  ///
  /// In en, this message translates to:
  /// **'Line of sight from me'**
  String get los_lineFromMe;

  /// No description provided for @los_reachFromHere.
  ///
  /// In en, this message translates to:
  /// **'Radio reach from here'**
  String get los_reachFromHere;

  /// No description provided for @los_reachFrom.
  ///
  /// In en, this message translates to:
  /// **'Radio reach from {name}'**
  String los_reachFrom(String name);

  /// No description provided for @los_reach.
  ///
  /// In en, this message translates to:
  /// **'Radio reach'**
  String get los_reach;

  /// No description provided for @los_clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get los_clear;

  /// No description provided for @los_marginal.
  ///
  /// In en, this message translates to:
  /// **'Marginal'**
  String get los_marginal;

  /// No description provided for @los_blocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get los_blocked;

  /// No description provided for @los_cantTell.
  ///
  /// In en, this message translates to:
  /// **'Can\'t tell'**
  String get los_cantTell;

  /// No description provided for @los_checking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get los_checking;

  /// No description provided for @los_failed.
  ///
  /// In en, this message translates to:
  /// **'Line of sight couldn\'t be worked out here.'**
  String get los_failed;

  /// No description provided for @los_pickTarget.
  ///
  /// In en, this message translates to:
  /// **'Tap a person or a place on the map.'**
  String get los_pickTarget;

  /// No description provided for @los_noPosition.
  ///
  /// In en, this message translates to:
  /// **'Your location isn\'t known yet. Tap the map to start from there.'**
  String get los_noPosition;

  /// No description provided for @los_nothingInWay.
  ///
  /// In en, this message translates to:
  /// **'Nothing in the way.'**
  String get los_nothingInWay;

  /// No description provided for @los_groundAbove.
  ///
  /// In en, this message translates to:
  /// **'The ground {distance} from you is {height} above the line.'**
  String los_groundAbove(String distance, String height);

  /// No description provided for @los_groundAboveStart.
  ///
  /// In en, this message translates to:
  /// **'The ground {distance} from the start is {height} above the line.'**
  String los_groundAboveStart(String distance, String height);

  /// No description provided for @los_groundWithin.
  ///
  /// In en, this message translates to:
  /// **'The ground {distance} from you comes within {height} of the line.'**
  String los_groundWithin(String distance, String height);

  /// No description provided for @los_groundWithinStart.
  ///
  /// In en, this message translates to:
  /// **'The ground {distance} from the start comes within {height} of the line.'**
  String los_groundWithinStart(String distance, String height);

  /// No description provided for @los_higherHelps.
  ///
  /// In en, this message translates to:
  /// **'Higher ground or a higher antenna helps.'**
  String get los_higherHelps;

  /// No description provided for @los_noContours.
  ///
  /// In en, this message translates to:
  /// **'No contour lines for {length} of this line.'**
  String los_noContours(String length);

  /// No description provided for @los_noContoursIn.
  ///
  /// In en, this message translates to:
  /// **'No contour lines for {length} of this line ({regions}).'**
  String los_noContoursIn(String length, String regions);

  /// No description provided for @los_noContoursArea.
  ///
  /// In en, this message translates to:
  /// **'No contour lines for part of this area.'**
  String get los_noContoursArea;

  /// No description provided for @los_noContoursAreaIn.
  ///
  /// In en, this message translates to:
  /// **'No contour lines for part of this area ({regions}).'**
  String los_noContoursAreaIn(String regions);

  /// No description provided for @los_noHeightData.
  ///
  /// In en, this message translates to:
  /// **'No height data for this area yet.'**
  String get los_noHeightData;

  /// No description provided for @los_downloadContours.
  ///
  /// In en, this message translates to:
  /// **'Download {regions} contours ({size})'**
  String los_downloadContours(String regions, String size);

  /// No description provided for @los_downloadBeforeTrip.
  ///
  /// In en, this message translates to:
  /// **'Download contours here before your trip (needs internet).'**
  String get los_downloadBeforeTrip;

  /// No description provided for @los_spotBelowLowest.
  ///
  /// In en, this message translates to:
  /// **'Below sea level: height unknown.'**
  String get los_spotBelowLowest;

  /// No description provided for @los_nameBelowLowest.
  ///
  /// In en, this message translates to:
  /// **'{name} is below sea level: height unknown.'**
  String los_nameBelowLowest(String name);

  /// No description provided for @los_youBelowLowest.
  ///
  /// In en, this message translates to:
  /// **'You\'re below sea level: height unknown. With GPS on, the radio\'s altitude is used.'**
  String get los_youBelowLowest;

  /// No description provided for @los_noLinesNear.
  ///
  /// In en, this message translates to:
  /// **'No contour lines near this end: height unknown.'**
  String get los_noLinesNear;

  /// No description provided for @los_from.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get los_from;

  /// No description provided for @los_to.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get los_to;

  /// No description provided for @los_thisRadio.
  ///
  /// In en, this message translates to:
  /// **'This radio'**
  String get los_thisRadio;

  /// No description provided for @los_me.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get los_me;

  /// No description provided for @los_meAgo.
  ///
  /// In en, this message translates to:
  /// **'Me, {age}'**
  String los_meAgo(String age);

  /// No description provided for @los_meByHand.
  ///
  /// In en, this message translates to:
  /// **'Me, location set by hand'**
  String get los_meByHand;

  /// No description provided for @los_meNotYetGps.
  ///
  /// In en, this message translates to:
  /// **'Me, not yet updated by GPS'**
  String get los_meNotYetGps;

  /// No description provided for @los_nameAgo.
  ///
  /// In en, this message translates to:
  /// **'{name}, {age}'**
  String los_nameAgo(String name, String age);

  /// No description provided for @los_antenna.
  ///
  /// In en, this message translates to:
  /// **'Antenna'**
  String get los_antenna;

  /// No description provided for @los_handHeld.
  ///
  /// In en, this message translates to:
  /// **'Hand-held'**
  String get los_handHeld;

  /// No description provided for @los_vehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get los_vehicle;

  /// No description provided for @los_raised.
  ///
  /// In en, this message translates to:
  /// **'Raised'**
  String get los_raised;

  /// No description provided for @los_raisedTitle.
  ///
  /// In en, this message translates to:
  /// **'Raised antenna'**
  String get los_raisedTitle;

  /// No description provided for @los_raisedLabel.
  ///
  /// In en, this message translates to:
  /// **'Height above the ground'**
  String get los_raisedLabel;

  /// No description provided for @los_terrainOnly.
  ///
  /// In en, this message translates to:
  /// **'Terrain only, from your contours.'**
  String get los_terrainOnly;

  /// No description provided for @los_credits.
  ///
  /// In en, this message translates to:
  /// **'Heights: {credits}'**
  String los_credits(String credits);

  /// No description provided for @los_aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About line of sight'**
  String get los_aboutTitle;

  /// No description provided for @los_helpBody.
  ///
  /// In en, this message translates to:
  /// **'The answer comes from the ground alone, read from the contour lines you downloaded. It knows nothing of trees, buildings, people, power lines or other antennas, and a hilltop can be up to one contour line higher than drawn.\n\nClear means the ground isn\'t in the way. It doesn\'t promise that a message gets through. Marginal means the ground comes close to the line. Blocked means the ground is in the way: a message may still get over one low ridge, but don\'t count on it.\n\nTest it with your own radios in the field before you rely on it.'**
  String get los_helpBody;

  /// No description provided for @los_reachShaded.
  ///
  /// In en, this message translates to:
  /// **'Shaded: clear ground to a hand-held, up to {distance}.'**
  String los_reachShaded(String distance);

  /// No description provided for @los_reachUnknownPart.
  ///
  /// In en, this message translates to:
  /// **'Some ground can\'t be worked out (below sea level), so it isn\'t shaded.'**
  String get los_reachUnknownPart;

  /// No description provided for @los_reachTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the map or a name for the line of sight to it.'**
  String get los_reachTapHint;

  /// No description provided for @los_positionGuessed.
  ///
  /// In en, this message translates to:
  /// **'Location guessed'**
  String get los_positionGuessed;

  /// No description provided for @los_positionGuessedVia.
  ///
  /// In en, this message translates to:
  /// **'Location guessed, heard via {names}'**
  String los_positionGuessedVia(String names);

  /// No description provided for @los_lookFurther.
  ///
  /// In en, this message translates to:
  /// **'Look further ({distance})'**
  String los_lookFurther(String distance);

  /// No description provided for @los_nobodyWithin.
  ///
  /// In en, this message translates to:
  /// **'No one with a location within {distance}.'**
  String los_nobodyWithin(String distance);

  /// No description provided for @offlineMaps_losContours.
  ///
  /// In en, this message translates to:
  /// **'Contours for line of sight'**
  String get offlineMaps_losContours;

  /// No description provided for @contacts_deleteComesBack.
  ///
  /// In en, this message translates to:
  /// **'Your radio saves this kind of contact by itself, so it comes back the next time it is heard.'**
  String get contacts_deleteComesBack;

  /// No description provided for @tray_contact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get tray_contact;

  /// No description provided for @shareContact_title.
  ///
  /// In en, this message translates to:
  /// **'Share a contact'**
  String get shareContact_title;

  /// No description provided for @shareContact_myContact.
  ///
  /// In en, this message translates to:
  /// **'My contact'**
  String get shareContact_myContact;

  /// No description provided for @regions_title.
  ///
  /// In en, this message translates to:
  /// **'Regions'**
  String get regions_title;

  /// No description provided for @regions_settingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Keep a channel\'s messages to one area'**
  String get regions_settingsSubtitle;

  /// No description provided for @regions_intro.
  ///
  /// In en, this message translates to:
  /// **'A region keeps a channel\'s messages to the repeaters that serve one area. A repeater that doesn\'t know the region won\'t pass the message on, so use the names your area\'s repeaters use.'**
  String get regions_intro;

  /// No description provided for @regions_yourRegions.
  ///
  /// In en, this message translates to:
  /// **'Your regions'**
  String get regions_yourRegions;

  /// No description provided for @regions_empty.
  ///
  /// In en, this message translates to:
  /// **'No regions yet. Add the name your area\'s repeaters use.'**
  String get regions_empty;

  /// No description provided for @regions_add.
  ///
  /// In en, this message translates to:
  /// **'Add region'**
  String get regions_add;

  /// No description provided for @regions_nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Region name'**
  String get regions_nameLabel;

  /// No description provided for @regions_nameHelp.
  ///
  /// In en, this message translates to:
  /// **'Capitals count: SF and sf are two different regions.'**
  String get regions_nameHelp;

  /// No description provided for @regions_nameBadCharacter.
  ///
  /// In en, this message translates to:
  /// **'Spaces, dots, commas and most punctuation aren\'t allowed.'**
  String get regions_nameBadCharacter;

  /// No description provided for @regions_nameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Too long: 30 bytes at most.'**
  String get regions_nameTooLong;

  /// No description provided for @regions_nameExists.
  ///
  /// In en, this message translates to:
  /// **'Already in your list.'**
  String get regions_nameExists;

  /// No description provided for @regions_usedBy.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No channel uses it} =1{Used by 1 channel} other{Used by {count} channels}}'**
  String regions_usedBy(int count);

  /// No description provided for @regions_deleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String regions_deleteTitle(String name);

  /// No description provided for @regions_deleteInUse.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 channel uses this region. It goes back to no region.} other{{count} channels use this region. They go back to no region.}}'**
  String regions_deleteInUse(int count);

  /// No description provided for @regions_radioDefault.
  ///
  /// In en, this message translates to:
  /// **'Radio default region'**
  String get regions_radioDefault;

  /// No description provided for @regions_radioDefaultHelp.
  ///
  /// In en, this message translates to:
  /// **'Saved on the radio. Channels without a region of their own, direct messages and adverts use it, whichever app sends them.'**
  String get regions_radioDefaultHelp;

  /// No description provided for @regions_none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get regions_none;

  /// No description provided for @regions_radioNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'The radio didn\'t take the change. Try again.'**
  String get regions_radioNoAnswer;

  /// No description provided for @regions_inQr.
  ///
  /// In en, this message translates to:
  /// **'Region in channel QR codes'**
  String get regions_inQr;

  /// No description provided for @regions_inQrSubtitle.
  ///
  /// In en, this message translates to:
  /// **'When on, a channel\'s QR code carries its region, and scanning a code sets the region it carries.'**
  String get regions_inQrSubtitle;

  /// No description provided for @regions_unsupported.
  ///
  /// In en, this message translates to:
  /// **'This radio\'s firmware is too old for regions.'**
  String get regions_unsupported;

  /// No description provided for @channelRegion_title.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get channelRegion_title;

  /// No description provided for @channelRegion_noneWithDefault.
  ///
  /// In en, this message translates to:
  /// **'None (radio default: {name})'**
  String channelRegion_noneWithDefault(String name);

  /// No description provided for @channelRegion_everywhere.
  ///
  /// In en, this message translates to:
  /// **'Everywhere (no region)'**
  String get channelRegion_everywhere;

  /// No description provided for @channelRegion_help.
  ///
  /// In en, this message translates to:
  /// **'Messages on this channel go only through repeaters that know its region.'**
  String get channelRegion_help;

  /// No description provided for @channelRegion_manage.
  ///
  /// In en, this message translates to:
  /// **'Manage regions'**
  String get channelRegion_manage;

  /// No description provided for @channelRegion_qrLine.
  ///
  /// In en, this message translates to:
  /// **'Region: {name}'**
  String channelRegion_qrLine(String name);

  /// No description provided for @repeaterRegions_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Which regions this repeater passes on'**
  String get repeaterRegions_subtitle;

  /// No description provided for @repeaterRegions_reading.
  ///
  /// In en, this message translates to:
  /// **'Reading the repeater\'s regions…'**
  String get repeaterRegions_reading;

  /// No description provided for @repeaterRegions_tooOld.
  ///
  /// In en, this message translates to:
  /// **'This repeater\'s firmware is too old to manage its regions here. It needs 1.15 or newer.'**
  String get repeaterRegions_tooOld;

  /// No description provided for @repeaterRegions_noAnswer.
  ///
  /// In en, this message translates to:
  /// **'The repeater didn\'t answer. Try again.'**
  String get repeaterRegions_noAnswer;

  /// No description provided for @repeaterRegions_noRegion.
  ///
  /// In en, this message translates to:
  /// **'Repeat messages with no region'**
  String get repeaterRegions_noRegion;

  /// No description provided for @repeaterRegions_noRegionHelp.
  ///
  /// In en, this message translates to:
  /// **'Most people send without a region. Turned off, this repeater stops passing their messages on.'**
  String get repeaterRegions_noRegionHelp;

  /// No description provided for @repeaterRegions_noRegionOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Stop repeating messages with no region?'**
  String get repeaterRegions_noRegionOffTitle;

  /// No description provided for @repeaterRegions_noRegionOffBody.
  ///
  /// In en, this message translates to:
  /// **'Everyone nearby who doesn\'t use a region will no longer be repeated by this repeater.'**
  String get repeaterRegions_noRegionOffBody;

  /// No description provided for @repeaterRegions_turnOff.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get repeaterRegions_turnOff;

  /// No description provided for @repeaterRegions_own.
  ///
  /// In en, this message translates to:
  /// **'Repeater\'s own region'**
  String get repeaterRegions_own;

  /// No description provided for @repeaterRegions_ownHelp.
  ///
  /// In en, this message translates to:
  /// **'Its adverts use it, and so do its replies when it can\'t tell which region a request came in.'**
  String get repeaterRegions_ownHelp;

  /// No description provided for @repeaterRegions_onRepeater.
  ///
  /// In en, this message translates to:
  /// **'Regions on this repeater'**
  String get repeaterRegions_onRepeater;

  /// No description provided for @repeaterRegions_empty.
  ///
  /// In en, this message translates to:
  /// **'No regions yet. A message with a region is repeated here only once its region is added.'**
  String get repeaterRegions_empty;

  /// No description provided for @repeaterRegions_mayBeIncomplete.
  ///
  /// In en, this message translates to:
  /// **'The repeater\'s list is long and its reply was cut, so some regions may be missing here.'**
  String get repeaterRegions_mayBeIncomplete;

  /// No description provided for @repeaterRegions_repeated.
  ///
  /// In en, this message translates to:
  /// **'Repeated'**
  String get repeaterRegions_repeated;

  /// No description provided for @repeaterRegions_notRepeated.
  ///
  /// In en, this message translates to:
  /// **'Not repeated'**
  String get repeaterRegions_notRepeated;

  /// No description provided for @repeaterRegions_removeTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from the repeater?'**
  String repeaterRegions_removeTitle(String name);

  /// No description provided for @repeaterRegions_hasChildren.
  ///
  /// In en, this message translates to:
  /// **'The repeater still has regions under this one. Remove those first.'**
  String get repeaterRegions_hasChildren;

  /// No description provided for @repeaterRegions_refused.
  ///
  /// In en, this message translates to:
  /// **'The repeater said: {reply}'**
  String repeaterRegions_refused(String reply);

  /// No description provided for @repeaterRegions_fromYours.
  ///
  /// In en, this message translates to:
  /// **'From your regions'**
  String get repeaterRegions_fromYours;

  /// No description provided for @repeaterRegions_alreadyThere.
  ///
  /// In en, this message translates to:
  /// **'Already on this repeater.'**
  String get repeaterRegions_alreadyThere;

  /// No description provided for @channelRegion_qrInclude.
  ///
  /// In en, this message translates to:
  /// **'Include the region {name}'**
  String channelRegion_qrInclude(String name);

  /// No description provided for @channelRegion_nearbyOption.
  ///
  /// In en, this message translates to:
  /// **'Nearby only (no repeaters)'**
  String get channelRegion_nearbyOption;

  /// No description provided for @channelRegion_nearby.
  ///
  /// In en, this message translates to:
  /// **'Nearby only'**
  String get channelRegion_nearby;

  /// No description provided for @channelRegion_nearbyHelp.
  ///
  /// In en, this message translates to:
  /// **'Only radios in range hear it. Sent once, with no retries.'**
  String get channelRegion_nearbyHelp;

  /// No description provided for @channelRegion_nearbyTrip.
  ///
  /// In en, this message translates to:
  /// **'TRAX reports on this channel won\'t be passed on by other radios.'**
  String get channelRegion_nearbyTrip;

  /// No description provided for @nearbyRegions_withPlain.
  ///
  /// In en, this message translates to:
  /// **'Regions: {names}, and messages with no region'**
  String nearbyRegions_withPlain(String names);

  /// No description provided for @nearbyRegions_only.
  ///
  /// In en, this message translates to:
  /// **'Regions: {names} only, not messages with no region'**
  String nearbyRegions_only(String names);

  /// No description provided for @nearbyRegions_noneButPlain.
  ///
  /// In en, this message translates to:
  /// **'No regions'**
  String get nearbyRegions_noneButPlain;

  /// No description provided for @nearbyRegions_nothing.
  ///
  /// In en, this message translates to:
  /// **'Repeats nothing: no regions, and not messages with no region'**
  String get nearbyRegions_nothing;

  /// No description provided for @nearbyRegions_old.
  ///
  /// In en, this message translates to:
  /// **'{line} · {ago} ago'**
  String nearbyRegions_old(String line, String ago);

  /// No description provided for @channelRegion_carriers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 nearby repeater} other{{count} nearby repeaters}}'**
  String channelRegion_carriers(int count);

  /// No description provided for @channelRegion_noCarrier.
  ///
  /// In en, this message translates to:
  /// **'No nearby repeater carries it'**
  String get channelRegion_noCarrier;

  /// No description provided for @regions_heardNearby.
  ///
  /// In en, this message translates to:
  /// **'Heard from nearby repeaters'**
  String get regions_heardNearby;

  /// No description provided for @regions_nearbySpelling.
  ///
  /// In en, this message translates to:
  /// **'Nearby repeaters spell it {name}'**
  String regions_nearbySpelling(String name);

  /// No description provided for @regions_useSpelling.
  ///
  /// In en, this message translates to:
  /// **'Use it'**
  String get regions_useSpelling;

  /// No description provided for @channelPath_regionUnknown.
  ///
  /// In en, this message translates to:
  /// **'One you don\'t know (code {code})'**
  String channelPath_regionUnknown(String code);

  /// No description provided for @chat_channelNoSignRegion.
  ///
  /// In en, this message translates to:
  /// **'Sent in {region} · no sign of who got it. Repeaters that don\'t know {region} drop it.'**
  String chat_channelNoSignRegion(String region);

  /// No description provided for @myLocation_title.
  ///
  /// In en, this message translates to:
  /// **'My location'**
  String get myLocation_title;

  /// No description provided for @myLocation_onlyYou.
  ///
  /// In en, this message translates to:
  /// **'Only you'**
  String get myLocation_onlyYou;

  /// No description provided for @myLocation_people.
  ///
  /// In en, this message translates to:
  /// **'People you picked can ask'**
  String get myLocation_people;

  /// No description provided for @myLocation_everyone.
  ///
  /// In en, this message translates to:
  /// **'Everyone saved on your radio can ask'**
  String get myLocation_everyone;

  /// No description provided for @myLocation_adverts.
  ///
  /// In en, this message translates to:
  /// **'In your adverts'**
  String get myLocation_adverts;

  /// No description provided for @myLocation_gpsNoFix.
  ///
  /// In en, this message translates to:
  /// **'GPS on, no fix yet'**
  String get myLocation_gpsNoFix;

  /// No description provided for @myLocation_radioGps.
  ///
  /// In en, this message translates to:
  /// **'Radio GPS'**
  String get myLocation_radioGps;

  /// No description provided for @myLocation_fix.
  ///
  /// In en, this message translates to:
  /// **'Fix {ago} ago · {position}'**
  String myLocation_fix(String ago, String position);

  /// No description provided for @myLocation_noFix.
  ///
  /// In en, this message translates to:
  /// **'No fix yet.'**
  String get myLocation_noFix;

  /// No description provided for @myLocation_offSaves.
  ///
  /// In en, this message translates to:
  /// **'Off saves battery.'**
  String get myLocation_offSaves;

  /// No description provided for @myLocation_lastFix.
  ///
  /// In en, this message translates to:
  /// **'Last fix {time}.'**
  String myLocation_lastFix(String time);

  /// No description provided for @myLocation_inAdverts.
  ///
  /// In en, this message translates to:
  /// **'In my adverts'**
  String get myLocation_inAdverts;

  /// No description provided for @myLocation_advertsHint.
  ///
  /// In en, this message translates to:
  /// **'Anyone who hears your radio'**
  String get myLocation_advertsHint;

  /// No description provided for @myLocation_advertsInfo.
  ///
  /// In en, this message translates to:
  /// **'Your adverts carry your location to anyone who hears them: the GPS fix, or with the GPS off the last fix or a typed location. They go out only when you send one, or TRAX does.'**
  String get myLocation_advertsInfo;

  /// No description provided for @myLocation_peopleWho.
  ///
  /// In en, this message translates to:
  /// **'People who can ask'**
  String get myLocation_peopleWho;

  /// No description provided for @myLocation_nobody.
  ///
  /// In en, this message translates to:
  /// **'Nobody'**
  String get myLocation_nobody;

  /// No description provided for @myLocation_allSaved.
  ///
  /// In en, this message translates to:
  /// **'Everyone saved on your radio ({count})'**
  String myLocation_allSaved(int count);

  /// No description provided for @myLocation_pickPeople.
  ///
  /// In en, this message translates to:
  /// **'Pick people instead'**
  String get myLocation_pickPeople;

  /// No description provided for @myLocation_batterySensors.
  ///
  /// In en, this message translates to:
  /// **'Battery and sensors'**
  String get myLocation_batterySensors;

  /// No description provided for @myLocation_peopleHint.
  ///
  /// In en, this message translates to:
  /// **'They can ask your radio where it is, and its battery.'**
  String get myLocation_peopleHint;

  /// No description provided for @myLocation_addSomeone.
  ///
  /// In en, this message translates to:
  /// **'Add someone'**
  String get myLocation_addSomeone;

  /// No description provided for @myLocation_search.
  ///
  /// In en, this message translates to:
  /// **'Search {count} contacts'**
  String myLocation_search(int count);

  /// No description provided for @myLocation_recent.
  ///
  /// In en, this message translates to:
  /// **'Recent messages'**
  String get myLocation_recent;

  /// No description provided for @myLocation_canAsk.
  ///
  /// In en, this message translates to:
  /// **'Can ask'**
  String get myLocation_canAsk;

  /// No description provided for @myLocation_gpsFix.
  ///
  /// In en, this message translates to:
  /// **'GPS fix'**
  String get myLocation_gpsFix;

  /// No description provided for @myLocation_fix3d.
  ///
  /// In en, this message translates to:
  /// **'3D fix'**
  String get myLocation_fix3d;

  /// No description provided for @myLocation_fix2d.
  ///
  /// In en, this message translates to:
  /// **'2D fix'**
  String get myLocation_fix2d;

  /// No description provided for @myLocation_fixNow.
  ///
  /// In en, this message translates to:
  /// **'Fix'**
  String get myLocation_fixNow;

  /// No description provided for @myLocation_noFixNow.
  ///
  /// In en, this message translates to:
  /// **'No fix'**
  String get myLocation_noFixNow;

  /// No description provided for @myLocation_satellitesLabel.
  ///
  /// In en, this message translates to:
  /// **'Satellites in use'**
  String get myLocation_satellitesLabel;

  /// No description provided for @myLocation_satellites.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 satellite} other{{count} satellites}}'**
  String myLocation_satellites(int count);

  /// No description provided for @myLocation_searchingLabel.
  ///
  /// In en, this message translates to:
  /// **'Searching for a fix'**
  String get myLocation_searchingLabel;

  /// No description provided for @myLocation_searching.
  ///
  /// In en, this message translates to:
  /// **'Searching {time}'**
  String myLocation_searching(String time);

  /// No description provided for @myLocation_gpsPeriod.
  ///
  /// In en, this message translates to:
  /// **'GPS period'**
  String get myLocation_gpsPeriod;

  /// No description provided for @myLocation_every.
  ///
  /// In en, this message translates to:
  /// **'Every {time}'**
  String myLocation_every(String time);

  /// No description provided for @myLocation_nextFixLabel.
  ///
  /// In en, this message translates to:
  /// **'Next fix'**
  String get myLocation_nextFixLabel;

  /// No description provided for @myLocation_nextFix.
  ///
  /// In en, this message translates to:
  /// **'Next fix in {time}'**
  String myLocation_nextFix(String time);

  /// No description provided for @myLocation_gpsSwitch.
  ///
  /// In en, this message translates to:
  /// **'GPS switch'**
  String get myLocation_gpsSwitch;

  /// No description provided for @myLocation_switchedOff.
  ///
  /// In en, this message translates to:
  /// **'Off on the radio'**
  String get myLocation_switchedOff;

  /// No description provided for @myLocation_locateNow.
  ///
  /// In en, this message translates to:
  /// **'Locate now'**
  String get myLocation_locateNow;

  /// No description provided for @myLocation_locateFailed.
  ///
  /// In en, this message translates to:
  /// **'The GPS did not wake'**
  String get myLocation_locateFailed;

  /// No description provided for @iconHelp_title.
  ///
  /// In en, this message translates to:
  /// **'What the icons mean'**
  String get iconHelp_title;

  /// No description provided for @iconHelp_tap.
  ///
  /// In en, this message translates to:
  /// **'Tap an icon in the bar to open it.'**
  String get iconHelp_tap;

  /// No description provided for @iconHelp_radio.
  ///
  /// In en, this message translates to:
  /// **'Radio'**
  String get iconHelp_radio;

  /// No description provided for @iconHelp_battery.
  ///
  /// In en, this message translates to:
  /// **'Radio battery'**
  String get iconHelp_battery;

  /// No description provided for @iconHelp_batteryText.
  ///
  /// In en, this message translates to:
  /// **'Tap for volts.'**
  String get iconHelp_batteryText;

  /// No description provided for @iconHelp_signal.
  ///
  /// In en, this message translates to:
  /// **'Signal'**
  String get iconHelp_signal;

  /// No description provided for @iconHelp_signalText.
  ///
  /// In en, this message translates to:
  /// **'How well your radio hears the best repeater near you. Tap for the list.'**
  String get iconHelp_signalText;

  /// No description provided for @iconHelp_repeaters.
  ///
  /// In en, this message translates to:
  /// **'Repeaters heard'**
  String get iconHelp_repeaters;

  /// No description provided for @iconHelp_repeatersText.
  ///
  /// In en, this message translates to:
  /// **'How many · the best one\'s code · how long ago'**
  String get iconHelp_repeatersText;

  /// No description provided for @iconHelp_traxOff.
  ///
  /// In en, this message translates to:
  /// **'TRAX mode off'**
  String get iconHelp_traxOff;

  /// No description provided for @iconHelp_traxOn.
  ///
  /// In en, this message translates to:
  /// **'TRAX mode on'**
  String get iconHelp_traxOn;

  /// No description provided for @iconHelp_traxOnText.
  ///
  /// In en, this message translates to:
  /// **'Your radio is on the group\'s frequency.'**
  String get iconHelp_traxOnText;

  /// No description provided for @iconHelp_who.
  ///
  /// In en, this message translates to:
  /// **'My location: who can see it'**
  String get iconHelp_who;

  /// No description provided for @iconHelp_people.
  ///
  /// In en, this message translates to:
  /// **'People you picked'**
  String get iconHelp_people;

  /// No description provided for @iconHelp_peopleText.
  ///
  /// In en, this message translates to:
  /// **'They can ask your radio where it is.'**
  String get iconHelp_peopleText;

  /// No description provided for @iconHelp_advertsText.
  ///
  /// In en, this message translates to:
  /// **'Anyone who hears your radio.'**
  String get iconHelp_advertsText;

  /// No description provided for @iconHelp_gps.
  ///
  /// In en, this message translates to:
  /// **'My location: radio GPS'**
  String get iconHelp_gps;

  /// No description provided for @iconHelp_filled.
  ///
  /// In en, this message translates to:
  /// **'Filled: GPS on'**
  String get iconHelp_filled;

  /// No description provided for @iconHelp_outline.
  ///
  /// In en, this message translates to:
  /// **'Outline: GPS off'**
  String get iconHelp_outline;

  /// No description provided for @iconHelp_dashed.
  ///
  /// In en, this message translates to:
  /// **'Dashed: no GPS fix yet'**
  String get iconHelp_dashed;

  /// No description provided for @iconHelp_red.
  ///
  /// In en, this message translates to:
  /// **'Red: no fix, and someone can see it'**
  String get iconHelp_red;

  /// No description provided for @traxGuide_title.
  ///
  /// In en, this message translates to:
  /// **'How TRAX works'**
  String get traxGuide_title;

  /// No description provided for @traxGuide_lead.
  ///
  /// In en, this message translates to:
  /// **'TRAX shares where everyone is over your radios alone: no cell service, no repeaters. Say you\'re out front, friends are behind you, and more join tomorrow.'**
  String get traxGuide_lead;

  /// No description provided for @traxGuide_beforeTitle.
  ///
  /// In en, this message translates to:
  /// **'Before you go'**
  String get traxGuide_beforeTitle;

  /// No description provided for @traxGuide_before.
  ///
  /// In en, this message translates to:
  /// **'Make a private channel for the trip. Everyone joins it, adds each other as contacts and posts on it once.'**
  String get traxGuide_before;

  /// No description provided for @traxGuide_trailheadTitle.
  ///
  /// In en, this message translates to:
  /// **'At the trailhead'**
  String get traxGuide_trailheadTitle;

  /// No description provided for @traxGuide_trailhead.
  ///
  /// In en, this message translates to:
  /// **'Once your radio has a GPS fix, tap the boot print and Switch to TRAX. Your radio moves to the group\'s frequency, and the others get “Switch too?”.'**
  String get traxGuide_trailhead;

  /// No description provided for @traxGuide_trailTitle.
  ///
  /// In en, this message translates to:
  /// **'On the trail'**
  String get traxGuide_trailTitle;

  /// No description provided for @traxGuide_trail.
  ///
  /// In en, this message translates to:
  /// **'Each phone sends its radio\'s location to the trip channel every minute or two, and its track now and then. The three people button on the map lists everyone: how far, which way, when heard.'**
  String get traxGuide_trail;

  /// No description provided for @traxGuide_behindTitle.
  ///
  /// In en, this message translates to:
  /// **'Friends behind you'**
  String get traxGuide_behindTitle;

  /// No description provided for @traxGuide_behind.
  ///
  /// In en, this message translates to:
  /// **'Every radio passes the others\' messages on, so theirs reach the front through you. They see you as your icon on the map; a tap shows your track to follow.'**
  String get traxGuide_behind;

  /// No description provided for @traxGuide_quietTitle.
  ///
  /// In en, this message translates to:
  /// **'Someone quiet?'**
  String get traxGuide_quietTitle;

  /// No description provided for @traxGuide_quiet.
  ///
  /// In en, this message translates to:
  /// **'Their card says when they were last heard. Ask their radio: it answers by itself, even with their phone off.'**
  String get traxGuide_quiet;

  /// No description provided for @traxGuide_joinTitle.
  ///
  /// In en, this message translates to:
  /// **'Joining the next day'**
  String get traxGuide_joinTitle;

  /// No description provided for @traxGuide_join.
  ///
  /// In en, this message translates to:
  /// **'Add the trip channel. In TRAX settings pick it and the trip\'s end, and Long range if the group uses it. Then switch. Everyone\'s track from the last 2 days arrives bit by bit.'**
  String get traxGuide_join;

  /// No description provided for @traxGuide_sosTitle.
  ///
  /// In en, this message translates to:
  /// **'SOS'**
  String get traxGuide_sosTitle;

  /// No description provided for @traxGuide_sos.
  ///
  /// In en, this message translates to:
  /// **'In the trip chat, tap + then SOS. The group gets your location every 2 minutes until you cancel.'**
  String get traxGuide_sos;

  /// No description provided for @traxGuide_endTitle.
  ///
  /// In en, this message translates to:
  /// **'When the trip ends'**
  String get traxGuide_endTitle;

  /// No description provided for @traxGuide_end.
  ///
  /// In en, this message translates to:
  /// **'MeshTrax asks you to leave. Until you do, the regular mesh can\'t hear you.'**
  String get traxGuide_end;

  /// No description provided for @traxGuide_iconsTitle.
  ///
  /// In en, this message translates to:
  /// **'The icons'**
  String get traxGuide_iconsTitle;

  /// No description provided for @traxGuide_member.
  ///
  /// In en, this message translates to:
  /// **'A member, as the icon they picked'**
  String get traxGuide_member;

  /// No description provided for @traxGuide_memberText.
  ///
  /// In en, this message translates to:
  /// **'Yours is in TRAX settings.'**
  String get traxGuide_memberText;

  /// No description provided for @traxGuide_old.
  ///
  /// In en, this message translates to:
  /// **'Grey: their GPS position may be old'**
  String get traxGuide_old;

  /// No description provided for @traxGuide_you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get traxGuide_you;

  /// No description provided for @traxGuide_yourTrack.
  ///
  /// In en, this message translates to:
  /// **'Your track'**
  String get traxGuide_yourTrack;

  /// No description provided for @traxGuide_theirTrack.
  ///
  /// In en, this message translates to:
  /// **'Their track, while their card is open'**
  String get traxGuide_theirTrack;

  /// No description provided for @traxGuide_tripChannel.
  ///
  /// In en, this message translates to:
  /// **'The trip channel'**
  String get traxGuide_tripChannel;

  /// No description provided for @traxGuide_tripChannelText.
  ///
  /// In en, this message translates to:
  /// **'First in Chats while TRAX is on.'**
  String get traxGuide_tripChannelText;

  /// No description provided for @traxGuide_dontShowAgain.
  ///
  /// In en, this message translates to:
  /// **'Don\'t show this again'**
  String get traxGuide_dontShowAgain;

  /// No description provided for @trex_title.
  ///
  /// In en, this message translates to:
  /// **'TREX'**
  String get trex_title;

  /// No description provided for @trex_import.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get trex_import;

  /// No description provided for @trex_importing.
  ///
  /// In en, this message translates to:
  /// **'Importing…'**
  String get trex_importing;

  /// No description provided for @trex_empty.
  ///
  /// In en, this message translates to:
  /// **'No TREX yet'**
  String get trex_empty;

  /// No description provided for @trex_emptyHint.
  ///
  /// In en, this message translates to:
  /// **'Import GPX files, or a zip of them, to see them on the map and follow them.'**
  String get trex_emptyHint;

  /// No description provided for @trex_search.
  ///
  /// In en, this message translates to:
  /// **'Search TREX'**
  String get trex_search;

  /// No description provided for @trex_sort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get trex_sort;

  /// No description provided for @trex_sortNearMe.
  ///
  /// In en, this message translates to:
  /// **'Near me'**
  String get trex_sortNearMe;

  /// No description provided for @trex_sortName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get trex_sortName;

  /// No description provided for @trex_sortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get trex_sortNewest;

  /// No description provided for @trex_sortLength.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get trex_sortLength;

  /// No description provided for @trex_importAdded.
  ///
  /// In en, this message translates to:
  /// **'{count} TREX imported'**
  String trex_importAdded(int count);

  /// No description provided for @trex_importDuplicates.
  ///
  /// In en, this message translates to:
  /// **'{count} already in TREX'**
  String trex_importDuplicates(int count);

  /// No description provided for @trex_importPhotos.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 photo brought back} other{{count} photos brought back}}'**
  String trex_importPhotos(int count);

  /// No description provided for @trex_importPhotosLeftOut.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 photo couldn\'t be read} other{{count} photos couldn\'t be read}}'**
  String trex_importPhotosLeftOut(int count);

  /// No description provided for @trex_importEmpty.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file had no line} other{{count} files had no line}}'**
  String trex_importEmpty(int count);

  /// No description provided for @trex_importUnreadable.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file couldn\'t be read} other{{count} files couldn\'t be read}}'**
  String trex_importUnreadable(int count);

  /// No description provided for @trex_importNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing to import'**
  String get trex_importNothing;

  /// No description provided for @trex_away.
  ///
  /// In en, this message translates to:
  /// **'{distance} away'**
  String trex_away(String distance);

  /// No description provided for @trex_climbFact.
  ///
  /// In en, this message translates to:
  /// **'{height} climb'**
  String trex_climbFact(String height);

  /// No description provided for @trex_descent.
  ///
  /// In en, this message translates to:
  /// **'Descent'**
  String get trex_descent;

  /// No description provided for @trex_atLeast.
  ///
  /// In en, this message translates to:
  /// **'at least {value}'**
  String trex_atLeast(String value);

  /// No description provided for @trex_noContours.
  ///
  /// In en, this message translates to:
  /// **'No heights: no contours are downloaded here.'**
  String get trex_noContours;

  /// No description provided for @trex_downloadContours.
  ///
  /// In en, this message translates to:
  /// **'Download contours'**
  String get trex_downloadContours;

  /// No description provided for @trex_workingOutHeights.
  ///
  /// In en, this message translates to:
  /// **'Working out heights…'**
  String get trex_workingOutHeights;

  /// No description provided for @trex_caveat.
  ///
  /// In en, this message translates to:
  /// **'MeshTrax doesn\'t know closures, washouts or which tracks need 4x4.'**
  String get trex_caveat;

  /// No description provided for @trex_waypoints.
  ///
  /// In en, this message translates to:
  /// **'Waypoints'**
  String get trex_waypoints;

  /// No description provided for @trex_offLine.
  ///
  /// In en, this message translates to:
  /// **'{distance} off the TREX'**
  String trex_offLine(String distance);

  /// No description provided for @trex_follow.
  ///
  /// In en, this message translates to:
  /// **'Follow'**
  String get trex_follow;

  /// No description provided for @trex_stopFollowing.
  ///
  /// In en, this message translates to:
  /// **'Stop following'**
  String get trex_stopFollowing;

  /// No description provided for @trex_exportGpx.
  ///
  /// In en, this message translates to:
  /// **'Export GPX'**
  String get trex_exportGpx;

  /// No description provided for @trex_showOnMap.
  ///
  /// In en, this message translates to:
  /// **'Show on map'**
  String get trex_showOnMap;

  /// No description provided for @trex_rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get trex_rename;

  /// No description provided for @trex_colour.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get trex_colour;

  /// No description provided for @trex_select.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get trex_select;

  /// No description provided for @trex_selected.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String trex_selected(int count);

  /// No description provided for @trex_deleteTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Delete this TREX?} other{Delete {count} TREX?}}'**
  String trex_deleteTitle(int count);

  /// No description provided for @trex_deleteBody.
  ///
  /// In en, this message translates to:
  /// **'This can\'t be undone.'**
  String get trex_deleteBody;

  /// No description provided for @trex_deleteBodyPhotos.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Its photo goes too. This can\'t be undone.} other{{count} photos go too. This can\'t be undone.}}'**
  String trex_deleteBodyPhotos(int count);

  /// No description provided for @trex_exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Not exported'**
  String get trex_exportFailed;

  /// No description provided for @mapLayers_trex.
  ///
  /// In en, this message translates to:
  /// **'TREX'**
  String get mapLayers_trex;

  /// No description provided for @trex_followReversed.
  ///
  /// In en, this message translates to:
  /// **'Follow from the end'**
  String get trex_followReversed;

  /// No description provided for @trex_turnAround.
  ///
  /// In en, this message translates to:
  /// **'Turn around'**
  String get trex_turnAround;

  /// No description provided for @trex_waitingForPosition.
  ///
  /// In en, this message translates to:
  /// **'Waiting for a position from your radio\'s GPS. It needs a clear view of the sky.'**
  String get trex_waitingForPosition;

  /// No description provided for @trex_offWarning.
  ///
  /// In en, this message translates to:
  /// **'Warn when off the TREX'**
  String get trex_offWarning;

  /// No description provided for @trex_offWarningHint.
  ///
  /// In en, this message translates to:
  /// **'A tone, a vibration and a notification after 30 s more than {distance} off'**
  String trex_offWarningHint(String distance);

  /// No description provided for @trex_backOnTrexAlert.
  ///
  /// In en, this message translates to:
  /// **'Back on {name}'**
  String trex_backOnTrexAlert(String name);

  /// No description provided for @trex_noMap.
  ///
  /// In en, this message translates to:
  /// **'No map downloaded for {distance} of this TREX'**
  String trex_noMap(String distance);

  /// No description provided for @trex_noContoursFor.
  ///
  /// In en, this message translates to:
  /// **'No contours for {distance} of this TREX'**
  String trex_noContoursFor(String distance);

  /// No description provided for @trex_download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get trex_download;

  /// No description provided for @trex_saveMyTrack.
  ///
  /// In en, this message translates to:
  /// **'Save my track as a TREX'**
  String get trex_saveMyTrack;

  /// No description provided for @trex_saveTrackTitle.
  ///
  /// In en, this message translates to:
  /// **'Save your track as a TREX?'**
  String get trex_saveTrackTitle;

  /// No description provided for @trex_saveTrackText.
  ///
  /// In en, this message translates to:
  /// **'The line behind you, to follow again or share. Breaks in it stay gaps.'**
  String get trex_saveTrackText;

  /// No description provided for @trex_sinceTrax.
  ///
  /// In en, this message translates to:
  /// **'Since TRAX mode started'**
  String get trex_sinceTrax;

  /// No description provided for @trex_lastHours.
  ///
  /// In en, this message translates to:
  /// **'{hours, plural, =1{The last hour} other{The last {hours} hours}}'**
  String trex_lastHours(int hours);

  /// No description provided for @trex_allKept.
  ///
  /// In en, this message translates to:
  /// **'All of it, the last {hours} hours'**
  String trex_allKept(int hours);

  /// No description provided for @trex_noTrackYet.
  ///
  /// In en, this message translates to:
  /// **'No track to save yet'**
  String get trex_noTrackYet;

  /// No description provided for @trex_trackName.
  ///
  /// In en, this message translates to:
  /// **'Track {when}'**
  String trex_trackName(String when);

  /// No description provided for @trex_alreadyKept.
  ///
  /// In en, this message translates to:
  /// **'Already in TREX'**
  String get trex_alreadyKept;

  /// No description provided for @trex_savedAs.
  ///
  /// In en, this message translates to:
  /// **'Saved as {name}'**
  String trex_savedAs(String name);

  /// No description provided for @trex_open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get trex_open;

  /// No description provided for @trex_fromTrax.
  ///
  /// In en, this message translates to:
  /// **'From your TRAX track'**
  String get trex_fromTrax;

  /// No description provided for @trex_edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get trex_edit;

  /// No description provided for @trex_editTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit TREX'**
  String get trex_editTitle;

  /// No description provided for @trex_undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get trex_undo;

  /// No description provided for @trex_redo.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get trex_redo;

  /// No description provided for @trex_editHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a point to change it, tap the line to add one, or long-press to add a waypoint.'**
  String get trex_editHint;

  /// No description provided for @trex_pointHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the map to move this point.'**
  String get trex_pointHint;

  /// No description provided for @trex_startHere.
  ///
  /// In en, this message translates to:
  /// **'Start here'**
  String get trex_startHere;

  /// No description provided for @trex_endHere.
  ///
  /// In en, this message translates to:
  /// **'End here'**
  String get trex_endHere;

  /// No description provided for @trex_splitHere.
  ///
  /// In en, this message translates to:
  /// **'Split here'**
  String get trex_splitHere;

  /// No description provided for @trex_deletePoint.
  ///
  /// In en, this message translates to:
  /// **'Delete point'**
  String get trex_deletePoint;

  /// No description provided for @trex_keepTwoPoints.
  ///
  /// In en, this message translates to:
  /// **'A line needs two points'**
  String get trex_keepTwoPoints;

  /// No description provided for @trex_splitTitle.
  ///
  /// In en, this message translates to:
  /// **'Split {name} here?'**
  String trex_splitTitle(String name);

  /// No description provided for @trex_splitText.
  ///
  /// In en, this message translates to:
  /// **'The part after this point becomes a TREX of its own. Your changes so far are saved with it, and can\'t be undone after.'**
  String get trex_splitText;

  /// No description provided for @trex_split.
  ///
  /// In en, this message translates to:
  /// **'Split'**
  String get trex_split;

  /// No description provided for @trex_splitPartName.
  ///
  /// In en, this message translates to:
  /// **'{name}, part 2'**
  String trex_splitPartName(String name);

  /// No description provided for @trex_splitDone.
  ///
  /// In en, this message translates to:
  /// **'Split in two'**
  String get trex_splitDone;

  /// No description provided for @trex_join.
  ///
  /// In en, this message translates to:
  /// **'Join another TREX'**
  String get trex_join;

  /// No description provided for @trex_joinTitle.
  ///
  /// In en, this message translates to:
  /// **'Join {name} to the end?'**
  String trex_joinTitle(String name);

  /// No description provided for @trex_joinStraight.
  ///
  /// In en, this message translates to:
  /// **'With a straight stretch between'**
  String get trex_joinStraight;

  /// No description provided for @trex_joinGap.
  ///
  /// In en, this message translates to:
  /// **'With a gap between'**
  String get trex_joinGap;

  /// No description provided for @trex_joinButton.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get trex_joinButton;

  /// No description provided for @trex_waypoint.
  ///
  /// In en, this message translates to:
  /// **'Waypoint'**
  String get trex_waypoint;

  /// No description provided for @trex_waypointName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get trex_waypointName;

  /// No description provided for @trex_waypointNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get trex_waypointNote;

  /// No description provided for @trex_change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get trex_change;

  /// No description provided for @trex_move.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get trex_move;

  /// No description provided for @trex_waypointMoveHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the map where the waypoint goes.'**
  String get trex_waypointMoveHint;

  /// No description provided for @trex_leaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving?'**
  String get trex_leaveTitle;

  /// No description provided for @trex_leaveText.
  ///
  /// In en, this message translates to:
  /// **'Your changes to {name} will be lost.'**
  String trex_leaveText(String name);

  /// No description provided for @trex_keepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get trex_keepEditing;

  /// No description provided for @trex_leave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get trex_leave;

  /// No description provided for @trex_new.
  ///
  /// In en, this message translates to:
  /// **'New TREX'**
  String get trex_new;

  /// No description provided for @trex_newTitle.
  ///
  /// In en, this message translates to:
  /// **'New TREX'**
  String get trex_newTitle;

  /// No description provided for @trex_newName.
  ///
  /// In en, this message translates to:
  /// **'New TREX'**
  String get trex_newName;

  /// No description provided for @trex_nameTitle.
  ///
  /// In en, this message translates to:
  /// **'Name this TREX'**
  String get trex_nameTitle;

  /// No description provided for @trex_noRouteHere.
  ///
  /// In en, this message translates to:
  /// **'No way along paths here: a straight stretch'**
  String get trex_noRouteHere;

  /// No description provided for @trex_findingWay.
  ///
  /// In en, this message translates to:
  /// **'Finding the way…'**
  String get trex_findingWay;

  /// No description provided for @trex_buildFirstHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the map where it starts.'**
  String get trex_buildFirstHint;

  /// No description provided for @trex_buildNextHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the map for the next stop.'**
  String get trex_buildNextHint;

  /// No description provided for @trex_noRoutingData.
  ///
  /// In en, this message translates to:
  /// **'No routing data is downloaded, so stretches are straight.'**
  String get trex_noRoutingData;

  /// No description provided for @trex_offPaths.
  ///
  /// In en, this message translates to:
  /// **'{distance} off paths'**
  String trex_offPaths(String distance);

  /// No description provided for @trex_straight.
  ///
  /// In en, this message translates to:
  /// **'Straight'**
  String get trex_straight;

  /// No description provided for @trex_backToStart.
  ///
  /// In en, this message translates to:
  /// **'Back to start'**
  String get trex_backToStart;

  /// No description provided for @trex_returnSameWay.
  ///
  /// In en, this message translates to:
  /// **'Return the same way'**
  String get trex_returnSameWay;

  /// No description provided for @trex_saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the TREX. Try again.'**
  String get trex_saveFailed;

  /// No description provided for @trex_redoLastAs.
  ///
  /// In en, this message translates to:
  /// **'Redo last stretch as {type}'**
  String trex_redoLastAs(String type);

  /// No description provided for @trex_leaveNewText.
  ///
  /// In en, this message translates to:
  /// **'This new TREX will be lost.'**
  String get trex_leaveNewText;

  /// No description provided for @trex_saveRoute.
  ///
  /// In en, this message translates to:
  /// **'Save as TREX'**
  String get trex_saveRoute;

  /// No description provided for @trex_routeName.
  ///
  /// In en, this message translates to:
  /// **'To {destination}'**
  String trex_routeName(String destination);

  /// No description provided for @trex_buildModeHint.
  ///
  /// In en, this message translates to:
  /// **'The buttons below choose how it gets there.'**
  String get trex_buildModeHint;

  /// No description provided for @trex_share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get trex_share;

  /// No description provided for @trex_shareOn.
  ///
  /// In en, this message translates to:
  /// **'Share on'**
  String get trex_shareOn;

  /// No description provided for @trex_shareTitle.
  ///
  /// In en, this message translates to:
  /// **'Share {name} on {channel}?'**
  String trex_shareTitle(String name, String channel);

  /// No description provided for @trex_shareText.
  ///
  /// In en, this message translates to:
  /// **'{packets, plural, =1{1 packet} other{{packets} packets}}, about like a photo. Everyone on the channel with MeshTrax can save it. Its notes and photos stay on this phone.'**
  String trex_shareText(int packets);

  /// No description provided for @trex_shareHashtagChannel.
  ///
  /// In en, this message translates to:
  /// **'{channel} is a hashtag channel: anyone who knows its name can read this route, with its start, finish and waypoints. Only MeshTrax shows it, so most people there won\'t see it, but every repeater sends all of it again.'**
  String trex_shareHashtagChannel(String channel);

  /// No description provided for @trex_noChannel.
  ///
  /// In en, this message translates to:
  /// **'TREX go on private and hashtag channels. Add one to share.'**
  String get trex_noChannel;

  /// No description provided for @trex_shareWaypointsLeftOut.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The last waypoint doesn\'t fit, so it isn\'t sent.} other{The last {count} waypoints don\'t fit, so they aren\'t sent.}}'**
  String trex_shareWaypointsLeftOut(int count);

  /// No description provided for @trex_notConnected.
  ///
  /// In en, this message translates to:
  /// **'Connect a radio to share'**
  String get trex_notConnected;

  /// No description provided for @trex_radioTooOld.
  ///
  /// In en, this message translates to:
  /// **'This radio\'s firmware is too old to share a TREX. It needs 1.15 or newer.'**
  String get trex_radioTooOld;

  /// No description provided for @trex_sendingPacket.
  ///
  /// In en, this message translates to:
  /// **'Packet {packet} of {packets}'**
  String trex_sendingPacket(int packet, int packets);

  /// No description provided for @trex_notSent.
  ///
  /// In en, this message translates to:
  /// **'Not sent'**
  String get trex_notSent;

  /// No description provided for @trex_waypointCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 waypoint} other{{count} waypoints}}'**
  String trex_waypointCount(int count);

  /// No description provided for @trex_fromSender.
  ///
  /// In en, this message translates to:
  /// **'From {name}'**
  String trex_fromSender(String name);

  /// No description provided for @trex_saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get trex_saved;

  /// No description provided for @trex_cantRead.
  ///
  /// In en, this message translates to:
  /// **'This TREX can\'t be read'**
  String get trex_cantRead;

  /// No description provided for @trex_waitTitle.
  ///
  /// In en, this message translates to:
  /// **'Wait to share'**
  String get trex_waitTitle;

  /// No description provided for @trex_waitText.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{Wait a minute} other{Wait {minutes} minutes}}: on MeshCore frequencies, photos and TREX sent through repeaters share the air.'**
  String trex_waitText(int minutes);

  /// No description provided for @trex_incoming.
  ///
  /// In en, this message translates to:
  /// **'TREX from {name}: {have} of {count}'**
  String trex_incoming(String name, int have, int count);

  /// No description provided for @trex_aheadOfYou.
  ///
  /// In en, this message translates to:
  /// **'{distance} ahead of you on the TREX'**
  String trex_aheadOfYou(String distance);

  /// No description provided for @trex_behindYou.
  ///
  /// In en, this message translates to:
  /// **'{distance} behind you on the TREX'**
  String trex_behindYou(String distance);

  /// No description provided for @trex_withYou.
  ///
  /// In en, this message translates to:
  /// **'With you on the TREX'**
  String get trex_withYou;

  /// No description provided for @trex_gpsOff.
  ///
  /// In en, this message translates to:
  /// **'Your radio\'s GPS is off, so there\'s no progress'**
  String get trex_gpsOff;

  /// No description provided for @trex_notConnectedFollow.
  ///
  /// In en, this message translates to:
  /// **'Connect your radio to follow'**
  String get trex_notConnectedFollow;

  /// No description provided for @trex_notConnectedLastKnown.
  ///
  /// In en, this message translates to:
  /// **'Radio not connected · last known {time}'**
  String trex_notConnectedLastKnown(String time);

  /// No description provided for @trex_lastKnown.
  ///
  /// In en, this message translates to:
  /// **'Last known {time}'**
  String trex_lastKnown(String time);

  /// No description provided for @trex_toGo.
  ///
  /// In en, this message translates to:
  /// **'{distance} to go'**
  String trex_toGo(String distance);

  /// No description provided for @trex_doneSoFar.
  ///
  /// In en, this message translates to:
  /// **'{distance} done'**
  String trex_doneSoFar(String distance);

  /// No description provided for @trex_nextAt.
  ///
  /// In en, this message translates to:
  /// **'{distance} to {name}'**
  String trex_nextAt(String distance, String name);

  /// No description provided for @trex_itsTo.
  ///
  /// In en, this message translates to:
  /// **'It\'s to the {direction}'**
  String trex_itsTo(String direction);

  /// No description provided for @trex_offTrexAlertWay.
  ///
  /// In en, this message translates to:
  /// **'Off TREX: {distance} from {name}. It\'s to the {direction}.'**
  String trex_offTrexAlertWay(String distance, String name, String direction);

  /// No description provided for @trex_stoppedFollowing.
  ///
  /// In en, this message translates to:
  /// **'Stopped following {name}'**
  String trex_stoppedFollowing(String name);

  /// No description provided for @trex_followingOtherWay.
  ///
  /// In en, this message translates to:
  /// **'Following {name} the other way'**
  String trex_followingOtherWay(String name);

  /// No description provided for @trex_followingName.
  ///
  /// In en, this message translates to:
  /// **'Following {name}'**
  String trex_followingName(String name);

  /// No description provided for @trex_whatIs.
  ///
  /// In en, this message translates to:
  /// **'TRAX are the tracks behind you. TREX are the routes ahead of you.'**
  String get trex_whatIs;

  /// No description provided for @trexGuide_title.
  ///
  /// In en, this message translates to:
  /// **'How TREX works'**
  String get trexGuide_title;

  /// No description provided for @trexGuide_lead.
  ///
  /// In en, this message translates to:
  /// **'TRAX are the tracks behind people. TREX are the routes they follow: a line on the map, its waypoints and its heights.'**
  String get trexGuide_lead;

  /// No description provided for @trexGuide_getTitle.
  ///
  /// In en, this message translates to:
  /// **'Get one'**
  String get trexGuide_getTitle;

  /// No description provided for @trexGuide_get.
  ///
  /// In en, this message translates to:
  /// **'Import GPX files or a zip of them, save your TRAX track, build one stop by stop with New TREX, or save one a friend shared in a chat.'**
  String get trexGuide_get;

  /// No description provided for @trexGuide_followTitle.
  ///
  /// In en, this message translates to:
  /// **'Follow it'**
  String get trexGuide_followTitle;

  /// No description provided for @trexGuide_follow.
  ///
  /// In en, this message translates to:
  /// **'Tap a TREX, then Follow. The bar over the map shows how far is left and the next waypoint. Follow from the end to go the other way.'**
  String get trexGuide_follow;

  /// No description provided for @trexGuide_offTitle.
  ///
  /// In en, this message translates to:
  /// **'Off the TREX'**
  String get trexGuide_offTitle;

  /// No description provided for @trexGuide_off.
  ///
  /// In en, this message translates to:
  /// **'More than {distance} off it for 30 s, your phone warns you and says which way it is. It goes by your radio\'s GPS: with GPS off or an old position, the bar says so and doesn\'t warn.'**
  String trexGuide_off(String distance);

  /// No description provided for @trexGuide_straightTitle.
  ///
  /// In en, this message translates to:
  /// **'Dashed stretches'**
  String get trexGuide_straightTitle;

  /// No description provided for @trexGuide_straight.
  ///
  /// In en, this message translates to:
  /// **'A dashed stretch runs straight, off paths: across a wash, dunes or open ground. Nothing says you can get through there.'**
  String get trexGuide_straight;

  /// No description provided for @trexGuide_heightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Heights'**
  String get trexGuide_heightsTitle;

  /// No description provided for @trexGuide_shareOn.
  ///
  /// In en, this message translates to:
  /// **'Share sends a TREX over the radio on a private or hashtag channel, in a few packets, at a photo\'s pace. On a hashtag channel anyone who knows its name can read the route.'**
  String get trexGuide_shareOn;

  /// No description provided for @trexGuide_heights.
  ///
  /// In en, this message translates to:
  /// **'The climb and the height profile come from your contours packs, not from the file, so every TREX is measured the same way.'**
  String get trexGuide_heights;

  /// No description provided for @trexGuide_shareTitle.
  ///
  /// In en, this message translates to:
  /// **'Share it'**
  String get trexGuide_shareTitle;

  /// No description provided for @trexGuide_photosTitle.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get trexGuide_photosTitle;

  /// No description provided for @trexGuide_photos.
  ///
  /// In en, this message translates to:
  /// **'Add photos to a TREX from its sheet, placed where they were taken. One you take in MeshTrax is kept in your phone\'s photos too. They stay out of backups: Export GPX with photos keeps them with the TREX.'**
  String get trexGuide_photos;

  /// No description provided for @trex_sendAgain.
  ///
  /// In en, this message translates to:
  /// **'Send again'**
  String get trex_sendAgain;

  /// No description provided for @trex_incomingLost.
  ///
  /// In en, this message translates to:
  /// **'TREX from {name} didn\'t all arrive ({have} of {count})'**
  String trex_incomingLost(String name, int have, int count);

  /// No description provided for @tray_trex.
  ///
  /// In en, this message translates to:
  /// **'TREX'**
  String get tray_trex;

  /// No description provided for @trex_pickToShare.
  ///
  /// In en, this message translates to:
  /// **'Share a TREX'**
  String get trex_pickToShare;

  /// No description provided for @trex_openTrex.
  ///
  /// In en, this message translates to:
  /// **'Open the TREX'**
  String get trex_openTrex;

  /// No description provided for @trex_waypointAlong.
  ///
  /// In en, this message translates to:
  /// **'{distance} along {name}'**
  String trex_waypointAlong(String distance, String name);

  /// No description provided for @trex_selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get trex_selectAll;

  /// No description provided for @trex_importCouldntRead.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read {names}'**
  String trex_importCouldntRead(String names);

  /// No description provided for @trex_symbolPlace.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get trex_symbolPlace;

  /// No description provided for @trex_symbolFlag.
  ///
  /// In en, this message translates to:
  /// **'Flag'**
  String get trex_symbolFlag;

  /// No description provided for @trex_symbolCamp.
  ///
  /// In en, this message translates to:
  /// **'Camp'**
  String get trex_symbolCamp;

  /// No description provided for @trex_symbolWater.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get trex_symbolWater;

  /// No description provided for @trex_symbolLodge.
  ///
  /// In en, this message translates to:
  /// **'Lodge or hut'**
  String get trex_symbolLodge;

  /// No description provided for @trex_symbolMine.
  ///
  /// In en, this message translates to:
  /// **'Mine'**
  String get trex_symbolMine;

  /// No description provided for @trex_symbolInfo.
  ///
  /// In en, this message translates to:
  /// **'Information'**
  String get trex_symbolInfo;

  /// No description provided for @trex_colourPurple.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get trex_colourPurple;

  /// No description provided for @trex_colourPink.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get trex_colourPink;

  /// No description provided for @trex_colourTeal.
  ///
  /// In en, this message translates to:
  /// **'Teal'**
  String get trex_colourTeal;

  /// No description provided for @trex_colourBrown.
  ///
  /// In en, this message translates to:
  /// **'Brown'**
  String get trex_colourBrown;

  /// No description provided for @trex_colourOlive.
  ///
  /// In en, this message translates to:
  /// **'Olive'**
  String get trex_colourOlive;

  /// No description provided for @trex_colourIndigo.
  ///
  /// In en, this message translates to:
  /// **'Indigo'**
  String get trex_colourIndigo;

  /// No description provided for @trex_photos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get trex_photos;

  /// No description provided for @trex_addPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get trex_addPhoto;

  /// No description provided for @trex_photoUntitled.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get trex_photoUntitled;

  /// No description provided for @trex_openPhoto.
  ///
  /// In en, this message translates to:
  /// **'Open photo'**
  String get trex_openPhoto;

  /// No description provided for @trex_takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get trex_takePhoto;

  /// No description provided for @trex_fromPhotos.
  ///
  /// In en, this message translates to:
  /// **'From your photos'**
  String get trex_fromPhotos;

  /// No description provided for @trex_placePhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'Where was it taken?'**
  String get trex_placePhotoTitle;

  /// No description provided for @trex_placeTaken.
  ///
  /// In en, this message translates to:
  /// **'From the photo'**
  String get trex_placeTaken;

  /// No description provided for @trex_placeHere.
  ///
  /// In en, this message translates to:
  /// **'Where I am'**
  String get trex_placeHere;

  /// No description provided for @trex_placeOnMap.
  ///
  /// In en, this message translates to:
  /// **'Pick on the map'**
  String get trex_placeOnMap;

  /// No description provided for @trex_alongTrex.
  ///
  /// In en, this message translates to:
  /// **'{distance} along the TREX'**
  String trex_alongTrex(String distance);

  /// No description provided for @trex_photoCaption.
  ///
  /// In en, this message translates to:
  /// **'Caption'**
  String get trex_photoCaption;

  /// No description provided for @trex_add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get trex_add;

  /// No description provided for @trex_next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get trex_next;

  /// No description provided for @trex_photoBackupHint.
  ///
  /// In en, this message translates to:
  /// **'Photos stay out of backups: Export GPX with photos keeps them.'**
  String get trex_photoBackupHint;

  /// No description provided for @trex_photoAddedOn.
  ///
  /// In en, this message translates to:
  /// **'Added {date}'**
  String trex_photoAddedOn(String date);

  /// No description provided for @trex_photoLabel.
  ///
  /// In en, this message translates to:
  /// **'{name}, {distance} along'**
  String trex_photoLabel(String name, String distance);

  /// No description provided for @trex_photoAdded.
  ///
  /// In en, this message translates to:
  /// **'Photo added'**
  String get trex_photoAdded;

  /// No description provided for @trex_photoAddedSaved.
  ///
  /// In en, this message translates to:
  /// **'Photo added, and kept in your phone\'s photos'**
  String get trex_photoAddedSaved;

  /// No description provided for @trex_photoNotKept.
  ///
  /// In en, this message translates to:
  /// **'The photo couldn\'t be kept'**
  String get trex_photoNotKept;

  /// No description provided for @trex_photoMissing.
  ///
  /// In en, this message translates to:
  /// **'Photo not on this phone'**
  String get trex_photoMissing;

  /// No description provided for @trex_photoMissingHint.
  ///
  /// In en, this message translates to:
  /// **'Photos stay out of backups. Export GPX with photos keeps them.'**
  String get trex_photoMissingHint;

  /// No description provided for @trex_photoBringBack.
  ///
  /// In en, this message translates to:
  /// **'Import the zip from Export GPX with photos to bring it back.'**
  String get trex_photoBringBack;

  /// No description provided for @trex_coverSet.
  ///
  /// In en, this message translates to:
  /// **'Use as cover'**
  String get trex_coverSet;

  /// No description provided for @trex_coverIs.
  ///
  /// In en, this message translates to:
  /// **'Cover photo'**
  String get trex_coverIs;

  /// No description provided for @trex_movePhoto.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get trex_movePhoto;

  /// No description provided for @trex_deletePhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this photo?'**
  String get trex_deletePhotoTitle;

  /// No description provided for @trex_deletePhotoBody.
  ///
  /// In en, this message translates to:
  /// **'It comes off the TREX and off this phone.'**
  String get trex_deletePhotoBody;

  /// No description provided for @trex_placePickHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the map where the photo was taken.'**
  String get trex_placePickHint;

  /// No description provided for @trex_placeHereButton.
  ///
  /// In en, this message translates to:
  /// **'Place here'**
  String get trex_placeHereButton;

  /// No description provided for @trex_exportGpxOnly.
  ///
  /// In en, this message translates to:
  /// **'GPX only'**
  String get trex_exportGpxOnly;

  /// No description provided for @trex_exportWithPhotos.
  ///
  /// In en, this message translates to:
  /// **'GPX with photos'**
  String get trex_exportWithPhotos;

  /// No description provided for @trex_photoAt.
  ///
  /// In en, this message translates to:
  /// **'{distance} along {name} · added {time}'**
  String trex_photoAt(String distance, String name, String time);

  /// Switch in a channel's Region popup, under the regions, shown while Check sends with observers is on: whether this phone asks the observer server whether its sends in this region were heard. It applies to every channel in the region.
  ///
  /// In en, this message translates to:
  /// **'Check with observers in {region}'**
  String channelRegion_observers(String region);

  /// Under the switch Check with observers in {region}, when it is on.
  ///
  /// In en, this message translates to:
  /// **'Asks observers whether each send here was heard'**
  String get channelRegion_observersOn;

  /// Under the switch Check with observers in {region}, when it is off.
  ///
  /// In en, this message translates to:
  /// **'No observer checks here, and no extra send after only one repeater'**
  String get channelRegion_observersOff;

  /// Under the switch Check with observers in {region}, while it is on but the app has learned that no observer hears this region: it checks one send again at {when}, a day and time.
  ///
  /// In en, this message translates to:
  /// **'No observer heard the last {count} sends here. Trying again {when}'**
  String channelRegion_observersQuiet(int count, String when);

  /// Switch in App settings, Messaging: show a thumbnail picture for YouTube video links in chat messages.
  ///
  /// In en, this message translates to:
  /// **'YouTube thumbnails'**
  String get appSettings_youTubeThumbnails;

  /// Under the switch YouTube thumbnails. Says the picture is fetched from YouTube's servers (privacy).
  ///
  /// In en, this message translates to:
  /// **'Show a picture for YouTube links in chats, fetched from YouTube'**
  String get appSettings_youTubeThumbnailsSubtitle;

  /// Switch in App settings, Messaging, under Inline GIFs (shown only while that is on): GIFs in chats play by themselves.
  ///
  /// In en, this message translates to:
  /// **'Auto-play GIFs'**
  String get appSettings_autoPlayGifs;

  /// Under the switch Auto-play GIFs: when it is off, a GIF in a chat stands still on its first frame, and a tap plays it.
  ///
  /// In en, this message translates to:
  /// **'Off: a GIF shows its first picture until you tap it'**
  String get appSettings_autoPlayGifsSubtitle;

  /// Small capitals over a weather warning card's headline (wx=...W): act now, e.g. a tornado warning.
  ///
  /// In en, this message translates to:
  /// **'Weather warning'**
  String get alert_warning;

  /// Small capitals over a weather watch card's headline (wx=...A): conditions are right for it, e.g. a winter storm watch.
  ///
  /// In en, this message translates to:
  /// **'Weather watch'**
  String get alert_watch;

  /// Small capitals over a weather advisory card's headline (wx=...Y), e.g. a small craft advisory.
  ///
  /// In en, this message translates to:
  /// **'Weather advisory'**
  String get alert_advisory;

  /// Small capitals over a weather statement card's headline (wx=...S).
  ///
  /// In en, this message translates to:
  /// **'Weather statement'**
  String get alert_statement;

  /// Small capitals over a card sent as Alert: without a weather code: a general alert, e.g. boil water or road closed.
  ///
  /// In en, this message translates to:
  /// **'Alert'**
  String get alert_general;

  /// Chip on an alert or weather report card that a newer copy from the same sender replaced, at {time}.
  ///
  /// In en, this message translates to:
  /// **'Updated {time}'**
  String alert_updated(String time);

  /// Chip on an alert card its sender cancelled, at {time}. The card greys and leaves the pinned bar.
  ///
  /// In en, this message translates to:
  /// **'Cancelled {time}'**
  String alert_cancelledAt(String time);

  /// Chip on an alert card in a channel when a message with the same sender name cancels it. Anyone can use a name in a channel, so the alert stays pinned until it expires.
  ///
  /// In en, this message translates to:
  /// **'Cancel from {name}, not verified'**
  String alert_cancelNotVerified(String name);

  /// Chip on an alert card in a channel when a message with the same sender name would end it sooner or lower its level. Anyone can use a name in a channel, so the alert stays pinned until it expires.
  ///
  /// In en, this message translates to:
  /// **'Update from {name}, not verified'**
  String alert_updateNotVerified(String name);

  /// Chip on an alert card sent as a test (act=test). It never pins or notifies.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get alert_test;

  /// Under an alert card: who issued the alert, e.g. NWS, and that a bot relayed it. Not an official warning system.
  ///
  /// In en, this message translates to:
  /// **'From {source} · relayed'**
  String alert_relayedFrom(String source);

  /// Under an alert card that names no issuer: a relayed alert, not an official warning system.
  ///
  /// In en, this message translates to:
  /// **'Relayed alert'**
  String get alert_relayed;

  /// Small capitals over a weather report card's headline: current conditions.
  ///
  /// In en, this message translates to:
  /// **'Weather'**
  String get weather_report;

  /// Small capitals over a weather forecast card's headline, with the day it is for, e.g. Wed, Nov 18.
  ///
  /// In en, this message translates to:
  /// **'Forecast · {period}'**
  String weather_forecast(String period);

  /// One sky word of a weather report, in small letters (the app capitalises the first word of the line). The cases are the words bots send; keep the case names, translate the words.
  ///
  /// In en, this message translates to:
  /// **'{sky, select, clear{clear} sunny{sunny} fair{fair} partly{partly cloudy} cloudy{cloudy} overcast{overcast} fog{fog} frz_fog{freezing fog} mist{mist} haze{haze} smoke{smoke} dust{dust} sand{sand} ash{ash} drizzle{drizzle} rain{rain} showers{showers} tstorm{thunderstorm} snow{snow} blsnow{blowing snow} sleet{sleet} frz_rain{freezing rain} hail{hail} wind{wind} funnel{funnel cloud} other{{sky}}}'**
  String weather_sky(String sky);

  /// A light sky condition, e.g. light rain; {sky} is one of the weather_sky words.
  ///
  /// In en, this message translates to:
  /// **'light {sky}'**
  String weather_light(String sky);

  /// A heavy sky condition, e.g. heavy rain; {sky} is one of the weather_sky words.
  ///
  /// In en, this message translates to:
  /// **'heavy {sky}'**
  String weather_heavy(String sky);

  /// Name of a weather report's sky chip, shown on a long press.
  ///
  /// In en, this message translates to:
  /// **'Sky'**
  String get weather_skyLabel;

  /// Name of a weather report's temperature chip, shown on a long press.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get weather_temperature;

  /// Chip on a weather report: the temperature it feels like, e.g. Feels like 12°C.
  ///
  /// In en, this message translates to:
  /// **'Feels like {value}'**
  String weather_feelsLike(String value);

  /// Chip on a weather report: the dew point, e.g. Dew point 8°C.
  ///
  /// In en, this message translates to:
  /// **'Dew point {value}'**
  String weather_dewPoint(String value);

  /// Chip on a weather forecast: the highest temperature, e.g. High 15°C.
  ///
  /// In en, this message translates to:
  /// **'High {value}'**
  String weather_high(String value);

  /// Chip on a weather forecast: the lowest temperature, e.g. Low 7°C.
  ///
  /// In en, this message translates to:
  /// **'Low {value}'**
  String weather_low(String value);

  /// Chip on a weather report: the sea's surface temperature, e.g. Sea 14°C.
  ///
  /// In en, this message translates to:
  /// **'Sea {value}'**
  String weather_sea(String value);

  /// Name of a weather report's humidity chip, shown on a long press.
  ///
  /// In en, this message translates to:
  /// **'Humidity'**
  String get weather_humidity;

  /// Name of a weather report's wind chip, shown on a long press.
  ///
  /// In en, this message translates to:
  /// **'Wind'**
  String get weather_wind;

  /// After the wind on a weather report: the gusts, e.g. NW 18 km/h, gusts 30 km/h.
  ///
  /// In en, this message translates to:
  /// **'gusts {speed}'**
  String weather_gusts(String speed);

  /// Name of a weather report's air pressure chip, shown on a long press.
  ///
  /// In en, this message translates to:
  /// **'Pressure'**
  String get weather_pressure;

  /// Name of a weather report's visibility chip, shown on a long press.
  ///
  /// In en, this message translates to:
  /// **'Visibility'**
  String get weather_visibility;

  /// Name of a weather report's cloud cover chip, shown on a long press.
  ///
  /// In en, this message translates to:
  /// **'Cloud cover'**
  String get weather_cloud;

  /// Name of a weather report's rain chip, shown on a long press.
  ///
  /// In en, this message translates to:
  /// **'Rain'**
  String get weather_rain;

  /// Name of a weather report's snow chip, shown on a long press.
  ///
  /// In en, this message translates to:
  /// **'Snow'**
  String get weather_snow;

  /// Name of a weather forecast's chance-of-precipitation chip, shown on a long press.
  ///
  /// In en, this message translates to:
  /// **'Chance of rain or snow'**
  String get weather_rainChance;

  /// Name of a weather report's UV index chip, shown on a long press.
  ///
  /// In en, this message translates to:
  /// **'UV index'**
  String get weather_uv;

  /// Name of a weather report's air quality chips (AQI, PM2.5), shown on a long press.
  ///
  /// In en, this message translates to:
  /// **'Air quality'**
  String get weather_airQuality;

  /// Name of a weather report's lightning chip, shown on a long press.
  ///
  /// In en, this message translates to:
  /// **'Nearest lightning in the last 15 minutes'**
  String get weather_lightning;

  /// Name of a weather report's waves chip (height, period, direction), shown on a long press.
  ///
  /// In en, this message translates to:
  /// **'Waves'**
  String get weather_waves;

  /// Name of a weather report's tide chip (high or low, time, height), shown on a long press.
  ///
  /// In en, this message translates to:
  /// **'Tide'**
  String get weather_tide;

  /// Name of a weather report's river level chip, shown on a long press.
  ///
  /// In en, this message translates to:
  /// **'River stage / flood stage'**
  String get weather_river;

  /// Name of a weather report's Kp index and solar flux chips, shown on a long press.
  ///
  /// In en, this message translates to:
  /// **'Space weather'**
  String get weather_space;

  /// Name of a weather report's sunrise and sunset chip, shown on a long press.
  ///
  /// In en, this message translates to:
  /// **'Sunrise and sunset'**
  String get weather_sun;

  /// Name of a weather report's station chip, shown on a long press.
  ///
  /// In en, this message translates to:
  /// **'Station'**
  String get weather_station;

  /// Name of a weather report's chip naming a weather alert in force, shown on a long press.
  ///
  /// In en, this message translates to:
  /// **'Alert in force'**
  String get weather_alertInForce;

  /// No description provided for @tray_voice.
  ///
  /// In en, this message translates to:
  /// **'Voice note'**
  String get tray_voice;

  /// No description provided for @voice_settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Voice notes'**
  String get voice_settingsTitle;

  /// No description provided for @voice_enableHint.
  ///
  /// In en, this message translates to:
  /// **'Record, send and play voice notes over the radio. Needs the {size} voice model on this phone.'**
  String voice_enableHint(String size);

  /// No description provided for @voice_modelTitle.
  ///
  /// In en, this message translates to:
  /// **'Voice model'**
  String get voice_modelTitle;

  /// No description provided for @voice_modelNeeded.
  ///
  /// In en, this message translates to:
  /// **'Needed to record and play voice notes: {size}'**
  String voice_modelNeeded(String size);

  /// No description provided for @voice_downloadModel.
  ///
  /// In en, this message translates to:
  /// **'Download voice model'**
  String get voice_downloadModel;

  /// No description provided for @voice_deleteModel.
  ///
  /// In en, this message translates to:
  /// **'Delete voice model'**
  String get voice_deleteModel;

  /// No description provided for @voice_deleteModelTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete the voice model?'**
  String get voice_deleteModelTitle;

  /// No description provided for @voice_deleteModelBody.
  ///
  /// In en, this message translates to:
  /// **'Voice notes can\'t be recorded or played until it\'s downloaded again ({size}).'**
  String voice_deleteModelBody(String size);

  /// No description provided for @voice_downloadName.
  ///
  /// In en, this message translates to:
  /// **'Voice model ({index} of {count})'**
  String voice_downloadName(int index, int count);

  /// No description provided for @voice_downloadLicenceName.
  ///
  /// In en, this message translates to:
  /// **'Voice model licence ({index} of {count})'**
  String voice_downloadLicenceName(int index, int count);

  /// No description provided for @voice_licencesLink.
  ///
  /// In en, this message translates to:
  /// **'{credit} · Licences'**
  String voice_licencesLink(String credit);

  /// No description provided for @voice_licencesTitle.
  ///
  /// In en, this message translates to:
  /// **'Voice model licences'**
  String get voice_licencesTitle;

  /// No description provided for @voice_licencesIntro.
  ///
  /// In en, this message translates to:
  /// **'Voice notes are coded with Kyutai\'s Mimi (CC BY 4.0) and cleared of background noise with Xiph\'s RNNoise (BSD-3-Clause). These are the notices and licences that come with them.'**
  String get voice_licencesIntro;

  /// No description provided for @voice_licencesMissing.
  ///
  /// In en, this message translates to:
  /// **'The licence texts download with the voice model.'**
  String get voice_licencesMissing;

  /// No description provided for @voice_noiseFilter.
  ///
  /// In en, this message translates to:
  /// **'Noise filter'**
  String get voice_noiseFilter;

  /// No description provided for @voice_noiseFilterHint.
  ///
  /// In en, this message translates to:
  /// **'Takes out background noise before a note is sent'**
  String get voice_noiseFilterHint;

  /// No description provided for @voice_quality.
  ///
  /// In en, this message translates to:
  /// **'Sound quality'**
  String get voice_quality;

  /// No description provided for @voice_qualityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get voice_qualityLow;

  /// No description provided for @voice_qualityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get voice_qualityMedium;

  /// No description provided for @voice_qualityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get voice_qualityHigh;

  /// No description provided for @voice_qualityDrops.
  ///
  /// In en, this message translates to:
  /// **'A longer note drops lower to fit'**
  String get voice_qualityDrops;

  /// No description provided for @voice_qualityPerPacket.
  ///
  /// In en, this message translates to:
  /// **'About {seconds} s of speech in each packet'**
  String voice_qualityPerPacket(String seconds);

  /// No description provided for @voice_title.
  ///
  /// In en, this message translates to:
  /// **'Voice note'**
  String get voice_title;

  /// No description provided for @voice_cantRead.
  ///
  /// In en, this message translates to:
  /// **'This voice note can\'t be read'**
  String get voice_cantRead;

  /// No description provided for @voice_newer.
  ///
  /// In en, this message translates to:
  /// **'This voice note needs a newer MeshTrax'**
  String get voice_newer;

  /// No description provided for @voice_playOnPhone.
  ///
  /// In en, this message translates to:
  /// **'Play it on your phone'**
  String get voice_playOnPhone;

  /// No description provided for @voice_getVoice.
  ///
  /// In en, this message translates to:
  /// **'Get voice notes'**
  String get voice_getVoice;

  /// No description provided for @voice_getVoiceHint.
  ///
  /// In en, this message translates to:
  /// **'To play it, this phone needs the voice model: {size}.'**
  String voice_getVoiceHint(String size);

  /// No description provided for @voice_offHint.
  ///
  /// In en, this message translates to:
  /// **'Voice notes are off on this phone.'**
  String get voice_offHint;

  /// No description provided for @voice_getVoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Get voice notes?'**
  String get voice_getVoiceTitle;

  /// No description provided for @voice_getVoiceBody.
  ///
  /// In en, this message translates to:
  /// **'MeshTrax downloads the voice model, {size}, so it can record and play voice notes. Keep MeshTrax open until it finishes; it also shows in App settings, Messaging, Voice notes.'**
  String voice_getVoiceBody(String size);

  /// No description provided for @voice_play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get voice_play;

  /// No description provided for @voice_stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get voice_stop;

  /// No description provided for @voice_preparing.
  ///
  /// In en, this message translates to:
  /// **'Getting it ready…'**
  String get voice_preparing;

  /// No description provided for @voice_partial.
  ///
  /// In en, this message translates to:
  /// **'{have} of {count} packets'**
  String voice_partial(int have, int count);

  /// No description provided for @voice_noMemory.
  ///
  /// In en, this message translates to:
  /// **'Not enough free memory. Close other apps and try again.'**
  String get voice_noMemory;

  /// No description provided for @voice_playFailed.
  ///
  /// In en, this message translates to:
  /// **'It couldn\'t be played'**
  String get voice_playFailed;

  /// No description provided for @voice_incoming.
  ///
  /// In en, this message translates to:
  /// **'Voice note from {name}: {have} of {count}'**
  String voice_incoming(String name, int have, int count);

  /// No description provided for @voice_incomingLost.
  ///
  /// In en, this message translates to:
  /// **'Voice note from {name} didn\'t all arrive ({have} of {count})'**
  String voice_incomingLost(String name, int have, int count);

  /// No description provided for @voice_playWhatCame.
  ///
  /// In en, this message translates to:
  /// **'Play what came'**
  String get voice_playWhatCame;

  /// No description provided for @voice_notConnected.
  ///
  /// In en, this message translates to:
  /// **'Connect a radio to send a voice note'**
  String get voice_notConnected;

  /// No description provided for @voice_radioTooOld.
  ///
  /// In en, this message translates to:
  /// **'This radio\'s firmware is too old to send voice notes. It needs 1.15 or newer.'**
  String get voice_radioTooOld;

  /// No description provided for @voice_waitTitle.
  ///
  /// In en, this message translates to:
  /// **'Wait to send'**
  String get voice_waitTitle;

  /// No description provided for @voice_waitText.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{Wait a minute} other{Wait {minutes} minutes}}: on MeshCore frequencies, photos, TREX and voice notes sent through repeaters share the air.'**
  String voice_waitText(int minutes);

  /// No description provided for @voice_starting.
  ///
  /// In en, this message translates to:
  /// **'Getting ready…'**
  String get voice_starting;

  /// No description provided for @voice_recording.
  ///
  /// In en, this message translates to:
  /// **'Recording'**
  String get voice_recording;

  /// No description provided for @voice_recorded.
  ///
  /// In en, this message translates to:
  /// **'{speech} · about {left} left'**
  String voice_recorded(String speech, String left);

  /// No description provided for @voice_recordHint.
  ///
  /// In en, this message translates to:
  /// **'Pauses are shortened. It stops by itself when the note is full.'**
  String get voice_recordHint;

  /// No description provided for @voice_finishing.
  ///
  /// In en, this message translates to:
  /// **'Finishing…'**
  String get voice_finishing;

  /// No description provided for @voice_full.
  ///
  /// In en, this message translates to:
  /// **'The note is full'**
  String get voice_full;

  /// After a recording too long for its packets at the chosen sound quality; quality = voice_qualityMedium or voice_qualityLow
  ///
  /// In en, this message translates to:
  /// **'{quality} quality, so it fits'**
  String voice_droppedTo(String quality);

  /// No description provided for @voice_ready.
  ///
  /// In en, this message translates to:
  /// **'{length} in {packets, plural, =1{1 packet} other{{packets} packets}} + repair'**
  String voice_ready(String length, int packets);

  /// No description provided for @voice_waitAfter.
  ///
  /// In en, this message translates to:
  /// **'Then photos, TREX and voice notes through repeaters wait {minutes} min'**
  String voice_waitAfter(int minutes);

  /// No description provided for @voice_openChannel.
  ///
  /// In en, this message translates to:
  /// **'{channel} is open: anyone who joins it can hear this.'**
  String voice_openChannel(String channel);

  /// No description provided for @voice_send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get voice_send;

  /// No description provided for @voice_listen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get voice_listen;

  /// No description provided for @voice_again.
  ///
  /// In en, this message translates to:
  /// **'Record again'**
  String get voice_again;

  /// No description provided for @voice_nothingHeard.
  ///
  /// In en, this message translates to:
  /// **'No speech was heard'**
  String get voice_nothingHeard;

  /// No description provided for @voice_noMicrophone.
  ///
  /// In en, this message translates to:
  /// **'MeshTrax may not use the microphone. Allow it in the phone\'s settings.'**
  String get voice_noMicrophone;

  /// No description provided for @voice_failed.
  ///
  /// In en, this message translates to:
  /// **'The recording stopped'**
  String get voice_failed;

  /// Switch in App settings, Messaging: local repair, off by default. This phone sends the packets another phone asked for of a photo, voice note or TREX it holds, in the sender's place.
  ///
  /// In en, this message translates to:
  /// **'Help others get the rest'**
  String get repair_settingsTitle;

  /// No description provided for @repair_settingsHint.
  ///
  /// In en, this message translates to:
  /// **'When someone is missing part of a photo, voice note or TREX you got, your phone can send it to them. The phone closest to them goes first.'**
  String get repair_settingsHint;

  /// Title of the one-time question shown the first time another phone asks for packets this phone could have sent.
  ///
  /// In en, this message translates to:
  /// **'Help others get the rest?'**
  String get repair_offerTitle;

  /// Body of the one-time question. {channel} is the channel's name. The button names Ask for the rest as it is translated (photo_askForRest).
  ///
  /// In en, this message translates to:
  /// **'Photos, voice notes and TREX travel over the mesh in small pieces. Sometimes a piece gets lost, and the person missing it taps Ask for the rest.\n\nSomeone on {channel} just asked, and your phone has the pieces they\'re missing.\n\nTurn this on and your phone can send those pieces for them. The phone closest to them goes first, so usually only one phone sends.\n\nIt uses a little of your radio\'s time now and then. You can change this any time in Settings.'**
  String repair_offerBody(String channel);

  /// No description provided for @repair_notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get repair_notNow;

  /// No description provided for @repair_turnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get repair_turnOn;

  /// Strip at the top of the contacts list. The radio knows a text's recipient, and a message's sender, by the first six bytes of the key only.
  ///
  /// In en, this message translates to:
  /// **'{count} contacts on the radio share a key start'**
  String keyClash_strip(int count);

  /// No description provided for @keyClash_title.
  ///
  /// In en, this message translates to:
  /// **'Key clash on the radio'**
  String get keyClash_title;

  /// After the six shared key bytes, in red, on the key clash sheet.
  ///
  /// In en, this message translates to:
  /// **'Standard DMs may go to the wrong one or show in the wrong chat'**
  String get keyClash_risk;

  /// When this phone last sent the contact a message, e.g. Messaged 12/14 3:05 PM.
  ///
  /// In en, this message translates to:
  /// **'Messaged {when}'**
  String keyClash_messaged(String when);

  /// No description provided for @keyClash_neverMessaged.
  ///
  /// In en, this message translates to:
  /// **'Never messaged'**
  String get keyClash_neverMessaged;

  /// Main button of the key clash sheet: removes every contact but the picked one.
  ///
  /// In en, this message translates to:
  /// **'Remove the others from the radio'**
  String get keyClash_removeOthers;

  /// No description provided for @keyClash_removeConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove {names} from the radio? Your chats with them are deleted too.'**
  String keyClash_removeConfirm(String names);

  /// In red on a contact's own sheet: the contacts its key starts the same as.
  ///
  /// In en, this message translates to:
  /// **'Key clash with {names}'**
  String keyClash_with(String names);

  /// In a chat bubble whose GIF did not load; a tap tries again.
  ///
  /// In en, this message translates to:
  /// **'Can\'t load GIF\nTap to retry'**
  String get gif_cantLoad;

  /// In a chat bubble whose GIF is not loaded yet.
  ///
  /// In en, this message translates to:
  /// **'Tap to load GIF'**
  String get gif_tapToLoad;

  /// Tooltip of the clock icon on a contact's row: its last-seen time is when the app heard it, since its own clock is wrong.
  ///
  /// In en, this message translates to:
  /// **'Sender\'s clock is wrong — showing time received'**
  String get contacts_clockCorrected;

  /// Card title in App settings: terms of use and blocked senders.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get appSettings_privacy;

  /// No description provided for @appSettings_termsOfUse.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use'**
  String get appSettings_termsOfUse;

  /// No description provided for @appSettings_noBlocked.
  ///
  /// In en, this message translates to:
  /// **'No blocked users. Long-press a message to block or report a sender.'**
  String get appSettings_noBlocked;

  /// No description provided for @appSettings_blockedContact.
  ///
  /// In en, this message translates to:
  /// **'Blocked contact'**
  String get appSettings_blockedContact;

  /// No description provided for @appSettings_blockedChannelSender.
  ///
  /// In en, this message translates to:
  /// **'Blocked channel sender'**
  String get appSettings_blockedChannelSender;

  /// No description provided for @appSettings_unblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get appSettings_unblock;

  /// Card title in App settings.
  ///
  /// In en, this message translates to:
  /// **'Connection'**
  String get appSettings_connection;

  /// Switch in App settings and item in the scanner menu: connect to the last radio when the app opens.
  ///
  /// In en, this message translates to:
  /// **'Auto-connect on startup'**
  String get appSettings_autoConnect;

  /// No description provided for @appSettings_autoConnectSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Automatically connect to the last Bluetooth device when the app opens. Disconnect from the menu to choose a different device.'**
  String get appSettings_autoConnectSubtitle;

  /// No description provided for @appSettings_autoFavorite.
  ///
  /// In en, this message translates to:
  /// **'Auto set as favorite on chat'**
  String get appSettings_autoFavorite;

  /// No description provided for @appSettings_autoFavoriteSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Automatically mark a contact as a favorite when starting a chat. The hardware will possibly overwrite a contact that is not a favorite, so it is recommended to keep this enabled.'**
  String get appSettings_autoFavoriteSubtitle;

  /// No description provided for @appSettings_autoFavoriteOn.
  ///
  /// In en, this message translates to:
  /// **'Auto-favorite enabled'**
  String get appSettings_autoFavoriteOn;

  /// No description provided for @appSettings_autoFavoriteOff.
  ///
  /// In en, this message translates to:
  /// **'Auto-favorite disabled'**
  String get appSettings_autoFavoriteOff;

  /// No description provided for @appSettings_inlineGifs.
  ///
  /// In en, this message translates to:
  /// **'Inline GIFs'**
  String get appSettings_inlineGifs;

  /// No description provided for @appSettings_inlineGifsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Render Giphy links as animated GIFs in chat'**
  String get appSettings_inlineGifsSubtitle;

  /// No description provided for @appSettings_gifsAsLinks.
  ///
  /// In en, this message translates to:
  /// **'Send GIFs as links'**
  String get appSettings_gifsAsLinks;

  /// No description provided for @appSettings_gifsAsLinksSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sends a Giphy https link instead of a g: code. People on apps that can\'t decode g: codes can tap the link to see the GIF.'**
  String get appSettings_gifsAsLinksSubtitle;

  /// The top bar's signal readout while Discover runs; one short word.
  ///
  /// In en, this message translates to:
  /// **'Wait'**
  String get signal_wait;

  /// A reaction as a notification or a chat-list preview.
  ///
  /// In en, this message translates to:
  /// **'Reacted {emoji}'**
  String notification_reacted(String emoji);

  /// A GIF message as a notification or a chat-list preview.
  ///
  /// In en, this message translates to:
  /// **'Sent a GIF'**
  String get notification_sentGif;

  /// A drawing message as a notification or a chat-list preview.
  ///
  /// In en, this message translates to:
  /// **'Sent a drawing'**
  String get notification_sentDrawing;

  /// Title of Android's ongoing notification while the app keeps the radio connected.
  ///
  /// In en, this message translates to:
  /// **'MeshTrax running'**
  String get background_title;

  /// No description provided for @background_text.
  ///
  /// In en, this message translates to:
  /// **'Keeping radio connected'**
  String get background_text;

  /// Name of the app's ongoing-notification category in Android's settings.
  ///
  /// In en, this message translates to:
  /// **'MeshTrax Background'**
  String get background_channelName;

  /// No description provided for @background_channelDescription.
  ///
  /// In en, this message translates to:
  /// **'Keeps MeshTrax running in the background.'**
  String get background_channelDescription;

  /// No description provided for @discoveredContacts_deleteSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Remove discovered contacts from this device.'**
  String get discoveredContacts_deleteSubtitle;

  /// No description provided for @discoveredContacts_includeRepeaters.
  ///
  /// In en, this message translates to:
  /// **'Include Repeaters'**
  String get discoveredContacts_includeRepeaters;

  /// No description provided for @discoveredContacts_olderThan.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Older than 1 day} other{Older than {days} days}}'**
  String discoveredContacts_olderThan(int days);

  /// No description provided for @discoveredContacts_deletedOlderThan.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Deleted discovered contacts older than 1 day.} other{Deleted discovered contacts older than {days} days.}}'**
  String discoveredContacts_deletedOlderThan(int days);

  /// No description provided for @discoveredContacts_all.
  ///
  /// In en, this message translates to:
  /// **'All Discovered Contacts'**
  String get discoveredContacts_all;

  /// No description provided for @discoveredContacts_deletedAll.
  ///
  /// In en, this message translates to:
  /// **'Deleted all discovered contacts.'**
  String get discoveredContacts_deletedAll;

  /// After a repeater's settings save: how many of the commands failed, and the first failure (a command and the repeater's reply).
  ///
  /// In en, this message translates to:
  /// **'{failed, plural, =1{1 of {total} failed: {first}} other{{failed} of {total} failed: {first}}}'**
  String repeater_settingsFailedCount(int failed, int total, String first);

  /// Under a channel message being sent again: the attempt and the most attempts.
  ///
  /// In en, this message translates to:
  /// **'Retrying ({attempt}/{max})'**
  String chat_retryingCount(int attempt, int max);

  /// Under a message: the repeaters it came through.
  ///
  /// In en, this message translates to:
  /// **'via {path}'**
  String chat_via(String path);

  /// A room post whose author the app doesn't know: the first bytes of their key.
  ///
  /// In en, this message translates to:
  /// **'Unknown [{id}]'**
  String chat_unknownAuthor(String id);

  /// Hint in the map filter field for the start of a public key, in hex.
  ///
  /// In en, this message translates to:
  /// **'e.g. ab12'**
  String get map_publicKeyPrefixHint;

  /// A name or value the app does not know.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get common_unknown;

  /// A radio backup stopped because the radio disconnected.
  ///
  /// In en, this message translates to:
  /// **'Backup aborted: the radio is not connected'**
  String get backup_abortedNotConnected;

  /// A radio backup stopped because a step took too long. step is one of the backup_step texts.
  ///
  /// In en, this message translates to:
  /// **'Backup aborted: {step} did not finish in time'**
  String backup_abortedTimeout(String step);

  /// Step of a radio backup, inside backup_abortedTimeout.
  ///
  /// In en, this message translates to:
  /// **'channel sync'**
  String get backup_stepChannelSync;

  /// Step of a radio backup, inside backup_abortedTimeout.
  ///
  /// In en, this message translates to:
  /// **'contact sync'**
  String get backup_stepContactSync;

  /// Step of a radio backup, inside backup_abortedTimeout: all contacts read again from the radio.
  ///
  /// In en, this message translates to:
  /// **'full contact sync'**
  String get backup_stepFullContactSync;

  /// A problem listed after a radio restore.
  ///
  /// In en, this message translates to:
  /// **'Radio identity key was not accepted'**
  String get restore_identityNotAccepted;

  /// A problem listed after a radio restore: the radio refused a setting. what is a restore_label text.
  ///
  /// In en, this message translates to:
  /// **'{what} was not accepted'**
  String restore_notAccepted(String what);

  /// A problem listed after a radio restore: the radio refused a command-line setting (the command as sent).
  ///
  /// In en, this message translates to:
  /// **'\"{command}\" was not accepted'**
  String restore_commandNotAccepted(String command);

  /// A problem listed after a radio restore: a command-line setting got no answer.
  ///
  /// In en, this message translates to:
  /// **'\"{command}\" got no reply'**
  String restore_commandNoReply(String command);

  /// A problem listed after a radio restore.
  ///
  /// In en, this message translates to:
  /// **'Channel \"{name}\" was not accepted'**
  String restore_channelNotAccepted(String name);

  /// A problem listed after a radio restore: a channel with no name, by its slot number.
  ///
  /// In en, this message translates to:
  /// **'Channel slot {slot} was not accepted'**
  String restore_channelSlotNotAccepted(int slot);

  /// A problem listed after a radio restore: a slot the backup leaves empty could not be emptied.
  ///
  /// In en, this message translates to:
  /// **'Channel slot {slot} was not cleared'**
  String restore_channelSlotNotCleared(int slot);

  /// A problem listed after a radio restore.
  ///
  /// In en, this message translates to:
  /// **'Contact \"{name}\" was not accepted'**
  String restore_contactNotAccepted(String name);

  /// A problem listed after a radio restore.
  ///
  /// In en, this message translates to:
  /// **'Radio did not confirm the restored identity in time'**
  String get restore_identityNotConfirmed;

  /// A problem listed after a radio restore.
  ///
  /// In en, this message translates to:
  /// **'Contact list was still syncing back when the restore finished'**
  String get restore_contactsStillSyncing;

  /// Health check detail: a radio channel slot with a key and no name.
  ///
  /// In en, this message translates to:
  /// **'Slot {slot} is keyed but has no name.'**
  String channelHealth_noName(int slot);

  /// Health check detail. slots is a list of slot numbers; name is the channel.
  ///
  /// In en, this message translates to:
  /// **'Duplicate channel: slots {slots} share the same key ({name}). Delete the extra slot.'**
  String channelHealth_duplicate(String slots, String name);

  /// Health check detail. names is a list of channel names.
  ///
  /// In en, this message translates to:
  /// **'Channels {names} share an on-air hash — delivery still works, but expect slower decode and identical-looking traffic to sniffers.'**
  String channelHealth_sharedHash(String names);

  /// Why a restore left a setting unchanged, inside restore_settingNote.
  ///
  /// In en, this message translates to:
  /// **'not in the backup'**
  String get restore_whyNotInBackup;

  /// Why a restore left a setting unchanged, inside restore_settingNote.
  ///
  /// In en, this message translates to:
  /// **'not supported by this radio\'s firmware'**
  String get restore_whyUnsupported;

  /// Why a restore left contact auto-add unchanged, inside restore_settingNote.
  ///
  /// In en, this message translates to:
  /// **'this radio can only turn it on or off, and the backup allows some types but not others'**
  String get restore_whyOnOffOnly;

  /// Why a restore left the WiFi settings unchanged, inside restore_settingNote.
  ///
  /// In en, this message translates to:
  /// **'this radio has no WiFi'**
  String get restore_whyNoWifi;

  /// One line of what a restore left unchanged: the setting, and why.
  ///
  /// In en, this message translates to:
  /// **'{what} ({why})'**
  String restore_settingNote(String what, String why);

  /// Shown after a restore: the radio refused repeat on the backup's frequency, so the radio settings went without it.
  ///
  /// In en, this message translates to:
  /// **'Client repeat was turned off: the backed-up frequency is not allowed for repeating'**
  String get restore_repeatTurnedOff;

  /// What a restore left unchanged: the WiFi password, which no backup holds.
  ///
  /// In en, this message translates to:
  /// **'WiFi password (backups never keep it: enter it in WiFi settings, then restart the radio)'**
  String get restore_wifiPasswordNote;

  /// A radio setting a restore writes, inside restore_notAccepted or restore_settingNote.
  ///
  /// In en, this message translates to:
  /// **'Radio settings'**
  String get restore_labelRadioSettings;

  /// A radio setting a restore writes, inside restore_notAccepted or restore_settingNote.
  ///
  /// In en, this message translates to:
  /// **'Transmit power'**
  String get restore_labelTxPower;

  /// A radio setting a restore writes, inside restore_notAccepted or restore_settingNote.
  ///
  /// In en, this message translates to:
  /// **'Path hash size'**
  String get restore_labelPathHashSize;

  /// A radio setting a restore writes, inside restore_notAccepted or restore_settingNote.
  ///
  /// In en, this message translates to:
  /// **'Telemetry and advert settings'**
  String get restore_labelTelemetryAdvert;

  /// A radio setting a restore writes, inside restore_notAccepted or restore_settingNote.
  ///
  /// In en, this message translates to:
  /// **'Contact auto-add settings'**
  String get restore_labelAutoAddSettings;

  /// A radio setting a restore writes, inside restore_notAccepted or restore_settingNote.
  ///
  /// In en, this message translates to:
  /// **'Default flood scope'**
  String get restore_labelFloodScope;

  /// A radio setting a restore writes, inside restore_notAccepted or restore_settingNote.
  ///
  /// In en, this message translates to:
  /// **'Tuning settings'**
  String get restore_labelTuning;

  /// A radio setting a restore writes, by its own name on the radio (such as gps).
  ///
  /// In en, this message translates to:
  /// **'Setting {key}'**
  String restore_labelSetting(String key);

  /// A radio setting a restore writes, inside restore_notAccepted or restore_settingNote.
  ///
  /// In en, this message translates to:
  /// **'Client repeat'**
  String get restore_labelClientRepeat;

  /// A radio setting a restore writes, inside restore_notAccepted or restore_settingNote.
  ///
  /// In en, this message translates to:
  /// **'Telemetry sharing'**
  String get restore_labelTelemetrySharing;

  /// A radio setting a restore writes, inside restore_notAccepted or restore_settingNote.
  ///
  /// In en, this message translates to:
  /// **'Contact auto-add'**
  String get restore_labelAutoAdd;

  /// A radio setting a restore writes, inside restore_notAccepted or restore_settingNote.
  ///
  /// In en, this message translates to:
  /// **'Auto-add hop limit'**
  String get restore_labelAutoAddHops;

  /// Radio settings a restore can't write, by their own names on the radio, inside restore_settingNote.
  ///
  /// In en, this message translates to:
  /// **'Radio settings {names}'**
  String restore_labelRadioSettingsNamed(String names);

  /// A radio setting a restore writes, inside restore_notAccepted or restore_settingNote.
  ///
  /// In en, this message translates to:
  /// **'Command-line settings'**
  String get restore_labelCliSettings;

  /// A radio setting a restore writes, inside restore_notAccepted or restore_settingNote.
  ///
  /// In en, this message translates to:
  /// **'WiFi'**
  String get restore_labelWifi;

  /// A radio setting a backup could not save, in the list inside settings_backupNotSaved.
  ///
  /// In en, this message translates to:
  /// **'telemetry sharing'**
  String get backup_notSavedTelemetry;

  /// A radio setting a backup could not save, in the list inside settings_backupNotSaved.
  ///
  /// In en, this message translates to:
  /// **'location in adverts'**
  String get backup_notSavedAdvertLocation;

  /// A radio setting a backup could not save, in the list inside settings_backupNotSaved.
  ///
  /// In en, this message translates to:
  /// **'multiple acks'**
  String get backup_notSavedMultiAcks;

  /// A radio setting a backup could not save, in the list inside settings_backupNotSaved.
  ///
  /// In en, this message translates to:
  /// **'contact auto-add'**
  String get backup_notSavedAutoAdd;

  /// A radio setting a backup could not save, in the list inside settings_backupNotSaved.
  ///
  /// In en, this message translates to:
  /// **'auto-add hop limit'**
  String get backup_notSavedAutoAddHops;

  /// A radio setting a backup could not save, in the list inside settings_backupNotSaved.
  ///
  /// In en, this message translates to:
  /// **'client repeat'**
  String get backup_notSavedClientRepeat;

  /// A radio setting a backup could not save, in the list inside settings_backupNotSaved.
  ///
  /// In en, this message translates to:
  /// **'path hash size'**
  String get backup_notSavedPathHash;

  /// A radio setting a backup could not save, in the list inside settings_backupNotSaved.
  ///
  /// In en, this message translates to:
  /// **'default flood scope'**
  String get backup_notSavedFloodScope;

  /// A radio setting a backup could not save, in the list inside settings_backupNotSaved.
  ///
  /// In en, this message translates to:
  /// **'tuning'**
  String get backup_notSavedTuning;

  /// A radio setting a backup could not save, in the list inside settings_backupNotSaved.
  ///
  /// In en, this message translates to:
  /// **'command-line settings'**
  String get backup_notSavedCli;

  /// Label of a row in Settings, device info.
  ///
  /// In en, this message translates to:
  /// **'Firmware Version'**
  String get settings_infoFirmwareVersion;

  /// Label of a row in Settings, device info.
  ///
  /// In en, this message translates to:
  /// **'Protocol Version'**
  String get settings_infoProtocolVersion;

  /// Label of a row in Settings, device info.
  ///
  /// In en, this message translates to:
  /// **'Transport Type'**
  String get settings_infoTransportType;

  /// Label of a row in Settings, device info.
  ///
  /// In en, this message translates to:
  /// **'Current TX Power'**
  String get settings_infoCurrentTxPower;

  /// Label of a row in Settings, device info.
  ///
  /// In en, this message translates to:
  /// **'Max TX Power'**
  String get settings_infoMaxTxPower;

  /// Label of a row in Settings, device info.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get settings_infoFrequency;

  /// Label of a row in Settings, device info.
  ///
  /// In en, this message translates to:
  /// **'Spreading Factor (SF)'**
  String get settings_infoSpreadingFactor;

  /// Label of a row in Settings, device info.
  ///
  /// In en, this message translates to:
  /// **'Coding Rate (CR)'**
  String get settings_infoCodingRate;

  /// Settings row and dialog title: how many bytes name each hop of a route.
  ///
  /// In en, this message translates to:
  /// **'Path Hash Size'**
  String get settings_pathHashSize;

  /// No description provided for @settings_pathHashSizeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Configure the path hash size (1-2 bytes)'**
  String get settings_pathHashSizeSubtitle;

  /// Settings row and dialog title.
  ///
  /// In en, this message translates to:
  /// **'Forget all routes'**
  String get settings_forgetRoutes;

  /// No description provided for @settings_forgetRoutesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Relearn every route at the current path hash size. The next message to each contact floods once.'**
  String get settings_forgetRoutesSubtitle;

  /// Settings row and dialog title: remove many contacts from the radio at once.
  ///
  /// In en, this message translates to:
  /// **'Purge Contacts'**
  String get settings_purgeContacts;

  /// No description provided for @settings_purgeContactsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Remove non-favorite contacts from device'**
  String get settings_purgeContactsSubtitle;

  /// Settings row.
  ///
  /// In en, this message translates to:
  /// **'Back up this radio'**
  String get settings_backUp;

  /// No description provided for @settings_backUpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save the radio\'s identity, settings, channels, contacts, and app settings to a file'**
  String get settings_backUpSubtitle;

  /// Settings row.
  ///
  /// In en, this message translates to:
  /// **'Restore this radio'**
  String get settings_restore;

  /// No description provided for @settings_restoreSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Set up the radio from a backup file'**
  String get settings_restoreSubtitle;

  /// No description provided for @settings_noLearnedRoutes.
  ///
  /// In en, this message translates to:
  /// **'The radio holds no learned routes.'**
  String get settings_noLearnedRoutes;

  /// Forget all routes, before the user confirms.
  ///
  /// In en, this message translates to:
  /// **'{routes, plural, =1{The radio keeps 1 learned route} other{The radio keeps {routes} learned routes}}, each at the hash size it was learned with. Forgetting them makes the next message to each contact flood once and relearn the route at {bytes, plural, =1{1 byte} other{{bytes} bytes}}.'**
  String settings_forgetRoutesConfirm(int routes, int bytes);

  /// Button: forget all routes.
  ///
  /// In en, this message translates to:
  /// **'Forget'**
  String get settings_forget;

  /// No description provided for @settings_forgettingRoutes.
  ///
  /// In en, this message translates to:
  /// **'Forgetting routes…'**
  String get settings_forgettingRoutes;

  /// No description provided for @settings_forgotRoutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Forgot 1 route.} other{Forgot {count} routes.}}'**
  String settings_forgotRoutes(int count);

  /// No description provided for @settings_pathHashSizeHelp.
  ///
  /// In en, this message translates to:
  /// **'Select the number of bytes per hop. Larger hashes reduce collisions but decrease the maximum hop count (1 byte ≈ 64 hops, 2 bytes ≈ 32 hops).'**
  String get settings_pathHashSizeHelp;

  /// A path hash size in the Path Hash Size dialog.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Byte} other{{count} Bytes}}'**
  String settings_pathHashBytes(int count);

  /// No description provided for @settings_pathHashSizeUpdated.
  ///
  /// In en, this message translates to:
  /// **'Path hash size updated.'**
  String get settings_pathHashSizeUpdated;

  /// No description provided for @settings_purgeContactsConfirm.
  ///
  /// In en, this message translates to:
  /// **'This will remove contacts from the device memory. This cannot be undone unless you have a backup.'**
  String get settings_purgeContactsConfirm;

  /// No description provided for @settings_purgeIncludeFavorites.
  ///
  /// In en, this message translates to:
  /// **'Include Favorites'**
  String get settings_purgeIncludeFavorites;

  /// No description provided for @settings_purgeIncludeFavoritesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'If checked, even starred contacts will be removed.'**
  String get settings_purgeIncludeFavoritesSubtitle;

  /// Button: purge contacts.
  ///
  /// In en, this message translates to:
  /// **'Purge'**
  String get settings_purge;

  /// No description provided for @settings_backUpConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Back up this radio?'**
  String get settings_backUpConfirmTitle;

  /// Before a radio backup: what the file holds, and why to keep it safe.
  ///
  /// In en, this message translates to:
  /// **'The backup saves the radio\'s identity, name, radio settings, channels, contacts, and this app\'s settings.\n\nThe file contains the radio\'s private key, channel keys, and saved repeater passwords. Anyone with the file can read your messages and send as this radio, so store it somewhere safe.\n\nOnly settings this radio\'s firmware reports are saved. Settings that only exist on the radio\'s own screen (such as the buzzer) are not included.'**
  String get settings_backUpConfirm;

  /// Button: start the radio backup.
  ///
  /// In en, this message translates to:
  /// **'Back up'**
  String get settings_backUpAction;

  /// No description provided for @settings_backupReadingSettings.
  ///
  /// In en, this message translates to:
  /// **'Reading radio settings...'**
  String get settings_backupReadingSettings;

  /// Title of the progress dialog during a radio backup.
  ///
  /// In en, this message translates to:
  /// **'Backing up'**
  String get settings_backingUp;

  /// No description provided for @settings_backupReadingContact.
  ///
  /// In en, this message translates to:
  /// **'Reading contact {done} of {total}...'**
  String settings_backupReadingContact(int done, int total);

  /// No description provided for @settings_backupFailed.
  ///
  /// In en, this message translates to:
  /// **'Backup failed: {error}'**
  String settings_backupFailed(String error);

  /// No description provided for @settings_backupSavedTo.
  ///
  /// In en, this message translates to:
  /// **'Backup saved to: {path}'**
  String settings_backupSavedTo(String path);

  /// Inside settings_backupNotSaved, when the radio didn't say its firmware version.
  ///
  /// In en, this message translates to:
  /// **'unknown version'**
  String get settings_backupUnknownFirmware;

  /// No description provided for @settings_backupSavedNoKey.
  ///
  /// In en, this message translates to:
  /// **'Backup saved without identity key'**
  String get settings_backupSavedNoKey;

  /// No description provided for @settings_backupSaved.
  ///
  /// In en, this message translates to:
  /// **'Backup saved'**
  String get settings_backupSaved;

  /// No description provided for @settings_backupNoKeyExplained.
  ///
  /// In en, this message translates to:
  /// **'This radio\'s firmware does not allow exporting its identity key. Restoring this backup will set up a radio with a new identity, and your contacts will need to hear from it before they can message it.'**
  String get settings_backupNoKeyExplained;

  /// After a backup: settings the firmware does not report. settings is a list of backup_notSaved texts.
  ///
  /// In en, this message translates to:
  /// **'This radio\'s firmware ({firmware}) does not report these settings, so they were not saved: {settings}. Restoring this backup leaves them as they are on the radio.'**
  String settings_backupNotSaved(String firmware, String settings);

  /// No description provided for @settings_backupParseFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to parse backup data. Ensure it is a valid MeshTrax backup file.'**
  String get settings_backupParseFailed;

  /// No description provided for @settings_restoringContacts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Restoring 1 contact...} other{Restoring {count} contacts...}}'**
  String settings_restoringContacts(int count);

  /// No description provided for @settings_contactsRestored.
  ///
  /// In en, this message translates to:
  /// **'Contacts restored successfully.'**
  String get settings_contactsRestored;

  /// No description provided for @settings_restoreConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore this radio?'**
  String get settings_restoreConfirmTitle;

  /// Before a restore: which backup it is.
  ///
  /// In en, this message translates to:
  /// **'Backup of \"{name}\", with {contacts, plural, =1{1 contact} other{{contacts} contacts}} and {channels, plural, =1{1 channel} other{{channels} channels}}.'**
  String settings_restoreBackupOf(String name, int contacts, int channels);

  /// Before a restore: which backup it is, and when it was made (date and time).
  ///
  /// In en, this message translates to:
  /// **'Backup of \"{name}\", made {made}, with {contacts, plural, =1{1 contact} other{{contacts} contacts}} and {channels, plural, =1{1 channel} other{{channels} channels}}.'**
  String settings_restoreBackupOfMade(
    String name,
    String made,
    int contacts,
    int channels,
  );

  /// No description provided for @settings_restoreReplaces.
  ///
  /// In en, this message translates to:
  /// **'This replaces everything on the connected radio — its identity, name, radio settings, channels, and contacts. This can\'t be undone.'**
  String get settings_restoreReplaces;

  /// settings_restoreReplaces, for a backup that also holds app settings.
  ///
  /// In en, this message translates to:
  /// **'This replaces everything on the connected radio — its identity, name, radio settings, channels, and contacts. You can also overwrite this app\'s settings with the ones in the backup. This can\'t be undone.'**
  String get settings_restoreReplacesOrApp;

  /// No description provided for @settings_restoreNoIdentity.
  ///
  /// In en, this message translates to:
  /// **'This backup has no identity key, so the radio keeps its current identity.'**
  String get settings_restoreNoIdentity;

  /// No description provided for @settings_restoreNewerFirmware.
  ///
  /// In en, this message translates to:
  /// **'The backup came from a radio with newer firmware ({backup}) than this one ({radio}). Settings this radio does not have are left as they are.'**
  String settings_restoreNewerFirmware(String backup, String radio);

  /// Button: restore the radio, keep this app's settings.
  ///
  /// In en, this message translates to:
  /// **'Radio only'**
  String get settings_restoreRadioOnly;

  /// Button: restore the radio and this app's settings.
  ///
  /// In en, this message translates to:
  /// **'Radio + app settings'**
  String get settings_restoreRadioAndApp;

  /// Button: start the restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get settings_restoreAction;

  /// No description provided for @settings_restoreStarting.
  ///
  /// In en, this message translates to:
  /// **'Starting...'**
  String get settings_restoreStarting;

  /// Title of the progress dialog during a restore.
  ///
  /// In en, this message translates to:
  /// **'Restoring'**
  String get settings_restoring;

  /// No description provided for @settings_restoreStepIdentity.
  ///
  /// In en, this message translates to:
  /// **'Restoring identity...'**
  String get settings_restoreStepIdentity;

  /// Restore progress.
  ///
  /// In en, this message translates to:
  /// **'Writing settings ({done} of {total})...'**
  String settings_restoreStepSettings(int done, int total);

  /// Restore progress.
  ///
  /// In en, this message translates to:
  /// **'Writing channels ({done} of {total})...'**
  String settings_restoreStepChannels(int done, int total);

  /// Restore progress.
  ///
  /// In en, this message translates to:
  /// **'Removing contacts not in the backup ({done} of {total})...'**
  String settings_restoreStepRemoveContacts(int done, int total);

  /// Restore progress.
  ///
  /// In en, this message translates to:
  /// **'Writing contacts ({done} of {total})...'**
  String settings_restoreStepContacts(int done, int total);

  /// No description provided for @settings_restoreStepResync.
  ///
  /// In en, this message translates to:
  /// **'Re-reading the radio...'**
  String get settings_restoreStepResync;

  /// No description provided for @settings_restoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Restore failed: {error}'**
  String settings_restoreFailed(String error);

  /// After a restore.
  ///
  /// In en, this message translates to:
  /// **'{contacts, plural, =1{1 contact} other{{contacts} contacts}} and {channels, plural, =1{1 channel} other{{channels} channels}} restored.'**
  String settings_restoreSummaryCounts(int contacts, int channels);

  /// No description provided for @settings_restoreIdentityRestored.
  ///
  /// In en, this message translates to:
  /// **'The radio now uses the backed-up identity. If the original radio is still set up, keep only one of them powered on.'**
  String get settings_restoreIdentityRestored;

  /// No description provided for @settings_restoreIdentityUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This radio\'s firmware does not allow importing an identity key, so it keeps its own identity.'**
  String get settings_restoreIdentityUnsupported;

  /// No description provided for @settings_restoreIdentityMissing.
  ///
  /// In en, this message translates to:
  /// **'The backup has no identity key, so the radio keeps its own identity.'**
  String get settings_restoreIdentityMissing;

  /// No description provided for @settings_restoreContactsRemoved.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 contact that was not in the backup was removed from the radio.} other{{count} contacts that were not in the backup were removed from the radio.}}'**
  String settings_restoreContactsRemoved(int count);

  /// No description provided for @settings_restoreChannelsDropped.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 channel did not fit on this radio and was skipped.} other{{count} channels did not fit on this radio and were skipped.}}'**
  String settings_restoreChannelsDropped(int count);

  /// After a restore: a bulleted list of what went wrong.
  ///
  /// In en, this message translates to:
  /// **'Problems:\n{list}'**
  String settings_restoreProblems(String list);

  /// After a restore: a bulleted list of settings it did not change.
  ///
  /// In en, this message translates to:
  /// **'Left unchanged:\n{list}'**
  String settings_restoreLeftUnchanged(String list);

  /// No description provided for @settings_restoreRestartApp.
  ///
  /// In en, this message translates to:
  /// **'Restart the app to apply all restored app settings.'**
  String get settings_restoreRestartApp;

  /// No description provided for @settings_restoreFinishedWithProblems.
  ///
  /// In en, this message translates to:
  /// **'Restore finished with problems'**
  String get settings_restoreFinishedWithProblems;

  /// No description provided for @settings_restoreComplete.
  ///
  /// In en, this message translates to:
  /// **'Restore complete'**
  String get settings_restoreComplete;

  /// Button after a restore.
  ///
  /// In en, this message translates to:
  /// **'Restart radio'**
  String get settings_restoreRestartRadio;

  /// Button: close the restore summary.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get settings_restoreDone;

  /// Nearby repeaters: the Discover button while it waits for answers.
  ///
  /// In en, this message translates to:
  /// **'Listening...'**
  String get nearby_listening;

  /// Nearby repeaters: the name column.
  ///
  /// In en, this message translates to:
  /// **'Repeater'**
  String get nearby_repeater;

  /// Nearby repeaters: the column of how well each repeater heard this radio. Keep it short.
  ///
  /// In en, this message translates to:
  /// **'↑ Up'**
  String get nearby_up;

  /// Nearby repeaters: the column of how well this radio hears each repeater. Keep it short.
  ///
  /// In en, this message translates to:
  /// **'↓ Down'**
  String get nearby_down;

  /// No description provided for @nearby_waiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for answers...'**
  String get nearby_waiting;

  /// No description provided for @nearby_noneHeard.
  ///
  /// In en, this message translates to:
  /// **'No repeaters heard yet.'**
  String get nearby_noneHeard;

  /// No description provided for @nearby_asking.
  ///
  /// In en, this message translates to:
  /// **'Asking the repeaters that can hear you...'**
  String get nearby_asking;

  /// No description provided for @nearby_answeredSoFar.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 repeater answered so far...} other{{count} repeaters answered so far...}}'**
  String nearby_answeredSoFar(int count);

  /// Discover is the button name, as in nearbyHelp_discoverHead.
  ///
  /// In en, this message translates to:
  /// **'Tap Discover to ask which repeaters can hear you right now.'**
  String get nearby_tapDiscover;

  /// ago is a short age such as 3m.
  ///
  /// In en, this message translates to:
  /// **'No repeater answered ({ago} ago). Repeaters answer at most 4 times every 2 minutes, so try again shortly.'**
  String nearby_noAnswer(String ago);

  /// ago is a short age such as 3m.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 repeater answered ({ago} ago)} other{{count} repeaters answered ({ago} ago)}}'**
  String nearby_answeredAgo(int count, String ago);

  /// Under a nearby repeater. ago is a short age such as 3m.
  ///
  /// In en, this message translates to:
  /// **'answered {ago} ago'**
  String nearby_rowAnswered(String ago);

  /// Under a nearby repeater. ago is a short age such as 3m.
  ///
  /// In en, this message translates to:
  /// **'heard {ago} ago'**
  String nearby_rowHeard(String ago);

  /// Under a nearby repeater: how many contacts share its short code.
  ///
  /// In en, this message translates to:
  /// **'{count} share {code}'**
  String nearby_shareCode(int count, String code);

  /// Under a nearby repeater whose code several contacts share: how far the nearest is.
  ///
  /// In en, this message translates to:
  /// **'nearest {distance}'**
  String nearby_nearest(String distance);

  /// Instead of a distance, for a contact with no known position.
  ///
  /// In en, this message translates to:
  /// **'no position'**
  String get nearby_noPosition;

  /// No description provided for @nearby_notInContacts.
  ///
  /// In en, this message translates to:
  /// **'Not in contacts'**
  String get nearby_notInContacts;

  /// No description provided for @nearby_ambiguous.
  ///
  /// In en, this message translates to:
  /// **'{count} contacts share this code — cannot tell which'**
  String nearby_ambiguous(int count);

  /// Discover is the button name, as in nearbyHelp_discoverHead.
  ///
  /// In en, this message translates to:
  /// **'Only its code is known — Discover to log in'**
  String get nearby_codeOnly;

  /// No description provided for @contacts_autoAdded.
  ///
  /// In en, this message translates to:
  /// **'{name} automatically added to contacts.'**
  String contacts_autoAdded(String name);

  /// No description provided for @contacts_couldNotSave.
  ///
  /// In en, this message translates to:
  /// **'Could not save {name} to contacts.'**
  String contacts_couldNotSave(String name);

  /// No description provided for @qr_cameraNotSupported.
  ///
  /// In en, this message translates to:
  /// **'Camera not supported.\nUse the gallery button.'**
  String get qr_cameraNotSupported;

  /// No description provided for @qr_cameraPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera permission denied.\nPlease enable camera access in settings.'**
  String get qr_cameraPermissionDenied;

  /// No description provided for @qr_cameraUnsupportedDevice.
  ///
  /// In en, this message translates to:
  /// **'Camera not supported on this device.'**
  String get qr_cameraUnsupportedDevice;

  /// details is the camera error, possibly empty.
  ///
  /// In en, this message translates to:
  /// **'Failed to start camera.\n{details}'**
  String qr_cameraFailed(String details);

  /// Shown in place of a map whose style or tiles failed to load.
  ///
  /// In en, this message translates to:
  /// **'The map could not be loaded.'**
  String get map_failedToLoad;

  /// Why a map download failed, inside offlineMaps_failed.
  ///
  /// In en, this message translates to:
  /// **'Could not start the download'**
  String get offlineMaps_startFailed;

  /// Why a map download failed, inside offlineMaps_failed.
  ///
  /// In en, this message translates to:
  /// **'Could not restart the download'**
  String get offlineMaps_restartFailed;

  /// Why a map download failed, inside offlineMaps_failed.
  ///
  /// In en, this message translates to:
  /// **'Could not install the map'**
  String get offlineMaps_installFailed;

  /// Why a map download failed, inside offlineMaps_failed.
  ///
  /// In en, this message translates to:
  /// **'The drive was removed'**
  String get offlineMaps_copyDriveRemoved;

  /// Title of the first-launch dialog the user must agree to.
  ///
  /// In en, this message translates to:
  /// **'Community Guidelines'**
  String get terms_title;

  /// Body of the first-launch dialog. Settings → Privacy names the app menus (common_settings, appSettings_privacy).
  ///
  /// In en, this message translates to:
  /// **'MeshTrax lets you exchange messages over a decentralized LoRa mesh. By continuing you agree to our Terms of Use:\n\n• No objectionable, abusive, harassing, or illegal content.\n• There is zero tolerance for such content and behavior.\n• You can report content and block users from any message.\n\nContent travels peer-to-peer; the developer does not host or control it, but will act on reports. You can review the full Terms in Settings → Privacy.'**
  String get terms_body;

  /// Button: refuse the community guidelines (the app closes).
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get terms_decline;

  /// Button: agree to the community guidelines.
  ///
  /// In en, this message translates to:
  /// **'Agree'**
  String get terms_agree;

  /// No description provided for @report_noEmailApp.
  ///
  /// In en, this message translates to:
  /// **'No email app available to send the report.'**
  String get report_noEmailApp;

  /// Why a map download failed, inside offlineMaps_failed.
  ///
  /// In en, this message translates to:
  /// **'The downloaded file is missing'**
  String get offlineMaps_fileMissing;

  /// Why a map download failed, inside offlineMaps_failed: the file's checksum did not match.
  ///
  /// In en, this message translates to:
  /// **'The file did not pass its check'**
  String get offlineMaps_checkFailed;

  /// Why a copy from a USB drive or SD card failed, inside offlineMaps_failed.
  ///
  /// In en, this message translates to:
  /// **'The file is not on the drive'**
  String get offlineMaps_notOnDrive;

  /// Why a copy from a USB drive or SD card failed, inside offlineMaps_failed.
  ///
  /// In en, this message translates to:
  /// **'Could not copy from the drive'**
  String get offlineMaps_copyFailed;

  /// Why the download of a file that is not a map (trail routing, places, the photo or voice model) failed, inside offlineMaps_failed or photo_modelFailed: the file could not be read to check it.
  ///
  /// In en, this message translates to:
  /// **'Could not check the downloaded file'**
  String get offlineMaps_couldNotCheck;

  /// Why a download failed, inside offlineMaps_failed or photo_modelFailed: the connection to the server was lost, could not be made, or timed out.
  ///
  /// In en, this message translates to:
  /// **'No connection to the server'**
  String get offlineMaps_noConnection;

  /// Why a download failed, inside offlineMaps_failed or photo_modelFailed: the downloader could not read or write. It reports many network errors this way too, so it may be either.
  ///
  /// In en, this message translates to:
  /// **'Storage or network error'**
  String get offlineMaps_storageOrNetworkError;

  /// Why a download failed, inside offlineMaps_failed or photo_modelFailed: the file's web address is not a valid one.
  ///
  /// In en, this message translates to:
  /// **'Invalid download address'**
  String get offlineMaps_badAddress;

  /// Why a download failed, inside offlineMaps_failed or photo_modelFailed: a paused or interrupted download could not go on from where it stopped (its partial file is gone, or the file on the server changed). Not offlineMaps_restartFailed, which is about a download the app was closed in the middle of.
  ///
  /// In en, this message translates to:
  /// **'Could not continue the download where it stopped'**
  String get offlineMaps_resumeFailed;

  /// Why a download failed, inside offlineMaps_failed or photo_modelFailed, when the downloader gives no kind of failure.
  ///
  /// In en, this message translates to:
  /// **'Unknown error'**
  String get offlineMaps_unknownError;

  /// Why the download of a file that is not a map (trail or water routing, places, the photo or voice model) failed, inside offlineMaps_failed or photo_modelFailed: the file was downloaded and checked, but the app could not install it.
  ///
  /// In en, this message translates to:
  /// **'Could not install the downloaded file'**
  String get offlineMaps_fileInstallFailed;

  /// No description provided for @healthRule_radioNameTitle.
  ///
  /// In en, this message translates to:
  /// **'Radio still has its default name'**
  String get healthRule_radioNameTitle;

  /// No description provided for @healthRule_radioNameWhy.
  ///
  /// In en, this message translates to:
  /// **'Your radio is still using its default name, a string of letters and numbers, so people can\'t tell who you are.'**
  String get healthRule_radioNameWhy;

  /// No description provided for @healthRule_radioFrequencyTitle.
  ///
  /// In en, this message translates to:
  /// **'Radio is not on a regional preset'**
  String get healthRule_radioFrequencyTitle;

  /// No description provided for @healthRule_radioFrequencyWhy.
  ///
  /// In en, this message translates to:
  /// **'The radio\'s settings do not match any regional preset in the app. If your local mesh uses a preset, you may not hear it or be heard by it.'**
  String get healthRule_radioFrequencyWhy;

  /// No description provided for @healthRule_radioFactorySettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Radio is still on its factory frequency'**
  String get healthRule_radioFactorySettingsTitle;

  /// No description provided for @healthRule_radioFactorySettingsWhy.
  ///
  /// In en, this message translates to:
  /// **'Outside the EU, the UK and Switzerland, choose your region\'s preset so you can hear your local mesh and be heard by it. If this already matches your local mesh, tap Don\'t show again.'**
  String get healthRule_radioFactorySettingsWhy;

  /// No description provided for @healthRule_radioPositionTitle.
  ///
  /// In en, this message translates to:
  /// **'Radio has no position'**
  String get healthRule_radioPositionTitle;

  /// No description provided for @healthRule_radioGpsTitle.
  ///
  /// In en, this message translates to:
  /// **'GPS is off'**
  String get healthRule_radioGpsTitle;

  /// No description provided for @healthRule_radioGpsFix.
  ///
  /// In en, this message translates to:
  /// **'Turn GPS on.'**
  String get healthRule_radioGpsFix;

  /// No description provided for @healthRule_radioAutoAddUsersTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-add users is off'**
  String get healthRule_radioAutoAddUsersTitle;

  /// No description provided for @healthRule_radioAutoAddUsersWhy.
  ///
  /// In en, this message translates to:
  /// **'People you hear are not saved to your radio, and it can only read direct messages from saved contacts. Someone new cannot reach you until you add them.'**
  String get healthRule_radioAutoAddUsersWhy;

  /// No description provided for @healthRule_radioAutoAddUsersFix.
  ///
  /// In en, this message translates to:
  /// **'Turn on auto-add for users.'**
  String get healthRule_radioAutoAddUsersFix;

  /// No description provided for @healthRule_radioAutoAddRepeatersTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-add repeaters is on'**
  String get healthRule_radioAutoAddRepeatersTitle;

  /// No description provided for @healthRule_radioAutoAddRepeatersWhy.
  ///
  /// In en, this message translates to:
  /// **'Every repeater you hear takes a place in the radio\'s limited contact list, leaving less room for people. The app still lists the ones it hears, so you can add one when you need it.'**
  String get healthRule_radioAutoAddRepeatersWhy;

  /// No description provided for @healthRule_radioAutoAddRepeatersFix.
  ///
  /// In en, this message translates to:
  /// **'Turn off auto-add for repeaters.'**
  String get healthRule_radioAutoAddRepeatersFix;

  /// No description provided for @healthRule_radioAutoAddRoomsTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-add room servers is on'**
  String get healthRule_radioAutoAddRoomsTitle;

  /// No description provided for @healthRule_radioAutoAddRoomsWhy.
  ///
  /// In en, this message translates to:
  /// **'Every room server you hear takes a place in the radio\'s limited contact list, leaving less room for people. The app still lists the ones it hears, so you can add the ones you use.'**
  String get healthRule_radioAutoAddRoomsWhy;

  /// No description provided for @healthRule_radioAutoAddRoomsFix.
  ///
  /// In en, this message translates to:
  /// **'Turn off auto-add for room servers.'**
  String get healthRule_radioAutoAddRoomsFix;

  /// No description provided for @healthRule_radioAutoAddSensorsTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-add sensors is on'**
  String get healthRule_radioAutoAddSensorsTitle;

  /// No description provided for @healthRule_radioAutoAddSensorsWhy.
  ///
  /// In en, this message translates to:
  /// **'Every sensor you hear takes a place in the radio\'s limited contact list, leaving less room for people. The app still lists the ones it hears, so you can add the ones you use.'**
  String get healthRule_radioAutoAddSensorsWhy;

  /// No description provided for @healthRule_radioAutoAddSensorsFix.
  ///
  /// In en, this message translates to:
  /// **'Turn off auto-add for sensors.'**
  String get healthRule_radioAutoAddSensorsFix;

  /// No description provided for @healthRule_radioAutoAddOverwriteOldestTitle.
  ///
  /// In en, this message translates to:
  /// **'Overwrite oldest contact is off'**
  String get healthRule_radioAutoAddOverwriteOldestTitle;

  /// No description provided for @healthRule_radioAutoAddOverwriteOldestWhy.
  ///
  /// In en, this message translates to:
  /// **'When the contact list is full, new contacts are not saved. This setting makes room by replacing the oldest contact that is not a favorite. A replaced contact leaves your chats once its messages are read, and they are kept. Replying adds it back.'**
  String get healthRule_radioAutoAddOverwriteOldestWhy;

  /// No description provided for @healthRule_radioAutoAddOverwriteOldestFix.
  ///
  /// In en, this message translates to:
  /// **'Turn on overwrite oldest contact.'**
  String get healthRule_radioAutoAddOverwriteOldestFix;

  /// No description provided for @healthRule_radioClientRepeatTitle.
  ///
  /// In en, this message translates to:
  /// **'This radio is repeating other people\'s traffic'**
  String get healthRule_radioClientRepeatTitle;

  /// No description provided for @healthRule_radioClientRepeatWhy.
  ///
  /// In en, this message translates to:
  /// **'Client repeat is on. A phone-connected radio that repeats adds noise to the mesh and drains its battery faster.'**
  String get healthRule_radioClientRepeatWhy;

  /// No description provided for @healthRule_radioPathHashWidthTitle.
  ///
  /// In en, this message translates to:
  /// **'Radio uses 1-byte repeater codes'**
  String get healthRule_radioPathHashWidthTitle;

  /// No description provided for @healthRule_radioPathHashWidthWhy.
  ///
  /// In en, this message translates to:
  /// **'Pathfinder cannot learn from 1-byte codes because too many repeaters share the same one, so it will not work properly. Switch to 2-byte codes. Repeaters on firmware older than 1.14 do not forward them.'**
  String get healthRule_radioPathHashWidthWhy;

  /// No description provided for @healthRule_radioPathHashWidthFix.
  ///
  /// In en, this message translates to:
  /// **'Switch this radio to 2-byte repeater codes.'**
  String get healthRule_radioPathHashWidthFix;

  /// A Health check finding. version is the oldest firmware version that passes, such as 1.17.1.
  ///
  /// In en, this message translates to:
  /// **'Radio firmware is older than {version}'**
  String healthRule_radioFirmwareTitle(String version);

  /// No description provided for @healthRule_radioFirmwareWhy.
  ///
  /// In en, this message translates to:
  /// **'Newer firmware fixes bugs and adds features this app can use. Updating needs a computer with Chrome or Edge.'**
  String get healthRule_radioFirmwareWhy;

  /// Health check button that opens the web page that updates a radio's firmware.
  ///
  /// In en, this message translates to:
  /// **'Open the firmware flasher'**
  String get healthRule_firmwareFlasher;

  /// No description provided for @healthRule_radioTraxFirmwareTitle.
  ///
  /// In en, this message translates to:
  /// **'This radio can\'t relay, so TRAX mode won\'t work'**
  String get healthRule_radioTraxFirmwareTitle;

  /// No description provided for @healthRule_radioTraxFirmwareWhy.
  ///
  /// In en, this message translates to:
  /// **'TRAX mode needs the radio to relay for the group, which takes firmware 1.13 or newer. There\'s no internet in the field to update it, so update before the trip.'**
  String get healthRule_radioTraxFirmwareWhy;

  /// No description provided for @healthRule_radioClockTitle.
  ///
  /// In en, this message translates to:
  /// **'Radio clock is far off'**
  String get healthRule_radioClockTitle;

  /// No description provided for @healthRule_radioClockWhy.
  ///
  /// In en, this message translates to:
  /// **'The radio puts its own time on its adverts and on when it last heard each contact. When the clock is far off, other radios can show the wrong time for you and may ignore your adverts.'**
  String get healthRule_radioClockWhy;

  /// No description provided for @healthRule_radioClockFix.
  ///
  /// In en, this message translates to:
  /// **'Set the radio\'s clock from this device.'**
  String get healthRule_radioClockFix;

  /// Health check detail under healthRule_radioClockTitle.
  ///
  /// In en, this message translates to:
  /// **'The radio\'s clock is ahead of this device. The firmware will not wind a clock back, so the app cannot fix this.'**
  String get healthRule_radioClockAhead;

  /// No description provided for @healthRule_radioContactsFullTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact table is nearly full'**
  String get healthRule_radioContactsFullTitle;

  /// No description provided for @healthRule_radioContactsFullWhy.
  ///
  /// In en, this message translates to:
  /// **'When the radio\'s contact list is full, it cannot add anyone new unless it overwrites the oldest contact that is not a favorite.'**
  String get healthRule_radioContactsFullWhy;

  /// No description provided for @healthRule_radioStorageFullTitle.
  ///
  /// In en, this message translates to:
  /// **'Radio storage is nearly full'**
  String get healthRule_radioStorageFullTitle;

  /// No description provided for @healthRule_radioStorageFullWhy.
  ///
  /// In en, this message translates to:
  /// **'The radio keeps contacts and settings in a small flash store. When it fills, saves can fail.'**
  String get healthRule_radioStorageFullWhy;

  /// No description provided for @healthRule_radioBatteryLowTitle.
  ///
  /// In en, this message translates to:
  /// **'Radio battery is low'**
  String get healthRule_radioBatteryLowTitle;

  /// No description provided for @healthRule_radioChannelsTitle.
  ///
  /// In en, this message translates to:
  /// **'Channel slots need attention'**
  String get healthRule_radioChannelsTitle;

  /// No description provided for @healthRule_radioChannelsWhy.
  ///
  /// In en, this message translates to:
  /// **'Two slots share a key, a keyed slot has no name, or two channels look the same on the air. The details are listed below.'**
  String get healthRule_radioChannelsWhy;

  /// No description provided for @healthRule_radioSecondAppTitle.
  ///
  /// In en, this message translates to:
  /// **'Another app seems to be using this radio'**
  String get healthRule_radioSecondAppTitle;

  /// No description provided for @healthRule_radioSecondAppWhy.
  ///
  /// In en, this message translates to:
  /// **'Messages and settings can get mixed up. Close the other app. This warning stays until you reconnect.'**
  String get healthRule_radioSecondAppWhy;

  /// No description provided for @healthRule_regionsNoPlainNearbyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nearby repeaters only repeat messages in a region'**
  String get healthRule_regionsNoPlainNearbyTitle;

  /// No description provided for @healthRule_regionsNoPlainNearbyWhy.
  ///
  /// In en, this message translates to:
  /// **'The repeaters that answered your Discover lately don\'t pass on messages without a region, like Public. Put your channels in a region they carry: Settings → Regions lists them.'**
  String get healthRule_regionsNoPlainNearbyWhy;

  /// No description provided for @healthRule_regionsChannelNotCarriedTitle.
  ///
  /// In en, this message translates to:
  /// **'A channel\'s region isn\'t carried nearby'**
  String get healthRule_regionsChannelNotCarriedTitle;

  /// No description provided for @healthRule_regionsChannelNotCarriedWhy.
  ///
  /// In en, this message translates to:
  /// **'No repeater that answered your Discover lately carries these regions, so these channels\' messages go no further than radios in range.'**
  String get healthRule_regionsChannelNotCarriedWhy;

  /// No description provided for @healthRule_appMapWifiOnlyTitle.
  ///
  /// In en, this message translates to:
  /// **'Downloads allowed on mobile data'**
  String get healthRule_appMapWifiOnlyTitle;

  /// No description provided for @healthRule_appMapWifiOnlyFix.
  ///
  /// In en, this message translates to:
  /// **'Download on Wi-Fi only.'**
  String get healthRule_appMapWifiOnlyFix;

  /// No description provided for @healthRule_appMapThemeTitle.
  ///
  /// In en, this message translates to:
  /// **'Map theme'**
  String get healthRule_appMapThemeTitle;

  /// No description provided for @healthRule_appMapThemeFix.
  ///
  /// In en, this message translates to:
  /// **'Use the light map theme.'**
  String get healthRule_appMapThemeFix;

  /// No description provided for @healthRule_appNotificationsOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off'**
  String get healthRule_appNotificationsOffTitle;

  /// No description provided for @healthRule_appNotificationsOffWhy.
  ///
  /// In en, this message translates to:
  /// **'You will not hear about new messages unless the app is open.'**
  String get healthRule_appNotificationsOffWhy;

  /// No description provided for @healthRule_appNotificationsOffFix.
  ///
  /// In en, this message translates to:
  /// **'Turn notifications on.'**
  String get healthRule_appNotificationsOffFix;

  /// No description provided for @healthRule_appNotificationsBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'This device is blocking notifications'**
  String get healthRule_appNotificationsBlockedTitle;

  /// No description provided for @healthRule_appNotificationsBlockedWhy.
  ///
  /// In en, this message translates to:
  /// **'Notifications are on in MeshTrax, but this device is not allowing all of them, so some or all will not appear.'**
  String get healthRule_appNotificationsBlockedWhy;

  /// No description provided for @healthRule_appSosDndTitle.
  ///
  /// In en, this message translates to:
  /// **'SOS alerts can\'t get through Do Not Disturb'**
  String get healthRule_appSosDndTitle;

  /// No description provided for @healthRule_appSosDndWhy.
  ///
  /// In en, this message translates to:
  /// **'If someone in your group sends an SOS at night while this phone is on Do Not Disturb, the phone keeps it silent, or does not show it at all, so it will not wake you. Let SOS alerts override Do Not Disturb.'**
  String get healthRule_appSosDndWhy;

  /// No description provided for @healthRule_appSosAlarmVolumeTitle.
  ///
  /// In en, this message translates to:
  /// **'Alarm volume is off or low'**
  String get healthRule_appSosAlarmVolumeTitle;

  /// No description provided for @healthRule_appSosAlarmVolumeWhy.
  ///
  /// In en, this message translates to:
  /// **'An SOS alert sounds at this phone\'s alarm volume, the one its alarm clock uses, not the ringer or media volume. With it off or low, an SOS at night may not wake you.'**
  String get healthRule_appSosAlarmVolumeWhy;

  /// No description provided for @healthRule_appNotifyDmTitle.
  ///
  /// In en, this message translates to:
  /// **'Direct message notifications are off'**
  String get healthRule_appNotifyDmTitle;

  /// No description provided for @healthRule_appNotifyDmWhy.
  ///
  /// In en, this message translates to:
  /// **'You will not know someone sent you a direct message unless the app is open.'**
  String get healthRule_appNotifyDmWhy;

  /// No description provided for @healthRule_appNotifyDmFix.
  ///
  /// In en, this message translates to:
  /// **'Turn on direct message notifications.'**
  String get healthRule_appNotifyDmFix;

  /// No description provided for @healthRule_appNotifyChannelTitle.
  ///
  /// In en, this message translates to:
  /// **'Channel message notifications are off'**
  String get healthRule_appNotifyChannelTitle;

  /// No description provided for @healthRule_appNotifyChannelWhy.
  ///
  /// In en, this message translates to:
  /// **'You will not know about new messages in your channels unless the app is open. If a channel is too busy, mute that channel instead.'**
  String get healthRule_appNotifyChannelWhy;

  /// No description provided for @healthRule_appNotifyChannelFix.
  ///
  /// In en, this message translates to:
  /// **'Turn on channel message notifications.'**
  String get healthRule_appNotifyChannelFix;

  /// No description provided for @healthRule_appNotifyMentionTitle.
  ///
  /// In en, this message translates to:
  /// **'Mention notifications are off'**
  String get healthRule_appNotifyMentionTitle;

  /// No description provided for @healthRule_appNotifyMentionWhy.
  ///
  /// In en, this message translates to:
  /// **'You will not know when someone mentions you or replies to you. With these on, you hear about it even in channels you have muted.'**
  String get healthRule_appNotifyMentionWhy;

  /// No description provided for @healthRule_appNotifyMentionFix.
  ///
  /// In en, this message translates to:
  /// **'Turn on mention notifications.'**
  String get healthRule_appNotifyMentionFix;

  /// No description provided for @healthRule_appNotifyAdvertTitle.
  ///
  /// In en, this message translates to:
  /// **'Advert notifications are on'**
  String get healthRule_appNotifyAdvertTitle;

  /// No description provided for @healthRule_appNotifyAdvertWhy.
  ///
  /// In en, this message translates to:
  /// **'You get a notification each time a new radio or repeater is heard, which adds up quickly on a busy mesh.'**
  String get healthRule_appNotifyAdvertWhy;

  /// No description provided for @healthRule_appNotifyAdvertFix.
  ///
  /// In en, this message translates to:
  /// **'Turn off advert notifications.'**
  String get healthRule_appNotifyAdvertFix;

  /// No description provided for @healthRule_appNotifyPublicChannelTitle.
  ///
  /// In en, this message translates to:
  /// **'The Public channel sends you notifications'**
  String get healthRule_appNotifyPublicChannelTitle;

  /// No description provided for @healthRule_appNotifyPublicChannelWhy.
  ///
  /// In en, this message translates to:
  /// **'Everyone on the mesh can post in Public, so it can notify you often. Mute it, and leave mention notifications on: you will still know when someone is talking to you or about you.'**
  String get healthRule_appNotifyPublicChannelWhy;

  /// No description provided for @healthRule_appNotifyPublicChannelFix.
  ///
  /// In en, this message translates to:
  /// **'Mute the Public channel.'**
  String get healthRule_appNotifyPublicChannelFix;

  /// No description provided for @healthRule_appMessageTracingTitle.
  ///
  /// In en, this message translates to:
  /// **'Message tracing is off'**
  String get healthRule_appMessageTracingTitle;

  /// No description provided for @healthRule_appMessageTracingFix.
  ///
  /// In en, this message translates to:
  /// **'Turn message tracing on.'**
  String get healthRule_appMessageTracingFix;

  /// No description provided for @healthRule_appDmRetriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Direct messages get too few tries'**
  String get healthRule_appDmRetriesTitle;

  /// No description provided for @healthRule_appDmRetriesWhy.
  ///
  /// In en, this message translates to:
  /// **'With fewer than 4 tries, a direct message gets one try on a route before the app floods the whole mesh. With 4 or 5, it can get a second try on a route first, if the app has one to try, so more messages can arrive without flooding. If not, the extra try floods.'**
  String get healthRule_appDmRetriesWhy;

  /// No description provided for @healthRule_appDmRetriesFix.
  ///
  /// In en, this message translates to:
  /// **'Set direct message tries to 4.'**
  String get healthRule_appDmRetriesFix;

  /// No description provided for @healthRule_appChannelRetriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Channel message retries'**
  String get healthRule_appChannelRetriesTitle;

  /// No description provided for @healthRule_appChannelRetriesFix.
  ///
  /// In en, this message translates to:
  /// **'Set channel message retries to 1.'**
  String get healthRule_appChannelRetriesFix;

  /// No description provided for @healthRule_appChannelRetriesObserversTitle.
  ///
  /// In en, this message translates to:
  /// **'Give unheard channel messages more tries'**
  String get healthRule_appChannelRetriesObserversTitle;

  /// No description provided for @healthRule_appChannelRetriesObserversWhy.
  ///
  /// In en, this message translates to:
  /// **'When your radio hears no repeater pass a channel message on, MeshTrax sends it again at most once. With Check sends with observers on, it asks the observer server first and never resends a message an observer heard, so extra tries only go to messages that really didn\'t get out. Fix sets channel retries to 2.'**
  String get healthRule_appChannelRetriesObserversWhy;

  /// No description provided for @healthRule_appChannelRetriesObserversFix.
  ///
  /// In en, this message translates to:
  /// **'Set channel message retries to 2.'**
  String get healthRule_appChannelRetriesObserversFix;

  /// No description provided for @healthRule_appAutoFavoriteTitle.
  ///
  /// In en, this message translates to:
  /// **'New chats are not set as favorites'**
  String get healthRule_appAutoFavoriteTitle;

  /// No description provided for @healthRule_appAutoFavoriteWhy.
  ///
  /// In en, this message translates to:
  /// **'When the contact list is full, the radio can overwrite a contact that is not a favorite. Marking people as favorites when you start a chat keeps them on the radio.'**
  String get healthRule_appAutoFavoriteWhy;

  /// No description provided for @healthRule_appAutoFavoriteFix.
  ///
  /// In en, this message translates to:
  /// **'Set new chats as favorites automatically.'**
  String get healthRule_appAutoFavoriteFix;

  /// No description provided for @healthRule_appJumpToOldestUnreadTitle.
  ///
  /// In en, this message translates to:
  /// **'Chats open at the latest message'**
  String get healthRule_appJumpToOldestUnreadTitle;

  /// No description provided for @healthRule_appJumpToOldestUnreadWhy.
  ///
  /// In en, this message translates to:
  /// **'A chat with unread messages opens at the newest one, so you can miss the ones before it. Jump to oldest unread starts you at the first one you have not read.'**
  String get healthRule_appJumpToOldestUnreadWhy;

  /// No description provided for @healthRule_appJumpToOldestUnreadFix.
  ///
  /// In en, this message translates to:
  /// **'Turn on jump to oldest unread.'**
  String get healthRule_appJumpToOldestUnreadFix;

  /// No description provided for @healthRule_appSenderNameColorsTitle.
  ///
  /// In en, this message translates to:
  /// **'Channel senders all share one name color'**
  String get healthRule_appSenderNameColorsTitle;

  /// No description provided for @healthRule_appSenderNameColorsWhy.
  ///
  /// In en, this message translates to:
  /// **'Giving each sender their own color makes it easier to see who said what in a busy channel.'**
  String get healthRule_appSenderNameColorsWhy;

  /// No description provided for @healthRule_appSenderNameColorsFix.
  ///
  /// In en, this message translates to:
  /// **'Turn on colorful sender names.'**
  String get healthRule_appSenderNameColorsFix;

  /// No description provided for @healthRule_appTextFormattingTitle.
  ///
  /// In en, this message translates to:
  /// **'Text formatting is off'**
  String get healthRule_appTextFormattingTitle;

  /// No description provided for @healthRule_appTextFormattingWhy.
  ///
  /// In en, this message translates to:
  /// **'Messages show the raw characters, such as **bold**, instead of the formatting they stand for.'**
  String get healthRule_appTextFormattingWhy;

  /// No description provided for @healthRule_appTextFormattingFix.
  ///
  /// In en, this message translates to:
  /// **'Turn text formatting on.'**
  String get healthRule_appTextFormattingFix;

  /// No description provided for @healthRule_appAutoConnectTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-connect to the last radio is off'**
  String get healthRule_appAutoConnectTitle;

  /// No description provided for @healthRule_appAutoConnectFix.
  ///
  /// In en, this message translates to:
  /// **'Turn on auto-connect to the last radio.'**
  String get healthRule_appAutoConnectFix;

  /// No description provided for @healthRule_appIncrementalSyncTitle.
  ///
  /// In en, this message translates to:
  /// **'Contacts download in full on every connect'**
  String get healthRule_appIncrementalSyncTitle;

  /// No description provided for @healthRule_appIncrementalSyncWhy.
  ///
  /// In en, this message translates to:
  /// **'Each time the app connects it downloads your whole contact list, which can take 25 seconds with a few hundred contacts. Incremental sync asks only for what changed, so reconnecting is much faster.'**
  String get healthRule_appIncrementalSyncWhy;

  /// No description provided for @healthRule_appIncrementalSyncFix.
  ///
  /// In en, this message translates to:
  /// **'Turn on incremental contact sync.'**
  String get healthRule_appIncrementalSyncFix;

  /// No description provided for @healthRule_appPathfinderTitle.
  ///
  /// In en, this message translates to:
  /// **'Pathfinder is off'**
  String get healthRule_appPathfinderTitle;

  /// No description provided for @healthRule_appPathfinderWhy.
  ///
  /// In en, this message translates to:
  /// **'Your radio remembers one route to each contact and floods the whole mesh when that route fails. Pathfinder learns routes from everything the radio hears, tries its best ones first, and floods only as a last resort. It needs some hours of listening before it helps, and until it has learned a route, messages to that contact flood.'**
  String get healthRule_appPathfinderWhy;

  /// No description provided for @healthRule_appPathfinderFix.
  ///
  /// In en, this message translates to:
  /// **'Turn Pathfinder on.'**
  String get healthRule_appPathfinderFix;

  /// No description provided for @healthRule_appDebugLogTitle.
  ///
  /// In en, this message translates to:
  /// **'App debug log is on'**
  String get healthRule_appDebugLogTitle;

  /// No description provided for @healthRule_appDebugLogWhy.
  ///
  /// In en, this message translates to:
  /// **'The debug log keeps up to 20,000 lines, in memory and in a file. Turn it off unless you are chasing a problem.'**
  String get healthRule_appDebugLogWhy;

  /// No description provided for @healthRule_appDebugLogFix.
  ///
  /// In en, this message translates to:
  /// **'Turn the debug log off.'**
  String get healthRule_appDebugLogFix;

  /// No description provided for @healthRule_appBatterySleepTitle.
  ///
  /// In en, this message translates to:
  /// **'Your phone may put MeshTrax to sleep'**
  String get healthRule_appBatterySleepTitle;

  /// No description provided for @healthRule_appBatterySleepWhy.
  ///
  /// In en, this message translates to:
  /// **'This phone can stop apps in the background to save battery, which cuts off your radio. Messages can stop arriving when the screen is off.'**
  String get healthRule_appBatterySleepWhy;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'bg',
    'de',
    'en',
    'es',
    'fr',
    'hu',
    'it',
    'ja',
    'ko',
    'nl',
    'pl',
    'pt',
    'ru',
    'sk',
    'sl',
    'sv',
    'uk',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bg':
      return AppLocalizationsBg();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'hu':
      return AppLocalizationsHu();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'nl':
      return AppLocalizationsNl();
    case 'pl':
      return AppLocalizationsPl();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'sk':
      return AppLocalizationsSk();
    case 'sl':
      return AppLocalizationsSl();
    case 'sv':
      return AppLocalizationsSv();
    case 'uk':
      return AppLocalizationsUk();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
