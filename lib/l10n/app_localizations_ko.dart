// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get tray_photo => '사진';

  @override
  String get photo_settingsTitle => '사진';

  @override
  String photo_enableHint(String size) {
    return '무전기로 사진을 보내고 볼 수 있습니다. 이 휴대폰에 $size 크기의 사진용 모델이 필요합니다.';
  }

  @override
  String photo_sendTitle(String channel) {
    return '$channel에 보낼 사진';
  }

  @override
  String get photo_squareIntro => '사진을 고른 다음 보낼 정사각형 영역을 선택하세요.';

  @override
  String get photo_takePhoto => '사진 찍기';

  @override
  String get photo_choosePhoto => '사진 선택';

  @override
  String get photo_chooseAnother => '다른 사진 선택';

  @override
  String get photo_cropHint => '중요한 부분이 정사각형을 채울 때까지 이동하고 확대/축소하세요.';

  @override
  String get photo_preview => '미리 보기';

  @override
  String get photo_changeCrop => '자르기 변경';

  @override
  String get photo_checkingAndCoding => '사진을 검사하고 인코딩하는 중…';

  @override
  String get photo_modelMissing =>
      '이 기기에는 사진용 모델이 없습니다. 다운로드하려면 \'앱 설정\'의 \'메시징\'에서 \'사진\'을 켜세요.';

  @override
  String get photo_previewNoMemory =>
      '여기서는 메모리가 부족해 다른 사람들이 볼 사진을 보여 줄 수 없습니다. 그래도 보낼 수는 있습니다.';

  @override
  String get photo_rebuildingPreview => '다른 사람들이 볼 사진을 재구성하는 중… 약 20초';

  @override
  String photo_prepareFailed(String error) {
    return '사진을 준비하지 못했습니다: $error';
  }

  @override
  String get photo_flaggedNotSent => '이 사진은 보낼 수 없습니다. 안전 검사에 걸렸습니다.';

  @override
  String get photo_tagTitle => '태그 (선택 사항)';

  @override
  String get photo_blurFaces => '얼굴 흐리게';

  @override
  String photo_facesBlurred(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '얼굴 $count개를 흐리게 처리함',
    );
    return '$_temp0';
  }

  @override
  String photo_facesDarkened(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '얼굴 $count개를 회색으로 가림: 흐리게 처리한 사진이 안전 검사를 통과하지 못했습니다',
    );
    return '$_temp0';
  }

  @override
  String get photo_includePosition => '위치 포함';

  @override
  String get photo_noPosition => '무전기에 위치가 없습니다';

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
    return '$position (오차 약 $distance)';
  }

  @override
  String get photo_zeroHop => '제로 홉';

  @override
  String get photo_subjectOnly => '피사체만';

  @override
  String get photo_autoCrop => '자동 자르기';

  @override
  String get photo_tapWhatMatters => '중요한 것을 탭하세요. 다른 것을 더 탭하면 추가됩니다.';

  @override
  String get photo_outlining => '윤곽을 찾는 중…';

  @override
  String get photo_clearTaps => '지우기';

  @override
  String get photo_nothingThere => '그곳에는 윤곽을 잡을 것이 없습니다. 대상의 가운데를 탭하세요.';

  @override
  String get photo_zeroHopNearbyOnly => '이 채널은 \'근처만\'입니다';

  @override
  String get photo_repairPacket => '복구용 패킷';

  @override
  String photo_sendFigures(int packets, String sendTime) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '패킷 $packets개',
    );
    return '$_temp0 · 전송에 약 $sendTime';
  }

  @override
  String photo_seconds(String seconds) {
    return '$seconds초';
  }

  @override
  String photo_blockedWaitRepeaters(int packets, int gap, int minutes) {
    return 'MeshCore 주파수에서는 무전기 한 대가 리피터를 거쳐 $gap분마다 사진 한 장을 보냅니다. 리피터를 거치는 다음 사진은 $minutes분 후에 보낼 수 있고, 제로 홉으로는 지금 바로 한 장 보낼 수 있습니다.';
  }

  @override
  String get photo_send => '보내기';

  @override
  String get photo_sending => '보내는 중…';

  @override
  String photo_sendingPacket(int sent, int total) {
    return '패킷 $sent/$total';
  }

  @override
  String photo_sendingRepairPacket(int sent, int total) {
    return '패킷 $sent/$total (복구용)';
  }

  @override
  String photo_sendingPacketAgain(int sent, int total) {
    return '패킷 $sent/$total (다시 보냄)';
  }

  @override
  String photo_askingObservers(int sent, int total) {
    return '패킷 $sent/$total: 옵저버에게 묻는 중';
  }

  @override
  String photo_waitingForHearer(int sent, int total) {
    return '패킷 $sent/$total: 이 무전기를 수신하는 리피터를 기다리는 중';
  }

  @override
  String photo_waitTitle(int minutes) {
    return '리피터를 거치는 다음 사진은 $minutes분 후';
  }

  @override
  String photo_waitBody(int packets, int gap) {
    return 'MeshCore 주파수에서는 사진도 모두와 전파를 나눠 씁니다: 리피터를 거쳐 패킷 $packets개짜리 사진을 보낸 뒤에는 다음 사진까지 $gap분을 기다립니다. 제로 홉 사진은 근처 무전기에만 닿지만 지금 바로 보낼 수 있습니다.';
  }

  @override
  String get photo_zeroHopWaiting => '리피터를 거치는 사진은 지난 사진 뒤에 기다려야 합니다';

  @override
  String photo_getPhotosHint(String size) {
    return '보려면 이 휴대폰에 사진용 모델이 필요합니다: $size.';
  }

  @override
  String get photo_photosOffHint => '이 휴대폰에서는 사진이 꺼져 있습니다.';

  @override
  String get photo_getPhotos => '사진 켜기';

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
  String get photo_getPhotosTitle => '사진을 켤까요?';

  @override
  String photo_getPhotosBody(String size) {
    return '받은 사진을 표시할 수 있도록 MeshTrax가 사진용 모델($size)을 다운로드합니다. 끝날 때까지 MeshTrax를 열어 두세요. 진행 상황은 \'앱 설정\'의 \'메시징\', \'사진\'에서도 볼 수 있습니다.';
  }

  @override
  String get photo_getPhotosWifi => 'Wi‑Fi 연결을 기다립니다.';

  @override
  String photo_receivingFacts(String id, int got, int total) {
    return '$id · 패킷 $total개 중 $got개';
  }

  @override
  String photo_receivingLost(int lost) {
    return '$lost개 손실';
  }

  @override
  String get photo_askForRest => '나머지 요청';

  @override
  String photo_askIn(String time) {
    return '$time 후 요청';
  }

  @override
  String photo_askedFor(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '패킷 $count개를 요청함',
      one: '패킷 1개를 요청함',
    );
    return '$_temp0';
  }

  @override
  String get photo_asking => '요청 중…';

  @override
  String get photo_othersAsked => '다른 사람이 요청함, 기다리는 중';

  @override
  String get photo_askFailed => '나머지를 요청하지 못했습니다';

  @override
  String get photo_waitingToSend => '전송 대기 중';

  @override
  String photo_passedOnSome(int heard, int total) {
    return '전송됨 · 리피터가 패킷 $total개 중 $heard개를 전달함';
  }

  @override
  String get photo_stopSending => '전송 중단';

  @override
  String get photo_sendStopped => '중단됨';

  @override
  String photo_notSent(String error) {
    return '보내지 못했습니다: $error';
  }

  @override
  String get photo_errorNotConnected => '무전기에 연결되어 있지 않음';

  @override
  String get photo_errorNoAnswer => '무전기가 응답하지 않음';

  @override
  String get photo_errorUnheard => '이 무전기를 수신한 리피터가 없음';

  @override
  String photo_errorRefused(int code) {
    return '무전기가 패킷을 거부함 (오류 $code)';
  }

  @override
  String get photo_confirmTitle => '사진 보내기';

  @override
  String photo_openChannelTitle(String channel) {
    return '$channel의 사진';
  }

  @override
  String get photo_openChannelNotEveryone =>
      '여기 있는 대부분의 사람은 볼 수 없습니다: 사진을 표시하는 앱은 MeshTrax뿐입니다.';

  @override
  String photo_openChannelAirtime(String airtime, int messages) {
    return '이 사진은 전파를 $airtime 동안 사용합니다. 텍스트 메시지 $messages개와 같은 양입니다.';
  }

  @override
  String get photo_openChannelRepeaters =>
      '이를 전달하는 리피터마다 주변 모두가 함께 쓰는 주파수에서 사진 전체를 다시 보냅니다.';

  @override
  String get photo_openChannelBetter =>
      '더 나은 방법: 상대가 가까이 있으면 제로 홉, 또는 사진을 원하는 사람들과의 개인 채널. 여백을 줄여 자르세요: 단순한 사진일수록 패킷이 적습니다.';

  @override
  String get photo_dontShowAgain => '다시 보지 않기';

  @override
  String photo_confirmAirtime(int packets, String airtime, int messages) {
    return '패킷 $packets개, 전파 사용 $airtime: 텍스트 메시지 $messages개 분량입니다.';
  }

  @override
  String photo_confirmOpenChannel(String channel) {
    return '$channel에서 MeshTrax를 쓰는 사람은 누구나 볼 수 있습니다. 다른 앱은 사진을 표시하지 않습니다.';
  }

  @override
  String get photo_confirmFlood => '이를 들은 리피터마다 다시 보냅니다.';

  @override
  String get photo_confirmZeroHop => '제로 홉: 직접 닿는 범위의 무전기만 받습니다.';

  @override
  String get photo_label => 'AI 재구성';

  @override
  String get photo_tapToView => '탭하여 보기';

  @override
  String get photo_enhance => '4배 화질 향상';

  @override
  String get photo_enhancing => '화질 향상 중…';

  @override
  String get photo_save => '저장';

  @override
  String get photo_saved => '내 사진에 저장했습니다';

  @override
  String get photo_saveFailed => '사진을 저장하지 못했습니다.';

  @override
  String get photo_details => '이 사진 정보';

  @override
  String photo_caption(int bytes) {
    return 'AI 모델이 $bytes바이트에서 재구성한 사진입니다. 세부는 전송된 것이 아니라 생성된 것이어서 표지판과 글자는 전달되지 않습니다. 그곳에 실제로 있던 것의 기록이 아닙니다.';
  }

  @override
  String get photo_enlargedNote => '이 휴대폰에서 4배 화질 향상됨: 세부는 만들어진 것일 수 있습니다.';

  @override
  String get photo_enlargeNoMemory =>
      '지금은 확대할 여유 메모리가 부족합니다. 다른 앱을 닫은 다음 다시 시도하세요.';

  @override
  String get photo_enlargeFlagged => '확대한 이미지가 안전 검사를 통과하지 못해 표시하지 않습니다.';

  @override
  String get photo_enlargeFailed => '사진을 확대하지 못했습니다.';

  @override
  String get photo_enlargeAutomatically => '사진 자동 확대';

  @override
  String get photo_enlargeAutomaticallyHint =>
      '꺼짐: 전체 화면 사진을 탭하면 4배 확대합니다. 켜짐: 열 때 바로 확대합니다.';

  @override
  String get photo_liftWaits => '긴급: 사진 사이 대기 없음';

  @override
  String get photo_liftWaitsHint =>
      '1시간 동안 리피터를 거치는 사진을 지난 사진 뒤에 기다리지 않고 보냅니다. 그 뒤에는 다시 기다려야 합니다.';

  @override
  String photo_liftWaitsLeft(int minutes) {
    return '켜짐: $minutes분 남음, 그 뒤에는 다시 기다려야 합니다';
  }

  @override
  String get photo_liftWaitsTitle => '사진 대기를 해제할까요?';

  @override
  String get photo_liftWaitsBody =>
      'MeshCore 주파수에서는 사진도 모두와 전파를 나눠 쓰며, 사진 사이의 대기 시간 덕분에 메시지를 위한 전파가 비어 있습니다. 긴급할 때만 해제하세요: 앞으로 1시간 동안 리피터를 거치는 사진을 기다리지 않고 보냅니다. 그 뒤에는 다시 기다려야 합니다.';

  @override
  String get photo_liftWaitsOn => '켜기';

  @override
  String get photo_rebuilding => '재구성 중… 약 20초';

  @override
  String get photo_hiddenFlagged => '이미지 숨김: 부적절한 것으로 판정됨';

  @override
  String get photo_hiddenReported => '사진 숨김: 내가 신고함';

  @override
  String get photo_noMemory =>
      '지금은 이 사진을 재구성할 메모리가 부족합니다. 다른 앱을 닫거나 MeshTrax를 다시 시작한 다음 다시 시도하세요.';

  @override
  String get photo_rebuildFailed => '이 사진을 재구성하지 못했습니다.';

  @override
  String get photo_report => '신고';

  @override
  String photo_block(String name) {
    return '$name 차단';
  }

  @override
  String photo_blockedSender(String name) {
    return '$name 차단됨';
  }

  @override
  String get photo_reportTitle => '이 사진 신고';

  @override
  String get photo_reportBody =>
      '사진은 이 휴대폰에서 즉시 영구적으로 숨겨지고, 신고는 지금 또는 인터넷에 연결될 때 앱에서 MeshTrax 개발자에게 전송됩니다. 휴대폰의 다른 정보는 전송되지 않습니다.';

  @override
  String get photo_reportInclude => '사진 포함';

  @override
  String get photo_reportIncludeHint =>
      '사진을 재구성할 수 있는 수백 바이트의 코드입니다. 이미지 자체는 아닙니다.';

  @override
  String get photo_reportReason => '무엇이 문제인가요? (선택 사항)';

  @override
  String get photo_reportedSent => '사진을 숨기고 신고를 보냈습니다. 감사합니다.';

  @override
  String get photo_reportedQueued => '사진을 숨겼습니다. 신고는 인터넷에 연결되면 전송됩니다.';

  @override
  String photo_reportPending(String name) {
    return '사진 신고: $name';
  }

  @override
  String get photo_reportPendingHint => '인터넷 연결을 기다리는 중';

  @override
  String get photo_reportStillWaiting => '아직 인터넷에 연결되지 않았습니다. 나중에 전송됩니다.';

  @override
  String get photo_autoRebuild => '받은 사진 자동 재구성';

  @override
  String get photo_autoRebuildHint =>
      '꺼짐: 사진을 탭하면 재구성합니다. 켜짐: MeshTrax가 열려 있고 휴대폰 메모리가 충분하면 사진이 도착할 때마다 재구성합니다.';

  @override
  String get photo_modelTitle => '사진용 모델';

  @override
  String photo_modelProgress(String done, String total) {
    return '$done / $total';
  }

  @override
  String get photo_modelChecking => '다운로드 확인 중…';

  @override
  String get photo_modelRetrying => '다시 시도하는 중…';

  @override
  String get photo_modelPaused => '일시 중지됨';

  @override
  String get photo_modelWaitingWifi => '대기 중: 다운로드는 Wi‑Fi에 연결될 때까지 기다립니다';

  @override
  String get photo_modelWaiting => '대기 중…';

  @override
  String photo_modelInstalled(String size) {
    return '이 기기에 있음 ($size)';
  }

  @override
  String photo_modelFailed(String error) {
    return '다운로드 실패: $error';
  }

  @override
  String get photo_modelNoReason => '이유가 제공되지 않음';

  @override
  String photo_modelNeeded(String size) {
    return '사진 전송 및 재구성에 필요: $size';
  }

  @override
  String get photo_keepOpen =>
      '다운로드가 끝날 때까지 MeshTrax를 열어 두세요. 진행 상황은 \'오프라인 지도\'에도 표시됩니다.';

  @override
  String photo_licencesLink(String poweredBy) {
    return '$poweredBy · 라이선스';
  }

  @override
  String get photo_cancelDownload => '다운로드 취소';

  @override
  String get photo_downloadModel => '사진용 모델 다운로드';

  @override
  String get photo_tryAgain => '다시 시도';

  @override
  String get photo_deleteModel => '사진용 모델 삭제';

  @override
  String get photo_downloadLicences => '라이선스 문서 다운로드';

  @override
  String get photo_deleteModelTitle => '사진용 모델을 삭제할까요?';

  @override
  String photo_deleteModelBody(String size) {
    return '다시 다운로드($size)할 때까지 사진을 보내거나 재구성할 수 없습니다.';
  }

  @override
  String get photo_keep => '유지';

  @override
  String photo_downloadName(int index, int count) {
    return '사진용 모델 ($index/$count)';
  }

  @override
  String photo_downloadLicenceName(int index, int count) {
    return '사진용 모델 라이선스 ($index/$count)';
  }

  @override
  String get photo_licencesTitle => '사진용 모델 라이선스';

  @override
  String get photo_licencesIntro =>
      '사진을 재구성하는 모델은 Stability AI의 SD-Turbo를 기반으로 AEIC 이미지 코덱과 AdcSR의 디코더를 사용합니다. 안전 검사에는 SwiftFormer 기반의 이미지 분류기를 사용합니다. 아래는 이들과 함께 제공되는 고지와 라이선스입니다.';

  @override
  String get photo_licencesMissing => '라이선스 문서는 사진용 모델과 함께 다운로드됩니다.';

  @override
  String photo_message(String id) {
    return '📷 사진 $id';
  }

  @override
  String photo_messageWithTag(String id, String tag) {
    return '📷 사진 $id · $tag';
  }

  @override
  String photo_incomplete(String id, int got, int total) {
    return '📷 사진 $id 불완전: 패킷 $total개 중 $got개';
  }

  @override
  String get photo_incompleteTitle => '불완전한 사진';

  @override
  String photo_unreadable(String id) {
    return '📷 사진 $id을(를) 읽지 못했습니다';
  }

  @override
  String photo_needsNewer(String id) {
    return '📷 사진 $id: 최신 MeshTrax가 필요합니다';
  }

  @override
  String photo_unknownSender(String id) {
    return '노드 $id';
  }

  @override
  String get photo_chatPhoto => '📷 사진';

  @override
  String get photo_cameraDenied =>
      'MeshTrax가 카메라를 사용할 수 없습니다. 휴대폰 설정에서 허용할 수 있습니다.';

  @override
  String photo_pickFailed(String error) {
    return '사진을 가져오지 못했습니다: $error';
  }

  @override
  String get appTitle => 'MeshTrax';

  @override
  String get nav_chats => '채팅';

  @override
  String get chats_title => '채팅';

  @override
  String get newChat_title => '연락처 선택';

  @override
  String newChat_contactCount(int count) {
    return '연락처 $count개';
  }

  @override
  String get newChat_myContacts => '내 연락처';

  @override
  String get newChat_discovered => '발견됨';

  @override
  String get repeaters_title => '리피터 관리';

  @override
  String repeaters_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '리피터 $count개',
      one: '리피터 1개',
    );
    return '$_temp0';
  }

  @override
  String repeaters_countOf(int shown, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '리피터 $count개',
      one: '리피터 1개',
    );
    return '$_temp0 중 $shown개';
  }

  @override
  String get repeaters_deleteTitle => '리피터 삭제';

  @override
  String get repeaters_olderThan => '이보다 오래됨';

  @override
  String get repeaters_anyAge => '제한 없음';

  @override
  String repeaters_age(int hours, int days) {
    return '$hours시간 ($days일)';
  }

  @override
  String get repeaters_favoritesKept => '즐겨찾기는 유지됩니다.';

  @override
  String repeaters_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '리피터 $count개를 삭제했습니다',
      one: '리피터 1개를 삭제했습니다',
    );
    return '$_temp0';
  }

  @override
  String get nav_contacts => '연락처';

  @override
  String get nav_channels => '채널';

  @override
  String get nav_map => '지도';

  @override
  String get common_cancel => '취소';

  @override
  String get common_syncing_device_info => '장치 정보 읽는 중...';

  @override
  String get common_syncing_contacts => '연락처 읽는 중...';

  @override
  String get common_syncing_channels => '채널 읽는 중...';

  @override
  String get common_syncing_messages => '메시지 읽는 중...';

  @override
  String get common_ok => '알겠습니다';

  @override
  String get common_experimental => '실험적';

  @override
  String get common_connect => '연결';

  @override
  String get common_unknownDevice => '알 수 없는 장치';

  @override
  String get common_save => '저장';

  @override
  String get common_delete => '삭제';

  @override
  String get common_deleteAll => '모두 삭제';

  @override
  String get common_close => '닫기';

  @override
  String get common_edit => '수정';

  @override
  String get common_add => '추가';

  @override
  String get common_settings => '설정';

  @override
  String get common_disconnect => '연결 해제';

  @override
  String get common_connected => '연결된';

  @override
  String get common_disconnected => '단절';

  @override
  String get common_connectionLost => '연결이 끊어졌습니다. 다시 연결하는 중...';

  @override
  String get common_reconnecting => '다시 연결하는 중...';

  @override
  String get common_create => '만들다';

  @override
  String get common_continue => '계속';

  @override
  String get common_share => '공유';

  @override
  String get common_copy => '복사';

  @override
  String get common_retry => '다시 시도';

  @override
  String get common_hide => '숨기다';

  @override
  String get common_remove => '제거';

  @override
  String get common_enable => '활성화';

  @override
  String get common_disable => '비활성화';

  @override
  String get common_reboot => '재부팅';

  @override
  String get common_loading => '로딩 중...';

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
  String get scanner_title => 'MeshCore 공개';

  @override
  String get connectionChoiceUsbLabel => 'USB';

  @override
  String get connectionChoiceBluetoothLabel => '블루투스';

  @override
  String get connectionChoiceTcpLabel => 'TCP';

  @override
  String get tcpScreenTitle => 'TCP를 통해 연결';

  @override
  String get tcpHostLabel => 'IP 주소';

  @override
  String get tcpHostHint => '192.168.40.10';

  @override
  String get tcpPortLabel => '항';

  @override
  String get tcpPortHint => '5000';

  @override
  String get tcpStatus_notConnected => '목적지 주소 입력 후 연결';

  @override
  String tcpStatus_connectingTo(String endpoint) {
    return '$endpoint에 연결 중...';
  }

  @override
  String get tcpErrorHostRequired => 'IP 주소가 필요합니다.';

  @override
  String get tcpErrorPortInvalid => '포트 번호는 1에서 65535 사이여야 합니다.';

  @override
  String get tcpErrorUnsupported => '이 플랫폼에서는 TCP 트랜스포트를 지원하지 않습니다.';

  @override
  String get tcpErrorTimedOut => 'TCP 연결이 시간 초과되었습니다.';

  @override
  String tcpConnectionFailed(String error) {
    return 'TCP 연결 실패: $error';
  }

  @override
  String get usbScreenTitle => 'USB를 통해 연결';

  @override
  String get usbScreenSubtitle => '감지된 시리얼 장치를 선택하고 MeshCore 노드에 직접 연결하십시오.';

  @override
  String get usbScreenStatus => 'USB 장치를 선택합니다.';

  @override
  String get usbScreenNote => 'USB 직렬 통신은 지원되는 안드로이드 장치 및 데스크톱 플랫폼에서 활성화됩니다.';

  @override
  String get usbScreenEmptyState =>
      'USB 장치가 탐지되지 않았습니다. USB 장치를 연결하고 다시 시도해 보세요.';

  @override
  String get usbErrorPermissionDenied => 'USB 접근 권한이 거부되었습니다.';

  @override
  String get usbErrorDeviceMissing => '선택한 USB 장치는 더 이상 사용 불가능합니다.';

  @override
  String get usbErrorInvalidPort => '유효한 USB 장치를 선택하세요.';

  @override
  String get usbErrorBusy => '또 다른 USB 연결 요청이 이미 진행 중입니다.';

  @override
  String get usbErrorNotConnected => 'USB 장치가 연결되지 않았습니다.';

  @override
  String get usbErrorOpenFailed => '선택한 USB 장치를 열 수 없습니다.';

  @override
  String get usbErrorConnectFailed => '선택한 USB 장치에 연결에 실패했습니다.';

  @override
  String get usbErrorUnsupported => '이 플랫폼에서는 USB 직렬 통신을 지원하지 않습니다.';

  @override
  String get usbErrorNativeLibraryMissing =>
      '이 빌드에는 USB 시리얼 라이브러리가 없어 USB 장치를 열 수 없습니다. MeshTrax를 다시 설치하거나 이 빌드에 문제가 있다고 신고해 주세요.';

  @override
  String get usbErrorBrowserUnsupported =>
      '이 브라우저는 Web Serial을 지원하지 않습니다. HTTPS(또는 localhost)에서 Chrome이나 Edge를 사용하세요.';

  @override
  String get usbErrorAlreadyActive => 'USB 연결이 이미 활성화되어 있습니다.';

  @override
  String get usbErrorNoDeviceSelected => 'USB 장치가 선택되지 않았습니다.';

  @override
  String get usbErrorPortClosed => 'USB 연결이 활성화되지 않았습니다.';

  @override
  String get usbErrorConnectTimedOut =>
      '연결이 시간 초과되었습니다. 장치가 USB Companion 펌웨어를 가지고 있는지 확인해 주세요.';

  @override
  String get usbFallbackDeviceName => 'USB 시리얼 장치';

  @override
  String get usbStatus_notConnected => 'USB 장치를 선택합니다.';

  @override
  String get usbStatus_connecting => 'USB 장치에 연결 중...';

  @override
  String get usbStatus_searching => 'USB 장치 검색 중...';

  @override
  String usbConnectionFailed(String error) {
    return 'USB 연결 실패: $error';
  }

  @override
  String get scanner_scanning => '장치 검색 중...';

  @override
  String get scanner_connecting => '연결 중...';

  @override
  String get scanner_disconnecting => '연결 해제 중...';

  @override
  String get scanner_notConnected => '연결되지 않음';

  @override
  String scanner_connectedTo(String deviceName) {
    return '$deviceName에 연결됨';
  }

  @override
  String get scanner_showAllDevices => '모든 블루투스 장치 표시';

  @override
  String get scanner_showMeshCoreOnly => 'MeshCore 무전기만 표시';

  @override
  String get scanner_radioNotResponding =>
      '무전기가 응답하지 않습니다. 페어링이 필요할 수 있습니다. 블루투스 설정을 열어 무전기를 추가하고 PIN을 입력한 다음 다시 시도하세요.';

  @override
  String get scanner_pairingFailed =>
      '블루투스 페어링이 취소되었거나 실패했습니다. 다른 기기(휴대폰 등)가 무전기에 연결되어 있지 않은지 확인한 뒤 다시 시도하고 PIN을 입력하세요.';

  @override
  String scanner_connectionFailed(String error) {
    return '연결 실패: $error';
  }

  @override
  String get scanner_stop => '멈춰';

  @override
  String get scanner_scan => '스캔';

  @override
  String get scanner_scanFromImage => '이미지에서 스캔';

  @override
  String get scanner_noQrFoundInImage => '이미지에서 유효한 QR 코드를 찾지 못했습니다';

  @override
  String get scanner_bluetoothOff => '블루투스는 꺼져 있습니다.';

  @override
  String get scanner_bluetoothOffMessage => '블루투스를 켜서 장치를 검색해주세요.';

  @override
  String get scanner_chromeRequired => '크롬 브라우저 필요';

  @override
  String get scanner_chromeRequiredMessage =>
      '이 웹 애플리케이션은 블루투드 지원을 위해 Google Chrome 또는 Chromium 기반 브라우저가 필요합니다.';

  @override
  String get scanner_enableBluetooth => '블루투스 활성화';

  @override
  String get device_quickSwitch => '빠른 전환';

  @override
  String get device_meshcore => '메쉬코어';

  @override
  String get healthCheck_title => '상태 점검';

  @override
  String get healthCheck_subtitle => '앱과 무전기 설정을 확인합니다';

  @override
  String get healthCheck_running => '설정을 확인하는 중…';

  @override
  String get healthCheck_waitingForSync =>
      '무전기가 아직 동기화 중입니다. 동기화가 끝나면 점검을 시작합니다.';

  @override
  String get healthCheck_noRadio => '연결된 무전기가 없어 무전기 설정은 확인하지 않았습니다.';

  @override
  String get healthCheck_partial =>
      '일부 무전기 설정을 읽지 못해 이 결과가 최신이 아닐 수 있습니다. 잠시 후 다시 확인하세요.';

  @override
  String get healthCheck_allClear => '모두 양호합니다.';

  @override
  String get healthCheck_problems => '문제';

  @override
  String get healthCheck_suggestions => '제안';

  @override
  String get healthCheck_tips => '팁';

  @override
  String healthCheck_passed(int count) {
    return '통과한 점검: $count';
  }

  @override
  String get healthCheck_runAgain => '다시 점검';

  @override
  String get healthCheck_fix => '수정';

  @override
  String get healthCheck_fixFailed =>
      '변경 사항이 적용되지 않았습니다. 무전기 연결을 확인하고 다시 시도하세요.';

  @override
  String get healthCheck_openFailed => '해당 설정 화면을 열지 못했습니다. 기기 설정에서 변경하세요.';

  @override
  String get healthCheck_hide => '다시 표시 안 함';

  @override
  String healthCheck_showHidden(int count) {
    return '숨긴 항목 표시: $count';
  }

  @override
  String healthCheck_fixAll(int count) {
    return '모두 수정 ($count)';
  }

  @override
  String get healthCheck_fixAllConfirm => '이 변경 사항을 적용할까요?';

  @override
  String get healthCheck_promptTitle => '상태 점검을 실행할까요?';

  @override
  String get healthCheck_promptBody =>
      '앱과 무전기 설정에서 개선할 수 있는 점을 확인하세요. 알림을 줄이는 방법도 포함됩니다.';

  @override
  String get healthCheck_promptBodyDesktop => '앱과 무전기 설정에서 개선할 수 있는 점을 확인하세요.';

  @override
  String get healthCheck_promptRun => '점검 실행';

  @override
  String get healthCheck_promptLater => '나중에';

  @override
  String get settings_title => '설정';

  @override
  String get trax_title => 'TRAX';

  @override
  String get trax_isOn => 'TRAX 모드 켜짐';

  @override
  String get trax_isOff => 'TRAX 모드 꺼짐';

  @override
  String get trax_intro => '무전기를 그룹의 주파수로 옮깁니다. 나갈 때까지 일반 메시에서는 내 소리를 듣지 못합니다.';

  @override
  String get trax_now => '현재';

  @override
  String get trax_inTrax => 'TRAX 모드';

  @override
  String get trax_repeatOn => '‘오프그리드 반복’ 켜짐';

  @override
  String get trax_savedNote => '‘TRAX 나가기’로 설정을 되돌립니다.';

  @override
  String trax_until(String time) {
    return '$time까지';
  }

  @override
  String get trax_noEnd => 'TRAX 설정에서 여행 종료 시각을 정하세요.';

  @override
  String get trax_tellsNot => '그룹에 알리지 않습니다.';

  @override
  String get trax_noChannel => 'TRAX 설정에서 여행 채널을 고르거나 ‘그룹에 알리기’를 끄세요.';

  @override
  String get trax_trailhead => '출발 지점에서 무전기가 GPS 위치를 잡은 뒤 전환하세요.';

  @override
  String get trax_settings => 'TRAX 설정';

  @override
  String get trax_switch => 'TRAX로 전환';

  @override
  String trax_heard(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'TRAX에서 들림 ($count): $names',
      zero: '아직 TRAX에서 들린 사람이 없습니다',
    );
    return '$_temp0';
  }

  @override
  String get trax_checkAgain => '다시 확인';

  @override
  String get trax_noSaved => '이 휴대폰에 저장된 설정이 없습니다. ‘TRAX 나가기’가 돌아갈 프리셋을 묻습니다.';

  @override
  String get trax_leave => 'TRAX 나가기';

  @override
  String get trax_unsupported =>
      '이 무전기의 펌웨어는 다른 무전기를 위해 중계할 수 없습니다. TRAX 모드를 쓰려면 업데이트하세요.';

  @override
  String get trax_stepTelling => '그룹에 알리는 중…';

  @override
  String get trax_stepSwitching => '전환 중…';

  @override
  String get trax_stepChecking => '그룹 확인을 보내는 중…';

  @override
  String get trax_stepLeaving => '나가는 중…';

  @override
  String get trax_errorBusy => '무전기가 아직 바쁩니다. 잠시 후 다시 시도하세요.';

  @override
  String get trax_errorRefused => '무전기가 설정을 받아들이지 않았습니다. 바뀐 것은 없습니다.';

  @override
  String trax_errorNotAllowed(String mhz) {
    return '이 무전기는 $mhz MHz에서 중계할 수 없습니다.';
  }

  @override
  String get trax_unconfirmed => 'TRAX 메시지가 확인되지 않았습니다. 다른 방법으로 그룹에 알리세요.';

  @override
  String get trax_preset => '프리셋';

  @override
  String get trax_presetMesh => '메시와 같은 설정';

  @override
  String get trax_presetLongRange => '장거리';

  @override
  String get trax_presetLongRangeHint => '조금 더 멀리 닿지만, 메시지가 약 3배 오래 걸립니다.';

  @override
  String get trax_tripChannel => '여행 채널';

  @override
  String get trax_tripChannelHint => '비공개 채널만';

  @override
  String get trax_none => '없음';

  @override
  String get trax_tripEnds => '여행 종료';

  @override
  String get trax_notSet => '설정 안 됨';

  @override
  String get trax_tellGroup => '그룹에 알리기';

  @override
  String get trax_tellGroupHint => '여행 채널에 올립니다. 다른 사람은 한 번 탭으로 따라옵니다.';

  @override
  String get trax_keepTrack => '내 이동 경로 보관';

  @override
  String get trax_keepTrackHint =>
      '나와 여행 그룹의 지도에 선이 얼마나 오래전까지 남는지입니다. 그보다 오래된 부분은 모든 휴대폰에서 삭제됩니다.';

  @override
  String trax_keepTrackHours(int hours) {
    return '$hours시간';
  }

  @override
  String get trax_keepTrackWeek => '1주일';

  @override
  String get trax_icon => '내 아이콘';

  @override
  String get trax_iconHint => '여행 그룹의 지도에 내가 어떻게 보이는지입니다.';

  @override
  String get trax_iconHike => '하이킹';

  @override
  String get trax_iconVehicle => '차량';

  @override
  String get trax_iconBoat => '보트';

  @override
  String get trax_iconMotorcycle => '오토바이';

  @override
  String get trax_iconBicycle => '자전거';

  @override
  String get trax_iconAircraft => '항공기';

  @override
  String get trax_iconCamp => '캠프';

  @override
  String trax_followBody(String name, String time) {
    return '$name 님이 $time까지 TRAX 모드로 전환했습니다. 함께 전환할까요?';
  }

  @override
  String trax_followDetail(String settings) {
    return '무전기를 $settings(으)로 옮깁니다. 나갈 때까지 일반 메시에서는 내 소리를 듣지 못합니다.';
  }

  @override
  String get trax_switchToo => '함께 전환';

  @override
  String get trax_notNow => '나중에';

  @override
  String trax_leaveBody(String name) {
    return '$name 님이 TRAX 모드를 나갑니다. 함께 나갈까요?';
  }

  @override
  String get trax_leaveToo => '함께 나가기';

  @override
  String get trax_stillOn => '아직 TRAX 모드입니다. 나갈까요?';

  @override
  String get trax_pickPreset => '어느 프리셋으로 돌아갈까요?';

  @override
  String get trax_pickPresetHint =>
      '이 휴대폰에는 이 무전기의 저장된 설정이 없습니다. 다른 휴대폰이 전환했습니다.';

  @override
  String trax_cardOn(String name) {
    return '$name 님이 TRAX 모드로 전환했습니다';
  }

  @override
  String trax_cardOff(String name) {
    return '$name 님이 TRAX 모드를 나갑니다';
  }

  @override
  String get trax_cardYouOn => 'TRAX 모드로 전환했습니다';

  @override
  String get trax_cardYouOff => 'TRAX 모드를 나갔습니다';

  @override
  String get trax_youreOn => 'TRAX 사용 중';

  @override
  String get trax_ended => '종료됨';

  @override
  String get trax_notificationText =>
      '일반 메시에서는 내 소리를 듣지 못합니다. 나가려면 MeshTrax를 여세요.';

  @override
  String get trax_endedTitle => '여행이 종료되었습니다';

  @override
  String get trax_endedText => '아직 TRAX 모드입니다. 일반 메시에서는 내 소리를 듣지 못합니다.';

  @override
  String get trip_members => '여행 멤버';

  @override
  String get trip_pickChannel => '여행 채널을 고르세요. 그 채널에 글을 쓴 사람이 멤버가 됩니다.';

  @override
  String get trip_noPosts => '여행 채널에 아직 아무도 글을 쓰지 않았습니다.';

  @override
  String get trip_notContact => '이 무전기의 연락처가 아님';

  @override
  String get trip_canAsk => '내 무전기에 물어볼 수 있음';

  @override
  String get trip_addMember => '멤버 추가';

  @override
  String get trip_askMyRadio => '멤버가 내 무전기에 물어볼 수 있음';

  @override
  String get trip_askMyRadioHint => '위치와 배터리. GPS를 켭니다. 여행 후 TRAX를 나가면 끝납니다.';

  @override
  String trip_shareOff(String setting) {
    return '$setting이(가) 꺼져 있어 멤버가 물어볼 수 없습니다.';
  }

  @override
  String get trip_advertsHint => 'TRAX 모드에서. 범위 안의 누구나 읽을 수 있습니다.';

  @override
  String get trip_sosTitle => '방해 금지 모드에서도 SOS가 울리게 할까요?';

  @override
  String trip_onTrax(int on, int total) {
    return 'TRAX에 $on/$total';
  }

  @override
  String trip_notHeardYet(String name) {
    return '$name: 아직 들리지 않음';
  }

  @override
  String trip_asking(String name) {
    return '$name: 무전기에 묻는 중…';
  }

  @override
  String trip_noAnswer(String name) {
    return '$name: 응답 없음';
  }

  @override
  String trax_sendingEvery(String minutes) {
    return '내 위치가 $minutes분마다 여행 그룹에 전송돼요.';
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
  String get trax_noChannelData => '이 무전기의 펌웨어는 여행 그룹에 위치를 보낼 수 없어요. 업데이트하세요.';

  @override
  String get trax_locationsNoChannel => '위치를 공유하려면 TRAX 설정에서 여행 채널을 고르세요.';

  @override
  String trax_memberNoLocation(String name) {
    return '$name: 아직 위치 없음';
  }

  @override
  String trax_updateToSee(String name) {
    return '$name님을 보려면 MeshTrax를 업데이트하세요';
  }

  @override
  String get trax_updateToSeeSomeone => '이 여행의 누군가를 보려면 MeshTrax를 업데이트하세요';

  @override
  String get trax_mayBeOld => '오래되었을 수 있음';

  @override
  String get trax_askTrack => '이동 경로 요청';

  @override
  String trax_trackAsked(String time) {
    return '$time에 이동 경로 요청함';
  }

  @override
  String get trax_group => 'TRAX 그룹';

  @override
  String get trax_tripChannelLocation => 'TRAX 모드에서는 내 위치가 이 채널로 전송돼요.';

  @override
  String get map_lastHeard => '마지막 수신';

  @override
  String get map_fromYou => '내 위치에서';

  @override
  String get map_heading => '진행 방향';

  @override
  String get map_speed => '속도';

  @override
  String get map_notMoving => '정지';

  @override
  String map_notMovingSince(String time, int minutes) {
    return '$time부터 ($minutes분)';
  }

  @override
  String map_stoppedFor(int minutes) {
    return '$minutes분째 정지';
  }

  @override
  String get map_elevation => '고도';

  @override
  String get map_radioBattery => '무전기 배터리';

  @override
  String get settings_deviceInfo => '장치 정보';

  @override
  String get settings_appSettings => '앱 설정';

  @override
  String get settings_appSettingsSubtitle => '알림, 메시징, 지도 설정';

  @override
  String get settings_nodeSettings => '노드 설정';

  @override
  String get settings_nodeName => '노드 이름';

  @override
  String get settings_nodeNameNotSet => '설정되지 않음';

  @override
  String get settings_nodeNameHint => '노드 이름을 입력하세요';

  @override
  String get settings_nodeNameUpdated => '이름 변경';

  @override
  String get blePin_title => '블루투스 PIN';

  @override
  String get blePin_default => '무전기 기본값';

  @override
  String get blePin_defaultSubtitle => '화면에 표시되는 임의의 번호, 화면이 없으면 123456';

  @override
  String get blePin_fixed => '고정 PIN';

  @override
  String get blePin_hint => '6자리';

  @override
  String get blePin_noLeadingZero => '0으로 시작할 수 없습니다';

  @override
  String get blePin_rebootNote => '무전기는 재부팅 후 이 PIN을 사용합니다.';

  @override
  String get blePin_saved => 'PIN을 저장했습니다. 무전기는 재부팅 후 이 PIN을 사용합니다.';

  @override
  String get blePin_failed => 'PIN을 저장하지 못했습니다';

  @override
  String get bleName_title => '블루투스 이름';

  @override
  String get bleName_label => '이름';

  @override
  String get bleName_help =>
      '블루투스로 이 무전기를 찾을 때 보이는 이름입니다. 비워 두면 무전기 본래 이름을 씁니다. 무전기는 재부팅 후 이 이름을 사용합니다. 이름을 따로 정한 무전기는 필터 버튼이 켜져 있을 때만 스캔에 표시됩니다.';

  @override
  String get bleName_badChars => '이름에는 [ ] \\ : , ? * 문자를 쓸 수 없습니다';

  @override
  String get bleName_tooLong => '이름이 너무 깁니다';

  @override
  String get bleName_saved => '이름을 저장했습니다. 무전기는 재부팅 후 이 이름을 사용합니다.';

  @override
  String get bleName_failed => '무전기가 이름을 받아들이지 않았습니다';

  @override
  String get buzzer_title => '부저';

  @override
  String get buzzer_subtitle => '앱이 연결되어 있지 않은 동안 메시지를 받으면 무전기가 삐 소리를 냅니다';

  @override
  String get buzzer_failed => '무전기가 부저 설정을 바꾸지 않았습니다';

  @override
  String get settings_radioSettings => '라디오 설정';

  @override
  String get settings_radioSettingsSubtitle => '주파수, 전력, 스펙트럼';

  @override
  String get settings_traxSettingsSubtitle => '오프그리드 프리셋, 여행 채널, 여행 종료';

  @override
  String get settings_radioSettingsUpdated => '라디오 설정이 업데이트되었습니다.';

  @override
  String get settings_location => '위치';

  @override
  String get settings_locationSubtitle => 'GPS 좌표';

  @override
  String get settings_locationUpdated => '위치 및 GPS 설정이 업데이트되었습니다.';

  @override
  String get settings_locationBothRequired => '위도와 경도를 모두 입력하세요.';

  @override
  String get settings_locationInvalid => '유효하지 않은 위도 또는 경도.';

  @override
  String get settings_locationGPSEnable => 'GPS 활성화';

  @override
  String get settings_locationGPSEnableSubtitle =>
      'GPS를 사용하여 위치 정보를 자동으로 업데이트할 수 있도록 합니다.';

  @override
  String get settings_latitude => '위도';

  @override
  String get settings_longitude => '경도';

  @override
  String get settings_contactSettings => '연락처 설정';

  @override
  String get settings_contactSettingsSubtitle => '연락처 추가 방식 설정';

  @override
  String get settings_privacyMode => '개인 정보 보호 모드';

  @override
  String get settings_privacyModeSubtitle => '광고에 이름/위치 정보 숨기기';

  @override
  String get settings_privacyModeToggle =>
      '광고에 자신의 이름과 위치를 숨기기 위해 개인 정보 보호 모드를 켜거나 끄십시오.';

  @override
  String get settings_privacyModeEnabled => '개인 정보 보호 모드 활성화';

  @override
  String get settings_privacyModeDisabled => '개인 정보 보호 모드 비활성화';

  @override
  String get settings_privacy => '개인 정보 설정';

  @override
  String get settings_privacySubtitle => '어떤 정보를 공유할지 통제하세요.';

  @override
  String get settings_privacySettingsDescription =>
      '어떤 정보를 기기가 다른 사람들과 공유할지 선택하세요.';

  @override
  String get settings_denyAll => '모든 것을 부정';

  @override
  String get settings_allowByContact => '연락처 표시 기능 활성화';

  @override
  String get settings_allowAll => '모든 것을 허용';

  @override
  String get settings_telemetryBaseMode => '원격 모니터링 기본 설정';

  @override
  String get settings_telemetryLocationMode => '텔레메트리 위치 모드';

  @override
  String get settings_telemetryEnvironmentMode => '텔레메트리 환경 모드';

  @override
  String get settings_advertLocation => '광고 위치';

  @override
  String get settings_advertLocationSubtitle => '광고에 위치 정보를 포함하세요.';

  @override
  String get settings_telemetryModeUpdated => '텔레메트리 모드 업데이트 완료';

  @override
  String get settings_actions => '행동';

  @override
  String get settings_sendAdvertisement => '광고 전송';

  @override
  String get settings_sendAdvertisementSubtitle => '방송 활동';

  @override
  String get settings_advertisementSent => '광고 전송';

  @override
  String get settings_syncTime => '동기화 시간';

  @override
  String get settings_syncTimeSubtitle => '장치 시계를 휴대폰 시간으로 설정';

  @override
  String get settings_timeSynchronized => '시간 동기화';

  @override
  String get settings_refreshContacts => '연락처 갱신';

  @override
  String get settings_refreshContactsSubtitle => '장치에서 연락처 목록을 다시 불러오기';

  @override
  String get settings_rebootDevice => '장치 재부팅';

  @override
  String get settings_rebootDeviceSubtitle => 'MeshCore 장치를 재부팅하세요.';

  @override
  String get settings_rebootDeviceConfirm =>
      '정말로 장치를 재부팅하시겠습니까? 이 경우 연결이 끊어집니다.';

  @override
  String get settings_debug => '디버깅';

  @override
  String get settings_bleDebugLog => 'BLE 디버그 로그';

  @override
  String get settings_bleDebugLogSubtitle => 'BLE 명령어, 응답 및 원시 데이터';

  @override
  String get settings_appDebugLog => '앱 디버깅 로그';

  @override
  String get settings_appDebugLogSubtitle => '애플리케이션 디버깅 메시지';

  @override
  String get settings_exportDatabase => '메시지 데이터베이스 내보내기';

  @override
  String get settings_exportDatabaseSubtitle =>
      '디버깅용 모든 채팅과 연락처의 사본입니다. 비공개로 보관하세요.';

  @override
  String settings_exportDatabaseSaved(String path) {
    return '데이터베이스 저장 위치: $path';
  }

  @override
  String settings_exportDatabaseFailed(String error) {
    return '내보내기 실패: $error';
  }

  @override
  String get settings_about => '소개';

  @override
  String get remoteBench_pill => '원격 벤치';

  @override
  String settings_aboutVersion(String version) {
    return 'MeshTrax $version 버전';
  }

  @override
  String get settings_aboutLegalese => '2026년 MeshCore 오픈 소스 프로젝트';

  @override
  String get settings_aboutDescription =>
      'MeshCore LoRa 메시 네트워크 장치를 위한 오픈 소스 Flutter 클라이언트.';

  @override
  String get settings_reportBug => '버그 신고';

  @override
  String get settings_reportBugSubtitle => 'GitHub에서 버그 신고를 엽니다';

  @override
  String get settings_infoName => '이름';

  @override
  String get settings_infoId => 'ID';

  @override
  String get settings_infoStatus => '상태';

  @override
  String get settings_infoBattery => '배터리';

  @override
  String get settings_infoPublicKey => '공개 키';

  @override
  String get settings_infoContactsCount => '연락처 수';

  @override
  String get settings_infoChannelCount => '채널 수';

  @override
  String get settings_presets => '기본 설정';

  @override
  String get settings_presetSaveAs => '프리셋으로 저장';

  @override
  String get settings_presetName => '이름';

  @override
  String get settings_presetNameTaken => '같은 이름의 프리셋이 있습니다';

  @override
  String get settings_presetDelete => '프리셋 삭제';

  @override
  String get settings_frequency => '주파수 (MHz)';

  @override
  String get settings_frequencyHelper => '300.0 - 2500.0';

  @override
  String get settings_frequencyInvalid => '유효하지 않은 주파수 (300-2500 MHz)';

  @override
  String get settings_bandwidth => '대역폭';

  @override
  String get settings_spreadingFactor => '분산 계수';

  @override
  String get settings_codingRate => '코딩 속도';

  @override
  String get settings_txPower => 'TX 전력 (dBm)';

  @override
  String get settings_txPowerInvalid => '유효하지 않은 TX 전력';

  @override
  String get settings_clientRepeat => '오프그리드 반복';

  @override
  String get settings_clientRepeatSubtitle =>
      '이 장치가 다른 사람들을 위해 메시 패킷을 반복하도록 허용합니다.';

  @override
  String get settings_clientRepeatFreqWarning =>
      '오프그리드(무전력) 시스템 재연결에는 433MHz, 869MHz, 또는 918MHz 주파수가 필요합니다.';

  @override
  String settings_error(String message) {
    return '오류: $message';
  }

  @override
  String get appSettings_title => '앱 설정';

  @override
  String get appSettings_appearance => '외관';

  @override
  String get appSettings_theme => '주제';

  @override
  String get appSettings_themeSystem => '기본 설정';

  @override
  String get appSettings_themeLight => '빛';

  @override
  String get appSettings_themeDark => '어둡다';

  @override
  String get appSettings_language => '언어';

  @override
  String get appSettings_languageSystem => '기본 설정';

  @override
  String get appSettings_languageEn => '영어';

  @override
  String get appSettings_languageFr => '프랑스어';

  @override
  String get appSettings_languageEs => '스페인어';

  @override
  String get appSettings_languageDe => '독일어';

  @override
  String get appSettings_languagePl => '폴란드';

  @override
  String get appSettings_languageSl => '슬로베니아어';

  @override
  String get appSettings_languagePt => '포르투갈어';

  @override
  String get appSettings_languageIt => '이탈리아어';

  @override
  String get appSettings_languageZh => '중국어';

  @override
  String get appSettings_languageSv => '스웨덴어';

  @override
  String get appSettings_languageNl => '네덜란드어';

  @override
  String get appSettings_languageSk => '슬로베니아어';

  @override
  String get appSettings_languageBg => '불가리';

  @override
  String get appSettings_languageRu => '러시아어';

  @override
  String get appSettings_languageUk => '우크라이나';

  @override
  String get appSettings_enableMessageTracing => '메시지 추적 기능 활성화';

  @override
  String get appSettings_enableMessageTracingSubtitle =>
      '메시지에 대한 상세한 경로 및 시간 정보를 표시';

  @override
  String get appSettings_senderNameColors => '보낸 사람 이름 색상';

  @override
  String get appSettings_senderNameColorsSubtitle =>
      '채널에서 보낸 사람마다 이름 색을 다르게 표시합니다. 끄면 모두 테마 색상을 사용합니다.';

  @override
  String get appSettings_mutedCount => '음소거한 채팅의 읽지 않은 메시지 수';

  @override
  String get colorName_red => '빨간색';

  @override
  String get colorName_grey => '회색';

  @override
  String get colorName_blue => '파란색';

  @override
  String get colorName_teal => '청록색';

  @override
  String get colorName_green => '초록색';

  @override
  String get colorName_amber => '호박색';

  @override
  String get colorName_orange => '주황색';

  @override
  String get colorName_pink => '분홍색';

  @override
  String get colorName_purple => '보라색';

  @override
  String get colorName_indigo => '남색';

  @override
  String get colorName_brown => '갈색';

  @override
  String get appSettings_showTextFormatting => '텍스트 서식 표시';

  @override
  String get appSettings_showTextFormattingSubtitle =>
      '메시지의 마크다운: **굵게**, *기울임*, ||스포일러||, 제목, 목록, 링크. 다른 MeshCore 앱에서는 기호가 그대로 보입니다.';

  @override
  String get appSettings_notifications => '알림';

  @override
  String get appSettings_enableNotifications => '알림 활성화';

  @override
  String get appSettings_enableNotificationsSubtitle => '메시지와 광고에 대한 알림을 받으세요.';

  @override
  String get appSettings_notificationPermissionDenied => '알림 권한 거부';

  @override
  String get appSettings_notificationsEnabled => '알림 기능 활성화';

  @override
  String get appSettings_notificationsDisabled => '알림 기능 끄기';

  @override
  String get appSettings_messageNotifications => '메시지 알림';

  @override
  String get appSettings_messageNotificationsSubtitle => '새로운 메시지를 받을 때 알림 표시';

  @override
  String get appSettings_channelMessageNotifications => '채널 메시지 알림';

  @override
  String get appSettings_channelMessageNotificationsSubtitle =>
      '채널 메시지를 수신할 때 알림 표시';

  @override
  String get appSettings_advertisementNotifications => '광고 알림';

  @override
  String get appSettings_advertisementNotificationsSubtitle =>
      '새 노드가 발견되었을 때 알림 표시';

  @override
  String get appSettings_messaging => '메시징';

  @override
  String get appSettings_maxDirectMessageTries => '다이렉트 메시지 최대 시도 횟수';

  @override
  String get appSettings_maxDirectMessageTriesSubtitle =>
      '다이렉트 메시지나 룸 게시물을 실패로 표시하기 전까지의 전송 시도 횟수입니다. 처음 몇 번은 알려진 경로로 보내고, 나머지는 플러드로 보냅니다.';

  @override
  String get appSettings_messageWaitLimit => '리피터 대기 시간';

  @override
  String get appSettings_messageWaitLimitSubtitle =>
      '다이렉트 메시지가 실패로 처리되기 전에 내 무전기를 수신하는 리피터를 기다리는 시간입니다.';

  @override
  String appSettings_waitMinutes(int count) {
    return '$count분';
  }

  @override
  String appSettings_waitHours(int count) {
    return '$count시간';
  }

  @override
  String get appSettings_maxChannelMessageRetries => '채널 메시지 최대 재시도 횟수';

  @override
  String get appSettings_maxChannelMessageRetriesSubtitle =>
      '중계가 한 번 이상 들릴 때까지 이 횟수만큼 다시 시도합니다';

  @override
  String get appSettings_heardCheck => '옵저버로 전송 확인';

  @override
  String get appSettings_heardCheckSubtitle =>
      '채널 메시지를 다시 보내기 전에 옵저버 서버에 수신 여부를 묻습니다';

  @override
  String get appSettings_heardServer => '옵저버 서버';

  @override
  String get appSettings_heardServerNotSet => '설정 안 됨';

  @override
  String get appSettings_heardServerAbout =>
      '옵저버는 들은 내용을 서버에 보고하는 무선기입니다. MeshTrax는 보내는 각 채널 메시지의 지문을 그 서버로 보내며, 본문은 보내지 않습니다. 서버는 사용자의 인터넷 주소와 보낸 시각을 볼 수 있습니다.';

  @override
  String get appSettings_heardServerOther => '다른 주소';

  @override
  String get appSettings_heardServerAddress => '서버 주소';

  @override
  String get appSettings_heardServerChecking => '서버 확인 중…';

  @override
  String get appSettings_heardServerNoAnswer => '이 주소에서 응답이 없습니다';

  @override
  String get appSettings_heardServerSaveAnyway => '그래도 저장';

  @override
  String get appSettings_heardServerAnswered => '서버가 응답했습니다';

  @override
  String get appSettings_heardServerMovedTitle => '옵저버 서버가 바뀌었습니다';

  @override
  String appSettings_heardServerMoved(String server) {
    return '북부 캘리포니아 옵저버 서버가 $server(으)로 옮겨졌습니다. 이제 MeshTrax는 그곳에서 보낸 메시지를 확인합니다. 그 밖에는 바뀌는 것이 없습니다.';
  }

  @override
  String chat_heardBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '옵저버 $count대가 수신',
    );
    return '$_temp0';
  }

  @override
  String get chat_heardDirect => '직접';

  @override
  String chat_heardVia(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '리피터 $count대 경유',
    );
    return '$_temp0';
  }

  @override
  String get appSettings_battery => '배터리';

  @override
  String get appSettings_batteryChemistry => '배터리 화학';

  @override
  String appSettings_batteryChemistryPerDevice(String deviceName) {
    return '$deviceName 당분간';
  }

  @override
  String get appSettings_batteryChemistryConnectFirst => '장치를 선택하기 위해 연결';

  @override
  String get appSettings_batteryNmc => '18650 NMC (3.0-4.2V)';

  @override
  String get appSettings_batteryLifepo4 => 'LiFePO4 (2.6-3.65V)';

  @override
  String get appSettings_batteryLipo => '리튬 폴리머 (3.0-4.2V)';

  @override
  String get appSettings_mapDisplay => '지도 표시';

  @override
  String get appSettings_showRepeaters => '반복 기능 표시';

  @override
  String get appSettings_showRepeatersSubtitle => '지도에 반복자 노드를 표시';

  @override
  String get appSettings_showChatNodes => '채팅 노드 표시';

  @override
  String get appSettings_showChatNodesSubtitle => '지도에 채팅 노드를 표시';

  @override
  String get appSettings_showOtherNodes => '다른 노드 표시';

  @override
  String get appSettings_showOtherNodesSubtitle => '지도에서 다른 노드 유형을 표시';

  @override
  String get appSettings_timeFilter => '시간 필터';

  @override
  String get appSettings_timeFilterShowAll => '모든 노드 표시';

  @override
  String appSettings_timeFilterShowLast(int hours) {
    return '지난 $hours 시간 동안의 노드 표시';
  }

  @override
  String get appSettings_mapTimeFilter => '지도 필터';

  @override
  String get appSettings_showNodesDiscoveredWithin => '다음 내역에서 발견된 노드 표시:';

  @override
  String get appSettings_allTime => '모든 시간';

  @override
  String get appSettings_lastHour => '지난 시간';

  @override
  String get appSettings_last6Hours => '지난 6시간';

  @override
  String get appSettings_last24Hours => '지난 24시간';

  @override
  String get appSettings_lastWeek => '지난 주';

  @override
  String get appSettings_unitsTitle => '단위';

  @override
  String get appSettings_unitsMetric => '단위 (m / km)';

  @override
  String get appSettings_unitsImperial => '제국 (피트/마일)';

  @override
  String get appSettings_debugCard => '디버깅';

  @override
  String get appSettings_appDebugLogging => '앱 디버깅 로깅';

  @override
  String get appSettings_appDebugLoggingSubtitle => '로그 앱 디버깅 메시지 (문제 해결을 위한)';

  @override
  String get appSettings_appDebugLoggingEnabled => '앱 디버깅 로깅 활성화';

  @override
  String get appSettings_appDebugLoggingDisabled => '앱 디버깅 로깅 비활성화';

  @override
  String get appSettings_incrementalContactSync => '연락처 증분 동기화';

  @override
  String get appSettings_incrementalContactSyncSubtitle =>
      '다시 연결할 때 지난번 이후 바뀐 연락처만 무전기에 요청합니다';

  @override
  String get contacts_title => '연락처';

  @override
  String get contacts_noContacts => '아직 연락처는 없습니다.';

  @override
  String get contacts_shareMyQrCode => '내 QR 코드 공유';

  @override
  String get contacts_shareQrCodeDesc => '다른 사람이 스캔해 나를 연락처에 추가할 수 있습니다';

  @override
  String get contacts_contactsWillAppear => '장치가 광고를 할 때, 연락처 정보가 표시됩니다.';

  @override
  String get contacts_unread => '읽지 않음';

  @override
  String get contacts_searchContactsNoNumber => '연락처 검색...';

  @override
  String contacts_searchContacts(int number, String str) {
    return '$number $str 연락처 검색...';
  }

  @override
  String contacts_searchFavorites(int number, String str) {
    return '$number $str 검색 결과 보기...';
  }

  @override
  String contacts_searchUsers(int number, String str) {
    return '$number $str 사용자 검색...';
  }

  @override
  String contacts_searchRepeaters(int number, String str) {
    return '$number $str 검색 결과 반복기 검색';
  }

  @override
  String contacts_searchRoomServers(int number, String str) {
    return '$number $str 방 서버 검색';
  }

  @override
  String get contacts_noUnreadContacts => '읽지 않은 연락처가 없습니다.';

  @override
  String get contacts_noContactsFound => '연락처 또는 그룹이 검색되지 않았습니다.';

  @override
  String get contacts_deleteContact => '연락처 삭제';

  @override
  String contacts_deleteContactConfirm(String contactName) {
    return '$contactName을(를) 삭제하시겠습니까?';
  }

  @override
  String contacts_contactDeleted(String contactName) {
    return '연락처 $contactName을(를) 삭제했습니다.';
  }

  @override
  String contacts_contactDeleteFailed(String contactName) {
    return '$contactName을(를) 삭제하지 못했습니다.';
  }

  @override
  String get contacts_noMatchingContacts => '필터와 일치하는 연락처가 없습니다.';

  @override
  String contacts_removeConfirm(String contactName) {
    return '$contactName를 연락처 목록에서 제거하시겠습니까?';
  }

  @override
  String get contacts_manageRepeater => '리피터 관리';

  @override
  String get contacts_manageRoom => '방 서버 관리';

  @override
  String get contacts_roomLogin => '방 서버 로그인';

  @override
  String get contacts_openChat => '자유로운 대화';

  @override
  String get contacts_editGroup => '편집 그룹';

  @override
  String get contacts_deleteGroup => '그룹 삭제';

  @override
  String contacts_deleteGroupConfirm(String groupName) {
    return '$groupName 삭제?';
  }

  @override
  String get contacts_newGroup => '새로운 그룹';

  @override
  String get contacts_groupName => '그룹 이름';

  @override
  String get contacts_groupNameRequired => '그룹 이름이 필요합니다';

  @override
  String get contacts_groupNameReserved => '이 그룹 이름은 이미 사용 중입니다.';

  @override
  String contacts_groupAlreadyExists(String name) {
    return '그룹 \"$name\"은 이미 존재합니다.';
  }

  @override
  String get contacts_filterContacts => '연락처 필터링...';

  @override
  String get contacts_noContactsMatchFilter => '입력하신 검색 조건과 일치하는 연락처가 없습니다.';

  @override
  String get contacts_noMembers => '회원 없음';

  @override
  String get contacts_lastSeenNow => '최근';

  @override
  String contacts_lastSeenMinsAgo(int minutes) {
    return '~ $minutes min.';
  }

  @override
  String get contacts_lastSeenHourAgo => '약 1시간';

  @override
  String contacts_lastSeenHoursAgo(int hours) {
    return '~ $hours hours';
  }

  @override
  String get contacts_lastSeenDayAgo => '~ 1일';

  @override
  String contacts_lastSeenDaysAgo(int days) {
    return '~ $days일';
  }

  @override
  String get contact_info => '연락처';

  @override
  String get contact_settings => '연락처 설정';

  @override
  String get contact_telemetry => '텔레메트리';

  @override
  String radioAsk_title(String name) {
    return '$name의 무전기에 묻기';
  }

  @override
  String get radioAsk_menuSubtitle => '상대 휴대폰이 꺼져 있어도 됩니다';

  @override
  String get radioAsk_waiting => '다른 요청을 기다리는 중';

  @override
  String radioAsk_asking(int attempt, int count) {
    return '묻는 중… $attempt/$count';
  }

  @override
  String radioAsk_checkingAgain(int attempt, int count) {
    return '다시 확인 중… $attempt/$count';
  }

  @override
  String radioAsk_checkAgainAt(String time) {
    return '$time에 다시 확인';
  }

  @override
  String radioAsk_where(String name, String time) {
    return '$name의 무전기 · $time';
  }

  @override
  String radioAsk_volts(String volts) {
    return '$volts V';
  }

  @override
  String get radioAsk_noPosition => 'GPS 위치 없음';

  @override
  String get radioAsk_noFix => '오래된 위치일 수 있음: GPS 신호 없음';

  @override
  String get radioAsk_unchanged => '오래된 위치일 수 있음: 1분 동안 변화 없음';

  @override
  String get radioAsk_notChecked => '두 번째 요청 실패';

  @override
  String get radioAsk_noAnswer => '응답 없음';

  @override
  String get radioAsk_showOnMap => '지도에 표시';

  @override
  String get radioAsk_askAgain => '다시 묻기';

  @override
  String get radioAsk_trackAsked => '상대 휴대폰에도 이동 경로를 요청했습니다. 지도에 표시됩니다.';

  @override
  String radioAsk_mapLabel(String name, String time) {
    return '$name의 무전기 · $time';
  }

  @override
  String get contact_nickname => '닉네임';

  @override
  String get contact_fullName => '전체 이름';

  @override
  String get contact_note => '메모';

  @override
  String get contact_nameAndNoteHint => '이 기기와 무전기 백업에만 저장되며 전송되지 않습니다.';

  @override
  String get contact_lastSeen => '마지막으로 목격';

  @override
  String get contact_clearChat => '채팅 지우기';

  @override
  String get contact_teleBase => '텔레메트리 기반';

  @override
  String get contact_teleBaseSubtitle => '배터리 잔량 및 기본적인 통신 데이터를 공유할 수 있도록 허용';

  @override
  String get contact_teleLoc => '텔레메트리 위치';

  @override
  String get contact_teleLocSubtitle => '위치 정보 공유 허용';

  @override
  String get contact_teleEnv => '텔레메트리 환경';

  @override
  String get contact_teleEnvSubtitle => '환경 센서 데이터를 공유하도록 허용';

  @override
  String get contacts_publicKey => '공개 키';

  @override
  String get channels_title => '채널';

  @override
  String get channels_noChannelsConfigured => '구성된 채널이 없습니다.';

  @override
  String get channels_addPublicChannel => '공개 채널 추가';

  @override
  String get channels_searchChannels => '검색 채널...';

  @override
  String get channels_noChannelsFound => '채널을 찾을 수 없습니다.';

  @override
  String channels_channelIndex(int index) {
    return '채널 $index';
  }

  @override
  String get channels_hashtagChannel => '해시태그 채널';

  @override
  String get channels_public => '대중의';

  @override
  String get channels_private => '사립';

  @override
  String get channels_publicChannel => '공개 채널';

  @override
  String get channels_privateChannel => '개인 채널';

  @override
  String get channels_editChannel => '채널 편집';

  @override
  String get channels_shareChannel => '채널 공유';

  @override
  String get channels_shareChannelInstructions => 'QR 코드를 스캔해 채널을 추가하세요.';

  @override
  String get channels_secretKey => '비밀 키';

  @override
  String get channels_meshcoreUri => 'MeshCore URI';

  @override
  String get channels_shareChannelWarning =>
      '경고: 이 QR 코드를 스캔하는 사람은 누구나 이 채널에 접근할 수 있습니다.';

  @override
  String get channels_muteChannel => '음소거 채널';

  @override
  String get channels_unmuteChannel => '채널 음소거 해제';

  @override
  String get channels_deleteChannel => '채널 삭제';

  @override
  String channels_deleteChannelConfirm(String name) {
    return '$name 채널과 모든 메시지를 삭제하시겠습니까? 이 작업은 취소할 수 없습니다.';
  }

  @override
  String channels_channelDeleteFailed(String name) {
    return '채널 \"$name\" 삭제에 실패했습니다.';
  }

  @override
  String channels_channelDeleted(String name) {
    return '채널 \"$name\" 삭제';
  }

  @override
  String get channels_addChannel => '채널 추가';

  @override
  String get channels_channelIndexLabel => '채널 인덱스';

  @override
  String get channels_channelName => '채널 이름';

  @override
  String get channels_usePublicChannel => '공개 채널 사용';

  @override
  String get channels_standardPublicPsk => '표준 공공 PSK';

  @override
  String get channels_generateRandomPsk => '임의의 PSK 생성';

  @override
  String get channels_addChannelConfirmation => '다음 채널을 추가하시겠습니까?';

  @override
  String get channels_noAvailableChannelSlots => '사용 가능한 채널 슬롯이 없습니다.';

  @override
  String get appSettings_mentionNotifications => '멘션 알림';

  @override
  String get appSettings_mentionNotificationsSubtitle =>
      '누군가 나를 멘션하거나 내게 답장할 때 — 음소거된 채널에서도';

  @override
  String notification_mentionIn(String channelName) {
    return '$channelName에서 멘션됨';
  }

  @override
  String channels_channelAdded(String name) {
    return '채널 \"$name\" 추가';
  }

  @override
  String channels_editChannelTitle(int index) {
    return '채널 $index 편집';
  }

  @override
  String get channels_smazCompression => 'SMAZ 압축';

  @override
  String channels_channelUpdated(String name) {
    return '채널 \"$name\"이 업데이트되었습니다.';
  }

  @override
  String get channels_sortBy => '정렬 기준 선택';

  @override
  String get channels_sortManual => '사용 설명서';

  @override
  String get channels_sortAZ => 'A부터 Z까지';

  @override
  String get channels_sortLatestMessages => '최신 메시지';

  @override
  String get channels_sortUnread => '읽지 않음';

  @override
  String get channels_createPrivateChannel => '개인 채널 만들기';

  @override
  String get channels_createPrivateChannelDesc => '비밀 키로 암호화되어 있습니다.';

  @override
  String get channels_joinPublicChannel => '공개 채널에 참여하세요';

  @override
  String get channels_joinPublicChannelDesc => '누구나 이 채널에 참여할 수 있습니다.';

  @override
  String get channels_scanQrCode => 'QR 코드를 스캔';

  @override
  String get channels_scanQrCodeComingSoon => '곧 출시';

  @override
  String get channels_keepCapitals => '대문자 유지';

  @override
  String get chat_noMessages => '아직 메시지가 없습니다.';

  @override
  String get chat_sendMessage => '메시지를 보내기';

  @override
  String chat_sendMessageTo(String contactName) {
    return '$contactName에게 메시지를 보내';
  }

  @override
  String get chat_sendMessageToStart => '시작하려면 메시지를 보내세요.';

  @override
  String get chat_originalMessageNotFound => '원래 메시지를 찾을 수 없음';

  @override
  String chat_replyingTo(String name) {
    return '$name에게 답변';
  }

  @override
  String chat_replyTo(String name) {
    return '$name님께 회신';
  }

  @override
  String get chat_location => '위치';

  @override
  String get common_copiedToClipboard => '클립보드에 복사했습니다';

  @override
  String get common_copyToClipboard => '클립보드에 복사';

  @override
  String get chat_typeMessage => '메시지를 입력하세요...';

  @override
  String get chat_searchMessages => '메시지 검색';

  @override
  String get chat_searchNoMatches => '일치 항목 없음';

  @override
  String chat_messageTooLong(int maxBytes) {
    return '메시지가 너무 길어서 (최대 $maxBytes 바이트).';
  }

  @override
  String get chat_messageCopied => '메시지가 복사되었습니다';

  @override
  String get chat_copyPath => '경로 복사';

  @override
  String chat_pathCopyLine(String sender, int count, String path) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count홉',
    );
    return '$sender → 나, $_temp0: $path';
  }

  @override
  String chat_pathCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '경로를 복사했습니다($count홉)',
    );
    return '$_temp0';
  }

  @override
  String get chat_selectText => '텍스트 선택';

  @override
  String get chat_messageDeleted => '메시지가 삭제되었습니다.';

  @override
  String get chat_sendGif => 'GIF 보내기';

  @override
  String get chat_reply => '답변';

  @override
  String get chat_newMessages => '새 메시지';

  @override
  String get chat_addReaction => '댓글 추가';

  @override
  String get chat_mention => '멘션';

  @override
  String get dmChannel_menuLabel => '다이렉트 메시지';

  @override
  String dmChannel_pickerTitle(String name) {
    return '$name에게 DM 보내기';
  }

  @override
  String get dmChannel_pickerHint => '키와 마지막 수신 시간을 확인하세요 — 같은 이름이 여럿일 수 있습니다.';

  @override
  String get dmChannel_warningTitle => '정말 그 사람인가요?';

  @override
  String get dmChannel_warningBody =>
      '채널 이름은 스스로 정하는 것이라 누구나 흉내 낼 수 있습니다. 민감한 내용이라면 먼저 다른 방법으로 이 연락처의 공개 키를 확인하세요.';

  @override
  String get dmChannel_dontShowAgain => '다시 표시 안 함';

  @override
  String get batterySleep_title => 'MeshTrax 계속 실행하기';

  @override
  String get batterySleep_bodySamsung =>
      '삼성 휴대폰은 배터리를 아끼려고 앱을 절전 상태로 만들어 무전기 연결이 끊깁니다. 설정 → 애플리케이션 → MeshTrax → 배터리를 열고 \'제한 없음\'을 선택하세요. 또한 배터리 → 백그라운드 사용 제한에서 MeshTrax가 \'절전 상태 앱\'이나 \'완전 절전 상태 앱\'에 들어 있지 않은지 확인하세요.';

  @override
  String get batterySleep_bodyGeneric =>
      '휴대폰이 배터리를 아끼려고 백그라운드에서 MeshTrax를 중지해 무전기 연결이 끊길 수 있습니다. 배터리 설정을 열어 MeshTrax를 \'제한 없음\'(또는 \'제한하지 않음\')으로 설정하세요. 일부 휴대폰에서는 MeshTrax의 \'자동 실행\'도 켜야 합니다.';

  @override
  String get batterySleep_openSettings => '설정 열기';

  @override
  String get batterySleep_notNow => '나중에';

  @override
  String get batterySleep_settingsTile => '백그라운드에서 MeshTrax 계속 실행';

  @override
  String get batterySleep_settingsTileSubtitle =>
      '휴대폰의 배터리 절약 기능이 MeshTrax를 절전 상태로 만들지 않게 합니다';

  @override
  String dmChannel_noMatchTitle(String name) {
    return '아직 $name에게 DM을 보낼 수 없습니다';
  }

  @override
  String get dmChannel_noMatchBody =>
      '아직 상대의 키가 없고, 상대가 답장하려면 내 키가 필요합니다 — 키는 광고로만 전달됩니다. \'내 광고 보내기\'는 여기서 바로 내 광고를 보냅니다. \'채널에서 요청\'은 메시지 입력란에 요청 문구를 적어 주니 직접 보내면 됩니다.';

  @override
  String get dmChannel_askInChannel => '채널에서 요청';

  @override
  String get dmChannel_sendMyAdvert => '내 광고 보내기';

  @override
  String get dmChannel_askText => 'DM을 보낼 수 있게 광고를 보내 주세요';

  @override
  String get dmChannel_watching => '상대의 광고를 기다리는 중 — 도착하면 여기서 알려 드립니다.';

  @override
  String dmChannel_advertHeard(String name) {
    return '이제 $name에게 연락할 수 있습니다';
  }

  @override
  String get dmChannel_openDm => 'DM';

  @override
  String get appSettings_zoomLevel => '확대/축소 수준';

  @override
  String get common_reset => '재설정';

  @override
  String get chat_reactionsTitle => '반응';

  @override
  String get chat_reactionUnknownSender => '알 수 없음';

  @override
  String chat_reactionTargetMissing(String sender) {
    return '$sender님이 이 채팅에 없는 메시지에 반응했습니다';
  }

  @override
  String get chat_me => '나';

  @override
  String get emojiCategorySmileys => '이모티콘';

  @override
  String get emojiCategoryGestures => '제스처';

  @override
  String get emojiCategoryHearts => '심장';

  @override
  String get emojiCategoryObjects => '대상';

  @override
  String get gifPicker_title => 'GIF 선택';

  @override
  String get gifPicker_searchHint => 'GIF 검색...';

  @override
  String get gifPicker_poweredBy => 'GIPHY에서 제공';

  @override
  String get gifPicker_noGifsFound => 'GIF 파일이 없습니다.';

  @override
  String get gifPicker_failedLoad => 'GIF 파일 로딩 실패';

  @override
  String get gifPicker_failedSearch => 'GIF 검색에 실패했습니다.';

  @override
  String get gifPicker_noInternet => '인터넷 연결 없음';

  @override
  String get debugLog_appTitle => '앱 디버깅 로그';

  @override
  String get debugLog_bleTitle => 'BLE 디버그 로그';

  @override
  String get debugLog_copyLog => '로그 기록';

  @override
  String get debugLog_saveLog => '로그를 파일로 저장';

  @override
  String get debugLog_saved => '로그를 저장했습니다';

  @override
  String get debugLog_saveCancelled => '저장을 취소했습니다';

  @override
  String get debugLog_filterAll => '전체';

  @override
  String get debugLog_filterWarnings => '경고';

  @override
  String get debugLog_filterErrors => '오류';

  @override
  String get debugLog_clearLog => '명확한 로그';

  @override
  String get debugLog_copied => '디버깅 로그 복사';

  @override
  String get debugLog_bleCopied => 'BLE 로그 복사';

  @override
  String get debugLog_noEntries => '현재 디버깅 로그는 생성되지 않았습니다.';

  @override
  String get debugLog_enableInSettings => '설정에서 앱 디버깅 로깅을 활성화합니다.';

  @override
  String get debugLog_frames => '프레임';

  @override
  String get debugLog_rawLogRx => '원시 로그-RX';

  @override
  String get debugLog_noBleActivity => '현재 BLE 관련 활동은 없습니다.';

  @override
  String debugFrame_length(int count) {
    return '프레임 길이: $count 바이트';
  }

  @override
  String debugFrame_command(String value) {
    return '명령: 0x$value';
  }

  @override
  String get debugFrame_textMessageHeader => '텍스트 메시지 프레임:';

  @override
  String debugFrame_destinationPubKey(String pubKey) {
    return '- 목적지 공개 키: $pubKey';
  }

  @override
  String debugFrame_timestamp(int timestamp) {
    return '- 시간: $timestamp';
  }

  @override
  String debugFrame_flags(String value) {
    return '- 플래그: 0x$value';
  }

  @override
  String debugFrame_textType(int type, String label) {
    return '- 텍스트 유형: $type ($label)';
  }

  @override
  String get debugFrame_textTypeCli => '명령줄 인터페이스 (CLI)';

  @override
  String get debugFrame_textTypeCliCommand => 'CLI 명령';

  @override
  String get debugFrame_textTypePlain => '단순한';

  @override
  String debugFrame_text(String text) {
    return '- 텍스트: \"$text\"';
  }

  @override
  String get debugFrame_hexDump => '헥스 덤프:';

  @override
  String get chat_hopSingular => '점프';

  @override
  String get chat_hopPlural => '홉';

  @override
  String chat_hopsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '홉',
      one: '홉',
    );
    return '$count $_temp0';
  }

  @override
  String get chat_setCustomPath => '사용자 지정 경로 설정';

  @override
  String get chat_fullPath => '전체 경로';

  @override
  String get chat_pathDetailsNotAvailable =>
      '경로 정보는 아직 제공되지 않습니다. 메시지를 보내어 다시 시도해 보세요.';

  @override
  String get chat_type => '종류';

  @override
  String get chat_path => '경로';

  @override
  String get chat_publicKey => '공개 키';

  @override
  String get chat_compressOutgoingMessages => '전송되는 메시지 압축';

  @override
  String get chat_floodForced => '홍수 (강제)';

  @override
  String get chat_directForced => '직접적인 (강제적인)';

  @override
  String chat_hopsForced(int count) {
    return '$count번 띄우기 (강제)';
  }

  @override
  String get chat_floodAuto => '홍수 (자동)';

  @override
  String get chat_direct => '직접';

  @override
  String get chat_poiShared => '공유된 POI';

  @override
  String chat_unread(int count) {
    return '읽지 않음: $count';
  }

  @override
  String get chat_openLink => '링크를 열기?';

  @override
  String get chat_openLinkConfirmation => '이 링크를 브라우저에서 열고 싶으신가요?';

  @override
  String get chat_open => '열기';

  @override
  String chat_couldNotOpenLink(String url) {
    return '링크를 열 수 없습니다: $url';
  }

  @override
  String get chat_invalidLink => '유효하지 않은 링크 형식';

  @override
  String get map_noNodesWithLocation => '위치 정보가 있는 노드가 없습니다.';

  @override
  String get map_nodesNeedGps => 'GPS를 공유하는 노드만 지도에 표시됩니다';

  @override
  String map_nodesCount(int count) {
    return '노드: $count';
  }

  @override
  String map_pinsCount(int count) {
    return '핀: $count';
  }

  @override
  String get map_chat => '채팅';

  @override
  String get map_repeater => '반복기';

  @override
  String get map_room => '방';

  @override
  String get map_sensor => '센서';

  @override
  String get map_pinDm => '핀 (DM)';

  @override
  String get map_pinPrivate => '개인 계정';

  @override
  String get map_pinPublic => '공개 (일반 공개)';

  @override
  String get map_lastSeen => '마지막으로 목격';

  @override
  String get map_disconnectConfirm => '이 장치와의 연결을 해제하시겠습니까?';

  @override
  String get map_from => '~부터';

  @override
  String get map_source => '출처';

  @override
  String get map_flags => '깃발';

  @override
  String get map_shareMarkerHere => '여기에서 마커 공유';

  @override
  String get map_lastKnown => '마지막 위치';

  @override
  String map_lastKnownAt(String time) {
    return '마지막 위치 · $time';
  }

  @override
  String get route_fromLastKnown => '마지막으로 알려진 내 위치에서 (오래되었을 수 있음)';

  @override
  String route_fromLastKnownAt(String time) {
    return '마지막으로 알려진 내 위치($time)에서 (오래되었을 수 있음)';
  }

  @override
  String route_fromWhereYouWere(String time) {
    return '$time에 있던 곳에서';
  }

  @override
  String route_startsOffPath(String distance) {
    return '출발 지점에서 $distance 떨어진, 지도에 없는 곳에서 시작합니다';
  }

  @override
  String get route_conditionsCaveat =>
      'MeshTrax는 통제, 유실된 길, 4륜구동이 필요한 길을 알지 못합니다. 출발 전에 현재 상황을 확인하세요.';

  @override
  String route_dataDate(String date) {
    return '지도 데이터: $date';
  }

  @override
  String get gps_lastKnown => '마지막으로 알려진 내 위치입니다. 오래되었을 수 있습니다';

  @override
  String gps_lastKnownAt(String time) {
    return '마지막으로 알려진 내 위치($time)입니다. 오래되었을 수 있습니다';
  }

  @override
  String get map_setAsMyLocation => '내 위치로 설정';

  @override
  String get map_pinLabel => '핀 라벨';

  @override
  String get map_label => '레이블';

  @override
  String get map_pointOfInterest => '관심 지점';

  @override
  String get map_sendToContact => '연락처로 보내기';

  @override
  String get map_sendToChannel => '채널로 전송';

  @override
  String get map_noChannelsAvailable => '사용 가능한 채널이 없습니다.';

  @override
  String get map_publicLocationShare => '공개 장소 공유';

  @override
  String map_publicLocationShareConfirm(String channelLabel) {
    return '$channelLabel에서 위치를 공유할까요? 공개 채널이라 누구나 볼 수 있습니다.';
  }

  @override
  String get map_connectToShareMarkers => '장치를 연결하여 마커를 공유';

  @override
  String get map_filterNodes => '필터 노드';

  @override
  String get map_chatNodes => '채팅 노드';

  @override
  String get map_repeaters => '다시 보내는 장치';

  @override
  String get map_otherNodes => '다른 노드';

  @override
  String get map_showOverlaps => '반복 키 중복';

  @override
  String get map_keyPrefix => '핵심 접두사';

  @override
  String get map_filterByKeyPrefix => '주요 접두사 기준으로 필터링';

  @override
  String get map_publicKeyPrefix => '공개 키 접두사';

  @override
  String get map_showDiscoveryContacts => '디스커버리 담당자 연락처 보기';

  @override
  String get map_guessedLocation => '추측된 위치';

  @override
  String get map_whichOne => '어느 것인가요?';

  @override
  String get map_lastSeenTime => '마지막으로 확인된 시간';

  @override
  String get map_timeFilterPins => '\'마지막으로 확인된 시간\'보다 오래된 핀 숨기기';

  @override
  String get map_sharedPin => '공유 비밀번호';

  @override
  String get map_joinRoom => '방에 참여';

  @override
  String get map_manageRepeater => '리피터 관리';

  @override
  String get map_tapToAdd => '노드에 클릭하여 경로에 추가합니다.';

  @override
  String get map_runTrace => '경로 추적';

  @override
  String get map_runTraceWithReturnPath => '원래 경로로 돌아가세요.';

  @override
  String get map_removeLast => '마지막 항목 삭제';

  @override
  String get map_pathTraceCancelled => '경로 추적 기능이 취소되었습니다.';

  @override
  String get time_justNow => '방금';

  @override
  String time_minutesAgo(int minutes) {
    return '$minutes분 전';
  }

  @override
  String time_hoursAgo(int hours) {
    return '${hours}h ago';
  }

  @override
  String time_daysAgo(int days) {
    return '$days일 전';
  }

  @override
  String get time_hour => '시간';

  @override
  String get time_hours => '시간';

  @override
  String get time_day => '하루';

  @override
  String get time_days => '일';

  @override
  String get time_week => '주';

  @override
  String get time_weeks => '몇 주';

  @override
  String get time_month => '달';

  @override
  String get time_months => '개월';

  @override
  String get time_minutes => '분';

  @override
  String get time_allTime => '모든 시간';

  @override
  String get dialog_disconnect => '연결 해제';

  @override
  String get dialog_disconnectConfirm => '이 장치와의 연결을 해제하시겠습니까?';

  @override
  String get login_repeaterLogin => '다시 로그인';

  @override
  String get login_roomLogin => '방 서버 로그인';

  @override
  String get login_password => '비밀번호';

  @override
  String get login_enterPassword => '비밀번호를 입력하세요';

  @override
  String get login_savePassword => '비밀번호 저장';

  @override
  String get login_autoLogin => '자동 로그인';

  @override
  String get login_autoLoggingIn => '저장된 비밀번호로 로그인하는 중…';

  @override
  String get login_cancelAutoLogin => '자동 로그인 취소';

  @override
  String get login_savePasswordSubtitle => '비밀번호는 이 장치에 안전하게 저장됩니다.';

  @override
  String get login_repeaterDescription => '반복기 비밀번호를 입력하여 설정 및 상태를 확인하십시오.';

  @override
  String get login_roomDescription => '설정 및 상태에 액세스하려면 방 비밀번호를 입력하세요.';

  @override
  String get login_login => '로그인';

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
    return '시도 $current/$max';
  }

  @override
  String repeater_loggingIn(int current, int max) {
    return '로그인 중… $current/$max';
  }

  @override
  String get repeater_loggedIn => '로그인됨';

  @override
  String get repeater_noAnswer => '응답 없음';

  @override
  String login_failed(String error) {
    return '로그인 실패: $error';
  }

  @override
  String get login_failedMessage =>
      '로그인에 실패했습니다. 비밀번호가 잘못되었거나, 연결이 되지 않는 것 같습니다.';

  @override
  String get common_reload => '다시 로드';

  @override
  String get common_clear => '명확하게';

  @override
  String get path_hexPrefixInstructions =>
      '각 단계에 대한 2자리 헥사데진 접두사를 쉼표로 구분하여 입력하세요.';

  @override
  String get path_hexPrefixExample =>
      '예시: A1, F2, 3C (각 노드는 자신의 공개 키의 첫 번째 바이트를 사용)';

  @override
  String get path_helperMaxHops =>
      '최대 64개의 홉. 각 접두사는 2개의 16진수 문자(1바이트)로 구성됩니다.';

  @override
  String get repeater_management => '리피터 관리';

  @override
  String get room_management => '방 서버 관리';

  @override
  String get repeater_guest => '반복 장비 정보';

  @override
  String get repeater_readOnly => '리피터 정보 (읽기 전용)';

  @override
  String get room_guest => '서버 정보';

  @override
  String get repeater_managementTools => '관리 도구';

  @override
  String get repeater_guestTools => '손님용 도구';

  @override
  String get repeater_status => '상태';

  @override
  String get repeater_statusSubtitle => '반복 장비의 상태, 통계, 및 이웃 장비 목록 보기';

  @override
  String get repeater_telemetry => '텔레메트리';

  @override
  String get repeater_telemetrySubtitle => '센서 및 시스템 상태에 대한 통신 데이터를 확인';

  @override
  String get repeater_cli => '명령줄 인터페이스 (CLI)';

  @override
  String get repeater_cliSubtitle => '리피터에 명령을 전송';

  @override
  String get repeater_neighbors => '이웃';

  @override
  String get repeater_neighborsSubtitle => '0홉 이웃 노드를 확인합니다.';

  @override
  String get repeater_settings => '설정';

  @override
  String get repeater_settingsSubtitle => '리피터 파라미터 설정';

  @override
  String get repeater_clockSyncAfterLogin => '로그인 후 시계 동기화';

  @override
  String get repeater_clockSyncAfterLoginSubtitle =>
      '성공적인 로그인 후, 자동으로 \"시간 동기화\"를 전송합니다.';

  @override
  String get repeater_statusTitle => '반복 장치 상태';

  @override
  String get repeater_refresh => '새롭게';

  @override
  String get repeater_statusRequestTimeout => '상태 확인 요청이 시간 초과되었습니다.';

  @override
  String repeater_errorLoadingStatus(String error) {
    return '상태 로딩 오류: $error';
  }

  @override
  String get repeater_systemInformation => '시스템 정보';

  @override
  String get repeater_battery => '배터리';

  @override
  String get repeater_clockAtLogin => '로그인 시 시간 표시';

  @override
  String get repeater_uptime => '가동 시간';

  @override
  String get repeater_queueLength => '대기 줄의 길이';

  @override
  String get repeater_debugFlags => '디버깅 플래그';

  @override
  String get repeater_radioStatistics => '라디오 통계';

  @override
  String get repeater_lastRssi => '마지막 RSSI 값';

  @override
  String get repeater_lastSnr => '마지막 SNR';

  @override
  String get repeater_noiseFloor => '잡음 수준';

  @override
  String get repeater_txAirtime => 'TX 에어타임';

  @override
  String get repeater_rxAirtime => 'RX 에어타임';

  @override
  String get repeater_packetStatistics => '패킷 통계';

  @override
  String get repeater_sent => '발송';

  @override
  String get repeater_received => '수신';

  @override
  String get repeater_duplicates => '중복';

  @override
  String repeater_daysHoursMinsSecs(
    int days,
    int hours,
    int minutes,
    int seconds,
  ) {
    return '$days일 $hours시간 $minutes분 $seconds초';
  }

  @override
  String repeater_packetTxTotal(int total, String flood, String direct) {
    return '총: $total, 홍수: $flood, 직접: $direct';
  }

  @override
  String repeater_packetRxTotal(int total, String flood, String direct) {
    return '총: $total, 홍수: $flood, 직접: $direct';
  }

  @override
  String repeater_duplicatesFloodDirect(String flood, String direct) {
    return '홍수: $flood, 직접: $direct';
  }

  @override
  String repeater_duplicatesTotal(int total) {
    return '총: $total';
  }

  @override
  String get repeater_settingsTitle => '리피터 설정';

  @override
  String get repeater_basicSettings => '기본 설정';

  @override
  String get repeater_repeaterName => '반복 장비 이름';

  @override
  String get repeater_repeaterNameHelper => '이 반복기용 표시 이름';

  @override
  String get repeater_ownerInfo => '소유자 정보';

  @override
  String get repeater_ownerInfoHelper => '운영자와 연락 방법';

  @override
  String get repeater_ownerInfoUnsupported => '펌웨어 1.12 이상이 필요합니다';

  @override
  String get repeater_adminPassword => '관리자 비밀번호';

  @override
  String get repeater_adminPasswordHelper => '전체 접근 권한 비밀번호';

  @override
  String get repeater_guestPassword => '게스트 비밀번호';

  @override
  String get repeater_guestPasswordHelper => '읽기 전용 접근 비밀번호';

  @override
  String get repeater_guestPasswordHelperRoom => '멤버는 이 비밀번호로 로그인하고 글을 올립니다';

  @override
  String get repeater_radioSettings => '라디오 설정';

  @override
  String get repeater_frequencyMhz => '주파수 (MHz)';

  @override
  String get repeater_frequencyHelper => '300-2500 MHz';

  @override
  String get repeater_txPower => 'TX 파워';

  @override
  String get repeater_txPowerHelper => '-9 – 30 dBm';

  @override
  String get repeater_bandwidth => '대역폭';

  @override
  String get repeater_spreadingFactor => '분산 계수';

  @override
  String get repeater_codingRate => '코딩 속도';

  @override
  String get repeater_locationSettings => '위치 설정';

  @override
  String get repeater_latitude => '위도';

  @override
  String get repeater_latitudeHelper => '십진법 위도 (예: 37.7749)';

  @override
  String get repeater_longitude => '경도';

  @override
  String get repeater_longitudeHelper => '십진법 위도 (예: -122.4194)';

  @override
  String get repeater_setOnMap => 'Set on map';

  @override
  String get repeater_setOnMapHint => 'Tap the map where the repeater is.';

  @override
  String get repeater_features => '특징';

  @override
  String get repeater_packetForwarding => '패킷 전송';

  @override
  String get repeater_packetForwardingSubtitle => '리피터가 패킷을 전달하도록 설정';

  @override
  String get repeater_guestAccess => '게스트 접근';

  @override
  String get repeater_guestAccessSubtitle => '게스트의 읽기 전용 접근 권한 허용';

  @override
  String get repeater_privacyMode => '개인 정보 보호 모드';

  @override
  String get repeater_privacyModeSubtitle => '광고에 이름/위치 정보 숨기기';

  @override
  String get repeater_advertisementSettings => '광고 설정';

  @override
  String get repeater_localAdvertInterval => '지역 광고 시간 간격';

  @override
  String repeater_localAdvertIntervalMinutes(int minutes) {
    return '$minutes 분';
  }

  @override
  String get repeater_floodAdvertInterval => '홍수 광고 간격';

  @override
  String repeater_floodAdvertIntervalHours(int hours) {
    return '$hours 시간';
  }

  @override
  String get repeater_encryptedAdvertInterval => '암호화된 광고 간격';

  @override
  String get repeater_dangerZone => '위험 구역';

  @override
  String get repeater_rebootRepeater => '리부트 반복';

  @override
  String get repeater_rebootRepeaterSubtitle => '리피터 장치를 재시작하세요.';

  @override
  String get repeater_rebootRepeaterConfirm => '반복기를 재부팅하시려는 것이 맞으신가요?';

  @override
  String get repeater_radioChangeTitle => '라디오 설정을 변경할까요?';

  @override
  String get repeater_radioChangeBody =>
      '리피터가 다시 시작될 때 적용됩니다. 그 후에는 같은 설정이어야 이 무전기로 연결할 수 있습니다.';

  @override
  String get repeater_regenerateIdentityKey => '아이디 키 재 생성';

  @override
  String get repeater_regenerateIdentityKeySubtitle => '새로운 공개/개인 키 쌍 생성';

  @override
  String get repeater_regenerateIdentityKeyConfirm =>
      '이를 통해 리피터에 새로운 식별자를 할당합니다. 계속 진행하시겠습니까?';

  @override
  String get repeater_eraseFileSystem => '파일 시스템 삭제';

  @override
  String get repeater_eraseFileSystemSubtitle => '리피터 파일 시스템을 포맷합니다.';

  @override
  String get repeater_eraseFileSystemConfirm =>
      '경고: 이 작업은 리피터에 있는 모든 데이터를 삭제합니다. 이 작업을 되돌릴 수 없습니다!';

  @override
  String get repeater_eraseSerialOnly =>
      '\'Erase\' 기능은 시리얼 콘솔을 통해서만 사용할 수 있습니다.';

  @override
  String repeater_commandSent(String command) {
    return '명령 전송: $command';
  }

  @override
  String repeater_errorSendingCommand(String error) {
    return '명령 전송 오류: $error';
  }

  @override
  String get repeater_confirm => '확인';

  @override
  String get repeater_settingsSaved => '설정이 성공적으로 저장되었습니다.';

  @override
  String repeater_errorSavingSettings(String error) {
    return '설정 저장 오류: $error';
  }

  @override
  String get repeater_refreshBasicSettings => '기본 설정 초기화';

  @override
  String get repeater_refreshRadioSettings => '라디오 설정 초기화';

  @override
  String get repeater_refreshTxPower => 'TX 전원 재설정';

  @override
  String get repeater_refreshLocationSettings => '위치 설정 초기화';

  @override
  String get repeater_refreshPacketForwarding => '패킷 전송 재시작';

  @override
  String get repeater_refreshGuestAccess => '게스트 접근 권한 갱신';

  @override
  String get repeater_refreshPrivacyMode => '개인 정보 보호 모드 재설정';

  @override
  String get repeater_refreshAdvertisementSettings => '광고 설정 재설정';

  @override
  String repeater_refreshed(String label) {
    return '$label가 갱신됨';
  }

  @override
  String repeater_errorRefreshing(String label) {
    return '$label를 새로 고침 중 오류 발생';
  }

  @override
  String get repeater_cliTitle => '리피터 CLI';

  @override
  String get repeater_debugNextCommand => '다음 명령 디버깅';

  @override
  String get repeater_commandHelp => '명령 도움';

  @override
  String get repeater_clearHistory => '명확한 역사';

  @override
  String get repeater_noCommandsSent => '아직 명령이 전송되지 않았습니다.';

  @override
  String get repeater_typeCommandOrUseQuick => '아래에 명령어를 입력하거나, 빠른 명령어를 사용하세요.';

  @override
  String get repeater_enterCommandHint => '명령어를 입력하세요...';

  @override
  String get repeater_previousCommand => '이전 명령어';

  @override
  String get repeater_nextCommand => '다음 명령어';

  @override
  String get repeater_enterCommandFirst => '먼저 명령어를 입력하세요';

  @override
  String get repeater_cliCommandFrameTitle => 'CLI 명령어 프레임';

  @override
  String repeater_cliCommandError(String error) {
    return '오류: $error';
  }

  @override
  String get repeater_cliQuickGetName => '이름을 알려주세요';

  @override
  String get repeater_cliQuickGetRadio => '라디오 듣기';

  @override
  String get repeater_cliQuickGetTx => 'TX 획득';

  @override
  String get repeater_cliQuickNeighbors => '이웃';

  @override
  String get repeater_cliQuickVersion => '버전';

  @override
  String get repeater_cliQuickAdvertise => '광고';

  @override
  String get repeater_cliQuickClock => '시계';

  @override
  String get repeater_cliQuickClockSync => '시계 동기화';

  @override
  String get repeater_cliQuickDiscovery => '이웃 발견하기';

  @override
  String get repeater_cliQuickRepeatOn => '중계 켜기';

  @override
  String get repeater_cliQuickRepeatOff => '중계 끄기';

  @override
  String get repeater_cliHelpAdvert => '광고 패킷을 발송';

  @override
  String get repeater_cliHelpReboot =>
      '장치를 재부팅합니다. (참고: \'시간 초과\' 오류가 발생할 수 있으며, 이는 정상적인 현상입니다)';

  @override
  String get repeater_cliHelpClock => '각 기기의 시계에 표시되는 현재 시간';

  @override
  String get repeater_cliHelpPassword => '장치에 새로운 관리자 비밀번호를 설정합니다.';

  @override
  String get repeater_cliHelpVersion => '장치 버전 및 펌웨어 빌드 날짜를 표시합니다.';

  @override
  String get repeater_cliHelpClearStats => '다양한 통계 지표를 0으로 초기화합니다.';

  @override
  String get repeater_cliHelpSetAf => '에어 타임 요소를 설정합니다.';

  @override
  String get repeater_cliHelpSetRepeat => '이 노드에 대한 리피터 역할을 활성화하거나 비활성화합니다.';

  @override
  String get repeater_cliHelpSetAllowReadOnly =>
      '(방 서버) \'켜짐\' 상태인 경우, 빈 비밀번호로 로그인할 수 있지만, 방에 게시할 수는 없습니다 (단, 읽기만 가능).';

  @override
  String get repeater_cliHelpSetFloodMax =>
      '들어오는 플러드 패킷의 최대 홉 수를 설정합니다 (최대 홉 수보다 크거나 같으면 패킷은 전달되지 않습니다).';

  @override
  String get repeater_cliHelpSetIntThresh =>
      '간섭 임계값을 설정합니다 (dB 단위). 기본값은 14입니다. 0으로 설정하면 채널 간섭 감지 기능을 비활성화합니다.';

  @override
  String get repeater_cliHelpSetAgcResetInterval =>
      '자동 게인 제어기를 재설정하는 간격을 설정합니다. 0으로 설정하면 비활성화됩니다.';

  @override
  String get repeater_cliHelpSetMultiAcks =>
      '\'더블 ACK\' 기능을 활성화하거나 비활성화할 수 있습니다.';

  @override
  String get repeater_cliHelpSetAdvertInterval =>
      '로컬 (제로 홉) 광고 패킷을 전송하는 간격 (분 단위)을 설정합니다. 0으로 설정하면 비활성화됩니다.';

  @override
  String get repeater_cliHelpSetFloodAdvertInterval =>
      '시간 단위로 광고 패킷을 전송하는 간격을 설정합니다. 0으로 설정하면 비활성화됩니다.';

  @override
  String get repeater_cliHelpSetGuestPassword =>
      '게스트 비밀번호를 설정하거나 업데이트합니다. (반복 사용자, 게스트 로그인 시 \"통계 가져오기\" 요청을 보낼 수 있음)';

  @override
  String get repeater_cliHelpSetName => '광고 이름을 설정합니다.';

  @override
  String get repeater_cliHelpSetLat => '광고 지도의 위도를 설정합니다. (십진법 단위)';

  @override
  String get repeater_cliHelpSetLon => '광고 지도의 경도를 설정합니다. (십진도)';

  @override
  String get repeater_cliHelpSetRadio =>
      '완전히 새로운 라디오 파라미터를 설정하고, 선호 사항에 저장합니다. 적용하려면 \"재부팅\" 명령이 필요합니다.';

  @override
  String get repeater_cliHelpSetRxDelay =>
      '(실험용) 기본 설정 (최소 1이어야 함)으로, 수신된 패킷에 약간의 지연을 적용하며, 신호 강도/점수를 기준으로 설정합니다. 0으로 설정하면 비활성화됩니다.';

  @override
  String get repeater_cliHelpSetTxDelay =>
      '공통 패킷의 전송 지연 시간을 설정하며, 시간-공기 시간과 무작위 슬롯 시스템을 곱하여 충돌 가능성을 줄입니다.';

  @override
  String get repeater_cliHelpSetDirectTxDelay =>
      'txdelay와 동일하게, 하지만 직접 모드 패킷 전송 시 무작위 지연을 적용하는 경우';

  @override
  String get repeater_cliHelpSetBridgeEnabled => '브리지 활성화/비활성화';

  @override
  String get repeater_cliHelpSetBridgeDelay => '패킷 재전송 전에 지연 시간을 설정합니다.';

  @override
  String get repeater_cliHelpSetBridgeSource =>
      '브리지가 수신된 패킷을 다시 전송할지, 아니면 전송된 패킷을 다시 전송할지 선택하십시오.';

  @override
  String get repeater_cliHelpSetBridgeBaud =>
      'rs232 브리지에 대한 직렬 통신 속도(baud rate)를 설정합니다.';

  @override
  String get repeater_cliHelpSetBridgeSecret => 'ESPNow 브리지에 대한 비밀 설정';

  @override
  String get repeater_cliHelpSetAdcMultiplier =>
      '특정 보드에서만 지원되는 방식으로, 보고되는 배터리 전압을 조정하기 위한 사용자 정의 요소를 설정할 수 있습니다.';

  @override
  String get repeater_cliHelpTempRadio =>
      '주어진 시간(분) 동안 임시 라디오 파라미터를 설정하고, 이후 원래 라디오 파라미터로 되돌립니다. (설정을 저장하지 않습니다).';

  @override
  String get repeater_cliHelpSetPerm =>
      'ACL을 수정합니다. \"permissions\" 값이 0인 경우, 일치하는 항목(pubkey 접두사)을 제거합니다. pubkey-hex 길이가 완전하고 현재 ACL에 없는 경우 새로운 항목을 추가합니다. pubkey 접두사를 기준으로 항목을 업데이트합니다. 권한 비트는 펌웨어 역할에 따라 다르지만, 하위 2비트는 다음과 같습니다: 0 (게스트), 1 (읽기 전용), 2 (읽기/쓰기), 3 (관리자)';

  @override
  String get repeater_cliHelpGetBridgeType => '브리지형, RS232, ESPNOW 지원';

  @override
  String get repeater_cliHelpLogStart => '패킷 로깅을 파일 시스템으로 시작합니다.';

  @override
  String get repeater_cliHelpLogStop => '패킷 로깅을 파일 시스템으로 저장하는 것을 중단합니다.';

  @override
  String get repeater_cliHelpLogErase => '파일 시스템에서 패킷 로그를 삭제합니다.';

  @override
  String get repeater_cliHelpNeighbors =>
      '제로 홉 광고를 통해 수신된 다른 리피터 노드 목록을 보여줍니다. 각 줄은 ID-프리픽스-16진수:타임스탬프:SNR-횟수-4 형식입니다.';

  @override
  String get repeater_cliHelpNeighborRemove =>
      '이 함수는 지정된 pubkey 접두사(16진수)와 일치하는 첫 번째 항목을 이웃 목록에서 제거합니다.';

  @override
  String get repeater_cliHelpRegionLoad =>
      '참고: 이는 여러 명령을 한 번에 실행하는 특별한 방식입니다. 각 후속 명령은 영역 이름이며 (부모 계층 구조를 나타내기 위해 공백으로 들여쓰기하며, 최소 1개의 공백을 사용) 공백으로 끝나는 줄 또는 명령을 보내어 종료합니다.';

  @override
  String get repeater_cliHelpRegionGet =>
      '주어진 이름 접두사(또는 전역 검색을 위한 \"\\*\" 사용)를 사용하여 특정 지역을 검색합니다. 결과를 \"-> 지역 이름 (상위 지역 이름) \'F\'\" 형태로 반환합니다.';

  @override
  String get repeater_cliHelpRegionPut => '주어진 이름으로 지역 정의를 추가하거나 업데이트합니다.';

  @override
  String get repeater_cliHelpRegionRemove =>
      '지정된 이름으로 특정 영역 정의를 제거합니다. (정확히 일치해야 하며, 하위 영역은 존재하지 않아야 합니다)';

  @override
  String get repeater_cliHelpRegionAllowf =>
      '지정된 영역에 대한 \'물\' 접근 권한을 설정합니다. (\'*\'는 전역/기존 범위에 해당)';

  @override
  String get repeater_cliHelpRegionDenyf =>
      '지정된 영역에 대해 \'Flood\' 권한을 제거합니다. (참고: 현재 단계에서는 전역/기존 범위에서 이 기능을 사용하지 않는 것이 좋습니다!!)';

  @override
  String get repeater_cliHelpRegionHome =>
      '현재 \'홈\' 지역으로 응답합니다. (아직 적용되지 않았으며, 향후 사용을 위해 예약됨)';

  @override
  String get repeater_cliHelpRegionHomeSet => '\'홈\' 지역을 설정합니다.';

  @override
  String get repeater_cliHelpRegionSave => '지역 목록/지도를 저장에 유지합니다.';

  @override
  String get repeater_cliHelpGps =>
      'GPS 상태를 표시합니다. GPS가 꺼져 있으면 \"꺼짐\"이라고 표시하고, 켜져 있으면 \"켜짐\", 상태, 위치 정보, 위성 수 등을 표시합니다.';

  @override
  String get repeater_cliHelpGpsOnOff => 'GPS 전원 상태를 켜고 끄는 기능.';

  @override
  String get repeater_cliHelpGpsSync => '노드 시간을 GPS 시계와 동기화합니다.';

  @override
  String get repeater_cliHelpGpsSetLoc => '노드의 위치를 GPS 좌표로 설정하고, 설정을 저장합니다.';

  @override
  String get repeater_cliHelpGpsAdvert =>
      '노드의 위치 광고 설정:\n- none: 광고에 위치 정보를 포함하지 않음\n- share: GPS 위치 정보를 공유 (SensorManager에서 가져옴)\n- prefs: 설정에 저장된 위치를 광고';

  @override
  String get repeater_cliHelpGpsAdvertSet => '위치 기반 광고 설정 구성';

  @override
  String get repeater_cliHelpIntro =>
      '명령을 탭하면 입력란에 들어갑니다. 그런 다음 중괄호 안의 부분을 바꾸세요. get 버튼을 탭하면 그 설정을 읽습니다. 펌웨어 1.18의 명령이며, 이전 펌웨어에는 일부 명령이 없을 수 있습니다.';

  @override
  String get repeater_cliSectionRadio => '무전기';

  @override
  String get repeater_cliSectionPower => '전원';

  @override
  String get repeater_cliSectionRegions => '지역';

  @override
  String get repeater_cliSectionSensors => '센서';

  @override
  String get repeater_cliSectionRoom => '방 서버';

  @override
  String get repeater_cliHelpAdvertZeroHop =>
      '직접 닿는 범위의 무전기만 듣는 광고를 보냅니다. 리피터는 전달하지 않습니다.';

  @override
  String get repeater_cliHelpClockSync =>
      '장치의 시계를 휴대폰 시간에 맞춥니다. 시계는 앞으로만 갈 수 있습니다.';

  @override
  String get repeater_cliHelpTime =>
      '시계를 Unix 시간(초)으로 설정합니다. 시계는 앞으로만 갈 수 있습니다.';

  @override
  String get repeater_cliHelpBoard => '보드의 제조사와 모델을 표시합니다.';

  @override
  String get repeater_cliHelpGetRole => '리피터나 방 서버 같은 펌웨어의 역할을 표시합니다.';

  @override
  String get repeater_cliHelpGetPublicKey => '장치의 공개 키를 표시합니다.';

  @override
  String get repeater_cliHelpClkReboot =>
      '시계를 2024년 5월로 되돌리고 재부팅합니다. 시계가 앞서 있을 때 사용한 뒤 clock sync를 실행하세요.';

  @override
  String get repeater_cliHelpPowerOff =>
      '버튼을 누르거나 전원을 껐다 켤 때까지 장치를 끕니다. shutdown도 같습니다.';

  @override
  String get repeater_cliHelpStartOta =>
      '지원하는 보드에서 무선 펌웨어 업데이트를 시작합니다. 연결 방법은 응답에 나옵니다.';

  @override
  String get repeater_cliHelpRoomPost => '방 서버 자체 이름으로 룸에 메시지를 게시합니다.';

  @override
  String get repeater_cliHelpGetFreq => '무선 주파수를 MHz로 표시합니다.';

  @override
  String get repeater_cliHelpSetTxPower => 'LoRa 송신 출력을 dBm으로 설정합니다. 바로 적용됩니다.';

  @override
  String get repeater_cliHelpSetDutyCycle =>
      '무전기가 송신에 쓸 수 있는 시간 비율을 퍼센트로 설정합니다. 에어타임 계수를 다른 단위로 나타낸 것입니다.';

  @override
  String get repeater_cliHelpSetCad =>
      '채널 활동 감지를 켜거나 끕니다: 무전기가 보내기 전에 다른 LoRa 신호를 듣습니다.';

  @override
  String get repeater_cliHelpSetRxGain => '지원하는 무전기에서 수신 이득 증폭을 켜거나 끕니다.';

  @override
  String get repeater_cliHelpSetExtraSf =>
      'LR2021 무전기만 해당: 최대 3개의 확산 인자를 추가로 수신합니다.';

  @override
  String get repeater_cliHelpSetOwnerInfo =>
      '요청을 받으면 장치가 이름, 버전과 함께 알려 주는 소유자 정보를 설정합니다. 줄바꿈에는 |를 쓰세요.';

  @override
  String get repeater_cliHelpSetFloodMaxUnscoped =>
      'flood.max와 같지만, 지역 없이 보낸 플러드 패킷에 적용됩니다.';

  @override
  String get repeater_cliHelpSetFloodMaxAdvert =>
      'flood.max와 같지만, 광고에 적용됩니다. 기본값은 8입니다.';

  @override
  String get repeater_cliHelpSetLoopDetect =>
      '루프를 도는 플러드 패킷을 리피터가 얼마나 엄격하게 버릴지 설정합니다. 기본값은 minimal입니다.';

  @override
  String get repeater_cliHelpSetPathHashMode =>
      '홉마다 패킷 경로에 추가하는 바이트 수를 설정합니다: 0은 1바이트, 1은 2바이트, 2는 3바이트입니다.';

  @override
  String get repeater_cliHelpSetPrvKey =>
      '장치의 ID를 이 개인 키로 바꿉니다. 적용하려면 재부팅하세요. 키를 저장해 두지 않았다면 이전 ID는 사라집니다.';

  @override
  String get repeater_cliHelpPower =>
      '배터리 전압과 USB, 태양광 또는 기타 외부 전원이 연결되어 있는지 표시합니다.';

  @override
  String get repeater_cliHelpPowerSaving => '절전이 켜져 있는지 표시합니다.';

  @override
  String get repeater_cliHelpPowerSavingSet =>
      '절전을 켜거나 끕니다. nRF52 보드는 즉시, ESP32 보드는 2분 후에 절전을 시작합니다.';

  @override
  String get repeater_cliHelpGetPwrmgtSupport => '보드에 전원 관리 기능이 있는지 표시합니다.';

  @override
  String get repeater_cliHelpGetPwrmgtSource =>
      '장치가 외부 전원으로 작동하는지 배터리로 작동하는지 표시합니다.';

  @override
  String get repeater_cliHelpGetPwrmgtBootReason =>
      '장치가 마지막으로 시작된 이유와 마지막으로 꺼진 이유를 표시합니다.';

  @override
  String get repeater_cliHelpGetPwrmgtBootMv =>
      '장치가 마지막으로 시작될 때의 배터리 전압을 표시합니다.';

  @override
  String get repeater_cliHelpGetBootloaderVer => 'nRF52 보드에서 부트로더 버전을 표시합니다.';

  @override
  String get repeater_cliHelpDiscoverNeighbors =>
      '근처 리피터에 응답을 요청해 이웃 목록을 채웁니다.';

  @override
  String get repeater_cliHelpRegions => '지역 목록과 플러드가 허용된 지역(F)을 표시합니다.';

  @override
  String get repeater_cliHelpRegionDef =>
      '한 번의 명령으로 여러 지역을 추가합니다: 각 이름은 바로 앞 이름의 하위에 들어갑니다. name|parent라고 쓰면 다음 이름을 대신 그 상위 지역 아래에 넣습니다.';

  @override
  String get repeater_cliHelpRegionList =>
      '플러드가 허용된(allowed) 지역 또는 허용되지 않은(denied) 지역을 표시합니다.';

  @override
  String get repeater_cliHelpRegionDefault =>
      '기본 지역을 표시합니다: 이 장치가 직접 보내는 플러드 패킷이 쓰는 지역입니다.';

  @override
  String get repeater_cliHelpRegionDefaultSet =>
      '기본 지역을 설정합니다. 없음으로 하려면 <null>을 쓰세요. 새 이름은 지역으로 추가됩니다. 바로 저장됩니다.';

  @override
  String get repeater_cliHelpGpsDiag => '문제를 찾기 위한 GPS 세부 정보를 표시합니다.';

  @override
  String get repeater_cliHelpSensorList =>
      '보드의 센서 설정을 표시합니다. 숫자를 붙이면 목록의 더 아래부터 시작합니다.';

  @override
  String get repeater_cliHelpSensorGet => '센서 설정 하나를 표시합니다.';

  @override
  String get repeater_cliHelpSensorSet => '센서 설정 하나를 변경합니다.';

  @override
  String get repeater_cliHelpSetBridgeChannel =>
      'ESP-NOW 브리지의 Wi-Fi 채널을 설정합니다.';

  @override
  String get repeater_commandsListTitle => '명령 목록';

  @override
  String get repeater_commandsListNote =>
      '참고: 다양한 \"set...\" 명령과 함께 \"get...\" 명령도 존재합니다.';

  @override
  String get repeater_general => '일반';

  @override
  String get repeater_settingsCategory => '설정';

  @override
  String get repeater_bridge => '다리';

  @override
  String get repeater_logging => '로깅';

  @override
  String get repeater_neighborsRepeaterOnly => '이웃 (단방향 통신만 지원)';

  @override
  String get repeater_regionNote =>
      '지역별 관리 기능을 도입하여 지역 정의 및 권한 관리를 수행할 수 있습니다.';

  @override
  String get repeater_gpsManagement => 'GPS 관리';

  @override
  String get repeater_gpsNote => 'GPS 명령이 위치 관련 주제를 관리하기 위해 도입되었습니다.';

  @override
  String get telemetry_requestTimeout => '원격 모니터링 요청이 시간 초과되었습니다.';

  @override
  String telemetry_errorLoading(String error) {
    return '$error 오류로 인해 통신 데이터를 로드하지 못했습니다.';
  }

  @override
  String get telemetry_noData => '텔레메트리 데이터는 제공되지 않습니다.';

  @override
  String telemetry_updated(String time) {
    return '$time 업데이트';
  }

  @override
  String get telemetry_thisRepeater => '이 리피터';

  @override
  String telemetry_sensor(int channel) {
    return '센서 $channel';
  }

  @override
  String get telemetry_humidityLabel => '습도';

  @override
  String get telemetry_pressureLabel => '기압';

  @override
  String get telemetry_lightLabel => '조도';

  @override
  String get telemetry_batteryLabel => '배터리';

  @override
  String get telemetry_voltageLabel => '전압';

  @override
  String get telemetry_mcuTemperatureLabel => 'MCU의 온도';

  @override
  String get telemetry_temperatureLabel => '온도';

  @override
  String get telemetry_currentLabel => '현재';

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
  String get neighbors_receivedData => '이웃 정보 수집';

  @override
  String get neighbors_requestTimedOut => '이웃들이 시간 제한을 요청하고 있습니다.';

  @override
  String neighbors_errorLoading(String error) {
    return '이웃 정보 로딩 중 오류: $error';
  }

  @override
  String get neighbors_repeatersNeighbors => '반복기, 이웃';

  @override
  String get neighbors_noData => '이웃 정보는 없습니다.';

  @override
  String neighbors_unknownContact(String pubkey) {
    return '알 수 없는 $pubkey';
  }

  @override
  String neighbors_heardAgo(String time) {
    return 'Heard: $time ago';
  }

  @override
  String get channelPath_title => '패킷 경로';

  @override
  String get channelPath_viewMap => '지도 보기';

  @override
  String get channelPath_otherObservedPaths => '관찰된 다른 경로';

  @override
  String get channelPath_repeaterHops => '반복 홉';

  @override
  String get channelPath_noHopDetails => '이 패키지에 대한 자세한 정보는 제공되지 않습니다.';

  @override
  String get channelPath_messageDetails => '메시지 세부 정보';

  @override
  String get channelPath_senderLabel => '발신자';

  @override
  String get channelPath_timeLabel => '시간';

  @override
  String get channelPath_repeatsLabel => '반복';

  @override
  String channelPath_pathLabel(int index) {
    return '경로 $index';
  }

  @override
  String get channelPath_observedLabel => '관찰';

  @override
  String channelPath_observedPathTitle(int index, String hops) {
    return '관찰된 경로 $index • $hops';
  }

  @override
  String get channelPath_noLocationData => '위치 정보 없음';

  @override
  String get channelPath_unknownPath => '알 수 없음';

  @override
  String get channelPath_floodPath => '홍수';

  @override
  String get channelPath_directPath => '직접';

  @override
  String chat_meshTraxBytesLeft(int count) {
    return '$count 남음';
  }

  @override
  String get chat_meshTraxTooLong => 'MeshTrax로 보내기에는 너무 깁니다: 표준 메시지로 보냅니다';

  @override
  String get chat_standardMode => '표준';

  @override
  String get chat_switchToStandard => '이 연락처에 표준 메시지 보내기';

  @override
  String get chat_switchToMeshTrax => '이 연락처에 MeshTrax 메시지 보내기';

  @override
  String get chat_sentStandard => '표준 메시지';

  @override
  String channelPath_pickedUpOnItsWay(String hops) {
    return '도중에 수신, 남은 경로: $hops';
  }

  @override
  String channelPath_observedZeroOf(int total) {
    return '$total 중 0개';
  }

  @override
  String channelPath_observedSomeOf(int observed, int total) {
    return '$observed of $total hops';
  }

  @override
  String get channelPath_mapTitle => '경로 지도';

  @override
  String get channelPath_noRepeaterLocations => '이 경로에 대한 중계기 설치 위치는 없습니다.';

  @override
  String channelPath_primaryPath(int index) {
    return '경로 $index (주 경로)';
  }

  @override
  String get channelPath_pathLabelTitle => '경로';

  @override
  String get channelPath_observedPathHeader => '관찰된 경로';

  @override
  String channelPath_selectedPathLabel(String label, String prefixes) {
    return '$label • $prefixes';
  }

  @override
  String get channelPath_noHopDetailsAvailable => '이 패킷에 대한 이동 정보는 제공되지 않습니다.';

  @override
  String get channelPath_unknownRepeater => '알 수 없는 중계기';

  @override
  String get community_title => '지역 사회';

  @override
  String get community_create => '커뮤니티 만들기';

  @override
  String get community_createDesc => '새로운 커뮤니티를 만들고 QR 코드를 통해 공유하세요.';

  @override
  String get community_join => '참여하기';

  @override
  String get community_joinTitle => '커뮤니티에 참여하기';

  @override
  String community_joinConfirmation(String name) {
    return '$name님, 커뮤니티에 참여하고 싶으신가요?';
  }

  @override
  String get community_scanQr => '커뮤니티 QR 스캔';

  @override
  String get community_scanInstructions => '카메라를 커뮤니티 QR 코드 방향으로 향하게 하세요.';

  @override
  String get community_showQr => 'QR 코드 표시';

  @override
  String get community_publicChannel => '지역 사회 대상';

  @override
  String get community_hashtagChannel => '커뮤니티 해시태그';

  @override
  String get community_name => '지역 이름';

  @override
  String get community_enterName => '커뮤니티 이름을 입력하세요';

  @override
  String community_created(String name) {
    return '커뮤니티 \"$name\"이 생성되었습니다.';
  }

  @override
  String community_joined(String name) {
    return '\"$name\" 커뮤니티에 가입';
  }

  @override
  String get community_qrTitle => '커뮤니티 공유';

  @override
  String community_qrInstructions(String name) {
    return '이 QR 코드를 스캔하여 \"$name\"에 가입하세요.';
  }

  @override
  String get community_hashtagPrivacyHint =>
      '커뮤니티 해시태그 채널은 커뮤니티 구성원만 가입할 수 있습니다.';

  @override
  String get community_invalidQrCode => '유효하지 않은 커뮤니티 QR 코드';

  @override
  String get community_alreadyMember => '이미 회원인 경우';

  @override
  String community_alreadyMemberMessage(String name) {
    return '이미 $name의 회원입니다.';
  }

  @override
  String get community_addPublicChannel => '커뮤니티 공개 채널 추가';

  @override
  String get community_addPublicChannelHint => '이 커뮤니티에 공개 채널을 자동으로 추가합니다.';

  @override
  String get community_noCommunities => '아직 어느 커뮤니티도 가입하지 않았습니다.';

  @override
  String get community_scanOrCreate => 'QR 코드를 스캔하거나 커뮤니티를 만들어 시작하세요.';

  @override
  String get community_manageCommunities => '커뮤니티 관리';

  @override
  String get community_delete => '커뮤니티 떠나기';

  @override
  String community_deleteConfirm(String name) {
    return '$name을 묻어두나요?';
  }

  @override
  String community_deleteChannelsWarning(int count) {
    return '또한, 이 기능은 $count개의 채널과 그에 해당하는 메시지를 삭제합니다.';
  }

  @override
  String community_deleted(String name) {
    return '지역 커뮤니티 \"$name\"';
  }

  @override
  String get community_regenerateSecret => '비밀 복원';

  @override
  String community_regenerateSecretConfirm(String name) {
    return '$name의 비밀 키를 재생성하시겠습니까? 모든 회원은 계속 통신을 위해 새로운 QR 코드를 스캔해야 합니다.';
  }

  @override
  String get community_regenerate => '재생';

  @override
  String community_secretRegenerated(String name) {
    return '$name을 위한 비밀 정보가 복원되었습니다.';
  }

  @override
  String get community_updateSecret => '비밀 업데이트';

  @override
  String community_secretUpdated(String name) {
    return '$name을 위한 비밀 정보 업데이트';
  }

  @override
  String community_scanToUpdateSecret(String name) {
    return '새로운 QR 코드를 스캔하여 $name의 비밀번호를 업데이트하세요.';
  }

  @override
  String get community_addHashtagChannel => '커뮤니티 해시태그 추가';

  @override
  String get community_addHashtagChannelDesc => '이 커뮤니티를 위한 해시태그 채널을 추가하세요.';

  @override
  String get community_selectCommunity => '커뮤니티 선택';

  @override
  String get community_regularHashtag => '일반 해시태그';

  @override
  String get community_regularHashtagDesc => '공개 해시태그 (누구나 참여 가능)';

  @override
  String get community_communityHashtag => '커뮤니티 해시태그';

  @override
  String get community_communityHashtagDesc => '지역 주민을 위한';

  @override
  String community_forCommunity(String name) {
    return '$name 님께';
  }

  @override
  String get listFilter_tooltip => '필터링 및 정렬';

  @override
  String get listFilter_sortBy => '정렬 기준 선택';

  @override
  String get listFilter_latestMessages => '최신 메시지';

  @override
  String get listFilter_heardRecently => '최근에 들었습니다';

  @override
  String get listFilter_az => 'A부터 Z까지';

  @override
  String get listFilter_filters => '필터';

  @override
  String get listFilter_source => '출처';

  @override
  String get listFilter_saved => '저장됨';

  @override
  String get listFilter_discovered => '발견됨';

  @override
  String get listFilter_all => '모든';

  @override
  String get listFilter_favorites => '관심 목록';

  @override
  String get listFilter_addToFavorites => '즐겨찾으로 추가';

  @override
  String get listFilter_removeFromFavorites => '즐겨찾에서 제거';

  @override
  String get listFilter_users => '사용자';

  @override
  String get listFilter_repeaters => '다시 보내는 장치';

  @override
  String get listFilter_roomServers => '방 내 서버';

  @override
  String get listFilter_unreadOnly => '읽지 않은 항목만';

  @override
  String get listFilter_newGroup => '새로운 그룹';

  @override
  String get pathTrace_you => '당신';

  @override
  String get pathTrace_failed => '경로 추적 실패.';

  @override
  String get pathTrace_notAvailable => '경로 추적 기능은 제공되지 않습니다.';

  @override
  String get pathTrace_refreshTooltip => '경로 추적 재시작';

  @override
  String get pathTrace_someHopsNoLocation => '홉 중 하나 또는 여러 개에 위치 정보가 누락되었습니다!';

  @override
  String get pathTrace_clearTooltip => '명확한 경로.';

  @override
  String get pathTrace_tapDestination => '도달하려는 리피터를 탭하세요.';

  @override
  String get pathTrace_pathfinderPicked =>
      'Pathfinder가 경로를 골랐습니다. \'추적\'을 탭해 시험해 보세요.';

  @override
  String get pathTrace_pickWay => '리피터를 순서대로 탭하거나 입력하세요.';

  @override
  String get pathTrace_pickNext => '다음 리피터를 탭하거나 입력하세요. 또는 \'추적\'을 탭하세요.';

  @override
  String pathTrace_noWayToPick(String name) {
    return 'Pathfinder는 아직 $name까지 가는 경로를 모릅니다. 리피터를 순서대로 탭하거나 입력하세요.';
  }

  @override
  String get pathTrace_to => '목적지';

  @override
  String get pathTrace_out => '갈 때';

  @override
  String get pathTrace_back => '돌아올 때';

  @override
  String get pathTrace_backIsGuess => '같은 길로 돌아옵니다: 아직 알려진 복귀 경로가 없습니다.';

  @override
  String pathTrace_pathfinderWay(int n) {
    return 'Pathfinder 경로 $n';
  }

  @override
  String pathTrace_likely(int percent) {
    return '가능성 $percent%';
  }

  @override
  String pathTrace_outByWay(int n, int count) {
    return '갈 때: 경로 $n/$count';
  }

  @override
  String pathTrace_backByWay(int n, int count) {
    return '돌아올 때: 경로 $n/$count';
  }

  @override
  String get pathTrace_otherWays => '다른 경로';

  @override
  String get pathTrace_trace => '추적';

  @override
  String get pathTrace_chooseMyself => '직접 경로 선택';

  @override
  String get pathTrace_letPathfinder => 'Pathfinder에 맡기기';

  @override
  String pathTrace_noWayShort(String name) {
    return 'Pathfinder는 아직 $name까지 가는 경로를 모릅니다.';
  }

  @override
  String customPath_to(String name) {
    return '$name까지';
  }

  @override
  String customPath_full(int n) {
    return '경로에는 리피터를 최대 $n개까지 넣을 수 있습니다.';
  }

  @override
  String get repeaterBox_label => '코드나 이름으로 추가';

  @override
  String repeaterBox_codeLength(int chars) {
    return '코드는 각각 $chars자입니다.';
  }

  @override
  String get repeaterBox_noSuchName => '그 이름의 리피터가 없습니다.';

  @override
  String repeaterBox_codeUnknown(String code) {
    return '$code인 연락처가 없습니다. 그래도 +로 추가할 수 있습니다.';
  }

  @override
  String get pathTrace_backSameWay => '같은 길로 돌아오기';

  @override
  String get pathTrace_levelStrong => '강함';

  @override
  String get pathTrace_levelGood => '좋음';

  @override
  String get pathTrace_levelFair => '보통';

  @override
  String get pathTrace_levelWeak => '약함';

  @override
  String get pathTrace_levelVeryWeak => '나쁨';

  @override
  String get pathTrace_waiting => '보냈습니다. 돌아오기를 기다리는 중입니다.';

  @override
  String get pathTrace_notSent => '보내지 않음';

  @override
  String get pathTrace_showOnMap => '지도에 표시';

  @override
  String get repeaterPing_pinging => '핑 보내는 중…';

  @override
  String get repeaterPing_again => '다시 핑';

  @override
  String pathTrace_notSentWidth(int width) {
    return '추적에는 1바이트 또는 2바이트 리피터 코드가 필요합니다. 이 경로는 $width바이트 코드로 되어 있습니다.';
  }

  @override
  String get pathTrace_notSentRefused => '무전기가 추적을 받아들이지 않았습니다.';

  @override
  String get pathTrace_notSentOffline => '무전기에 연결되어 있지 않습니다.';

  @override
  String get pathTrace_tracing => '추적 중…';

  @override
  String pathTrace_tryOf(int n, int total) {
    return '시도 $n/$total';
  }

  @override
  String get pathTrace_tryingAgain => '다시 시도하는 중';

  @override
  String get pathTrace_noAnswerSoFar =>
      '아직 응답이 없습니다. 추적은 리피터마다 한 번만 보내지므로, 잠깐 붐비기만 해도 사라집니다.';

  @override
  String get pathTrace_reached => '도달함';

  @override
  String get pathTrace_noAnswer => '응답 없음';

  @override
  String pathTrace_tookFirstTry(String seconds) {
    return '$seconds초 · 첫 시도';
  }

  @override
  String pathTrace_tookTry(String seconds, int n) {
    return '$seconds초 · $n번째 시도';
  }

  @override
  String get pathTrace_cameLate => '시도를 그만둔 뒤에 돌아왔습니다.';

  @override
  String pathTrace_triesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n회 시도',
      one: '1회 시도',
    );
    return '$_temp0';
  }

  @override
  String get pathTrace_thereAndBack => '왕복.';

  @override
  String pathTrace_weakestLink(String from, String to) {
    return '가장 약한 링크는 $from에서 $to까지입니다.';
  }

  @override
  String get pathTrace_didNotComeBack => '추적이 돌아오지 않았습니다.';

  @override
  String get pathTrace_didNotComeBackEither =>
      'Pathfinder의 차선 경로로도 추적이 돌아오지 않았습니다.';

  @override
  String get pathTrace_again => '다시 추적';

  @override
  String get pathTrace_changeWay => '경로 변경';

  @override
  String get contacts_pathTrace => '경로 추적';

  @override
  String get contacts_ping => '핑';

  @override
  String get contacts_showOnMap => '지도에 표시';

  @override
  String get contacts_repeaterPathTrace => '리피터로 가는 경로';

  @override
  String get contacts_repeaterPing => '핑 반복';

  @override
  String get contacts_roomPathTrace => '방 서버로의 경로 추적';

  @override
  String get contacts_roomPing => '피нг 룸 서버';

  @override
  String get contacts_chatTraceRoute => '경로 추적 경로';

  @override
  String contacts_pathTraceTo(String name) {
    return '$name까지의 경로 추적';
  }

  @override
  String get contacts_clipboardEmpty => '클립보드가 비어 있습니다.';

  @override
  String get contacts_invalidAdvertFormat => '유효하지 않은 연락 정보';

  @override
  String get contacts_contactImported => '연락이 수신되었습니다.';

  @override
  String get contacts_contactImportFailed => '연락처를 가져오지 못했습니다.';

  @override
  String contacts_alreadyInContacts(String name) {
    return '$name은(는) 이미 연락처에 있습니다.';
  }

  @override
  String get contacts_zeroHopAdvert => '제로 홉 광고';

  @override
  String get contacts_floodAdvert => '홍수 광고';

  @override
  String get contacts_copyAdvertToClipboard => '광고 텍스트를 클립보드에 복사';

  @override
  String get contacts_addContactFromClipboard => '복사본에서 연락처 추가';

  @override
  String get contacts_ShareContactZeroHop => '광고를 통해 연락처 공유';

  @override
  String get contacts_shareByAdvertFailed =>
      '무전기가 이 연락처를 공유하지 못했습니다. 먼저 이 연락처의 광고를 수신해야 합니다.';

  @override
  String get contacts_zeroHopContactAdvertSent => '광고를 통해 연락처를 받았습니다.';

  @override
  String get contacts_zeroHopContactAdvertFailed => '연락처 전송에 실패했습니다.';

  @override
  String get contacts_contactAdvertCopyFailed => '광고를 클립보드에 복사하는 데 실패했습니다.';

  @override
  String get contacts_addContact => '연락처 추가';

  @override
  String get notification_activityTitle => '메쉬코어 활동';

  @override
  String notification_messagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '메시지들',
      one: '메시지',
    );
    return '$count $_temp0';
  }

  @override
  String notification_channelMessagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '채널 메시지',
      one: '채널 메시지',
    );
    return '$count $_temp0';
  }

  @override
  String notification_newNodesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '새 노드들',
      one: '새 노드',
    );
    return '$count $_temp0';
  }

  @override
  String notification_newTypeDiscovered(String contactType) {
    return '새로운 $contactType 발견';
  }

  @override
  String get notification_receivedNewMessage => '새로운 메시지를 받았습니다';

  @override
  String get settings_gpxExportRepeaters => 'GPX로 전송/방 관리 서버';

  @override
  String get settings_gpxExportRepeatersSubtitle =>
      'GPX 파일에 위치 정보를 포함하여 반복자/룸 서버를 내보냅니다.';

  @override
  String get settings_gpxExportContacts => 'GPX 형식으로 내보내기';

  @override
  String get settings_gpxExportContactsSubtitle =>
      'GPX 파일에 위치 정보를 포함하여 동행하는 기능을 내보냅니다.';

  @override
  String get settings_gpxExportAll => '모든 연락처를 GPX 형식으로 내보내기';

  @override
  String get settings_gpxExportAllSubtitle =>
      '위치 정보가 있는 모든 연락처를 GPX 파일로 내보냅니다.';

  @override
  String get settings_gpxExportSuccess => 'GPX 파일이 성공적으로 내보내졌습니다.';

  @override
  String get settings_gpxExportNoContacts => '수출할 연락처가 없습니다.';

  @override
  String get settings_gpxExportNotAvailable => '귀하의 장치/운영체제에서는 지원되지 않습니다.';

  @override
  String get settings_gpxExportError => '데이터 내보내기 과정에서 오류가 발생했습니다.';

  @override
  String get settings_gpxExportRepeatersRoom => '중계 장치 및 서버 위치';

  @override
  String get settings_gpxExportChat => '함께 방문할 장소';

  @override
  String get settings_gpxExportAllContacts => '모든 연락처 위치';

  @override
  String get settings_gpxExportShareText => 'MeshTrax에서 추출한 지도 데이터';

  @override
  String get settings_gpxExportShareSubject => 'MeshTrax GPX 지도 데이터 내보내기';

  @override
  String get snrIndicator_nearByRepeaters => '주변의 중계기';

  @override
  String get channelLoad_title => '이 무전기의 채널 부하';

  @override
  String get channelLoad_measuring => '측정 중, 약 2분...';

  @override
  String channelLoad_figure(int busy, int errors) {
    return '사용 중 $busy% · 오류 $errors%';
  }

  @override
  String channelLoad_minutes(int minutes) {
    return '$minutes분';
  }

  @override
  String get nearbyHelp_tooltip => '이 목록 정보';

  @override
  String get nearbyHelp_intro =>
      '내 무전기가 직접 수신하는 리피터와, 그중 내 신호를 들을 수 있는 리피터입니다. 내 메시지는 이 중 하나를 거쳐 메시로 들어갑니다.';

  @override
  String get nearbyHelp_discoverHead => 'Discover';

  @override
  String get nearbyHelp_discover =>
      '범위 안의 모든 리피터에 응답을 요청합니다. 응답한 리피터는 지금 내 신호를 들을 수 있습니다. 리피터는 2분마다 최대 4번 응답합니다.';

  @override
  String get nearbyHelp_listHead => '목록';

  @override
  String get nearbyHelp_answered => '최근 Discover에 응답함: 내 신호를 듣습니다.';

  @override
  String get nearbyHelp_answeredBefore => '이전 Discover에 응답함, 최근 것에는 응답 안 함.';

  @override
  String get nearbyHelp_heardOnly => '수신만: 내 무전기가 이 리피터를 수신하지만, 응답은 없었습니다.';

  @override
  String get nearbyHelp_shared =>
      '여러 연락처가 함께 쓰는 짧은 코드로 수신했습니다. 기울임꼴 이름은 그중 가장 가까운 것입니다. 행을 탭하면 모두 볼 수 있습니다.';

  @override
  String get nearbyHelp_location => '위치가 알려져 있습니다.';

  @override
  String get nearbyHelp_regions =>
      '이 리피터가 전달하는 지역입니다. 내가 시작한 Discover 뒤에 물어봅니다.';

  @override
  String get nearbyHelp_up =>
      '상향: 이 리피터가 내 신호를 얼마나 잘 들었는지. SNR(dB), 높을수록 좋습니다.';

  @override
  String get nearbyHelp_down => '하향: 내가 이 리피터를 얼마나 잘 듣는지. SNR(dB), 높을수록 좋습니다.';

  @override
  String get nearbyHelp_tap => '리피터를 탭하면 로그인합니다.';

  @override
  String get channelLoad_helpTitle => '채널 부하';

  @override
  String get channelLoad_helpBusy =>
      '\'사용 중\'은 이 무전기에서 채널이 쓰이고 있는 것이 들리는 시간의 비율입니다.';

  @override
  String get channelLoad_helpTick =>
      '막대는 최근 5분을 보여 줍니다. 막대를 가로지르는 눈금은 최근 1시간을 보여 줍니다.';

  @override
  String get channelLoad_helpLimit =>
      '메시의 무전기들은 순서를 기다리지 않으므로, 채널이 가득 차기 훨씬 전부터 패킷이 충돌하기 시작합니다. 25%를 넘으면 메시가 느려집니다. 40%를 넘으면 많은 메시지가 사라집니다.';

  @override
  String get channelLoad_helpErrors =>
      '오류는 이 무전기가 들었지만 읽지 못한 패킷으로, 대부분 충돌이나 약한 신호 때문입니다.';

  @override
  String get channelLoad_helpHere =>
      '이 모든 것은 지금 있는 곳에서 내 무전기가 본 모습입니다. 위치가 중요합니다: 무전기를 옮기면 목록과 부하가 달라집니다. 언덕 위의 리피터는 메시를 더 많이 들으므로 훨씬 더 붐빌 수 있습니다.';

  @override
  String get snrIndicator_lastSeen => '마지막으로 목격';

  @override
  String get contactsSettings_title => '연락처 설정';

  @override
  String get contactsSettings_autoAddTitle => '자동 검색';

  @override
  String get contactsSettings_otherTitle => '다른 연락 관련 설정';

  @override
  String get contactsSettings_autoAddUsersTitle => '자동으로 사용자 추가';

  @override
  String get contactsSettings_autoAddUsersSubtitle =>
      '동반자가 자동으로 발견한 사용자를 추가할 수 있도록 합니다.';

  @override
  String get contactsSettings_autoAddRepeatersTitle => '자동으로 중계기 추가';

  @override
  String get contactsSettings_autoAddRepeatersSubtitle =>
      '애완동물이 발견한 무선 라디오를 자동으로 추가할 수 있도록 설정합니다.';

  @override
  String get contactsSettings_autoAddRoomServersTitle => '자동으로 방 서버 추가';

  @override
  String get contactsSettings_autoAddRoomServersSubtitle =>
      '애완동물이 발견한 방 서버를 자동으로 추가할 수 있도록 설정합니다.';

  @override
  String get contactsSettings_autoAddSensorsTitle => '자동으로 센서 추가';

  @override
  String get contactsSettings_autoAddSensorsSubtitle =>
      '애완동물이 발견한 센서를 자동으로 추가할 수 있도록 설정합니다.';

  @override
  String get contactsSettings_overwriteOldestTitle => '가장 오래된 것을 덮어쓰기';

  @override
  String get contactsSettings_overwriteOldestSubtitle =>
      '연락처 목록이 가득 차면, 가장 오래된 (선호하지 않은) 연락처가 대체됩니다.';

  @override
  String get discoveredContacts_Title => '연락처 찾기';

  @override
  String get discoveredContacts_noMatching => '일치하는 연락처가 없습니다.';

  @override
  String get listFilter_searchHint => '검색...';

  @override
  String get discoveredContacts_searchHint => '발견된 연락처 검색';

  @override
  String get discoveredContacts_contactAdded => '연락처 추가';

  @override
  String get discoveredContacts_addContact => '연락처 추가';

  @override
  String get discoveredContacts_deleteContact => '발견된 연락처 삭제';

  @override
  String get discoveredContacts_deleteContactAll => '발견된 연락처 삭제';

  @override
  String get discoveredContacts_deleteContactAllContent =>
      '정말로 모든 검색된 연락처를 삭제하시겠습니까?';

  @override
  String get chat_sendCooldown => '다시 보내기 전에 잠시 기다려 주시기 바랍니다.';

  @override
  String get chat_notConnected => '무전기에 연결되어 있지 않습니다. 메시지를 보내지 못했습니다.';

  @override
  String get appSettings_jumpToOldestUnread => '가장 오래된, 아직 읽지 않은 항목으로 이동';

  @override
  String get appSettings_jumpToOldestUnreadSubtitle =>
      '새로운 메시지가 없는 채팅을 열 때, 최신 메시지가 아닌 첫 번째 읽지 않은 메시지로 스크롤하세요.';

  @override
  String get appSettings_languageHu => '헝가리';

  @override
  String get appSettings_languageJa => '일본어';

  @override
  String get appSettings_languageKo => '한국어';

  @override
  String get radioStats_screenTitle => '라디오 통계';

  @override
  String get radioStats_notConnected => '라디오 통계를 확인하기 위해 장치에 연결합니다.';

  @override
  String get radioStats_firmwareTooOld =>
      '무선 통계 기능을 사용하려면 v8 또는 그 이상의 호환 펌웨어가 필요합니다.';

  @override
  String get radioStats_waiting => '데이터를 기다리는 중…';

  @override
  String radioStats_noiseFloor(int noiseDbm) {
    return '잡음 수준: $noiseDbm dBm';
  }

  @override
  String radioStats_lastRssi(int rssiDbm) {
    return '마지막 RSSI: $rssiDbm dBm';
  }

  @override
  String radioStats_lastSnr(String snr) {
    return '마지막 SNR: $snr dB';
  }

  @override
  String radioStats_txAir(int seconds) {
    return 'TX 방송 시간 (총): $seconds 초';
  }

  @override
  String radioStats_rxAir(int seconds) {
    return 'RX 사용 시간 (총): $seconds 초';
  }

  @override
  String get radioStats_chartCaption => '최근 샘플의 잡음 수준 (dBm)';

  @override
  String radioStats_stripNoise(int noiseDbm) {
    return '잡음 수준: $noiseDbm dBm';
  }

  @override
  String get radioStats_stripWaiting => '라디오 통계 가져오기…';

  @override
  String get radioStats_settingsTile => '라디오 통계';

  @override
  String get radioStats_settingsSubtitle => '잡음 수준, RSSI, 신호 대 잡음비, 통신 시간';

  @override
  String get translation_title => '번역';

  @override
  String get translation_enableTitle => '번역 기능 활성화';

  @override
  String get translation_enableSubtitle => '입력 메시지를 번역하고, 미리 번역 기능을 제공합니다.';

  @override
  String get translation_composerTitle => '보내기 전에 번역';

  @override
  String get translation_composerSubtitle => '컴포저 번역 아이콘의 기본 상태를 제어합니다.';

  @override
  String get translation_targetLanguage => '목표 언어';

  @override
  String get translation_useAppLanguage => '앱 언어 사용';

  @override
  String get translation_downloadedModelLabel => '다운로드한 모델';

  @override
  String get translation_presetModelLabel => '사전에 설정된 Hugging Face 모델';

  @override
  String get translation_manualUrlLabel => '수동 모델 URL';

  @override
  String get translation_downloadModel => '모델 다운로드';

  @override
  String get translation_downloading => '다운로드 중...';

  @override
  String get translation_working => '업무 중...';

  @override
  String get translation_stop => '멈춰';

  @override
  String get translation_mergingChunks => '다운로드한 파일 조각들을 최종 파일로 병합 중...';

  @override
  String get translation_downloadedModels => '다운로드한 모델';

  @override
  String get translation_deleteModel => '모델 삭제';

  @override
  String get translation_modelDownloaded => '번역 모델이 다운로드되었습니다.';

  @override
  String get translation_downloadStopped => '다운로드 중단됨.';

  @override
  String translation_downloadFailed(String error) {
    return '다운로드 실패: $error';
  }

  @override
  String get translation_enterUrlFirst => '먼저 모델 URL을 입력하세요.';

  @override
  String get scanner_linuxPairingShowPin => 'PIN 보기';

  @override
  String get scanner_linuxPairingHidePin => 'PIN 숨기기';

  @override
  String get scanner_linuxPairingPinTitle => '블루투스 페어링 PIN';

  @override
  String scanner_linuxPairingPinPrompt(String deviceName) {
    return '$deviceName의 PIN을 입력하세요 (해당하는 경우에만 입력).';
  }

  @override
  String get translation_messageTranslation => '메시지 번역';

  @override
  String get translation_translateBeforeSending => '보내기 전에 번역';

  @override
  String get translation_composerEnabledHint => '메시지는 전송하기 전에 번역될 것입니다.';

  @override
  String get translation_composerDisabledHint => '원래 작성된 언어로 메시지를 보내세요.';

  @override
  String translation_translateTo(String language) {
    return '$language 번역';
  }

  @override
  String get translation_translationOptions => '번역 옵션';

  @override
  String get translation_systemLanguage => '시스템 언어';

  @override
  String get routing_title => '경로 설정';

  @override
  String routing_route(String route) {
    return '저장된 경로: $route';
  }

  @override
  String get routing_noRoute => '아직 없음 — 다음 메시지가 플러드로 전송되며 경로를 학습합니다';

  @override
  String get routing_noRoutePathfinder => '아직 없음';

  @override
  String get routing_auto => '자동';

  @override
  String get routing_autoSubtitle => '무전기에 저장된 경로를 사용합니다. 권장.';

  @override
  String get routing_pathfinderOn => 'Pathfinder 켜짐: 학습한 경로를 먼저 시도합니다';

  @override
  String get routing_flood => '항상 플러드';

  @override
  String get routing_floodSubtitle => '모든 메시지가 메시 전체로 전송됩니다';

  @override
  String get routing_custom => '사용자 지정 경로';

  @override
  String get routing_customSubtitle => '리피터를 직접 선택합니다';

  @override
  String get routing_forget => '경로 초기화';

  @override
  String get routing_forgetDone =>
      '경로를 초기화했습니다. 다음 메시지가 플러드로 전송되며 새 경로를 학습합니다.';

  @override
  String get routing_forgetDonePathfinder => '경로를 초기화했습니다.';

  @override
  String get routing_pathfinder => 'Pathfinder가 아는 정보';

  @override
  String get routing_pathfinderSubtitle => '나와 상대의 신호를 듣는 리피터, 학습한 왕복 경로';

  @override
  String get path_direct => '직접 — 리피터 없음';

  @override
  String get path_directSubtitle => '상대가 이 무전기를 직접 들을 수 있을 때만';

  @override
  String get chat_kindFlood => '플러드';

  @override
  String get chat_kindDirect => '직접';

  @override
  String chat_kindRoute(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '홉',
      one: '홉',
    );
    return '경로 ($count$_temp0)';
  }

  @override
  String get chat_statusQueued => '대기 중';

  @override
  String get chat_channelNoSign => '보냄 · 누가 받았는지 알 수 없음';

  @override
  String chat_sentByItsClock(String time) {
    return '보낸 쪽 시계 기준 $time에 보냄';
  }

  @override
  String chat_narrowHashNotice(String name) {
    return '$name님의 무전기는 짧은 리피터 코드(1바이트)를 보냅니다. 상대 무전기가 2바이트 코드를 사용하기 전까지 Pathfinder는 상대에게 가는 경로를 학습할 수 없습니다.';
  }

  @override
  String chat_statusSending(String kind) {
    return '보내는 중 · $kind';
  }

  @override
  String chat_statusRetrying(int attempt, int max, String kind) {
    return '재시도 중 · $kind · $max번 중 $attempt번째';
  }

  @override
  String chat_statusDelivered(String kind, String secs) {
    return '수신됨 · $kind · $secs초';
  }

  @override
  String chat_statusDeliveredAttempt(int attempt, String kind, String secs) {
    return '$attempt번째 시도에 수신됨 · $kind · $secs초';
  }

  @override
  String chat_statusDeliveredLate(String kind, String secs) {
    return '늦게 수신됨 · $kind · $secs초';
  }

  @override
  String chat_statusDeliveredShort(String secs) {
    return '수신됨 · $secs초';
  }

  @override
  String chat_statusFailed(int attempts) {
    String _temp0 = intl.Intl.pluralLogic(
      attempts,
      locale: localeName,
      other: '번',
      one: '번',
    );
    return '$attempts$_temp0 시도 후 실패 · 탭하여 다시 보내기';
  }

  @override
  String get chat_statusFailedShort => '실패 · 탭하여 다시 보내기';

  @override
  String get chat_resending => '다시 전송 중';

  @override
  String get pathfinderHelp_title => 'Pathfinder가 하는 일';

  @override
  String get pathfinderHelp_what =>
      '무전기는 연락처마다 경로를 하나만 기억합니다. 그 경로로 보낸 메시지가 실패하면 MeshTrax가 대신 메시 전체에 플러드로 보냅니다. Pathfinder는 리피터 애드버트, 채널 대화, 다른 사람의 메시지 등 무전기가 듣는 모든 것에 귀를 기울입니다. 이를 바탕으로 어떤 리피터끼리 서로 듣는지, 어떤 리피터가 내 신호를 듣는지, 어떤 리피터가 각 연락처의 신호를 듣는지 보여 주는 지도를 만듭니다.';

  @override
  String get pathfinderHelp_how =>
      '메시지를 보낼 때 Pathfinder는 가장 좋은 경로를 먼저 시도하고, 안 되면 그다음으로 좋은 경로를 시도하며, 플러드는 최후의 수단으로만 사용합니다. 호박색 경로 아이콘은 Pathfinder 경로로 보낸 메시지를 표시합니다.';

  @override
  String get pathfinderHelp_learning =>
      '학습에는 시간이 걸립니다. 새 지도는 아무것도 모르기 때문에 경로를 배울 때까지 처음에는 메시지가 플러드로 전송됩니다. 한곳에서 몇 시간 동안 들은 뒤부터 경로를 제안하기 시작하며, 전달에 성공하든 실패하든 그때마다 더 많이 배웁니다. 첫날에는 큰 기대를 하지 마세요. 새로운 곳으로 이동할 때마다 한동안은 다시 효과가 떨어집니다.';

  @override
  String get pathfinderHelp_discover =>
      '이곳에서 어떤 리피터가 내 신호를 들을 수 있는지 확실하지 않으면, Pathfinder는 짧은 Discover를 한 번 보냅니다(전송에 실패한 뒤에만, 최대 10분에 한 번). GPS가 있는 무전기라면 약 500m 크기의 구역마다 어떤 리피터가 내 신호를 들었는지 이 휴대폰에 기록합니다. 정확한 위치는 기록하지 않습니다.';

  @override
  String get pathfinderHelp_off => 'Pathfinder를 끄면 무전기는 예전과 똑같은 방식으로 경로를 정합니다.';

  @override
  String get pathfinderHelp_dontShowAgain => '다시 보지 않기';

  @override
  String get pathfinderHelp_ok => '알겠습니다';

  @override
  String get settings_pathGraph => 'Pathfinder';

  @override
  String get settings_pathGraphSubtitle =>
      '무전기가 듣는 모든 것에서 경로를 학습하고, DM을 보낼 때 가장 좋은 경로부터 시도합니다. 호박색 경로 아이콘은 Pathfinder 경로로 보낸 메시지를 표시합니다.';

  @override
  String get map_routeAndTrace => '경로 및 추적';

  @override
  String get map_pathfinderTrace => '왕복 추적';

  @override
  String get map_pathfinderTraceSubtitle =>
      '갈 때는 Pathfinder의 최적 경로, 돌아올 때는 최적 복귀 경로';

  @override
  String get map_routeBackMirrored => '아직 알려진 복귀 경로 없음 — 같은 길로 돌아옵니다';

  @override
  String get map_traceHelpTitle => '경로 추적 버튼';

  @override
  String get map_traceHelpCustom => '리피터를 직접 입력하거나 선택합니다.';

  @override
  String get map_traceHelpRun => '탭한 리피터를 따라 한 방향으로 추적을 보냅니다.';

  @override
  String get map_traceHelpThereAndBack => '왕복';

  @override
  String get map_traceHelpThereAndBackSubtitle =>
      '추적을 보낸 뒤, 같은 리피터를 거꾸로 거쳐 돌아오게 합니다.';

  @override
  String get map_traceHelpPathfinder =>
      'Pathfinder가 마지막으로 탭한 두 리피터를 지나는 최적 경로와 나에게 돌아오는 최적 경로를 고릅니다. 그 결과로 Pathfinder는 실제로 작동하는 링크를 배웁니다. 리피터 두 개를 탭해야 합니다.';

  @override
  String get map_traceHelpRemoveLast => '마지막 리피터를 경로에서 뺍니다.';

  @override
  String get map_traceHelpCancel => '추적 만들기를 중단합니다. 리피터를 탭하기 전에 표시됩니다.';

  @override
  String get chat_resendingByRoute => '설정한 경로로 다시 전송 중';

  @override
  String get room_mute => '룸 음소거';

  @override
  String get room_unmute => '룸 음소거 해제';

  @override
  String get room_roleAdmin => '관리자';

  @override
  String get room_roleMember => '멤버';

  @override
  String get room_roleReadOnly => '읽기 전용';

  @override
  String room_clockOff(int minutes) {
    return '룸 시계가 약 $minutes분 어긋나 있습니다 — 메시지 시간이 틀릴 수 있습니다';
  }

  @override
  String get room_fixClock => '시계 맞추기';

  @override
  String get room_clockSyncSent => '룸으로 시계 동기화를 보냈습니다';

  @override
  String get room_readOnlyNotice =>
      '읽기 전용: 룸이 비밀번호를 승인하지 않아 보낸 메시지가 다른 멤버에게 전달되지 않습니다.';

  @override
  String get room_postAnnouncement => '공지 올리기';

  @override
  String get room_postAnnouncementSubtitle => '룸 자체 이름으로 모든 멤버에게 메시지 보내기';

  @override
  String get room_announcementSent => '공지를 올렸습니다';

  @override
  String get room_announcementFailed => '공지 게시에 실패했습니다';

  @override
  String get room_users => '룸 사용자';

  @override
  String get room_usersSubtitle => '관리자 확인 및 역할 설정';

  @override
  String get room_usersAdminsNote =>
      '룸은 관리자만 표시합니다. 룸 비밀번호로 참여한 멤버는 표시되지 않습니다.';

  @override
  String get room_usersLoadFailed => '관리자 목록을 불러오지 못했습니다';

  @override
  String get room_setUserRole => '역할 설정';

  @override
  String get room_removeAccess => '접근 권한 제거';

  @override
  String get room_removeOnlyUnknown => '이 사용자는 연락처에 없어 제거만 가능하고 변경할 수 없습니다.';

  @override
  String get room_roleUpdated => '역할이 변경되었습니다';

  @override
  String get room_roleUpdateFailed => '역할 변경에 실패했습니다';

  @override
  String get room_postsStored => '저장된 게시물';

  @override
  String get room_postsDelivered => '전달된 게시물';

  @override
  String get room_reloadPosts => '최근 게시물 다시 불러오기';

  @override
  String get room_reloadPostsExplain =>
      '룸에 최근 게시물(최대 32개 보관)을 다시 보내 달라고 요청합니다. 룸 비밀번호가 필요합니다. 기존 메시지는 유지됩니다.';

  @override
  String get room_reloadFailed => '무전기에서 룸을 초기화하지 못했습니다';

  @override
  String get companionCli_title => '명령줄';

  @override
  String get companionCli_settingsSubtitle => '이 무전기에 텍스트 명령 입력';

  @override
  String get companionCli_rebooting => '무전기를 다시 시작하는 중…';

  @override
  String get companionCli_cancelled => '취소됨';

  @override
  String get companionCli_poweringOff => '무전기를 끄는 중…';

  @override
  String get companionCli_noReply => '무전기에서 응답이 없습니다. 다시 시도하세요.';

  @override
  String get companionCli_powerOffTitle => '무전기를 끌까요?';

  @override
  String get companionCli_powerOffBody => '버튼을 누르거나 전원을 연결할 때까지 꺼진 상태로 유지됩니다.';

  @override
  String get companionCli_powerOff => '끄기';

  @override
  String get companionCli_quickBoard => '보드';

  @override
  String get companionCli_quickWifiStatus => 'Wi‑Fi 상태';

  @override
  String get companionCli_quickWifiAddress => 'Wi‑Fi 주소';

  @override
  String get companionCli_helpBoard => '보드 제조사와 모델을 표시합니다.';

  @override
  String get companionCli_helpReboot => '무전기를 다시 시작합니다.';

  @override
  String get companionCli_helpPowerOff => '무전기를 끕니다.';

  @override
  String get companionCli_helpSetPin => '블루투스 페어링 PIN을 설정합니다. 다시 시작한 후 적용됩니다.';

  @override
  String get companionCli_helpSetTzOffset =>
      '무전기 자체 화면의 시계에 쓰도록 UTC에 더할 시간을 설정합니다(-12~+14).';

  @override
  String get companionCli_helpSetTx => '송신 출력을 dBm 단위로 설정합니다. 바로 적용됩니다.';

  @override
  String get companionCli_helpSetIntThresh =>
      '간섭 임계값을 dB 단위로 설정합니다. 0이면 간섭 감지를 끕니다.';

  @override
  String get companionCli_helpSetCad =>
      '보내기 전에 다른 무전기의 신호가 있는지 확인합니다(채널 활동 감지).';

  @override
  String get companionCli_helpSetRxGain => 'SX126x 무전기에서 수신 게인을 높입니다.';

  @override
  String get companionCli_helpSetPathHashMode =>
      '경로에서 리피터 하나당 바이트 수: 0 = 1바이트, 1 = 2바이트, 2 = 3바이트.';

  @override
  String get companionCli_helpWifiStatus => '무전기가 Wi‑Fi 네트워크에 연결되어 있는지 표시합니다.';

  @override
  String get companionCli_helpWifiIp => 'Wi‑Fi 네트워크에서 무전기의 주소를 표시합니다.';

  @override
  String get companionCli_helpWifiSsid =>
      'Wi‑Fi 네트워크 이름을 설정합니다. 다시 시작한 후 적용됩니다.';

  @override
  String get companionCli_helpWifiPwd => 'Wi‑Fi 비밀번호를 설정합니다. 다시 시작한 후 적용됩니다.';

  @override
  String get companionCli_helpWifiEnabled =>
      'Wi‑Fi를 켜거나(1) 끕니다(0). 다시 시작한 후 적용됩니다.';

  @override
  String get companionCli_helpWifiClear =>
      '저장된 Wi‑Fi 네트워크를 삭제합니다. 다시 시작한 후 적용됩니다.';

  @override
  String get companionCli_remoteNoReply =>
      '응답이 없습니다. 상대 무전기는 펌웨어 1.18 이상이어야 하며, 내가 명령줄을 사용하도록 허용해야 합니다.';

  @override
  String get companionCli_remoteSentNoAnswer =>
      '보냈습니다. 무전기는 다시 시작이나 전원 끄기에는 응답하지 않습니다.';

  @override
  String companionCli_blocked(String name, String command) {
    return '$name님이 내 무전기의 명령줄을 사용하려고 했습니다: \"$command\". 허용되지 않았습니다.';
  }

  @override
  String companionCli_blockedBody(String command) {
    return '내 무전기의 명령줄을 사용하려고 했습니다: \"$command\". 허용되지 않았습니다.';
  }

  @override
  String get contact_remoteCli => '원격 명령줄 허용';

  @override
  String get contact_remoteCliSubtitle => '이 연락처가 내 무전기에서 명령을 실행할 수 있게 합니다';

  @override
  String contact_remoteCliWarningTitle(String name) {
    return '$name님이 내 무전기를 제어하게 할까요?';
  }

  @override
  String contact_remoteCliWarning(String name) {
    return '$name님이 무전기 설정 변경, Wi‑Fi 비밀번호 확인, 무전기 이름 변경, 다시 시작 및 전원 끄기를 할 수 있게 됩니다. 완전히 신뢰하는 사람에게만 허용하세요.';
  }

  @override
  String get contact_remoteCliAllow => '허용';

  @override
  String get connection_secondApp =>
      '다른 앱이 이 무전기에 연결되어 있습니다. 메시지와 설정이 뒤섞일 수 있습니다. 다른 앱을 닫으세요.';

  @override
  String get wifi_title => 'Wi‑Fi';

  @override
  String get wifi_settingsSubtitle => '네트워크, 비밀번호, 연결';

  @override
  String get wifi_use => 'Wi‑Fi 사용';

  @override
  String get wifi_networkName => '네트워크 이름';

  @override
  String get wifi_password => '비밀번호';

  @override
  String get wifi_passwordUnchanged => '변경 안 함';

  @override
  String get wifi_showPassword => '비밀번호 표시';

  @override
  String get wifi_nameMissing => '네트워크 이름을 입력하세요';

  @override
  String get wifi_nameTooLong => '네트워크 이름이 너무 깁니다(최대 32바이트)';

  @override
  String get wifi_passwordTooLong => '비밀번호가 너무 깁니다(최대 63바이트)';

  @override
  String get wifi_savedRestart => '저장했습니다. Wi‑Fi 변경 사항은 무전기를 다시 시작한 후 적용됩니다.';

  @override
  String get wifi_forget => '네트워크 삭제';

  @override
  String get wifi_forgetConfirm =>
      '이 Wi‑Fi 네트워크를 삭제할까요? 무전기는 다시 시작한 후 Wi‑Fi를 사용하지 않습니다.';

  @override
  String wifi_notAccepted(String reply) {
    return '무전기가 받아들이지 않았습니다: $reply';
  }

  @override
  String get wifi_noReply => '무전기에서 응답이 없습니다. 다시 시도하세요.';

  @override
  String get wifi_restartTitle => '무전기를 다시 시작할까요?';

  @override
  String get wifi_later => '나중에';

  @override
  String get wifi_loadFailed => '무전기에서 Wi‑Fi 설정을 읽지 못했습니다.';

  @override
  String wifi_connectedTo(String address) {
    return '연결됨 · $address';
  }

  @override
  String get wifi_notConnected => 'Wi‑Fi에 연결되지 않음';

  @override
  String wifi_portNote(int port) {
    return '같은 네트워크의 앱은 포트 $port로 연결할 수 있습니다';
  }

  @override
  String get wifi_connectOverWifi => 'Wi‑Fi로 연결';

  @override
  String wifi_connectOverWifiBody(String address, int port) {
    return 'MeshTrax가 이 무전기와 연결을 끊고 $address, 포트 $port가 입력된 TCP 화면을 엽니다. 그 화면에서 \'연결\'을 탭하세요.';
  }

  @override
  String get wifi_noteRestart => '변경 사항은 무전기를 다시 시작한 후 적용됩니다.';

  @override
  String get wifi_noteSecurity =>
      'Wi‑Fi 네트워크에 있는 누구나 포트 5000으로 무전기에 연결할 수 있습니다. 여기에는 비밀번호가 없습니다.';

  @override
  String get wifi_noteBattery =>
      'Wi‑Fi를 켜면 무전기가 절전 상태로 들어가지 않아 배터리가 더 빨리 닳습니다.';

  @override
  String get wifi_noteWrongPassword =>
      '비밀번호가 틀리면 무전기는 몇 초마다 계속 연결을 시도합니다. 블루투스는 계속 작동합니다.';

  @override
  String get room_selfDemoteWarning =>
      '자신의 접근 권한을 변경하려고 합니다. 관리자 역할을 잃으면 룸 자체 콘솔에서만 되돌릴 수 있습니다.';

  @override
  String get scanner_offlineMaps => '오프라인 지도';

  @override
  String get appSettings_offlineMaps => '오프라인 지도';

  @override
  String get appSettings_offlineMapsNone => '다운로드한 지도 없음';

  @override
  String appSettings_offlineMapsRegions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '지역 $count개',
      one: '지역 1개',
    );
    return '$_temp0';
  }

  @override
  String appSettings_offlineMapsChartAreas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '해도 구역 $count개',
      one: '해도 구역 1개',
    );
    return '$_temp0';
  }

  @override
  String appSettings_offlineMapsUpdates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '업데이트 $count개 있음',
      one: '업데이트 1개 있음',
    );
    return '$_temp0';
  }

  @override
  String get appSettings_mapDownloadsWifiOnly => 'Wi‑Fi에서만 다운로드';

  @override
  String get appSettings_mapDownloadsWifiOnlySubtitle =>
      '다운로드는 Wi‑Fi에 연결될 때까지 기다립니다';

  @override
  String get offlineMaps_title => '오프라인 지도';

  @override
  String get offlineMaps_tabMaps => '지도';

  @override
  String get offlineMaps_tabCharts => '해도';

  @override
  String get offlineMaps_chartsNotice => '항해용 아님 · 이유는?';

  @override
  String offlineMaps_chartsSuggested(String coast) {
    return '추천 · $coast';
  }

  @override
  String get offlineMaps_chartsByCoast => '해안별 해도 구역';

  @override
  String offlineMaps_chartsCoastSummary(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '구역 $count개',
      one: '구역 1개',
    );
    return '$_temp0 · $size';
  }

  @override
  String offlineMaps_chartsDownloadedCount(int count) {
    return '$count개 다운로드됨';
  }

  @override
  String offlineMaps_chartsSelectedCount(int count) {
    return '$count개 선택됨';
  }

  @override
  String get offlineMaps_selectAll => '모두 선택';

  @override
  String get offlineMaps_clearSelection => '선택 해제';

  @override
  String offlineMaps_chartsAlsoIn(String coasts) {
    return '$coasts에도 포함';
  }

  @override
  String get offlineMaps_chartsNotAvailable => '아직 사용할 수 없음';

  @override
  String get offlineMaps_chartsHint => 'NOAA 해도는 \'해도\' 탭에서 해안별로 고릅니다.';

  @override
  String offlineMaps_chartsName(String area) {
    return '$area NOAA 해도';
  }

  @override
  String offlineMaps_chartsAreaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '구역 $count개',
      one: '구역 1개',
    );
    return '$_temp0';
  }

  @override
  String get offlineMaps_tabDownloaded => '다운로드됨';

  @override
  String get offlineMaps_refresh => '새 지도 확인';

  @override
  String get offlineMaps_loading => '사용 가능한 지도 불러오는 중…';

  @override
  String get offlineMaps_serverError => '지도 서버에 연결할 수 없습니다';

  @override
  String get offlineMaps_unavailable => '아직 사용할 수 있는 지도가 없습니다';

  @override
  String get offlineMaps_unavailableHint => '나중에 다시 확인하세요.';

  @override
  String get offlineMaps_chartsUnavailable => '아직 사용할 수 있는 NOAA 해도가 없습니다';

  @override
  String offlineMaps_cachedFrom(String date) {
    return '$date 기준 목록 표시 중';
  }

  @override
  String get offlineMaps_needsNewerApp => '최신 지도를 받으려면 MeshTrax를 업데이트하세요.';

  @override
  String get offlineMaps_world => '세계';

  @override
  String get offlineMaps_suggested => '추천';

  @override
  String get offlineMaps_regions => '지역';

  @override
  String offlineMaps_regionsIn(String name) {
    return '$name의 지역';
  }

  @override
  String offlineMaps_inside(int count) {
    return '$count개 포함';
  }

  @override
  String offlineMaps_storageUsed(String size) {
    return '이 기기의 오프라인 지도: $size';
  }

  @override
  String offlineMaps_storageUsedCard(String size) {
    return 'SD 카드의 오프라인 지도: $size';
  }

  @override
  String get offlineMaps_storeOn => '지도 저장 위치';

  @override
  String get offlineMaps_storeOnCard => 'SD 카드';

  @override
  String get offlineMaps_storeOnPhone => '이 휴대폰';

  @override
  String offlineMaps_spaceFree(String size) {
    return '$size 사용 가능';
  }

  @override
  String get offlineMaps_cardNotIn => '휴대폰에 없음';

  @override
  String offlineMaps_moveToCardProgress(String done, String total) {
    return '지도를 SD 카드로 옮기는 중: $done / $total';
  }

  @override
  String offlineMaps_moveToPhoneProgress(String done, String total) {
    return '지도를 이 휴대폰으로 옮기는 중: $done / $total';
  }

  @override
  String get offlineMaps_moveCopied =>
      '지도를 복사했습니다. 옮기기를 마치려면 MeshTrax를 닫았다가 다시 여세요.';

  @override
  String get offlineMaps_moveWaiting =>
      '지도를 복사했습니다. 옮기기를 마치려면 지도 다운로드가 끝나기를 기다리거나 취소한 다음, MeshTrax를 닫았다가 다시 여세요.';

  @override
  String get offlineMaps_moveReopen =>
      '지도를 이 휴대폰에 저장하려면 MeshTrax를 닫았다가 다시 여세요.';

  @override
  String offlineMaps_moveNoRoom(String needed, String free) {
    return '지도를 옮길 공간이 부족합니다: $needed 필요, $free 사용 가능.';
  }

  @override
  String offlineMaps_downloadNoRoom(String needed, String free) {
    return '다운로드할 공간이 부족합니다: $needed 필요, $free 사용 가능.';
  }

  @override
  String offlineMaps_moveFailed(String error) {
    return '지도 옮기기가 중단되었습니다: $error';
  }

  @override
  String get offlineMaps_cardOut =>
      '지도가 든 SD 카드가 휴대폰에 없습니다. 다시 넣고 MeshTrax를 다시 열거나, 지도를 이 휴대폰에 저장하세요.';

  @override
  String get offlineMaps_cardTakenOut =>
      '지도가 든 SD 카드가 빠졌습니다. 다시 넣은 다음 MeshTrax를 닫았다가 다시 여세요.';

  @override
  String get offlineMaps_cardBack =>
      'SD 카드가 다시 들어왔습니다. 카드의 지도를 쓰려면 MeshTrax를 닫았다가 다시 여세요.';

  @override
  String get offlineMaps_downloadsWaitCard =>
      '다운로드 대기 중: 지도가 든 SD 카드가 빠져 있습니다.';

  @override
  String offlineMaps_updates(int count) {
    return '업데이트 ($count)';
  }

  @override
  String offlineMaps_updateAll(String size) {
    return '모두 업데이트 $size';
  }

  @override
  String get offlineMaps_downloading => '다운로드 중';

  @override
  String get offlineMaps_update => '업데이트';

  @override
  String offlineMaps_downloadedOn(String date) {
    return '$date에 다운로드함';
  }

  @override
  String get offlineMaps_updateAvailable => '업데이트 있음';

  @override
  String get offlineMaps_otherFiles => '기타 지도 파일';

  @override
  String get offlineMaps_emptyTitle => '아직 오프라인 지도가 없습니다';

  @override
  String get offlineMaps_emptyBody => '지역을 다운로드하면 인터넷 연결 없이도 지도를 쓸 수 있습니다.';

  @override
  String get offlineMaps_findMaps => '지도 찾기';

  @override
  String offlineMaps_deleteTitle(String name) {
    return '$name을(를) 삭제할까요?';
  }

  @override
  String offlineMaps_deleteBody(String size) {
    return '$size의 공간이 확보됩니다. 나중에 다시 다운로드할 수 있습니다.';
  }

  @override
  String offlineMaps_deleteOtherBody(String size) {
    return '$size가 확보됩니다. 지도 카탈로그에 없으므로 다시 다운로드할 수 없습니다.';
  }

  @override
  String offlineMaps_deleted(String name) {
    return '$name 삭제됨';
  }

  @override
  String offlineMaps_bytesProgress(String done, String total) {
    return '$done / $total';
  }

  @override
  String get offlineMaps_kindMap => '지도';

  @override
  String get offlineMaps_kindMapDetail => 'OpenStreetMap 도로, 탐방로, 지명';

  @override
  String get offlineMaps_kindContours => '등고선';

  @override
  String get offlineMaps_kindContoursDetail => '고도를 나타내는 선, 가시선에도 사용';

  @override
  String get offlineMaps_kindUsgs => 'USGS 지형도';

  @override
  String get offlineMaps_kindUsgsDetail => '탐방로, 하천, 보호구역';

  @override
  String get offlineMaps_kindTerrain => '음영 기복';

  @override
  String get offlineMaps_kindTerrainDetail => '언덕과 산을 지도 아래에 음영으로 표시';

  @override
  String get offlineMaps_kindCharts => 'NOAA 해도';

  @override
  String get offlineMaps_usOnly => '미국만 해당';

  @override
  String offlineMaps_download(String size) {
    return '다운로드 $size';
  }

  @override
  String get offlineMaps_downloadTotal => '다운로드';

  @override
  String offlineMaps_largeDownload(String size) {
    return '용량이 큰 다운로드입니다($size). Wi‑Fi를 사용하고 기기를 충전하면서 받으세요.';
  }

  @override
  String get offlineMaps_waiting => '대기 중…';

  @override
  String get offlineMaps_checking => '다운로드 확인 중…';

  @override
  String get offlineMaps_retrying => '다시 시도하는 중…';

  @override
  String offlineMaps_failed(String error) {
    return '다운로드 실패: $error';
  }

  @override
  String get offlineMaps_pause => '일시 중지';

  @override
  String get offlineMaps_resume => '재개';

  @override
  String get offlineMaps_deleteRegion => '지역 삭제';

  @override
  String get offlineMaps_notInCatalogue => '이 지역에서는 사용할 수 없음';

  @override
  String get offlineMaps_notificationRunning => '다운로드 중';

  @override
  String get offlineMaps_notificationPaused => '다운로드 일시 중지됨';

  @override
  String get offlineMaps_notificationFailed => '다운로드 실패';

  @override
  String get map_notForNavigation => '항해용 아님';

  @override
  String get map_chartsNoticeIntro =>
      'MeshTrax는 NOAA 해도 데이터로 이 해도를 그려, 무전기 주변 바다를 살펴보고 계획을 세우는 데 도움을 줍니다. 공식 해도가 아닙니다. 이 해도를 보고 배를 조종하지 마세요.';

  @override
  String get map_chartsNoticeWhy => '이유:';

  @override
  String get map_chartsNoticeOutOfDate =>
      '정보가 오래됩니다. NOAA는 해도를 계속 수정하지만, 다운로드한 해도는 \'오프라인 지도\'에서 업데이트할 때까지 그대로입니다.';

  @override
  String get map_chartsNoticeLeftOut =>
      '빠진 정보가 있습니다. 많은 해도 기호, 등화 섹터, 주석이 그려지지 않으며, 일부 라벨은 확대해야 보입니다.';

  @override
  String get map_chartsNoticePositions =>
      '위치가 틀리거나 오래되었을 수 있습니다. GPS는 10 m (30 ft) 이상 어긋날 수 있고, 노드는 마지막으로 보고한 위치에 표시될 뿐입니다.';

  @override
  String get map_chartsNoticeNotPlotter => 'MeshTrax는 인증된 차트 플로터가 아닙니다.';

  @override
  String get map_chartsNoticeUse =>
      '항해할 때는 최신 항행통보와 함께 공식 최신 NOAA 해도(종이 해도 또는 인증된 차트 플로터의 NOAA ENC)를 사용하세요.';

  @override
  String get map_downloadForDetail => '자세히 보려면 지역 다운로드';

  @override
  String get map_noCharts => '이곳에는 해도가 없습니다';

  @override
  String get map_myLocation => '내 위치';

  @override
  String get map_zoomIn => '확대';

  @override
  String get map_zoomOut => '축소';

  @override
  String get gps_on => 'GPS 켜짐';

  @override
  String get gps_off => 'GPS 꺼짐';

  @override
  String get gps_noPosition => '아직 위치가 없습니다. 실외에서는 첫 위치를 잡는 데 몇 분 걸릴 수 있습니다.';

  @override
  String get gps_position => '위치';

  @override
  String get gps_altitude => '고도';

  @override
  String get gps_turnOnTitle => 'GPS를 켤까요?';

  @override
  String get gps_turnOnBody => '무전기의 GPS가 꺼져 있습니다. 위치를 잡는 데 몇 분 걸릴 수 있습니다.';

  @override
  String get gps_turnOn => '켜기';

  @override
  String get gps_notNow => '나중에';

  @override
  String get map_zoomInForCharts => '확대하면 해도가 보입니다';

  @override
  String map_downloadRegion(String region, String size) {
    return '$region 다운로드 · $size';
  }

  @override
  String get mapLayers_title => '지도 레이어';

  @override
  String get mapLayers_mapType => '지도 유형';

  @override
  String get mapLayers_standard => '기본';

  @override
  String get mapLayers_usgs => 'USGS 지형도';

  @override
  String get mapLayers_charts => '해도';

  @override
  String get mapLayers_notDownloaded => '다운로드 안 됨';

  @override
  String get mapLayers_details => '지도 세부 정보';

  @override
  String get mapLayers_contours => '등고선';

  @override
  String get mapLayers_hillShading => '음영 기복';

  @override
  String get mapLayers_places => '장소';

  @override
  String get mapLayers_parks => '공원';

  @override
  String get mapLayers_dark => '어두운 지도';

  @override
  String get mapLayers_downloadedAreas => '다운로드한 지역';

  @override
  String get mapLayers_nodes => '노드';

  @override
  String get mapLayers_pins => '핀';

  @override
  String get mapLayers_guessed => '추정 위치';

  @override
  String get mapLayers_moreFilters => '추가 필터';

  @override
  String get mapLayers_moreFiltersDetail => '마지막 수신, 키 접두사, 중복';

  @override
  String get map_legend => '범례';

  @override
  String get scanner_map => '지도';

  @override
  String get structured_openMap => '지도 열기';

  @override
  String get structured_addToCalendar => '캘린더에 추가';

  @override
  String get structured_details => '세부 정보';

  @override
  String get structured_sos => 'SOS';

  @override
  String get structured_event => '이벤트';

  @override
  String get structured_notice => '공지';

  @override
  String get structured_repeaterStatus => '리피터 상태';

  @override
  String get repeaterStatus_stateCritical => '위험';

  @override
  String get repeaterStatus_stateVeryLow => '매우 낮음';

  @override
  String get repeaterStatus_stateLow => '낮음';

  @override
  String get repeaterStatus_stateOk => '정상';

  @override
  String get repeaterStatus_waiting => '광고 대기 중';

  @override
  String get repeaterStatus_unreachable => '연결 불가';

  @override
  String get repeaterStatus_noReading => '측정값 없음';

  @override
  String repeaterStatus_tx(String value) {
    return 'TX $value';
  }

  @override
  String get repeaterStatus_repeatOn => '중계 켜짐';

  @override
  String get repeaterStatus_repeatOff => '중계 꺼짐';

  @override
  String repeaterStatus_minutes(int count) {
    return '$count분';
  }

  @override
  String repeaterStatus_hours(int count) {
    return '$count시간';
  }

  @override
  String repeaterStatus_days(int count) {
    return '$count일';
  }

  @override
  String repeaterStatus_ago(String time) {
    return '$time 전';
  }

  @override
  String repeaterStatus_nextPoll(String time) {
    return '$time 후 다음 확인';
  }

  @override
  String repeaterStatus_missed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '확인 실패 $count회',
    );
    return '$_temp0';
  }

  @override
  String repeaterStatus_was(String state) {
    return '이전: $state';
  }

  @override
  String repeaterStatus_lastStage(String state) {
    return '마지막 단계: $state';
  }

  @override
  String repeaterStatus_for(String name) {
    return '$name용';
  }

  @override
  String repeaterStatus_readingIgnored(String value) {
    return '측정값 $value 무시됨';
  }

  @override
  String repeaterStatus_page(int page, int pages) {
    return '$page/$pages페이지';
  }

  @override
  String get repeaterStatus_dryRun => '시뮬레이션만';

  @override
  String get structured_allDay => '종일';

  @override
  String get structured_calendarFailed => '캘린더를 열 수 없습니다';

  @override
  String get structured_today => '오늘';

  @override
  String get structured_tomorrow => '내일';

  @override
  String structured_inDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count일 후',
      one: '1일 후',
    );
    return '$_temp0';
  }

  @override
  String get structured_past => '지난 일정';

  @override
  String structured_dayOfDays(int day, int total) {
    return '$total일 중 $day일째';
  }

  @override
  String structured_days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count일',
      one: '1일',
    );
    return '$_temp0';
  }

  @override
  String get dialog_eventEndDate => '종료일';

  @override
  String get dialog_eventSameDay => '같은 날';

  @override
  String get structured_map => '지도';

  @override
  String get structured_navigate => '길 안내';

  @override
  String get route_otherApp => '다른 앱에서 열기';

  @override
  String get navigate_otherApp => '다른 앱';

  @override
  String get navigate_showDownload => '다운로드 보기';

  @override
  String get navigate_pickStart => '출발지 선택';

  @override
  String navigate_routingMissing(String region) {
    return '$region의 오프라인 경로가 이 휴대폰에 없습니다.';
  }

  @override
  String navigate_routingSize(String size) {
    return '다운로드 크기는 $size입니다.';
  }

  @override
  String get navigate_noRoutingHere => '이 지역에는 아직 오프라인 경로가 없습니다.';

  @override
  String get navigate_noPosition =>
      'GPS 위치가 없습니다. 지도에서 출발지를 선택하거나 다른 앱을 사용하세요.';

  @override
  String get structured_channel => '채널';

  @override
  String get structured_contact => '연락처';

  @override
  String get structured_room => '룸';

  @override
  String get structured_repeater => '리피터';

  @override
  String get structured_sensor => '센서';

  @override
  String get structured_joinChannel => '채널 참여';

  @override
  String get structured_addContact => '연락처 추가';

  @override
  String get structured_addRoom => '룸 추가';

  @override
  String get structured_addRepeater => '리피터 추가';

  @override
  String get structured_addSensor => '센서 추가';

  @override
  String get structured_open => '채팅 열기';

  @override
  String get structured_added => '추가됨';

  @override
  String get tray_add => '추가';

  @override
  String get tray_myLocation => '내 위치';

  @override
  String get tray_pointOnMap => '지도상의 지점';

  @override
  String get tray_sos => 'SOS';

  @override
  String get tray_event => '이벤트';

  @override
  String get tray_notice => '공지';

  @override
  String get tray_noRadioPosition => '무전기에 아직 위치가 없습니다. 지도에서 선택하세요.';

  @override
  String get location_sendPositionOnly => '위치만';

  @override
  String get location_sendWithMotion => '위치, 진행 방향, 속도, 고도';

  @override
  String get location_time => '일시';

  @override
  String get location_timeNow => '지금';

  @override
  String get location_motionNotKnown => '진행 방향과 속도를 아직 알 수 없습니다';

  @override
  String get add_title => '새 채널 또는 연락처';

  @override
  String get add_or => '또는';

  @override
  String get add_hashtagRow => '해시태그 채널 참여';

  @override
  String get add_hashtagRowHelp => '# 뒤에 이름을 입력하세요';

  @override
  String get add_keyRow => '이름과 키 입력';

  @override
  String get add_keyRowHelp => '채널의 비밀 키 또는 연락처의 공개 키';

  @override
  String get add_name => '이름';

  @override
  String get add_key => '키';

  @override
  String get add_keyInvalid => '채널 키는 32자, 연락처 키는 64자입니다.';

  @override
  String get add_typePerson => '사람';

  @override
  String get add_box => '붙여넣기 또는 입력';

  @override
  String get add_boxHint => 'meshcore:// 링크, <key:type:name>, #해시태그 또는 키';

  @override
  String get add_paste => '붙여넣기';

  @override
  String get add_clipboardEmpty => '붙여넣을 내용이 없습니다.';

  @override
  String get add_unreadableTitle => '아직 추가할 것이 없습니다';

  @override
  String get add_unreadable =>
      '연락처: meshcore:// 링크, <key:type:name>, 연락처 카드 또는 64자 키. 채널: meshcore:// 링크, #해시태그 또는 이름과 함께 32자 비밀 키.';

  @override
  String get add_contactName => '이름 (선택 사항)';

  @override
  String get add_scanInstructions => '연락처 또는 채널 QR 코드를 스캔하세요';

  @override
  String get add_scanUnreadable => '그 QR 코드는 연락처나 채널이 아닙니다.';

  @override
  String get copy_link => '링크 복사';

  @override
  String get copy_asText => '텍스트로 복사';

  @override
  String get share_asText => '텍스트 형식';

  @override
  String get dialog_insert => '삽입';

  @override
  String get dialog_eventTitle => '제목';

  @override
  String get dialog_eventDate => '날짜';

  @override
  String get dialog_eventStart => '시작';

  @override
  String get dialog_eventEnd => '종료';

  @override
  String get dialog_eventNoEnd => '종료 시간 없음';

  @override
  String get dialog_eventPlace => '장소(선택)';

  @override
  String get dialog_pickOnMap => '지도에서 선택';

  @override
  String get dialog_sosTitle => 'SOS 보내기';

  @override
  String get dialog_sosText => '무슨 일이 있었나요?';

  @override
  String get sos_alsoPublic => 'Public에도 보내기';

  @override
  String get sos_alsoPublicHint => '범위 안의 누구나 내용과 위치를 볼 수 있습니다. 한 번만 보냅니다.';

  @override
  String get sos_askingRadio => '무전기에 위치를 묻는 중…';

  @override
  String sos_positionFrom(String time, String age) {
    return '$time의 무전기 위치 ($age)';
  }

  @override
  String sos_positionNotNew(String time, String age) {
    return '새 위치가 없습니다. 마지막으로 알려진 위치: $time ($age).';
  }

  @override
  String get sos_positionAgeUnknown => '마지막으로 알려진 위치입니다(시점 알 수 없음).';

  @override
  String get sos_positionTyped => '직접 입력한 위치: 반복할 때마다 이 위치를 보냅니다.';

  @override
  String get sos_repeats => '취소할 때까지 2분마다 위치와 함께 다시 보내고, \"확인\" 후에는 5분마다 보냅니다.';

  @override
  String get sos_publicOnce => 'Public에서는 한 번만 보냅니다.';

  @override
  String get sos_traxOnly => 'TRAX 모드: TRAX 무전기만 받습니다.';

  @override
  String sos_replacesOther(String chat) {
    return '$chat의 SOS가 취소됩니다.';
  }

  @override
  String get sos_active => 'SOS 활성화됨';

  @override
  String sos_lastSent(String time) {
    return '마지막 전송 $time';
  }

  @override
  String get sos_waitingForRadio => '전송을 위해 무전기를 기다리는 중';

  @override
  String sos_gotItBy(int count, String names) {
    return '확인 ($count): $names';
  }

  @override
  String get sos_noGotIt => '아직 \"확인\"이 없습니다';

  @override
  String get sos_cancel => 'SOS 취소';

  @override
  String sos_cancelBody(String chat) {
    return '$chat의 모두가 \"SOS cancelled\"를 받습니다.';
  }

  @override
  String get sos_keep => 'SOS 유지';

  @override
  String get sos_cancelPending => 'SOS가 취소되었습니다. 무전기가 연결되면 전송됩니다.';

  @override
  String sos_stopped(String time) {
    return 'MeshTrax가 닫혀 SOS가 멈췄습니다. 마지막 전송 $time.';
  }

  @override
  String get sos_sendAgain => '다시 보내기';

  @override
  String get sos_gotIt => '확인';

  @override
  String sos_updated(String time) {
    return '$time 업데이트';
  }

  @override
  String sos_cancelledAt(String time) {
    return '$time 취소됨';
  }

  @override
  String sos_sentAt(String time) {
    return '$time 전송';
  }

  @override
  String sos_activeLastSent(String time) {
    return 'SOS 활성화됨 · 마지막 전송 $time';
  }

  @override
  String get sos_activeWaiting => 'SOS 활성화됨 · 무전기를 기다리는 중';

  @override
  String get sos_stoppedSendAgain => 'SOS가 멈췄습니다 · 다시 보내기';

  @override
  String get sos_cancelledWaiting => 'SOS가 취소되었습니다 · 무전기를 기다리는 중';

  @override
  String get sos_dndStepsSamsung =>
      '설정의 \'방해 금지 모드\'가 열립니다. \'앱 알림\', \'앱 추가\'를 차례로 탭하고 MeshTrax를 선택한 다음 \'SOS 알림\'만 켜세요.';

  @override
  String get sos_dndStepsOther =>
      '설정의 \'SOS 알림\'이 열립니다: \'방해 금지 모드 무시\'를 켜세요. 그곳에 이 스위치가 없으면 \'방해 금지 모드\'를 열어 알림이 허용되는 앱을 찾고, MeshTrax를 추가한 다음 \'SOS 알림\'을 켜세요.';

  @override
  String get notification_sosChannel => 'SOS 알림';

  @override
  String get notification_sosChannelDescription => '나에게 또는 내가 있는 채팅에 보낸 SOS';

  @override
  String notification_sosFrom(String name) {
    return '$name의 SOS';
  }

  @override
  String notification_sosCancelledBy(String name) {
    return '$name이(가) SOS를 취소함';
  }

  @override
  String get notification_mySosChannel => '내 SOS';

  @override
  String get notification_mySosChannelDescription => '활성화된 동안의 내 SOS';

  @override
  String get appSettings_sosAlerts => 'SOS 알림';

  @override
  String get appSettings_sosAlways => 'SOS는 음소거한 채팅이나 메시지 알림이 꺼져 있어도 항상 알립니다.';

  @override
  String get appSettings_sosThroughDnd => '방해 금지 모드에서도 울립니다.';

  @override
  String get appSettings_sosLetThroughDnd =>
      '방해 금지 모드에서는 울리지 않습니다. 탭하여 울리도록 허용하세요.';

  @override
  String get appSettings_sosBlocked => '휴대폰에서 SOS 알림이 꺼져 있습니다. 탭하여 켜세요.';

  @override
  String get appSettings_sosApple =>
      '이 기기에서는 집중 모드와 무음 모드가 여전히 무음으로 만들 수 있습니다.';

  @override
  String get appSettings_sosOff => '알림이 꺼져 있어 SOS 알림도 꺼져 있습니다.';

  @override
  String get dialog_noticeTitle => '공지';

  @override
  String get dialog_noticeText => '모두에게 무엇을 알릴까요?';

  @override
  String get dialog_labelTitle => '지도상의 지점';

  @override
  String get dialog_note => '메모(선택)';

  @override
  String get paste_convertLocation => '지도 링크 같습니다. 위치로 변환할까요?';

  @override
  String get paste_convertEvent => '캘린더 공유 같습니다. 이벤트로 변환할까요?';

  @override
  String get paste_convert => '변환';

  @override
  String get paste_resolveFailed => '링크를 확인할 수 없습니다';

  @override
  String get paste_shortLinkNoPosition =>
      '이 단축 링크에는 위치가 없습니다. 지도 앱에서 열고 좌표를 복사하세요.';

  @override
  String get pinned_dismiss => '닫기';

  @override
  String get tray_gif => 'GIF';

  @override
  String link_joinChannelBody(String name) {
    return '$name 채널에 참여할까요?';
  }

  @override
  String link_addContactBody(String name) {
    return '$name을(를) 연락처에 추가할까요?';
  }

  @override
  String link_alreadyJoined(String name) {
    return '이미 $name에 참여 중입니다';
  }

  @override
  String link_channelJoined(String name) {
    return '$name에 참여했습니다';
  }

  @override
  String get map_pickPositionHint => '지도를 탭해 위치를 선택하세요';

  @override
  String get map_legendMesh => '메시';

  @override
  String get chartLegend_title => '해도 기호';

  @override
  String get chartLegend_sectionBuoys => '부표와 입표';

  @override
  String get chartLegend_sectionLights => '등화';

  @override
  String get chartLegend_sectionHazards => '위험 요소';

  @override
  String get chartLegend_sectionTides => '조석과 조류';

  @override
  String get chartLegend_sectionDepths => '수심과 해저';

  @override
  String get chartLegend_sectionAreas => '구역, 항로, 선';

  @override
  String get chartLegend_sectionLandmarks => '육상 목표물';

  @override
  String get chartLegend_sectionAbbreviations => '약어';

  @override
  String get chartLegend_chartNo1 => '모든 해도 기호: U.S. Chart No. 1';

  @override
  String get chartLegend_portBuoy => '녹색 원통형 부표';

  @override
  String get chartLegend_portBuoyHint => '바다에서 들어올 때 왼쪽에 두고 진행';

  @override
  String get chartLegend_starboardBuoy => '적색 원뿔형 부표';

  @override
  String get chartLegend_starboardBuoyHint => '들어올 때 오른쪽에 두고 진행: 돌아올 때 빨강은 오른쪽';

  @override
  String get chartLegend_junctionBuoy => '가로띠 부표';

  @override
  String get chartLegend_junctionBuoyHint => '수로 분기점: 맨 위 띠의 색 표지로 간주';

  @override
  String get chartLegend_safeWaterBuoy => '빨강·흰색 세로줄';

  @override
  String get chartLegend_safeWaterBuoyHint => '주변이 모두 안전한 수역, 주로 수로 입구에 있음';

  @override
  String get chartLegend_isolatedDangerBuoy => '검정·빨강 가로띠';

  @override
  String get chartLegend_isolatedDangerBuoyHint =>
      '주변이 안전한 수역에 있는 작은 위험물: 가까이 가지 말 것';

  @override
  String get chartLegend_specialBuoy => '노란색 부표';

  @override
  String get chartLegend_specialBuoyHint => '특수 목적, 항행 기준이 아님: 묘박지, 케이블, 조사 등';

  @override
  String get chartLegend_cardinalBuoy => '검정·노랑';

  @override
  String get chartLegend_cardinalBuoyHint =>
      '방위표지: 표지가 가리키는 방위 쪽으로 통과(미국에서는 드묾)';

  @override
  String get chartLegend_mooringBuoy => '계류 부표';

  @override
  String get chartLegend_portBeacon => '녹색 사각형 입표';

  @override
  String get chartLegend_portBeaconHint => '녹색 부표와 같음: 들어올 때 왼쪽에 두고 진행';

  @override
  String get chartLegend_starboardBeacon => '적색 삼각형 입표';

  @override
  String get chartLegend_starboardBeaconHint => '적색 부표와 같음: 들어올 때 오른쪽에 두고 진행';

  @override
  String get chartLegend_otherBeacon => '마름모꼴 입표';

  @override
  String get chartLegend_otherBeaconHint => '정보나 경고 표시, 수로의 좌우를 나타내지 않음';

  @override
  String get chartLegend_beaconTower => '등탑 또는 입표 구조물';

  @override
  String get chartLegend_topmark => '두표';

  @override
  String get chartLegend_topmarkHint => '표지 위의 형상이 의미를 더함';

  @override
  String get chartLegend_light => '등화';

  @override
  String get chartLegend_lightHint => '자홍색 불빛 모양은 등화를 나타내며, 라벨이 빛나는 방식을 알려 줌';

  @override
  String get chartLegend_lightExample => '녹색 섬광, 4초마다';

  @override
  String get chartLegend_lightExampleHint => '등화 라벨: 등질, 색, 주기 순';

  @override
  String get chartLegend_lightFixed => '부동광';

  @override
  String get chartLegend_lightFixedHint => '계속 켜져 있는 빛';

  @override
  String get chartLegend_lightFlashing => '섬광';

  @override
  String get chartLegend_lightFlashingHint => '짧은 빛, 그 사이 더 긴 어둠';

  @override
  String get chartLegend_lightGroup => '군섬광';

  @override
  String get chartLegend_lightGroupHint => '묶음으로 깜박임(여기서는 2회), 그다음 어둠';

  @override
  String get chartLegend_lightComposite => '복합군섬광';

  @override
  String get chartLegend_lightCompositeHint => '2회 깜박인 뒤 1회: 수로 분기점 표시';

  @override
  String get chartLegend_lightQuick => '급섬광';

  @override
  String get chartLegend_lightQuickHint => '1초에 약 1회 깜박임';

  @override
  String get chartLegend_lightIsophase => '등명암광';

  @override
  String get chartLegend_lightIsophaseHint => '밝음과 어둠이 같은 길이';

  @override
  String get chartLegend_lightOcculting => '명암광';

  @override
  String get chartLegend_lightOccultingHint => '켜진 시간이 꺼진 시간보다 김';

  @override
  String get chartLegend_lightMorse => '모스 부호 A';

  @override
  String get chartLegend_lightMorseHint => '짧게, 길게: 안전 수역';

  @override
  String get chartLegend_lightAlternating => '호광';

  @override
  String get chartLegend_lightAlternatingHint => '색이 바뀜';

  @override
  String get chartLegend_lightColours => '흰색, 빨강, 녹색, 노랑';

  @override
  String get chartLegend_lightPeriod => '주기';

  @override
  String get chartLegend_lightPeriodHint => '한 주기에 걸리는 시간(초)';

  @override
  String get chartLegend_rock => '암암';

  @override
  String get chartLegend_rockHint => '항상 물에 잠겨 있지만 얕을 수 있음';

  @override
  String get chartLegend_rockAwash => '세암';

  @override
  String get chartLegend_rockAwashHint => '저조 때 수면 가까이 있음';

  @override
  String get chartLegend_rockCovers => '간출암';

  @override
  String get chartLegend_rockCoversHint => '저조 때 드러나고 고조 때 잠김';

  @override
  String get chartLegend_wreckDangerous => '위험 침선';

  @override
  String get chartLegend_wreckDangerousHint => '배가 부딪힐 만큼 얕음';

  @override
  String get chartLegend_wreck => '침선';

  @override
  String get chartLegend_wreckHint => '수면의 배에는 충분히 깊음, 닻을 내리지 말 것';

  @override
  String get chartLegend_wreckShowing => '일부 노출 침선';

  @override
  String get chartLegend_wreckShowingHint => '일부가 물 위로 드러나 있음';

  @override
  String get chartLegend_obstruction => '장애물';

  @override
  String get chartLegend_obstructionHint => '해저에 있는 물체, 알려진 경우 수심 표시';

  @override
  String get chartLegend_foulGround => '험악지';

  @override
  String get chartLegend_foulGroundHint => '지나가는 것은 안전하지만 닻을 내리거나 저인망을 끌지 말 것';

  @override
  String get chartLegend_hazardArea => '위험 구역 경계';

  @override
  String get chartLegend_hazardAreaHint => '안쪽에 암초, 침선 또는 장애물이 있음';

  @override
  String get chartLegend_pile => '말뚝';

  @override
  String get chartLegend_floodStream => '창조류';

  @override
  String get chartLegend_floodStreamHint => '밀물 때의 조류';

  @override
  String get chartLegend_ebbStream => '낙조류';

  @override
  String get chartLegend_ebbStreamHint => '썰물 때의 조류';

  @override
  String get chartLegend_current => '해류';

  @override
  String get chartLegend_currentHint => '조석과 관계없이 같은 방향으로 흐름';

  @override
  String get chartLegend_rips => '급조 또는 소용돌이';

  @override
  String get chartLegend_ripsHint => '거칠게 소용돌이치는 물';

  @override
  String get chartLegend_breakers => '쇄파';

  @override
  String get chartLegend_breakersHint => '얕은 곳에서 부서지는 파도';

  @override
  String get chartLegend_sounding => '수심';

  @override
  String get chartLegend_soundingHint => '평균 저조 때의 수심';

  @override
  String get chartLegend_depthContour => '등심선';

  @override
  String get chartLegend_depthContourHint => '라벨이 수심을 나타냄';

  @override
  String get chartLegend_drying => '저조 때 드러남';

  @override
  String get chartLegend_dredged => '준설 수로';

  @override
  String get chartLegend_dredgedHint => '표시된 수심으로 유지됨';

  @override
  String get chartLegend_swept => '소해 구역';

  @override
  String get chartLegend_sweptHint => '표시된 수심까지 장애물이 없음을 확인함';

  @override
  String get chartLegend_unsurveyed => '미측량';

  @override
  String get chartLegend_unsurveyedHint => '측정된 수심 없음';

  @override
  String get chartLegend_weed => '해초';

  @override
  String get chartLegend_restricted => '제한 구역';

  @override
  String get chartLegend_restrictedHint => '진입 제한, 짧은 선이 안쪽을 가리킴';

  @override
  String get chartLegend_regulatedLimit => '규제 구역 경계';

  @override
  String get chartLegend_regulatedLimitHint => '묘박지, 케이블 구역, 사격 구역 등: 라벨 참고';

  @override
  String get chartLegend_greyLimit => '토사 투기장, 어장 또는 양식장';

  @override
  String get chartLegend_anchorage => '묘박지';

  @override
  String get chartLegend_anchorBerth => '묘박 위치';

  @override
  String get chartLegend_noAnchoring => '묘박 금지';

  @override
  String get chartLegend_caution => '주의 구역';

  @override
  String get chartLegend_cautionHint => '이곳에서는 특히 주의';

  @override
  String get chartLegend_trafficLane => '통항로';

  @override
  String get chartLegend_trafficLaneHint => '대형 선박 일방통행: 직각으로 횡단';

  @override
  String get chartLegend_separationZone => '분리대';

  @override
  String get chartLegend_separationZoneHint => '통항로 사이: 들어가지 말 것';

  @override
  String get chartLegend_precautionary => '경계 구역';

  @override
  String get chartLegend_precautionaryHint => '선박이 모이는 곳: 주의';

  @override
  String get chartLegend_fairway => '항로';

  @override
  String get chartLegend_fairwayHint => '주요 수로';

  @override
  String get chartLegend_track => '추천 항로';

  @override
  String get chartLegend_ferry => '페리 항로';

  @override
  String get chartLegend_leadingLine => '중시선';

  @override
  String get chartLegend_leadingLineHint => '두 표지를 일직선으로 맞추면 수로를 벗어나지 않음';

  @override
  String get chartLegend_cable => '해저 케이블';

  @override
  String get chartLegend_cableHint => '닻을 내리지 말 것';

  @override
  String get chartLegend_pipeline => '해저 파이프라인';

  @override
  String get chartLegend_pipelineHint => '닻을 내리지 말 것';

  @override
  String get chartLegend_overhead => '가공 케이블';

  @override
  String get chartLegend_overheadHint => '아래 통과 높이는 VC로 표시';

  @override
  String get chartLegend_tower => '탑';

  @override
  String get chartLegend_windTurbine => '풍력 발전기';

  @override
  String get chartLegend_chimney => '굴뚝';

  @override
  String get chartLegend_mast => '마스트 또는 안테나';

  @override
  String get chartLegend_church => '교회 또는 첨탑';

  @override
  String get chartLegend_flagstaff => '깃대';

  @override
  String get chartLegend_dome => '돔';

  @override
  String get chartLegend_landmark => '기타 목표물';

  @override
  String get chartLegend_abbrAnch => '묘박지';

  @override
  String get chartLegend_abbrWk => '침선';

  @override
  String get chartLegend_abbrBr => '쇄파';

  @override
  String get chartLegend_abbrWd => '해초';

  @override
  String get chartLegend_abbrVar => '자기 편차';

  @override
  String get chartLegend_abbrVc => '다리나 케이블 아래의 통과 높이';

  @override
  String get chartLegend_abbrTr => '탑';

  @override
  String get chartLegend_abbrCh => '교회';

  @override
  String get chartLegend_abbrChy => '굴뚝';

  @override
  String get chartLegend_abbrFs => '깃대';

  @override
  String get chartLegend_abbrTk => '탱크';

  @override
  String get chartLegend_abbrRBn => '무선 표지';

  @override
  String get chartLegend_abbrCg => '해안경비대 기지';

  @override
  String get chartLegend_abbrRacon => '레이더 비컨: 레이더에 표시됨';

  @override
  String get chartLegend_abbrFog => '무중 신호: 경적, 종, 징, 호각 또는 사이렌';

  @override
  String get chartLegend_abbrVAis => '가상 항로표지: AIS에서만 표시';

  @override
  String chartLegend_depthRange(String from, String to) {
    return '$from~$to';
  }

  @override
  String chartLegend_depthOver(String depth) {
    return '$depth보다 깊음';
  }

  @override
  String get parkLegend_title => '공원·탐방로 기호';

  @override
  String get parkLegend_campsite => '야영장';

  @override
  String get parkLegend_picnicSite => '피크닉 장소';

  @override
  String get parkLegend_shelter => '대피소';

  @override
  String get parkLegend_toilets => '화장실';

  @override
  String get parkLegend_drinkingWater => '식수';

  @override
  String get parkLegend_parking => '주차장';

  @override
  String get parkLegend_viewpoint => '전망대';

  @override
  String get parkLegend_attraction => '명소';

  @override
  String get parkLegend_gate => '출입문';

  @override
  String get parkLegend_telephone => '전화';

  @override
  String get parkLegend_information => '안내판';

  @override
  String get parkLegend_guidepost => '이정표';

  @override
  String get roadLegend_title => '도로, 탐방로 및 기타 선';

  @override
  String get roadLegend_freeway => '고속도로';

  @override
  String get roadLegend_majorRoad => '주요 간선도로';

  @override
  String get roadLegend_road => '도로';

  @override
  String get roadLegend_track => '비포장도로·임도';

  @override
  String get roadLegend_trail => '탐방로';

  @override
  String get roadLegend_walkway => '보행로·자전거길';

  @override
  String get roadLegend_interstate => '주간 고속도로';

  @override
  String get roadLegend_usRoute => '미국 국도';

  @override
  String get roadLegend_stateRoute => '주 도로';

  @override
  String get roadLegend_autobahn => 'Autobahn (Germany)';

  @override
  String get roadLegend_bundesstrasse => 'Bundesstraße (Germany)';

  @override
  String get roadLegend_railway => '철도';

  @override
  String get roadLegend_stream => '강·하천';

  @override
  String get roadLegend_contour => '등고선';

  @override
  String get roadLegend_park => '공원 경계';

  @override
  String get roadLegend_wilderness => '원생지역·국유림';

  @override
  String get roadLegend_boundary => '주·카운티 경계';

  @override
  String get dialog_noticeExpires => '만료일';

  @override
  String get dialog_noticeNoExpiry => '없음';

  @override
  String get dialog_noticeExpiryRequired => '날짜를 선택하세요(룸에서는 필수)';

  @override
  String get dialog_noticeExpiryTime => '시간';

  @override
  String get dialog_noticeEndOfDay => '하루가 끝날 때';

  @override
  String structured_until(String when) {
    return '$when까지';
  }

  @override
  String get structured_expired => '만료됨';

  @override
  String get structured_announcement => '룸 공지';

  @override
  String structured_locationOf(String name) {
    return '$name님의 위치';
  }

  @override
  String get reaction_searchHint => '이모지 검색';

  @override
  String get reaction_noResults => '이모지를 찾을 수 없습니다';

  @override
  String get share_qrAndLink => 'QR 코드와 링크 공유';

  @override
  String get share_roomTitle => '룸 공유';

  @override
  String get share_contactTitle => '연락처 공유';

  @override
  String get share_roomInstructions =>
      'QR 코드를 스캔해 이 룸을 추가하세요. 로그인하려면 룸 비밀번호가 필요합니다.';

  @override
  String get share_contactInstructions => 'QR 코드를 스캔해 이 연락처를 추가하세요.';

  @override
  String get clearChat_body => '이 기기에서 이 채팅의 메시지를 삭제합니다. 새 메시지는 계속 여기에 도착합니다.';

  @override
  String get clearChat_olderThanDay => '하루 이상 지난 메시지';

  @override
  String get clearChat_olderThanWeek => '일주일 이상 지난 메시지';

  @override
  String get clearChat_olderThanMonth => '한 달 이상 지난 메시지';

  @override
  String get clearChat_everything => '모든 메시지';

  @override
  String get chats_markAllRead => '모두 읽음으로 표시';

  @override
  String chats_markAllReadBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '채팅 $count개를 읽음으로 표시할까요?',
      one: '채팅 1개를 읽음으로 표시할까요?',
    );
    return '$_temp0';
  }

  @override
  String get chats_markRead => '읽음으로 표시';

  @override
  String get chats_nothingUnread => '읽지 않은 메시지가 없습니다';

  @override
  String chats_markShownReadBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '표시된 채팅 $count개를 읽음으로 표시할까요?',
      one: '표시된 채팅 1개를 읽음으로 표시할까요?',
    );
    return '$_temp0';
  }

  @override
  String get chats_filterAll => '전체';

  @override
  String get chats_filterUnread => '읽지 않음';

  @override
  String get chats_filterChannels => '채널';

  @override
  String get chats_filterPeople => '개인';

  @override
  String get chats_filterRooms => '룸';

  @override
  String chats_filterEmpty(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'channels': '채널이 없습니다',
      'people': '개인 채팅이 없습니다',
      'rooms': '룸이 없습니다',
      'other': '채팅이 없습니다',
    });
    return '$_temp0';
  }

  @override
  String chats_filterEmptyUnread(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'channels': '읽지 않은 채널이 없습니다',
      'people': '읽지 않은 개인 채팅이 없습니다',
      'rooms': '읽지 않은 룸이 없습니다',
      'other': '읽지 않은 채팅이 없습니다',
    });
    return '$_temp0';
  }

  @override
  String get chats_filterShowAll => '모두 표시';

  @override
  String get chats_draft => '임시 저장';

  @override
  String get chats_traxLabel => 'TRAX';

  @override
  String get chats_muted => '음소거됨';

  @override
  String get chats_pin => '고정';

  @override
  String get chats_unpin => '고정 해제';

  @override
  String get chats_pinned => '고정됨';

  @override
  String chats_pinLimit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '채팅은 최대 $count개까지 고정할 수 있습니다',
      one: '채팅은 1개만 고정할 수 있습니다',
    );
    return '$_temp0';
  }

  @override
  String get chatIcon_change => '아이콘 변경';

  @override
  String get chatIcon_onlyHere => '이 휴대폰에만 표시';

  @override
  String get chatIcon_emoji => '이모지';

  @override
  String get chatIcon_icons => '아이콘';

  @override
  String get chatIcon_photo => '사진';

  @override
  String get chatIcon_moreEmoji => '이모지 더 보기';

  @override
  String get chatIcon_pickEmoji => '이모지 선택';

  @override
  String get chatIcon_choosePhoto => '사진 선택';

  @override
  String get chatIcon_takePhoto => '사진 찍기';

  @override
  String get chatIcon_remove => '아이콘 제거';

  @override
  String get chatIcon_cropTitle => '이동 및 확대/축소';

  @override
  String get chatIcon_usePhoto => '사진 사용';

  @override
  String get chatIconName_trax => 'MeshTrax';

  @override
  String get chatIconName_tower => '송신탑';

  @override
  String get chatIconName_radio => '무전기';

  @override
  String get chatIconName_test => '테스트';

  @override
  String get chatIconName_signal => '신호';

  @override
  String get chatIconName_bot => '봇';

  @override
  String get chatIconName_sos => 'SOS';

  @override
  String get chatIconName_alert => '경보';

  @override
  String get chatIconName_medical => '의료';

  @override
  String get chatIconName_fire => '화재';

  @override
  String get chatIconName_quake => '지진';

  @override
  String get chatIconName_power => '전력';

  @override
  String get chatIconName_weather => '날씨';

  @override
  String get chatIconName_sun => '해';

  @override
  String get chatIconName_snow => '눈';

  @override
  String get chatIconName_mountain => '산';

  @override
  String get chatIconName_forest => '숲';

  @override
  String get chatIconName_water => '물';

  @override
  String get chatIconName_map => '지도';

  @override
  String get chatIconName_flag => '깃발';

  @override
  String get chatIconName_camp => '캠핑';

  @override
  String get chatIconName_waves => '파도';

  @override
  String get chatIconName_sailing => '요트';

  @override
  String get chatIconName_anchor => '닻';

  @override
  String get chatIconName_hike => '등산';

  @override
  String get chatIconName_vehicle => '차량';

  @override
  String get chatIconName_motorcycle => '오토바이';

  @override
  String get chatIconName_bicycle => '자전거';

  @override
  String get chatIconName_boat => '보트';

  @override
  String get chatIconName_aircraft => '항공기';

  @override
  String get chatIconName_city => '도시';

  @override
  String get chatIconName_home => '집';

  @override
  String get chatIconName_group => '그룹';

  @override
  String get chatIconName_family => '가족';

  @override
  String get chatIconName_heart => '하트';

  @override
  String get chatIconName_star => '별';

  @override
  String get chatIconName_chat => '채팅';

  @override
  String get chatIconName_news => '뉴스';

  @override
  String get chatIconName_event => '이벤트';

  @override
  String get chatIconName_fun => '재미';

  @override
  String get chatIconName_book => '책';

  @override
  String get chatIconName_code => '코드';

  @override
  String get contact_teleBlockedTitle => '무전기 설정에서 차단됨';

  @override
  String contact_teleBlockedBody(String name) {
    return '무전기의 개인정보 설정이 이 정보를 아무와도 공유하지 않아 $name님은 받을 수 없어요. 허용한 연락처가 받을 수 있도록 바꿀까요?';
  }

  @override
  String get contact_teleNotNow => '나중에';

  @override
  String contact_teleRadioDenies(String mode) {
    return '내 무전기가 이 정보를 아무와도 공유하지 않아요 ($mode)';
  }

  @override
  String contact_teleRadioAllowsAll(String mode) {
    return '내 무전기가 이 정보를 모두와 공유해요 ($mode)';
  }

  @override
  String get contact_sharesPosition => '내 위치를 받을 수 있어요';

  @override
  String get pathfinder_meshTitle => '다른 메시인가요?';

  @override
  String pathfinder_meshSwitchBody(String other, String graph) {
    return '연결 후 들은 리피터 대부분이 Pathfinder 지도 ‘$graph’가 아니라 ‘$other’에 있어요. 그 지도로 바꿀까요?';
  }

  @override
  String get pathfinder_meshSwitch => '바꾸기';

  @override
  String get pathfinder_meshKeep => '그대로 두기';

  @override
  String get pathfinder_graphNameTitle => '새 지도 이름';

  @override
  String get pathfinder_graphNameHint => '예: 워싱턴';

  @override
  String get pathfinder_graphCreate => '만들기';

  @override
  String get route_pathPaved => '포장';

  @override
  String get route_pathDirt => '비포장';

  @override
  String get route_pathHiking => '하이킹';

  @override
  String route_minutes(int minutes) {
    return '$minutes분';
  }

  @override
  String route_hoursMinutes(int hours, int minutes) {
    return '$hours시간 $minutes분';
  }

  @override
  String route_to(String destination) {
    return '$destination까지';
  }

  @override
  String get route_clear => '길찾기 종료';

  @override
  String get route_finding => '길을 찾는 중…';

  @override
  String get route_none => '길을 찾지 못했습니다';

  @override
  String route_endsShortPaved(String distance, String destination) {
    return '포장도로가 끝나는 곳까지만 갈 수 있습니다. $destination까지 $distance 남습니다.';
  }

  @override
  String route_endsShortDirt(String distance, String destination) {
    return '도로가 끝나는 곳까지만 갈 수 있습니다. $destination까지 $distance 남습니다.';
  }

  @override
  String route_endsShortHiking(String distance, String destination) {
    return '탐방로가 끝나는 곳까지만 갈 수 있습니다. $destination까지 $distance 남습니다.';
  }

  @override
  String get route_directions => '길 안내';

  @override
  String get route_here => '여기까지 길찾기';

  @override
  String route_destinationNow(String destination) {
    return '현재 목적지: $destination';
  }

  @override
  String route_startNow(String start) {
    return '현재 출발지: $start';
  }

  @override
  String get route_startNowYou => '현재 출발지: 내 위치';

  @override
  String route_from(String start) {
    return '$start에서';
  }

  @override
  String get route_fromYou => '내 위치에서';

  @override
  String get route_useMyPosition => '내 위치 사용';

  @override
  String get route_noHeights => '이 지역의 고도 정보가 없습니다.';

  @override
  String get route_noHeightsHiking => '이 지역의 고도 정보가 없어 소요 시간에 오르막이 반영되지 않습니다.';

  @override
  String get route_options => '길찾기 옵션';

  @override
  String get route_optionsReset => '재설정';

  @override
  String get route_prefer => '선호';

  @override
  String get route_dirtFastest => '최단 시간';

  @override
  String get route_dirtBalanced => '균형';

  @override
  String get route_dirtDirect => '최단 거리';

  @override
  String get route_dirtFastestHelp => '비포장도로는 더 빠를 때만 이용합니다.';

  @override
  String get route_dirtBalancedHelp => '거리를 크게 줄일 수 있으면 비포장도로를 이용합니다.';

  @override
  String get route_dirtDirectHelp => '느린 비포장길을 지나더라도 가장 짧은 길로 갑니다.';

  @override
  String get route_avoid => '피하기';

  @override
  String get route_avoidHighways => '고속도로';

  @override
  String get route_avoidTolls => '유료도로';

  @override
  String get route_avoidFerries => '페리';

  @override
  String get route_hardestTrail => '최대 난이도';

  @override
  String get route_trailT1 => 'T1 하이킹';

  @override
  String get route_trailT2 => 'T2 산악 하이킹';

  @override
  String get route_trailT3 => 'T3 어려운 산악 하이킹';

  @override
  String get route_trailT4 => 'T4 알파인 하이킹';

  @override
  String get route_trailT5 => 'T5 어려운 알파인 하이킹';

  @override
  String get route_trailT6 => 'T6 매우 어려운 알파인 하이킹';

  @override
  String get route_climbs => '오르막';

  @override
  String get route_climbsAvoid => '피하기';

  @override
  String get route_climbsSome => '약간';

  @override
  String get route_climbsAny => '상관없음';

  @override
  String get route_pace => '속도';

  @override
  String get route_paceSlow => '느림';

  @override
  String get route_paceNormal => '보통';

  @override
  String get route_paceFast => '빠름';

  @override
  String get place_nrhp => '미국 국가사적지';

  @override
  String get place_textCredit => '글: Wikipedia, CC BY-SA 4.0';

  @override
  String get place_readOnWikipedia => 'Wikipedia에서 읽기';

  @override
  String place_photoCredit(String author, String licence) {
    return '사진: $author, $licence';
  }

  @override
  String get search_hint => '장소, 주소 또는 좌표 검색';

  @override
  String get search_noPlaces => '장소를 검색하려면 \'관심 지점\'을 다운로드하세요. 좌표는 없어도 검색됩니다.';

  @override
  String get search_noResults => '검색 결과 없음';

  @override
  String search_near(String name) {
    return '$name 근처';
  }

  @override
  String get coordFormat_decimalDegrees => '십진 도';

  @override
  String get coordFormat_degreesMinutes => '도·분';

  @override
  String get coordFormat_dms => '도·분·초';

  @override
  String get coordFormat_utm => 'UTM';

  @override
  String get coordFormat_mgrs => 'MGRS / USNG';

  @override
  String get coordFormat_maidenhead => 'Maidenhead 그리드';

  @override
  String get coordFormat_geohash => 'Geohash';

  @override
  String get poiKind_peak => '봉우리';

  @override
  String get poiKind_volcano => '화산';

  @override
  String get poiKind_saddle => '안부';

  @override
  String get poiKind_pass => '고개';

  @override
  String get poiKind_spring => '샘';

  @override
  String get poiKind_hotSpring => '온천';

  @override
  String get poiKind_waterfall => '폭포';

  @override
  String get poiKind_cave => '동굴';

  @override
  String get poiKind_arch => '자연 아치';

  @override
  String get poiKind_glacier => '빙하';

  @override
  String get poiKind_rock => '바위';

  @override
  String get poiKind_cliff => '절벽';

  @override
  String get poiKind_beach => '해변';

  @override
  String get poiKind_trailhead => '탐방로 입구';

  @override
  String get poiKind_campground => '야영장';

  @override
  String get poiKind_picnicSite => '피크닉 장소';

  @override
  String get poiKind_hut => '산장';

  @override
  String get poiKind_shelter => '대피소';

  @override
  String get poiKind_drinkingWater => '식수';

  @override
  String get poiCaveat_spring => '말라 있거나 안전하지 않을 수 있습니다';

  @override
  String get poiCaveat_drinkingWater => '잠겨 있을 수 있습니다';

  @override
  String get poiKind_toilets => '화장실';

  @override
  String get poiKind_viewpoint => '전망대';

  @override
  String get poiKind_attraction => '명소';

  @override
  String get poiKind_observatory => '천문대';

  @override
  String get poiKind_zoo => '동물원';

  @override
  String get poiKind_themePark => '테마파크';

  @override
  String get poiKind_placeOfWorship => 'Place of worship';

  @override
  String get poiKind_mine => '광산';

  @override
  String get poiKind_mineShaft => '수직갱';

  @override
  String get poiKind_adit => '수평갱';

  @override
  String get poiKind_ghostTown => '유령 마을';

  @override
  String get poiKind_ruins => '폐허';

  @override
  String get poiKind_monument => '기념물';

  @override
  String get poiKind_memorial => '기념비';

  @override
  String get poiKind_fort => '요새';

  @override
  String get poiKind_historic => '사적지';

  @override
  String get poiKind_rangerStation => '레인저 스테이션';

  @override
  String get poiKind_visitorCenter => '방문자 센터';

  @override
  String get poiKind_hospital => '병원';

  @override
  String get poiKind_police => '경찰서';

  @override
  String get poiKind_fireStation => '소방서';

  @override
  String get poiKind_emergencyPhone => '비상 전화';

  @override
  String get poiKind_fuel => '주유소';

  @override
  String get poiKind_restArea => '휴게소';

  @override
  String get poiKind_travelCenter => '대형 휴게소';

  @override
  String get poiKind_museum => '박물관';

  @override
  String get poiKind_city => '도시';

  @override
  String get poiKind_town => '마을';

  @override
  String get poiKind_locality => '지역';

  @override
  String get poiKind_lake => '호수';

  @override
  String get poiKind_river => '하천';

  @override
  String get poiKind_valley => '계곡';

  @override
  String get poiKind_range => '산맥';

  @override
  String get poiKind_trail => '탐방로';

  @override
  String get poiKind_dirtRoad => '비포장도로';

  @override
  String get poiKind_road => '도로';

  @override
  String get poiKind_address => '주소';

  @override
  String get poiKind_place => '장소';

  @override
  String get offlineMaps_kindRouting => '탐방로 길찾기';

  @override
  String get offlineMaps_kindRoutingDetail => '탐방로, 비포장도로, 포장도로 길찾기';

  @override
  String get offlineMaps_kindPoi => '관심 지점';

  @override
  String get offlineMaps_kindPoiDetail => '검색할 수 있는 장소와 Wikipedia 설명';

  @override
  String get offlineMaps_kindAddresses => '주소';

  @override
  String get offlineMaps_kindAddressesDetail => '검색할 수 있는 건물 주소';

  @override
  String get offlineMaps_useDrive => '드라이브 사용';

  @override
  String offlineMaps_onDrive(String name, String date) {
    return '드라이브 $name의 지도($date 기준)';
  }

  @override
  String get offlineMaps_backToInternet => '인터넷으로 돌아가기';

  @override
  String get offlineMaps_keepOpen => '드라이브에서 설치 중입니다. MeshTrax를 열어 두세요.';

  @override
  String get offlineMaps_driveRemoved => '드라이브가 분리되었습니다. 인터넷 지도를 다시 표시합니다.';

  @override
  String get offlineMaps_readingDrive => '드라이브 읽는 중…';

  @override
  String get offlineMaps_noMapsOnDrive =>
      'MeshTrax 지도가 없습니다. 드라이브의 MeshTrax-maps 폴더를 선택하세요.';

  @override
  String offlineMaps_driveError(String error) {
    return '드라이브를 읽을 수 없습니다: $error';
  }

  @override
  String get offlineMaps_stopDriveTitle => '드라이브에서 설치를 중지할까요?';

  @override
  String get offlineMaps_stopDriveBody => '이미 설치된 항목은 이 기기에 남습니다.';

  @override
  String get offlineMaps_stopDrive => '중지';

  @override
  String get offlineMaps_keepInstalling => '계속 설치';

  @override
  String offlineMaps_install(String size) {
    return '$size 설치';
  }

  @override
  String get offlineMaps_installTotal => '설치';

  @override
  String get offlineMaps_routingDriveOlder => '이 기기에 드라이브보다 새로운 경로 데이터가 있습니다.';

  @override
  String get offlineMaps_routingDriveIncomplete =>
      '드라이브의 경로 데이터가 이 기기의 모든 지역을 포함하지 않습니다.';

  @override
  String get offlineMaps_kindWaterRouting => '수상 길찾기';

  @override
  String get offlineMaps_kindWaterRoutingDetail => '물 위 길찾기';

  @override
  String get offlineMaps_waterRoutingWithChart => '물 위 길찾기. 해당 해도도 함께 받습니다.';

  @override
  String get offlineMaps_waterRoutingUpdatesChart =>
      '물 위 길찾기. 해당 해도도 함께 업데이트됩니다.';

  @override
  String get offlineMaps_waterRoutingRebuilding => '새 해도에 맞춰 다시 만드는 중';

  @override
  String get map_search => '검색';

  @override
  String get map_fullScreen => '전체 화면';

  @override
  String get map_leaveFullScreen => '전체 화면 종료';

  @override
  String get map_fullScreenHintBack => '전체 화면을 종료하려면 뒤로 버튼을 누르거나 같은 버튼을 탭하세요.';

  @override
  String get map_fullScreenHintTap => '전체 화면을 종료하려면 같은 버튼을 탭하세요.';

  @override
  String get map_fullScreenHintKey => '전체 화면을 종료하려면 Esc 키를 누르거나 같은 버튼을 클릭하세요.';

  @override
  String get route_fromHere => '여기서 출발';

  @override
  String get route_startSet => '출발지를 설정했습니다. 이제 목적지를 선택하세요.';

  @override
  String get route_noStart => '출발 위치가 없습니다. 지도를 길게 누르고 \'여기서 출발\'을 선택하세요.';

  @override
  String get route_noData => '\'오프라인 지도\'에서 이 지역의 \'탐방로 길찾기\'를 다운로드하세요.';

  @override
  String get route_pin => '지정한 위치';

  @override
  String get water_yourBoat => '내 보트';

  @override
  String get water_yourBoatIntro =>
      '모든 물 위 길찾기는 이 설정을 따릅니다. 나중에 \'길찾기 옵션\'에서 바꿀 수 있습니다.';

  @override
  String water_boatDraft(String draft, String keel) {
    return '흘수 $draft + $keel';
  }

  @override
  String water_boatOffLand(String distance) {
    return '육지에서 $distance';
  }

  @override
  String water_boatMast(String height) {
    return '마스트 $height';
  }

  @override
  String get water_classRestricted => '제한 구역';

  @override
  String get water_classCaution => '주의 구역';

  @override
  String get water_classMilitary => '군사 구역';

  @override
  String get water_classAnchorage => '묘박지';

  @override
  String get water_classDumping => '토사 투기장';

  @override
  String get water_classTrafficLane => '통항로';

  @override
  String get water_classSeparation => '분리대';

  @override
  String get water_classPrecautionary => '경계 구역';

  @override
  String get water_classInshoreTraffic => '연안 통항대';

  @override
  String get water_classMarineFarm => '해상 양식장';

  @override
  String get water_classBridge => '다리';

  @override
  String get water_classCable => '가공 케이블';

  @override
  String get water_classPipe => '가공 파이프';

  @override
  String get water_classConveyor => '컨베이어';

  @override
  String get water_classGate => '수문';

  @override
  String get water_movedLand => '그 지점이 육지이거나 해도 밖입니다';

  @override
  String get water_movedShallow => '그곳은 너무 얕습니다';

  @override
  String get water_movedHazard => '보트가 지나가기에 너무 얕은 위험물 근처입니다';

  @override
  String get water_movedNoEntry => '그곳은 진입 금지입니다';

  @override
  String get water_movedMast => '그곳에 마스트보다 낮은 것이 있습니다';

  @override
  String water_startMoved(String distance, String why) {
    return '선택한 지점에서 $distance 떨어진 곳에서 시작합니다: $why.';
  }

  @override
  String water_endMoved(String distance, String why) {
    return '선택한 지점에서 $distance 떨어진 곳에서 끝납니다: $why.';
  }

  @override
  String water_endsShortDepth(
    String distance,
    String destination,
    String band,
    String draft,
  ) {
    return '$destination까지 $distance 남기고 끝납니다: 해도상 수심 $band. 흘수 $draft까지는 지나갈 수 있습니다.';
  }

  @override
  String water_endsShortTooShallow(
    String distance,
    String destination,
    String band,
  ) {
    return '$destination까지 $distance 남기고 끝납니다: 해도상 수심 $band, 너무 얕아 지나갈 수 없습니다.';
  }

  @override
  String water_endsShortMast(
    String distance,
    String destination,
    String objects,
  ) {
    return '$destination까지 $distance 남기고 끝납니다: $objects이(가) 마스트보다 낮습니다.';
  }

  @override
  String water_endsShortNoWater(String distance, String destination) {
    return '$destination까지 $distance 남기고 끝납니다: 해도상 이어지는 물길이 없습니다.';
  }

  @override
  String water_endsShortTooLong(String distance, String destination) {
    return '$destination까지 $distance 남기고 끝납니다: 한 번의 길찾기로는 너무 깁니다. 나누어 계획하세요.';
  }

  @override
  String water_leastDepth(String depth) {
    return '최소 수심: 해도상 $depth';
  }

  @override
  String water_lowestClearance(String height) {
    return '최저 통과 높이 $height';
  }

  @override
  String water_lowestClearanceUnder(String height, String name) {
    return '최저 통과 높이 $height, $name';
  }

  @override
  String water_shallower(String depth) {
    return '$depth보다 얕음';
  }

  @override
  String get water_poorSurvey => '측량 불충분';

  @override
  String get water_needsOpening => '다리를 열어야 함';

  @override
  String get water_magneticModelOld => '방위는 2030년까지 유효한 자기 모델 기준';

  @override
  String water_couldntKeep(String distance) {
    return '육지에서 $distance 이내';
  }

  @override
  String get water_onTheWay => '가는 길에 있는 것';

  @override
  String water_stretch(String length, String from) {
    return '$length, $from 지점부터';
  }

  @override
  String get water_speed => '속도';

  @override
  String get water_draft => '흘수';

  @override
  String get water_underKeel => '용골 아래 여유';

  @override
  String get water_preferDepth => '선호 수심';

  @override
  String get water_none => '없음';

  @override
  String get water_mastHeight => '마스트 높이';

  @override
  String get water_offLand => '육지와의 거리';

  @override
  String get water_avoidLanes => '통항로';

  @override
  String get water_avoidSecurity => '보안 구역';

  @override
  String get water_avoidOpening => '개폐식 다리';

  @override
  String get water_notForNavigation => '항해용 아님';

  @override
  String get water_noData => '\'오프라인 지도\'에서 이 해도 구역의 \'수상 길찾기\'를 다운로드하세요.';

  @override
  String water_routingMissing(String area) {
    return '$area의 수상 길찾기가 이 휴대폰에 없습니다.';
  }

  @override
  String get route_onLand => '육지로 길찾기';

  @override
  String get route_onWater => '물 위로 길찾기';

  @override
  String get water_noTiles => '이곳에는 수상 길찾기가 없습니다';

  @override
  String get water_mixedBuilds =>
      '\'오프라인 지도\'에서 수상 길찾기를 업데이트하세요: 구역마다 버전이 다릅니다.';

  @override
  String get water_noWater => '이곳에는 보트가 다닐 수 있는 물길이 없습니다';

  @override
  String water_unchartedSpans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '해도에 통과 높이가 없는 $count곳 아래를 지남',
    );
    return '$_temp0';
  }

  @override
  String get appSettings_coordinateFormat => '좌표 형식';

  @override
  String get map_copyPosition => '위치 복사';

  @override
  String get sheet_copyKey => '키 복사';

  @override
  String get poiKind_park => '공원';

  @override
  String get poiKind_protectedArea => '보호구역';

  @override
  String get common_more => '더보기';

  @override
  String get common_less => '접기';

  @override
  String get locationSharing_noPosition => '무전기에 아직 위치가 없어서 아무도 볼 수 없어요';

  @override
  String get locationSharing_adverts => '광고에 위치 포함';

  @override
  String get dialog_positionHint => '좌표나 지도 링크를 붙여 넣으세요';

  @override
  String get dialog_positionUnreadable => '여기서 위치를 읽을 수 없어요';

  @override
  String get locationSharing_share => '내 위치 공유';

  @override
  String get chats_advertise => '광고';

  @override
  String get tray_drawing => '그림';

  @override
  String get drawing_tabDraw => '그리기';

  @override
  String get drawing_tabPaste => '붙여넣기';

  @override
  String get drawing_toolPen => '펜';

  @override
  String get drawing_toolLine => '직선';

  @override
  String get drawing_toolRect => '사각형';

  @override
  String get drawing_toolCircle => '원';

  @override
  String get drawing_toolEllipse => '타원';

  @override
  String get drawing_toolArrow => '화살표';

  @override
  String get drawing_undo => '실행 취소';

  @override
  String get drawing_caption => '캡션';

  @override
  String get drawing_captionHint => '선택 사항이며 그림 아래에 표시됩니다';

  @override
  String drawing_bytes(int used, int max) {
    return '$used / $max바이트';
  }

  @override
  String drawing_points(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '점 $count개',
      one: '점 1개',
    );
    return '$_temp0';
  }

  @override
  String get drawing_keptAll => '그린 점이 모두 유지됩니다.';

  @override
  String drawing_simplified(String percent) {
    return '단순화됨: 선의 오차는 그림 크기의 $percent% 이내입니다.';
  }

  @override
  String get drawing_tooDetailed =>
      '단순화해도 메시지 하나에 담기에는 너무 복잡합니다. 획 하나를 실행 취소하거나, 바이트가 훨씬 적게 드는 도형을 사용하세요.';

  @override
  String get drawing_empty => '손가락으로 그리거나 도형을 선택하세요.';

  @override
  String get drawing_pasteHint =>
      'SVG 파일이나 M10 10h80v80H10z 같은 패스 데이터를 붙여 넣으세요';

  @override
  String get drawing_pasteUse => '이 SVG 사용';

  @override
  String get drawing_pasteNote =>
      '색상과 채우기는 전달되지 않습니다. 선으로만 보내지며 받는 사람의 펜 색상으로 표시됩니다.';

  @override
  String get drawing_pasteEmpty => '먼저 SVG나 패스 데이터를 붙여 넣으세요.';

  @override
  String get drawing_pasteTooBig => '너무 크거나 복잡해서 읽을 수 없습니다. 더 작은 SVG를 붙여 넣으세요.';

  @override
  String get drawing_pasteUnreadable => '앱에서 읽을 수 있는 SVG가 아닙니다.';

  @override
  String get drawing_pasteNothing => '이 SVG에는 보이는 요소가 없어 그릴 것이 없습니다.';

  @override
  String get drawing_copySvg => 'SVG 복사';

  @override
  String get appSettings_drawings => '그림';

  @override
  String get appSettings_drawingsSubtitle => 'SVG로 주고받는 그림과 이 기기에서 보이는 모습';

  @override
  String get drawingSettings_show => '그림 표시';

  @override
  String get drawingSettings_showSubtitle => '끄면 대신 SVG 코드를 표시합니다';

  @override
  String get drawingSettings_penColor => '펜 색상';

  @override
  String get drawingSettings_colorCode => '색상 코드';

  @override
  String get drawingSettings_lineWidth => '선 두께';

  @override
  String get drawingSettings_glow => '글로우';

  @override
  String get drawingSettings_scanlines => '스캔라인';

  @override
  String get drawing_toolRoute => '길';

  @override
  String get drawing_toolX => 'X 표시';

  @override
  String get drawing_routeHint => '탭해 점을 추가하세요. 끝내려면 마지막 점을 다시 탭하세요.';

  @override
  String get drawing_mapNone => '지도 없음';

  @override
  String get drawing_mapUsgs => 'USGS';

  @override
  String get drawing_drawHere => '여기에 그리기';

  @override
  String get drawing_moveMap => '지도 이동';

  @override
  String get drawing_mapHint =>
      '지도를 움직이고 확대/축소해 원하는 곳을 찾은 다음 \'여기에 그리기\'를 탭하세요.';

  @override
  String drawing_mapAcross(String map, String distance) {
    return '$map, 가로 $distance';
  }

  @override
  String get drawing_mapNotDownloaded => '이 지역은 다운로드되지 않았습니다';

  @override
  String get listFilter_hopsAway => '홉 수';

  @override
  String get listFilter_lastHeard => '마지막 수신';

  @override
  String get listFilter_heardAnyTime => '전체 기간';

  @override
  String get listFilter_heardHour => '지난 시간';

  @override
  String get listFilter_heardTwoDays => '최근 48시간';

  @override
  String get listFilter_heardWeek => '최근 7일';

  @override
  String settings_radioFirmware(String version) {
    return '무전기 펌웨어 $version';
  }

  @override
  String get settings_locationTapMap => '지도를 탭하여 위치를 정하거나 숫자를 입력하세요.';

  @override
  String get settings_locationGpsNote =>
      'GPS가 켜져 있으면 위치를 잡는 즉시 무전기가 이 위치를 바꿉니다.';

  @override
  String get settings_gpsSleep => 'GPS 절전';

  @override
  String get settings_gpsSleepAlwaysOn => '항상 켜짐';

  @override
  String settings_gpsSleepMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count분마다 켜짐',
      one: '1분마다 켜짐',
    );
    return '$_temp0';
  }

  @override
  String settings_gpsSleepHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count시간마다 켜짐',
      one: '1시간마다 켜짐',
    );
    return '$_temp0';
  }

  @override
  String get settings_gpsSleepNote => '전력을 아낍니다. 위치가 그만큼 오래되었을 수 있습니다.';

  @override
  String get settings_gpsSleepFailed => '무전기가 GPS 절전 설정을 바꾸지 않았습니다';

  @override
  String get settings_gpsSleepTrax => 'TRAX를 나갈 때까지 TRAX가 켜 둡니다';

  @override
  String contacts_hopsAway(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count홉',
      zero: '직접',
    );
    return '$_temp0';
  }

  @override
  String get los_lineOfSight => '가시선';

  @override
  String get los_reachFromMe => '내 위치의 전파 도달 범위';

  @override
  String get los_lineFromMe => '내 위치에서의 가시선';

  @override
  String get los_reachFromHere => '여기서의 전파 도달 범위';

  @override
  String los_reachFrom(String name) {
    return '$name의 전파 도달 범위';
  }

  @override
  String get los_reach => '전파 도달 범위';

  @override
  String get los_clear => '양호';

  @override
  String get los_marginal => '아슬아슬';

  @override
  String get los_blocked => '막힘';

  @override
  String get los_cantTell => '알 수 없음';

  @override
  String get los_checking => '확인 중…';

  @override
  String get los_failed => '여기서는 가시선을 계산할 수 없습니다.';

  @override
  String get los_pickTarget => '지도에서 사람이나 장소를 탭하세요.';

  @override
  String get los_noPosition => '아직 내 위치를 모릅니다. 지도를 탭하면 그곳에서 시작합니다.';

  @override
  String get los_nothingInWay => '가로막는 것이 없습니다.';

  @override
  String los_groundAbove(String distance, String height) {
    return '나에게서 $distance 떨어진 지면이 선보다 $height 높습니다.';
  }

  @override
  String los_groundAboveStart(String distance, String height) {
    return '시작점에서 $distance 떨어진 지면이 선보다 $height 높습니다.';
  }

  @override
  String los_groundWithin(String distance, String height) {
    return '나에게서 $distance 떨어진 지면과 선 사이가 $height밖에 되지 않습니다.';
  }

  @override
  String los_groundWithinStart(String distance, String height) {
    return '시작점에서 $distance 떨어진 지면과 선 사이가 $height밖에 되지 않습니다.';
  }

  @override
  String get los_higherHelps => '더 높은 곳이나 더 높은 안테나가 도움이 됩니다.';

  @override
  String los_noContours(String length) {
    return '이 선의 $length 구간에 등고선이 없습니다.';
  }

  @override
  String los_noContoursIn(String length, String regions) {
    return '이 선의 $length 구간에 등고선이 없습니다($regions).';
  }

  @override
  String get los_noContoursArea => '이 지역 일부에 등고선이 없습니다.';

  @override
  String los_noContoursAreaIn(String regions) {
    return '이 지역 일부에 등고선이 없습니다($regions).';
  }

  @override
  String get los_noHeightData => '이 지역에는 아직 높이 데이터가 없습니다.';

  @override
  String los_downloadContours(String regions, String size) {
    return '$regions 등고선 다운로드($size)';
  }

  @override
  String get los_downloadBeforeTrip => '여행 전에 이곳의 등고선을 다운로드하세요(인터넷 필요).';

  @override
  String get los_spotBelowLowest => '해수면 아래라 높이를 알 수 없습니다.';

  @override
  String los_nameBelowLowest(String name) {
    return '$name의 위치가 해수면 아래라 높이를 알 수 없습니다.';
  }

  @override
  String get los_youBelowLowest =>
      '내 위치가 해수면 아래라 높이를 알 수 없습니다. GPS가 켜져 있으면 무전기 고도를 사용합니다.';

  @override
  String get los_noLinesNear => '이쪽 끝 근처에 등고선이 없어 높이를 알 수 없습니다.';

  @override
  String get los_from => '출발';

  @override
  String get los_to => '도착';

  @override
  String get los_thisRadio => '이 무전기';

  @override
  String get los_me => '나';

  @override
  String los_meAgo(String age) {
    return '나, $age';
  }

  @override
  String get los_meByHand => '나, 직접 설정한 위치';

  @override
  String get los_meNotYetGps => '나, 아직 GPS로 위치가 업데이트되지 않음';

  @override
  String los_nameAgo(String name, String age) {
    return '$name, $age';
  }

  @override
  String get los_antenna => '안테나';

  @override
  String get los_handHeld => '휴대용';

  @override
  String get los_vehicle => '차량';

  @override
  String get los_raised => '높게 설치';

  @override
  String get los_raisedTitle => '높게 설치한 안테나';

  @override
  String get los_raisedLabel => '지면에서의 높이';

  @override
  String get los_terrainOnly => '등고선 기준 지형만 반영합니다.';

  @override
  String los_credits(String credits) {
    return '높이: $credits';
  }

  @override
  String get los_aboutTitle => '가시선 정보';

  @override
  String get los_helpBody =>
      '결과는 다운로드한 등고선에서 읽은 지형만으로 계산합니다. 나무, 건물, 사람, 전선, 다른 안테나는 고려하지 않으며, 산꼭대기는 그려진 것보다 최대 등고선 한 칸만큼 더 높을 수 있습니다.\n\n\'양호\'는 지형이 가로막지 않는다는 뜻입니다. 메시지가 전달된다는 보장은 아닙니다. \'아슬아슬\'은 지형이 선에 가깝게 다가온다는 뜻입니다. \'막힘\'은 지형이 가로막는다는 뜻입니다. 낮은 능선 하나 정도는 메시지가 넘어갈 수도 있지만 기대하지 마세요.\n\n믿고 쓰기 전에 내 무전기로 현장에서 직접 시험해 보세요.';

  @override
  String los_reachShaded(String distance) {
    return '색칠된 곳: 휴대용 무전기까지 지형이 가로막지 않습니다(최대 $distance).';
  }

  @override
  String get los_reachUnknownPart => '계산할 수 없는 지형(해수면 아래)은 색칠되지 않습니다.';

  @override
  String get los_reachTapHint => '지도나 이름을 탭하면 그곳까지의 가시선을 볼 수 있습니다.';

  @override
  String get los_positionGuessed => '추정 위치';

  @override
  String los_positionGuessedVia(String names) {
    return '추정 위치($names 경유)';
  }

  @override
  String los_lookFurther(String distance) {
    return '더 멀리 보기($distance)';
  }

  @override
  String los_nobodyWithin(String distance) {
    return '$distance 이내에 위치가 알려진 사람이 없습니다.';
  }

  @override
  String get offlineMaps_losContours => '가시선용 등고선';

  @override
  String get contacts_deleteComesBack =>
      '라디오가 이 종류의 연락처를 자동으로 저장하므로, 다음에 수신될 때 다시 나타납니다.';

  @override
  String get tray_contact => '연락처';

  @override
  String get shareContact_title => '연락처 공유';

  @override
  String get shareContact_myContact => '내 연락처';

  @override
  String get regions_title => '지역';

  @override
  String get regions_settingsSubtitle => '채널 메시지를 한 지역 안에 두기';

  @override
  String get regions_intro =>
      '지역은 채널의 메시지를 한 지역을 맡은 리피터에만 머물게 합니다. 그 지역을 모르는 리피터는 메시지를 전달하지 않으므로, 내 지역 리피터가 쓰는 이름을 사용하세요.';

  @override
  String get regions_yourRegions => '내 지역';

  @override
  String get regions_empty => '아직 지역이 없습니다. 내 지역 리피터가 쓰는 이름을 추가하세요.';

  @override
  String get regions_add => '지역 추가';

  @override
  String get regions_nameLabel => '지역 이름';

  @override
  String get regions_nameHelp => '대소문자를 구분합니다: SF와 sf는 서로 다른 지역입니다.';

  @override
  String get regions_nameBadCharacter => '공백, 마침표, 쉼표와 대부분의 문장 부호는 쓸 수 없습니다.';

  @override
  String get regions_nameTooLong => '너무 깁니다: 최대 30바이트입니다.';

  @override
  String get regions_nameExists => '이미 목록에 있습니다.';

  @override
  String regions_usedBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '채널 $count개가 사용 중',
      zero: '사용하는 채널 없음',
    );
    return '$_temp0';
  }

  @override
  String regions_deleteTitle(String name) {
    return '$name을(를) 삭제할까요?';
  }

  @override
  String regions_deleteInUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '채널 $count개가 이 지역을 사용합니다. 지역 없음으로 돌아갑니다.',
    );
    return '$_temp0';
  }

  @override
  String get regions_radioDefault => '무전기 기본 지역';

  @override
  String get regions_radioDefaultHelp =>
      '무전기에 저장됩니다. 자체 지역이 없는 채널, 개인 메시지, 광고가 어느 앱에서든 이를 사용합니다.';

  @override
  String get regions_none => '없음';

  @override
  String get regions_radioNoAnswer => '무전기가 변경을 받아들이지 않았습니다. 다시 시도하세요.';

  @override
  String get regions_inQr => '채널 QR 코드에 지역 넣기';

  @override
  String get regions_inQrSubtitle =>
      '켜면 채널의 QR 코드에 지역이 들어가고, 스캔한 코드의 지역이 설정됩니다.';

  @override
  String get regions_unsupported => '이 무전기의 펌웨어는 지역을 쓰기에 너무 오래되었습니다.';

  @override
  String get channelRegion_title => '지역';

  @override
  String channelRegion_noneWithDefault(String name) {
    return '없음 (무전기 기본: $name)';
  }

  @override
  String get channelRegion_everywhere => '어디서나 (지역 없음)';

  @override
  String get channelRegion_help => '이 채널의 메시지는 그 지역을 아는 리피터로만 전달됩니다.';

  @override
  String get channelRegion_manage => '지역 관리';

  @override
  String channelRegion_qrLine(String name) {
    return '지역: $name';
  }

  @override
  String get repeaterRegions_subtitle => '이 리피터가 전달하는 지역';

  @override
  String get repeaterRegions_reading => '리피터의 지역을 읽는 중…';

  @override
  String get repeaterRegions_tooOld =>
      '이 리피터의 펌웨어가 너무 오래되어 여기서 지역을 관리할 수 없습니다. 1.15 이상이 필요합니다.';

  @override
  String get repeaterRegions_noAnswer => '리피터가 응답하지 않았습니다. 다시 시도하세요.';

  @override
  String get repeaterRegions_noRegion => '지역 없는 메시지 반복';

  @override
  String get repeaterRegions_noRegionHelp =>
      '대부분은 지역 없이 보냅니다. 끄면 이 리피터는 그 메시지를 더 이상 전달하지 않습니다.';

  @override
  String get repeaterRegions_noRegionOffTitle => '지역 없는 메시지 반복을 멈출까요?';

  @override
  String get repeaterRegions_noRegionOffBody =>
      '지역을 쓰지 않는 주변 사람은 더 이상 이 리피터로 반복되지 않습니다.';

  @override
  String get repeaterRegions_turnOff => '끄기';

  @override
  String get repeaterRegions_own => '리피터 자체 지역';

  @override
  String get repeaterRegions_ownHelp =>
      '리피터의 광고에 쓰이고, 요청이 어느 지역으로 왔는지 모를 때 응답에도 쓰입니다.';

  @override
  String get repeaterRegions_onRepeater => '이 리피터의 지역';

  @override
  String get repeaterRegions_empty =>
      '아직 지역이 없습니다. 지역이 있는 메시지는 그 지역이 추가되어야 여기서 반복됩니다.';

  @override
  String get repeaterRegions_mayBeIncomplete =>
      '리피터의 목록이 길어 응답이 잘렸으므로 여기에 빠진 지역이 있을 수 있습니다.';

  @override
  String get repeaterRegions_repeated => '반복함';

  @override
  String get repeaterRegions_notRepeated => '반복 안 함';

  @override
  String repeaterRegions_removeTitle(String name) {
    return '$name을(를) 리피터에서 제거할까요?';
  }

  @override
  String get repeaterRegions_hasChildren =>
      '리피터에 아직 이 지역 아래의 지역이 있습니다. 먼저 그 지역들을 제거하세요.';

  @override
  String repeaterRegions_refused(String reply) {
    return '리피터 응답: $reply';
  }

  @override
  String get repeaterRegions_fromYours => '내 지역에서';

  @override
  String get repeaterRegions_alreadyThere => '이미 이 리피터에 있습니다.';

  @override
  String channelRegion_qrInclude(String name) {
    return '지역 $name 포함';
  }

  @override
  String get channelRegion_nearbyOption => '근처만 (리피터 없음)';

  @override
  String get channelRegion_nearby => '근처만';

  @override
  String get channelRegion_nearbyHelp =>
      '범위 안의 무전기만 받습니다. 한 번만 보내고 다시 시도하지 않습니다.';

  @override
  String get channelRegion_nearbyTrip => '이 채널의 TRAX 보고는 다른 무전기가 전달하지 않습니다.';

  @override
  String nearbyRegions_withPlain(String names) {
    return '지역: $names, 그리고 지역 없는 메시지';
  }

  @override
  String nearbyRegions_only(String names) {
    return '지역: $names만, 지역 없는 메시지는 아님';
  }

  @override
  String get nearbyRegions_noneButPlain => '지역 없음';

  @override
  String get nearbyRegions_nothing => '아무것도 반복 안 함: 지역도, 지역 없는 메시지도';

  @override
  String nearbyRegions_old(String line, String ago) {
    return '$line · $ago 전';
  }

  @override
  String channelRegion_carriers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '근처 리피터 $count개',
    );
    return '$_temp0';
  }

  @override
  String get channelRegion_noCarrier => '이 지역을 전달하는 근처 리피터가 없습니다';

  @override
  String get regions_heardNearby => '근처 리피터에게서 들음';

  @override
  String regions_nearbySpelling(String name) {
    return '근처 리피터는 $name(으)로 씁니다';
  }

  @override
  String get regions_useSpelling => '사용';

  @override
  String channelPath_regionUnknown(String code) {
    return '모르는 지역 (코드 $code)';
  }

  @override
  String chat_channelNoSignRegion(String region) {
    return '$region에서 보냄 · 누가 받았는지 알 수 없음. $region을(를) 모르는 리피터는 버립니다.';
  }

  @override
  String get myLocation_title => '내 위치';

  @override
  String get myLocation_onlyYou => '나만';

  @override
  String get myLocation_people => '내가 고른 사람이 물어볼 수 있음';

  @override
  String get myLocation_everyone => '무전기에 저장된 모든 사람이 물어볼 수 있음';

  @override
  String get myLocation_adverts => '내 광고에 포함';

  @override
  String get myLocation_gpsNoFix => 'GPS 켜짐, 아직 위치 없음';

  @override
  String get myLocation_radioGps => '무전기 GPS';

  @override
  String myLocation_fix(String ago, String position) {
    return '$ago 전에 잡은 위치 · $position';
  }

  @override
  String get myLocation_noFix => '아직 위치를 잡지 못했습니다.';

  @override
  String get myLocation_offSaves => '끄면 배터리를 아낍니다.';

  @override
  String myLocation_lastFix(String time) {
    return '마지막으로 잡은 위치: $time.';
  }

  @override
  String get myLocation_inAdverts => '내 광고에 포함';

  @override
  String get myLocation_advertsHint => '내 무전기를 수신하는 누구나';

  @override
  String get myLocation_advertsInfo =>
      '광고는 수신하는 누구에게나 내 위치를 전합니다: GPS로 잡은 위치, 또는 GPS가 꺼져 있으면 마지막으로 잡은 위치나 직접 입력한 위치입니다. 광고는 내가 보낼 때나 TRAX가 보낼 때만 나갑니다.';

  @override
  String get myLocation_peopleWho => '물어볼 수 있는 사람';

  @override
  String get myLocation_nobody => '없음';

  @override
  String myLocation_allSaved(int count) {
    return '무전기에 저장된 모든 사람 ($count)';
  }

  @override
  String get myLocation_pickPeople => '대신 사람 고르기';

  @override
  String get myLocation_batterySensors => '배터리와 센서';

  @override
  String get myLocation_peopleHint => '내 무전기에 위치와 배터리를 물어볼 수 있습니다.';

  @override
  String get myLocation_addSomeone => '사람 추가';

  @override
  String myLocation_search(int count) {
    return '연락처 $count개 검색';
  }

  @override
  String get myLocation_recent => '최근 메시지';

  @override
  String get myLocation_canAsk => '물어볼 수 있음';

  @override
  String get myLocation_gpsFix => 'GPS 측위';

  @override
  String get myLocation_fix3d => '3D 측위';

  @override
  String get myLocation_fix2d => '2D 측위';

  @override
  String get myLocation_fixNow => '측위됨';

  @override
  String get myLocation_noFixNow => '측위 안 됨';

  @override
  String get myLocation_satellitesLabel => '사용 중인 위성';

  @override
  String myLocation_satellites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '위성 $count개',
    );
    return '$_temp0';
  }

  @override
  String get myLocation_searchingLabel => '측위 중';

  @override
  String myLocation_searching(String time) {
    return '측위 중 $time';
  }

  @override
  String get myLocation_gpsPeriod => 'GPS 측위 주기';

  @override
  String myLocation_every(String time) {
    return '$time마다';
  }

  @override
  String get myLocation_nextFixLabel => '다음 측위';

  @override
  String myLocation_nextFix(String time) {
    return '$time 후 다음 측위';
  }

  @override
  String get myLocation_gpsSwitch => 'GPS 스위치';

  @override
  String get myLocation_switchedOff => '무전기에서 꺼짐';

  @override
  String get myLocation_locateNow => '지금 위치 찾기';

  @override
  String get myLocation_locateFailed => 'GPS가 깨어나지 않았습니다';

  @override
  String get iconHelp_title => '아이콘의 의미';

  @override
  String get iconHelp_tap => '상단 바의 아이콘을 탭하면 열립니다.';

  @override
  String get iconHelp_radio => '무전기';

  @override
  String get iconHelp_battery => '무전기 배터리';

  @override
  String get iconHelp_batteryText => '탭하면 전압을 표시합니다.';

  @override
  String get iconHelp_signal => '신호';

  @override
  String get iconHelp_signalText =>
      '내 무전기가 근처의 가장 좋은 리피터를 얼마나 잘 듣는지 나타냅니다. 탭하면 목록을 볼 수 있습니다.';

  @override
  String get iconHelp_repeaters => '들린 리피터';

  @override
  String get iconHelp_repeatersText => '개수 · 가장 좋은 리피터의 코드 · 경과 시간';

  @override
  String get iconHelp_traxOff => 'TRAX 모드 꺼짐';

  @override
  String get iconHelp_traxOn => 'TRAX 모드 켜짐';

  @override
  String get iconHelp_traxOnText => '무전기가 그룹의 주파수에 있습니다.';

  @override
  String get iconHelp_who => '내 위치: 볼 수 있는 사람';

  @override
  String get iconHelp_people => '내가 고른 사람';

  @override
  String get iconHelp_peopleText => '내 무전기에 위치를 물어볼 수 있습니다.';

  @override
  String get iconHelp_advertsText => '내 무전기를 수신하는 누구나.';

  @override
  String get iconHelp_gps => '내 위치: 무전기 GPS';

  @override
  String get iconHelp_filled => '채워짐: GPS 켜짐';

  @override
  String get iconHelp_outline => '테두리만: GPS 꺼짐';

  @override
  String get iconHelp_dashed => '점선: 아직 GPS 위치를 잡지 못함';

  @override
  String get iconHelp_red => '빨간색: 위치 없음, 누군가 볼 수 있음';

  @override
  String get traxGuide_title => 'TRAX 작동 방식';

  @override
  String get traxGuide_lead =>
      'TRAX는 휴대폰 신호도 리피터도 없이 무전기만으로 모두의 위치를 공유합니다. 내가 맨 앞에 있고, 친구들은 뒤에 있으며, 내일 더 많은 사람이 합류한다고 해 봅시다.';

  @override
  String get traxGuide_beforeTitle => '출발 전';

  @override
  String get traxGuide_before =>
      '여행용 개인 채널을 만듭니다. 모두가 참여해 서로를 연락처에 추가하고, 채널에 한 번 글을 씁니다.';

  @override
  String get traxGuide_trailheadTitle => '출발 지점에서';

  @override
  String get traxGuide_trailhead =>
      '무전기가 GPS 위치를 잡으면 발자국 아이콘을 탭하고 \'TRAX로 전환\'을 누르세요. 무전기가 그룹의 주파수로 옮겨 가고, 다른 사람들에게는 \'함께 전환할까요?\'가 표시됩니다.';

  @override
  String get traxGuide_trailTitle => '이동 중';

  @override
  String get traxGuide_trail =>
      '각 휴대폰은 1~2분마다 무전기 위치를 여행 채널로 보내고, 가끔 이동 경로도 보냅니다. 지도의 세 사람 버튼을 누르면 모두의 목록이 나옵니다: 거리, 방향, 들린 시각.';

  @override
  String get traxGuide_behindTitle => '뒤에 있는 친구들';

  @override
  String get traxGuide_behind =>
      '모든 무전기가 다른 사람의 메시지를 전달하므로, 뒤에 있는 사람들의 메시지는 나를 거쳐 앞까지 닿습니다. 그들의 지도에는 내가 내 아이콘으로 보이고, 탭하면 따라올 수 있도록 내 이동 경로가 표시됩니다.';

  @override
  String get traxGuide_quietTitle => '소식이 없는 사람이 있나요?';

  @override
  String get traxGuide_quiet =>
      '그 사람의 카드에 마지막으로 들린 시각이 표시됩니다. 그 사람의 무전기에 물어보세요: 휴대폰이 꺼져 있어도 무전기가 스스로 응답합니다.';

  @override
  String get traxGuide_joinTitle => '다음 날 합류하기';

  @override
  String get traxGuide_join =>
      '여행 채널을 추가합니다. TRAX 설정에서 그 채널과 여행 종료를 고르고, 그룹이 쓰고 있다면 \'장거리\'도 고릅니다. 그런 다음 전환합니다. 지난 2일 동안의 모두의 이동 경로가 조금씩 도착합니다.';

  @override
  String get traxGuide_sosTitle => 'SOS';

  @override
  String get traxGuide_sos =>
      '여행 채팅에서 +를 탭한 다음 SOS를 탭하세요. 취소할 때까지 그룹이 2분마다 내 위치를 받습니다.';

  @override
  String get traxGuide_endTitle => '여행이 끝나면';

  @override
  String get traxGuide_end =>
      'MeshTrax가 TRAX에서 나가라고 알려 줍니다. 나갈 때까지 일반 메시에서는 내 소리를 듣지 못합니다.';

  @override
  String get traxGuide_iconsTitle => '아이콘';

  @override
  String get traxGuide_member => '멤버 (본인이 고른 아이콘)';

  @override
  String get traxGuide_memberText => '내 아이콘은 TRAX 설정에 있습니다.';

  @override
  String get traxGuide_old => '회색: GPS 위치가 오래되었을 수 있음';

  @override
  String get traxGuide_you => '나';

  @override
  String get traxGuide_yourTrack => '내 이동 경로';

  @override
  String get traxGuide_theirTrack => '그 사람의 이동 경로 (카드가 열려 있는 동안)';

  @override
  String get traxGuide_tripChannel => '여행 채널';

  @override
  String get traxGuide_tripChannelText => 'TRAX가 켜져 있는 동안 \'채팅\'의 맨 위에 있습니다.';

  @override
  String get traxGuide_dontShowAgain => '다시 보지 않기';

  @override
  String get trex_title => 'TREX';

  @override
  String get trex_import => '가져오기';

  @override
  String get trex_importing => '가져오는 중…';

  @override
  String get trex_empty => '아직 TREX가 없습니다';

  @override
  String get trex_emptyHint =>
      'GPX 파일이나 이를 묶은 zip 파일을 가져오면 지도에서 보고 따라갈 수 있습니다.';

  @override
  String get trex_search => 'TREX 검색';

  @override
  String get trex_sort => '정렬';

  @override
  String get trex_sortNearMe => '가까운 순';

  @override
  String get trex_sortName => '이름순';

  @override
  String get trex_sortNewest => '최신순';

  @override
  String get trex_sortLength => '길이순';

  @override
  String trex_importAdded(int count) {
    return 'TREX $count개를 가져왔습니다';
  }

  @override
  String trex_importDuplicates(int count) {
    return '$count개는 이미 TREX에 있습니다';
  }

  @override
  String trex_importPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '사진 $count장을 복원했습니다',
    );
    return '$_temp0';
  }

  @override
  String trex_importPhotosLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '사진 $count장을 읽을 수 없었습니다',
    );
    return '$_temp0';
  }

  @override
  String trex_importEmpty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '파일 $count개에 선이 없었습니다',
    );
    return '$_temp0';
  }

  @override
  String trex_importUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '파일 $count개를 읽을 수 없었습니다',
    );
    return '$_temp0';
  }

  @override
  String get trex_importNothing => '가져올 것이 없습니다';

  @override
  String trex_away(String distance) {
    return '$distance 떨어짐';
  }

  @override
  String trex_climbFact(String height) {
    return '오르막 $height';
  }

  @override
  String get trex_descent => '내리막';

  @override
  String trex_atLeast(String value) {
    return '최소 $value';
  }

  @override
  String get trex_noContours => '고도 없음: 이곳의 등고선을 다운로드하지 않았습니다.';

  @override
  String get trex_downloadContours => '등고선 다운로드';

  @override
  String get trex_workingOutHeights => '고도를 계산하는 중…';

  @override
  String get trex_caveat => 'MeshTrax는 통제, 유실된 길, 4륜구동이 필요한 길을 알지 못합니다.';

  @override
  String get trex_waypoints => '웨이포인트';

  @override
  String trex_offLine(String distance) {
    return 'TREX에서 $distance 벗어남';
  }

  @override
  String get trex_follow => '따라가기';

  @override
  String get trex_stopFollowing => '따라가기 중지';

  @override
  String get trex_exportGpx => 'GPX 내보내기';

  @override
  String get trex_showOnMap => '지도에 표시';

  @override
  String get trex_rename => '이름 바꾸기';

  @override
  String get trex_colour => '색상';

  @override
  String get trex_select => '선택';

  @override
  String trex_selected(int count) {
    return '$count개 선택됨';
  }

  @override
  String trex_deleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'TREX $count개를 삭제할까요?',
      one: '이 TREX를 삭제할까요?',
    );
    return '$_temp0';
  }

  @override
  String get trex_deleteBody => '되돌릴 수 없습니다.';

  @override
  String trex_deleteBodyPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '사진 $count장도 함께 삭제됩니다. 되돌릴 수 없습니다.',
      one: '사진도 함께 삭제됩니다. 되돌릴 수 없습니다.',
    );
    return '$_temp0';
  }

  @override
  String get trex_exportFailed => '내보내지 못했습니다';

  @override
  String get mapLayers_trex => 'TREX';

  @override
  String get trex_followReversed => '끝에서부터 따라가기';

  @override
  String get trex_turnAround => '되돌아가기';

  @override
  String get trex_waitingForPosition =>
      '무전기 GPS의 위치를 기다리는 중입니다. 하늘이 잘 보이는 곳이어야 합니다.';

  @override
  String get trex_offWarning => 'TREX에서 벗어나면 경고';

  @override
  String trex_offWarningHint(String distance) {
    return '$distance 넘게 벗어난 상태로 30초가 지나면 소리, 진동, 알림으로 알립니다';
  }

  @override
  String trex_backOnTrexAlert(String name) {
    return '$name에 복귀했습니다';
  }

  @override
  String trex_noMap(String distance) {
    return '이 TREX의 $distance 구간은 지도를 다운로드하지 않았습니다';
  }

  @override
  String trex_noContoursFor(String distance) {
    return '이 TREX의 $distance 구간에 등고선이 없습니다';
  }

  @override
  String get trex_download => '다운로드';

  @override
  String get trex_saveMyTrack => '내 이동 경로를 TREX로 저장';

  @override
  String get trex_saveTrackTitle => '내 이동 경로를 TREX로 저장할까요?';

  @override
  String get trex_saveTrackText =>
      '지나온 선입니다. 다시 따라가거나 공유할 수 있습니다. 끊긴 곳은 빈 채로 남습니다.';

  @override
  String get trex_sinceTrax => 'TRAX 모드 시작 이후';

  @override
  String trex_lastHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '최근 $hours시간',
    );
    return '$_temp0';
  }

  @override
  String trex_allKept(int hours) {
    return '전체 (최근 $hours시간)';
  }

  @override
  String get trex_noTrackYet => '아직 저장할 이동 경로가 없습니다';

  @override
  String trex_trackName(String when) {
    return '이동 경로 $when';
  }

  @override
  String get trex_alreadyKept => '이미 TREX에 있습니다';

  @override
  String trex_savedAs(String name) {
    return '저장함: $name';
  }

  @override
  String get trex_open => '열기';

  @override
  String get trex_fromTrax => '내 TRAX 이동 경로에서';

  @override
  String get trex_edit => '편집';

  @override
  String get trex_editTitle => 'TREX 편집';

  @override
  String get trex_undo => '실행 취소';

  @override
  String get trex_redo => '다시 실행';

  @override
  String get trex_editHint =>
      '점을 탭하면 바꾸고, 선을 탭하면 점을 추가하고, 길게 누르면 웨이포인트를 추가합니다.';

  @override
  String get trex_pointHint => '지도를 탭하여 이 점을 옮기세요.';

  @override
  String get trex_startHere => '여기서 시작';

  @override
  String get trex_endHere => '여기서 끝';

  @override
  String get trex_splitHere => '여기서 나누기';

  @override
  String get trex_deletePoint => '점 삭제';

  @override
  String get trex_keepTwoPoints => '선에는 점이 두 개 이상 필요합니다';

  @override
  String trex_splitTitle(String name) {
    return '$name을(를) 여기서 나눌까요?';
  }

  @override
  String get trex_splitText =>
      '이 점 뒤의 부분은 별도의 TREX가 됩니다. 지금까지의 변경 사항도 함께 저장되며, 이후에는 되돌릴 수 없습니다.';

  @override
  String get trex_split => '나누기';

  @override
  String trex_splitPartName(String name) {
    return '$name, 2부';
  }

  @override
  String get trex_splitDone => '둘로 나눴습니다';

  @override
  String get trex_join => '다른 TREX 잇기';

  @override
  String trex_joinTitle(String name) {
    return '$name을(를) 끝에 이을까요?';
  }

  @override
  String get trex_joinStraight => '사이를 직선 구간으로 잇기';

  @override
  String get trex_joinGap => '사이를 비워 두기';

  @override
  String get trex_joinButton => '잇기';

  @override
  String get trex_waypoint => '웨이포인트';

  @override
  String get trex_waypointName => '이름';

  @override
  String get trex_waypointNote => '메모';

  @override
  String get trex_change => '변경';

  @override
  String get trex_move => '이동';

  @override
  String get trex_waypointMoveHint => '웨이포인트를 놓을 곳을 지도에서 탭하세요.';

  @override
  String get trex_leaveTitle => '저장하지 않고 나갈까요?';

  @override
  String trex_leaveText(String name) {
    return '$name의 변경 사항이 사라집니다.';
  }

  @override
  String get trex_keepEditing => '계속 편집';

  @override
  String get trex_leave => '나가기';

  @override
  String get trex_new => '새 TREX';

  @override
  String get trex_newTitle => '새 TREX';

  @override
  String get trex_newName => '새 TREX';

  @override
  String get trex_nameTitle => '이 TREX의 이름 정하기';

  @override
  String get trex_noRouteHere => '이곳에는 길을 따라가는 경로가 없습니다: 직선 구간';

  @override
  String get trex_findingWay => '길을 찾는 중…';

  @override
  String get trex_buildFirstHint => '지도에서 시작 지점을 탭하세요.';

  @override
  String get trex_buildNextHint => '지도를 탭해 다음 지점을 추가하세요.';

  @override
  String get trex_noRoutingData => '길찾기 데이터를 다운로드하지 않아 구간이 직선으로 이어집니다.';

  @override
  String trex_offPaths(String distance) {
    return '길 밖 구간 $distance';
  }

  @override
  String get trex_straight => '직선';

  @override
  String get trex_backToStart => '출발점으로 돌아가기';

  @override
  String get trex_returnSameWay => '같은 길로 돌아가기';

  @override
  String get trex_saveFailed => 'TREX를 저장하지 못했습니다. 다시 시도하세요.';

  @override
  String trex_redoLastAs(String type) {
    return '마지막 구간 다시 찾기: $type';
  }

  @override
  String get trex_leaveNewText => '이 새 TREX는 사라집니다.';

  @override
  String get trex_saveRoute => 'TREX로 저장';

  @override
  String trex_routeName(String destination) {
    return '$destination까지';
  }

  @override
  String get trex_buildModeHint => '아래 버튼으로 가는 방법을 고르세요.';

  @override
  String get trex_share => '공유';

  @override
  String get trex_shareOn => '공유할 곳';

  @override
  String trex_shareTitle(String name, String channel) {
    return '$name을(를) $channel에 공유할까요?';
  }

  @override
  String trex_shareText(int packets) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '패킷 $packets개',
    );
    return '$_temp0로, 사진 한 장과 비슷합니다. 채널에서 MeshTrax를 쓰는 사람은 누구나 저장할 수 있습니다. 메모와 사진은 이 휴대폰에 남습니다.';
  }

  @override
  String trex_shareHashtagChannel(String channel) {
    return '$channel은(는) 해시태그 채널입니다: 이름을 아는 사람은 누구나 이 경로를 출발점, 도착점, 웨이포인트와 함께 읽을 수 있습니다. MeshTrax만 이를 표시하므로 그곳의 대부분은 보지 못하지만, 리피터마다 전체를 다시 보냅니다.';
  }

  @override
  String get trex_noChannel => 'TREX는 개인 채널과 해시태그 채널로 보냅니다. 공유하려면 채널을 추가하세요.';

  @override
  String trex_shareWaypointsLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '마지막 웨이포인트 $count개는 들어가지 않아 보내지 않습니다.',
      one: '마지막 웨이포인트는 들어가지 않아 보내지 않습니다.',
    );
    return '$_temp0';
  }

  @override
  String get trex_notConnected => '공유하려면 무전기를 연결하세요';

  @override
  String get trex_radioTooOld =>
      '이 무전기의 펌웨어가 너무 오래되어 TREX를 공유할 수 없습니다. 1.15 이상이 필요합니다.';

  @override
  String trex_sendingPacket(int packet, int packets) {
    return '패킷 $packet/$packets';
  }

  @override
  String get trex_notSent => '보내지 못함';

  @override
  String trex_waypointCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '웨이포인트 $count개',
    );
    return '$_temp0';
  }

  @override
  String trex_fromSender(String name) {
    return '$name 님이 보냄';
  }

  @override
  String get trex_saved => '저장됨';

  @override
  String get trex_cantRead => '이 TREX를 읽을 수 없습니다';

  @override
  String get trex_waitTitle => '공유 대기';

  @override
  String trex_waitText(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes분 기다리세요',
    );
    return '$_temp0: MeshCore 주파수에서는 리피터를 거쳐 보내는 사진과 TREX가 전파를 나눠 씁니다.';
  }

  @override
  String trex_incoming(String name, int have, int count) {
    return '$name 님의 TREX: $have/$count';
  }

  @override
  String trex_aheadOfYou(String distance) {
    return 'TREX에서 나보다 $distance 앞';
  }

  @override
  String trex_behindYou(String distance) {
    return 'TREX에서 나보다 $distance 뒤';
  }

  @override
  String get trex_withYou => 'TREX에서 나와 같은 위치';

  @override
  String get trex_gpsOff => '무전기 GPS가 꺼져 있어 진행 상황을 알 수 없습니다';

  @override
  String get trex_notConnectedFollow => '따라가려면 무전기를 연결하세요';

  @override
  String trex_notConnectedLastKnown(String time) {
    return '무전기 연결 안 됨 · 마지막 위치 $time';
  }

  @override
  String trex_lastKnown(String time) {
    return '마지막 위치 $time';
  }

  @override
  String trex_toGo(String distance) {
    return '$distance 남음';
  }

  @override
  String trex_doneSoFar(String distance) {
    return '$distance 지나옴';
  }

  @override
  String trex_nextAt(String distance, String name) {
    return '$name까지 $distance';
  }

  @override
  String trex_itsTo(String direction) {
    return '$direction 방향입니다';
  }

  @override
  String trex_offTrexAlertWay(String distance, String name, String direction) {
    return 'TREX에서 벗어남: $name에서 $distance. $direction 방향입니다.';
  }

  @override
  String trex_stoppedFollowing(String name) {
    return '$name 따라가기를 중지했습니다';
  }

  @override
  String trex_followingOtherWay(String name) {
    return '$name을(를) 반대 방향으로 따라가는 중';
  }

  @override
  String trex_followingName(String name) {
    return '$name 따라가는 중';
  }

  @override
  String get trex_whatIs => 'TRAX는 지나온 이동 경로이고, TREX는 앞으로 갈 경로입니다.';

  @override
  String get trexGuide_title => 'TREX 작동 방식';

  @override
  String get trexGuide_lead =>
      'TRAX는 사람들이 지나온 이동 경로입니다. TREX는 사람들이 따라가는 경로로, 지도 위의 선과 그 웨이포인트, 고도로 이루어집니다.';

  @override
  String get trexGuide_getTitle => 'TREX 구하기';

  @override
  String get trexGuide_get =>
      'GPX 파일이나 이를 묶은 zip 파일을 가져오거나, TRAX 이동 경로를 저장하거나, \'새 TREX\'로 지점을 하나씩 찍어 만들거나, 친구가 채팅에서 공유한 것을 저장하세요.';

  @override
  String get trexGuide_followTitle => '따라가기';

  @override
  String get trexGuide_follow =>
      'TREX를 탭한 다음 \'따라가기\'를 누르세요. 지도 위의 막대에 남은 거리와 다음 웨이포인트가 표시됩니다. 반대 방향으로 가려면 \'끝에서부터 따라가기\'를 쓰세요.';

  @override
  String get trexGuide_offTitle => 'TREX에서 벗어나면';

  @override
  String trexGuide_off(String distance) {
    return '$distance 넘게 벗어난 상태가 30초 동안 이어지면 휴대폰이 경고하고 TREX가 어느 쪽에 있는지 알려 줍니다. 무전기의 GPS를 기준으로 하므로, GPS가 꺼져 있거나 위치가 오래되었으면 막대에 그렇게 표시되고 경고하지 않습니다.';
  }

  @override
  String get trexGuide_straightTitle => '점선 구간';

  @override
  String get trexGuide_straight =>
      '점선 구간은 길을 벗어나 직선으로 이어집니다: 마른 하천, 모래 언덕, 탁 트인 땅을 가로지릅니다. 그곳을 지나갈 수 있다는 보장은 없습니다.';

  @override
  String get trexGuide_heightsTitle => '고도';

  @override
  String get trexGuide_shareOn =>
      '\'공유\'는 TREX를 무전기로 개인 채널이나 해시태그 채널에 보냅니다. 패킷 몇 개로 나눠 사진과 같은 속도로 보냅니다. 해시태그 채널에서는 이름을 아는 사람은 누구나 경로를 읽을 수 있습니다.';

  @override
  String get trexGuide_heights =>
      '오르막과 고도 프로필은 파일이 아니라 다운로드한 등고선에서 구하므로, 모든 TREX가 같은 방식으로 측정됩니다.';

  @override
  String get trexGuide_shareTitle => '공유하기';

  @override
  String get trexGuide_photosTitle => '사진';

  @override
  String get trexGuide_photos =>
      'TREX 화면에서 사진을 추가하면 찍은 곳에 놓입니다. MeshTrax에서 찍은 사진은 휴대폰 사진에도 저장됩니다. 사진은 백업에 포함되지 않습니다: \'GPX 내보내기\'에서 \'사진 포함 GPX\'를 고르면 TREX와 함께 보관됩니다.';

  @override
  String get trex_sendAgain => '다시 보내기';

  @override
  String trex_incomingLost(String name, int have, int count) {
    return '$name 님의 TREX가 다 도착하지 않았습니다 ($have/$count)';
  }

  @override
  String get tray_trex => 'TREX';

  @override
  String get trex_pickToShare => 'TREX 공유';

  @override
  String get trex_openTrex => 'TREX 열기';

  @override
  String trex_waypointAlong(String distance, String name) {
    return '$name의 $distance 지점';
  }

  @override
  String get trex_selectAll => '모두 선택';

  @override
  String trex_importCouldntRead(String names) {
    return '읽을 수 없음: $names';
  }

  @override
  String get trex_symbolPlace => '장소';

  @override
  String get trex_symbolFlag => '깃발';

  @override
  String get trex_symbolCamp => '캠프';

  @override
  String get trex_symbolWater => '물';

  @override
  String get trex_symbolLodge => '숙소나 산장';

  @override
  String get trex_symbolMine => '광산';

  @override
  String get trex_symbolInfo => '안내';

  @override
  String get trex_colourPurple => '보라색';

  @override
  String get trex_colourPink => '분홍색';

  @override
  String get trex_colourTeal => '청록색';

  @override
  String get trex_colourBrown => '갈색';

  @override
  String get trex_colourOlive => '올리브색';

  @override
  String get trex_colourIndigo => '남색';

  @override
  String get trex_photos => '사진';

  @override
  String get trex_addPhoto => '사진 추가';

  @override
  String get trex_photoUntitled => '사진';

  @override
  String get trex_openPhoto => '사진 열기';

  @override
  String get trex_takePhoto => '사진 찍기';

  @override
  String get trex_fromPhotos => '내 사진에서';

  @override
  String get trex_placePhotoTitle => '어디에서 찍었나요?';

  @override
  String get trex_placeTaken => '사진 정보에서';

  @override
  String get trex_placeHere => '내 위치';

  @override
  String get trex_placeOnMap => '지도에서 고르기';

  @override
  String trex_alongTrex(String distance) {
    return 'TREX의 $distance 지점';
  }

  @override
  String get trex_photoCaption => '캡션';

  @override
  String get trex_add => '추가';

  @override
  String get trex_next => '다음';

  @override
  String get trex_photoBackupHint =>
      '사진은 백업에 포함되지 않습니다: \'GPX 내보내기\'의 \'사진 포함 GPX\'로 보관할 수 있습니다.';

  @override
  String trex_photoAddedOn(String date) {
    return '$date에 추가함';
  }

  @override
  String trex_photoLabel(String name, String distance) {
    return '$name, $distance 지점';
  }

  @override
  String get trex_photoAdded => '사진을 추가했습니다';

  @override
  String get trex_photoAddedSaved => '사진을 추가하고 휴대폰 사진에도 저장했습니다';

  @override
  String get trex_photoNotKept => '사진을 저장할 수 없었습니다';

  @override
  String get trex_photoMissing => '이 휴대폰에 사진이 없습니다';

  @override
  String get trex_photoMissingHint =>
      '사진은 백업에 포함되지 않습니다. \'GPX 내보내기\'의 \'사진 포함 GPX\'로 보관할 수 있습니다.';

  @override
  String get trex_photoBringBack =>
      '\'사진 포함 GPX\'로 내보낸 zip 파일을 가져오면 되살릴 수 있습니다.';

  @override
  String get trex_coverSet => '커버로 사용';

  @override
  String get trex_coverIs => '커버 사진';

  @override
  String get trex_movePhoto => '이동';

  @override
  String get trex_deletePhotoTitle => '이 사진을 삭제할까요?';

  @override
  String get trex_deletePhotoBody => 'TREX와 이 휴대폰에서 모두 삭제됩니다.';

  @override
  String get trex_placePickHint => '사진을 찍은 곳을 지도에서 탭하세요.';

  @override
  String get trex_placeHereButton => '여기에 놓기';

  @override
  String get trex_exportGpxOnly => 'GPX만';

  @override
  String get trex_exportWithPhotos => '사진 포함 GPX';

  @override
  String trex_photoAt(String distance, String name, String time) {
    return '$name의 $distance 지점 · $time에 추가함';
  }

  @override
  String channelRegion_observers(String region) {
    return '$region에서 옵저버로 확인';
  }

  @override
  String get channelRegion_observersOn => '여기서 보낼 때마다 수신되었는지 옵저버에게 묻습니다';

  @override
  String get channelRegion_observersOff =>
      '여기서는 옵저버로 확인하지 않으며, 리피터 하나만 전달했을 때 추가로 보내지도 않습니다';

  @override
  String channelRegion_observersQuiet(int count, String when) {
    return '여기서 보낸 최근 $count번을 어떤 옵저버도 수신하지 못했습니다. $when에 다시 시도합니다';
  }

  @override
  String get appSettings_youTubeThumbnails => 'YouTube 썸네일';

  @override
  String get appSettings_youTubeThumbnailsSubtitle =>
      '채팅의 YouTube 링크에 이미지를 표시합니다(YouTube에서 가져옴)';

  @override
  String get appSettings_autoPlayGifs => 'GIF 자동 재생';

  @override
  String get appSettings_autoPlayGifsSubtitle => '꺼짐: 탭할 때까지 GIF의 첫 이미지가 표시됩니다';

  @override
  String get alert_warning => '기상경보';

  @override
  String get alert_watch => '기상 예비특보';

  @override
  String get alert_advisory => '기상주의보';

  @override
  String get alert_statement => '기상정보';

  @override
  String get alert_general => '경보';

  @override
  String alert_updated(String time) {
    return '$time 업데이트';
  }

  @override
  String alert_cancelledAt(String time) {
    return '$time 취소됨';
  }

  @override
  String alert_cancelNotVerified(String name) {
    return '$name 님의 취소, 확인되지 않음';
  }

  @override
  String alert_updateNotVerified(String name) {
    return '$name 님의 업데이트, 확인되지 않음';
  }

  @override
  String get alert_test => '테스트';

  @override
  String alert_relayedFrom(String source) {
    return '출처: $source · 전달됨';
  }

  @override
  String get alert_relayed => '전달된 경보';

  @override
  String get weather_report => '날씨';

  @override
  String weather_forecast(String period) {
    return '예보 · $period';
  }

  @override
  String weather_sky(String sky) {
    String _temp0 = intl.Intl.selectLogic(sky, {
      'clear': '맑음',
      'sunny': '화창함',
      'fair': '대체로 맑음',
      'partly': '구름 조금',
      'cloudy': '구름 많음',
      'overcast': '흐림',
      'fog': '안개',
      'frz_fog': '어는 안개',
      'mist': '박무',
      'haze': '연무',
      'smoke': '연기',
      'dust': '먼지',
      'sand': '모래',
      'ash': '화산재',
      'drizzle': '이슬비',
      'rain': '비',
      'showers': '소나기',
      'tstorm': '뇌우',
      'snow': '눈',
      'blsnow': '날린 눈',
      'sleet': '진눈깨비',
      'frz_rain': '어는 비',
      'hail': '우박',
      'wind': '바람',
      'funnel': '깔때기구름',
      'other': '$sky',
    });
    return '$_temp0';
  }

  @override
  String weather_light(String sky) {
    return '약한 $sky';
  }

  @override
  String weather_heavy(String sky) {
    return '강한 $sky';
  }

  @override
  String get weather_skyLabel => '하늘 상태';

  @override
  String get weather_temperature => '기온';

  @override
  String weather_feelsLike(String value) {
    return '체감 $value';
  }

  @override
  String weather_dewPoint(String value) {
    return '이슬점 $value';
  }

  @override
  String weather_high(String value) {
    return '최고 $value';
  }

  @override
  String weather_low(String value) {
    return '최저 $value';
  }

  @override
  String weather_sea(String value) {
    return '해수온 $value';
  }

  @override
  String get weather_humidity => '습도';

  @override
  String get weather_wind => '바람';

  @override
  String weather_gusts(String speed) {
    return '돌풍 $speed';
  }

  @override
  String get weather_pressure => '기압';

  @override
  String get weather_visibility => '가시거리';

  @override
  String get weather_cloud => '구름양';

  @override
  String get weather_rain => '비';

  @override
  String get weather_snow => '눈';

  @override
  String get weather_rainChance => '강수확률';

  @override
  String get weather_uv => 'UV 지수';

  @override
  String get weather_airQuality => '대기질';

  @override
  String get weather_lightning => '최근 15분간 가장 가까운 낙뢰';

  @override
  String get weather_waves => '파도';

  @override
  String get weather_tide => '조석';

  @override
  String get weather_river => '하천 수위 / 홍수위';

  @override
  String get weather_space => '우주 기상';

  @override
  String get weather_sun => '일출과 일몰';

  @override
  String get weather_station => '관측소';

  @override
  String get weather_alertInForce => '발효 중인 특보';

  @override
  String get tray_voice => '음성 메시지';

  @override
  String get voice_settingsTitle => '음성 메시지';

  @override
  String voice_enableHint(String size) {
    return '무전기로 음성 메시지를 녹음하고 보내고 재생할 수 있습니다. 이 휴대폰에 $size 크기의 음성용 모델이 필요합니다.';
  }

  @override
  String get voice_modelTitle => '음성용 모델';

  @override
  String voice_modelNeeded(String size) {
    return '음성 메시지 녹음 및 재생에 필요: $size';
  }

  @override
  String get voice_downloadModel => '음성용 모델 다운로드';

  @override
  String get voice_deleteModel => '음성용 모델 삭제';

  @override
  String get voice_deleteModelTitle => '음성용 모델을 삭제할까요?';

  @override
  String voice_deleteModelBody(String size) {
    return '다시 다운로드($size)할 때까지 음성 메시지를 녹음하거나 재생할 수 없습니다.';
  }

  @override
  String voice_downloadName(int index, int count) {
    return '음성용 모델 ($index/$count)';
  }

  @override
  String voice_downloadLicenceName(int index, int count) {
    return '음성용 모델 라이선스 ($index/$count)';
  }

  @override
  String voice_licencesLink(String credit) {
    return '$credit · 라이선스';
  }

  @override
  String get voice_licencesTitle => '음성용 모델 라이선스';

  @override
  String get voice_licencesIntro =>
      '음성 메시지는 Kyutai의 Mimi(CC BY 4.0)로 부호화하고 Xiph의 RNNoise(BSD-3-Clause)로 배경 소음을 제거합니다. 아래는 이들과 함께 제공되는 고지와 라이선스입니다.';

  @override
  String get voice_licencesMissing => '라이선스 문서는 음성용 모델과 함께 다운로드됩니다.';

  @override
  String get voice_noiseFilter => '노이즈 필터';

  @override
  String get voice_noiseFilterHint => '보내기 전에 배경 소음을 없앱니다';

  @override
  String get voice_quality => '음질';

  @override
  String get voice_qualityLow => '낮음';

  @override
  String get voice_qualityMedium => '보통';

  @override
  String get voice_qualityHigh => '높음';

  @override
  String get voice_qualityDrops => '긴 메시지는 들어가도록 음질이 낮아집니다';

  @override
  String voice_qualityPerPacket(String seconds) {
    return '패킷당 약 $seconds초의 음성';
  }

  @override
  String get voice_title => '음성 메시지';

  @override
  String get voice_cantRead => '이 음성 메시지를 읽을 수 없습니다';

  @override
  String get voice_newer => '이 음성 메시지에는 최신 MeshTrax가 필요합니다';

  @override
  String get voice_playOnPhone => '휴대폰에서 재생하세요';

  @override
  String get voice_getVoice => '음성 메시지 켜기';

  @override
  String voice_getVoiceHint(String size) {
    return '재생하려면 이 휴대폰에 음성용 모델이 필요합니다: $size.';
  }

  @override
  String get voice_offHint => '이 휴대폰에서는 음성 메시지가 꺼져 있습니다.';

  @override
  String get voice_getVoiceTitle => '음성 메시지를 켤까요?';

  @override
  String voice_getVoiceBody(String size) {
    return '음성 메시지를 녹음하고 재생할 수 있도록 MeshTrax가 음성용 모델($size)을 다운로드합니다. 끝날 때까지 MeshTrax를 열어 두세요. 진행 상황은 \'앱 설정\'의 \'메시징\', \'음성 메시지\'에서도 볼 수 있습니다.';
  }

  @override
  String get voice_play => '재생';

  @override
  String get voice_stop => '정지';

  @override
  String get voice_preparing => '준비 중…';

  @override
  String voice_partial(int have, int count) {
    return '패킷 $count개 중 $have개';
  }

  @override
  String get voice_noMemory => '여유 메모리가 부족합니다. 다른 앱을 닫은 다음 다시 시도하세요.';

  @override
  String get voice_playFailed => '재생하지 못했습니다';

  @override
  String voice_incoming(String name, int have, int count) {
    return '$name 님의 음성 메시지: $have/$count';
  }

  @override
  String voice_incomingLost(String name, int have, int count) {
    return '$name 님의 음성 메시지가 다 도착하지 않았습니다 ($have/$count)';
  }

  @override
  String get voice_playWhatCame => '받은 부분 재생';

  @override
  String get voice_notConnected => '음성 메시지를 보내려면 무전기를 연결하세요';

  @override
  String get voice_radioTooOld =>
      '이 무전기의 펌웨어가 너무 오래되어 음성 메시지를 보낼 수 없습니다. 1.15 이상이 필요합니다.';

  @override
  String get voice_waitTitle => '전송 대기';

  @override
  String voice_waitText(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes분 기다리세요',
    );
    return '$_temp0: MeshCore 주파수에서는 리피터를 거쳐 보내는 사진, TREX, 음성 메시지가 전파를 나눠 씁니다.';
  }

  @override
  String get voice_starting => '준비 중…';

  @override
  String get voice_recording => '녹음 중';

  @override
  String voice_recorded(String speech, String left) {
    return '$speech · 약 $left 남음';
  }

  @override
  String get voice_recordHint => '말이 없는 구간은 짧아집니다. 메시지가 가득 차면 자동으로 멈춥니다.';

  @override
  String get voice_finishing => '마무리 중…';

  @override
  String get voice_full => '메시지가 가득 찼습니다';

  @override
  String voice_droppedTo(String quality) {
    return '들어가도록 음질을 $quality으로 낮췄습니다';
  }

  @override
  String voice_ready(String length, int packets) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '패킷 $packets개',
    );
    return '$length ($_temp0 + 복구용)';
  }

  @override
  String voice_waitAfter(int minutes) {
    return '이후 리피터를 거치는 사진, TREX, 음성 메시지는 $minutes분 기다립니다';
  }

  @override
  String voice_openChannel(String channel) {
    return '$channel은(는) 열린 채널입니다: 참여하는 사람은 누구나 들을 수 있습니다.';
  }

  @override
  String get voice_send => '보내기';

  @override
  String get voice_listen => '듣기';

  @override
  String get voice_again => '다시 녹음';

  @override
  String get voice_nothingHeard => '말소리가 들리지 않았습니다';

  @override
  String get voice_noMicrophone => 'MeshTrax가 마이크를 사용할 수 없습니다. 휴대폰 설정에서 허용하세요.';

  @override
  String get voice_failed => '녹음이 중단되었습니다';

  @override
  String get repair_settingsTitle => '다른 사람이 나머지를 받도록 돕기';

  @override
  String get repair_settingsHint =>
      '받은 사진, 음성 메시지 또는 TREX의 일부가 다른 사람에게 빠져 있으면 이 휴대폰이 보내 줄 수 있습니다. 그 사람과 가장 가까운 휴대폰이 먼저 보냅니다.';

  @override
  String get repair_offerTitle => '다른 사람이 나머지를 받도록 도울까요?';

  @override
  String repair_offerBody(String channel) {
    return '사진, 음성 메시지, TREX는 작은 조각으로 나뉘어 메시를 통해 전달됩니다. 가끔 조각이 사라지면, 빠진 사람이 나머지 요청을 누릅니다.\n\n$channel에서 방금 누군가 요청했고, 이 휴대폰에 그 사람에게 빠진 조각이 있습니다.\n\n이 기능을 켜면 이 휴대폰이 대신 그 조각을 보낼 수 있습니다. 그 사람과 가장 가까운 휴대폰이 먼저 보내므로 보통 한 대만 보냅니다.\n\n가끔 무전기의 전송 시간을 조금 사용합니다. 설정에서 언제든지 바꿀 수 있습니다.';
  }

  @override
  String get repair_notNow => '나중에';

  @override
  String get repair_turnOn => '켜기';

  @override
  String keyClash_strip(int count) {
    return '무전기의 연락처 $count개가 같은 키로 시작합니다';
  }

  @override
  String get keyClash_title => '무전기의 키 충돌';

  @override
  String get keyClash_risk => '표준 DM이 다른 연락처로 가거나 다른 채팅에 표시될 수 있습니다';

  @override
  String keyClash_messaged(String when) {
    return '마지막 전송: $when';
  }

  @override
  String get keyClash_neverMessaged => '보낸 메시지 없음';

  @override
  String get keyClash_removeOthers => '나머지를 무전기에서 제거';

  @override
  String keyClash_removeConfirm(String names) {
    return '$names을(를) 무전기에서 제거할까요? 이들과의 채팅도 삭제됩니다.';
  }

  @override
  String keyClash_with(String names) {
    return '키 충돌: $names';
  }

  @override
  String get gif_cantLoad => 'GIF를 불러올 수 없습니다\n탭하여 다시 시도';

  @override
  String get gif_tapToLoad => '탭하여 GIF 불러오기';

  @override
  String get contacts_clockCorrected => '보낸 사람의 시계가 틀렸습니다 — 받은 시각을 표시합니다';

  @override
  String get appSettings_privacy => '개인정보';

  @override
  String get appSettings_termsOfUse => '이용 약관';

  @override
  String get appSettings_noBlocked =>
      '차단한 사용자가 없습니다. 메시지를 길게 눌러 보낸 사람을 차단하거나 신고하세요.';

  @override
  String get appSettings_blockedContact => '차단한 연락처';

  @override
  String get appSettings_blockedChannelSender => '차단한 채널 발신자';

  @override
  String get appSettings_unblock => '차단 해제';

  @override
  String get appSettings_connection => '연결';

  @override
  String get appSettings_autoConnect => '시작 시 자동 연결';

  @override
  String get appSettings_autoConnectSubtitle =>
      '앱을 열면 마지막 Bluetooth 기기에 자동으로 연결합니다. 다른 기기를 선택하려면 메뉴에서 연결을 끊으세요.';

  @override
  String get appSettings_autoFavorite => '채팅 시 자동으로 즐겨찾기에 추가';

  @override
  String get appSettings_autoFavoriteSubtitle =>
      '채팅을 시작하면 연락처를 자동으로 즐겨찾기로 표시합니다. 무전기는 즐겨찾기가 아닌 연락처를 덮어쓸 수 있으므로 켜 두는 것이 좋습니다.';

  @override
  String get appSettings_autoFavoriteOn => '자동 즐겨찾기 켜짐';

  @override
  String get appSettings_autoFavoriteOff => '자동 즐겨찾기 꺼짐';

  @override
  String get appSettings_inlineGifs => '채팅 내 GIF';

  @override
  String get appSettings_inlineGifsSubtitle => 'Giphy 링크를 채팅에서 움직이는 GIF로 표시합니다';

  @override
  String get appSettings_gifsAsLinks => 'GIF를 링크로 보내기';

  @override
  String get appSettings_gifsAsLinksSubtitle =>
      'g: 코드 대신 Giphy https 링크를 보냅니다. g: 코드를 읽지 못하는 앱을 쓰는 사람도 링크를 탭하면 GIF를 볼 수 있습니다.';

  @override
  String get signal_wait => '대기';

  @override
  String notification_reacted(String emoji) {
    return '$emoji(으)로 반응함';
  }

  @override
  String get notification_sentGif => 'GIF를 보냄';

  @override
  String get notification_sentDrawing => '그림을 보냄';

  @override
  String get background_title => 'MeshTrax 실행 중';

  @override
  String get background_text => '무전기 연결 유지 중';

  @override
  String get background_channelName => 'MeshTrax 백그라운드';

  @override
  String get background_channelDescription => 'MeshTrax를 백그라운드에서 계속 실행합니다.';

  @override
  String get discoveredContacts_deleteSubtitle => '이 기기에서 발견된 연락처를 제거합니다.';

  @override
  String get discoveredContacts_includeRepeaters => '리피터 포함';

  @override
  String discoveredContacts_olderThan(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days일 이전',
    );
    return '$_temp0';
  }

  @override
  String discoveredContacts_deletedOlderThan(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days일 이전에 발견된 연락처를 삭제했습니다.',
    );
    return '$_temp0';
  }

  @override
  String get discoveredContacts_all => '발견된 모든 연락처';

  @override
  String get discoveredContacts_deletedAll => '발견된 모든 연락처를 삭제했습니다.';

  @override
  String repeater_settingsFailedCount(int failed, int total, String first) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: '$total개 중 $failed개 실패: $first',
    );
    return '$_temp0';
  }

  @override
  String chat_retryingCount(int attempt, int max) {
    return '재시도 중 ($attempt/$max)';
  }

  @override
  String chat_via(String path) {
    return '$path 경유';
  }

  @override
  String chat_unknownAuthor(String id) {
    return '알 수 없음 [$id]';
  }

  @override
  String get map_publicKeyPrefixHint => '예: ab12';

  @override
  String get common_unknown => '알 수 없음';

  @override
  String get backup_abortedNotConnected => '백업이 중단되었습니다: 무전기가 연결되어 있지 않습니다';

  @override
  String backup_abortedTimeout(String step) {
    return '백업이 중단되었습니다: $step가 제시간에 끝나지 않았습니다';
  }

  @override
  String get backup_stepChannelSync => '채널 동기화';

  @override
  String get backup_stepContactSync => '연락처 동기화';

  @override
  String get backup_stepFullContactSync => '전체 연락처 동기화';

  @override
  String get restore_identityNotAccepted => '무전기의 신원 키가 적용되지 않았습니다';

  @override
  String restore_notAccepted(String what) {
    return '$what이(가) 적용되지 않았습니다';
  }

  @override
  String restore_commandNotAccepted(String command) {
    return '\"$command\" 명령이 적용되지 않았습니다';
  }

  @override
  String restore_commandNoReply(String command) {
    return '\"$command\" 명령에 응답이 없었습니다';
  }

  @override
  String restore_channelNotAccepted(String name) {
    return '채널 \"$name\"이(가) 적용되지 않았습니다';
  }

  @override
  String restore_channelSlotNotAccepted(int slot) {
    return '채널 슬롯 $slot이(가) 적용되지 않았습니다';
  }

  @override
  String restore_channelSlotNotCleared(int slot) {
    return '채널 슬롯 $slot을(를) 비우지 못했습니다';
  }

  @override
  String restore_contactNotAccepted(String name) {
    return '연락처 \"$name\"이(가) 적용되지 않았습니다';
  }

  @override
  String get restore_identityNotConfirmed => '무전기가 복원된 신원을 제시간에 확인하지 않았습니다';

  @override
  String get restore_contactsStillSyncing => '복원이 끝났을 때 연락처 목록이 아직 동기화 중이었습니다';

  @override
  String channelHealth_noName(int slot) {
    return '슬롯 $slot에 키는 있지만 이름이 없습니다.';
  }

  @override
  String channelHealth_duplicate(String slots, String name) {
    return '중복 채널: 슬롯 $slots이(가) 같은 키($name)를 쓰고 있습니다. 남는 슬롯을 삭제하세요.';
  }

  @override
  String channelHealth_sharedHash(String names) {
    return '채널 $names의 전파상 해시가 같습니다. 전달은 되지만 복호화가 느려지고, 엿듣는 사람에게는 트래픽이 똑같아 보입니다.';
  }

  @override
  String get restore_whyNotInBackup => '백업에 없음';

  @override
  String get restore_whyUnsupported => '이 무전기의 펌웨어가 지원하지 않음';

  @override
  String get restore_whyOnOffOnly => '이 무전기는 켜거나 끄기만 할 수 있는데, 백업은 일부 유형만 허용합니다';

  @override
  String get restore_whyNoWifi => '이 무전기에는 Wi‑Fi가 없음';

  @override
  String restore_settingNote(String what, String why) {
    return '$what ($why)';
  }

  @override
  String get restore_repeatTurnedOff => '클라이언트 중계를 껐습니다: 백업된 주파수에서는 중계할 수 없습니다';

  @override
  String get restore_wifiPasswordNote =>
      'Wi‑Fi 비밀번호 (백업에는 저장되지 않습니다. Wi‑Fi 설정에서 입력한 뒤 무전기를 다시 시작하세요)';

  @override
  String get restore_labelRadioSettings => '무선 설정';

  @override
  String get restore_labelTxPower => '송신 출력';

  @override
  String get restore_labelPathHashSize => '경로 해시 크기';

  @override
  String get restore_labelTelemetryAdvert => '텔레메트리 및 광고 설정';

  @override
  String get restore_labelAutoAddSettings => '연락처 자동 추가 설정';

  @override
  String get restore_labelFloodScope => '기본 플러드 범위';

  @override
  String get restore_labelTuning => '튜닝 설정';

  @override
  String restore_labelSetting(String key) {
    return '설정 $key';
  }

  @override
  String get restore_labelClientRepeat => '클라이언트 중계';

  @override
  String get restore_labelTelemetrySharing => '텔레메트리 공유';

  @override
  String get restore_labelAutoAdd => '연락처 자동 추가';

  @override
  String get restore_labelAutoAddHops => '자동 추가 홉 제한';

  @override
  String restore_labelRadioSettingsNamed(String names) {
    return '무선 설정 $names';
  }

  @override
  String get restore_labelCliSettings => '명령줄 설정';

  @override
  String get restore_labelWifi => 'Wi‑Fi';

  @override
  String get backup_notSavedTelemetry => '텔레메트리 공유';

  @override
  String get backup_notSavedAdvertLocation => '광고의 위치';

  @override
  String get backup_notSavedMultiAcks => '다중 ACK';

  @override
  String get backup_notSavedAutoAdd => '연락처 자동 추가';

  @override
  String get backup_notSavedAutoAddHops => '자동 추가 홉 제한';

  @override
  String get backup_notSavedClientRepeat => '클라이언트 중계';

  @override
  String get backup_notSavedPathHash => '경로 해시 크기';

  @override
  String get backup_notSavedFloodScope => '기본 플러드 범위';

  @override
  String get backup_notSavedTuning => '튜닝';

  @override
  String get backup_notSavedCli => '명령줄 설정';

  @override
  String get settings_infoFirmwareVersion => '펌웨어 버전';

  @override
  String get settings_infoProtocolVersion => '프로토콜 버전';

  @override
  String get settings_infoTransportType => '연결 방식';

  @override
  String get settings_infoCurrentTxPower => '현재 송신 출력';

  @override
  String get settings_infoMaxTxPower => '최대 송신 출력';

  @override
  String get settings_infoFrequency => '주파수';

  @override
  String get settings_infoSpreadingFactor => '확산 계수(SF)';

  @override
  String get settings_infoCodingRate => '코딩 레이트(CR)';

  @override
  String get settings_pathHashSize => '경로 해시 크기';

  @override
  String get settings_pathHashSizeSubtitle => '경로 해시 크기 설정(1~2바이트)';

  @override
  String get settings_forgetRoutes => '모든 경로 잊기';

  @override
  String get settings_forgetRoutesSubtitle =>
      '현재 경로 해시 크기로 모든 경로를 다시 학습합니다. 각 연락처에 보내는 다음 메시지는 한 번 플러드로 전송됩니다.';

  @override
  String get settings_purgeContacts => '연락처 일괄 삭제';

  @override
  String get settings_purgeContactsSubtitle => '즐겨찾기가 아닌 연락처를 장치에서 삭제';

  @override
  String get settings_backUp => '이 무전기 백업';

  @override
  String get settings_backUpSubtitle => '무전기의 신원, 설정, 채널, 연락처와 앱 설정을 파일로 저장';

  @override
  String get settings_restore => '이 무전기 복원';

  @override
  String get settings_restoreSubtitle => '백업 파일로 무전기 설정';

  @override
  String get settings_noLearnedRoutes => '무전기에 학습된 경로가 없습니다.';

  @override
  String settings_forgetRoutesConfirm(int routes, int bytes) {
    String _temp0 = intl.Intl.pluralLogic(
      routes,
      locale: localeName,
      other: '무전기에 학습된 경로가 $routes개 있으며',
    );
    String _temp1 = intl.Intl.pluralLogic(
      bytes,
      locale: localeName,
      other: '$bytes바이트',
    );
    return '$_temp0, 각각 학습할 때의 해시 크기로 저장되어 있습니다. 잊으면 각 연락처에 보내는 다음 메시지가 한 번 플러드로 전송되고 경로를 $_temp1로 다시 학습합니다.';
  }

  @override
  String get settings_forget => '잊기';

  @override
  String get settings_forgettingRoutes => '경로를 잊는 중…';

  @override
  String settings_forgotRoutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '경로 $count개를 잊었습니다.',
    );
    return '$_temp0';
  }

  @override
  String get settings_pathHashSizeHelp =>
      '홉당 바이트 수를 선택하세요. 해시가 클수록 충돌은 줄지만 최대 홉 수도 줄어듭니다(1바이트 ≈ 64홉, 2바이트 ≈ 32홉).';

  @override
  String settings_pathHashBytes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count바이트',
    );
    return '$_temp0';
  }

  @override
  String get settings_pathHashSizeUpdated => '경로 해시 크기를 업데이트했습니다.';

  @override
  String get settings_purgeContactsConfirm =>
      '장치 메모리에서 연락처를 삭제합니다. 백업이 없으면 되돌릴 수 없습니다.';

  @override
  String get settings_purgeIncludeFavorites => '즐겨찾기 포함';

  @override
  String get settings_purgeIncludeFavoritesSubtitle => '선택하면 별표한 연락처도 삭제됩니다.';

  @override
  String get settings_purge => '삭제';

  @override
  String get settings_backUpConfirmTitle => '이 무전기를 백업할까요?';

  @override
  String get settings_backUpConfirm =>
      '백업에는 무전기의 신원, 이름, 무선 설정, 채널, 연락처와 이 앱의 설정이 저장됩니다.\n\n파일에는 무전기의 개인 키, 채널 키, 저장된 리피터 비밀번호가 들어 있습니다. 파일을 가진 사람은 누구나 메시지를 읽고 이 무전기로 보낼 수 있으니 안전한 곳에 보관하세요.\n\n이 무전기의 펌웨어가 알려 주는 설정만 저장됩니다. 무전기 자체 화면에만 있는 설정(예: 부저)은 포함되지 않습니다.';

  @override
  String get settings_backUpAction => '백업';

  @override
  String get settings_backupReadingSettings => '무선 설정을 읽는 중...';

  @override
  String get settings_backingUp => '백업 중';

  @override
  String settings_backupReadingContact(int done, int total) {
    return '연락처 읽는 중 ($done/$total)...';
  }

  @override
  String settings_backupFailed(String error) {
    return '백업 실패: $error';
  }

  @override
  String settings_backupSavedTo(String path) {
    return '백업 저장 위치: $path';
  }

  @override
  String get settings_backupUnknownFirmware => '알 수 없는 버전';

  @override
  String get settings_backupSavedNoKey => '신원 키 없이 백업을 저장했습니다';

  @override
  String get settings_backupSaved => '백업을 저장했습니다';

  @override
  String get settings_backupNoKeyExplained =>
      '이 무전기의 펌웨어는 신원 키 내보내기를 허용하지 않습니다. 이 백업을 복원하면 무전기가 새 신원으로 설정되며, 연락처가 메시지를 보내려면 먼저 이 무전기의 신호를 받아야 합니다.';

  @override
  String settings_backupNotSaved(String firmware, String settings) {
    return '이 무전기의 펌웨어($firmware)가 다음 설정을 알려 주지 않아 저장되지 않았습니다: $settings. 이 백업을 복원해도 무전기의 해당 설정은 그대로 유지됩니다.';
  }

  @override
  String get settings_backupParseFailed =>
      '백업 데이터를 읽지 못했습니다. 올바른 MeshTrax 백업 파일인지 확인하세요.';

  @override
  String settings_restoringContacts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '연락처 $count개 복원 중...',
    );
    return '$_temp0';
  }

  @override
  String get settings_contactsRestored => '연락처를 복원했습니다.';

  @override
  String get settings_restoreConfirmTitle => '이 무전기를 복원할까요?';

  @override
  String settings_restoreBackupOf(String name, int contacts, int channels) {
    String _temp0 = intl.Intl.pluralLogic(
      contacts,
      locale: localeName,
      other: '$contacts개',
    );
    String _temp1 = intl.Intl.pluralLogic(
      channels,
      locale: localeName,
      other: '$channels개',
    );
    return '\"$name\"의 백업(연락처 $_temp0, 채널 $_temp1).';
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
      other: '$contacts개',
    );
    String _temp1 = intl.Intl.pluralLogic(
      channels,
      locale: localeName,
      other: '$channels개',
    );
    return '\"$name\"의 백업($made 생성, 연락처 $_temp0, 채널 $_temp1).';
  }

  @override
  String get settings_restoreReplaces =>
      '연결된 무전기의 신원, 이름, 무선 설정, 채널, 연락처가 모두 바뀝니다. 되돌릴 수 없습니다.';

  @override
  String get settings_restoreReplacesOrApp =>
      '연결된 무전기의 신원, 이름, 무선 설정, 채널, 연락처가 모두 바뀝니다. 이 앱의 설정도 백업에 있는 설정으로 덮어쓸 수 있습니다. 되돌릴 수 없습니다.';

  @override
  String get settings_restoreNoIdentity =>
      '이 백업에는 신원 키가 없으므로 무전기는 현재 신원을 유지합니다.';

  @override
  String settings_restoreNewerFirmware(String backup, String radio) {
    return '이 백업은 이 무전기($radio)보다 새 펌웨어($backup)를 쓰는 무전기에서 만들었습니다. 이 무전기에 없는 설정은 그대로 둡니다.';
  }

  @override
  String get settings_restoreRadioOnly => '무전기만';

  @override
  String get settings_restoreRadioAndApp => '무전기 + 앱 설정';

  @override
  String get settings_restoreAction => '복원';

  @override
  String get settings_restoreStarting => '시작하는 중...';

  @override
  String get settings_restoring => '복원 중';

  @override
  String get settings_restoreStepIdentity => '신원 복원 중...';

  @override
  String settings_restoreStepSettings(int done, int total) {
    return '설정 쓰는 중 ($done/$total)...';
  }

  @override
  String settings_restoreStepChannels(int done, int total) {
    return '채널 쓰는 중 ($done/$total)...';
  }

  @override
  String settings_restoreStepRemoveContacts(int done, int total) {
    return '백업에 없는 연락처 삭제 중 ($done/$total)...';
  }

  @override
  String settings_restoreStepContacts(int done, int total) {
    return '연락처 쓰는 중 ($done/$total)...';
  }

  @override
  String get settings_restoreStepResync => '무전기를 다시 읽는 중...';

  @override
  String settings_restoreFailed(String error) {
    return '복원 실패: $error';
  }

  @override
  String settings_restoreSummaryCounts(int contacts, int channels) {
    String _temp0 = intl.Intl.pluralLogic(
      contacts,
      locale: localeName,
      other: '$contacts개',
    );
    String _temp1 = intl.Intl.pluralLogic(
      channels,
      locale: localeName,
      other: '$channels개',
    );
    return '연락처 $_temp0와 채널 $_temp1를 복원했습니다.';
  }

  @override
  String get settings_restoreIdentityRestored =>
      '이제 무전기가 백업된 신원을 사용합니다. 원래 무전기가 아직 설정되어 있다면 둘 중 하나만 켜 두세요.';

  @override
  String get settings_restoreIdentityUnsupported =>
      '이 무전기의 펌웨어는 신원 키 가져오기를 허용하지 않으므로 자체 신원을 유지합니다.';

  @override
  String get settings_restoreIdentityMissing =>
      '백업에 신원 키가 없으므로 무전기는 자체 신원을 유지합니다.';

  @override
  String settings_restoreContactsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '백업에 없던 연락처 $count개를 무전기에서 삭제했습니다.',
    );
    return '$_temp0';
  }

  @override
  String settings_restoreChannelsDropped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '채널 $count개가 이 무전기에 들어가지 않아 건너뛰었습니다.',
    );
    return '$_temp0';
  }

  @override
  String settings_restoreProblems(String list) {
    return '문제:\n$list';
  }

  @override
  String settings_restoreLeftUnchanged(String list) {
    return '변경하지 않음:\n$list';
  }

  @override
  String get settings_restoreRestartApp => '복원한 앱 설정을 모두 적용하려면 앱을 다시 시작하세요.';

  @override
  String get settings_restoreFinishedWithProblems => '복원이 끝났지만 문제가 있습니다';

  @override
  String get settings_restoreComplete => '복원 완료';

  @override
  String get settings_restoreRestartRadio => '무전기 다시 시작';

  @override
  String get settings_restoreDone => '완료';

  @override
  String get nearby_listening => '듣는 중...';

  @override
  String get nearby_repeater => '리피터';

  @override
  String get nearby_up => '↑ 상향';

  @override
  String get nearby_down => '↓ 하향';

  @override
  String get nearby_waiting => '응답을 기다리는 중...';

  @override
  String get nearby_noneHeard => '아직 들린 리피터가 없습니다.';

  @override
  String get nearby_asking => '내 신호를 들을 수 있는 리피터에 묻는 중...';

  @override
  String nearby_answeredSoFar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '지금까지 리피터 $count개가 응답...',
    );
    return '$_temp0';
  }

  @override
  String get nearby_tapDiscover => 'Discover를 누르면 지금 내 신호를 들을 수 있는 리피터를 묻습니다.';

  @override
  String nearby_noAnswer(String ago) {
    return '응답한 리피터가 없습니다($ago 전). 리피터는 2분마다 최대 4번만 응답하므로 잠시 후 다시 시도하세요.';
  }

  @override
  String nearby_answeredAgo(int count, String ago) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '리피터 $count개가 응답함($ago 전)',
    );
    return '$_temp0';
  }

  @override
  String nearby_rowAnswered(String ago) {
    return '$ago 전 응답';
  }

  @override
  String nearby_rowHeard(String ago) {
    return '$ago 전 수신';
  }

  @override
  String nearby_shareCode(int count, String code) {
    return '$count개가 $code 공유';
  }

  @override
  String nearby_nearest(String distance) {
    return '가장 가까운 것 $distance';
  }

  @override
  String get nearby_noPosition => '위치 없음';

  @override
  String get nearby_notInContacts => '연락처에 없음';

  @override
  String nearby_ambiguous(int count) {
    return '연락처 $count개가 이 코드를 공유해 어느 것인지 알 수 없습니다';
  }

  @override
  String get nearby_codeOnly => '코드만 알려져 있습니다. 로그인하려면 Discover를 쓰세요';

  @override
  String contacts_autoAdded(String name) {
    return '$name을(를) 연락처에 자동으로 추가했습니다.';
  }

  @override
  String contacts_couldNotSave(String name) {
    return '$name을(를) 연락처에 저장하지 못했습니다.';
  }

  @override
  String get qr_cameraNotSupported => '카메라를 지원하지 않습니다.\n갤러리 버튼을 사용하세요.';

  @override
  String get qr_cameraPermissionDenied =>
      '카메라 권한이 거부되었습니다.\n설정에서 카메라 접근을 허용하세요.';

  @override
  String get qr_cameraUnsupportedDevice => '이 기기에서는 카메라를 지원하지 않습니다.';

  @override
  String qr_cameraFailed(String details) {
    return '카메라를 시작하지 못했습니다.\n$details';
  }

  @override
  String get map_failedToLoad => '지도를 불러오지 못했습니다.';

  @override
  String get offlineMaps_startFailed => '다운로드를 시작하지 못했습니다';

  @override
  String get offlineMaps_restartFailed => '다운로드를 다시 시작하지 못했습니다';

  @override
  String get offlineMaps_installFailed => '지도를 설치하지 못했습니다';

  @override
  String get offlineMaps_copyDriveRemoved => '드라이브가 제거되었습니다';

  @override
  String get terms_title => '커뮤니티 가이드라인';

  @override
  String get terms_body =>
      'MeshTrax로 분산형 LoRa 메시에서 메시지를 주고받을 수 있습니다. 계속하면 이용 약관에 동의하게 됩니다.\n\n• 불쾌하거나 모욕적이거나 괴롭히거나 불법적인 콘텐츠는 금지됩니다.\n• 그런 콘텐츠와 행동은 절대 용납되지 않습니다.\n• 어떤 메시지에서든 콘텐츠를 신고하고 사용자를 차단할 수 있습니다.\n\n콘텐츠는 기기 사이에서 직접 전달되며, 개발자는 이를 호스팅하거나 관리하지 않지만 신고에는 대응합니다. 전체 약관은 설정 → 개인정보에서 볼 수 있습니다.';

  @override
  String get terms_decline => '거부';

  @override
  String get terms_agree => '동의';

  @override
  String get report_noEmailApp => '신고를 보낼 이메일 앱이 없습니다.';

  @override
  String get offlineMaps_fileMissing => '다운로드한 파일이 없습니다';

  @override
  String get offlineMaps_checkFailed => '파일 확인에 실패했습니다';

  @override
  String get offlineMaps_notOnDrive => '파일이 드라이브에 없습니다';

  @override
  String get offlineMaps_copyFailed => '드라이브에서 복사하지 못했습니다';

  @override
  String get offlineMaps_couldNotCheck => '다운로드한 파일을 확인하지 못했습니다';

  @override
  String get offlineMaps_noConnection => '서버에 연결할 수 없습니다';

  @override
  String get offlineMaps_storageOrNetworkError => '저장 공간 또는 네트워크 오류';

  @override
  String get offlineMaps_badAddress => '다운로드 주소가 올바르지 않습니다';

  @override
  String get offlineMaps_resumeFailed => '멈춘 곳부터 다운로드를 이어 가지 못했습니다';

  @override
  String get offlineMaps_unknownError => '알 수 없는 오류';

  @override
  String get offlineMaps_fileInstallFailed => '다운로드한 파일을 설치하지 못했습니다';

  @override
  String get healthRule_radioNameTitle => '무전기가 아직 기본 이름을 쓰고 있습니다';

  @override
  String get healthRule_radioNameWhy =>
      '무전기가 아직 문자와 숫자로 된 기본 이름을 쓰고 있어서, 다른 사람들이 당신이 누구인지 알 수 없습니다.';

  @override
  String get healthRule_radioFrequencyTitle => '무전기가 지역 프리셋을 쓰고 있지 않습니다';

  @override
  String get healthRule_radioFrequencyWhy =>
      '무전기 설정이 앱의 어떤 지역 프리셋과도 맞지 않습니다. 지역 메시가 프리셋을 쓴다면, 그 메시를 듣지 못하거나 상대가 내 무전기를 듣지 못할 수 있습니다.';

  @override
  String get healthRule_radioFactorySettingsTitle => '무전기가 아직 공장 출고 주파수입니다';

  @override
  String get healthRule_radioFactorySettingsWhy =>
      'EU, 영국, 스위스 밖에서는 지역 메시를 듣고 상대도 나를 들을 수 있도록 내 지역의 프리셋을 고르세요. 이미 지역 메시와 맞는다면 \'다시 표시 안 함\'을 누르세요.';

  @override
  String get healthRule_radioPositionTitle => '무전기에 위치가 없습니다';

  @override
  String get healthRule_radioGpsTitle => 'GPS가 꺼져 있습니다';

  @override
  String get healthRule_radioGpsFix => 'GPS를 켭니다.';

  @override
  String get healthRule_radioAutoAddUsersTitle => '사용자 자동 추가가 꺼져 있습니다';

  @override
  String get healthRule_radioAutoAddUsersWhy =>
      '수신한 사람들이 무전기에 저장되지 않으며, 무전기는 저장된 연락처의 다이렉트 메시지만 읽을 수 있습니다. 새로운 사람은 내가 추가하기 전까지 연락할 수 없습니다.';

  @override
  String get healthRule_radioAutoAddUsersFix => '사용자 자동 추가를 켭니다.';

  @override
  String get healthRule_radioAutoAddRepeatersTitle => '리피터 자동 추가가 켜져 있습니다';

  @override
  String get healthRule_radioAutoAddRepeatersWhy =>
      '수신한 리피터마다 무전기의 제한된 연락처 목록에서 자리를 차지해, 사람을 위한 자리가 줄어듭니다. 앱은 수신한 리피터를 계속 목록에 보여 주므로, 필요할 때 하나를 추가하면 됩니다.';

  @override
  String get healthRule_radioAutoAddRepeatersFix => '리피터 자동 추가를 끕니다.';

  @override
  String get healthRule_radioAutoAddRoomsTitle => '방 서버 자동 추가가 켜져 있습니다';

  @override
  String get healthRule_radioAutoAddRoomsWhy =>
      '수신한 방 서버마다 무전기의 제한된 연락처 목록에서 자리를 차지해, 사람을 위한 자리가 줄어듭니다. 앱은 수신한 방 서버를 계속 목록에 보여 주므로, 사용하는 것만 추가하면 됩니다.';

  @override
  String get healthRule_radioAutoAddRoomsFix => '방 서버 자동 추가를 끕니다.';

  @override
  String get healthRule_radioAutoAddSensorsTitle => '센서 자동 추가가 켜져 있습니다';

  @override
  String get healthRule_radioAutoAddSensorsWhy =>
      '수신한 센서마다 무전기의 제한된 연락처 목록에서 자리를 차지해, 사람을 위한 자리가 줄어듭니다. 앱은 수신한 센서를 계속 목록에 보여 주므로, 사용하는 것만 추가하면 됩니다.';

  @override
  String get healthRule_radioAutoAddSensorsFix => '센서 자동 추가를 끕니다.';

  @override
  String get healthRule_radioAutoAddOverwriteOldestTitle =>
      '가장 오래된 연락처 덮어쓰기가 꺼져 있습니다';

  @override
  String get healthRule_radioAutoAddOverwriteOldestWhy =>
      '연락처 목록이 가득 차면 새 연락처가 저장되지 않습니다. 이 설정은 즐겨찾기가 아닌 가장 오래된 연락처를 바꿔서 자리를 만듭니다. 바뀐 연락처는 메시지를 다 읽으면 채팅에서 사라지지만, 메시지는 남아 있습니다. 답장하면 다시 추가됩니다.';

  @override
  String get healthRule_radioAutoAddOverwriteOldestFix =>
      '가장 오래된 연락처 덮어쓰기를 켭니다.';

  @override
  String get healthRule_radioClientRepeatTitle =>
      '이 무전기가 다른 사람의 트래픽을 중계하고 있습니다';

  @override
  String get healthRule_radioClientRepeatWhy =>
      '클라이언트 리피트가 켜져 있습니다. 휴대폰에 연결된 무전기가 중계하면 메시에 잡음이 늘고 배터리도 더 빨리 닳습니다.';

  @override
  String get healthRule_radioPathHashWidthTitle => '무전기가 1바이트 리피터 코드를 쓰고 있습니다';

  @override
  String get healthRule_radioPathHashWidthWhy =>
      '1바이트 코드는 너무 많은 리피터가 같은 코드를 쓰기 때문에 Pathfinder가 학습할 수 없어 제대로 작동하지 않습니다. 2바이트 코드로 바꾸세요. 펌웨어가 1.14보다 오래된 리피터는 이 코드를 전달하지 않습니다.';

  @override
  String get healthRule_radioPathHashWidthFix => '이 무전기를 2바이트 리피터 코드로 바꿉니다.';

  @override
  String healthRule_radioFirmwareTitle(String version) {
    return '무전기 펌웨어가 $version보다 오래되었습니다';
  }

  @override
  String get healthRule_radioFirmwareWhy =>
      '새 펌웨어는 버그를 고치고 이 앱이 쓸 수 있는 기능을 더합니다. 업데이트하려면 Chrome이나 Edge가 있는 컴퓨터가 필요합니다.';

  @override
  String get healthRule_firmwareFlasher => '펌웨어 플래셔 열기';

  @override
  String get healthRule_radioTraxFirmwareTitle =>
      '이 무전기는 중계할 수 없어 TRAX 모드가 작동하지 않습니다';

  @override
  String get healthRule_radioTraxFirmwareWhy =>
      'TRAX 모드에서는 무전기가 그룹을 위해 중계해야 하며, 여기에는 펌웨어 1.13 이상이 필요합니다. 현장에서는 업데이트할 인터넷이 없으니 출발 전에 업데이트하세요.';

  @override
  String get healthRule_radioClockTitle => '무전기 시계가 많이 틀립니다';

  @override
  String get healthRule_radioClockWhy =>
      '무전기는 자신의 광고와 각 연락처를 마지막으로 수신한 시각에 자신의 시간을 붙입니다. 시계가 많이 틀리면 다른 무전기에서 내 시간이 잘못 보이거나 내 광고가 무시될 수 있습니다.';

  @override
  String get healthRule_radioClockFix => '이 기기에 맞춰 무전기 시계를 설정합니다.';

  @override
  String get healthRule_radioClockAhead =>
      '무전기 시계가 이 기기보다 빠릅니다. 펌웨어는 시계를 되돌리지 않으므로 앱에서 고칠 수 없습니다.';

  @override
  String get healthRule_radioContactsFullTitle => '연락처 테이블이 거의 가득 찼습니다';

  @override
  String get healthRule_radioContactsFullWhy =>
      '무전기의 연락처 목록이 가득 차면, 즐겨찾기가 아닌 가장 오래된 연락처를 덮어쓰지 않는 한 새로운 사람을 추가할 수 없습니다.';

  @override
  String get healthRule_radioStorageFullTitle => '무전기 저장 공간이 거의 가득 찼습니다';

  @override
  String get healthRule_radioStorageFullWhy =>
      '무전기는 연락처와 설정을 작은 플래시 저장소에 보관합니다. 가득 차면 저장이 실패할 수 있습니다.';

  @override
  String get healthRule_radioBatteryLowTitle => '무전기 배터리가 부족합니다';

  @override
  String get healthRule_radioChannelsTitle => '채널 슬롯을 확인해야 합니다';

  @override
  String get healthRule_radioChannelsWhy =>
      '두 슬롯이 같은 키를 쓰거나, 키가 있는 슬롯에 이름이 없거나, 두 채널이 전파상으로 똑같아 보입니다. 자세한 내용은 아래에 있습니다.';

  @override
  String get healthRule_radioSecondAppTitle => '다른 앱이 이 무전기를 쓰고 있는 것 같습니다';

  @override
  String get healthRule_radioSecondAppWhy =>
      '메시지와 설정이 뒤섞일 수 있습니다. 다른 앱을 닫으세요. 이 경고는 다시 연결할 때까지 남아 있습니다.';

  @override
  String get healthRule_regionsNoPlainNearbyTitle =>
      '근처 리피터가 지역이 있는 메시지만 중계합니다';

  @override
  String get healthRule_regionsNoPlainNearbyWhy =>
      '최근 내 Discover에 응답한 리피터는 Public처럼 지역이 없는 메시지를 전달하지 않습니다. 채널을 그 리피터들이 전달하는 지역에 넣으세요. 설정 → 지역에서 목록을 볼 수 있습니다.';

  @override
  String get healthRule_regionsChannelNotCarriedTitle =>
      '채널의 지역이 근처에서 전달되지 않습니다';

  @override
  String get healthRule_regionsChannelNotCarriedWhy =>
      '최근 내 Discover에 응답한 리피터 중 이 지역들을 전달하는 리피터가 없어서, 이 채널들의 메시지는 범위 안의 무전기까지만 갑니다.';

  @override
  String get healthRule_appMapWifiOnlyTitle => '모바일 데이터로 다운로드가 허용되어 있습니다';

  @override
  String get healthRule_appMapWifiOnlyFix => 'Wi-Fi에서만 다운로드합니다.';

  @override
  String get healthRule_appMapThemeTitle => '지도 테마';

  @override
  String get healthRule_appMapThemeFix => '밝은 지도 테마를 씁니다.';

  @override
  String get healthRule_appNotificationsOffTitle => '알림이 꺼져 있습니다';

  @override
  String get healthRule_appNotificationsOffWhy =>
      '앱이 열려 있지 않으면 새 메시지를 알 수 없습니다.';

  @override
  String get healthRule_appNotificationsOffFix => '알림을 켭니다.';

  @override
  String get healthRule_appNotificationsBlockedTitle => '이 기기가 알림을 차단하고 있습니다';

  @override
  String get healthRule_appNotificationsBlockedWhy =>
      'MeshTrax에서는 알림이 켜져 있지만 이 기기가 일부 알림을 허용하지 않아, 일부 또는 전부가 표시되지 않습니다.';

  @override
  String get healthRule_appSosDndTitle => 'SOS 알림이 방해 금지 모드를 통과하지 못합니다';

  @override
  String get healthRule_appSosDndWhy =>
      '이 휴대폰이 방해 금지 모드일 때 그룹의 누군가가 밤에 SOS를 보내면, 휴대폰이 소리를 내지 않거나 아예 표시하지 않아 잠에서 깨지 못합니다. SOS 알림이 방해 금지 모드를 무시하도록 허용하세요.';

  @override
  String get healthRule_appSosAlarmVolumeTitle => '알람 볼륨이 꺼져 있거나 낮습니다';

  @override
  String get healthRule_appSosAlarmVolumeWhy =>
      'SOS 알림은 벨소리나 미디어 볼륨이 아니라 이 휴대폰의 알람 볼륨, 즉 알람 시계가 쓰는 볼륨으로 울립니다. 꺼져 있거나 낮으면 밤의 SOS에 깨지 못할 수 있습니다.';

  @override
  String get healthRule_appNotifyDmTitle => '다이렉트 메시지 알림이 꺼져 있습니다';

  @override
  String get healthRule_appNotifyDmWhy =>
      '앱이 열려 있지 않으면 누군가 다이렉트 메시지를 보내도 알 수 없습니다.';

  @override
  String get healthRule_appNotifyDmFix => '다이렉트 메시지 알림을 켭니다.';

  @override
  String get healthRule_appNotifyChannelTitle => '채널 메시지 알림이 꺼져 있습니다';

  @override
  String get healthRule_appNotifyChannelWhy =>
      '앱이 열려 있지 않으면 내 채널의 새 메시지를 알 수 없습니다. 너무 붐비는 채널은 그 채널만 음소거하세요.';

  @override
  String get healthRule_appNotifyChannelFix => '채널 메시지 알림을 켭니다.';

  @override
  String get healthRule_appNotifyMentionTitle => '멘션 알림이 꺼져 있습니다';

  @override
  String get healthRule_appNotifyMentionWhy =>
      '누군가 나를 멘션하거나 내게 답장해도 알 수 없습니다. 켜 두면 음소거한 채널에서도 알 수 있습니다.';

  @override
  String get healthRule_appNotifyMentionFix => '멘션 알림을 켭니다.';

  @override
  String get healthRule_appNotifyAdvertTitle => '광고 알림이 켜져 있습니다';

  @override
  String get healthRule_appNotifyAdvertWhy =>
      '새 무전기나 리피터가 수신될 때마다 알림이 와서, 붐비는 메시에서는 금방 쌓입니다.';

  @override
  String get healthRule_appNotifyAdvertFix => '광고 알림을 끕니다.';

  @override
  String get healthRule_appNotifyPublicChannelTitle =>
      'Public 채널이 알림을 보내고 있습니다';

  @override
  String get healthRule_appNotifyPublicChannelWhy =>
      '메시의 누구나 Public에 글을 올릴 수 있어 알림이 자주 올 수 있습니다. 음소거하고 멘션 알림은 켜 두세요. 그러면 누군가 나에게 또는 나에 대해 이야기할 때는 알 수 있습니다.';

  @override
  String get healthRule_appNotifyPublicChannelFix => 'Public 채널을 음소거합니다.';

  @override
  String get healthRule_appMessageTracingTitle => '메시지 추적이 꺼져 있습니다';

  @override
  String get healthRule_appMessageTracingFix => '메시지 추적을 켭니다.';

  @override
  String get healthRule_appDmRetriesTitle => '다이렉트 메시지의 시도 횟수가 너무 적습니다';

  @override
  String get healthRule_appDmRetriesWhy =>
      '시도 횟수가 4회 미만이면 다이렉트 메시지는 경로로 한 번 시도한 뒤 앱이 메시 전체로 플러드합니다. 4회나 5회면 앱에 시도할 경로가 있을 때 먼저 경로로 두 번째 시도를 할 수 있어, 플러드 없이 도착하는 메시지가 늘어납니다. 경로가 없으면 추가 시도는 플러드로 보냅니다.';

  @override
  String get healthRule_appDmRetriesFix => '다이렉트 메시지 시도 횟수를 4회로 설정합니다.';

  @override
  String get healthRule_appChannelRetriesTitle => '채널 메시지 재시도';

  @override
  String get healthRule_appChannelRetriesFix => '채널 메시지 재시도를 1회로 설정합니다.';

  @override
  String get healthRule_appChannelRetriesObserversTitle =>
      '수신되지 않은 채널 메시지에 시도를 더 주세요';

  @override
  String get healthRule_appChannelRetriesObserversWhy =>
      '내 무전기가 채널 메시지를 전달하는 리피터를 듣지 못하면, MeshTrax는 그 메시지를 최대 한 번 다시 보냅니다. \'옵저버로 전송 확인\'을 켜면 먼저 옵저버 서버에 묻고 옵저버가 들은 메시지는 다시 보내지 않으므로, 추가 시도는 정말 나가지 못한 메시지에만 쓰입니다. \'수정\'은 채널 재시도를 2회로 설정합니다.';

  @override
  String get healthRule_appChannelRetriesObserversFix =>
      '채널 메시지 재시도를 2회로 설정합니다.';

  @override
  String get healthRule_appAutoFavoriteTitle => '새 채팅이 즐겨찾기로 설정되지 않습니다';

  @override
  String get healthRule_appAutoFavoriteWhy =>
      '연락처 목록이 가득 차면 무전기는 즐겨찾기가 아닌 연락처를 덮어쓸 수 있습니다. 채팅을 시작할 때 상대를 즐겨찾기로 표시하면 무전기에 남아 있습니다.';

  @override
  String get healthRule_appAutoFavoriteFix => '새 채팅을 자동으로 즐겨찾기로 설정합니다.';

  @override
  String get healthRule_appJumpToOldestUnreadTitle => '채팅이 최신 메시지에서 열립니다';

  @override
  String get healthRule_appJumpToOldestUnreadWhy =>
      '읽지 않은 메시지가 있는 채팅은 가장 최근 메시지에서 열려서 그 이전 메시지를 놓칠 수 있습니다. 가장 오래된 읽지 않은 메시지로 이동하면 아직 읽지 않은 첫 메시지부터 시작합니다.';

  @override
  String get healthRule_appJumpToOldestUnreadFix =>
      '가장 오래된 읽지 않은 메시지로 이동을 켭니다.';

  @override
  String get healthRule_appSenderNameColorsTitle => '채널 보낸 사람 이름이 모두 같은 색입니다';

  @override
  String get healthRule_appSenderNameColorsWhy =>
      '보낸 사람마다 색을 다르게 하면 붐비는 채널에서 누가 무엇을 말했는지 보기 쉬워집니다.';

  @override
  String get healthRule_appSenderNameColorsFix => '보낸 사람 이름 색상을 켭니다.';

  @override
  String get healthRule_appTextFormattingTitle => '텍스트 서식이 꺼져 있습니다';

  @override
  String get healthRule_appTextFormattingWhy =>
      '메시지가 서식 대신 **굵게** 같은 원래 문자 그대로 표시됩니다.';

  @override
  String get healthRule_appTextFormattingFix => '텍스트 서식을 켭니다.';

  @override
  String get healthRule_appAutoConnectTitle => '마지막 무전기 자동 연결이 꺼져 있습니다';

  @override
  String get healthRule_appAutoConnectFix => '마지막 무전기 자동 연결을 켭니다.';

  @override
  String get healthRule_appIncrementalSyncTitle => '연결할 때마다 연락처를 전부 다운로드합니다';

  @override
  String get healthRule_appIncrementalSyncWhy =>
      '앱이 연결할 때마다 연락처 목록 전체를 다운로드하므로, 연락처가 수백 개면 25초가 걸릴 수 있습니다. 증분 동기화는 바뀐 것만 요청하므로 다시 연결하는 속도가 훨씬 빨라집니다.';

  @override
  String get healthRule_appIncrementalSyncFix => '연락처 증분 동기화를 켭니다.';

  @override
  String get healthRule_appPathfinderTitle => 'Pathfinder가 꺼져 있습니다';

  @override
  String get healthRule_appPathfinderWhy =>
      '무전기는 연락처마다 경로를 하나만 기억하고, 그 경로가 실패하면 메시 전체로 플러드합니다. Pathfinder는 무전기가 듣는 모든 것에서 경로를 학습하고, 가장 좋은 경로부터 시도하며, 플러드는 마지막 수단으로만 씁니다. 도움이 되려면 몇 시간 동안 들어야 하며, 경로를 학습하기 전까지 그 연락처로 가는 메시지는 플러드로 보냅니다.';

  @override
  String get healthRule_appPathfinderFix => 'Pathfinder를 켭니다.';

  @override
  String get healthRule_appDebugLogTitle => '앱 디버그 로그가 켜져 있습니다';

  @override
  String get healthRule_appDebugLogWhy =>
      '디버그 로그는 메모리와 파일에 최대 20,000줄을 보관합니다. 문제를 조사하는 중이 아니라면 꺼 두세요.';

  @override
  String get healthRule_appDebugLogFix => '디버그 로그를 끕니다.';

  @override
  String get healthRule_appBatterySleepTitle => '휴대폰이 MeshTrax를 잠재울 수 있습니다';

  @override
  String get healthRule_appBatterySleepWhy =>
      '이 휴대폰은 배터리를 아끼려고 백그라운드 앱을 멈출 수 있으며, 그러면 무전기와의 연결이 끊깁니다. 화면이 꺼져 있을 때 메시지가 더 이상 오지 않을 수 있습니다.';
}
