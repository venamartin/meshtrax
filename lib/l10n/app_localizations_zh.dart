// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get tray_photo => '照片';

  @override
  String get photo_settingsTitle => '照片';

  @override
  String photo_enableHint(String size) {
    return '通过电台发送和查看照片。需要在这部手机上安装 $size 的照片模型。';
  }

  @override
  String photo_sendTitle(String channel) {
    return '发往 $channel 的照片';
  }

  @override
  String get photo_squareIntro => '选择一张照片，然后选择要发送的正方形区域。';

  @override
  String get photo_takePhoto => '拍照';

  @override
  String get photo_choosePhoto => '选择照片';

  @override
  String get photo_chooseAnother => '选择其他照片';

  @override
  String get photo_cropHint => '移动和缩放，直到重要内容填满正方形。';

  @override
  String get photo_preview => '预览';

  @override
  String get photo_changeCrop => '更改裁剪';

  @override
  String get photo_checkingAndCoding => '正在检查并编码照片…';

  @override
  String get photo_modelMissing => '此设备上没有照片模型。要下载它，请在“应用设置”的“消息”中开启“照片”。';

  @override
  String get photo_previewNoMemory => '这里内存不足，无法显示其他人将看到的画面。您仍然可以发送。';

  @override
  String get photo_rebuildingPreview => '正在重建其他人将看到的画面… 约 20 秒';

  @override
  String photo_prepareFailed(String error) {
    return '无法准备照片：$error';
  }

  @override
  String get photo_flaggedNotSent => '这张照片无法发送：未通过安全检查。';

  @override
  String get photo_tagTitle => '标签（可选）';

  @override
  String get photo_blurFaces => '模糊人脸';

  @override
  String photo_facesBlurred(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已模糊 $count 张人脸',
    );
    return '$_temp0';
  }

  @override
  String photo_facesDarkened(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已用灰色遮盖 $count 张人脸：仅模糊时照片未通过安全检查',
    );
    return '$_temp0';
  }

  @override
  String get photo_includePosition => '附上位置';

  @override
  String get photo_noPosition => '您的电台没有位置';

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
    return '$position（精度约 $distance）';
  }

  @override
  String get photo_zeroHop => '零跳';

  @override
  String get photo_subjectOnly => '仅主体';

  @override
  String get photo_autoCrop => '自动裁剪';

  @override
  String get photo_tapWhatMatters => '点按重要的内容。再点按其他内容即可添加。';

  @override
  String get photo_outlining => '正在勾勒轮廓…';

  @override
  String get photo_clearTaps => '清除';

  @override
  String get photo_nothingThere => '那里没有可勾勒的对象。请点按它的中间。';

  @override
  String get photo_zeroHopNearbyOnly => '此频道为“仅附近”';

  @override
  String get photo_repairPacket => '修复包';

  @override
  String photo_sendFigures(int packets, String sendTime) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '$packets 个数据包',
    );
    return '$_temp0 · 发送约需 $sendTime';
  }

  @override
  String photo_seconds(String seconds) {
    return '$seconds 秒';
  }

  @override
  String photo_blockedWaitRepeaters(int packets, int gap, int minutes) {
    return '在 MeshCore 频率上，电台每 $gap 分钟可经转发节点发送一张照片。您可以在 $minutes 分钟后再经转发节点发送一张，或现在以零跳发送一张。';
  }

  @override
  String get photo_send => '发送';

  @override
  String get photo_sending => '正在发送…';

  @override
  String photo_sendingPacket(int sent, int total) {
    return '数据包 $sent/$total';
  }

  @override
  String photo_sendingRepairPacket(int sent, int total) {
    return '数据包 $sent/$total（修复包）';
  }

  @override
  String photo_sendingPacketAgain(int sent, int total) {
    return '数据包 $sent/$total（重发）';
  }

  @override
  String photo_askingObservers(int sent, int total) {
    return '数据包 $sent/$total：正在询问观测站';
  }

  @override
  String photo_waitingForHearer(int sent, int total) {
    return '数据包 $sent/$total：正在等待能收到此电台信号的转发节点';
  }

  @override
  String photo_waitTitle(int minutes) {
    return '$minutes 分钟后可再经转发节点发照片';
  }

  @override
  String photo_waitBody(int packets, int gap) {
    return '在 MeshCore 频率上，照片与所有人共用频率：经转发节点发送一张 $packets 个数据包的照片后，下一张需等待 $gap 分钟。零跳照片只能到达您附近的电台，可以现在发送。';
  }

  @override
  String get photo_zeroHopWaiting => '经转发节点的照片需在上一张之后等待';

  @override
  String photo_getPhotosHint(String size) {
    return '要查看它，这部手机需要照片模型：$size。';
  }

  @override
  String get photo_photosOffHint => '这部手机上的照片功能已关闭。';

  @override
  String get photo_getPhotos => '开启照片';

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
  String get photo_getPhotosTitle => '开启照片？';

  @override
  String photo_getPhotosBody(String size) {
    return 'MeshTrax 会下载照片模型（$size），以便显示您收到的照片。请保持 MeshTrax 打开，直到下载完成；进度也会显示在“应用设置”的“消息”中的“照片”里。';
  }

  @override
  String get photo_getPhotosWifi => '将等待 Wi‑Fi 连接。';

  @override
  String photo_receivingFacts(String id, int got, int total) {
    return '$id · $got/$total 个数据包';
  }

  @override
  String photo_receivingLost(int lost) {
    return '丢失 $lost 个';
  }

  @override
  String get photo_askForRest => '请求补发';

  @override
  String photo_askIn(String time) {
    return '$time 后可请求';
  }

  @override
  String photo_askedFor(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已请求 $count 个数据包',
      one: '已请求 1 个数据包',
    );
    return '$_temp0';
  }

  @override
  String get photo_asking => '正在请求…';

  @override
  String get photo_othersAsked => '已有人请求，等待中';

  @override
  String get photo_askFailed => '无法请求补发';

  @override
  String get photo_waitingToSend => '等待发送';

  @override
  String photo_passedOnSome(int heard, int total) {
    return '已发送 · 转发节点转发了 $total 个数据包中的 $heard 个';
  }

  @override
  String get photo_stopSending => '停止发送';

  @override
  String get photo_sendStopped => '已停止';

  @override
  String photo_notSent(String error) {
    return '未发送：$error';
  }

  @override
  String get photo_errorNotConnected => '未连接电台';

  @override
  String get photo_errorNoAnswer => '电台没有响应';

  @override
  String get photo_errorUnheard => '没有转发节点收到此电台的信号';

  @override
  String photo_errorRefused(int code) {
    return '电台拒绝了一个数据包（错误 $code）';
  }

  @override
  String get photo_confirmTitle => '发送照片';

  @override
  String photo_openChannelTitle(String channel) {
    return '$channel 上的照片';
  }

  @override
  String get photo_openChannelNotEveryone => '这里的大多数人看不到它：只有 MeshTrax 能显示照片。';

  @override
  String photo_openChannelAirtime(String airtime, int messages) {
    return '这张照片占用 $airtime 的空中时间，相当于 $messages 条文本消息。';
  }

  @override
  String get photo_openChannelRepeaters =>
      '每个转发节点转发它时，都会在您周围所有人共用的频率上把整张照片再发一遍。';

  @override
  String get photo_openChannelBetter =>
      '更好的做法：对方在附近时用零跳，或与想看照片的人使用私有频道。裁剪得紧凑些：画面越简单，数据包越少。';

  @override
  String get photo_dontShowAgain => '不再显示';

  @override
  String photo_confirmAirtime(int packets, String airtime, int messages) {
    return '$packets 个数据包，空中时间 $airtime：相当于 $messages 条文本消息。';
  }

  @override
  String photo_confirmOpenChannel(String channel) {
    return '$channel 上使用 MeshTrax 的任何人都能看到它。其他应用不显示照片。';
  }

  @override
  String get photo_confirmFlood => '每个收到它的转发节点都会再发送一次。';

  @override
  String get photo_confirmZeroHop => '零跳：只有直接通信范围内的电台能收到。';

  @override
  String get photo_label => 'AI 重建';

  @override
  String get photo_tapToView => '点按查看';

  @override
  String get photo_enhance => '4 倍增强';

  @override
  String get photo_enhancing => '正在增强…';

  @override
  String get photo_save => '保存';

  @override
  String get photo_saved => '已保存到相册';

  @override
  String get photo_saveFailed => '无法保存照片。';

  @override
  String get photo_details => '关于这张照片';

  @override
  String photo_caption(int bytes) {
    return '由 AI 模型根据 $bytes 字节重建。细节是生成的，而不是传送过来的：标志和文字无法传过来。这不是现场实际情况的记录。';
  }

  @override
  String get photo_enlargedNote => '已在这部手机上增强 4 倍：细节可能是生成的。';

  @override
  String get photo_enlargeNoMemory => '目前可用内存不足，无法放大。请关闭其他应用，然后重试。';

  @override
  String get photo_enlargeFlagged => '放大后的图片未通过安全检查，因此不予显示。';

  @override
  String get photo_enlargeFailed => '无法放大照片。';

  @override
  String get photo_enlargeAutomatically => '自动放大照片';

  @override
  String get photo_enlargeAutomaticallyHint => '关闭：全屏时点按照片即可放大 4 倍。开启：打开时自动放大。';

  @override
  String get photo_liftWaits => '紧急：照片间无需等待';

  @override
  String get photo_liftWaitsHint => '在一小时内，您经转发节点发送的照片无需在上一张之后等待。之后恢复等待。';

  @override
  String photo_liftWaitsLeft(int minutes) {
    return '开启：还剩 $minutes 分钟，之后恢复等待';
  }

  @override
  String get photo_liftWaitsTitle => '解除照片等待？';

  @override
  String get photo_liftWaitsBody =>
      '在 MeshCore 频率上，照片与所有人共用频率，照片之间的等待能为消息留出空闲。请仅在紧急情况下解除：在接下来的一小时内，您经转发节点发送的照片无需等待。之后恢复等待。';

  @override
  String get photo_liftWaitsOn => '开启';

  @override
  String get photo_rebuilding => '正在重建… 约 20 秒';

  @override
  String get photo_hiddenFlagged => '图片已隐藏：被标记为不当内容';

  @override
  String get photo_hiddenReported => '照片已隐藏：您已举报';

  @override
  String get photo_noMemory => '目前内存不足，无法重建这张照片。请关闭其他应用或重启 MeshTrax，然后重试。';

  @override
  String get photo_rebuildFailed => '无法重建这张照片。';

  @override
  String get photo_report => '举报';

  @override
  String photo_block(String name) {
    return '屏蔽 $name';
  }

  @override
  String photo_blockedSender(String name) {
    return '已屏蔽 $name';
  }

  @override
  String get photo_reportTitle => '举报这张照片';

  @override
  String get photo_reportBody =>
      '这张照片会立即在这部手机上永久隐藏，举报会由应用发送给 MeshTrax 开发者，现在发送或在有网络时发送。不会发送您手机上的任何其他内容。';

  @override
  String get photo_reportInclude => '附上照片';

  @override
  String get photo_reportIncludeHint => '照片的编码，几百字节，可据此重建照片。不是图片本身。';

  @override
  String get photo_reportReason => '有什么问题？（可选）';

  @override
  String get photo_reportedSent => '照片已隐藏，举报已发送。谢谢。';

  @override
  String get photo_reportedQueued => '照片已隐藏。举报将在有网络时发送。';

  @override
  String photo_reportPending(String name) {
    return '照片举报：$name';
  }

  @override
  String get photo_reportPendingHint => '等待网络以发送';

  @override
  String get photo_reportStillWaiting => '仍然没有网络。稍后会发送。';

  @override
  String get photo_autoRebuild => '自动重建收到的照片';

  @override
  String get photo_autoRebuildHint =>
      '关闭：点按照片即可重建。开启：只要 MeshTrax 处于打开状态且手机内存足够，每张照片一到就会重建。';

  @override
  String get photo_modelTitle => '照片模型';

  @override
  String photo_modelProgress(String done, String total) {
    return '$done / $total';
  }

  @override
  String get photo_modelChecking => '正在检查下载…';

  @override
  String get photo_modelRetrying => '正在重试…';

  @override
  String get photo_modelPaused => '已暂停';

  @override
  String get photo_modelWaitingWifi => '等待中：下载会等待 Wi‑Fi 连接';

  @override
  String get photo_modelWaiting => '等待中…';

  @override
  String photo_modelInstalled(String size) {
    return '已在本设备上（$size）';
  }

  @override
  String photo_modelFailed(String error) {
    return '下载失败：$error';
  }

  @override
  String get photo_modelNoReason => '未提供原因';

  @override
  String photo_modelNeeded(String size) {
    return '发送和重建照片所需：$size';
  }

  @override
  String get photo_keepOpen => '请保持 MeshTrax 打开，直到下载完成。进度也会显示在“离线地图”中。';

  @override
  String photo_licencesLink(String poweredBy) {
    return '$poweredBy · 许可证';
  }

  @override
  String get photo_cancelDownload => '取消下载';

  @override
  String get photo_downloadModel => '下载照片模型';

  @override
  String get photo_tryAgain => '重试';

  @override
  String get photo_deleteModel => '删除照片模型';

  @override
  String get photo_downloadLicences => '下载许可证文本';

  @override
  String get photo_deleteModelTitle => '删除照片模型？';

  @override
  String photo_deleteModelBody(String size) {
    return '在重新下载（$size）之前，将无法发送或重建照片。';
  }

  @override
  String get photo_keep => '保留';

  @override
  String photo_downloadName(int index, int count) {
    return '照片模型（$index/$count）';
  }

  @override
  String photo_downloadLicenceName(int index, int count) {
    return '照片模型许可证（$index/$count）';
  }

  @override
  String get photo_licencesTitle => '照片模型许可证';

  @override
  String get photo_licencesIntro =>
      '重建照片的模型基于 Stability AI 的 SD-Turbo，并使用 AEIC 图像编解码器和 AdcSR 的解码器；安全检查使用基于 SwiftFormer 的图像分类器。以下是它们附带的声明和许可证。';

  @override
  String get photo_licencesMissing => '许可证文本会随照片模型一起下载。';

  @override
  String photo_message(String id) {
    return '📷 照片 $id';
  }

  @override
  String photo_messageWithTag(String id, String tag) {
    return '📷 照片 $id · $tag';
  }

  @override
  String photo_incomplete(String id, int got, int total) {
    return '📷 照片 $id 不完整：$got/$total 个数据包';
  }

  @override
  String get photo_incompleteTitle => '照片不完整';

  @override
  String photo_unreadable(String id) {
    return '📷 无法读取照片 $id';
  }

  @override
  String photo_needsNewer(String id) {
    return '📷 照片 $id 需要更新版本的 MeshTrax';
  }

  @override
  String photo_unknownSender(String id) {
    return '节点 $id';
  }

  @override
  String get photo_chatPhoto => '📷 照片';

  @override
  String get photo_cameraDenied => 'MeshTrax 无法使用相机。您可以在手机设置中允许。';

  @override
  String photo_pickFailed(String error) {
    return '未获取到照片：$error';
  }

  @override
  String get appTitle => 'MeshTrax';

  @override
  String get nav_chats => '聊天';

  @override
  String get chats_title => '聊天';

  @override
  String get newChat_title => '选择联系人';

  @override
  String newChat_contactCount(int count) {
    return '$count 个联系人';
  }

  @override
  String get newChat_myContacts => '我的联系人';

  @override
  String get newChat_discovered => '已发现';

  @override
  String get repeaters_title => '管理转发节点';

  @override
  String repeaters_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个转发节点',
      one: '1 个转发节点',
    );
    return '$_temp0';
  }

  @override
  String repeaters_countOf(int shown, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个转发节点',
      one: '1 个转发节点',
    );
    return '$_temp0中的 $shown 个';
  }

  @override
  String get repeaters_deleteTitle => '删除转发节点';

  @override
  String get repeaters_olderThan => '超过';

  @override
  String get repeaters_anyAge => '不限';

  @override
  String repeaters_age(int hours, int days) {
    return '$hours 小时（$days 天）';
  }

  @override
  String get repeaters_favoritesKept => '收藏的转发节点会保留。';

  @override
  String repeaters_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已删除 $count 个转发节点',
      one: '已删除 1 个转发节点',
    );
    return '$_temp0';
  }

  @override
  String get nav_contacts => '联系人';

  @override
  String get nav_channels => '频道';

  @override
  String get nav_map => '地图';

  @override
  String get common_cancel => '取消';

  @override
  String get common_syncing_device_info => '正在读取设备信息...';

  @override
  String get common_syncing_contacts => '正在读取联系人...';

  @override
  String get common_syncing_channels => '正在读取频道...';

  @override
  String get common_syncing_messages => '正在读取消息...';

  @override
  String get common_ok => '确定';

  @override
  String get common_experimental => '实验性';

  @override
  String get common_connect => '连接';

  @override
  String get common_unknownDevice => '未知设备';

  @override
  String get common_save => '保存';

  @override
  String get common_delete => '删除';

  @override
  String get common_deleteAll => '删除全部';

  @override
  String get common_close => '关闭';

  @override
  String get common_edit => '编辑';

  @override
  String get common_add => '添加';

  @override
  String get common_settings => '设置';

  @override
  String get common_disconnect => '断开';

  @override
  String get common_connected => '已连接';

  @override
  String get common_disconnected => '已断开';

  @override
  String get common_connectionLost => '连接已断开。正在重新连接...';

  @override
  String get common_reconnecting => '正在重新连接...';

  @override
  String get common_create => '创建';

  @override
  String get common_continue => '继续';

  @override
  String get common_share => '分享';

  @override
  String get common_copy => '复制';

  @override
  String get common_retry => '重试';

  @override
  String get common_hide => '隐藏';

  @override
  String get common_remove => '移除';

  @override
  String get common_enable => '启用';

  @override
  String get common_disable => '禁用';

  @override
  String get common_reboot => '重启';

  @override
  String get common_loading => '正在加载...';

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
  String get scanner_title => '连接设备';

  @override
  String get connectionChoiceUsbLabel => 'USB';

  @override
  String get connectionChoiceBluetoothLabel => '蓝牙';

  @override
  String get connectionChoiceTcpLabel => 'TCP';

  @override
  String get tcpScreenTitle => '通过 TCP 连接';

  @override
  String get tcpHostLabel => 'IP地址';

  @override
  String get tcpHostHint => '192.168.40.10';

  @override
  String get tcpPortLabel => '端口';

  @override
  String get tcpPortHint => '5000';

  @override
  String get tcpStatus_notConnected => '输入目标地址，然后连接';

  @override
  String tcpStatus_connectingTo(String endpoint) {
    return '连接到 $endpoint...';
  }

  @override
  String get tcpErrorHostRequired => '需要提供IP地址。';

  @override
  String get tcpErrorPortInvalid => '端口号必须在 1 到 65535 之间。';

  @override
  String get tcpErrorUnsupported => '此平台不支持 TCP 传输。';

  @override
  String get tcpErrorTimedOut => 'TCP 连接超时。';

  @override
  String tcpConnectionFailed(String error) {
    return 'TCP 连接失败：$error';
  }

  @override
  String get usbScreenTitle => '通过USB连接';

  @override
  String get usbScreenSubtitle => '选择已检测到的串行设备，并直接连接到您的 MeshCore 节点。';

  @override
  String get usbScreenStatus => '选择一个 USB 设备';

  @override
  String get usbScreenNote => 'USB 串行接口在支持的 Android 设备和桌面平台上处于活动状态。';

  @override
  String get usbScreenEmptyState => '未找到任何 USB 设备。请插入一个，然后刷新。';

  @override
  String get usbErrorPermissionDenied => '拒绝了USB权限。';

  @override
  String get usbErrorDeviceMissing => '所选的USB设备已不再可用。';

  @override
  String get usbErrorInvalidPort => '选择一个有效的USB设备。';

  @override
  String get usbErrorBusy => '还有一个 USB 连接请求正在进行中。';

  @override
  String get usbErrorNotConnected => '没有连接任何USB设备。';

  @override
  String get usbErrorOpenFailed => '未能打开所选的USB设备。';

  @override
  String get usbErrorConnectFailed => '未能连接到所选的USB设备。';

  @override
  String get usbErrorUnsupported => '此平台不支持USB串行通信。';

  @override
  String get usbErrorNativeLibraryMissing =>
      '此版本缺少 USB 串口库，无法打开 USB 设备。请重新安装 MeshTrax，或报告此版本有问题。';

  @override
  String get usbErrorBrowserUnsupported =>
      '此浏览器不支持 Web Serial。请通过 HTTPS（或 localhost）使用 Chrome 或 Edge。';

  @override
  String get usbErrorAlreadyActive => 'USB 连接已建立。';

  @override
  String get usbErrorNoDeviceSelected => '未选择任何 USB 设备。';

  @override
  String get usbErrorPortClosed => 'USB 连接未建立。';

  @override
  String get usbErrorConnectTimedOut => '连接超时。请确保设备已安装 USB 伴侣固件。';

  @override
  String get usbFallbackDeviceName => 'USB 串口设备';

  @override
  String get usbStatus_notConnected => '选择一个 USB 设备';

  @override
  String get usbStatus_connecting => '连接USB设备...';

  @override
  String get usbStatus_searching => '正在搜索 USB 设备...';

  @override
  String usbConnectionFailed(String error) {
    return 'USB 连接失败：$error';
  }

  @override
  String get scanner_scanning => '正在搜索设备...';

  @override
  String get scanner_connecting => '正在连接...';

  @override
  String get scanner_disconnecting => '断开连接...';

  @override
  String get scanner_notConnected => '未连接';

  @override
  String scanner_connectedTo(String deviceName) {
    return '已连接到 $deviceName';
  }

  @override
  String get scanner_showAllDevices => '显示所有蓝牙设备';

  @override
  String get scanner_showMeshCoreOnly => '仅显示 MeshCore 电台';

  @override
  String get scanner_radioNotResponding =>
      '电台没有响应。可能需要先配对：打开蓝牙设置，添加该电台并输入其 PIN，然后重试。';

  @override
  String get scanner_pairingFailed =>
      '蓝牙配对已取消或失败。请确保没有其他设备（例如您的手机）连接着该电台，然后重试并输入其 PIN。';

  @override
  String scanner_connectionFailed(String error) {
    return '连接失败：$error';
  }

  @override
  String get scanner_stop => '停止';

  @override
  String get scanner_scan => '扫描';

  @override
  String get scanner_scanFromImage => '从图片扫描';

  @override
  String get scanner_noQrFoundInImage => '图片中未找到有效的二维码';

  @override
  String get scanner_bluetoothOff => '蓝牙已关闭';

  @override
  String get scanner_bluetoothOffMessage => '请开启蓝牙以搜索设备';

  @override
  String get scanner_chromeRequired => '需要 Chrome 浏览器';

  @override
  String get scanner_chromeRequiredMessage =>
      '此 Web 应用程序需要 Google Chrome 或基于 Chromium 的浏览器以支持蓝牙。';

  @override
  String get scanner_enableBluetooth => '启用蓝牙';

  @override
  String get device_quickSwitch => '快速切换';

  @override
  String get device_meshcore => 'MeshCore';

  @override
  String get healthCheck_title => '健康检查';

  @override
  String get healthCheck_subtitle => '检查应用和电台设置';

  @override
  String get healthCheck_running => '正在检查设置…';

  @override
  String get healthCheck_waitingForSync => '电台仍在同步。同步完成后将开始检查。';

  @override
  String get healthCheck_noRadio => '未连接电台，因此未检查电台设置。';

  @override
  String get healthCheck_partial => '部分电台设置无法读取，因此这些结果可能不是最新的。请稍后再检查一次。';

  @override
  String get healthCheck_allClear => '一切正常。';

  @override
  String get healthCheck_problems => '问题';

  @override
  String get healthCheck_suggestions => '建议';

  @override
  String get healthCheck_tips => '提示';

  @override
  String healthCheck_passed(int count) {
    return '通过的检查：$count';
  }

  @override
  String get healthCheck_runAgain => '再次检查';

  @override
  String get healthCheck_fix => '修复';

  @override
  String get healthCheck_fixFailed => '更改未生效。请检查电台连接后重试。';

  @override
  String get healthCheck_openFailed => '无法打开该设置页面。请在设备设置中更改。';

  @override
  String get healthCheck_hide => '不再显示';

  @override
  String healthCheck_showHidden(int count) {
    return '显示已隐藏的项目：$count';
  }

  @override
  String healthCheck_fixAll(int count) {
    return '全部修复（$count）';
  }

  @override
  String get healthCheck_fixAllConfirm => '要进行这些更改吗？';

  @override
  String get healthCheck_promptTitle => '要运行健康检查吗？';

  @override
  String get healthCheck_promptBody => '查看应用和电台设置中可以改进的地方，包括减少通知的方法。';

  @override
  String get healthCheck_promptBodyDesktop => '查看应用和电台设置中可以改进的地方。';

  @override
  String get healthCheck_promptRun => '运行检查';

  @override
  String get healthCheck_promptLater => '以后再说';

  @override
  String get settings_title => '设置';

  @override
  String get trax_title => 'TRAX';

  @override
  String get trax_isOn => 'TRAX 模式已开启';

  @override
  String get trax_isOff => 'TRAX 模式已关闭';

  @override
  String get trax_intro => '将电台切换到小组的频率。退出前，常规网状网络听不到你。';

  @override
  String get trax_now => '当前';

  @override
  String get trax_inTrax => 'TRAX 模式';

  @override
  String get trax_repeatOn => '“离网重复”已开启';

  @override
  String get trax_savedNote => '“退出 TRAX”会恢复你的设置。';

  @override
  String trax_until(String time) {
    return '直到 $time';
  }

  @override
  String get trax_noEnd => '请在 TRAX 设置中设定行程结束时间。';

  @override
  String get trax_tellsNot => '不通知小组。';

  @override
  String get trax_noChannel => '请在 TRAX 设置中选择行程频道，或关闭“通知小组”。';

  @override
  String get trax_trailhead => '请在出发点、电台获得 GPS 定位后切换。';

  @override
  String get trax_settings => 'TRAX 设置';

  @override
  String get trax_switch => '切换到 TRAX';

  @override
  String trax_heard(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'TRAX 上听到 ($count)：$names',
      zero: 'TRAX 上还没有听到任何人',
    );
    return '$_temp0';
  }

  @override
  String get trax_checkAgain => '再次检查';

  @override
  String get trax_noSaved => '这部手机上没有保存的设置：“退出 TRAX”会询问恢复到哪个预设。';

  @override
  String get trax_leave => '退出 TRAX';

  @override
  String get trax_unsupported => '此电台的固件无法为他人转发。请更新固件以使用 TRAX 模式。';

  @override
  String get trax_stepTelling => '正在通知小组…';

  @override
  String get trax_stepSwitching => '正在切换…';

  @override
  String get trax_stepChecking => '正在发送小组检查…';

  @override
  String get trax_stepLeaving => '正在退出…';

  @override
  String get trax_errorBusy => '电台仍在忙。请稍后再试。';

  @override
  String get trax_errorRefused => '电台未接受这些设置。没有任何更改。';

  @override
  String trax_errorNotAllowed(String mhz) {
    return '此电台无法在 $mhz MHz 上转发。';
  }

  @override
  String get trax_unconfirmed => 'TRAX 消息未确认。请通过其他方式通知小组。';

  @override
  String get trax_preset => '预设';

  @override
  String get trax_presetMesh => '与网状网络相同';

  @override
  String get trax_presetLongRange => '远距离';

  @override
  String get trax_presetLongRangeHint => '传得稍远；消息耗时约 3 倍。';

  @override
  String get trax_tripChannel => '行程频道';

  @override
  String get trax_tripChannelHint => '仅限私人频道';

  @override
  String get trax_none => '无';

  @override
  String get trax_tripEnds => '行程结束';

  @override
  String get trax_notSet => '未设置';

  @override
  String get trax_tellGroup => '通知小组';

  @override
  String get trax_tellGroupHint => '在行程频道发布消息；其他人轻点一下即可跟随。';

  @override
  String get trax_keepTrack => '保留我的轨迹';

  @override
  String get trax_keepTrackHint => '您和行程成员看到的您的轨迹线能回溯多久。更早的部分会在每部手机上删除。';

  @override
  String trax_keepTrackHours(int hours) {
    return '$hours 小时';
  }

  @override
  String get trax_keepTrackWeek => '1 周';

  @override
  String get trax_icon => '您的图标';

  @override
  String get trax_iconHint => '您在行程成员地图上的显示方式。';

  @override
  String get trax_iconHike => '徒步';

  @override
  String get trax_iconVehicle => '车辆';

  @override
  String get trax_iconBoat => '船';

  @override
  String get trax_iconMotorcycle => '摩托车';

  @override
  String get trax_iconBicycle => '自行车';

  @override
  String get trax_iconAircraft => '飞机';

  @override
  String get trax_iconCamp => '营地';

  @override
  String trax_followBody(String name, String time) {
    return '$name 已切换到 TRAX 模式，直到 $time。你也切换吗？';
  }

  @override
  String trax_followDetail(String settings) {
    return '将电台切换到 $settings。退出前，常规网状网络听不到你。';
  }

  @override
  String get trax_switchToo => '我也切换';

  @override
  String get trax_notNow => '暂不';

  @override
  String trax_leaveBody(String name) {
    return '$name 正在退出 TRAX 模式。你也退出吗？';
  }

  @override
  String get trax_leaveToo => '我也退出';

  @override
  String get trax_stillOn => '仍处于 TRAX 模式。要退出吗？';

  @override
  String get trax_pickPreset => '恢复到哪个预设？';

  @override
  String get trax_pickPresetHint => '这部手机上没有此电台保存的设置：是另一部手机切换的。';

  @override
  String trax_cardOn(String name) {
    return '$name 已切换到 TRAX 模式';
  }

  @override
  String trax_cardOff(String name) {
    return '$name 正在退出 TRAX 模式';
  }

  @override
  String get trax_cardYouOn => '你已切换到 TRAX 模式';

  @override
  String get trax_cardYouOff => '你已退出 TRAX 模式';

  @override
  String get trax_youreOn => '你在 TRAX 上';

  @override
  String get trax_ended => '已结束';

  @override
  String get trax_notificationText => '常规网状网络听不到你。打开 MeshTrax 即可退出。';

  @override
  String get trax_endedTitle => '你的行程已结束';

  @override
  String get trax_endedText => '仍处于 TRAX 模式：常规网状网络听不到你。';

  @override
  String get trip_members => '行程成员';

  @override
  String get trip_pickChannel => '选择一个行程频道：在该频道发言的人都是成员。';

  @override
  String get trip_noPosts => '还没有人在行程频道发言。';

  @override
  String get trip_notContact => '不是此电台的联系人';

  @override
  String get trip_canAsk => '可以询问您的电台';

  @override
  String get trip_addMember => '添加成员';

  @override
  String get trip_askMyRadio => '成员可以询问我的电台';

  @override
  String get trip_askMyRadioHint => '它的位置和电量。会打开 GPS。行程结束后退出 TRAX 时停止。';

  @override
  String trip_shareOff(String setting) {
    return '“$setting”已关闭：成员无法询问。';
  }

  @override
  String get trip_advertsHint => '在 TRAX 模式下。范围内任何人都能读取。';

  @override
  String get trip_sosTitle => '让 SOS 在勿扰模式下也响铃？';

  @override
  String trip_onTrax(int on, int total) {
    return 'TRAX 上 $on/$total';
  }

  @override
  String trip_notHeardYet(String name) {
    return '$name：尚未听到';
  }

  @override
  String trip_asking(String name) {
    return '$name：正在询问其电台…';
  }

  @override
  String trip_noAnswer(String name) {
    return '$name：无应答';
  }

  @override
  String trax_sendingEvery(String minutes) {
    return '您的位置每 $minutes 分钟发送给行程成员。';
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
  String get trax_noChannelData => '这台电台的固件无法把您的位置发送给行程成员。请更新固件。';

  @override
  String get trax_locationsNoChannel => '在 TRAX 设置中选择行程频道即可共享位置。';

  @override
  String trax_memberNoLocation(String name) {
    return '$name：还没有位置';
  }

  @override
  String trax_updateToSee(String name) {
    return '更新 MeshTrax 以查看 $name';
  }

  @override
  String get trax_updateToSeeSomeone => '更新 MeshTrax 以查看此行程中的某位成员';

  @override
  String get trax_mayBeOld => '可能已过时';

  @override
  String get trax_askTrack => '请求轨迹';

  @override
  String trax_trackAsked(String time) {
    return '已于 $time 请求轨迹';
  }

  @override
  String get trax_group => 'TRAX 小组';

  @override
  String get trax_tripChannelLocation => '在 TRAX 模式下，您的位置会发送到这个频道。';

  @override
  String get map_lastHeard => '最近收到';

  @override
  String get map_fromYou => '距您';

  @override
  String get map_heading => '方向';

  @override
  String get map_speed => '速度';

  @override
  String get map_notMoving => '未移动';

  @override
  String map_notMovingSince(String time, int minutes) {
    return '自 $time 起（$minutes 分钟）';
  }

  @override
  String map_stoppedFor(int minutes) {
    return '已停留 $minutes 分钟';
  }

  @override
  String get map_elevation => '海拔';

  @override
  String get map_radioBattery => '电台电量';

  @override
  String get settings_deviceInfo => '设备信息';

  @override
  String get settings_appSettings => '应用设置';

  @override
  String get settings_appSettingsSubtitle => '通知、消息和地图偏好';

  @override
  String get settings_nodeSettings => '节点设置';

  @override
  String get settings_nodeName => '节点名称';

  @override
  String get settings_nodeNameNotSet => '未设置';

  @override
  String get settings_nodeNameHint => '请输入节点名称';

  @override
  String get settings_nodeNameUpdated => '节点名称已更新';

  @override
  String get blePin_title => '蓝牙 PIN';

  @override
  String get blePin_default => '电台默认';

  @override
  String get blePin_defaultSubtitle => '屏幕上显示的随机 PIN；没有屏幕则为 123456';

  @override
  String get blePin_fixed => '固定 PIN';

  @override
  String get blePin_hint => '6 位数字';

  @override
  String get blePin_noLeadingZero => '不能以 0 开头';

  @override
  String get blePin_rebootNote => '电台重启后使用此 PIN。';

  @override
  String get blePin_saved => 'PIN 已保存。电台重启后使用此 PIN。';

  @override
  String get blePin_failed => '无法保存 PIN';

  @override
  String get bleName_title => '蓝牙名称';

  @override
  String get bleName_label => '名称';

  @override
  String get bleName_help =>
      '通过蓝牙查找此电台时显示的名称。留空则使用电台自己的名称。电台重启后使用此名称。设了自定义名称的电台，只有在开启筛选按钮时才会出现在扫描结果中。';

  @override
  String get bleName_badChars => '名称不能包含 [ ] \\ : , ? 或 *';

  @override
  String get bleName_tooLong => '名称太长';

  @override
  String get bleName_saved => '名称已保存。电台重启后使用此名称。';

  @override
  String get bleName_failed => '电台未接受此名称';

  @override
  String get buzzer_title => '蜂鸣器';

  @override
  String get buzzer_subtitle => '未连接任何应用时，收到消息电台会发出提示音';

  @override
  String get buzzer_failed => '电台未更改蜂鸣器设置';

  @override
  String get settings_radioSettings => '无线电设置';

  @override
  String get settings_radioSettingsSubtitle => '频率、功率、扩频因子';

  @override
  String get settings_traxSettingsSubtitle => '离网预设、行程频道、行程结束';

  @override
  String get settings_radioSettingsUpdated => '无线电设置已更新';

  @override
  String get settings_location => '位置';

  @override
  String get settings_locationSubtitle => 'GPS 坐标';

  @override
  String get settings_locationUpdated => '位置和 GPS 设置已更新';

  @override
  String get settings_locationBothRequired => '请输入经度和纬度';

  @override
  String get settings_locationInvalid => '无效的经度和纬度';

  @override
  String get settings_locationGPSEnable => '启用 GPS';

  @override
  String get settings_locationGPSEnableSubtitle => '启用 GPS 以自动更新位置。';

  @override
  String get settings_latitude => '纬度';

  @override
  String get settings_longitude => '经度';

  @override
  String get settings_contactSettings => '联系人设置';

  @override
  String get settings_contactSettingsSubtitle => '添加联系人的设置';

  @override
  String get settings_privacyMode => '隐私模式';

  @override
  String get settings_privacyModeSubtitle => '在广告中隐藏姓名/位置';

  @override
  String get settings_privacyModeToggle => '切换隐私模式以在广告中隐藏姓名和位置，保护个人信息。';

  @override
  String get settings_privacyModeEnabled => '隐私模式已启用';

  @override
  String get settings_privacyModeDisabled => '隐私模式已关闭';

  @override
  String get settings_privacy => '隐私设置';

  @override
  String get settings_privacySubtitle => '控制要共享的信息。';

  @override
  String get settings_privacySettingsDescription => '选择您的设备与他人共享的信息。';

  @override
  String get settings_denyAll => '拒绝所有';

  @override
  String get settings_allowByContact => '按联系人标志允许';

  @override
  String get settings_allowAll => '允许全部';

  @override
  String get settings_telemetryBaseMode => '遥测基础模式';

  @override
  String get settings_telemetryLocationMode => '遥测位置模式';

  @override
  String get settings_telemetryEnvironmentMode => '遥测环境模式';

  @override
  String get settings_advertLocation => '广告位置';

  @override
  String get settings_advertLocationSubtitle => '在广告中包含位置';

  @override
  String get settings_telemetryModeUpdated => '遥测模式已更新';

  @override
  String get settings_actions => '操作';

  @override
  String get settings_sendAdvertisement => '发送广播';

  @override
  String get settings_sendAdvertisementSubtitle => '立即发送广播';

  @override
  String get settings_advertisementSent => '已发送广播';

  @override
  String get settings_syncTime => '同步时间';

  @override
  String get settings_syncTimeSubtitle => '将设备时钟设置为与手机时间一致';

  @override
  String get settings_timeSynchronized => '时间已同步';

  @override
  String get settings_refreshContacts => '刷新联系人';

  @override
  String get settings_refreshContactsSubtitle => '从设备重新加载联系人列表';

  @override
  String get settings_rebootDevice => '重启设备';

  @override
  String get settings_rebootDeviceSubtitle => '重启 MeshCore 设备';

  @override
  String get settings_rebootDeviceConfirm => '确定要重启设备吗？这将断开与设备的连接。';

  @override
  String get settings_debug => '调试';

  @override
  String get settings_bleDebugLog => 'BLE 调试日志';

  @override
  String get settings_bleDebugLogSubtitle => 'BLE 命令、响应和原始数据';

  @override
  String get settings_appDebugLog => '应用调试日志';

  @override
  String get settings_appDebugLogSubtitle => '应用调试消息';

  @override
  String get settings_exportDatabase => '导出消息数据库';

  @override
  String get settings_exportDatabaseSubtitle => '所有聊天和联系人的副本，用于调试。请勿外传。';

  @override
  String settings_exportDatabaseSaved(String path) {
    return '数据库已保存到：$path';
  }

  @override
  String settings_exportDatabaseFailed(String error) {
    return '导出失败：$error';
  }

  @override
  String get settings_about => '关于';

  @override
  String get remoteBench_pill => '远程测试台';

  @override
  String settings_aboutVersion(String version) {
    return 'MeshTrax v$version';
  }

  @override
  String get settings_aboutLegalese => '2026 MeshCore 开源项目';

  @override
  String get settings_aboutDescription =>
      '一个开源的 Flutter 客户端，用于 MeshCore LoRa 无线网络设备。';

  @override
  String get settings_reportBug => '报告问题';

  @override
  String get settings_reportBugSubtitle => '在 GitHub 上打开问题报告';

  @override
  String get settings_infoName => '名称';

  @override
  String get settings_infoId => 'MAC ID';

  @override
  String get settings_infoStatus => '状态';

  @override
  String get settings_infoBattery => '电池';

  @override
  String get settings_infoPublicKey => '公钥';

  @override
  String get settings_infoContactsCount => '联系人数量';

  @override
  String get settings_infoChannelCount => '频道数量';

  @override
  String get settings_presets => '预设';

  @override
  String get settings_presetSaveAs => '另存为预设';

  @override
  String get settings_presetName => '名称';

  @override
  String get settings_presetNameTaken => '已有同名预设';

  @override
  String get settings_presetDelete => '删除预设';

  @override
  String get settings_frequency => '频率 (MHz)';

  @override
  String get settings_frequencyHelper => '300.0 - 2500.0';

  @override
  String get settings_frequencyInvalid => '无效频率范围（300-2500 MHz）';

  @override
  String get settings_bandwidth => '带宽';

  @override
  String get settings_spreadingFactor => '扩频因子';

  @override
  String get settings_codingRate => '编码速率';

  @override
  String get settings_txPower => 'TX 功率 (dBm)';

  @override
  String get settings_txPowerInvalid => '无效的发射功率';

  @override
  String get settings_clientRepeat => '离网重复';

  @override
  String get settings_clientRepeatSubtitle => '允许此设备重复发送网状数据包给其他设备';

  @override
  String get settings_clientRepeatFreqWarning =>
      '离网重复通信需要使用 433、869 或 918 兆赫兹的频率。';

  @override
  String settings_error(String message) {
    return '错误：$message';
  }

  @override
  String get appSettings_title => '应用设置';

  @override
  String get appSettings_appearance => '外观';

  @override
  String get appSettings_theme => '主题';

  @override
  String get appSettings_themeSystem => '跟随系统';

  @override
  String get appSettings_themeLight => '浅色';

  @override
  String get appSettings_themeDark => '深色';

  @override
  String get appSettings_language => '语言';

  @override
  String get appSettings_languageSystem => '跟随系统';

  @override
  String get appSettings_languageEn => '英语';

  @override
  String get appSettings_languageFr => '法语';

  @override
  String get appSettings_languageEs => '西班牙语';

  @override
  String get appSettings_languageDe => '德语';

  @override
  String get appSettings_languagePl => '波兰语';

  @override
  String get appSettings_languageSl => '斯洛文尼亚语';

  @override
  String get appSettings_languagePt => '葡萄牙语';

  @override
  String get appSettings_languageIt => '意大利语';

  @override
  String get appSettings_languageZh => '中文';

  @override
  String get appSettings_languageSv => '瑞典语';

  @override
  String get appSettings_languageNl => '荷兰语';

  @override
  String get appSettings_languageSk => '斯洛伐克语';

  @override
  String get appSettings_languageBg => '保加利亚语';

  @override
  String get appSettings_languageRu => '俄语';

  @override
  String get appSettings_languageUk => '乌克兰语';

  @override
  String get appSettings_enableMessageTracing => '启用消息追踪';

  @override
  String get appSettings_enableMessageTracingSubtitle => '显示消息的详细路由和时间元数据';

  @override
  String get appSettings_senderNameColors => '彩色发送者名称';

  @override
  String get appSettings_senderNameColorsSubtitle =>
      '为每位频道发送者分配各自的名称颜色。关闭后所有人都使用主题颜色。';

  @override
  String get appSettings_mutedCount => '已静音聊天的未读数';

  @override
  String get colorName_red => '红色';

  @override
  String get colorName_grey => '灰色';

  @override
  String get colorName_blue => '蓝色';

  @override
  String get colorName_teal => '蓝绿色';

  @override
  String get colorName_green => '绿色';

  @override
  String get colorName_amber => '琥珀色';

  @override
  String get colorName_orange => '橙色';

  @override
  String get colorName_pink => '粉色';

  @override
  String get colorName_purple => '紫色';

  @override
  String get colorName_indigo => '靛蓝色';

  @override
  String get colorName_brown => '棕色';

  @override
  String get appSettings_showTextFormatting => '显示文本格式';

  @override
  String get appSettings_showTextFormattingSubtitle =>
      '消息中的 Markdown：**粗体**、*斜体*、||剧透||、标题、列表和链接。其他 MeshCore 应用会显示原始字符。';

  @override
  String get appSettings_notifications => '通知';

  @override
  String get appSettings_enableNotifications => '启用通知';

  @override
  String get appSettings_enableNotificationsSubtitle => '接收消息和广播的通知';

  @override
  String get appSettings_notificationPermissionDenied => '权限被拒绝';

  @override
  String get appSettings_notificationsEnabled => '通知已启用';

  @override
  String get appSettings_notificationsDisabled => '通知已关闭';

  @override
  String get appSettings_messageNotifications => '消息通知';

  @override
  String get appSettings_messageNotificationsSubtitle => '收到新消息时显示通知';

  @override
  String get appSettings_channelMessageNotifications => '频道消息通知';

  @override
  String get appSettings_channelMessageNotificationsSubtitle => '收到频道消息时显示通知';

  @override
  String get appSettings_advertisementNotifications => '广播通知';

  @override
  String get appSettings_advertisementNotificationsSubtitle => '发现新节点时显示通知';

  @override
  String get appSettings_messaging => '消息';

  @override
  String get appSettings_maxDirectMessageTries => '私信最大尝试次数';

  @override
  String get appSettings_maxDirectMessageTriesSubtitle =>
      '私信或房间帖子被标记为失败之前的发送尝试次数。前几次使用已知路由，其余泛洪发送。';

  @override
  String get appSettings_messageWaitLimit => '等待转发节点';

  @override
  String get appSettings_messageWaitLimitSubtitle =>
      '私信在失败前等待能收到您电台信号的转发节点的时长。';

  @override
  String appSettings_waitMinutes(int count) {
    return '$count 分钟';
  }

  @override
  String appSettings_waitHours(int count) {
    return '$count 小时';
  }

  @override
  String get appSettings_maxChannelMessageRetries => '频道消息最大重试次数';

  @override
  String get appSettings_maxChannelMessageRetriesSubtitle =>
      '在听到至少一次转发之前，最多重试这么多次';

  @override
  String get appSettings_heardCheck => '通过观测站确认发送';

  @override
  String get appSettings_heardCheckSubtitle => '重新发送频道消息前，先询问观测服务器是否已收到';

  @override
  String get appSettings_heardServer => '观测服务器';

  @override
  String get appSettings_heardServerNotSet => '未设置';

  @override
  String get appSettings_heardServerAbout =>
      '观测站是把收到的内容报告给服务器的电台。MeshTrax 会把你发送的每条频道消息的指纹发给该服务器，绝不发送正文。服务器能看到你的网络地址和发送时间。';

  @override
  String get appSettings_heardServerOther => '其他地址';

  @override
  String get appSettings_heardServerAddress => '服务器地址';

  @override
  String get appSettings_heardServerChecking => '正在检查服务器…';

  @override
  String get appSettings_heardServerNoAnswer => '此地址没有回应';

  @override
  String get appSettings_heardServerSaveAnyway => '仍然保存';

  @override
  String get appSettings_heardServerAnswered => '服务器已回应';

  @override
  String get appSettings_heardServerMovedTitle => '观测服务器已更改';

  @override
  String appSettings_heardServerMoved(String server) {
    return '北加州的观测服务器已迁至 $server。MeshTrax 现在会在那里检查你发出的消息。其他一切不变。';
  }

  @override
  String chat_heardBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个观测站收到',
    );
    return '$_temp0';
  }

  @override
  String get chat_heardDirect => '直接';

  @override
  String chat_heardVia(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '经 $count 个转发节点',
    );
    return '$_temp0';
  }

  @override
  String get appSettings_battery => '电池';

  @override
  String get appSettings_batteryChemistry => '电池类型';

  @override
  String appSettings_batteryChemistryPerDevice(String deviceName) {
    return '为每个设备设置 ($deviceName)';
  }

  @override
  String get appSettings_batteryChemistryConnectFirst => '请先连接设备';

  @override
  String get appSettings_batteryNmc => '18650 NMC 电池 (3.0-4.2V)';

  @override
  String get appSettings_batteryLifepo4 => '磷酸铁锂 (2.6-3.65V)';

  @override
  String get appSettings_batteryLipo => '锂聚合物电池 (3.0-4.2V)';

  @override
  String get appSettings_mapDisplay => '地图显示';

  @override
  String get appSettings_showRepeaters => '显示转发节点';

  @override
  String get appSettings_showRepeatersSubtitle => '在地图上显示转发节点';

  @override
  String get appSettings_showChatNodes => '显示聊天节点';

  @override
  String get appSettings_showChatNodesSubtitle => '在地图上显示聊天节点';

  @override
  String get appSettings_showOtherNodes => '显示其他节点';

  @override
  String get appSettings_showOtherNodesSubtitle => '在地图上显示其他节点类型';

  @override
  String get appSettings_timeFilter => '时间过滤器';

  @override
  String get appSettings_timeFilterShowAll => '显示所有节点';

  @override
  String appSettings_timeFilterShowLast(int hours) {
    return '显示过去 $hours 小时内的节点';
  }

  @override
  String get appSettings_mapTimeFilter => '地图时间筛选';

  @override
  String get appSettings_showNodesDiscoveredWithin => '显示在此时间段内发现的节点：';

  @override
  String get appSettings_allTime => '所有时间';

  @override
  String get appSettings_lastHour => '过去一小时';

  @override
  String get appSettings_last6Hours => '过去6小时';

  @override
  String get appSettings_last24Hours => '过去24小时';

  @override
  String get appSettings_lastWeek => '上周';

  @override
  String get appSettings_unitsTitle => '单位';

  @override
  String get appSettings_unitsMetric => '公制（米/公里）';

  @override
  String get appSettings_unitsImperial => '英制 (ft / mi)';

  @override
  String get appSettings_debugCard => '调试';

  @override
  String get appSettings_appDebugLogging => '应用调试日志';

  @override
  String get appSettings_appDebugLoggingSubtitle => '记录应用调试消息以进行故障排除。';

  @override
  String get appSettings_appDebugLoggingEnabled => '调试日志已启用';

  @override
  String get appSettings_appDebugLoggingDisabled => '应用调试日志已禁用';

  @override
  String get appSettings_incrementalContactSync => '增量同步联系人';

  @override
  String get appSettings_incrementalContactSyncSubtitle =>
      '重新连接时，只向电台请求自上次以来有变化的联系人';

  @override
  String get contacts_title => '联系人';

  @override
  String get contacts_noContacts => '暂无联系人';

  @override
  String get contacts_shareMyQrCode => '分享我的二维码';

  @override
  String get contacts_shareQrCodeDesc => '让他人扫描以将您添加为联系人';

  @override
  String get contacts_contactsWillAppear => '当设备发送广播时，联系人将显示。';

  @override
  String get contacts_unread => '未读';

  @override
  String get contacts_searchContactsNoNumber => '搜索联系人...';

  @override
  String contacts_searchContacts(int number, String str) {
    return '搜索联系人...';
  }

  @override
  String contacts_searchFavorites(int number, String str) {
    return '搜索 $number$str 收藏...';
  }

  @override
  String contacts_searchUsers(int number, String str) {
    return '搜索 $number$str 位用户...';
  }

  @override
  String contacts_searchRepeaters(int number, String str) {
    return '搜索 $number$str 重复器...';
  }

  @override
  String contacts_searchRoomServers(int number, String str) {
    return '搜索 $number$str 房间服务器...';
  }

  @override
  String get contacts_noUnreadContacts => '没有未读内容';

  @override
  String get contacts_noContactsFound => '未找到任何联系人或群聊';

  @override
  String get contacts_deleteContact => '删除联系人';

  @override
  String contacts_deleteContactConfirm(String contactName) {
    return '确定要删除 $contactName 吗？';
  }

  @override
  String contacts_contactDeleted(String contactName) {
    return '已删除联系人 $contactName。';
  }

  @override
  String contacts_contactDeleteFailed(String contactName) {
    return '删除 $contactName 失败。';
  }

  @override
  String get contacts_noMatchingContacts => '没有符合筛选条件的联系人。';

  @override
  String contacts_removeConfirm(String contactName) {
    return '从联系人中移除 $contactName？';
  }

  @override
  String get contacts_manageRepeater => '管理转发节点';

  @override
  String get contacts_manageRoom => '管理房间服务器';

  @override
  String get contacts_roomLogin => '服务器登录';

  @override
  String get contacts_openChat => '打开聊天';

  @override
  String get contacts_editGroup => '编辑群聊';

  @override
  String get contacts_deleteGroup => '删除群聊';

  @override
  String contacts_deleteGroupConfirm(String groupName) {
    return '删除群聊 \"$groupName\"？';
  }

  @override
  String get contacts_newGroup => '新建群聊';

  @override
  String get contacts_groupName => '群聊名称';

  @override
  String get contacts_groupNameRequired => '请输入群聊名称';

  @override
  String get contacts_groupNameReserved => '该群组名称已被保留';

  @override
  String contacts_groupAlreadyExists(String name) {
    return '名为 \"$name\" 的群聊已存在';
  }

  @override
  String get contacts_filterContacts => '筛选联系人...';

  @override
  String get contacts_noContactsMatchFilter => '没有符合条件的联系人';

  @override
  String get contacts_noMembers => '暂无成员';

  @override
  String get contacts_lastSeenNow => '刚刚';

  @override
  String contacts_lastSeenMinsAgo(int minutes) {
    return '最后在线 $minutes 分钟前';
  }

  @override
  String get contacts_lastSeenHourAgo => '最后在线 1小时前';

  @override
  String contacts_lastSeenHoursAgo(int hours) {
    return '最后在线 $hours 小时前';
  }

  @override
  String get contacts_lastSeenDayAgo => '最后在线 1天前';

  @override
  String contacts_lastSeenDaysAgo(int days) {
    return '最后在线 $days 天前';
  }

  @override
  String get contact_info => '联系信息';

  @override
  String get contact_settings => '联系人设置';

  @override
  String get contact_telemetry => '遥测数据';

  @override
  String radioAsk_title(String name) {
    return '询问 $name 的电台';
  }

  @override
  String get radioAsk_menuSubtitle => '对方手机关机也可用';

  @override
  String get radioAsk_waiting => '正在等待另一个询问';

  @override
  String radioAsk_asking(int attempt, int count) {
    return '正在询问… $attempt/$count';
  }

  @override
  String radioAsk_checkingAgain(int attempt, int count) {
    return '正在再次确认… $attempt/$count';
  }

  @override
  String radioAsk_checkAgainAt(String time) {
    return '将于 $time 再次确认';
  }

  @override
  String radioAsk_where(String name, String time) {
    return '$name 的电台 · $time';
  }

  @override
  String radioAsk_volts(String volts) {
    return '$volts V';
  }

  @override
  String get radioAsk_noPosition => '无 GPS 位置';

  @override
  String get radioAsk_noFix => '可能已过时：无 GPS 定位';

  @override
  String get radioAsk_unchanged => '可能已过时：1 分钟内无变化';

  @override
  String get radioAsk_notChecked => '第二次询问失败';

  @override
  String get radioAsk_noAnswer => '无应答';

  @override
  String get radioAsk_showOnMap => '在地图上显示';

  @override
  String get radioAsk_askAgain => '再次询问';

  @override
  String get radioAsk_trackAsked => '也已向对方手机请求轨迹；轨迹会显示在地图上。';

  @override
  String radioAsk_mapLabel(String name, String time) {
    return '$name 的电台 · $time';
  }

  @override
  String get contact_nickname => '昵称';

  @override
  String get contact_fullName => '全名';

  @override
  String get contact_note => '备注';

  @override
  String get contact_nameAndNoteHint => '仅保存在本设备和电台备份中，绝不会发送。';

  @override
  String get contact_lastSeen => '最近出现';

  @override
  String get contact_clearChat => '清除聊天记录';

  @override
  String get contact_teleBase => '遥测基站';

  @override
  String get contact_teleBaseSubtitle => '允许共享电池电量和基本遥测数据';

  @override
  String get contact_teleLoc => '遥测位置';

  @override
  String get contact_teleLocSubtitle => '允许共享位置数据';

  @override
  String get contact_teleEnv => '遥测环境';

  @override
  String get contact_teleEnvSubtitle => '允许共享环境传感器数据';

  @override
  String get contacts_publicKey => '公钥';

  @override
  String get channels_title => '频道';

  @override
  String get channels_noChannelsConfigured => '未配置任何频道';

  @override
  String get channels_addPublicChannel => '添加公共频道';

  @override
  String get channels_searchChannels => '搜索频道...';

  @override
  String get channels_noChannelsFound => '未找到任何频道';

  @override
  String channels_channelIndex(int index) {
    return '频道 $index';
  }

  @override
  String get channels_hashtagChannel => '标签频道';

  @override
  String get channels_public => '公共';

  @override
  String get channels_private => '私有';

  @override
  String get channels_publicChannel => '公共频道';

  @override
  String get channels_privateChannel => '私有频道';

  @override
  String get channels_editChannel => '编辑频道';

  @override
  String get channels_shareChannel => '分享频道';

  @override
  String get channels_shareChannelInstructions => '扫描二维码以添加频道。';

  @override
  String get channels_secretKey => '密钥';

  @override
  String get channels_meshcoreUri => 'MeshCore URI';

  @override
  String get channels_shareChannelWarning => '警告：任何扫描此二维码的人都能访问此频道。';

  @override
  String get channels_muteChannel => '静音频道';

  @override
  String get channels_unmuteChannel => '取消静音频道';

  @override
  String get channels_deleteChannel => '删除频道';

  @override
  String channels_deleteChannelConfirm(String name) {
    return '删除频道 \"$name\" 及其所有消息？此操作不可撤销。';
  }

  @override
  String channels_channelDeleteFailed(String name) {
    return '无法删除频道 \"$name\"';
  }

  @override
  String channels_channelDeleted(String name) {
    return '已删除频道 \"$name\"';
  }

  @override
  String get channels_addChannel => '添加频道';

  @override
  String get channels_channelIndexLabel => '频道索引';

  @override
  String get channels_channelName => '频道名称';

  @override
  String get channels_usePublicChannel => '使用公共频道';

  @override
  String get channels_standardPublicPsk => '标准公共 PSK';

  @override
  String get channels_generateRandomPsk => '生成随机 PSK';

  @override
  String get channels_addChannelConfirmation => '是否添加以下频道？';

  @override
  String get channels_noAvailableChannelSlots => '没有可用的频道槽位。';

  @override
  String get appSettings_mentionNotifications => '提及通知';

  @override
  String get appSettings_mentionNotificationsSubtitle =>
      '有人提及或回复您时 — 即使在已静音的频道中';

  @override
  String notification_mentionIn(String channelName) {
    return '在 $channelName 中被提及';
  }

  @override
  String channels_channelAdded(String name) {
    return '已添加频道 \"$name\"';
  }

  @override
  String channels_editChannelTitle(int index) {
    return '编辑频道 $index';
  }

  @override
  String get channels_smazCompression => 'SMAZ 压缩';

  @override
  String channels_channelUpdated(String name) {
    return '频道 \"$name\" 已更新';
  }

  @override
  String get channels_sortBy => '排序方式';

  @override
  String get channels_sortManual => '手动';

  @override
  String get channels_sortAZ => 'A-Z';

  @override
  String get channels_sortLatestMessages => '最新消息';

  @override
  String get channels_sortUnread => '未读';

  @override
  String get channels_createPrivateChannel => '创建私有频道';

  @override
  String get channels_createPrivateChannelDesc => '使用密钥保护。';

  @override
  String get channels_joinPublicChannel => '加入公共频道';

  @override
  String get channels_joinPublicChannelDesc => '任何人都可以加入。';

  @override
  String get channels_scanQrCode => '扫描二维码';

  @override
  String get channels_scanQrCodeComingSoon => '即将推出';

  @override
  String get channels_keepCapitals => '保留大写字母';

  @override
  String get chat_noMessages => '暂无消息';

  @override
  String get chat_sendMessage => '发送消息';

  @override
  String chat_sendMessageTo(String contactName) {
    return '发送消息给 $contactName';
  }

  @override
  String get chat_sendMessageToStart => '发送消息开始对话';

  @override
  String get chat_originalMessageNotFound => '找不到原始消息';

  @override
  String chat_replyingTo(String name) {
    return '正在回复 $name';
  }

  @override
  String chat_replyTo(String name) {
    return '回复 $name';
  }

  @override
  String get chat_location => '位置';

  @override
  String get common_copiedToClipboard => '已复制到剪贴板';

  @override
  String get common_copyToClipboard => '复制到剪贴板';

  @override
  String get chat_typeMessage => '输入消息...';

  @override
  String get chat_searchMessages => '搜索消息';

  @override
  String get chat_searchNoMatches => '无匹配项';

  @override
  String chat_messageTooLong(int maxBytes) {
    return '消息过长（最多 $maxBytes 字节）';
  }

  @override
  String get chat_messageCopied => '消息已复制';

  @override
  String get chat_copyPath => '复制路径';

  @override
  String chat_pathCopyLine(String sender, int count, String path) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 跳',
    );
    return '$sender → 我，$_temp0：$path';
  }

  @override
  String chat_pathCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '路径已复制（$count 跳）',
    );
    return '$_temp0';
  }

  @override
  String get chat_selectText => '选择文本';

  @override
  String get chat_messageDeleted => '消息已删除';

  @override
  String get chat_sendGif => '发送 GIF';

  @override
  String get chat_reply => '回复';

  @override
  String get chat_newMessages => '新消息';

  @override
  String get chat_addReaction => '添加表情';

  @override
  String get chat_mention => '提及';

  @override
  String get dmChannel_menuLabel => '私信';

  @override
  String dmChannel_pickerTitle(String name) {
    return '给 $name 发私信';
  }

  @override
  String get dmChannel_pickerHint => '请核对公钥和最后出现时间 — 名称可能重复。';

  @override
  String get dmChannel_warningTitle => '真的是对方吗？';

  @override
  String get dmChannel_warningBody =>
      '频道中的名称是自己取的，任何人都可以冒充。涉及敏感内容时，请先通过其他方式核实此联系人的公钥。';

  @override
  String get dmChannel_dontShowAgain => '不再显示';

  @override
  String get batterySleep_title => '保持 MeshTrax 运行';

  @override
  String get batterySleep_bodySamsung =>
      '三星手机会让应用休眠以节省电量，这会切断与电台的连接。请打开 设置 → 应用程序 → MeshTrax → 电池，选择“不受限制”。另请在 电池 → 后台使用限制 中确认 MeshTrax 不在“休眠应用程序”或“深度休眠应用程序”中。';

  @override
  String get batterySleep_bodyGeneric =>
      '手机可能会为节省电量在后台停止 MeshTrax，这会切断与电台的连接。请打开电池设置，将 MeshTrax 设为“不受限制”（或“无限制”）。部分手机还需要为 MeshTrax 开启“自启动”。';

  @override
  String get batterySleep_openSettings => '打开设置';

  @override
  String get batterySleep_notNow => '以后再说';

  @override
  String get batterySleep_settingsTile => '让 MeshTrax 在后台保持运行';

  @override
  String get batterySleep_settingsTileSubtitle => '防止手机的省电功能让 MeshTrax 休眠';

  @override
  String dmChannel_noMatchTitle(String name) {
    return '暂时无法给 $name 发私信';
  }

  @override
  String get dmChannel_noMatchBody =>
      '您还没有对方的密钥，对方也需要您的密钥才能回复 — 密钥只通过广播传递。“发送我的广播”会在这里直接广播您的密钥。“在频道中请求”会在消息框中写好一条请求，由您发送。';

  @override
  String get dmChannel_askInChannel => '在频道中请求';

  @override
  String get dmChannel_sendMyAdvert => '发送我的广播';

  @override
  String get dmChannel_askText => '请发一次广播，方便我给你发私信';

  @override
  String get dmChannel_watching => '正在等待对方的广播 — 收到后会在这里提示您。';

  @override
  String dmChannel_advertHeard(String name) {
    return '现在可以联系 $name 了';
  }

  @override
  String get dmChannel_openDm => '私信';

  @override
  String get appSettings_zoomLevel => '缩放级别';

  @override
  String get common_reset => '重置';

  @override
  String get chat_reactionsTitle => '表情回应';

  @override
  String get chat_reactionUnknownSender => '未知';

  @override
  String chat_reactionTargetMissing(String sender) {
    return '$sender 回应了一条不在此聊天中的消息';
  }

  @override
  String get chat_me => '我';

  @override
  String get emojiCategorySmileys => '表情';

  @override
  String get emojiCategoryGestures => '手势';

  @override
  String get emojiCategoryHearts => '爱心';

  @override
  String get emojiCategoryObjects => '物品';

  @override
  String get gifPicker_title => '选择 GIF';

  @override
  String get gifPicker_searchHint => '搜索 GIF...';

  @override
  String get gifPicker_poweredBy => '由 GIPHY 提供';

  @override
  String get gifPicker_noGifsFound => '未找到 GIF';

  @override
  String get gifPicker_failedLoad => '加载 GIF 失败';

  @override
  String get gifPicker_failedSearch => '搜索 GIF 失败';

  @override
  String get gifPicker_noInternet => '无网络连接';

  @override
  String get debugLog_appTitle => '应用调试日志';

  @override
  String get debugLog_bleTitle => 'BLE 调试日志';

  @override
  String get debugLog_copyLog => '复制日志';

  @override
  String get debugLog_saveLog => '将日志保存到文件';

  @override
  String get debugLog_saved => '日志已保存';

  @override
  String get debugLog_saveCancelled => '已取消保存';

  @override
  String get debugLog_filterAll => '全部';

  @override
  String get debugLog_filterWarnings => '警告';

  @override
  String get debugLog_filterErrors => '错误';

  @override
  String get debugLog_clearLog => '清除日志';

  @override
  String get debugLog_copied => '调试日志已复制';

  @override
  String get debugLog_bleCopied => 'BLE 日志已复制';

  @override
  String get debugLog_noEntries => '暂无调试日志';

  @override
  String get debugLog_enableInSettings => '请在设置中启用应用调试日志。';

  @override
  String get debugLog_frames => '帧';

  @override
  String get debugLog_rawLogRx => '原始日志 RX';

  @override
  String get debugLog_noBleActivity => '暂无 BLE 活动';

  @override
  String debugFrame_length(int count) {
    return '帧长度：$count 字节';
  }

  @override
  String debugFrame_command(String value) {
    return '命令：0x$value';
  }

  @override
  String get debugFrame_textMessageHeader => '文本消息：';

  @override
  String debugFrame_destinationPubKey(String pubKey) {
    return '- 目标公钥：$pubKey';
  }

  @override
  String debugFrame_timestamp(int timestamp) {
    return '- 时间戳：$timestamp';
  }

  @override
  String debugFrame_flags(String value) {
    return '- 标志：0x$value';
  }

  @override
  String debugFrame_textType(int type, String label) {
    return '- 文本类型：$type ($label)';
  }

  @override
  String get debugFrame_textTypeCli => '命令行';

  @override
  String get debugFrame_textTypeCliCommand => 'CLI 命令';

  @override
  String get debugFrame_textTypePlain => '纯文本';

  @override
  String debugFrame_text(String text) {
    return '- 文本：“$text”';
  }

  @override
  String get debugFrame_hexDump => '十六进制数据：';

  @override
  String get chat_hopSingular => '跳';

  @override
  String get chat_hopPlural => '跳';

  @override
  String chat_hopsCount(int count) {
    return '$count 跳';
  }

  @override
  String get chat_setCustomPath => '设置自定义路径';

  @override
  String get chat_fullPath => '完整路径';

  @override
  String get chat_pathDetailsNotAvailable => '路径信息暂不可用，请尝试发送消息刷新。';

  @override
  String get chat_type => '类型';

  @override
  String get chat_path => '路径';

  @override
  String get chat_publicKey => '公钥';

  @override
  String get chat_compressOutgoingMessages => '压缩发送的消息';

  @override
  String get chat_floodForced => '泛洪（强制）';

  @override
  String get chat_directForced => '直连（强制）';

  @override
  String chat_hopsForced(int count) {
    return '$count 跳（强制）';
  }

  @override
  String get chat_floodAuto => '自动泛洪';

  @override
  String get chat_direct => '直连';

  @override
  String get chat_poiShared => '共享位置';

  @override
  String chat_unread(int count) {
    return '未读：$count';
  }

  @override
  String get chat_openLink => '打开链接？';

  @override
  String get chat_openLinkConfirmation => '是否使用浏览器打开此链接？';

  @override
  String get chat_open => '打开';

  @override
  String chat_couldNotOpenLink(String url) {
    return '无法打开链接：$url';
  }

  @override
  String get chat_invalidLink => '无效的链接格式';

  @override
  String get map_noNodesWithLocation => '没有包含位置信息的节点';

  @override
  String get map_nodesNeedGps => '只有共享 GPS 的节点才会显示在地图上';

  @override
  String map_nodesCount(int count) {
    return '节点：$count';
  }

  @override
  String map_pinsCount(int count) {
    return '标记：$count';
  }

  @override
  String get map_chat => '聊天';

  @override
  String get map_repeater => '转发节点';

  @override
  String get map_room => '房间';

  @override
  String get map_sensor => '传感器';

  @override
  String get map_pinDm => '标记（私信）';

  @override
  String get map_pinPrivate => '私有';

  @override
  String get map_pinPublic => '公共';

  @override
  String get map_lastSeen => '最后在线';

  @override
  String get map_disconnectConfirm => '确定要断开与此设备的连接吗？';

  @override
  String get map_from => '来自';

  @override
  String get map_source => '来源';

  @override
  String get map_flags => '标志';

  @override
  String get map_shareMarkerHere => '在此分享标记';

  @override
  String get map_lastKnown => '最后位置';

  @override
  String map_lastKnownAt(String time) {
    return '最后位置 · $time';
  }

  @override
  String get route_fromLastKnown => '从您最后已知的位置出发，可能已过时';

  @override
  String route_fromLastKnownAt(String time) {
    return '从您最后已知的位置（$time）出发，可能已过时';
  }

  @override
  String route_fromWhereYouWere(String time) {
    return '从您 $time 所在的位置出发';
  }

  @override
  String route_startsOffPath(String distance) {
    return '起点距您的出发点 $distance，不在任何已绘制的道路上';
  }

  @override
  String get route_conditionsCaveat =>
      'MeshTrax 不知道封路、冲毁路段或哪些路需要四驱。出发前请确认当前路况。';

  @override
  String route_dataDate(String date) {
    return '地图数据日期：$date';
  }

  @override
  String get gps_lastKnown => '您最后已知的位置，可能已过时';

  @override
  String gps_lastKnownAt(String time) {
    return '您最后已知的位置（$time），可能已过时';
  }

  @override
  String get map_setAsMyLocation => '设置为我的位置';

  @override
  String get map_pinLabel => '标签';

  @override
  String get map_label => '标签';

  @override
  String get map_pointOfInterest => '兴趣点';

  @override
  String get map_sendToContact => '发送给联系人';

  @override
  String get map_sendToChannel => '发送到频道';

  @override
  String get map_noChannelsAvailable => '没有可用的频道';

  @override
  String get map_publicLocationShare => '公共位置共享';

  @override
  String map_publicLocationShareConfirm(String channelLabel) {
    return '在 $channelLabel 分享位置？这是公开频道：任何人都能看到。';
  }

  @override
  String get map_connectToShareMarkers => '连接设备以共享标记';

  @override
  String get map_filterNodes => '过滤节点';

  @override
  String get map_chatNodes => '聊天节点';

  @override
  String get map_repeaters => '转发节点';

  @override
  String get map_otherNodes => '其他节点';

  @override
  String get map_showOverlaps => '重复键重叠';

  @override
  String get map_keyPrefix => '关键字前缀';

  @override
  String get map_filterByKeyPrefix => '按关键字前缀筛选';

  @override
  String get map_publicKeyPrefix => '关键字前缀';

  @override
  String get map_showDiscoveryContacts => '显示发现联系人';

  @override
  String get map_guessedLocation => '猜测的位置';

  @override
  String get map_whichOne => '哪一个？';

  @override
  String get map_lastSeenTime => '最后在线时间';

  @override
  String get map_timeFilterPins => '隐藏早于“最后在线时间”的标记';

  @override
  String get map_sharedPin => '共享标记';

  @override
  String get map_joinRoom => '加入房间';

  @override
  String get map_manageRepeater => '管理转发节点';

  @override
  String get map_tapToAdd => '点击节点以添加到路径';

  @override
  String get map_runTrace => '运行路径追踪';

  @override
  String get map_runTraceWithReturnPath => '沿着相同的路径返回';

  @override
  String get map_removeLast => '移除最后一个';

  @override
  String get map_pathTraceCancelled => '路径追踪已取消';

  @override
  String get time_justNow => '刚才';

  @override
  String time_minutesAgo(int minutes) {
    return '$minutes分钟前';
  }

  @override
  String time_hoursAgo(int hours) {
    return '$hours小时前';
  }

  @override
  String time_daysAgo(int days) {
    return '$days天前';
  }

  @override
  String get time_hour => '小时';

  @override
  String get time_hours => '小时';

  @override
  String get time_day => '天';

  @override
  String get time_days => '天';

  @override
  String get time_week => '周';

  @override
  String get time_weeks => '周';

  @override
  String get time_month => '月';

  @override
  String get time_months => '月';

  @override
  String get time_minutes => '分钟';

  @override
  String get time_allTime => '所有时间';

  @override
  String get dialog_disconnect => '断开';

  @override
  String get dialog_disconnectConfirm => '确定要断开与此设备的连接吗？';

  @override
  String get login_repeaterLogin => '转发节点登录';

  @override
  String get login_roomLogin => '房间服务器登录';

  @override
  String get login_password => '密码';

  @override
  String get login_enterPassword => '请输入密码';

  @override
  String get login_savePassword => '保存密码';

  @override
  String get login_autoLogin => '自动登录';

  @override
  String get login_autoLoggingIn => '正在用已保存的密码登录…';

  @override
  String get login_cancelAutoLogin => '取消自动登录';

  @override
  String get login_savePasswordSubtitle => '密码将安全地存储在此设备上';

  @override
  String get login_repeaterDescription => '输入转发节点密码以访问设置和状态。';

  @override
  String get login_roomDescription => '输入房间服务器密码以访问设置和状态。';

  @override
  String get login_login => '登录';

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
    return '尝试 $current/$max';
  }

  @override
  String repeater_loggingIn(int current, int max) {
    return '正在登录… $current/$max';
  }

  @override
  String get repeater_loggedIn => '已登录';

  @override
  String get repeater_noAnswer => '无应答';

  @override
  String login_failed(String error) {
    return '登录失败：$error';
  }

  @override
  String get login_failedMessage => '登录失败。可能是密码错误或无法连接到服务器。';

  @override
  String get common_reload => '重新加载';

  @override
  String get common_clear => '清除';

  @override
  String get path_hexPrefixInstructions => '请输入每个中继节点的2字符十六进制前缀，用逗号分隔。';

  @override
  String get path_hexPrefixExample => '例如：A1, F2, 3C（每个节点使用其公钥的第一字节）';

  @override
  String get path_helperMaxHops => '最多 64 跳。每个前缀由 2 个十六进制字符（1 字节）组成。';

  @override
  String get repeater_management => '转发节点管理';

  @override
  String get room_management => '房间服务器管理';

  @override
  String get repeater_guest => '重复器信息';

  @override
  String get repeater_readOnly => '转发节点信息（只读）';

  @override
  String get room_guest => '服务器信息';

  @override
  String get repeater_managementTools => '管理工具';

  @override
  String get repeater_guestTools => '访客工具';

  @override
  String get repeater_status => '状态';

  @override
  String get repeater_statusSubtitle => '查看转发节点状态、统计和邻居';

  @override
  String get repeater_telemetry => '遥测';

  @override
  String get repeater_telemetrySubtitle => '查看传感器和系统状态数据';

  @override
  String get repeater_cli => '命令行';

  @override
  String get repeater_cliSubtitle => '向转发节点发送命令';

  @override
  String get repeater_neighbors => '邻居';

  @override
  String get repeater_neighborsSubtitle => '查看邻居节点（零跳）';

  @override
  String get repeater_settings => '设置';

  @override
  String get repeater_settingsSubtitle => '配置转发节点参数';

  @override
  String get repeater_clockSyncAfterLogin => '登录后，自动同步时钟';

  @override
  String get repeater_clockSyncAfterLoginSubtitle => '在成功登录后，自动发送“时钟同步”指令。';

  @override
  String get repeater_statusTitle => '转发节点状态';

  @override
  String get repeater_refresh => '刷新';

  @override
  String get repeater_statusRequestTimeout => '状态请求超时';

  @override
  String repeater_errorLoadingStatus(String error) {
    return '加载状态时出错：$error';
  }

  @override
  String get repeater_systemInformation => '系统信息';

  @override
  String get repeater_battery => '电池';

  @override
  String get repeater_clockAtLogin => '登录时的时钟';

  @override
  String get repeater_uptime => '运行时间';

  @override
  String get repeater_queueLength => '队列长度';

  @override
  String get repeater_debugFlags => '调试标志';

  @override
  String get repeater_radioStatistics => '无线电统计';

  @override
  String get repeater_lastRssi => '上次 RSSI';

  @override
  String get repeater_lastSnr => '上次 SNR';

  @override
  String get repeater_noiseFloor => '底噪';

  @override
  String get repeater_txAirtime => '发送空中时间';

  @override
  String get repeater_rxAirtime => '接收空中时间';

  @override
  String get repeater_packetStatistics => '数据包统计';

  @override
  String get repeater_sent => '发送';

  @override
  String get repeater_received => '接收';

  @override
  String get repeater_duplicates => '重复';

  @override
  String repeater_daysHoursMinsSecs(
    int days,
    int hours,
    int minutes,
    int seconds,
  ) {
    return '$days天 $hours小时 $minutes分 $seconds秒';
  }

  @override
  String repeater_packetTxTotal(int total, String flood, String direct) {
    return '总计：$total，泛洪：$flood，直连：$direct';
  }

  @override
  String repeater_packetRxTotal(int total, String flood, String direct) {
    return '总计：$total，泛洪：$flood，直连：$direct';
  }

  @override
  String repeater_duplicatesFloodDirect(String flood, String direct) {
    return '泛洪：$flood，直连：$direct';
  }

  @override
  String repeater_duplicatesTotal(int total) {
    return '总计：$total';
  }

  @override
  String get repeater_settingsTitle => '转发节点设置';

  @override
  String get repeater_basicSettings => '基本设置';

  @override
  String get repeater_repeaterName => '转发节点名称';

  @override
  String get repeater_repeaterNameHelper => '此转发节点的显示名称';

  @override
  String get repeater_ownerInfo => '所有者信息';

  @override
  String get repeater_ownerInfoHelper => '由谁运营，以及如何联系对方';

  @override
  String get repeater_ownerInfoUnsupported => '需要 1.12 或更新版本的固件';

  @override
  String get repeater_adminPassword => '管理员密码';

  @override
  String get repeater_adminPasswordHelper => '完整访问密码';

  @override
  String get repeater_guestPassword => '访客密码';

  @override
  String get repeater_guestPasswordHelper => '只读访问密码';

  @override
  String get repeater_guestPasswordHelperRoom => '成员用此密码登录并发帖';

  @override
  String get repeater_radioSettings => '无线电设置';

  @override
  String get repeater_frequencyMhz => '频率 (MHz)';

  @override
  String get repeater_frequencyHelper => '300-2500 MHz';

  @override
  String get repeater_txPower => 'TX 功率';

  @override
  String get repeater_txPowerHelper => '-9 – 30 dBm';

  @override
  String get repeater_bandwidth => '带宽';

  @override
  String get repeater_spreadingFactor => '扩频因子';

  @override
  String get repeater_codingRate => '编码速率';

  @override
  String get repeater_locationSettings => '位置设置';

  @override
  String get repeater_latitude => '纬度';

  @override
  String get repeater_latitudeHelper => '十进制，例如 37.7749';

  @override
  String get repeater_longitude => '经度';

  @override
  String get repeater_longitudeHelper => '十进制，例如 -122.4194';

  @override
  String get repeater_setOnMap => 'Set on map';

  @override
  String get repeater_setOnMapHint => 'Tap the map where the repeater is.';

  @override
  String get repeater_features => '功能';

  @override
  String get repeater_packetForwarding => '数据包转发';

  @override
  String get repeater_packetForwardingSubtitle => '启用转发节点转发数据包';

  @override
  String get repeater_guestAccess => '访客访问';

  @override
  String get repeater_guestAccessSubtitle => '允许访客只读权限';

  @override
  String get repeater_privacyMode => '隐私模式';

  @override
  String get repeater_privacyModeSubtitle => '在广播中隐藏姓名/位置';

  @override
  String get repeater_advertisementSettings => '广播设置';

  @override
  String get repeater_localAdvertInterval => '本地广播间隔';

  @override
  String repeater_localAdvertIntervalMinutes(int minutes) {
    return '$minutes 分钟';
  }

  @override
  String get repeater_floodAdvertInterval => '泛洪广播间隔';

  @override
  String repeater_floodAdvertIntervalHours(int hours) {
    return '$hours 小时';
  }

  @override
  String get repeater_encryptedAdvertInterval => '加密广播间隔';

  @override
  String get repeater_dangerZone => '危险设置';

  @override
  String get repeater_rebootRepeater => '重启转发节点';

  @override
  String get repeater_rebootRepeaterSubtitle => '重启转发节点设备';

  @override
  String get repeater_rebootRepeaterConfirm => '确定要重启此转发节点吗？';

  @override
  String get repeater_radioChangeTitle => '更改无线电设置？';

  @override
  String get repeater_radioChangeBody => '转发节点重启后生效。之后，此电台只有使用相同设置才能连到它。';

  @override
  String get repeater_regenerateIdentityKey => '重新生成身份密钥';

  @override
  String get repeater_regenerateIdentityKeySubtitle => '生成新的公钥/私钥对';

  @override
  String get repeater_regenerateIdentityKeyConfirm => '这将为转发节点生成新身份，继续吗？';

  @override
  String get repeater_eraseFileSystem => '擦除文件系统';

  @override
  String get repeater_eraseFileSystemSubtitle => '格式化转发节点文件系统';

  @override
  String get repeater_eraseFileSystemConfirm => '警告：此操作将清除转发节点上的所有数据，且无法恢复！';

  @override
  String get repeater_eraseSerialOnly => '擦除功能仅可通过串行控制台使用。';

  @override
  String repeater_commandSent(String command) {
    return '命令已发送：$command';
  }

  @override
  String repeater_errorSendingCommand(String error) {
    return '发送命令时出错：$error';
  }

  @override
  String get repeater_confirm => '确认';

  @override
  String get repeater_settingsSaved => '设置保存成功';

  @override
  String repeater_errorSavingSettings(String error) {
    return '保存设置时出错：$error';
  }

  @override
  String get repeater_refreshBasicSettings => '刷新基本设置';

  @override
  String get repeater_refreshRadioSettings => '刷新无线电设置';

  @override
  String get repeater_refreshTxPower => '刷新 TX 功率';

  @override
  String get repeater_refreshLocationSettings => '刷新位置设置';

  @override
  String get repeater_refreshPacketForwarding => '刷新包转发';

  @override
  String get repeater_refreshGuestAccess => '刷新访客权限';

  @override
  String get repeater_refreshPrivacyMode => '刷新隐私模式';

  @override
  String get repeater_refreshAdvertisementSettings => '刷新广播设置';

  @override
  String repeater_refreshed(String label) {
    return '$label 已刷新';
  }

  @override
  String repeater_errorRefreshing(String label) {
    return '刷新 $label 时出错';
  }

  @override
  String get repeater_cliTitle => '转发节点命令行';

  @override
  String get repeater_debugNextCommand => '调试下一条命令';

  @override
  String get repeater_commandHelp => '帮助';

  @override
  String get repeater_clearHistory => '清除历史';

  @override
  String get repeater_noCommandsSent => '尚未发送命令';

  @override
  String get repeater_typeCommandOrUseQuick => '输入命令或使用快捷命令';

  @override
  String get repeater_enterCommandHint => '输入命令...';

  @override
  String get repeater_previousCommand => '上一条命令';

  @override
  String get repeater_nextCommand => '下一条命令';

  @override
  String get repeater_enterCommandFirst => '请先输入命令';

  @override
  String get repeater_cliCommandFrameTitle => 'CLI 命令帧';

  @override
  String repeater_cliCommandError(String error) {
    return '错误：$error';
  }

  @override
  String get repeater_cliQuickGetName => '获取名称';

  @override
  String get repeater_cliQuickGetRadio => '获取无线电设置';

  @override
  String get repeater_cliQuickGetTx => '获取 TX';

  @override
  String get repeater_cliQuickNeighbors => '邻居';

  @override
  String get repeater_cliQuickVersion => '版本';

  @override
  String get repeater_cliQuickAdvertise => '发送广播';

  @override
  String get repeater_cliQuickClock => '时钟';

  @override
  String get repeater_cliQuickClockSync => '同步时钟';

  @override
  String get repeater_cliQuickDiscovery => '发现邻居';

  @override
  String get repeater_cliQuickRepeatOn => '开启转发';

  @override
  String get repeater_cliQuickRepeatOff => '关闭转发';

  @override
  String get repeater_cliHelpAdvert => '发送广播包';

  @override
  String get repeater_cliHelpReboot => '重启设备。（注意：可能会收到超时错误，属于正常现象）';

  @override
  String get repeater_cliHelpClock => '显示设备当前时间';

  @override
  String get repeater_cliHelpPassword => '设置新的管理员密码';

  @override
  String get repeater_cliHelpVersion => '显示设备版本和固件构建日期';

  @override
  String get repeater_cliHelpClearStats => '重置各种统计数据';

  @override
  String get repeater_cliHelpSetAf => '设置时间因子';

  @override
  String get repeater_cliHelpSetRepeat => '启用或禁用此节点的转发功能';

  @override
  String get repeater_cliHelpSetAllowReadOnly =>
      '（房间服务器）设为“开”则允许空密码登录，但只能读（不能发送）';

  @override
  String get repeater_cliHelpSetFloodMax => '设置最大传入数据包跳数（≥该值则不转发）';

  @override
  String get repeater_cliHelpSetIntThresh => '设置干扰阈值 (dB)，默认14，设为0禁用';

  @override
  String get repeater_cliHelpSetAgcResetInterval => '设置 AGC 重置间隔（秒），设为0禁用';

  @override
  String get repeater_cliHelpSetMultiAcks => '启用或禁用“多重确认”功能';

  @override
  String get repeater_cliHelpSetAdvertInterval => '设置本地广播间隔（分钟），设为0禁用';

  @override
  String get repeater_cliHelpSetFloodAdvertInterval => '设置泛洪广播间隔（小时），设为0禁用';

  @override
  String get repeater_cliHelpSetGuestPassword => '设置/更新访客密码';

  @override
  String get repeater_cliHelpSetName => '设置广播名称';

  @override
  String get repeater_cliHelpSetLat => '设置广播纬度（十进制）';

  @override
  String get repeater_cliHelpSetLon => '设置广播经度（十进制）';

  @override
  String get repeater_cliHelpSetRadio => '完全重设无线电参数并保存，需重启生效';

  @override
  String get repeater_cliHelpSetRxDelay => '（实验性）设置接收延迟基数，设为0禁用';

  @override
  String get repeater_cliHelpSetTxDelay => '通过因子和随机时隙延迟泛洪数据包转发，降低冲突';

  @override
  String get repeater_cliHelpSetDirectTxDelay => '同 txdelay，用于直连模式数据包';

  @override
  String get repeater_cliHelpSetBridgeEnabled => '启用/禁用桥接';

  @override
  String get repeater_cliHelpSetBridgeDelay => '设置桥接转发延迟';

  @override
  String get repeater_cliHelpSetBridgeSource => '选择桥接器转发接收或发送的数据包';

  @override
  String get repeater_cliHelpSetBridgeBaud => '设置 RS232 桥接串口波特率';

  @override
  String get repeater_cliHelpSetBridgeSecret => '设置 ESPNOW 桥接密钥';

  @override
  String get repeater_cliHelpSetAdcMultiplier => '设置电池电压校正系数（特定板支持）';

  @override
  String get repeater_cliHelpTempRadio => '临时设置无线电参数指定分钟，之后恢复（不保存）';

  @override
  String get repeater_cliHelpSetPerm => '修改 ACL，权限位：0访客、1只读、2读写、3管理员';

  @override
  String get repeater_cliHelpGetBridgeType => '支持桥接模式：RS232、ESPNOW';

  @override
  String get repeater_cliHelpLogStart => '开始记录数据包到文件系统';

  @override
  String get repeater_cliHelpLogStop => '停止记录数据包';

  @override
  String get repeater_cliHelpLogErase => '删除所有记录的数据包';

  @override
  String get repeater_cliHelpNeighbors => '显示零跳广播收到的其他转发节点列表';

  @override
  String get repeater_cliHelpNeighborRemove => '从邻居列表删除第一个匹配项（通过公钥前缀）';

  @override
  String get repeater_cliHelpRegionLoad => '特殊多命令调用，以空行结束';

  @override
  String get repeater_cliHelpRegionGet => '搜索指定前缀的区域';

  @override
  String get repeater_cliHelpRegionPut => '添加或更新区域定义';

  @override
  String get repeater_cliHelpRegionRemove => '删除指定区域定义';

  @override
  String get repeater_cliHelpRegionAllowf => '为区域设置“泛洪”权限';

  @override
  String get repeater_cliHelpRegionDenyf => '移除区域的“泛洪”权限';

  @override
  String get repeater_cliHelpRegionHome => '返回当前“主区域”（预留）';

  @override
  String get repeater_cliHelpRegionHomeSet => '设置“主”区域';

  @override
  String get repeater_cliHelpRegionSave => '保存区域列表到存储';

  @override
  String get repeater_cliHelpGps => '显示 GPS 状态';

  @override
  String get repeater_cliHelpGpsOnOff => '切换 GPS 电源';

  @override
  String get repeater_cliHelpGpsSync => '将节点时间与 GPS 同步';

  @override
  String get repeater_cliHelpGpsSetLoc => '将节点坐标设为 GPS 坐标并保存';

  @override
  String get repeater_cliHelpGpsAdvert => '设置位置广播配置：none/share/prefs';

  @override
  String get repeater_cliHelpGpsAdvertSet => '设置广播位置配置';

  @override
  String get repeater_cliHelpIntro =>
      '点按命令即可将其填入输入框，然后替换花括号中的部分。点按 get 按钮可读取该设置。这些是固件 1.18 的命令；较旧的固件可能没有全部命令。';

  @override
  String get repeater_cliSectionRadio => '电台';

  @override
  String get repeater_cliSectionPower => '电源';

  @override
  String get repeater_cliSectionRegions => '区域';

  @override
  String get repeater_cliSectionSensors => '传感器';

  @override
  String get repeater_cliSectionRoom => '房间服务器';

  @override
  String get repeater_cliHelpAdvertZeroHop =>
      '发送只有直接通信范围内的电台才能收到的广播。转发节点不会转发它。';

  @override
  String get repeater_cliHelpClockSync => '将设备时钟设为您手机的时间。时钟只能往前调。';

  @override
  String get repeater_cliHelpTime => '将时钟设为以秒为单位的 Unix 时间。时钟只能往前调。';

  @override
  String get repeater_cliHelpBoard => '显示主板的制造商和型号。';

  @override
  String get repeater_cliHelpGetRole => '显示固件的角色，例如转发节点或房间服务器。';

  @override
  String get repeater_cliHelpGetPublicKey => '显示设备的公钥。';

  @override
  String get repeater_cliHelpClkReboot =>
      '将时钟退回到 2024 年 5 月并重启。在时钟偏快时使用，然后运行 clock sync。';

  @override
  String get repeater_cliHelpPowerOff => '关闭设备，直到按下其按钮或重新通电。shutdown 的作用相同。';

  @override
  String get repeater_cliHelpStartOta => '在支持的主板上开始无线固件更新。回复会说明如何连接。';

  @override
  String get repeater_cliHelpRoomPost => '以房间服务器自身的名义在房间中发布消息。';

  @override
  String get repeater_cliHelpGetFreq => '以 MHz 显示无线电频率。';

  @override
  String get repeater_cliHelpSetTxPower => '以 dBm 设置 LoRa 发射功率。立即生效。';

  @override
  String get repeater_cliHelpSetDutyCycle =>
      '以百分比设置电台可用于发送的时间比例。它就是用另一种单位表示的空中时间因子。';

  @override
  String get repeater_cliHelpSetCad => '开启或关闭信道活动检测：电台在发送前先监听其他 LoRa 信号。';

  @override
  String get repeater_cliHelpSetRxGain => '在支持的电台上开启或关闭增强接收增益。';

  @override
  String get repeater_cliHelpSetExtraSf => '仅限 LR2021 电台：额外监听最多三个扩频因子。';

  @override
  String get repeater_cliHelpSetOwnerInfo =>
      '设置设备在被询问时随名称和版本一起提供的所有者信息。用 | 表示换行。';

  @override
  String get repeater_cliHelpSetFloodMaxUnscoped =>
      '与 flood.max 相同，但用于不带区域发送的泛洪数据包。';

  @override
  String get repeater_cliHelpSetFloodMaxAdvert =>
      '与 flood.max 相同，但用于广播。默认值为 8。';

  @override
  String get repeater_cliHelpSetLoopDetect =>
      '设置转发节点丢弃绕圈循环的泛洪数据包的严格程度。默认值为 minimal。';

  @override
  String get repeater_cliHelpSetPathHashMode =>
      '设置每一跳在数据包路径中添加的字节数：0 为 1 字节，1 为 2 字节，2 为 3 字节。';

  @override
  String get repeater_cliHelpSetPrvKey =>
      '用此私钥替换设备的身份。重启后生效。除非您保存了旧身份的密钥，否则它将丢失。';

  @override
  String get repeater_cliHelpPower => '显示电池电压，以及是否连接了 USB、太阳能或其他外部电源。';

  @override
  String get repeater_cliHelpPowerSaving => '显示省电是否开启。';

  @override
  String get repeater_cliHelpPowerSavingSet =>
      '开启或关闭省电。nRF52 主板会立即开始省电，ESP32 主板在 2 分钟后开始。';

  @override
  String get repeater_cliHelpGetPwrmgtSupport => '显示主板是否支持电源管理。';

  @override
  String get repeater_cliHelpGetPwrmgtSource => '显示设备是使用外部电源还是电池供电。';

  @override
  String get repeater_cliHelpGetPwrmgtBootReason => '显示设备上次启动的原因和上次关机的原因。';

  @override
  String get repeater_cliHelpGetPwrmgtBootMv => '显示设备上次启动时的电池电压。';

  @override
  String get repeater_cliHelpGetBootloaderVer => '显示 nRF52 主板上的引导程序版本。';

  @override
  String get repeater_cliHelpDiscoverNeighbors => '请求附近的转发节点应答，以填充邻居列表。';

  @override
  String get repeater_cliHelpRegions => '列出区域以及哪些区域允许泛洪（F）。';

  @override
  String get repeater_cliHelpRegionDef =>
      '用一条命令添加多个区域：每个名称都放在前一个名称之下。写成 name|parent 可将下一个名称改放到该上级之下。';

  @override
  String get repeater_cliHelpRegionList => '列出允许泛洪（allowed）或不允许泛洪（denied）的区域。';

  @override
  String get repeater_cliHelpRegionDefault => '显示默认区域：此设备自己的泛洪数据包所使用的区域。';

  @override
  String get repeater_cliHelpRegionDefaultSet =>
      '设置默认区域，<null> 表示无。新名称会被添加为区域。立即保存。';

  @override
  String get repeater_cliHelpGpsDiag => '显示用于排查问题的 GPS 详细信息。';

  @override
  String get repeater_cliHelpSensorList => '列出主板的传感器设置。加上一个数字可从列表靠后的位置开始。';

  @override
  String get repeater_cliHelpSensorGet => '显示一项传感器设置。';

  @override
  String get repeater_cliHelpSensorSet => '更改一项传感器设置。';

  @override
  String get repeater_cliHelpSetBridgeChannel => '设置 ESP-NOW 桥接的 Wi-Fi 信道。';

  @override
  String get repeater_commandsListTitle => '命令列表';

  @override
  String get repeater_commandsListNote => '注意：多数 set 命令也有对应的 get 命令';

  @override
  String get repeater_general => '通用';

  @override
  String get repeater_settingsCategory => '设置';

  @override
  String get repeater_bridge => '桥接';

  @override
  String get repeater_logging => '日志';

  @override
  String get repeater_neighborsRepeaterOnly => '邻居（仅转发节点）';

  @override
  String get repeater_regionNote => '区域命令用于管理区域定义和权限';

  @override
  String get repeater_gpsManagement => 'GPS 管理';

  @override
  String get repeater_gpsNote => 'GPS 命令用于位置相关任务';

  @override
  String get telemetry_requestTimeout => '遥测请求超时';

  @override
  String telemetry_errorLoading(String error) {
    return '加载遥测数据时出错：$error';
  }

  @override
  String get telemetry_noData => '暂无遥测数据';

  @override
  String telemetry_updated(String time) {
    return '更新于 $time';
  }

  @override
  String get telemetry_thisRepeater => '本转发节点';

  @override
  String telemetry_sensor(int channel) {
    return '传感器 $channel';
  }

  @override
  String get telemetry_humidityLabel => '湿度';

  @override
  String get telemetry_pressureLabel => '气压';

  @override
  String get telemetry_lightLabel => '光照';

  @override
  String get telemetry_batteryLabel => '电池';

  @override
  String get telemetry_voltageLabel => '电压';

  @override
  String get telemetry_mcuTemperatureLabel => 'MCU 温度';

  @override
  String get telemetry_temperatureLabel => '温度';

  @override
  String get telemetry_currentLabel => '电流';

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
  String get neighbors_receivedData => '已接收邻居信息';

  @override
  String get neighbors_requestTimedOut => '邻居请求超时';

  @override
  String neighbors_errorLoading(String error) {
    return '加载邻居时出错：$error';
  }

  @override
  String get neighbors_repeatersNeighbors => '转发节点的邻居';

  @override
  String get neighbors_noData => '暂无邻居信息';

  @override
  String neighbors_unknownContact(String pubkey) {
    return '未知 $pubkey';
  }

  @override
  String neighbors_heardAgo(String time) {
    return '听到：$time前';
  }

  @override
  String get channelPath_title => '数据包路径';

  @override
  String get channelPath_viewMap => '查看地图';

  @override
  String get channelPath_otherObservedPaths => '其他观察到的路径';

  @override
  String get channelPath_repeaterHops => '转发节点跳数';

  @override
  String get channelPath_noHopDetails => '此数据包未提供详细信息';

  @override
  String get channelPath_messageDetails => '消息详情';

  @override
  String get channelPath_senderLabel => '发送者';

  @override
  String get channelPath_timeLabel => '时间';

  @override
  String get channelPath_repeatsLabel => '重复';

  @override
  String channelPath_pathLabel(int index) {
    return '路径 $index';
  }

  @override
  String get channelPath_observedLabel => '观察到的';

  @override
  String channelPath_observedPathTitle(int index, String hops) {
    return '观察到的路径 $index • $hops';
  }

  @override
  String get channelPath_noLocationData => '无位置信息';

  @override
  String get channelPath_unknownPath => '未知';

  @override
  String get channelPath_floodPath => '泛洪';

  @override
  String get channelPath_directPath => '直连';

  @override
  String chat_meshTraxBytesLeft(int count) {
    return '剩余 $count';
  }

  @override
  String get chat_meshTraxTooLong => '对 MeshTrax 来说太长：将作为标准消息发送';

  @override
  String get chat_standardMode => '标准';

  @override
  String get chat_switchToStandard => '向此联系人发送标准消息';

  @override
  String get chat_switchToMeshTrax => '向此联系人发送 MeshTrax 消息';

  @override
  String get chat_sentStandard => '标准消息';

  @override
  String channelPath_pickedUpOnItsWay(String hops) {
    return '途中收到，剩余：$hops';
  }

  @override
  String channelPath_observedZeroOf(int total) {
    return '0 / $total 跳';
  }

  @override
  String channelPath_observedSomeOf(int observed, int total) {
    return '$observed / $total 跳';
  }

  @override
  String get channelPath_mapTitle => '路径地图';

  @override
  String get channelPath_noRepeaterLocations => '此路径上没有可用的转发节点位置信息';

  @override
  String channelPath_primaryPath(int index) {
    return '路径 $index（主要）';
  }

  @override
  String get channelPath_pathLabelTitle => '路径';

  @override
  String get channelPath_observedPathHeader => '观察到的路径';

  @override
  String channelPath_selectedPathLabel(String label, String prefixes) {
    return '$label • $prefixes';
  }

  @override
  String get channelPath_noHopDetailsAvailable => '此数据包暂无详细信息';

  @override
  String get channelPath_unknownRepeater => '未知转发节点';

  @override
  String get community_title => '社区';

  @override
  String get community_create => '创建社区';

  @override
  String get community_createDesc => '创建新社区并通过二维码分享。';

  @override
  String get community_join => '加入';

  @override
  String get community_joinTitle => '加入社区';

  @override
  String community_joinConfirmation(String name) {
    return '是否加入社区 \"$name\"？';
  }

  @override
  String get community_scanQr => '扫描社区二维码';

  @override
  String get community_scanInstructions => '将摄像头对准社区的二维码';

  @override
  String get community_showQr => '显示二维码';

  @override
  String get community_publicChannel => '社区公共频道';

  @override
  String get community_hashtagChannel => '社区标签频道';

  @override
  String get community_name => '社区名称';

  @override
  String get community_enterName => '请输入社区名称';

  @override
  String community_created(String name) {
    return '社区 \"$name\" 已创建';
  }

  @override
  String community_joined(String name) {
    return '已加入社区 \"$name\"';
  }

  @override
  String get community_qrTitle => '分享社区';

  @override
  String community_qrInstructions(String name) {
    return '扫描此二维码加入 \"$name\"';
  }

  @override
  String get community_hashtagPrivacyHint => '仅社区成员可加入社区标签频道。';

  @override
  String get community_invalidQrCode => '无效的社区二维码';

  @override
  String get community_alreadyMember => '已是成员';

  @override
  String community_alreadyMemberMessage(String name) {
    return '您已是 \"$name\" 的成员。';
  }

  @override
  String get community_addPublicChannel => '添加公共频道';

  @override
  String get community_addPublicChannelHint => '自动添加此社区的公共频道';

  @override
  String get community_noCommunities => '尚未加入任何社区。';

  @override
  String get community_scanOrCreate => '扫描二维码或创建社区以开始。';

  @override
  String get community_manageCommunities => '管理社区';

  @override
  String get community_delete => '退出社区';

  @override
  String community_deleteConfirm(String name) {
    return '是否退出 \"$name\"？';
  }

  @override
  String community_deleteChannelsWarning(int count) {
    return '这将同时删除 $count 个频道及其所有消息。';
  }

  @override
  String community_deleted(String name) {
    return '已退出社区 \"$name\"';
  }

  @override
  String get community_regenerateSecret => '重新生成密钥';

  @override
  String community_regenerateSecretConfirm(String name) {
    return '是否为 \"$name\" 重新生成密钥？所有成员需扫描新的二维码才能继续通信。';
  }

  @override
  String get community_regenerate => '重新生成';

  @override
  String community_secretRegenerated(String name) {
    return '已为 \"$name\" 重新生成密钥';
  }

  @override
  String get community_updateSecret => '更新密钥';

  @override
  String community_secretUpdated(String name) {
    return '“$name”的密钥已更新';
  }

  @override
  String community_scanToUpdateSecret(String name) {
    return '扫描新二维码以更新 \"$name\" 的密钥';
  }

  @override
  String get community_addHashtagChannel => '添加标签频道';

  @override
  String get community_addHashtagChannelDesc => '为此社区创建标签频道';

  @override
  String get community_selectCommunity => '选择社区';

  @override
  String get community_regularHashtag => '普通标签';

  @override
  String get community_regularHashtagDesc => '公共标签频道（任何人都可参与）';

  @override
  String get community_communityHashtag => '社区标签';

  @override
  String get community_communityHashtagDesc => '仅限社区成员';

  @override
  String community_forCommunity(String name) {
    return '为 $name';
  }

  @override
  String get listFilter_tooltip => '筛选与排序';

  @override
  String get listFilter_sortBy => '排序方式';

  @override
  String get listFilter_latestMessages => '最新消息';

  @override
  String get listFilter_heardRecently => '最近听到';

  @override
  String get listFilter_az => 'A-Z';

  @override
  String get listFilter_filters => '筛选';

  @override
  String get listFilter_source => '来源';

  @override
  String get listFilter_saved => '已保存';

  @override
  String get listFilter_discovered => '已发现';

  @override
  String get listFilter_all => '全部';

  @override
  String get listFilter_favorites => '收藏';

  @override
  String get listFilter_addToFavorites => '添加到收藏';

  @override
  String get listFilter_removeFromFavorites => '从收藏中移除';

  @override
  String get listFilter_users => '用户';

  @override
  String get listFilter_repeaters => '转发节点';

  @override
  String get listFilter_roomServers => '房间服务器';

  @override
  String get listFilter_unreadOnly => '仅显示未读';

  @override
  String get listFilter_newGroup => '新建群聊';

  @override
  String get pathTrace_you => '我自己';

  @override
  String get pathTrace_failed => '路径追踪失败。';

  @override
  String get pathTrace_notAvailable => '无法获取路径信息。';

  @override
  String get pathTrace_refreshTooltip => '刷新路径追踪';

  @override
  String get pathTrace_someHopsNoLocation => '某些跳缺少位置信息！';

  @override
  String get pathTrace_clearTooltip => '清除路径';

  @override
  String get pathTrace_tapDestination => '点按您想到达的转发节点。';

  @override
  String get pathTrace_pathfinderPicked => 'Pathfinder 已选好路线。点按“追踪”进行测试。';

  @override
  String get pathTrace_pickWay => '按顺序点按或输入转发节点。';

  @override
  String get pathTrace_pickNext => '点按或输入下一个转发节点，或点按“追踪”。';

  @override
  String pathTrace_noWayToPick(String name) {
    return 'Pathfinder 还不知道到 $name 的路线。请按顺序点按或输入转发节点。';
  }

  @override
  String get pathTrace_to => '目标';

  @override
  String get pathTrace_out => '去程';

  @override
  String get pathTrace_back => '回程';

  @override
  String get pathTrace_backIsGuess => '原路返回：尚不知道回程路线。';

  @override
  String pathTrace_pathfinderWay(int n) {
    return 'Pathfinder 路线 $n';
  }

  @override
  String pathTrace_likely(int percent) {
    return '可能性 $percent%';
  }

  @override
  String pathTrace_outByWay(int n, int count) {
    return '去程：第 $n 条路线（共 $count 条）';
  }

  @override
  String pathTrace_backByWay(int n, int count) {
    return '回程：第 $n 条路线（共 $count 条）';
  }

  @override
  String get pathTrace_otherWays => '其他路线';

  @override
  String get pathTrace_trace => '追踪';

  @override
  String get pathTrace_chooseMyself => '自己选择路线';

  @override
  String get pathTrace_letPathfinder => '让 Pathfinder 选择';

  @override
  String pathTrace_noWayShort(String name) {
    return 'Pathfinder 还不知道到 $name 的路线。';
  }

  @override
  String customPath_to(String name) {
    return '到 $name';
  }

  @override
  String customPath_full(int n) {
    return '一条路径最多包含 $n 个转发节点。';
  }

  @override
  String get repeaterBox_label => '按代码或名称添加';

  @override
  String repeaterBox_codeLength(int chars) {
    return '每个代码为 $chars 个字符。';
  }

  @override
  String get repeaterBox_noSuchName => '没有叫这个名称的转发节点。';

  @override
  String repeaterBox_codeUnknown(String code) {
    return '没有联系人的代码是 $code。仍可用 + 添加。';
  }

  @override
  String get pathTrace_backSameWay => '原路返回';

  @override
  String get pathTrace_levelStrong => '强';

  @override
  String get pathTrace_levelGood => '良好';

  @override
  String get pathTrace_levelFair => '一般';

  @override
  String get pathTrace_levelWeak => '弱';

  @override
  String get pathTrace_levelVeryWeak => '差';

  @override
  String get pathTrace_waiting => '已发送。正在等待返回。';

  @override
  String get pathTrace_notSent => '未发送';

  @override
  String get pathTrace_showOnMap => '在地图上显示';

  @override
  String get repeaterPing_pinging => '正在 Ping…';

  @override
  String get repeaterPing_again => '再次 Ping';

  @override
  String pathTrace_notSentWidth(int width) {
    return '追踪需要 1 字节或 2 字节的转发节点代码。此路线使用的是 $width 字节代码。';
  }

  @override
  String get pathTrace_notSentRefused => '电台未接受此追踪。';

  @override
  String get pathTrace_notSentOffline => '未连接电台。';

  @override
  String get pathTrace_tracing => '正在追踪…';

  @override
  String pathTrace_tryOf(int n, int total) {
    return '尝试 $n/$total';
  }

  @override
  String get pathTrace_tryingAgain => '正在重试';

  @override
  String get pathTrace_noAnswerSoFar => '尚无应答。追踪在每个转发节点只发送一次，所以一时繁忙就会丢失。';

  @override
  String get pathTrace_reached => '已到达';

  @override
  String get pathTrace_noAnswer => '无应答';

  @override
  String pathTrace_tookFirstTry(String seconds) {
    return '$seconds 秒 · 首次尝试';
  }

  @override
  String pathTrace_tookTry(String seconds, int n) {
    return '$seconds 秒 · 第 $n 次尝试';
  }

  @override
  String get pathTrace_cameLate => '在停止尝试之后才返回。';

  @override
  String pathTrace_triesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '尝试 $n 次',
      one: '尝试 1 次',
    );
    return '$_temp0';
  }

  @override
  String get pathTrace_thereAndBack => '往返。';

  @override
  String pathTrace_weakestLink(String from, String to) {
    return '最弱的链路是 $from 到 $to。';
  }

  @override
  String get pathTrace_didNotComeBack => '追踪没有返回。';

  @override
  String get pathTrace_didNotComeBackEither => '按 Pathfinder 的次优路线，追踪也没有返回。';

  @override
  String get pathTrace_again => '再次追踪';

  @override
  String get pathTrace_changeWay => '更改路线';

  @override
  String get contacts_pathTrace => '路径追踪';

  @override
  String get contacts_ping => 'Ping';

  @override
  String get contacts_showOnMap => '在地图上显示';

  @override
  String get contacts_repeaterPathTrace => 'Trace 转发节点';

  @override
  String get contacts_repeaterPing => 'Ping 转发节点';

  @override
  String get contacts_roomPathTrace => 'Trace 房间服务器';

  @override
  String get contacts_roomPing => 'Ping 房间服务器';

  @override
  String get contacts_chatTraceRoute => '路由追踪';

  @override
  String contacts_pathTraceTo(String name) {
    return '追踪至 $name 的路径';
  }

  @override
  String get contacts_clipboardEmpty => '剪贴板为空';

  @override
  String get contacts_invalidAdvertFormat => '无效的联系人信息格式';

  @override
  String get contacts_contactImported => '联系人已导入';

  @override
  String get contacts_contactImportFailed => '导入联系人失败。';

  @override
  String contacts_alreadyInContacts(String name) {
    return '$name 已在你的联系人中。';
  }

  @override
  String get contacts_zeroHopAdvert => '发送零跳广播';

  @override
  String get contacts_floodAdvert => '发送泛洪广播';

  @override
  String get contacts_copyAdvertToClipboard => '复制广播到剪贴板';

  @override
  String get contacts_addContactFromClipboard => '从剪贴板添加联系人';

  @override
  String get contacts_ShareContactZeroHop => '通过广播分享联系人';

  @override
  String get contacts_shareByAdvertFailed => '电台无法分享此联系人。它需要先收到该联系人的广播。';

  @override
  String get contacts_zeroHopContactAdvertSent => '零跳广播已发送';

  @override
  String get contacts_zeroHopContactAdvertFailed => '发送联系人广播失败。';

  @override
  String get contacts_contactAdvertCopyFailed => '复制广播到剪贴板失败。';

  @override
  String get contacts_addContact => '添加联系人';

  @override
  String get notification_activityTitle => 'MeshCore 活动';

  @override
  String notification_messagesCount(int count) {
    return '$count 条消息';
  }

  @override
  String notification_channelMessagesCount(int count) {
    return '$count 条频道消息';
  }

  @override
  String notification_newNodesCount(int count) {
    return '$count 个新节点';
  }

  @override
  String notification_newTypeDiscovered(String contactType) {
    return '发现新 $contactType';
  }

  @override
  String get notification_receivedNewMessage => '收到新消息';

  @override
  String get settings_gpxExportRepeaters => '导出转发节点/房间服务器到 GPX';

  @override
  String get settings_gpxExportRepeatersSubtitle => '导出带位置的转发节点/房间服务器到 GPX 文件';

  @override
  String get settings_gpxExportContacts => '导出伙伴到 GPX';

  @override
  String get settings_gpxExportContactsSubtitle => '导出带位置的伙伴到 GPX 文件';

  @override
  String get settings_gpxExportAll => '导出所有联系人到 GPX';

  @override
  String get settings_gpxExportAllSubtitle => '导出所有带位置的联系人到 GPX 文件';

  @override
  String get settings_gpxExportSuccess => 'GPX 文件导出成功';

  @override
  String get settings_gpxExportNoContacts => '没有可导出的联系人';

  @override
  String get settings_gpxExportNotAvailable => '您的设备/操作系统不支持';

  @override
  String get settings_gpxExportError => '导出时出错';

  @override
  String get settings_gpxExportRepeatersRoom => '转发节点与房间服务器位置';

  @override
  String get settings_gpxExportChat => '伙伴位置';

  @override
  String get settings_gpxExportAllContacts => '所有联系人位置';

  @override
  String get settings_gpxExportShareText => '来自 MeshTrax 的地图数据导出';

  @override
  String get settings_gpxExportShareSubject => 'MeshTrax GPX 地图数据导出';

  @override
  String get snrIndicator_nearByRepeaters => '附近的重复器';

  @override
  String get channelLoad_title => '此电台处的信道负载';

  @override
  String get channelLoad_measuring => '正在测量，约 2 分钟...';

  @override
  String channelLoad_figure(int busy, int errors) {
    return '占用 $busy% · 错误 $errors%';
  }

  @override
  String channelLoad_minutes(int minutes) {
    return '$minutes 分钟';
  }

  @override
  String get nearbyHelp_tooltip => '关于此列表';

  @override
  String get nearbyHelp_intro => '您的电台能直接听到的转发节点，以及其中哪些能听到您。您的消息会经其中之一进入网络。';

  @override
  String get nearbyHelp_discoverHead => 'Discover';

  @override
  String get nearbyHelp_discover =>
      '请求范围内的每个转发节点应答。应答的转发节点此刻能听到您。每个转发节点每 2 分钟最多应答 4 次。';

  @override
  String get nearbyHelp_listHead => '列表';

  @override
  String get nearbyHelp_answered => '应答了最近一次 Discover：它能听到您。';

  @override
  String get nearbyHelp_answeredBefore => '应答过较早的 Discover，但没有应答最近一次。';

  @override
  String get nearbyHelp_heardOnly => '仅听到：您的电台能听到它，但它没有应答。';

  @override
  String get nearbyHelp_shared => '通过多个联系人共用的短代码听到。斜体名称是其中最近的一个。点按该行可查看全部。';

  @override
  String get nearbyHelp_location => '其位置已知。';

  @override
  String get nearbyHelp_regions => '它转发的区域，在您发起 Discover 后询问得知。';

  @override
  String get nearbyHelp_up => '上行：它收到您信号的好坏。SNR，单位 dB，越高越好。';

  @override
  String get nearbyHelp_down => '下行：您收到它信号的好坏。SNR，单位 dB，越高越好。';

  @override
  String get nearbyHelp_tap => '点按转发节点即可登录。';

  @override
  String get channelLoad_helpTitle => '信道负载';

  @override
  String get channelLoad_helpBusy => '“占用”指此电台听到信道正被使用的时间比例。';

  @override
  String get channelLoad_helpTick => '条形显示最近 5 分钟。横跨其上的刻度线显示最近 1 小时。';

  @override
  String get channelLoad_helpLimit =>
      '网络中的电台不会轮流发送，所以远在信道占满之前，数据包就会开始碰撞。超过 25% 时网络变慢。超过 40% 时会丢失很多消息。';

  @override
  String get channelLoad_helpErrors => '错误是此电台听到但无法读取的数据包，主要由碰撞或信号弱造成。';

  @override
  String get channelLoad_helpHere =>
      '这些都是从您的电台当前所在位置看到的情况。位置很重要：移动它，列表和负载都会改变。山上的转发节点能听到更多网络，可能繁忙得多。';

  @override
  String get snrIndicator_lastSeen => '最近访问';

  @override
  String get contactsSettings_title => '联系人设置';

  @override
  String get contactsSettings_autoAddTitle => '自动发现';

  @override
  String get contactsSettings_otherTitle => '其他联系人相关设置';

  @override
  String get contactsSettings_autoAddUsersTitle => '自动添加用户';

  @override
  String get contactsSettings_autoAddUsersSubtitle => '允许伴侣自动添加发现的用户';

  @override
  String get contactsSettings_autoAddRepeatersTitle => '自动添加重复器';

  @override
  String get contactsSettings_autoAddRepeatersSubtitle => '允许伴侣自动添加发现的重复器';

  @override
  String get contactsSettings_autoAddRoomServersTitle => '自动添加房间服务器';

  @override
  String get contactsSettings_autoAddRoomServersSubtitle => '允许伴侣自动添加发现的房间服务器';

  @override
  String get contactsSettings_autoAddSensorsTitle => '自动添加传感器';

  @override
  String get contactsSettings_autoAddSensorsSubtitle => '允许伴侣自动添加发现的传感器';

  @override
  String get contactsSettings_overwriteOldestTitle => '覆盖最旧的';

  @override
  String get contactsSettings_overwriteOldestSubtitle =>
      '当联系人列表已满时，将替换最老的非收藏联系人。';

  @override
  String get discoveredContacts_Title => '已发现的联系人';

  @override
  String get discoveredContacts_noMatching => '没有匹配的联系人';

  @override
  String get listFilter_searchHint => '搜索...';

  @override
  String get discoveredContacts_searchHint => '搜索已发现的联系人';

  @override
  String get discoveredContacts_contactAdded => '联系人已添加';

  @override
  String get discoveredContacts_addContact => '添加联系人';

  @override
  String get discoveredContacts_deleteContact => '删除联系人';

  @override
  String get discoveredContacts_deleteContactAll => '删除已发现的联系人';

  @override
  String get discoveredContacts_deleteContactAllContent => '您确定要删除所有发现的联系人吗？';

  @override
  String get chat_sendCooldown => '请稍等片刻后再尝试发送。';

  @override
  String get chat_notConnected => '未连接电台。消息未发送。';

  @override
  String get appSettings_jumpToOldestUnread => '跳转到最旧、未读的文章';

  @override
  String get appSettings_jumpToOldestUnreadSubtitle =>
      '在打开包含未读消息的聊天时，请滚动到第一个未读消息，而不是最新的消息。';

  @override
  String get appSettings_languageHu => '匈牙利';

  @override
  String get appSettings_languageJa => '日语';

  @override
  String get appSettings_languageKo => '韩语';

  @override
  String get radioStats_screenTitle => '广播统计数据';

  @override
  String get radioStats_notConnected => '连接到设备以查看收音机统计信息。';

  @override
  String get radioStats_firmwareTooOld => '使用无线电统计功能需要配合使用 v8 或更高版本的固件。';

  @override
  String get radioStats_waiting => '正在等待数据…';

  @override
  String radioStats_noiseFloor(int noiseDbm) {
    return '噪声水平：$noiseDbm dBm';
  }

  @override
  String radioStats_lastRssi(int rssiDbm) {
    return '上次 RSSI 值：$rssiDbm dBm';
  }

  @override
  String radioStats_lastSnr(String snr) {
    return '上次 SNR：$snr dB';
  }

  @override
  String radioStats_txAir(int seconds) {
    return 'TX 频道播出时间（总时长）：$seconds 秒';
  }

  @override
  String radioStats_rxAir(int seconds) {
    return 'RX 使用时长（总时长）：$seconds 秒';
  }

  @override
  String get radioStats_chartCaption => '近期的噪声水平（dBm）。';

  @override
  String radioStats_stripNoise(int noiseDbm) {
    return '噪声水平：$noiseDbm dBm';
  }

  @override
  String get radioStats_stripWaiting => '正在获取收音机数据…';

  @override
  String get radioStats_settingsTile => '广播统计数据';

  @override
  String get radioStats_settingsSubtitle => '噪声水平、RSSI、信噪比和空中时间';

  @override
  String get translation_title => '翻译';

  @override
  String get translation_enableTitle => '启用翻译功能';

  @override
  String get translation_enableSubtitle => '翻译收到的消息，并允许在发送前进行翻译。';

  @override
  String get translation_composerTitle => '在发送之前进行翻译';

  @override
  String get translation_composerSubtitle => '控制作曲家翻译图标的默认状态。';

  @override
  String get translation_targetLanguage => '目标语言';

  @override
  String get translation_useAppLanguage => '使用应用程序语言';

  @override
  String get translation_downloadedModelLabel => '下载的模型';

  @override
  String get translation_presetModelLabel => '预设的 Hugging Face 模型';

  @override
  String get translation_manualUrlLabel => '手动模型网址';

  @override
  String get translation_downloadModel => '下载模型';

  @override
  String get translation_downloading => '正在下载...';

  @override
  String get translation_working => '工作中...';

  @override
  String get translation_stop => '停止';

  @override
  String get translation_mergingChunks => '将下载的片段合并成最终文件...';

  @override
  String get translation_downloadedModels => '下载的模型';

  @override
  String get translation_deleteModel => '删除模型';

  @override
  String get translation_modelDownloaded => '翻译模型已下载。';

  @override
  String get translation_downloadStopped => '下载已停止。';

  @override
  String translation_downloadFailed(String error) {
    return '下载失败：$error';
  }

  @override
  String get translation_enterUrlFirst => '首先，请输入模型的 URL。';

  @override
  String get scanner_linuxPairingShowPin => '显示PIN码';

  @override
  String get scanner_linuxPairingHidePin => '隐藏 PIN';

  @override
  String get scanner_linuxPairingPinTitle => '蓝牙配对 PIN';

  @override
  String scanner_linuxPairingPinPrompt(String deviceName) {
    return '输入 $deviceName 的 PIN 码（如果为空，则留空）。';
  }

  @override
  String get translation_messageTranslation => '消息翻译';

  @override
  String get translation_translateBeforeSending => '在发送前进行翻译';

  @override
  String get translation_composerEnabledHint => '消息将在发送前进行翻译。';

  @override
  String get translation_composerDisabledHint => '使用原始的打字方式发送消息。';

  @override
  String translation_translateTo(String language) {
    return '翻译成 $language';
  }

  @override
  String get translation_translationOptions => '翻译选项';

  @override
  String get translation_systemLanguage => '系统语言';

  @override
  String get routing_title => '路由';

  @override
  String routing_route(String route) {
    return '已存路径：$route';
  }

  @override
  String get routing_noRoute => '暂无 — 下一条消息会泛洪发送并学习路径';

  @override
  String get routing_noRoutePathfinder => '暂无';

  @override
  String get routing_auto => '自动';

  @override
  String get routing_autoSubtitle => '使用电台已存的路径。推荐。';

  @override
  String get routing_pathfinderOn => 'Pathfinder 已开启：优先尝试学到的路由';

  @override
  String get routing_flood => '始终泛洪';

  @override
  String get routing_floodSubtitle => '每条消息都发往整个网络';

  @override
  String get routing_custom => '自定义路径';

  @override
  String get routing_customSubtitle => '自己选择转发节点';

  @override
  String get routing_forget => '重置路径';

  @override
  String get routing_forgetDone => '路径已重置。下一条消息会泛洪发送并学习新路径。';

  @override
  String get routing_forgetDonePathfinder => '路径已重置。';

  @override
  String get routing_pathfinder => 'Pathfinder 掌握的信息';

  @override
  String get routing_pathfinderSubtitle => '能听到您和对方的转发节点，以及学到的往返路由';

  @override
  String get path_direct => '直连 — 不经过转发节点';

  @override
  String get path_directSubtitle => '仅当对方能直接听到本电台时';

  @override
  String get chat_kindFlood => '泛洪';

  @override
  String get chat_kindDirect => '直连';

  @override
  String chat_kindRoute(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '跳',
      one: '跳',
    );
    return '路由（$count $_temp0）';
  }

  @override
  String get chat_statusQueued => '排队中';

  @override
  String get chat_channelNoSign => '已发送 · 不知道谁收到了';

  @override
  String chat_sentByItsClock(String time) {
    return '按发送方时钟 $time 发送';
  }

  @override
  String chat_narrowHashNotice(String name) {
    return '$name 的电台发送的是短转发节点代码（1 字节）。在对方电台改用 2 字节代码之前，Pathfinder 无法学习到对方的路由。';
  }

  @override
  String chat_statusSending(String kind) {
    return '正在发送 · $kind';
  }

  @override
  String chat_statusRetrying(int attempt, int max, String kind) {
    return '正在重试 · $kind · 第 $attempt/$max 次';
  }

  @override
  String chat_statusDelivered(String kind, String secs) {
    return '已收到 · $kind · $secs 秒';
  }

  @override
  String chat_statusDeliveredAttempt(int attempt, String kind, String secs) {
    return '第 $attempt 次尝试收到 · $kind · $secs 秒';
  }

  @override
  String chat_statusDeliveredLate(String kind, String secs) {
    return '延迟收到 · $kind · $secs 秒';
  }

  @override
  String chat_statusDeliveredShort(String secs) {
    return '已收到 · $secs 秒';
  }

  @override
  String chat_statusFailed(int attempts) {
    String _temp0 = intl.Intl.pluralLogic(
      attempts,
      locale: localeName,
      other: '次',
      one: '次',
    );
    return '尝试 $attempts $_temp0后失败 · 点按重新发送';
  }

  @override
  String get chat_statusFailedShort => '失败 · 点按重新发送';

  @override
  String get chat_resending => '正在重新发送';

  @override
  String get pathfinderHelp_title => 'Pathfinder 的作用';

  @override
  String get pathfinderHelp_what =>
      '您的电台为每个联系人只记住一条路由。这条路由上的消息发送失败时，MeshTrax 会改为向整个网络泛洪。Pathfinder 会收听电台听到的一切：转发节点的广播、频道里的聊天、其他人的消息。据此，它会绘制一张地图，标出哪些转发节点能互相听到、哪些能听到您，以及哪些能听到您的每个联系人。';

  @override
  String get pathfinderHelp_how =>
      '发送消息时，Pathfinder 会先尝试最佳路由，再尝试次佳路由，万不得已时才泛洪。琥珀色路径图标表示该消息经 Pathfinder 路由发送。';

  @override
  String get pathfinderHelp_learning =>
      '学习需要时间。全新的地图一无所知，所以在学到路由之前，您的消息起初会以泛洪方式发出。在同一个地方收听几个小时后，它才开始提供路由，而每一次送达或失败都会让它学到更多。第一天别对它抱太大期望；每次换到新的地方，效果也会再次变差一段时间。';

  @override
  String get pathfinderHelp_discover =>
      '当 Pathfinder 不确定此处哪些转发节点能听到您时，它会发送一次简短的 Discover（仅在发送失败后，且最多每 10 分钟一次）；如果您的电台带 GPS，它还会在这部手机上按约 500 米见方的区域记录哪些转发节点听到过您，但绝不会记录您的确切位置。';

  @override
  String get pathfinderHelp_off => '关闭 Pathfinder 后，电台会完全按照以前的方式进行路由。';

  @override
  String get pathfinderHelp_dontShowAgain => '不再显示';

  @override
  String get pathfinderHelp_ok => '确定';

  @override
  String get settings_pathGraph => 'Pathfinder';

  @override
  String get settings_pathGraphSubtitle =>
      '从电台听到的所有内容中学习路由，发私信时优先尝试最佳路由。琥珀色路径图标表示该消息经 Pathfinder 路由发送。';

  @override
  String get map_routeAndTrace => '路由与追踪';

  @override
  String get map_pathfinderTrace => '往返追踪';

  @override
  String get map_pathfinderTraceSubtitle => '去程走 Pathfinder 的最佳路由，回程走最佳回程路由';

  @override
  String get map_routeBackMirrored => '尚不知道回程路由 — 原路返回';

  @override
  String get map_traceHelpTitle => '路径追踪按钮';

  @override
  String get map_traceHelpCustom => '自己输入或选择转发节点。';

  @override
  String get map_traceHelpRun => '沿您点按的转发节点单程发送追踪。';

  @override
  String get map_traceHelpThereAndBack => '往返';

  @override
  String get map_traceHelpThereAndBackSubtitle => '发出追踪，然后沿相同的转发节点反向返回。';

  @override
  String get map_traceHelpPathfinder =>
      'Pathfinder 会选出经过您最后点按的两个转发节点的最佳路由，以及返回您的最佳路由。结果会让 Pathfinder 知道哪些链路真正可用。需要点按两个转发节点。';

  @override
  String get map_traceHelpRemoveLast => '从路径中移除最后一个转发节点。';

  @override
  String get map_traceHelpCancel => '停止构建追踪。在点按任何转发节点之前显示。';

  @override
  String get chat_resendingByRoute => '正在通过您设置的路由重新发送';

  @override
  String get room_mute => '静音房间';

  @override
  String get room_unmute => '取消静音房间';

  @override
  String get room_roleAdmin => '管理员';

  @override
  String get room_roleMember => '成员';

  @override
  String get room_roleReadOnly => '只读';

  @override
  String room_clockOff(int minutes) {
    return '房间时钟偏差约 $minutes 分钟 — 消息时间可能不准确';
  }

  @override
  String get room_fixClock => '校正时钟';

  @override
  String get room_clockSyncSent => '已向房间发送时钟同步';

  @override
  String get room_readOnlyNotice => '只读：房间未接受您的密码，您发送的消息无法送达其他成员。';

  @override
  String get room_postAnnouncement => '发布公告';

  @override
  String get room_postAnnouncementSubtitle => '以房间名义向所有成员发送消息';

  @override
  String get room_announcementSent => '公告已发布';

  @override
  String get room_announcementFailed => '发布公告失败';

  @override
  String get room_users => '房间用户';

  @override
  String get room_usersSubtitle => '查看管理员并设置角色';

  @override
  String get room_usersAdminsNote => '房间仅列出管理员。使用房间密码加入的成员不会显示。';

  @override
  String get room_usersLoadFailed => '无法加载管理员列表';

  @override
  String get room_setUserRole => '设置角色';

  @override
  String get room_removeAccess => '移除访问权限';

  @override
  String get room_removeOnlyUnknown => '该用户不在您的联系人中，只能移除，无法更改。';

  @override
  String get room_roleUpdated => '角色已更新';

  @override
  String get room_roleUpdateFailed => '更改角色失败';

  @override
  String get room_postsStored => '已存帖子';

  @override
  String get room_postsDelivered => '已送达帖子';

  @override
  String get room_reloadPosts => '重新加载最近帖子';

  @override
  String get room_reloadPostsExplain =>
      '请求房间重新发送最近的帖子（最多保留 32 条）。需要输入房间密码。已有的消息会保留。';

  @override
  String get room_reloadFailed => '无法在电台上重置房间';

  @override
  String get companionCli_title => '命令行';

  @override
  String get companionCli_settingsSubtitle => '向此电台输入文本命令';

  @override
  String get companionCli_rebooting => '正在重启电台…';

  @override
  String get companionCli_cancelled => '已取消';

  @override
  String get companionCli_poweringOff => '正在关闭电台…';

  @override
  String get companionCli_noReply => '电台没有回复。请重试。';

  @override
  String get companionCli_powerOffTitle => '关闭电台？';

  @override
  String get companionCli_powerOffBody => '在您按下按钮或接通电源之前，它会一直保持关闭。';

  @override
  String get companionCli_powerOff => '关闭';

  @override
  String get companionCli_quickBoard => '主板';

  @override
  String get companionCli_quickWifiStatus => 'Wi‑Fi 状态';

  @override
  String get companionCli_quickWifiAddress => 'Wi‑Fi 地址';

  @override
  String get companionCli_helpBoard => '显示主板的制造商和型号。';

  @override
  String get companionCli_helpReboot => '重启电台。';

  @override
  String get companionCli_helpPowerOff => '关闭电台。';

  @override
  String get companionCli_helpSetPin => '设置蓝牙配对 PIN。重启后生效。';

  @override
  String get companionCli_helpSetTzOffset =>
      '设置电台自身屏幕上的时钟在 UTC 基础上增加的小时数（-12 到 +14）。';

  @override
  String get companionCli_helpSetTx => '设置发射功率（dBm）。立即生效。';

  @override
  String get companionCli_helpSetIntThresh => '设置干扰阈值（dB）。设为 0 则关闭干扰检测。';

  @override
  String get companionCli_helpSetCad => '发送前先监听是否有其他电台在发射（信道活动检测）。';

  @override
  String get companionCli_helpSetRxGain => '增强接收增益，适用于 SX126x 电台。';

  @override
  String get companionCli_helpSetPathHashMode =>
      '路由中每个转发节点占用的字节数：0 = 1 字节，1 = 2 字节，2 = 3 字节。';

  @override
  String get companionCli_helpWifiStatus => '显示电台是否已连接 Wi‑Fi 网络。';

  @override
  String get companionCli_helpWifiIp => '显示电台在 Wi‑Fi 网络中的地址。';

  @override
  String get companionCli_helpWifiSsid => '设置 Wi‑Fi 网络名称。重启后生效。';

  @override
  String get companionCli_helpWifiPwd => '设置 Wi‑Fi 密码。重启后生效。';

  @override
  String get companionCli_helpWifiEnabled => '开启（1）或关闭（0）Wi‑Fi。重启后生效。';

  @override
  String get companionCli_helpWifiClear => '忘记 Wi‑Fi 网络。重启后生效。';

  @override
  String get companionCli_remoteNoReply =>
      '没有回复。对方电台需要 1.18 或更高版本的固件，并且必须允许您使用其命令行。';

  @override
  String get companionCli_remoteSentNoAnswer => '已发送。电台不会回复重启或关机命令。';

  @override
  String companionCli_blocked(String name, String command) {
    return '$name 试图使用您电台的命令行：“$command”。已被拒绝。';
  }

  @override
  String companionCli_blockedBody(String command) {
    return '试图使用您电台的命令行：“$command”。已被拒绝。';
  }

  @override
  String get contact_remoteCli => '允许远程命令行';

  @override
  String get contact_remoteCliSubtitle => '允许此联系人在您的电台上运行命令';

  @override
  String contact_remoteCliWarningTitle(String name) {
    return '允许 $name 控制您的电台？';
  }

  @override
  String contact_remoteCliWarning(String name) {
    return '$name 将能更改您电台的设置、读取您的 Wi‑Fi 密码、重命名您的电台，以及重启或关闭它。只允许您完全信任的人。';
  }

  @override
  String get contact_remoteCliAllow => '允许';

  @override
  String get connection_secondApp => '另一个应用已连接到此电台。消息和设置可能会混乱。请关闭另一个应用。';

  @override
  String get wifi_title => 'Wi‑Fi';

  @override
  String get wifi_settingsSubtitle => '网络、密码和连接';

  @override
  String get wifi_use => '使用 Wi‑Fi';

  @override
  String get wifi_networkName => '网络名称';

  @override
  String get wifi_password => '密码';

  @override
  String get wifi_passwordUnchanged => '未更改';

  @override
  String get wifi_showPassword => '显示密码';

  @override
  String get wifi_nameMissing => '请输入网络名称';

  @override
  String get wifi_nameTooLong => '网络名称过长（最多 32 字节）';

  @override
  String get wifi_passwordTooLong => '密码过长（最多 63 字节）';

  @override
  String get wifi_savedRestart => '已保存。Wi‑Fi 更改将在电台重启后生效。';

  @override
  String get wifi_forget => '忘记网络';

  @override
  String get wifi_forgetConfirm => '忘记此 Wi‑Fi 网络？电台重启后将不再使用 Wi‑Fi。';

  @override
  String wifi_notAccepted(String reply) {
    return '电台未接受：$reply';
  }

  @override
  String get wifi_noReply => '电台没有回复。请重试。';

  @override
  String get wifi_restartTitle => '重启电台？';

  @override
  String get wifi_later => '稍后';

  @override
  String get wifi_loadFailed => '无法从电台读取 Wi‑Fi 设置。';

  @override
  String wifi_connectedTo(String address) {
    return '已连接 · $address';
  }

  @override
  String get wifi_notConnected => '未连接 Wi‑Fi';

  @override
  String wifi_portNote(int port) {
    return '同一网络中的应用可以通过端口 $port 连接';
  }

  @override
  String get wifi_connectOverWifi => '通过 Wi‑Fi 连接';

  @override
  String wifi_connectOverWifiBody(String address, int port) {
    return 'MeshTrax 将断开与此电台的连接，并打开已填好 $address、端口 $port 的 TCP 页面。请在那里点按“连接”。';
  }

  @override
  String get wifi_noteRestart => '更改将在电台重启后生效。';

  @override
  String get wifi_noteSecurity => '您 Wi‑Fi 网络中的任何人都能通过端口 5000 连接到电台，而且无需密码。';

  @override
  String get wifi_noteBattery => 'Wi‑Fi 会让电台保持唤醒，因此电池消耗更快。';

  @override
  String get wifi_noteWrongPassword => '如果密码错误，电台会每隔几秒不断重试。蓝牙仍可正常使用。';

  @override
  String get room_selfDemoteWarning => '您正在更改自己的访问权限。如果放弃管理员角色，只能通过房间自身的控制台恢复。';

  @override
  String get scanner_offlineMaps => '离线地图';

  @override
  String get appSettings_offlineMaps => '离线地图';

  @override
  String get appSettings_offlineMapsNone => '未下载';

  @override
  String appSettings_offlineMapsRegions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个地区',
      one: '1 个地区',
    );
    return '$_temp0';
  }

  @override
  String appSettings_offlineMapsChartAreas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个海图区域',
      one: '1 个海图区域',
    );
    return '$_temp0';
  }

  @override
  String appSettings_offlineMapsUpdates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '有 $count 个更新',
      one: '有 1 个更新',
    );
    return '$_temp0';
  }

  @override
  String get appSettings_mapDownloadsWifiOnly => '仅在 Wi‑Fi 下下载';

  @override
  String get appSettings_mapDownloadsWifiOnlySubtitle => '下载会等待 Wi‑Fi 连接';

  @override
  String get offlineMaps_title => '离线地图';

  @override
  String get offlineMaps_tabMaps => '地图';

  @override
  String get offlineMaps_tabCharts => '海图';

  @override
  String get offlineMaps_chartsNotice => '不可用于导航 · 为什么？';

  @override
  String offlineMaps_chartsSuggested(String coast) {
    return '推荐 · $coast';
  }

  @override
  String get offlineMaps_chartsByCoast => '按海岸划分的海图区域';

  @override
  String offlineMaps_chartsCoastSummary(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个区域',
      one: '1 个区域',
    );
    return '$_temp0 · $size';
  }

  @override
  String offlineMaps_chartsDownloadedCount(int count) {
    return '已下载 $count 个';
  }

  @override
  String offlineMaps_chartsSelectedCount(int count) {
    return '已选 $count 个';
  }

  @override
  String get offlineMaps_selectAll => '全选';

  @override
  String get offlineMaps_clearSelection => '清除';

  @override
  String offlineMaps_chartsAlsoIn(String coasts) {
    return '也属于 $coasts';
  }

  @override
  String get offlineMaps_chartsNotAvailable => '暂不可用';

  @override
  String get offlineMaps_chartsHint => 'NOAA 海图在“海图”标签页中按海岸选择。';

  @override
  String offlineMaps_chartsName(String area) {
    return '$area NOAA 海图';
  }

  @override
  String offlineMaps_chartsAreaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个区域',
      one: '1 个区域',
    );
    return '$_temp0';
  }

  @override
  String get offlineMaps_tabDownloaded => '已下载';

  @override
  String get offlineMaps_refresh => '检查新地图';

  @override
  String get offlineMaps_loading => '正在加载可用地图…';

  @override
  String get offlineMaps_serverError => '无法连接地图服务器';

  @override
  String get offlineMaps_unavailable => '暂无可用地图';

  @override
  String get offlineMaps_unavailableHint => '请稍后再查看。';

  @override
  String get offlineMaps_chartsUnavailable => '暂无可用的 NOAA 海图';

  @override
  String offlineMaps_cachedFrom(String date) {
    return '正在显示 $date 的列表';
  }

  @override
  String get offlineMaps_needsNewerApp => '请更新 MeshTrax 以获取最新地图。';

  @override
  String get offlineMaps_world => '世界';

  @override
  String get offlineMaps_suggested => '推荐';

  @override
  String get offlineMaps_regions => '地区';

  @override
  String offlineMaps_regionsIn(String name) {
    return '$name 的地区';
  }

  @override
  String offlineMaps_inside(int count) {
    return '包含 $count 个';
  }

  @override
  String offlineMaps_storageUsed(String size) {
    return '本设备上的离线地图占用 $size';
  }

  @override
  String offlineMaps_storageUsedCard(String size) {
    return 'SD 卡上的离线地图占用 $size';
  }

  @override
  String get offlineMaps_storeOn => '地图存储位置';

  @override
  String get offlineMaps_storeOnCard => 'SD 卡';

  @override
  String get offlineMaps_storeOnPhone => '这部手机';

  @override
  String offlineMaps_spaceFree(String size) {
    return '可用 $size';
  }

  @override
  String get offlineMaps_cardNotIn => '未插入手机';

  @override
  String offlineMaps_moveToCardProgress(String done, String total) {
    return '正在把地图移到 SD 卡：$done / $total';
  }

  @override
  String offlineMaps_moveToPhoneProgress(String done, String total) {
    return '正在把地图移到这部手机：$done / $total';
  }

  @override
  String get offlineMaps_moveCopied => '地图已复制。关闭 MeshTrax 再重新打开，即可完成移动。';

  @override
  String get offlineMaps_moveWaiting =>
      '地图已复制。要完成移动，请等地图下载完成或取消下载，然后关闭 MeshTrax 再重新打开。';

  @override
  String get offlineMaps_moveReopen => '关闭 MeshTrax 再重新打开，即可把地图存储在这部手机上。';

  @override
  String offlineMaps_moveNoRoom(String needed, String free) {
    return '空间不足，无法移动地图：需要 $needed，可用 $free。';
  }

  @override
  String offlineMaps_downloadNoRoom(String needed, String free) {
    return '空间不足，无法下载：需要 $needed，可用 $free。';
  }

  @override
  String offlineMaps_moveFailed(String error) {
    return '地图移动已中止：$error';
  }

  @override
  String get offlineMaps_cardOut =>
      '存有您地图的 SD 卡不在手机里。请把它插回去再重新打开 MeshTrax，或把地图存储在这部手机上。';

  @override
  String get offlineMaps_cardTakenOut =>
      '存有您地图的 SD 卡已被取出。请把它插回去，然后关闭 MeshTrax 再重新打开。';

  @override
  String get offlineMaps_cardBack => 'SD 卡已插回。关闭 MeshTrax 再重新打开，即可使用卡上的地图。';

  @override
  String get offlineMaps_downloadsWaitCard => '下载等待中：存有您地图的 SD 卡已取出。';

  @override
  String offlineMaps_updates(int count) {
    return '更新（$count）';
  }

  @override
  String offlineMaps_updateAll(String size) {
    return '全部更新 $size';
  }

  @override
  String get offlineMaps_downloading => '正在下载';

  @override
  String get offlineMaps_update => '更新';

  @override
  String offlineMaps_downloadedOn(String date) {
    return '下载于 $date';
  }

  @override
  String get offlineMaps_updateAvailable => '有可用更新';

  @override
  String get offlineMaps_otherFiles => '其他地图文件';

  @override
  String get offlineMaps_emptyTitle => '还没有离线地图';

  @override
  String get offlineMaps_emptyBody => '下载一个地区，即可在没有网络时使用地图。';

  @override
  String get offlineMaps_findMaps => '查找地图';

  @override
  String offlineMaps_deleteTitle(String name) {
    return '删除 $name？';
  }

  @override
  String offlineMaps_deleteBody(String size) {
    return '这将释放 $size。之后可以重新下载。';
  }

  @override
  String offlineMaps_deleteOtherBody(String size) {
    return '这将释放 $size。它不在地图目录中，因此无法再次下载。';
  }

  @override
  String offlineMaps_deleted(String name) {
    return '已删除 $name';
  }

  @override
  String offlineMaps_bytesProgress(String done, String total) {
    return '$done / $total';
  }

  @override
  String get offlineMaps_kindMap => '地图';

  @override
  String get offlineMaps_kindMapDetail => 'OpenStreetMap 街道、步道、地名';

  @override
  String get offlineMaps_kindContours => '等高线';

  @override
  String get offlineMaps_kindContoursDetail => '表示海拔高度的线，也用于视线';

  @override
  String get offlineMaps_kindUsgs => 'USGS 地形图';

  @override
  String get offlineMaps_kindUsgsDetail => '步道、溪流、保护区';

  @override
  String get offlineMaps_kindTerrain => '山体阴影';

  @override
  String get offlineMaps_kindTerrainDetail => '在地图下方以阴影显示丘陵和山脉';

  @override
  String get offlineMaps_kindCharts => 'NOAA 海图';

  @override
  String get offlineMaps_usOnly => '仅限美国';

  @override
  String offlineMaps_download(String size) {
    return '下载 $size';
  }

  @override
  String get offlineMaps_downloadTotal => '下载';

  @override
  String offlineMaps_largeDownload(String size) {
    return '下载文件较大（$size）。请使用 Wi‑Fi 并保持设备充电。';
  }

  @override
  String get offlineMaps_waiting => '等待中…';

  @override
  String get offlineMaps_checking => '正在检查下载…';

  @override
  String get offlineMaps_retrying => '正在重试…';

  @override
  String offlineMaps_failed(String error) {
    return '下载失败：$error';
  }

  @override
  String get offlineMaps_pause => '暂停';

  @override
  String get offlineMaps_resume => '继续';

  @override
  String get offlineMaps_deleteRegion => '删除地区';

  @override
  String get offlineMaps_notInCatalogue => '此地区不可用';

  @override
  String get offlineMaps_notificationRunning => '正在下载';

  @override
  String get offlineMaps_notificationPaused => '下载已暂停';

  @override
  String get offlineMaps_notificationFailed => '下载失败';

  @override
  String get map_notForNavigation => '不可用于导航';

  @override
  String get map_chartsNoticeIntro =>
      'MeshTrax 根据 NOAA 的海图数据绘制这些海图，帮助您查看电台周围的水域并做规划。它们不是官方海图。请勿据此驾驶船只。';

  @override
  String get map_chartsNoticeWhy => '原因：';

  @override
  String get map_chartsNoticeOutOfDate =>
      '内容会过时。NOAA 一直在修正其海图；已下载的海图在您于“离线地图”中更新之前保持不变。';

  @override
  String get map_chartsNoticeLeftOut => '内容有遗漏。许多海图符号、灯光扇区和注记没有绘制，部分标签要放大后才显示。';

  @override
  String get map_chartsNoticePositions =>
      '位置可能有误或已过时。GPS 可能偏差 10 m (30 ft) 或更多，而节点的位置只是它最后一次报告的位置。';

  @override
  String get map_chartsNoticeNotPlotter => 'MeshTrax 不是经过认证的海图仪。';

  @override
  String get map_chartsNoticeUse =>
      '导航请使用官方、最新的 NOAA 海图（纸质海图，或在认证海图仪中使用 NOAA ENC），并参考最新的航海通告。';

  @override
  String get map_downloadForDetail => '下载地区以查看详情';

  @override
  String get map_noCharts => '此处没有海图';

  @override
  String get map_myLocation => '我的位置';

  @override
  String get map_zoomIn => '放大';

  @override
  String get map_zoomOut => '缩小';

  @override
  String get gps_on => 'GPS 已开启';

  @override
  String get gps_off => 'GPS 已关闭';

  @override
  String get gps_noPosition => '尚无位置。在户外，首次定位可能需要几分钟。';

  @override
  String get gps_position => '位置';

  @override
  String get gps_altitude => '海拔';

  @override
  String get gps_turnOnTitle => '开启 GPS？';

  @override
  String get gps_turnOnBody => '电台的 GPS 已关闭。定位可能需要几分钟。';

  @override
  String get gps_turnOn => '开启';

  @override
  String get gps_notNow => '以后再说';

  @override
  String get map_zoomInForCharts => '放大以查看海图';

  @override
  String map_downloadRegion(String region, String size) {
    return '下载 $region · $size';
  }

  @override
  String get mapLayers_title => '地图图层';

  @override
  String get mapLayers_mapType => '地图类型';

  @override
  String get mapLayers_standard => '标准';

  @override
  String get mapLayers_usgs => 'USGS 地形图';

  @override
  String get mapLayers_charts => '海图';

  @override
  String get mapLayers_notDownloaded => '未下载';

  @override
  String get mapLayers_details => '地图详情';

  @override
  String get mapLayers_contours => '等高线';

  @override
  String get mapLayers_hillShading => '山体阴影';

  @override
  String get mapLayers_places => '地点';

  @override
  String get mapLayers_parks => '公园';

  @override
  String get mapLayers_dark => '深色地图';

  @override
  String get mapLayers_downloadedAreas => '已下载区域';

  @override
  String get mapLayers_nodes => '节点';

  @override
  String get mapLayers_pins => '标记';

  @override
  String get mapLayers_guessed => '推测位置';

  @override
  String get mapLayers_moreFilters => '更多筛选';

  @override
  String get mapLayers_moreFiltersDetail => '最后出现时间、公钥前缀、重叠';

  @override
  String get map_legend => '图例';

  @override
  String get scanner_map => '地图';

  @override
  String get structured_openMap => '打开地图';

  @override
  String get structured_addToCalendar => '添加到日历';

  @override
  String get structured_details => '详情';

  @override
  String get structured_sos => 'SOS';

  @override
  String get structured_event => '活动';

  @override
  String get structured_notice => '公告';

  @override
  String get structured_repeaterStatus => '转发节点状态';

  @override
  String get repeaterStatus_stateCritical => '危急';

  @override
  String get repeaterStatus_stateVeryLow => '极低';

  @override
  String get repeaterStatus_stateLow => '低';

  @override
  String get repeaterStatus_stateOk => '正常';

  @override
  String get repeaterStatus_waiting => '等待其广告';

  @override
  String get repeaterStatus_unreachable => '无法连接';

  @override
  String get repeaterStatus_noReading => '无读数';

  @override
  String repeaterStatus_tx(String value) {
    return 'TX $value';
  }

  @override
  String get repeaterStatus_repeatOn => '转发开';

  @override
  String get repeaterStatus_repeatOff => '转发关';

  @override
  String repeaterStatus_minutes(int count) {
    return '$count 分钟';
  }

  @override
  String repeaterStatus_hours(int count) {
    return '$count 小时';
  }

  @override
  String repeaterStatus_days(int count) {
    return '$count 天';
  }

  @override
  String repeaterStatus_ago(String time) {
    return '$time前';
  }

  @override
  String repeaterStatus_nextPoll(String time) {
    return '$time后下次查询';
  }

  @override
  String repeaterStatus_missed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 次查询未响应',
    );
    return '$_temp0';
  }

  @override
  String repeaterStatus_was(String state) {
    return '之前为$state';
  }

  @override
  String repeaterStatus_lastStage(String state) {
    return '最后阶段：$state';
  }

  @override
  String repeaterStatus_for(String name) {
    return '为 $name';
  }

  @override
  String repeaterStatus_readingIgnored(String value) {
    return '已忽略读数 $value';
  }

  @override
  String repeaterStatus_page(int page, int pages) {
    return '第 $page/$pages 页';
  }

  @override
  String get repeaterStatus_dryRun => '仅模拟';

  @override
  String get structured_allDay => '全天';

  @override
  String get structured_calendarFailed => '无法打开日历';

  @override
  String get structured_today => '今天';

  @override
  String get structured_tomorrow => '明天';

  @override
  String structured_inDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天后',
      one: '1 天后',
    );
    return '$_temp0';
  }

  @override
  String get structured_past => '已结束';

  @override
  String structured_dayOfDays(int day, int total) {
    return '第 $day 天，共 $total 天';
  }

  @override
  String structured_days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天',
      one: '1 天',
    );
    return '$_temp0';
  }

  @override
  String get dialog_eventEndDate => '结束日期';

  @override
  String get dialog_eventSameDay => '同一天';

  @override
  String get structured_map => '地图';

  @override
  String get structured_navigate => '导航';

  @override
  String get route_otherApp => '在其他应用中打开';

  @override
  String get navigate_otherApp => '其他应用';

  @override
  String get navigate_showDownload => '查看下载';

  @override
  String get navigate_pickStart => '选择起点';

  @override
  String navigate_routingMissing(String region) {
    return '此手机上没有 $region 的离线路线。';
  }

  @override
  String navigate_routingSize(String size) {
    return '下载大小为 $size。';
  }

  @override
  String get navigate_noRoutingHere => '该地区还没有离线路线。';

  @override
  String get navigate_noPosition => '没有 GPS 位置。请在地图上选择起点，或使用其他应用。';

  @override
  String get structured_channel => '频道';

  @override
  String get structured_contact => '联系人';

  @override
  String get structured_room => '房间';

  @override
  String get structured_repeater => '转发节点';

  @override
  String get structured_sensor => '传感器';

  @override
  String get structured_joinChannel => '加入频道';

  @override
  String get structured_addContact => '添加联系人';

  @override
  String get structured_addRoom => '添加房间';

  @override
  String get structured_addRepeater => '添加转发节点';

  @override
  String get structured_addSensor => '添加传感器';

  @override
  String get structured_open => '打开聊天';

  @override
  String get structured_added => '已添加';

  @override
  String get tray_add => '添加';

  @override
  String get tray_myLocation => '我的位置';

  @override
  String get tray_pointOnMap => '地图上的点';

  @override
  String get tray_sos => 'SOS';

  @override
  String get tray_event => '活动';

  @override
  String get tray_notice => '公告';

  @override
  String get tray_noRadioPosition => '您的电台还没有位置。请在地图上选择一个。';

  @override
  String get location_sendPositionOnly => '仅位置';

  @override
  String get location_sendWithMotion => '位置、方向、速度和海拔';

  @override
  String get location_time => '时间';

  @override
  String get location_timeNow => '现在';

  @override
  String get location_motionNotKnown => '尚不知道方向和速度';

  @override
  String get add_title => '新建频道或联系人';

  @override
  String get add_or => '或者';

  @override
  String get add_hashtagRow => '加入标签频道';

  @override
  String get add_hashtagRowHelp => '在 # 后输入名称';

  @override
  String get add_keyRow => '输入名称和密钥';

  @override
  String get add_keyRowHelp => '频道的密钥，或联系人的公钥';

  @override
  String get add_name => '名称';

  @override
  String get add_key => '密钥';

  @override
  String get add_keyInvalid => '频道密钥为 32 个字符，联系人密钥为 64 个字符。';

  @override
  String get add_typePerson => '个人';

  @override
  String get add_box => '粘贴或输入';

  @override
  String get add_boxHint => 'meshcore:// 链接、<key:type:name>、#标签或密钥';

  @override
  String get add_paste => '粘贴';

  @override
  String get add_clipboardEmpty => '没有可粘贴的内容。';

  @override
  String get add_unreadableTitle => '暂无可添加的内容';

  @override
  String get add_unreadable =>
      '联系人：meshcore:// 链接、<key:type:name>、联系人名片或 64 个字符的密钥。频道：meshcore:// 链接、#标签，或带名称的 32 个字符的密钥。';

  @override
  String get add_contactName => '名称（可选）';

  @override
  String get add_scanInstructions => '扫描联系人或频道二维码';

  @override
  String get add_scanUnreadable => '该二维码不是联系人或频道。';

  @override
  String get copy_link => '复制链接';

  @override
  String get copy_asText => '复制为文本';

  @override
  String get share_asText => '文本形式';

  @override
  String get dialog_insert => '插入';

  @override
  String get dialog_eventTitle => '标题';

  @override
  String get dialog_eventDate => '日期';

  @override
  String get dialog_eventStart => '开始';

  @override
  String get dialog_eventEnd => '结束';

  @override
  String get dialog_eventNoEnd => '无结束时间';

  @override
  String get dialog_eventPlace => '地点（可选）';

  @override
  String get dialog_pickOnMap => '在地图上选择';

  @override
  String get dialog_sosTitle => '发送 SOS';

  @override
  String get dialog_sosText => '发生了什么？';

  @override
  String get sos_alsoPublic => '同时发送到 Public';

  @override
  String get sos_alsoPublicHint => '范围内任何人都能读到它和您的位置。只发一次。';

  @override
  String get sos_askingRadio => '正在向电台询问位置…';

  @override
  String sos_positionFrom(String time, String age) {
    return '电台位置（$time，$age）';
  }

  @override
  String sos_positionNotNew(String time, String age) {
    return '没有新位置。最后已知 $time（$age）。';
  }

  @override
  String get sos_positionAgeUnknown => '最后已知位置，时间未知。';

  @override
  String get sos_positionTyped => '您自己输入的位置：每次重发都会发送它。';

  @override
  String get sos_repeats => '每 2 分钟附带位置重发，直到您取消；有人点“收到”后改为每 5 分钟。';

  @override
  String get sos_publicOnce => '在 Public 中只发一次。';

  @override
  String get sos_traxOnly => 'TRAX 模式：只有 TRAX 电台能收到。';

  @override
  String sos_replacesOther(String chat) {
    return '这会取消您在 $chat 中的 SOS。';
  }

  @override
  String get sos_active => '您的 SOS 正在发送';

  @override
  String sos_lastSent(String time) {
    return '上次发送 $time';
  }

  @override
  String get sos_waitingForRadio => '正在等待电台发送';

  @override
  String sos_gotItBy(int count, String names) {
    return '收到（$count）：$names';
  }

  @override
  String get sos_noGotIt => '还没有人回复“收到”';

  @override
  String get sos_cancel => '取消 SOS';

  @override
  String sos_cancelBody(String chat) {
    return '$chat 中的每个人都会收到“SOS cancelled”。';
  }

  @override
  String get sos_keep => '保留 SOS';

  @override
  String get sos_cancelPending => 'SOS 已取消。电台连接后发出。';

  @override
  String sos_stopped(String time) {
    return 'MeshTrax 关闭时 SOS 已停止。上次发送 $time。';
  }

  @override
  String get sos_sendAgain => '再次发送';

  @override
  String get sos_gotIt => '收到';

  @override
  String sos_updated(String time) {
    return '更新于 $time';
  }

  @override
  String sos_cancelledAt(String time) {
    return '已于 $time 取消';
  }

  @override
  String sos_sentAt(String time) {
    return '发送于 $time';
  }

  @override
  String sos_activeLastSent(String time) {
    return '您的 SOS 正在发送 · 上次发送 $time';
  }

  @override
  String get sos_activeWaiting => '您的 SOS 正在发送 · 正在等待电台';

  @override
  String get sos_stoppedSendAgain => '您的 SOS 已停止 · 再次发送';

  @override
  String get sos_cancelledWaiting => 'SOS 已取消 · 正在等待电台';

  @override
  String get sos_dndStepsSamsung =>
      '设置会打开“勿扰模式”。依次点按“应用程序通知”和“添加应用程序”，选择 MeshTrax，然后只开启“SOS 警报”。';

  @override
  String get sos_dndStepsOther =>
      '设置会打开“SOS 警报”：请开启“覆盖勿扰设置”。如果那里没有这个开关，请打开“勿扰模式”，找到允许打扰的应用，添加 MeshTrax 并开启“SOS 警报”。';

  @override
  String get notification_sosChannel => 'SOS 警报';

  @override
  String get notification_sosChannelDescription => '发给您或您所在聊天的 SOS';

  @override
  String notification_sosFrom(String name) {
    return '来自 $name 的 SOS';
  }

  @override
  String notification_sosCancelledBy(String name) {
    return '$name 已取消 SOS';
  }

  @override
  String get notification_mySosChannel => '您的 SOS';

  @override
  String get notification_mySosChannelDescription => '您自己的 SOS，在发送期间显示';

  @override
  String get appSettings_sosAlerts => 'SOS 警报';

  @override
  String get appSettings_sosAlways => '即使聊天已静音或消息通知已关闭，SOS 也总会提醒。';

  @override
  String get appSettings_sosThroughDnd => '在勿扰模式下也会响铃。';

  @override
  String get appSettings_sosLetThroughDnd => '勿扰模式会让它静音。点按以允许它响铃。';

  @override
  String get appSettings_sosBlocked => '手机已关闭 SOS 警报。点按以开启。';

  @override
  String get appSettings_sosApple => '在此设备上，专注模式和静音模式仍可能让它静音。';

  @override
  String get appSettings_sosOff => '通知已关闭，因此 SOS 警报也已关闭。';

  @override
  String get dialog_noticeTitle => '公告';

  @override
  String get dialog_noticeText => '想让大家知道什么？';

  @override
  String get dialog_labelTitle => '地图上的点';

  @override
  String get dialog_note => '备注（可选）';

  @override
  String get paste_convertLocation => '看起来是地图链接。要转换为位置吗？';

  @override
  String get paste_convertEvent => '看起来是日历分享。要转换为活动吗？';

  @override
  String get paste_convert => '转换';

  @override
  String get paste_resolveFailed => '无法解析链接';

  @override
  String get paste_shortLinkNoPosition => '此短链接不包含位置。请在地图应用中打开它并复制坐标。';

  @override
  String get pinned_dismiss => '关闭';

  @override
  String get tray_gif => 'GIF';

  @override
  String link_joinChannelBody(String name) {
    return '加入频道 $name？';
  }

  @override
  String link_addContactBody(String name) {
    return '将 $name 添加到联系人？';
  }

  @override
  String link_alreadyJoined(String name) {
    return '您已在 $name 中';
  }

  @override
  String link_channelJoined(String name) {
    return '已加入 $name';
  }

  @override
  String get map_pickPositionHint => '点按地图以选择位置';

  @override
  String get map_legendMesh => '网状网络';

  @override
  String get chartLegend_title => '海图符号';

  @override
  String get chartLegend_sectionBuoys => '浮标与立标';

  @override
  String get chartLegend_sectionLights => '灯标';

  @override
  String get chartLegend_sectionHazards => '危险物';

  @override
  String get chartLegend_sectionTides => '潮汐与潮流';

  @override
  String get chartLegend_sectionDepths => '水深与海底';

  @override
  String get chartLegend_sectionAreas => '区域、航道与线条';

  @override
  String get chartLegend_sectionLandmarks => '陆标';

  @override
  String get chartLegend_sectionAbbreviations => '缩写';

  @override
  String get chartLegend_chartNo1 => '所有海图符号：U.S. Chart No. 1';

  @override
  String get chartLegend_portBuoy => '绿色罐形浮标';

  @override
  String get chartLegend_portBuoyHint => '从海上进港时，使其保持在您的左侧';

  @override
  String get chartLegend_starboardBuoy => '红色锥形浮标';

  @override
  String get chartLegend_starboardBuoyHint => '进港时使其保持在右侧：返航时红色在右';

  @override
  String get chartLegend_junctionBuoy => '横带浮标';

  @override
  String get chartLegend_junctionBuoyHint => '航道分叉处：按其最上方色带的颜色对待';

  @override
  String get chartLegend_safeWaterBuoy => '红白竖条纹';

  @override
  String get chartLegend_safeWaterBuoyHint => '四周均为安全水域，常位于航道入口';

  @override
  String get chartLegend_isolatedDangerBuoy => '黑红横带';

  @override
  String get chartLegend_isolatedDangerBuoyHint => '周围是安全水域的小型危险物：远离';

  @override
  String get chartLegend_specialBuoy => '黄色浮标';

  @override
  String get chartLegend_specialBuoyHint => '专用标志，不作航行引导：锚地、电缆、科研等';

  @override
  String get chartLegend_cardinalBuoy => '黑黄相间';

  @override
  String get chartLegend_cardinalBuoyHint => '方位标：从其所指方位一侧通过（在美国少见）';

  @override
  String get chartLegend_mooringBuoy => '系泊浮标';

  @override
  String get chartLegend_portBeacon => '绿色方形立标';

  @override
  String get chartLegend_portBeaconHint => '与绿色浮标相同：进港时保持在左侧';

  @override
  String get chartLegend_starboardBeacon => '红色三角形立标';

  @override
  String get chartLegend_starboardBeaconHint => '与红色浮标相同：进港时保持在右侧';

  @override
  String get chartLegend_otherBeacon => '菱形立标';

  @override
  String get chartLegend_otherBeaconHint => '表示信息或警告，不标示航道的某一侧';

  @override
  String get chartLegend_beaconTower => '灯桩或立标结构';

  @override
  String get chartLegend_topmark => '顶标';

  @override
  String get chartLegend_topmarkHint => '标志顶部的形状补充其含义';

  @override
  String get chartLegend_light => '灯标';

  @override
  String get chartLegend_lightHint => '品红色光芒表示灯标；其标签说明闪光方式';

  @override
  String get chartLegend_lightExample => '绿色闪光，每 4 秒一次';

  @override
  String get chartLegend_lightExampleHint => '灯标的标签：灯质、颜色、周期';

  @override
  String get chartLegend_lightFixed => '定光';

  @override
  String get chartLegend_lightFixedHint => '持续不灭的灯光';

  @override
  String get chartLegend_lightFlashing => '闪光';

  @override
  String get chartLegend_lightFlashingHint => '短暂闪光，间隔较长的暗期';

  @override
  String get chartLegend_lightGroup => '联闪光';

  @override
  String get chartLegend_lightGroupHint => '成组闪光（此处为 2 次），然后熄灭';

  @override
  String get chartLegend_lightComposite => '混合联闪光';

  @override
  String get chartLegend_lightCompositeHint => '闪 2 次再闪 1 次：标示航道分叉';

  @override
  String get chartLegend_lightQuick => '快闪光';

  @override
  String get chartLegend_lightQuickHint => '约每秒闪一次';

  @override
  String get chartLegend_lightIsophase => '等明暗光';

  @override
  String get chartLegend_lightIsophaseHint => '明暗时间相等';

  @override
  String get chartLegend_lightOcculting => '明暗光';

  @override
  String get chartLegend_lightOccultingHint => '亮的时间比暗的时间长';

  @override
  String get chartLegend_lightMorse => '莫尔斯码 A';

  @override
  String get chartLegend_lightMorseHint => '短、长：安全水域';

  @override
  String get chartLegend_lightAlternating => '互光';

  @override
  String get chartLegend_lightAlternatingHint => '颜色交替变化';

  @override
  String get chartLegend_lightColours => '白、红、绿、黄';

  @override
  String get chartLegend_lightPeriod => '周期';

  @override
  String get chartLegend_lightPeriodHint => '完成一个周期所需的秒数';

  @override
  String get chartLegend_rock => '暗礁';

  @override
  String get chartLegend_rockHint => '始终在水下，但可能很浅';

  @override
  String get chartLegend_rockAwash => '适淹礁';

  @override
  String get chartLegend_rockAwashHint => '低潮时接近水面';

  @override
  String get chartLegend_rockCovers => '干出礁';

  @override
  String get chartLegend_rockCoversHint => '低潮时露出，高潮时淹没';

  @override
  String get chartLegend_wreckDangerous => '危险沉船';

  @override
  String get chartLegend_wreckDangerousHint => '浅到船只可能撞上';

  @override
  String get chartLegend_wreck => '沉船';

  @override
  String get chartLegend_wreckHint => '水面船只可安全通过；勿抛锚';

  @override
  String get chartLegend_wreckShowing => '部分露出的沉船';

  @override
  String get chartLegend_wreckShowingHint => '部分露出水面';

  @override
  String get chartLegend_obstruction => '障碍物';

  @override
  String get chartLegend_obstructionHint => '海底的物体；如已知则标注其水深';

  @override
  String get chartLegend_foulGround => '险恶地';

  @override
  String get chartLegend_foulGroundHint => '可安全驶过，但勿抛锚或拖网';

  @override
  String get chartLegend_hazardArea => '危险区边界';

  @override
  String get chartLegend_hazardAreaHint => '内有礁石、沉船或障碍物';

  @override
  String get chartLegend_pile => '桩';

  @override
  String get chartLegend_floodStream => '涨潮流';

  @override
  String get chartLegend_floodStreamHint => '涨潮时的潮流';

  @override
  String get chartLegend_ebbStream => '落潮流';

  @override
  String get chartLegend_ebbStreamHint => '落潮时的潮流';

  @override
  String get chartLegend_current => '海流';

  @override
  String get chartLegend_currentHint => '无论潮汐如何都朝同一方向流动';

  @override
  String get chartLegend_rips => '急流或漩涡';

  @override
  String get chartLegend_ripsHint => '汹涌、打旋的水面';

  @override
  String get chartLegend_breakers => '碎浪';

  @override
  String get chartLegend_breakersHint => '在浅滩上破碎的波浪';

  @override
  String get chartLegend_sounding => '水深';

  @override
  String get chartLegend_soundingHint => '平均低潮时的水深';

  @override
  String get chartLegend_depthContour => '等深线';

  @override
  String get chartLegend_depthContourHint => '标签标出水深';

  @override
  String get chartLegend_drying => '低潮时干出';

  @override
  String get chartLegend_dredged => '疏浚航道';

  @override
  String get chartLegend_dredgedHint => '维持在所标水深';

  @override
  String get chartLegend_swept => '扫测区';

  @override
  String get chartLegend_sweptHint => '已确认至所标水深无障碍';

  @override
  String get chartLegend_unsurveyed => '未测量';

  @override
  String get chartLegend_unsurveyedHint => '未测水深';

  @override
  String get chartLegend_weed => '海藻';

  @override
  String get chartLegend_restricted => '限制区';

  @override
  String get chartLegend_restrictedHint => '限制进入；短线指向区域内侧';

  @override
  String get chartLegend_regulatedLimit => '管制区边界';

  @override
  String get chartLegend_regulatedLimitHint => '锚地、电缆区、射击区等：见其标签';

  @override
  String get chartLegend_greyLimit => '倾倒区、渔场或养殖场';

  @override
  String get chartLegend_anchorage => '锚地';

  @override
  String get chartLegend_anchorBerth => '锚位';

  @override
  String get chartLegend_noAnchoring => '禁止抛锚';

  @override
  String get chartLegend_caution => '警示区';

  @override
  String get chartLegend_cautionHint => '在此需格外小心';

  @override
  String get chartLegend_trafficLane => '通航分道';

  @override
  String get chartLegend_trafficLaneHint => '大船单向通行：以直角穿越';

  @override
  String get chartLegend_separationZone => '分隔带';

  @override
  String get chartLegend_separationZoneHint => '位于通航分道之间：勿进入';

  @override
  String get chartLegend_precautionary => '警戒区';

  @override
  String get chartLegend_precautionaryHint => '船舶汇聚：注意安全';

  @override
  String get chartLegend_fairway => '航道';

  @override
  String get chartLegend_fairwayHint => '主要航道';

  @override
  String get chartLegend_track => '推荐航线';

  @override
  String get chartLegend_ferry => '渡轮航线';

  @override
  String get chartLegend_leadingLine => '叠标线';

  @override
  String get chartLegend_leadingLineHint => '将两个标志对成一条直线，即可保持在航道内';

  @override
  String get chartLegend_cable => '海底电缆';

  @override
  String get chartLegend_cableHint => '勿抛锚';

  @override
  String get chartLegend_pipeline => '海底管道';

  @override
  String get chartLegend_pipelineHint => '勿抛锚';

  @override
  String get chartLegend_overhead => '架空电缆';

  @override
  String get chartLegend_overheadHint => '其净空高度标为 VC';

  @override
  String get chartLegend_tower => '塔';

  @override
  String get chartLegend_windTurbine => '风力发电机';

  @override
  String get chartLegend_chimney => '烟囱';

  @override
  String get chartLegend_mast => '桅杆或天线';

  @override
  String get chartLegend_church => '教堂或尖塔';

  @override
  String get chartLegend_flagstaff => '旗杆';

  @override
  String get chartLegend_dome => '圆顶';

  @override
  String get chartLegend_landmark => '其他陆标';

  @override
  String get chartLegend_abbrAnch => '锚地';

  @override
  String get chartLegend_abbrWk => '沉船';

  @override
  String get chartLegend_abbrBr => '碎浪';

  @override
  String get chartLegend_abbrWd => '海藻';

  @override
  String get chartLegend_abbrVar => '磁差';

  @override
  String get chartLegend_abbrVc => '桥梁或电缆下方的净空高度';

  @override
  String get chartLegend_abbrTr => '塔';

  @override
  String get chartLegend_abbrCh => '教堂';

  @override
  String get chartLegend_abbrChy => '烟囱';

  @override
  String get chartLegend_abbrFs => '旗杆';

  @override
  String get chartLegend_abbrTk => '储罐';

  @override
  String get chartLegend_abbrRBn => '无线电信标';

  @override
  String get chartLegend_abbrCg => '海岸警卫队站';

  @override
  String get chartLegend_abbrRacon => '雷达应答器：在雷达上显示';

  @override
  String get chartLegend_abbrFog => '雾号：号角、钟、锣、哨或警笛';

  @override
  String get chartLegend_abbrVAis => '虚拟航标：仅在 AIS 上显示';

  @override
  String chartLegend_depthRange(String from, String to) {
    return '$from 至 $to';
  }

  @override
  String chartLegend_depthOver(String depth) {
    return '深于 $depth';
  }

  @override
  String get parkLegend_title => '公园与步道符号';

  @override
  String get parkLegend_campsite => '露营地';

  @override
  String get parkLegend_picnicSite => '野餐区';

  @override
  String get parkLegend_shelter => '避难所';

  @override
  String get parkLegend_toilets => '厕所';

  @override
  String get parkLegend_drinkingWater => '饮用水';

  @override
  String get parkLegend_parking => '停车场';

  @override
  String get parkLegend_viewpoint => '观景点';

  @override
  String get parkLegend_attraction => '景点';

  @override
  String get parkLegend_gate => '大门';

  @override
  String get parkLegend_telephone => '电话';

  @override
  String get parkLegend_information => '信息牌';

  @override
  String get parkLegend_guidepost => '路标';

  @override
  String get roadLegend_title => '道路、步道与其他线条';

  @override
  String get roadLegend_freeway => '高速公路';

  @override
  String get roadLegend_majorRoad => '干线公路或主干道';

  @override
  String get roadLegend_road => '道路';

  @override
  String get roadLegend_track => '土路或机耕道';

  @override
  String get roadLegend_trail => '步道';

  @override
  String get roadLegend_walkway => '人行道或自行车道';

  @override
  String get roadLegend_interstate => '州际公路';

  @override
  String get roadLegend_usRoute => '美国国道';

  @override
  String get roadLegend_stateRoute => '州道';

  @override
  String get roadLegend_autobahn => 'Autobahn (Germany)';

  @override
  String get roadLegend_bundesstrasse => 'Bundesstraße (Germany)';

  @override
  String get roadLegend_railway => '铁路';

  @override
  String get roadLegend_stream => '河流或溪流';

  @override
  String get roadLegend_contour => '等高线';

  @override
  String get roadLegend_park => '公园边界';

  @override
  String get roadLegend_wilderness => '荒野保护区或国家森林';

  @override
  String get roadLegend_boundary => '州界或县界';

  @override
  String get dialog_noticeExpires => '到期日期';

  @override
  String get dialog_noticeNoExpiry => '永不过期';

  @override
  String get dialog_noticeExpiryRequired => '请选择日期（房间内必填）';

  @override
  String get dialog_noticeExpiryTime => '时间';

  @override
  String get dialog_noticeEndOfDay => '当天结束时';

  @override
  String structured_until(String when) {
    return '有效至 $when';
  }

  @override
  String get structured_expired => '已过期';

  @override
  String get structured_announcement => '房间公告';

  @override
  String structured_locationOf(String name) {
    return '$name 的位置';
  }

  @override
  String get reaction_searchHint => '搜索表情';

  @override
  String get reaction_noResults => '未找到表情';

  @override
  String get share_qrAndLink => '分享二维码和链接';

  @override
  String get share_roomTitle => '分享房间';

  @override
  String get share_contactTitle => '分享联系人';

  @override
  String get share_roomInstructions => '扫描二维码以添加此房间。登录时需要房间密码。';

  @override
  String get share_contactInstructions => '扫描二维码以添加此联系人。';

  @override
  String get clearChat_body => '在本机上删除此聊天中的消息。新消息仍会照常显示在这里。';

  @override
  String get clearChat_olderThanDay => '超过 1 天的消息';

  @override
  String get clearChat_olderThanWeek => '超过 1 周的消息';

  @override
  String get clearChat_olderThanMonth => '超过 1 个月的消息';

  @override
  String get clearChat_everything => '全部消息';

  @override
  String get chats_markAllRead => '全部标为已读';

  @override
  String chats_markAllReadBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '将 $count 个聊天标为已读？',
      one: '将 1 个聊天标为已读？',
    );
    return '$_temp0';
  }

  @override
  String get chats_markRead => '标为已读';

  @override
  String get chats_nothingUnread => '没有未读消息';

  @override
  String chats_markShownReadBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '将当前显示的 $count 个聊天标为已读？',
      one: '将当前显示的 1 个聊天标为已读？',
    );
    return '$_temp0';
  }

  @override
  String get chats_filterAll => '全部';

  @override
  String get chats_filterUnread => '未读';

  @override
  String get chats_filterChannels => '频道';

  @override
  String get chats_filterPeople => '个人';

  @override
  String get chats_filterRooms => '房间';

  @override
  String chats_filterEmpty(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'channels': '没有频道',
      'people': '没有个人聊天',
      'rooms': '没有房间',
      'other': '没有聊天',
    });
    return '$_temp0';
  }

  @override
  String chats_filterEmptyUnread(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'channels': '没有未读频道',
      'people': '没有未读的个人聊天',
      'rooms': '没有未读房间',
      'other': '没有未读聊天',
    });
    return '$_temp0';
  }

  @override
  String get chats_filterShowAll => '显示全部';

  @override
  String get chats_draft => '草稿';

  @override
  String get chats_traxLabel => 'TRAX';

  @override
  String get chats_muted => '已静音';

  @override
  String get chats_pin => '置顶';

  @override
  String get chats_unpin => '取消置顶';

  @override
  String get chats_pinned => '已置顶';

  @override
  String chats_pinLimit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '最多可置顶 $count 个聊天',
      one: '只能置顶 1 个聊天',
    );
    return '$_temp0';
  }

  @override
  String get chatIcon_change => '更改图标';

  @override
  String get chatIcon_onlyHere => '仅在这部手机上';

  @override
  String get chatIcon_emoji => '表情';

  @override
  String get chatIcon_icons => '图标';

  @override
  String get chatIcon_photo => '照片';

  @override
  String get chatIcon_moreEmoji => '更多表情';

  @override
  String get chatIcon_pickEmoji => '选择表情';

  @override
  String get chatIcon_choosePhoto => '选择照片';

  @override
  String get chatIcon_takePhoto => '拍照';

  @override
  String get chatIcon_remove => '移除图标';

  @override
  String get chatIcon_cropTitle => '移动和缩放';

  @override
  String get chatIcon_usePhoto => '使用照片';

  @override
  String get chatIconName_trax => 'MeshTrax';

  @override
  String get chatIconName_tower => '信号塔';

  @override
  String get chatIconName_radio => '电台';

  @override
  String get chatIconName_test => '测试';

  @override
  String get chatIconName_signal => '信号';

  @override
  String get chatIconName_bot => '机器人';

  @override
  String get chatIconName_sos => 'SOS';

  @override
  String get chatIconName_alert => '警报';

  @override
  String get chatIconName_medical => '医疗';

  @override
  String get chatIconName_fire => '火灾';

  @override
  String get chatIconName_quake => '地震';

  @override
  String get chatIconName_power => '电力';

  @override
  String get chatIconName_weather => '天气';

  @override
  String get chatIconName_sun => '太阳';

  @override
  String get chatIconName_snow => '雪';

  @override
  String get chatIconName_mountain => '山';

  @override
  String get chatIconName_forest => '森林';

  @override
  String get chatIconName_water => '水';

  @override
  String get chatIconName_map => '地图';

  @override
  String get chatIconName_flag => '旗帜';

  @override
  String get chatIconName_camp => '露营';

  @override
  String get chatIconName_waves => '波浪';

  @override
  String get chatIconName_sailing => '帆船';

  @override
  String get chatIconName_anchor => '锚';

  @override
  String get chatIconName_hike => '徒步';

  @override
  String get chatIconName_vehicle => '车辆';

  @override
  String get chatIconName_motorcycle => '摩托车';

  @override
  String get chatIconName_bicycle => '自行车';

  @override
  String get chatIconName_boat => '船';

  @override
  String get chatIconName_aircraft => '飞机';

  @override
  String get chatIconName_city => '城市';

  @override
  String get chatIconName_home => '家';

  @override
  String get chatIconName_group => '群组';

  @override
  String get chatIconName_family => '家庭';

  @override
  String get chatIconName_heart => '爱心';

  @override
  String get chatIconName_star => '星星';

  @override
  String get chatIconName_chat => '聊天';

  @override
  String get chatIconName_news => '新闻';

  @override
  String get chatIconName_event => '活动';

  @override
  String get chatIconName_fun => '娱乐';

  @override
  String get chatIconName_book => '书';

  @override
  String get chatIconName_code => '代码';

  @override
  String get contact_teleBlockedTitle => '已被您的电台阻止';

  @override
  String contact_teleBlockedBody(String name) {
    return '您电台的隐私设置不与任何人共享此信息，因此 $name 收不到。要更改设置，让您允许的联系人收到吗？';
  }

  @override
  String get contact_teleNotNow => '暂不';

  @override
  String contact_teleRadioDenies(String mode) {
    return '您的电台不与任何人共享此信息（$mode）';
  }

  @override
  String contact_teleRadioAllowsAll(String mode) {
    return '您的电台与所有人共享此信息（$mode）';
  }

  @override
  String get contact_sharesPosition => '可以获取您的位置';

  @override
  String get pathfinder_meshTitle => '换了一个网络？';

  @override
  String pathfinder_meshSwitchBody(String other, String graph) {
    return '连接后听到的转发节点大多在 Pathfinder 地图“$other”里，而不是“$graph”。要切换过去吗？';
  }

  @override
  String get pathfinder_meshSwitch => '切换';

  @override
  String get pathfinder_meshKeep => '保留当前地图';

  @override
  String get pathfinder_graphNameTitle => '新地图的名称';

  @override
  String get pathfinder_graphNameHint => '例如：华盛顿';

  @override
  String get pathfinder_graphCreate => '创建';

  @override
  String get route_pathPaved => '铺装路';

  @override
  String get route_pathDirt => '土路';

  @override
  String get route_pathHiking => '徒步';

  @override
  String route_minutes(int minutes) {
    return '$minutes 分钟';
  }

  @override
  String route_hoursMinutes(int hours, int minutes) {
    return '$hours 小时 $minutes 分钟';
  }

  @override
  String route_to(String destination) {
    return '前往 $destination';
  }

  @override
  String get route_clear => '清除路线';

  @override
  String get route_finding => '正在规划路线…';

  @override
  String get route_none => '未找到路线';

  @override
  String route_endsShortPaved(String distance, String destination) {
    return '路线在离 $destination 还有 $distance 处结束，那里是铺装路面的尽头。';
  }

  @override
  String route_endsShortDirt(String distance, String destination) {
    return '路线在离 $destination 还有 $distance 处结束，那里是道路的尽头。';
  }

  @override
  String route_endsShortHiking(String distance, String destination) {
    return '路线在离 $destination 还有 $distance 处结束，那里是步道的尽头。';
  }

  @override
  String get route_directions => '路线指引';

  @override
  String get route_here => '去这里';

  @override
  String route_destinationNow(String destination) {
    return '当前目的地：$destination';
  }

  @override
  String route_startNow(String start) {
    return '当前起点：$start';
  }

  @override
  String get route_startNowYou => '当前起点：您的位置';

  @override
  String route_from(String start) {
    return '从 $start 出发';
  }

  @override
  String get route_fromYou => '从您的位置出发';

  @override
  String get route_useMyPosition => '使用我的位置';

  @override
  String get route_noHeights => '此区域没有海拔数据。';

  @override
  String get route_noHeightsHiking => '此区域没有海拔数据，因此用时未计入爬升。';

  @override
  String get route_options => '路线选项';

  @override
  String get route_optionsReset => '重置';

  @override
  String get route_prefer => '偏好';

  @override
  String get route_dirtFastest => '最快';

  @override
  String get route_dirtBalanced => '均衡';

  @override
  String get route_dirtDirect => '最短';

  @override
  String get route_dirtFastestHelp => '仅在更快时才走土路。';

  @override
  String get route_dirtBalancedHelp => '能明显缩短路程时就走土路。';

  @override
  String get route_dirtDirectHelp => '走最短的路线，土路再慢也照走。';

  @override
  String get route_avoid => '避开';

  @override
  String get route_avoidHighways => '高速公路';

  @override
  String get route_avoidTolls => '收费路段';

  @override
  String get route_avoidFerries => '轮渡';

  @override
  String get route_hardestTrail => '步道难度上限';

  @override
  String get route_trailT1 => 'T1 普通徒步';

  @override
  String get route_trailT2 => 'T2 山地徒步';

  @override
  String get route_trailT3 => 'T3 较难山地徒步';

  @override
  String get route_trailT4 => 'T4 高山徒步';

  @override
  String get route_trailT5 => 'T5 较难高山徒步';

  @override
  String get route_trailT6 => 'T6 高难度高山徒步';

  @override
  String get route_climbs => '爬升';

  @override
  String get route_climbsAvoid => '尽量少';

  @override
  String get route_climbsSome => '适量';

  @override
  String get route_climbsAny => '不介意';

  @override
  String get route_pace => '步速';

  @override
  String get route_paceSlow => '较慢';

  @override
  String get route_paceNormal => '正常';

  @override
  String get route_paceFast => '较快';

  @override
  String get place_nrhp => '美国国家史迹名录';

  @override
  String get place_textCredit => '文字：Wikipedia，CC BY-SA 4.0';

  @override
  String get place_readOnWikipedia => '在 Wikipedia 上阅读';

  @override
  String place_photoCredit(String author, String licence) {
    return '照片：$author，$licence';
  }

  @override
  String get search_hint => '搜索地点、地址或坐标';

  @override
  String get search_noPlaces => '下载“兴趣点”即可搜索地点。坐标无需下载。';

  @override
  String get search_noResults => '无匹配结果';

  @override
  String search_near(String name) {
    return '$name附近';
  }

  @override
  String get coordFormat_decimalDegrees => '十进制度';

  @override
  String get coordFormat_degreesMinutes => '度分';

  @override
  String get coordFormat_dms => '度分秒';

  @override
  String get coordFormat_utm => 'UTM';

  @override
  String get coordFormat_mgrs => 'MGRS / USNG';

  @override
  String get coordFormat_maidenhead => 'Maidenhead 网格';

  @override
  String get coordFormat_geohash => 'Geohash';

  @override
  String get poiKind_peak => '山峰';

  @override
  String get poiKind_volcano => '火山';

  @override
  String get poiKind_saddle => '鞍部';

  @override
  String get poiKind_pass => '山口';

  @override
  String get poiKind_spring => '泉水';

  @override
  String get poiKind_hotSpring => '温泉';

  @override
  String get poiKind_waterfall => '瀑布';

  @override
  String get poiKind_cave => '洞穴';

  @override
  String get poiKind_arch => '天然拱门';

  @override
  String get poiKind_glacier => '冰川';

  @override
  String get poiKind_rock => '岩石';

  @override
  String get poiKind_cliff => '悬崖';

  @override
  String get poiKind_beach => '海滩';

  @override
  String get poiKind_trailhead => '步道起点';

  @override
  String get poiKind_campground => '露营地';

  @override
  String get poiKind_picnicSite => '野餐区';

  @override
  String get poiKind_hut => '山屋';

  @override
  String get poiKind_shelter => '避难所';

  @override
  String get poiKind_drinkingWater => '饮用水';

  @override
  String get poiCaveat_spring => '可能已干涸或不安全';

  @override
  String get poiCaveat_drinkingWater => '可能已关闭';

  @override
  String get poiKind_toilets => '厕所';

  @override
  String get poiKind_viewpoint => '观景点';

  @override
  String get poiKind_attraction => '景点';

  @override
  String get poiKind_observatory => '天文台';

  @override
  String get poiKind_zoo => '动物园';

  @override
  String get poiKind_themePark => '主题公园';

  @override
  String get poiKind_placeOfWorship => 'Place of worship';

  @override
  String get poiKind_mine => '矿山';

  @override
  String get poiKind_mineShaft => '矿井';

  @override
  String get poiKind_adit => '矿洞';

  @override
  String get poiKind_ghostTown => '鬼镇';

  @override
  String get poiKind_ruins => '遗址';

  @override
  String get poiKind_monument => '纪念碑';

  @override
  String get poiKind_memorial => '纪念物';

  @override
  String get poiKind_fort => '堡垒';

  @override
  String get poiKind_historic => '历史遗迹';

  @override
  String get poiKind_rangerStation => '护林站';

  @override
  String get poiKind_visitorCenter => '游客中心';

  @override
  String get poiKind_hospital => '医院';

  @override
  String get poiKind_police => '警察局';

  @override
  String get poiKind_fireStation => '消防站';

  @override
  String get poiKind_emergencyPhone => '紧急电话';

  @override
  String get poiKind_fuel => '加油站';

  @override
  String get poiKind_restArea => '休息区';

  @override
  String get poiKind_travelCenter => '服务区';

  @override
  String get poiKind_museum => '博物馆';

  @override
  String get poiKind_city => '城市';

  @override
  String get poiKind_town => '城镇';

  @override
  String get poiKind_locality => '区域';

  @override
  String get poiKind_lake => '湖泊';

  @override
  String get poiKind_river => '河流';

  @override
  String get poiKind_valley => '山谷';

  @override
  String get poiKind_range => '山脉';

  @override
  String get poiKind_trail => '步道';

  @override
  String get poiKind_dirtRoad => '土路';

  @override
  String get poiKind_road => '道路';

  @override
  String get poiKind_address => '地址';

  @override
  String get poiKind_place => '地点';

  @override
  String get offlineMaps_kindRouting => '步道路线规划';

  @override
  String get offlineMaps_kindRoutingDetail => '在步道、土路和铺装路上规划路线';

  @override
  String get offlineMaps_kindPoi => '兴趣点';

  @override
  String get offlineMaps_kindPoiDetail => '可搜索的地点，附 Wikipedia 介绍';

  @override
  String get offlineMaps_kindAddresses => '地址';

  @override
  String get offlineMaps_kindAddressesDetail => '可搜索的门牌地址';

  @override
  String get offlineMaps_useDrive => '使用存储设备';

  @override
  String offlineMaps_onDrive(String name, String date) {
    return '来自存储设备 $name 的地图，$date';
  }

  @override
  String get offlineMaps_backToInternet => '返回互联网';

  @override
  String get offlineMaps_keepOpen => '正在从存储设备安装。请保持 MeshTrax 打开。';

  @override
  String get offlineMaps_driveRemoved => '存储设备已移除。已重新显示互联网地图。';

  @override
  String get offlineMaps_readingDrive => '正在读取存储设备…';

  @override
  String get offlineMaps_noMapsOnDrive =>
      '这里没有 MeshTrax 地图。请选择存储设备上的 MeshTrax-maps 文件夹。';

  @override
  String offlineMaps_driveError(String error) {
    return '无法读取存储设备：$error';
  }

  @override
  String get offlineMaps_stopDriveTitle => '停止从存储设备安装？';

  @override
  String get offlineMaps_stopDriveBody => '已安装的内容会保留在此设备上。';

  @override
  String get offlineMaps_stopDrive => '停止';

  @override
  String get offlineMaps_keepInstalling => '继续安装';

  @override
  String offlineMaps_install(String size) {
    return '安装 $size';
  }

  @override
  String get offlineMaps_installTotal => '安装';

  @override
  String get offlineMaps_routingDriveOlder => '此设备上的路线数据比存储设备上的更新。';

  @override
  String get offlineMaps_routingDriveIncomplete => '存储设备上的路线数据未覆盖此设备上的所有区域。';

  @override
  String get offlineMaps_kindWaterRouting => '水上路线规划';

  @override
  String get offlineMaps_kindWaterRoutingDetail => '在水上规划路线';

  @override
  String get offlineMaps_waterRoutingWithChart => '在水上规划路线。其海图也会一并下载。';

  @override
  String get offlineMaps_waterRoutingUpdatesChart => '在水上规划路线。其海图也会一并更新。';

  @override
  String get offlineMaps_waterRoutingRebuilding => '正在根据新海图重建';

  @override
  String get map_search => '搜索';

  @override
  String get map_fullScreen => '全屏';

  @override
  String get map_leaveFullScreen => '退出全屏';

  @override
  String get map_fullScreenHintBack => '要退出全屏，请按返回键或点按同一按钮。';

  @override
  String get map_fullScreenHintTap => '要退出全屏，请点按同一按钮。';

  @override
  String get map_fullScreenHintKey => '要退出全屏，请按 Esc 键或点击同一按钮。';

  @override
  String get route_fromHere => '从这里出发';

  @override
  String get route_startSet => '已设好路线起点。现在请选择目的地。';

  @override
  String get route_noStart => '没有起点。请长按地图并选择“从这里出发”。';

  @override
  String get route_noData => '请在“离线地图”中下载此地区的“步道路线规划”。';

  @override
  String get route_pin => '已放置的标记';

  @override
  String get water_yourBoat => '您的船';

  @override
  String get water_yourBoatIntro => '所有水上路线都会遵循这些设置。之后可在“路线选项”中更改。';

  @override
  String water_boatDraft(String draft, String keel) {
    return '吃水 $draft + $keel';
  }

  @override
  String water_boatOffLand(String distance) {
    return '离岸 $distance';
  }

  @override
  String water_boatMast(String height) {
    return '桅杆 $height';
  }

  @override
  String get water_classRestricted => '限制区';

  @override
  String get water_classCaution => '警示区';

  @override
  String get water_classMilitary => '军事区';

  @override
  String get water_classAnchorage => '锚地';

  @override
  String get water_classDumping => '倾倒区';

  @override
  String get water_classTrafficLane => '通航分道';

  @override
  String get water_classSeparation => '分隔带';

  @override
  String get water_classPrecautionary => '警戒区';

  @override
  String get water_classInshoreTraffic => '沿岸通航带';

  @override
  String get water_classMarineFarm => '海水养殖场';

  @override
  String get water_classBridge => '桥梁';

  @override
  String get water_classCable => '架空电缆';

  @override
  String get water_classPipe => '架空管道';

  @override
  String get water_classConveyor => '输送带';

  @override
  String get water_classGate => '闸门';

  @override
  String get water_movedLand => '该点位于陆地上或海图范围之外';

  @override
  String get water_movedShallow => '那里水太浅';

  @override
  String get water_movedHazard => '靠近对这艘船来说过浅的危险物';

  @override
  String get water_movedNoEntry => '那里禁止进入';

  @override
  String get water_movedMast => '那里有比桅杆低的物体';

  @override
  String water_startMoved(String distance, String why) {
    return '起点距所选地点 $distance：$why。';
  }

  @override
  String water_endMoved(String distance, String why) {
    return '终点距所选地点 $distance：$why。';
  }

  @override
  String water_endsShortDepth(
    String distance,
    String destination,
    String band,
    String draft,
  ) {
    return '在离 $destination 还有 $distance 处结束：海图水深 $band。吃水 $draft 以内的船可以通过。';
  }

  @override
  String water_endsShortTooShallow(
    String distance,
    String destination,
    String band,
  ) {
    return '在离 $destination 还有 $distance 处结束：海图水深 $band，太浅无法通过。';
  }

  @override
  String water_endsShortMast(
    String distance,
    String destination,
    String objects,
  ) {
    return '在离 $destination 还有 $distance 处结束：$objects 对桅杆来说太低。';
  }

  @override
  String water_endsShortNoWater(String distance, String destination) {
    return '在离 $destination 还有 $distance 处结束：海图上没有相连的水域。';
  }

  @override
  String water_endsShortTooLong(String distance, String destination) {
    return '在离 $destination 还有 $distance 处结束：距离太长，无法一次规划。请分段规划。';
  }

  @override
  String water_leastDepth(String depth) {
    return '最小水深：海图 $depth';
  }

  @override
  String water_lowestClearance(String height) {
    return '最低净空 $height';
  }

  @override
  String water_lowestClearanceUnder(String height, String name) {
    return '最低净空 $height，$name';
  }

  @override
  String water_shallower(String depth) {
    return '浅于 $depth';
  }

  @override
  String get water_poorSurvey => '测量不充分';

  @override
  String get water_needsOpening => '需开桥';

  @override
  String get water_magneticModelOld => '方位基于有效期至 2030 年的地磁模型';

  @override
  String water_couldntKeep(String distance) {
    return '离岸不足 $distance';
  }

  @override
  String get water_onTheWay => '沿途';

  @override
  String water_stretch(String length, String from) {
    return '$length，从 $from 处起';
  }

  @override
  String get water_speed => '速度';

  @override
  String get water_draft => '吃水';

  @override
  String get water_underKeel => '龙骨下余量';

  @override
  String get water_preferDepth => '首选水深';

  @override
  String get water_none => '无';

  @override
  String get water_mastHeight => '桅杆高度';

  @override
  String get water_offLand => '离岸距离';

  @override
  String get water_avoidLanes => '通航分道';

  @override
  String get water_avoidSecurity => '安保区域';

  @override
  String get water_avoidOpening => '开合桥';

  @override
  String get water_notForNavigation => '不可用于导航';

  @override
  String get water_noData => '请在“离线地图”中下载此海图区域的“水上路线规划”。';

  @override
  String water_routingMissing(String area) {
    return '此手机上没有 $area 的水上路线规划。';
  }

  @override
  String get route_onLand => '陆上路线';

  @override
  String get route_onWater => '水上路线';

  @override
  String get water_noTiles => '此处没有水上路线规划';

  @override
  String get water_mixedBuilds => '请在“离线地图”中更新水上路线规划：其各区域的版本不一致。';

  @override
  String get water_noWater => '此处没有这艘船可用的水域';

  @override
  String water_unchartedSpans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '从 $count 处海图未标净空的桥跨下通过',
    );
    return '$_temp0';
  }

  @override
  String get appSettings_coordinateFormat => '坐标格式';

  @override
  String get map_copyPosition => '复制坐标';

  @override
  String get sheet_copyKey => '复制密钥';

  @override
  String get poiKind_park => '公园';

  @override
  String get poiKind_protectedArea => '保护区';

  @override
  String get common_more => '更多';

  @override
  String get common_less => '收起';

  @override
  String get locationSharing_noPosition => '您的电台还没有位置，所以没有人能看到';

  @override
  String get locationSharing_adverts => '在广播中包含位置';

  @override
  String get dialog_positionHint => '粘贴坐标或地图链接';

  @override
  String get dialog_positionUnreadable => '无法从这里读取位置';

  @override
  String get locationSharing_share => '共享我的位置';

  @override
  String get chats_advertise => '广播';

  @override
  String get tray_drawing => '绘图';

  @override
  String get drawing_tabDraw => '绘制';

  @override
  String get drawing_tabPaste => '粘贴';

  @override
  String get drawing_toolPen => '画笔';

  @override
  String get drawing_toolLine => '直线';

  @override
  String get drawing_toolRect => '矩形';

  @override
  String get drawing_toolCircle => '圆形';

  @override
  String get drawing_toolEllipse => '椭圆';

  @override
  String get drawing_toolArrow => '箭头';

  @override
  String get drawing_undo => '撤销';

  @override
  String get drawing_caption => '说明';

  @override
  String get drawing_captionHint => '可选，显示在图片下方';

  @override
  String drawing_bytes(int used, int max) {
    return '$used / $max 字节';
  }

  @override
  String drawing_points(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个点',
      one: '1 个点',
    );
    return '$_temp0';
  }

  @override
  String get drawing_keptAll => '您画的每个点都已保留。';

  @override
  String drawing_simplified(String percent) {
    return '已简化：线条偏差不超过画面尺寸的 $percent%。';
  }

  @override
  String get drawing_tooDetailed => '细节太多，即使简化也放不进一条消息。请撤销一笔，或改用形状，形状占用的字节少得多。';

  @override
  String get drawing_empty => '用手指绘制，或选择一个形状。';

  @override
  String get drawing_pasteHint => '粘贴 SVG 文件或路径数据，例如 M10 10h80v80H10z';

  @override
  String get drawing_pasteUse => '使用此 SVG';

  @override
  String get drawing_pasteNote => '颜色和填充不会发送：图片以线条发出，按查看者设置的画笔颜色显示。';

  @override
  String get drawing_pasteEmpty => '请先粘贴 SVG 或路径数据。';

  @override
  String get drawing_pasteTooBig => '内容太大或细节太多，无法读取。请粘贴更小的 SVG。';

  @override
  String get drawing_pasteUnreadable => '这不是本应用能读取的 SVG。';

  @override
  String get drawing_pasteNothing => '该 SVG 中没有可绘制的可见内容。';

  @override
  String get drawing_copySvg => '复制 SVG';

  @override
  String get appSettings_drawings => '绘图';

  @override
  String get appSettings_drawingsSubtitle => '以 SVG 发送的图片，及其在本机上的显示效果';

  @override
  String get drawingSettings_show => '显示绘图';

  @override
  String get drawingSettings_showSubtitle => '关闭后改为显示 SVG 代码';

  @override
  String get drawingSettings_penColor => '画笔颜色';

  @override
  String get drawingSettings_colorCode => '颜色代码';

  @override
  String get drawingSettings_lineWidth => '线宽';

  @override
  String get drawingSettings_glow => '辉光';

  @override
  String get drawingSettings_scanlines => '扫描线';

  @override
  String get drawing_toolRoute => '路线';

  @override
  String get drawing_toolX => '叉号';

  @override
  String get drawing_routeHint => '点按以添加点。再次点按最后一个点即可完成。';

  @override
  String get drawing_mapNone => '无地图';

  @override
  String get drawing_mapUsgs => 'USGS';

  @override
  String get drawing_drawHere => '在此绘制';

  @override
  String get drawing_moveMap => '移动地图';

  @override
  String get drawing_mapHint => '平移并缩放地图到目标位置，然后点按“在此绘制”。';

  @override
  String drawing_mapAcross(String map, String distance) {
    return '$map，宽 $distance';
  }

  @override
  String get drawing_mapNotDownloaded => '此区域尚未下载';

  @override
  String get listFilter_hopsAway => '跳数';

  @override
  String get listFilter_lastHeard => '最近收到';

  @override
  String get listFilter_heardAnyTime => '任何时间';

  @override
  String get listFilter_heardHour => '过去一小时';

  @override
  String get listFilter_heardTwoDays => '最近 48 小时';

  @override
  String get listFilter_heardWeek => '最近 7 天';

  @override
  String settings_radioFirmware(String version) {
    return '电台固件 $version';
  }

  @override
  String get settings_locationTapMap => '点按地图设置位置，或输入数值。';

  @override
  String get settings_locationGpsNote => 'GPS 开启时，一旦定位成功，电台就会替换此位置。';

  @override
  String get settings_gpsSleep => 'GPS 休眠';

  @override
  String get settings_gpsSleepAlwaysOn => '始终开启';

  @override
  String settings_gpsSleepMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '每 $count 分钟唤醒',
      one: '每分钟唤醒',
    );
    return '$_temp0';
  }

  @override
  String settings_gpsSleepHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '每 $count 小时唤醒',
      one: '每小时唤醒',
    );
    return '$_temp0';
  }

  @override
  String get settings_gpsSleepNote => '省电。位置可能是这么久以前的。';

  @override
  String get settings_gpsSleepFailed => '电台未更改 GPS 休眠设置';

  @override
  String get settings_gpsSleepTrax => 'TRAX 会让它保持开启，直到你退出';

  @override
  String contacts_hopsAway(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 跳',
      zero: '直连',
    );
    return '$_temp0';
  }

  @override
  String get los_lineOfSight => '视线';

  @override
  String get los_reachFromMe => '我的信号覆盖范围';

  @override
  String get los_lineFromMe => '从我到这里的视线';

  @override
  String get los_reachFromHere => '此处的信号覆盖范围';

  @override
  String los_reachFrom(String name) {
    return '$name 的信号覆盖范围';
  }

  @override
  String get los_reach => '信号覆盖范围';

  @override
  String get los_clear => '无遮挡';

  @override
  String get los_marginal => '临界';

  @override
  String get los_blocked => '被遮挡';

  @override
  String get los_cantTell => '无法判断';

  @override
  String get los_checking => '正在检查…';

  @override
  String get los_failed => '无法在此处计算视线。';

  @override
  String get los_pickTarget => '点按地图上的人或地点。';

  @override
  String get los_noPosition => '尚不知道您的位置。点按地图，从那里开始。';

  @override
  String get los_nothingInWay => '没有遮挡。';

  @override
  String los_groundAbove(String distance, String height) {
    return '距您 $distance 处的地面高出视线 $height。';
  }

  @override
  String los_groundAboveStart(String distance, String height) {
    return '距起点 $distance 处的地面高出视线 $height。';
  }

  @override
  String los_groundWithin(String distance, String height) {
    return '距您 $distance 处的地面与视线只差 $height。';
  }

  @override
  String los_groundWithinStart(String distance, String height) {
    return '距起点 $distance 处的地面与视线只差 $height。';
  }

  @override
  String get los_higherHelps => '换到更高的地方或架高天线会有帮助。';

  @override
  String los_noContours(String length) {
    return '这条线有 $length 没有等高线。';
  }

  @override
  String los_noContoursIn(String length, String regions) {
    return '这条线有 $length 没有等高线（$regions）。';
  }

  @override
  String get los_noContoursArea => '此区域有一部分没有等高线。';

  @override
  String los_noContoursAreaIn(String regions) {
    return '此区域有一部分没有等高线（$regions）。';
  }

  @override
  String get los_noHeightData => '此区域还没有高度数据。';

  @override
  String los_downloadContours(String regions, String size) {
    return '下载 $regions 等高线（$size）';
  }

  @override
  String get los_downloadBeforeTrip => '出行前请在此下载等高线（需联网）。';

  @override
  String get los_spotBelowLowest => '低于海平面：高度未知。';

  @override
  String los_nameBelowLowest(String name) {
    return '$name 低于海平面：高度未知。';
  }

  @override
  String get los_youBelowLowest => '您所在处低于海平面：高度未知。开启 GPS 时改用电台的海拔。';

  @override
  String get los_noLinesNear => '这一端附近没有等高线：高度未知。';

  @override
  String get los_from => '起点';

  @override
  String get los_to => '终点';

  @override
  String get los_thisRadio => '本电台';

  @override
  String get los_me => '我';

  @override
  String los_meAgo(String age) {
    return '我，$age';
  }

  @override
  String get los_meByHand => '我，位置为手动设置';

  @override
  String get los_meNotYetGps => '我，位置尚未由 GPS 更新';

  @override
  String los_nameAgo(String name, String age) {
    return '$name，$age';
  }

  @override
  String get los_antenna => '天线';

  @override
  String get los_handHeld => '手持';

  @override
  String get los_vehicle => '车载';

  @override
  String get los_raised => '架高';

  @override
  String get los_raisedTitle => '架高天线';

  @override
  String get los_raisedLabel => '离地高度';

  @override
  String get los_terrainOnly => '仅考虑地形，依据您的等高线。';

  @override
  String los_credits(String credits) {
    return '高度数据：$credits';
  }

  @override
  String get los_aboutTitle => '关于视线';

  @override
  String get los_helpBody =>
      '结果只依据地形，读取自您下载的等高线。它不考虑树木、建筑、人、电线或其他天线，而且山顶可能比图上画的高出最多一条等高线。\n\n“无遮挡”表示地形没有挡住。这不保证消息一定能送达。“临界”表示地形接近视线。“被遮挡”表示地形挡住了：消息仍可能越过一道低矮的山脊，但不要指望。\n\n在依赖它之前，请先在野外用您自己的电台测试。';

  @override
  String los_reachShaded(String distance) {
    return '着色：$distance 以内，与手持电台间无地形遮挡。';
  }

  @override
  String get los_reachUnknownPart => '部分地形无法计算（低于海平面），因此未着色。';

  @override
  String get los_reachTapHint => '点按地图或名称，查看到那里的视线。';

  @override
  String get los_positionGuessed => '推测位置';

  @override
  String los_positionGuessedVia(String names) {
    return '推测位置（经 $names 收到）';
  }

  @override
  String los_lookFurther(String distance) {
    return '查看更远（$distance）';
  }

  @override
  String los_nobodyWithin(String distance) {
    return '$distance 以内没有已知位置的人。';
  }

  @override
  String get offlineMaps_losContours => '用于视线的等高线';

  @override
  String get contacts_deleteComesBack => '电台会自动保存此类联系人，因此下次收到它时它会重新出现。';

  @override
  String get tray_contact => '联系人';

  @override
  String get shareContact_title => '分享联系人';

  @override
  String get shareContact_myContact => '我的联系人';

  @override
  String get regions_title => '区域';

  @override
  String get regions_settingsSubtitle => '让频道消息只在一个地区传递';

  @override
  String get regions_intro =>
      '区域让频道的消息只经过服务某一地区的中继器。不认识该区域的中继器不会转发消息,所以请使用你所在地区中继器使用的名称。';

  @override
  String get regions_yourRegions => '你的区域';

  @override
  String get regions_empty => '还没有区域。添加你所在地区中继器使用的名称。';

  @override
  String get regions_add => '添加区域';

  @override
  String get regions_nameLabel => '区域名称';

  @override
  String get regions_nameHelp => '区分大小写:SF 和 sf 是两个不同的区域。';

  @override
  String get regions_nameBadCharacter => '不允许空格、句点、逗号和大多数标点。';

  @override
  String get regions_nameTooLong => '太长:最多 30 字节。';

  @override
  String get regions_nameExists => '已在你的列表中。';

  @override
  String regions_usedBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个频道在使用',
      zero: '没有频道使用',
    );
    return '$_temp0';
  }

  @override
  String regions_deleteTitle(String name) {
    return '删除 $name?';
  }

  @override
  String regions_deleteInUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个频道使用此区域。它们将恢复为无区域。',
    );
    return '$_temp0';
  }

  @override
  String get regions_radioDefault => '电台默认区域';

  @override
  String get regions_radioDefaultHelp =>
      '保存在电台上。没有自己区域的频道、私信和广播都会使用它,无论哪个应用发送。';

  @override
  String get regions_none => '无';

  @override
  String get regions_radioNoAnswer => '电台没有接受更改。请重试。';

  @override
  String get regions_inQr => '在频道二维码中包含区域';

  @override
  String get regions_inQrSubtitle => '开启后,频道的二维码会带上它的区域,扫描二维码会设置其中的区域。';

  @override
  String get regions_unsupported => '此电台的固件太旧,不支持区域。';

  @override
  String get channelRegion_title => '区域';

  @override
  String channelRegion_noneWithDefault(String name) {
    return '无(电台默认:$name)';
  }

  @override
  String get channelRegion_everywhere => '所有地方(无区域)';

  @override
  String get channelRegion_help => '此频道的消息只经过认识其区域的中继器。';

  @override
  String get channelRegion_manage => '管理区域';

  @override
  String channelRegion_qrLine(String name) {
    return '区域:$name';
  }

  @override
  String get repeaterRegions_subtitle => '此中继器转发哪些区域';

  @override
  String get repeaterRegions_reading => '正在读取中继器的区域…';

  @override
  String get repeaterRegions_tooOld => '此中继器的固件太旧,无法在这里管理它的区域。需要 1.15 或更新版本。';

  @override
  String get repeaterRegions_noAnswer => '中继器没有应答。请重试。';

  @override
  String get repeaterRegions_noRegion => '转发无区域的消息';

  @override
  String get repeaterRegions_noRegionHelp => '大多数人发送时不带区域。关闭后,此中继器不再转发他们的消息。';

  @override
  String get repeaterRegions_noRegionOffTitle => '停止转发无区域的消息?';

  @override
  String get repeaterRegions_noRegionOffBody => '附近不使用区域的人将不再由此中继器转发。';

  @override
  String get repeaterRegions_turnOff => '关闭';

  @override
  String get repeaterRegions_own => '中继器自己的区域';

  @override
  String get repeaterRegions_ownHelp => '它的广播使用此区域;当它无法判断请求来自哪个区域时,回复也使用此区域。';

  @override
  String get repeaterRegions_onRepeater => '此中继器上的区域';

  @override
  String get repeaterRegions_empty => '还没有区域。带区域的消息只有在添加其区域后才会在这里转发。';

  @override
  String get repeaterRegions_mayBeIncomplete => '中继器的列表很长,回复被截断,因此这里可能缺少一些区域。';

  @override
  String get repeaterRegions_repeated => '转发';

  @override
  String get repeaterRegions_notRepeated => '不转发';

  @override
  String repeaterRegions_removeTitle(String name) {
    return '从中继器移除 $name?';
  }

  @override
  String get repeaterRegions_hasChildren => '该中继器在此区域下还有区域。请先移除它们。';

  @override
  String repeaterRegions_refused(String reply) {
    return '中继器回复:$reply';
  }

  @override
  String get repeaterRegions_fromYours => '来自你的区域';

  @override
  String get repeaterRegions_alreadyThere => '已在此中继器上。';

  @override
  String channelRegion_qrInclude(String name) {
    return '包含区域 $name';
  }

  @override
  String get channelRegion_nearbyOption => '仅附近(不经中继器)';

  @override
  String get channelRegion_nearby => '仅附近';

  @override
  String get channelRegion_nearbyHelp => '只有范围内的电台能收到。只发送一次,不重试。';

  @override
  String get channelRegion_nearbyTrip => '此频道上的 TRAX 报告不会被其他电台转发。';

  @override
  String nearbyRegions_withPlain(String names) {
    return '区域:$names,以及无区域的消息';
  }

  @override
  String nearbyRegions_only(String names) {
    return '区域:仅 $names,不含无区域的消息';
  }

  @override
  String get nearbyRegions_noneButPlain => '无区域';

  @override
  String get nearbyRegions_nothing => '什么都不转发:既无区域,也不转发无区域的消息';

  @override
  String nearbyRegions_old(String line, String ago) {
    return '$line · $ago前';
  }

  @override
  String channelRegion_carriers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '附近 $count 个中继器',
    );
    return '$_temp0';
  }

  @override
  String get channelRegion_noCarrier => '附近没有中继器转发它';

  @override
  String get regions_heardNearby => '从附近中继器得知';

  @override
  String regions_nearbySpelling(String name) {
    return '附近的中继器写作 $name';
  }

  @override
  String get regions_useSpelling => '使用';

  @override
  String channelPath_regionUnknown(String code) {
    return '你不认识的区域(代码 $code)';
  }

  @override
  String chat_channelNoSignRegion(String region) {
    return '已在 $region 发送 · 不知道谁收到了。不认识 $region 的中继器会丢弃它。';
  }

  @override
  String get myLocation_title => '我的位置';

  @override
  String get myLocation_onlyYou => '仅您自己';

  @override
  String get myLocation_people => '您选择的人可以询问';

  @override
  String get myLocation_everyone => '您电台上保存的所有人都可以询问';

  @override
  String get myLocation_adverts => '包含在您的广播中';

  @override
  String get myLocation_gpsNoFix => 'GPS 已开启，尚未定位';

  @override
  String get myLocation_radioGps => '电台 GPS';

  @override
  String myLocation_fix(String ago, String position) {
    return '$ago前定位 · $position';
  }

  @override
  String get myLocation_noFix => '尚未定位。';

  @override
  String get myLocation_offSaves => '关闭可省电。';

  @override
  String myLocation_lastFix(String time) {
    return '上次定位：$time。';
  }

  @override
  String get myLocation_inAdverts => '包含在我的广播中';

  @override
  String get myLocation_advertsHint => '任何能收到您电台信号的人';

  @override
  String get myLocation_advertsInfo =>
      '您的广播会把您的位置告诉所有收到它的人：GPS 定位，或在 GPS 关闭时使用上次定位或手动输入的位置。只有在您发送广播或 TRAX 发送时，广播才会发出。';

  @override
  String get myLocation_peopleWho => '可以询问的人';

  @override
  String get myLocation_nobody => '无人';

  @override
  String myLocation_allSaved(int count) {
    return '您电台上保存的所有人（$count）';
  }

  @override
  String get myLocation_pickPeople => '改为选择人员';

  @override
  String get myLocation_batterySensors => '电池和传感器';

  @override
  String get myLocation_peopleHint => '他们可以询问您电台的位置和电量。';

  @override
  String get myLocation_addSomeone => '添加人员';

  @override
  String myLocation_search(int count) {
    return '搜索 $count 个联系人';
  }

  @override
  String get myLocation_recent => '最近消息';

  @override
  String get myLocation_canAsk => '可以询问';

  @override
  String get myLocation_gpsFix => 'GPS 定位';

  @override
  String get myLocation_fix3d => '3D 定位';

  @override
  String get myLocation_fix2d => '2D 定位';

  @override
  String get myLocation_fixNow => '已定位';

  @override
  String get myLocation_noFixNow => '未定位';

  @override
  String get myLocation_satellitesLabel => '使用中的卫星';

  @override
  String myLocation_satellites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 颗卫星',
    );
    return '$_temp0';
  }

  @override
  String get myLocation_searchingLabel => '正在搜索定位';

  @override
  String myLocation_searching(String time) {
    return '已搜索 $time';
  }

  @override
  String get myLocation_gpsPeriod => 'GPS 定位周期';

  @override
  String myLocation_every(String time) {
    return '每 $time';
  }

  @override
  String get myLocation_nextFixLabel => '下次定位';

  @override
  String myLocation_nextFix(String time) {
    return '$time 后下次定位';
  }

  @override
  String get myLocation_gpsSwitch => 'GPS 开关';

  @override
  String get myLocation_switchedOff => '已在电台上关闭';

  @override
  String get myLocation_locateNow => '立即定位';

  @override
  String get myLocation_locateFailed => 'GPS 未能唤醒';

  @override
  String get iconHelp_title => '图标含义';

  @override
  String get iconHelp_tap => '点按顶部栏中的图标即可打开。';

  @override
  String get iconHelp_radio => '电台';

  @override
  String get iconHelp_battery => '电台电池';

  @override
  String get iconHelp_batteryText => '点按查看电压。';

  @override
  String get iconHelp_signal => '信号';

  @override
  String get iconHelp_signalText => '您的电台对附近最佳转发节点的接收效果。点按查看列表。';

  @override
  String get iconHelp_repeaters => '听到的转发节点';

  @override
  String get iconHelp_repeatersText => '数量 · 最佳转发节点的代码 · 多久之前';

  @override
  String get iconHelp_traxOff => 'TRAX 模式已关闭';

  @override
  String get iconHelp_traxOn => 'TRAX 模式已开启';

  @override
  String get iconHelp_traxOnText => '您的电台正在使用小组的频率。';

  @override
  String get iconHelp_who => '我的位置：谁能看到';

  @override
  String get iconHelp_people => '您选择的人';

  @override
  String get iconHelp_peopleText => '他们可以询问您的电台在哪里。';

  @override
  String get iconHelp_advertsText => '任何能收到您电台信号的人。';

  @override
  String get iconHelp_gps => '我的位置：电台 GPS';

  @override
  String get iconHelp_filled => '实心：GPS 已开启';

  @override
  String get iconHelp_outline => '空心：GPS 已关闭';

  @override
  String get iconHelp_dashed => '虚线：尚未 GPS 定位';

  @override
  String get iconHelp_red => '红色：未定位，且有人能看到';

  @override
  String get traxGuide_title => 'TRAX 如何运作';

  @override
  String get traxGuide_lead =>
      'TRAX 仅通过各自的电台共享每个人的位置：不需要手机信号，也不需要转发节点。假设您走在最前面，朋友们在您后面，明天还有更多人加入。';

  @override
  String get traxGuide_beforeTitle => '出发前';

  @override
  String get traxGuide_before => '为这次行程创建一个私有频道。每个人都加入，互相添加为联系人，并在频道里发一次言。';

  @override
  String get traxGuide_trailheadTitle => '在出发点';

  @override
  String get traxGuide_trailhead =>
      '电台获得 GPS 定位后，点按脚印图标，再点按“切换到 TRAX”。您的电台会切换到小组的频率，其他人会收到“你也切换吗？”。';

  @override
  String get traxGuide_trailTitle => '途中';

  @override
  String get traxGuide_trail =>
      '每部手机每一两分钟把自己电台的位置发到行程频道，并不时发送轨迹。地图上的三人按钮会列出所有人：多远、哪个方向、何时听到。';

  @override
  String get traxGuide_behindTitle => '后面的朋友';

  @override
  String get traxGuide_behind =>
      '每台电台都会转发其他人的消息，所以后面朋友的消息能经过您传到前面。他们在地图上会看到您的图标；点按一下就会显示您的轨迹，方便跟随。';

  @override
  String get traxGuide_quietTitle => '有人没消息？';

  @override
  String get traxGuide_quiet =>
      '对方的卡片会显示最后一次听到他们的时间。询问他们的电台：即使对方手机关机，电台也会自动应答。';

  @override
  String get traxGuide_joinTitle => '第二天加入';

  @override
  String get traxGuide_join =>
      '添加行程频道。在 TRAX 设置中选择它和行程结束时间，如果小组使用“远距离”，也选上它。然后切换。所有人过去 2 天的轨迹会一点点传过来。';

  @override
  String get traxGuide_sosTitle => 'SOS';

  @override
  String get traxGuide_sos => '在行程聊天中点按 +，然后点按 SOS。在您取消之前，小组每 2 分钟会收到一次您的位置。';

  @override
  String get traxGuide_endTitle => '行程结束时';

  @override
  String get traxGuide_end => 'MeshTrax 会提醒您退出。在您退出之前，常规网状网络听不到您。';

  @override
  String get traxGuide_iconsTitle => '图标';

  @override
  String get traxGuide_member => '成员，显示为其所选图标';

  @override
  String get traxGuide_memberText => '您的图标在 TRAX 设置中。';

  @override
  String get traxGuide_old => '灰色：其 GPS 位置可能已过时';

  @override
  String get traxGuide_you => '您';

  @override
  String get traxGuide_yourTrack => '您的轨迹';

  @override
  String get traxGuide_theirTrack => '对方的轨迹（卡片打开时）';

  @override
  String get traxGuide_tripChannel => '行程频道';

  @override
  String get traxGuide_tripChannelText => 'TRAX 开启时位于“聊天”的最前面。';

  @override
  String get traxGuide_dontShowAgain => '不再显示';

  @override
  String get trex_title => 'TREX';

  @override
  String get trex_import => '导入';

  @override
  String get trex_importing => '正在导入…';

  @override
  String get trex_empty => '还没有 TREX';

  @override
  String get trex_emptyHint => '导入 GPX 文件或其 zip 压缩包，即可在地图上查看并跟随。';

  @override
  String get trex_search => '搜索 TREX';

  @override
  String get trex_sort => '排序';

  @override
  String get trex_sortNearMe => '离我最近';

  @override
  String get trex_sortName => '名称';

  @override
  String get trex_sortNewest => '最新';

  @override
  String get trex_sortLength => '长度';

  @override
  String trex_importAdded(int count) {
    return '已导入 $count 条 TREX';
  }

  @override
  String trex_importDuplicates(int count) {
    return '$count 条已在 TREX 中';
  }

  @override
  String trex_importPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已找回 $count 张照片',
    );
    return '$_temp0';
  }

  @override
  String trex_importPhotosLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 张照片无法读取',
    );
    return '$_temp0';
  }

  @override
  String trex_importEmpty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个文件中没有线条',
    );
    return '$_temp0';
  }

  @override
  String trex_importUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个文件无法读取',
    );
    return '$_temp0';
  }

  @override
  String get trex_importNothing => '没有可导入的内容';

  @override
  String trex_away(String distance) {
    return '距离 $distance';
  }

  @override
  String trex_climbFact(String height) {
    return '爬升 $height';
  }

  @override
  String get trex_descent => '下降';

  @override
  String trex_atLeast(String value) {
    return '至少 $value';
  }

  @override
  String get trex_noContours => '没有海拔：此处未下载等高线。';

  @override
  String get trex_downloadContours => '下载等高线';

  @override
  String get trex_workingOutHeights => '正在计算海拔…';

  @override
  String get trex_caveat => 'MeshTrax 不知道封路、冲毁路段或哪些路需要四驱。';

  @override
  String get trex_waypoints => '航点';

  @override
  String trex_offLine(String distance) {
    return '偏离 TREX $distance';
  }

  @override
  String get trex_follow => '跟随';

  @override
  String get trex_stopFollowing => '停止跟随';

  @override
  String get trex_exportGpx => '导出 GPX';

  @override
  String get trex_showOnMap => '在地图上显示';

  @override
  String get trex_rename => '重命名';

  @override
  String get trex_colour => '颜色';

  @override
  String get trex_select => '选择';

  @override
  String trex_selected(int count) {
    return '已选 $count 条';
  }

  @override
  String trex_deleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '删除 $count 条 TREX？',
      one: '删除这条 TREX？',
    );
    return '$_temp0';
  }

  @override
  String get trex_deleteBody => '此操作无法撤销。';

  @override
  String trex_deleteBodyPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 张照片也会一并删除。此操作无法撤销。',
      one: '它的照片也会一并删除。此操作无法撤销。',
    );
    return '$_temp0';
  }

  @override
  String get trex_exportFailed => '未导出';

  @override
  String get mapLayers_trex => 'TREX';

  @override
  String get trex_followReversed => '从终点跟随';

  @override
  String get trex_turnAround => '掉头';

  @override
  String get trex_waitingForPosition => '正在等待电台 GPS 的位置。它需要能清楚地看到天空。';

  @override
  String get trex_offWarning => '偏离 TREX 时提醒';

  @override
  String trex_offWarningHint(String distance) {
    return '偏离超过 $distance 达 30 秒后，发出提示音、振动和通知';
  }

  @override
  String trex_backOnTrexAlert(String name) {
    return '已回到 $name';
  }

  @override
  String trex_noMap(String distance) {
    return '这条 TREX 有 $distance 未下载地图';
  }

  @override
  String trex_noContoursFor(String distance) {
    return '这条 TREX 有 $distance 没有等高线';
  }

  @override
  String get trex_download => '下载';

  @override
  String get trex_saveMyTrack => '将我的轨迹保存为 TREX';

  @override
  String get trex_saveTrackTitle => '将您的轨迹保存为 TREX？';

  @override
  String get trex_saveTrackText => '您身后走过的线，可再次跟随或分享。其中的中断处仍保持断开。';

  @override
  String get trex_sinceTrax => '自 TRAX 模式开启以来';

  @override
  String trex_lastHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '最近 $hours 小时',
      one: '最近一小时',
    );
    return '$_temp0';
  }

  @override
  String trex_allKept(int hours) {
    return '全部（最近 $hours 小时）';
  }

  @override
  String get trex_noTrackYet => '还没有可保存的轨迹';

  @override
  String trex_trackName(String when) {
    return '轨迹 $when';
  }

  @override
  String get trex_alreadyKept => '已在 TREX 中';

  @override
  String trex_savedAs(String name) {
    return '已保存为 $name';
  }

  @override
  String get trex_open => '打开';

  @override
  String get trex_fromTrax => '来自您的 TRAX 轨迹';

  @override
  String get trex_edit => '编辑';

  @override
  String get trex_editTitle => '编辑 TREX';

  @override
  String get trex_undo => '撤销';

  @override
  String get trex_redo => '重做';

  @override
  String get trex_editHint => '点按一个点进行修改，点按线条添加一个点，长按添加航点。';

  @override
  String get trex_pointHint => '点按地图以移动此点。';

  @override
  String get trex_startHere => '从这里开始';

  @override
  String get trex_endHere => '在这里结束';

  @override
  String get trex_splitHere => '在这里拆分';

  @override
  String get trex_deletePoint => '删除点';

  @override
  String get trex_keepTwoPoints => '一条线至少需要两个点';

  @override
  String trex_splitTitle(String name) {
    return '在这里拆分 $name？';
  }

  @override
  String get trex_splitText => '此点之后的部分将成为一条独立的 TREX。您到目前为止的更改会一并保存，之后无法撤销。';

  @override
  String get trex_split => '拆分';

  @override
  String trex_splitPartName(String name) {
    return '$name（第 2 段）';
  }

  @override
  String get trex_splitDone => '已拆分为两条';

  @override
  String get trex_join => '连接另一条 TREX';

  @override
  String trex_joinTitle(String name) {
    return '将 $name 接到终点？';
  }

  @override
  String get trex_joinStraight => '中间以直线路段相连';

  @override
  String get trex_joinGap => '中间留空';

  @override
  String get trex_joinButton => '连接';

  @override
  String get trex_waypoint => '航点';

  @override
  String get trex_waypointName => '名称';

  @override
  String get trex_waypointNote => '备注';

  @override
  String get trex_change => '更改';

  @override
  String get trex_move => '移动';

  @override
  String get trex_waypointMoveHint => '在地图上点按航点要放置的位置。';

  @override
  String get trex_leaveTitle => '不保存就离开？';

  @override
  String trex_leaveText(String name) {
    return '您对 $name 的更改将丢失。';
  }

  @override
  String get trex_keepEditing => '继续编辑';

  @override
  String get trex_leave => '离开';

  @override
  String get trex_new => '新建 TREX';

  @override
  String get trex_newTitle => '新建 TREX';

  @override
  String get trex_newName => '新 TREX';

  @override
  String get trex_nameTitle => '为这条 TREX 命名';

  @override
  String get trex_noRouteHere => '这里没有沿道路的路线：改为直线路段';

  @override
  String get trex_findingWay => '正在寻找路线…';

  @override
  String get trex_buildFirstHint => '在地图上点按起点。';

  @override
  String get trex_buildNextHint => '点按地图添加下一个地点。';

  @override
  String get trex_noRoutingData => '未下载路线规划数据，因此路段为直线。';

  @override
  String trex_offPaths(String distance) {
    return '$distance 不在道路上';
  }

  @override
  String get trex_straight => '直线';

  @override
  String get trex_backToStart => '回到起点';

  @override
  String get trex_returnSameWay => '原路返回';

  @override
  String get trex_saveFailed => '无法保存 TREX。请重试。';

  @override
  String trex_redoLastAs(String type) {
    return '重新规划最后一段：$type';
  }

  @override
  String get trex_leaveNewText => '这条新 TREX 将丢失。';

  @override
  String get trex_saveRoute => '保存为 TREX';

  @override
  String trex_routeName(String destination) {
    return '前往 $destination';
  }

  @override
  String get trex_buildModeHint => '用下方按钮选择前往方式。';

  @override
  String get trex_share => '分享';

  @override
  String get trex_shareOn => '分享到';

  @override
  String trex_shareTitle(String name, String channel) {
    return '将 $name 分享到 $channel？';
  }

  @override
  String trex_shareText(int packets) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '$packets 个数据包',
    );
    return '$_temp0，与一张照片差不多。频道中使用 MeshTrax 的每个人都可以保存它。它的备注和照片仍留在这部手机上。';
  }

  @override
  String trex_shareHashtagChannel(String channel) {
    return '$channel 是标签频道：任何知道频道名称的人都能读取这条路线，包括它的起点、终点和航点。只有 MeshTrax 会显示它，所以那里的大多数人看不到，但每个转发节点都会把它完整地再发一遍。';
  }

  @override
  String get trex_noChannel => 'TREX 通过私有频道和标签频道发送。添加一个这样的频道即可分享。';

  @override
  String trex_shareWaypointsLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '最后 $count 个航点放不下，因此不会发送。',
      one: '最后一个航点放不下，因此不会发送。',
    );
    return '$_temp0';
  }

  @override
  String get trex_notConnected => '连接电台后才能分享';

  @override
  String get trex_radioTooOld => '此电台的固件太旧，无法分享 TREX。需要 1.15 或更新版本。';

  @override
  String trex_sendingPacket(int packet, int packets) {
    return '数据包 $packet/$packets';
  }

  @override
  String get trex_notSent => '未发送';

  @override
  String trex_waypointCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个航点',
    );
    return '$_temp0';
  }

  @override
  String trex_fromSender(String name) {
    return '来自 $name';
  }

  @override
  String get trex_saved => '已保存';

  @override
  String get trex_cantRead => '无法读取这条 TREX';

  @override
  String get trex_waitTitle => '请稍后再分享';

  @override
  String trex_waitText(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '请等待 $minutes 分钟',
      one: '请等待一分钟',
    );
    return '$_temp0：在 MeshCore 频率上，经转发节点发送的照片和 TREX 共用频率。';
  }

  @override
  String trex_incoming(String name, int have, int count) {
    return '来自 $name 的 TREX：$have/$count';
  }

  @override
  String trex_aheadOfYou(String distance) {
    return '在 TREX 上领先您 $distance';
  }

  @override
  String trex_behindYou(String distance) {
    return '在 TREX 上落后您 $distance';
  }

  @override
  String get trex_withYou => '在 TREX 上与您同一位置';

  @override
  String get trex_gpsOff => '您电台的 GPS 已关闭，因此没有进度';

  @override
  String get trex_notConnectedFollow => '连接电台后才能跟随';

  @override
  String trex_notConnectedLastKnown(String time) {
    return '电台未连接 · 最后已知 $time';
  }

  @override
  String trex_lastKnown(String time) {
    return '最后已知 $time';
  }

  @override
  String trex_toGo(String distance) {
    return '还剩 $distance';
  }

  @override
  String trex_doneSoFar(String distance) {
    return '已走 $distance';
  }

  @override
  String trex_nextAt(String distance, String name) {
    return '到 $name 还有 $distance';
  }

  @override
  String trex_itsTo(String direction) {
    return '在 $direction 方向';
  }

  @override
  String trex_offTrexAlertWay(String distance, String name, String direction) {
    return '偏离 TREX：距 $name $distance。在 $direction 方向。';
  }

  @override
  String trex_stoppedFollowing(String name) {
    return '已停止跟随 $name';
  }

  @override
  String trex_followingOtherWay(String name) {
    return '正在反向跟随 $name';
  }

  @override
  String trex_followingName(String name) {
    return '正在跟随 $name';
  }

  @override
  String get trex_whatIs => 'TRAX 是您身后走过的轨迹，TREX 是您前方要走的路线。';

  @override
  String get trexGuide_title => 'TREX 如何运作';

  @override
  String get trexGuide_lead =>
      'TRAX 是人们身后走过的轨迹。TREX 是他们要跟随的路线：地图上的一条线、它的航点和海拔。';

  @override
  String get trexGuide_getTitle => '获取 TREX';

  @override
  String get trexGuide_get =>
      '导入 GPX 文件或其 zip 压缩包，保存您的 TRAX 轨迹，用“新建 TREX”逐个地点创建，或保存朋友在聊天中分享的 TREX。';

  @override
  String get trexGuide_followTitle => '跟随';

  @override
  String get trexGuide_follow =>
      '点按一条 TREX，然后点按“跟随”。地图上方的栏会显示剩余距离和下一个航点。要反方向走，请用“从终点跟随”。';

  @override
  String get trexGuide_offTitle => '偏离 TREX';

  @override
  String trexGuide_off(String distance) {
    return '偏离超过 $distance 达 30 秒时，手机会提醒您，并告诉您 TREX 在哪个方向。这依据您电台的 GPS：GPS 关闭或位置已过时时，栏上会注明，且不会提醒。';
  }

  @override
  String get trexGuide_straightTitle => '虚线路段';

  @override
  String get trexGuide_straight => '虚线路段是不沿道路的直线：穿过干河床、沙丘或空旷地带。不保证那里能通过。';

  @override
  String get trexGuide_heightsTitle => '海拔';

  @override
  String get trexGuide_shareOn =>
      '“分享”会通过电台在私有频道或标签频道上发送 TREX，分成几个数据包，节奏与照片相同。在标签频道上，任何知道频道名称的人都能读取路线。';

  @override
  String get trexGuide_heights => '爬升和海拔剖面来自您下载的等高线，而不是文件，因此每条 TREX 都以同样的方式测量。';

  @override
  String get trexGuide_shareTitle => '分享';

  @override
  String get trexGuide_photosTitle => '照片';

  @override
  String get trexGuide_photos =>
      '在 TREX 的详情中添加照片，照片会放在拍摄的位置。在 MeshTrax 中拍的照片也会保存到手机相册。照片不包含在备份中：在“导出 GPX”中选择“含照片的 GPX”，即可将它们与 TREX 一起保存。';

  @override
  String get trex_sendAgain => '再次发送';

  @override
  String trex_incomingLost(String name, int have, int count) {
    return '来自 $name 的 TREX 未全部收到（$have/$count）';
  }

  @override
  String get tray_trex => 'TREX';

  @override
  String get trex_pickToShare => '分享 TREX';

  @override
  String get trex_openTrex => '打开 TREX';

  @override
  String trex_waypointAlong(String distance, String name) {
    return '沿 $name $distance 处';
  }

  @override
  String get trex_selectAll => '全选';

  @override
  String trex_importCouldntRead(String names) {
    return '无法读取 $names';
  }

  @override
  String get trex_symbolPlace => '地点';

  @override
  String get trex_symbolFlag => '旗帜';

  @override
  String get trex_symbolCamp => '营地';

  @override
  String get trex_symbolWater => '水源';

  @override
  String get trex_symbolLodge => '旅舍或山屋';

  @override
  String get trex_symbolMine => '矿山';

  @override
  String get trex_symbolInfo => '信息';

  @override
  String get trex_colourPurple => '紫色';

  @override
  String get trex_colourPink => '粉色';

  @override
  String get trex_colourTeal => '蓝绿色';

  @override
  String get trex_colourBrown => '棕色';

  @override
  String get trex_colourOlive => '橄榄色';

  @override
  String get trex_colourIndigo => '靛蓝色';

  @override
  String get trex_photos => '照片';

  @override
  String get trex_addPhoto => '添加照片';

  @override
  String get trex_photoUntitled => '照片';

  @override
  String get trex_openPhoto => '打开照片';

  @override
  String get trex_takePhoto => '拍照';

  @override
  String get trex_fromPhotos => '从相册选择';

  @override
  String get trex_placePhotoTitle => '在哪里拍的？';

  @override
  String get trex_placeTaken => '根据照片';

  @override
  String get trex_placeHere => '我所在的位置';

  @override
  String get trex_placeOnMap => '在地图上选择';

  @override
  String trex_alongTrex(String distance) {
    return '沿 TREX $distance 处';
  }

  @override
  String get trex_photoCaption => '说明';

  @override
  String get trex_add => '添加';

  @override
  String get trex_next => '下一步';

  @override
  String get trex_photoBackupHint => '照片不包含在备份中：用“导出 GPX”中的“含照片的 GPX”可保留它们。';

  @override
  String trex_photoAddedOn(String date) {
    return '添加于 $date';
  }

  @override
  String trex_photoLabel(String name, String distance) {
    return '$name，$distance 处';
  }

  @override
  String get trex_photoAdded => '已添加照片';

  @override
  String get trex_photoAddedSaved => '已添加照片，并已保存到手机相册';

  @override
  String get trex_photoNotKept => '无法保存照片';

  @override
  String get trex_photoMissing => '这部手机上没有此照片';

  @override
  String get trex_photoMissingHint => '照片不包含在备份中。用“导出 GPX”中的“含照片的 GPX”可保留它们。';

  @override
  String get trex_photoBringBack => '导入用“含照片的 GPX”导出的 zip 文件即可找回。';

  @override
  String get trex_coverSet => '设为封面';

  @override
  String get trex_coverIs => '封面照片';

  @override
  String get trex_movePhoto => '移动';

  @override
  String get trex_deletePhotoTitle => '删除这张照片？';

  @override
  String get trex_deletePhotoBody => '它将从 TREX 和这部手机上删除。';

  @override
  String get trex_placePickHint => '在地图上点按拍摄照片的位置。';

  @override
  String get trex_placeHereButton => '放在这里';

  @override
  String get trex_exportGpxOnly => '仅 GPX';

  @override
  String get trex_exportWithPhotos => '含照片的 GPX';

  @override
  String trex_photoAt(String distance, String name, String time) {
    return '沿 $name $distance 处 · 添加于 $time';
  }

  @override
  String channelRegion_observers(String region) {
    return '在 $region 通过观测站确认';
  }

  @override
  String get channelRegion_observersOn => '每次在此发送都询问观测站是否收到';

  @override
  String get channelRegion_observersOff => '此处不通过观测站确认，仅一个转发节点转发时也不额外发送';

  @override
  String channelRegion_observersQuiet(int count, String when) {
    return '此处最近 $count 次发送都没有观测站收到。将于 $when 再试';
  }

  @override
  String get appSettings_youTubeThumbnails => 'YouTube 缩略图';

  @override
  String get appSettings_youTubeThumbnailsSubtitle =>
      '在聊天中为 YouTube 链接显示图片（从 YouTube 获取）';

  @override
  String get appSettings_autoPlayGifs => '自动播放 GIF';

  @override
  String get appSettings_autoPlayGifsSubtitle => '关闭：GIF 会显示第一帧，直到您点按它';

  @override
  String get alert_warning => '天气警报';

  @override
  String get alert_watch => '天气警戒';

  @override
  String get alert_advisory => '天气提示';

  @override
  String get alert_statement => '天气通报';

  @override
  String get alert_general => '警报';

  @override
  String alert_updated(String time) {
    return '更新于 $time';
  }

  @override
  String alert_cancelledAt(String time) {
    return '已于 $time 取消';
  }

  @override
  String alert_cancelNotVerified(String name) {
    return '来自 $name 的取消，未核实';
  }

  @override
  String alert_updateNotVerified(String name) {
    return '来自 $name 的更新，未核实';
  }

  @override
  String get alert_test => '测试';

  @override
  String alert_relayedFrom(String source) {
    return '来自 $source · 转发';
  }

  @override
  String get alert_relayed => '转发的警报';

  @override
  String get weather_report => '天气';

  @override
  String weather_forecast(String period) {
    return '预报 · $period';
  }

  @override
  String weather_sky(String sky) {
    String _temp0 = intl.Intl.selectLogic(sky, {
      'clear': '晴',
      'sunny': '晴朗',
      'fair': '少云',
      'partly': '晴间多云',
      'cloudy': '多云',
      'overcast': '阴',
      'fog': '雾',
      'frz_fog': '冻雾',
      'mist': '轻雾',
      'haze': '霾',
      'smoke': '烟雾',
      'dust': '浮尘',
      'sand': '扬沙',
      'ash': '火山灰',
      'drizzle': '毛毛雨',
      'rain': '雨',
      'showers': '阵雨',
      'tstorm': '雷阵雨',
      'snow': '雪',
      'blsnow': '吹雪',
      'sleet': '雨夹雪',
      'frz_rain': '冻雨',
      'hail': '冰雹',
      'wind': '风',
      'funnel': '漏斗云',
      'other': '$sky',
    });
    return '$_temp0';
  }

  @override
  String weather_light(String sky) {
    return '小$sky';
  }

  @override
  String weather_heavy(String sky) {
    return '大$sky';
  }

  @override
  String get weather_skyLabel => '天空状况';

  @override
  String get weather_temperature => '气温';

  @override
  String weather_feelsLike(String value) {
    return '体感 $value';
  }

  @override
  String weather_dewPoint(String value) {
    return '露点 $value';
  }

  @override
  String weather_high(String value) {
    return '最高 $value';
  }

  @override
  String weather_low(String value) {
    return '最低 $value';
  }

  @override
  String weather_sea(String value) {
    return '海温 $value';
  }

  @override
  String get weather_humidity => '湿度';

  @override
  String get weather_wind => '风';

  @override
  String weather_gusts(String speed) {
    return '阵风 $speed';
  }

  @override
  String get weather_pressure => '气压';

  @override
  String get weather_visibility => '能见度';

  @override
  String get weather_cloud => '云量';

  @override
  String get weather_rain => '降雨';

  @override
  String get weather_snow => '降雪';

  @override
  String get weather_rainChance => '降雨或降雪概率';

  @override
  String get weather_uv => '紫外线指数';

  @override
  String get weather_airQuality => '空气质量';

  @override
  String get weather_lightning => '过去 15 分钟内距离最近的闪电';

  @override
  String get weather_waves => '波浪';

  @override
  String get weather_tide => '潮汐';

  @override
  String get weather_river => '河流水位 / 洪水水位';

  @override
  String get weather_space => '空间天气';

  @override
  String get weather_sun => '日出和日落';

  @override
  String get weather_station => '站点';

  @override
  String get weather_alertInForce => '生效中的警报';

  @override
  String get tray_voice => '语音消息';

  @override
  String get voice_settingsTitle => '语音消息';

  @override
  String voice_enableHint(String size) {
    return '通过电台录制、发送和播放语音消息。需要在这部手机上安装 $size 的语音模型。';
  }

  @override
  String get voice_modelTitle => '语音模型';

  @override
  String voice_modelNeeded(String size) {
    return '录制和播放语音消息所需：$size';
  }

  @override
  String get voice_downloadModel => '下载语音模型';

  @override
  String get voice_deleteModel => '删除语音模型';

  @override
  String get voice_deleteModelTitle => '删除语音模型？';

  @override
  String voice_deleteModelBody(String size) {
    return '在重新下载（$size）之前，将无法录制或播放语音消息。';
  }

  @override
  String voice_downloadName(int index, int count) {
    return '语音模型（$index/$count）';
  }

  @override
  String voice_downloadLicenceName(int index, int count) {
    return '语音模型许可证（$index/$count）';
  }

  @override
  String voice_licencesLink(String credit) {
    return '$credit · 许可证';
  }

  @override
  String get voice_licencesTitle => '语音模型许可证';

  @override
  String get voice_licencesIntro =>
      '语音消息使用 Kyutai 的 Mimi（CC BY 4.0）编码，并使用 Xiph 的 RNNoise（BSD-3-Clause）去除背景噪音。以下是它们附带的声明和许可证。';

  @override
  String get voice_licencesMissing => '许可证文本会随语音模型一起下载。';

  @override
  String get voice_noiseFilter => '降噪';

  @override
  String get voice_noiseFilterHint => '发送前去除背景噪音';

  @override
  String get voice_quality => '音质';

  @override
  String get voice_qualityLow => '低';

  @override
  String get voice_qualityMedium => '中';

  @override
  String get voice_qualityHigh => '高';

  @override
  String get voice_qualityDrops => '较长的消息会降低音质以便容纳';

  @override
  String voice_qualityPerPacket(String seconds) {
    return '每个数据包约含 $seconds 秒语音';
  }

  @override
  String get voice_title => '语音消息';

  @override
  String get voice_cantRead => '无法读取这条语音消息';

  @override
  String get voice_newer => '这条语音消息需要更新版本的 MeshTrax';

  @override
  String get voice_playOnPhone => '请在手机上播放';

  @override
  String get voice_getVoice => '开启语音消息';

  @override
  String voice_getVoiceHint(String size) {
    return '要播放它，这部手机需要语音模型：$size。';
  }

  @override
  String get voice_offHint => '这部手机上的语音消息功能已关闭。';

  @override
  String get voice_getVoiceTitle => '开启语音消息？';

  @override
  String voice_getVoiceBody(String size) {
    return 'MeshTrax 会下载语音模型（$size），以便录制和播放语音消息。请保持 MeshTrax 打开，直到下载完成；进度也会显示在“应用设置”的“消息”中的“语音消息”里。';
  }

  @override
  String get voice_play => '播放';

  @override
  String get voice_stop => '停止';

  @override
  String get voice_preparing => '正在准备…';

  @override
  String voice_partial(int have, int count) {
    return '$have/$count 个数据包';
  }

  @override
  String get voice_noMemory => '可用内存不足。请关闭其他应用，然后重试。';

  @override
  String get voice_playFailed => '无法播放';

  @override
  String voice_incoming(String name, int have, int count) {
    return '来自 $name 的语音消息：$have/$count';
  }

  @override
  String voice_incomingLost(String name, int have, int count) {
    return '来自 $name 的语音消息未全部收到（$have/$count）';
  }

  @override
  String get voice_playWhatCame => '播放已收到的部分';

  @override
  String get voice_notConnected => '连接电台后才能发送语音消息';

  @override
  String get voice_radioTooOld => '此电台的固件太旧，无法发送语音消息。需要 1.15 或更新版本。';

  @override
  String get voice_waitTitle => '请稍后再发送';

  @override
  String voice_waitText(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '请等待 $minutes 分钟',
      one: '请等待一分钟',
    );
    return '$_temp0：在 MeshCore 频率上，经转发节点发送的照片、TREX 和语音消息共用频率。';
  }

  @override
  String get voice_starting => '正在准备…';

  @override
  String get voice_recording => '正在录音';

  @override
  String voice_recorded(String speech, String left) {
    return '$speech · 还剩约 $left';
  }

  @override
  String get voice_recordHint => '停顿会被缩短。消息录满后会自动停止。';

  @override
  String get voice_finishing => '正在完成…';

  @override
  String get voice_full => '消息已录满';

  @override
  String voice_droppedTo(String quality) {
    return '音质：$quality，以便容纳';
  }

  @override
  String voice_ready(String length, int packets) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '$packets 个数据包',
    );
    return '$length，共 $_temp0 + 修复包';
  }

  @override
  String voice_waitAfter(int minutes) {
    return '之后，经转发节点发送的照片、TREX 和语音消息需等待 $minutes 分钟';
  }

  @override
  String voice_openChannel(String channel) {
    return '$channel 是开放频道：任何加入的人都能听到这条消息。';
  }

  @override
  String get voice_send => '发送';

  @override
  String get voice_listen => '试听';

  @override
  String get voice_again => '重新录制';

  @override
  String get voice_nothingHeard => '没有听到说话声';

  @override
  String get voice_noMicrophone => 'MeshTrax 无法使用麦克风。请在手机设置中允许。';

  @override
  String get voice_failed => '录音已停止';

  @override
  String get repair_settingsTitle => '帮助他人收到其余部分';

  @override
  String get repair_settingsHint =>
      '当有人缺少您收到的照片、语音消息或 TREX 的一部分时，您的手机可以发给他们。离他们最近的手机先发送。';

  @override
  String get repair_offerTitle => '帮助他人收到其余部分？';

  @override
  String repair_offerBody(String channel) {
    return '照片、语音消息和 TREX 会分成小块在网络中传输。有时某一块会丢失，缺少它的人会点“请求补发”。\n\n$channel 中刚有人请求，而您的手机有他们缺少的部分。\n\n开启后，您的手机可以替他们发送这些部分。离他们最近的手机先发送，所以通常只有一部手机发送。\n\n这偶尔会占用您电台的一点发送时间。您可以随时在设置中更改。';
  }

  @override
  String get repair_notNow => '以后再说';

  @override
  String get repair_turnOn => '开启';

  @override
  String keyClash_strip(int count) {
    return '电台上有 $count 个联系人的公钥开头相同';
  }

  @override
  String get keyClash_title => '电台上的公钥冲突';

  @override
  String get keyClash_risk => '标准私信可能发给错误的联系人，或显示在错误的聊天中';

  @override
  String keyClash_messaged(String when) {
    return '上次发消息：$when';
  }

  @override
  String get keyClash_neverMessaged => '从未发过消息';

  @override
  String get keyClash_removeOthers => '从电台移除其他联系人';

  @override
  String keyClash_removeConfirm(String names) {
    return '要从电台移除 $names 吗？与他们的聊天也会被删除。';
  }

  @override
  String keyClash_with(String names) {
    return '与 $names 公钥冲突';
  }

  @override
  String get gif_cantLoad => '无法加载 GIF\n点按重试';

  @override
  String get gif_tapToLoad => '点按加载 GIF';

  @override
  String get contacts_clockCorrected => '发送者的时钟不准 — 显示接收时间';

  @override
  String get appSettings_privacy => '隐私';

  @override
  String get appSettings_termsOfUse => '使用条款';

  @override
  String get appSettings_noBlocked => '没有已屏蔽的用户。长按一条消息即可屏蔽或举报发送者。';

  @override
  String get appSettings_blockedContact => '已屏蔽的联系人';

  @override
  String get appSettings_blockedChannelSender => '已屏蔽的频道发送者';

  @override
  String get appSettings_unblock => '取消屏蔽';

  @override
  String get appSettings_connection => '连接';

  @override
  String get appSettings_autoConnect => '启动时自动连接';

  @override
  String get appSettings_autoConnectSubtitle =>
      '打开应用时自动连接上次使用的蓝牙设备。要选择其他设备，请从菜单断开连接。';

  @override
  String get appSettings_autoFavorite => '聊天时自动设为收藏';

  @override
  String get appSettings_autoFavoriteSubtitle =>
      '开始聊天时自动将联系人设为收藏。电台可能会覆盖未收藏的联系人，建议保持开启。';

  @override
  String get appSettings_autoFavoriteOn => '已开启自动收藏';

  @override
  String get appSettings_autoFavoriteOff => '已关闭自动收藏';

  @override
  String get appSettings_inlineGifs => '聊天内 GIF';

  @override
  String get appSettings_inlineGifsSubtitle => '在聊天中将 Giphy 链接显示为动态 GIF';

  @override
  String get appSettings_gifsAsLinks => '以链接发送 GIF';

  @override
  String get appSettings_gifsAsLinksSubtitle =>
      '发送 Giphy https 链接而不是 g: 代码。使用无法识别 g: 代码的应用的人可以点按链接查看 GIF。';

  @override
  String get signal_wait => '请稍候';

  @override
  String notification_reacted(String emoji) {
    return '回应了 $emoji';
  }

  @override
  String get notification_sentGif => '发送了一个 GIF';

  @override
  String get notification_sentDrawing => '发送了一幅绘图';

  @override
  String get background_title => 'MeshTrax 正在运行';

  @override
  String get background_text => '正在保持电台连接';

  @override
  String get background_channelName => 'MeshTrax 后台';

  @override
  String get background_channelDescription => '让 MeshTrax 在后台保持运行。';

  @override
  String get discoveredContacts_deleteSubtitle => '从此设备移除已发现的联系人。';

  @override
  String get discoveredContacts_includeRepeaters => '包括转发节点';

  @override
  String discoveredContacts_olderThan(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '超过 $days 天',
    );
    return '$_temp0';
  }

  @override
  String discoveredContacts_deletedOlderThan(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '已删除超过 $days 天的已发现联系人。',
    );
    return '$_temp0';
  }

  @override
  String get discoveredContacts_all => '所有已发现的联系人';

  @override
  String get discoveredContacts_deletedAll => '已删除所有已发现的联系人。';

  @override
  String repeater_settingsFailedCount(int failed, int total, String first) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: '$total 项中有 $failed 项失败：$first',
    );
    return '$_temp0';
  }

  @override
  String chat_retryingCount(int attempt, int max) {
    return '正在重试 ($attempt/$max)';
  }

  @override
  String chat_via(String path) {
    return '经 $path';
  }

  @override
  String chat_unknownAuthor(String id) {
    return '未知 [$id]';
  }

  @override
  String get map_publicKeyPrefixHint => '例如 ab12';

  @override
  String get common_unknown => '未知';

  @override
  String get backup_abortedNotConnected => '备份已中止：电台未连接';

  @override
  String backup_abortedTimeout(String step) {
    return '备份已中止：$step未能及时完成';
  }

  @override
  String get backup_stepChannelSync => '频道同步';

  @override
  String get backup_stepContactSync => '联系人同步';

  @override
  String get backup_stepFullContactSync => '完整联系人同步';

  @override
  String get restore_identityNotAccepted => '电台的身份密钥未被接受';

  @override
  String restore_notAccepted(String what) {
    return '$what未被接受';
  }

  @override
  String restore_commandNotAccepted(String command) {
    return '命令“$command”未被接受';
  }

  @override
  String restore_commandNoReply(String command) {
    return '命令“$command”没有回应';
  }

  @override
  String restore_channelNotAccepted(String name) {
    return '频道“$name”未被接受';
  }

  @override
  String restore_channelSlotNotAccepted(int slot) {
    return '频道槽位 $slot 未被接受';
  }

  @override
  String restore_channelSlotNotCleared(int slot) {
    return '频道槽位 $slot 未被清空';
  }

  @override
  String restore_contactNotAccepted(String name) {
    return '联系人“$name”未被接受';
  }

  @override
  String get restore_identityNotConfirmed => '电台未能及时确认恢复的身份';

  @override
  String get restore_contactsStillSyncing => '恢复完成时，联系人列表仍在同步';

  @override
  String channelHealth_noName(int slot) {
    return '槽位 $slot 有密钥但没有名称。';
  }

  @override
  String channelHealth_duplicate(String slots, String name) {
    return '重复的频道：槽位 $slots 使用同一个密钥（$name）。请删除多余的槽位。';
  }

  @override
  String channelHealth_sharedHash(String names) {
    return '频道 $names 的空中哈希相同——消息仍能送达，但解码会更慢，且在旁听者看来流量完全一样。';
  }

  @override
  String get restore_whyNotInBackup => '备份中没有';

  @override
  String get restore_whyUnsupported => '此电台的固件不支持';

  @override
  String get restore_whyOnOffOnly => '此电台只能整体开启或关闭，而备份只允许部分类型';

  @override
  String get restore_whyNoWifi => '此电台没有 Wi‑Fi';

  @override
  String restore_settingNote(String what, String why) {
    return '$what（$why）';
  }

  @override
  String get restore_repeatTurnedOff => '已关闭客户端转发：备份中的频率不允许转发';

  @override
  String get restore_wifiPasswordNote =>
      'Wi‑Fi 密码（备份从不保存它：请在 Wi‑Fi 设置中输入，然后重启电台）';

  @override
  String get restore_labelRadioSettings => '无线电设置';

  @override
  String get restore_labelTxPower => '发射功率';

  @override
  String get restore_labelPathHashSize => '路径哈希大小';

  @override
  String get restore_labelTelemetryAdvert => '遥测和广播设置';

  @override
  String get restore_labelAutoAddSettings => '自动添加联系人设置';

  @override
  String get restore_labelFloodScope => '默认泛洪范围';

  @override
  String get restore_labelTuning => '调优设置';

  @override
  String restore_labelSetting(String key) {
    return '设置 $key';
  }

  @override
  String get restore_labelClientRepeat => '客户端转发';

  @override
  String get restore_labelTelemetrySharing => '遥测共享';

  @override
  String get restore_labelAutoAdd => '自动添加联系人';

  @override
  String get restore_labelAutoAddHops => '自动添加跳数限制';

  @override
  String restore_labelRadioSettingsNamed(String names) {
    return '无线电设置 $names';
  }

  @override
  String get restore_labelCliSettings => '命令行设置';

  @override
  String get restore_labelWifi => 'Wi‑Fi';

  @override
  String get backup_notSavedTelemetry => '遥测共享';

  @override
  String get backup_notSavedAdvertLocation => '广播中的位置';

  @override
  String get backup_notSavedMultiAcks => '多重确认';

  @override
  String get backup_notSavedAutoAdd => '自动添加联系人';

  @override
  String get backup_notSavedAutoAddHops => '自动添加跳数限制';

  @override
  String get backup_notSavedClientRepeat => '客户端转发';

  @override
  String get backup_notSavedPathHash => '路径哈希大小';

  @override
  String get backup_notSavedFloodScope => '默认泛洪范围';

  @override
  String get backup_notSavedTuning => '调优';

  @override
  String get backup_notSavedCli => '命令行设置';

  @override
  String get settings_infoFirmwareVersion => '固件版本';

  @override
  String get settings_infoProtocolVersion => '协议版本';

  @override
  String get settings_infoTransportType => '连接方式';

  @override
  String get settings_infoCurrentTxPower => '当前发射功率';

  @override
  String get settings_infoMaxTxPower => '最大发射功率';

  @override
  String get settings_infoFrequency => '频率';

  @override
  String get settings_infoSpreadingFactor => '扩频因子（SF）';

  @override
  String get settings_infoCodingRate => '编码率（CR）';

  @override
  String get settings_pathHashSize => '路径哈希大小';

  @override
  String get settings_pathHashSizeSubtitle => '设置路径哈希大小（1-2 字节）';

  @override
  String get settings_forgetRoutes => '忘记所有路由';

  @override
  String get settings_forgetRoutesSubtitle =>
      '按当前路径哈希大小重新学习每条路由。发给每个联系人的下一条消息会泛洪一次。';

  @override
  String get settings_purgeContacts => '清除联系人';

  @override
  String get settings_purgeContactsSubtitle => '从设备中删除非收藏联系人';

  @override
  String get settings_backUp => '备份此电台';

  @override
  String get settings_backUpSubtitle => '将电台的身份、设置、频道、联系人以及应用设置保存到文件';

  @override
  String get settings_restore => '恢复此电台';

  @override
  String get settings_restoreSubtitle => '从备份文件设置电台';

  @override
  String get settings_noLearnedRoutes => '电台中没有已学习的路由。';

  @override
  String settings_forgetRoutesConfirm(int routes, int bytes) {
    String _temp0 = intl.Intl.pluralLogic(
      routes,
      locale: localeName,
      other: '电台保存着 $routes 条已学习的路由',
    );
    String _temp1 = intl.Intl.pluralLogic(
      bytes,
      locale: localeName,
      other: '$bytes 字节',
    );
    return '$_temp0，每条都保持学习时的哈希大小。忘记后，发给每个联系人的下一条消息会泛洪一次，并以 $_temp1重新学习路由。';
  }

  @override
  String get settings_forget => '忘记';

  @override
  String get settings_forgettingRoutes => '正在忘记路由…';

  @override
  String settings_forgotRoutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已忘记 $count 条路由。',
    );
    return '$_temp0';
  }

  @override
  String get settings_pathHashSizeHelp =>
      '选择每跳的字节数。哈希越大，冲突越少，但最大跳数也越少（1 字节 ≈ 64 跳，2 字节 ≈ 32 跳）。';

  @override
  String settings_pathHashBytes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 字节',
    );
    return '$_temp0';
  }

  @override
  String get settings_pathHashSizeUpdated => '路径哈希大小已更新。';

  @override
  String get settings_purgeContactsConfirm => '这会从设备内存中删除联系人。除非有备份，否则无法撤销。';

  @override
  String get settings_purgeIncludeFavorites => '包括收藏';

  @override
  String get settings_purgeIncludeFavoritesSubtitle => '勾选后，加星标的联系人也会被删除。';

  @override
  String get settings_purge => '清除';

  @override
  String get settings_backUpConfirmTitle => '要备份此电台吗？';

  @override
  String get settings_backUpConfirm =>
      '备份会保存电台的身份、名称、无线电设置、频道和联系人，以及本应用的设置。\n\n文件中包含电台的私钥、频道密钥和已保存的中继器密码。任何拿到文件的人都能读取你的消息并以此电台的身份发送，请妥善保管。\n\n只保存此电台固件报告的设置。只存在于电台自身屏幕上的设置（如蜂鸣器）不包括在内。';

  @override
  String get settings_backUpAction => '备份';

  @override
  String get settings_backupReadingSettings => '正在读取无线电设置...';

  @override
  String get settings_backingUp => '正在备份';

  @override
  String settings_backupReadingContact(int done, int total) {
    return '正在读取联系人 $done/$total...';
  }

  @override
  String settings_backupFailed(String error) {
    return '备份失败：$error';
  }

  @override
  String settings_backupSavedTo(String path) {
    return '备份已保存到：$path';
  }

  @override
  String get settings_backupUnknownFirmware => '未知版本';

  @override
  String get settings_backupSavedNoKey => '备份已保存，但不含身份密钥';

  @override
  String get settings_backupSaved => '备份已保存';

  @override
  String get settings_backupNoKeyExplained =>
      '此电台的固件不允许导出身份密钥。恢复此备份会让电台使用新身份，你的联系人需要先收到它的信号，才能给它发消息。';

  @override
  String settings_backupNotSaved(String firmware, String settings) {
    return '此电台的固件（$firmware）不报告以下设置，因此未保存：$settings。恢复此备份时，电台上的这些设置保持不变。';
  }

  @override
  String get settings_backupParseFailed => '无法解析备份数据。请确认这是有效的 MeshTrax 备份文件。';

  @override
  String settings_restoringContacts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '正在恢复 $count 个联系人...',
    );
    return '$_temp0';
  }

  @override
  String get settings_contactsRestored => '联系人已成功恢复。';

  @override
  String get settings_restoreConfirmTitle => '要恢复此电台吗？';

  @override
  String settings_restoreBackupOf(String name, int contacts, int channels) {
    String _temp0 = intl.Intl.pluralLogic(
      contacts,
      locale: localeName,
      other: '$contacts 个联系人',
    );
    String _temp1 = intl.Intl.pluralLogic(
      channels,
      locale: localeName,
      other: '$channels 个频道',
    );
    return '“$name”的备份，包含 $_temp0和 $_temp1。';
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
      other: '$contacts 个联系人',
    );
    String _temp1 = intl.Intl.pluralLogic(
      channels,
      locale: localeName,
      other: '$channels 个频道',
    );
    return '“$name”的备份，创建于 $made，包含 $_temp0和 $_temp1。';
  }

  @override
  String get settings_restoreReplaces =>
      '这会替换所连接电台上的一切——身份、名称、无线电设置、频道和联系人。此操作无法撤销。';

  @override
  String get settings_restoreReplacesOrApp =>
      '这会替换所连接电台上的一切——身份、名称、无线电设置、频道和联系人。你也可以用备份中的设置覆盖本应用的设置。此操作无法撤销。';

  @override
  String get settings_restoreNoIdentity => '此备份没有身份密钥，因此电台保留当前身份。';

  @override
  String settings_restoreNewerFirmware(String backup, String radio) {
    return '此备份来自固件（$backup）比本电台（$radio）更新的电台。本电台没有的设置保持不变。';
  }

  @override
  String get settings_restoreRadioOnly => '仅电台';

  @override
  String get settings_restoreRadioAndApp => '电台 + 应用设置';

  @override
  String get settings_restoreAction => '恢复';

  @override
  String get settings_restoreStarting => '正在开始...';

  @override
  String get settings_restoring => '正在恢复';

  @override
  String get settings_restoreStepIdentity => '正在恢复身份...';

  @override
  String settings_restoreStepSettings(int done, int total) {
    return '正在写入设置（$done/$total）...';
  }

  @override
  String settings_restoreStepChannels(int done, int total) {
    return '正在写入频道（$done/$total）...';
  }

  @override
  String settings_restoreStepRemoveContacts(int done, int total) {
    return '正在删除备份中没有的联系人（$done/$total）...';
  }

  @override
  String settings_restoreStepContacts(int done, int total) {
    return '正在写入联系人（$done/$total）...';
  }

  @override
  String get settings_restoreStepResync => '正在重新读取电台...';

  @override
  String settings_restoreFailed(String error) {
    return '恢复失败：$error';
  }

  @override
  String settings_restoreSummaryCounts(int contacts, int channels) {
    String _temp0 = intl.Intl.pluralLogic(
      contacts,
      locale: localeName,
      other: '$contacts 个联系人',
    );
    String _temp1 = intl.Intl.pluralLogic(
      channels,
      locale: localeName,
      other: '$channels 个频道',
    );
    return '已恢复 $_temp0和 $_temp1。';
  }

  @override
  String get settings_restoreIdentityRestored =>
      '电台现在使用备份中的身份。如果原来的电台仍在使用，请只让其中一台开机。';

  @override
  String get settings_restoreIdentityUnsupported =>
      '此电台的固件不允许导入身份密钥，因此保留自己的身份。';

  @override
  String get settings_restoreIdentityMissing => '备份中没有身份密钥，因此电台保留自己的身份。';

  @override
  String settings_restoreContactsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已从电台删除 $count 个备份中没有的联系人。',
    );
    return '$_temp0';
  }

  @override
  String settings_restoreChannelsDropped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '有 $count 个频道无法放入此电台，已跳过。',
    );
    return '$_temp0';
  }

  @override
  String settings_restoreProblems(String list) {
    return '问题：\n$list';
  }

  @override
  String settings_restoreLeftUnchanged(String list) {
    return '保持不变：\n$list';
  }

  @override
  String get settings_restoreRestartApp => '重启应用以应用所有恢复的应用设置。';

  @override
  String get settings_restoreFinishedWithProblems => '恢复已完成，但有问题';

  @override
  String get settings_restoreComplete => '恢复完成';

  @override
  String get settings_restoreRestartRadio => '重启电台';

  @override
  String get settings_restoreDone => '完成';

  @override
  String get nearby_listening => '正在监听...';

  @override
  String get nearby_repeater => '中继';

  @override
  String get nearby_up => '↑ 上行';

  @override
  String get nearby_down => '↓ 下行';

  @override
  String get nearby_waiting => '正在等待回应...';

  @override
  String get nearby_noneHeard => '还没有听到中继。';

  @override
  String get nearby_asking => '正在询问能听到你的中继...';

  @override
  String nearby_answeredSoFar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '目前已有 $count 个中继回应...',
    );
    return '$_temp0';
  }

  @override
  String get nearby_tapDiscover => '点按 Discover，询问此刻哪些中继能听到你。';

  @override
  String nearby_noAnswer(String ago) {
    return '没有中继回应（$ago前）。中继每 2 分钟最多回应 4 次，请稍后再试。';
  }

  @override
  String nearby_answeredAgo(int count, String ago) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个中继已回应（$ago前）',
    );
    return '$_temp0';
  }

  @override
  String nearby_rowAnswered(String ago) {
    return '$ago前回应';
  }

  @override
  String nearby_rowHeard(String ago) {
    return '$ago前听到';
  }

  @override
  String nearby_shareCode(int count, String code) {
    return '$count 个共用 $code';
  }

  @override
  String nearby_nearest(String distance) {
    return '最近的 $distance';
  }

  @override
  String get nearby_noPosition => '无位置';

  @override
  String get nearby_notInContacts => '不在联系人中';

  @override
  String nearby_ambiguous(int count) {
    return '$count 个联系人共用此代码，无法判断是哪一个';
  }

  @override
  String get nearby_codeOnly => '只知道它的代码——用 Discover 后再登录';

  @override
  String contacts_autoAdded(String name) {
    return '已自动将 $name 添加到联系人。';
  }

  @override
  String contacts_couldNotSave(String name) {
    return '无法将 $name 保存到联系人。';
  }

  @override
  String get qr_cameraNotSupported => '不支持相机。\n请使用图库按钮。';

  @override
  String get qr_cameraPermissionDenied => '相机权限被拒绝。\n请在设置中允许访问相机。';

  @override
  String get qr_cameraUnsupportedDevice => '此设备不支持相机。';

  @override
  String qr_cameraFailed(String details) {
    return '无法启动相机。\n$details';
  }

  @override
  String get map_failedToLoad => '无法加载地图。';

  @override
  String get offlineMaps_startFailed => '无法开始下载';

  @override
  String get offlineMaps_restartFailed => '无法继续下载';

  @override
  String get offlineMaps_installFailed => '无法安装地图';

  @override
  String get offlineMaps_copyDriveRemoved => '驱动器已被移除';

  @override
  String get terms_title => '社区准则';

  @override
  String get terms_body =>
      'MeshTrax 让你通过去中心化的 LoRa 网状网络收发消息。继续即表示你同意我们的使用条款：\n\n• 不得发布令人反感、辱骂、骚扰或违法的内容。\n• 对此类内容和行为零容忍。\n• 你可以在任何消息上举报内容并屏蔽用户。\n\n内容在设备之间直接传递；开发者不托管也不控制这些内容，但会处理举报。完整条款见“设置 → 隐私”。';

  @override
  String get terms_decline => '拒绝';

  @override
  String get terms_agree => '同意';

  @override
  String get report_noEmailApp => '没有可用于发送举报的电子邮件应用。';

  @override
  String get offlineMaps_fileMissing => '找不到已下载的文件';

  @override
  String get offlineMaps_checkFailed => '文件未通过检查';

  @override
  String get offlineMaps_notOnDrive => '驱动器上没有此文件';

  @override
  String get offlineMaps_copyFailed => '无法从驱动器复制';

  @override
  String get offlineMaps_couldNotCheck => '无法检查已下载的文件';

  @override
  String get offlineMaps_noConnection => '无法连接到服务器';

  @override
  String get offlineMaps_storageOrNetworkError => '存储或网络错误';

  @override
  String get offlineMaps_badAddress => '下载地址无效';

  @override
  String get offlineMaps_resumeFailed => '无法从中断处继续下载';

  @override
  String get offlineMaps_unknownError => '未知错误';

  @override
  String get offlineMaps_fileInstallFailed => '无法安装已下载的文件';

  @override
  String get healthRule_radioNameTitle => '电台仍在使用默认名称';

  @override
  String get healthRule_radioNameWhy => '你的电台仍在使用默认名称，也就是一串字母和数字，别人无法知道你是谁。';

  @override
  String get healthRule_radioFrequencyTitle => '电台未使用地区预设';

  @override
  String get healthRule_radioFrequencyWhy =>
      '电台的设置与应用中的任何地区预设都不匹配。如果你所在的本地网络使用某个预设，你可能听不到它，它也可能听不到你。';

  @override
  String get healthRule_radioFactorySettingsTitle => '电台仍在使用出厂频率';

  @override
  String get healthRule_radioFactorySettingsWhy =>
      '在欧盟、英国和瑞士以外，请选择你所在地区的预设，这样才能听到本地网络，也能被它听到。如果这已经与你的本地网络一致，请点按“不再显示”。';

  @override
  String get healthRule_radioPositionTitle => '电台没有位置';

  @override
  String get healthRule_radioGpsTitle => 'GPS 已关闭';

  @override
  String get healthRule_radioGpsFix => '打开 GPS。';

  @override
  String get healthRule_radioAutoAddUsersTitle => '自动添加用户已关闭';

  @override
  String get healthRule_radioAutoAddUsersWhy =>
      '你听到的人不会保存到电台中，而电台只能读取已保存联系人的私信。新的人在你添加之前无法联系到你。';

  @override
  String get healthRule_radioAutoAddUsersFix => '打开自动添加用户。';

  @override
  String get healthRule_radioAutoAddRepeatersTitle => '自动添加转发节点已开启';

  @override
  String get healthRule_radioAutoAddRepeatersWhy =>
      '每听到一个转发节点，都会占用电台有限的联系人列表中的一个位置，留给人的位置就更少了。应用仍会列出它听到的转发节点，需要时你可以添加。';

  @override
  String get healthRule_radioAutoAddRepeatersFix => '关闭自动添加转发节点。';

  @override
  String get healthRule_radioAutoAddRoomsTitle => '自动添加房间服务器已开启';

  @override
  String get healthRule_radioAutoAddRoomsWhy =>
      '每听到一个房间服务器，都会占用电台有限的联系人列表中的一个位置，留给人的位置就更少了。应用仍会列出它听到的房间服务器，你可以只添加自己用的。';

  @override
  String get healthRule_radioAutoAddRoomsFix => '关闭自动添加房间服务器。';

  @override
  String get healthRule_radioAutoAddSensorsTitle => '自动添加传感器已开启';

  @override
  String get healthRule_radioAutoAddSensorsWhy =>
      '每听到一个传感器，都会占用电台有限的联系人列表中的一个位置，留给人的位置就更少了。应用仍会列出它听到的传感器，你可以只添加自己用的。';

  @override
  String get healthRule_radioAutoAddSensorsFix => '关闭自动添加传感器。';

  @override
  String get healthRule_radioAutoAddOverwriteOldestTitle => '覆盖最旧联系人已关闭';

  @override
  String get healthRule_radioAutoAddOverwriteOldestWhy =>
      '联系人列表满了以后，新联系人不会被保存。此设置会替换最旧的非收藏联系人来腾出位置。被替换的联系人在其消息读完后会从你的聊天中消失，但消息会保留。回复后它会被重新添加。';

  @override
  String get healthRule_radioAutoAddOverwriteOldestFix => '打开覆盖最旧联系人。';

  @override
  String get healthRule_radioClientRepeatTitle => '此电台正在转发其他人的流量';

  @override
  String get healthRule_radioClientRepeatWhy =>
      '客户端转发已开启。连接手机的电台进行转发，会给网络增加噪声，也会更快耗电。';

  @override
  String get healthRule_radioPathHashWidthTitle => '电台使用 1 字节转发节点代码';

  @override
  String get healthRule_radioPathHashWidthWhy =>
      '因为太多转发节点共用同一个 1 字节代码，Pathfinder 无法从中学习，所以无法正常工作。请改用 2 字节代码。固件早于 1.14 的转发节点不会转发这种代码。';

  @override
  String get healthRule_radioPathHashWidthFix => '将此电台改为 2 字节转发节点代码。';

  @override
  String healthRule_radioFirmwareTitle(String version) {
    return '电台固件早于 $version';
  }

  @override
  String get healthRule_radioFirmwareWhy =>
      '新固件修复了错误，并增加了本应用可以使用的功能。更新需要一台装有 Chrome 或 Edge 的电脑。';

  @override
  String get healthRule_firmwareFlasher => '打开固件刷写工具';

  @override
  String get healthRule_radioTraxFirmwareTitle => '此电台无法转发，因此 TRAX 模式无法使用';

  @override
  String get healthRule_radioTraxFirmwareWhy =>
      'TRAX 模式需要电台为小组转发，这需要 1.13 或更新的固件。野外没有网络可以更新，请在出发前更新。';

  @override
  String get healthRule_radioClockTitle => '电台时钟偏差很大';

  @override
  String get healthRule_radioClockWhy =>
      '电台会在自己的广播和最后一次听到每个联系人的时间上使用自己的时间。时钟偏差很大时，其他电台可能会为你显示错误的时间，还可能忽略你的广播。';

  @override
  String get healthRule_radioClockFix => '按此设备设置电台时钟。';

  @override
  String get healthRule_radioClockAhead => '电台时钟比此设备快。固件不会把时钟往回调，所以应用无法修复这一点。';

  @override
  String get healthRule_radioContactsFullTitle => '联系人表快满了';

  @override
  String get healthRule_radioContactsFullWhy =>
      '电台的联系人列表满了以后，除非覆盖最旧的非收藏联系人，否则无法添加任何新的人。';

  @override
  String get healthRule_radioStorageFullTitle => '电台存储空间快满了';

  @override
  String get healthRule_radioStorageFullWhy =>
      '电台把联系人和设置保存在一块很小的闪存中。存满后，保存可能会失败。';

  @override
  String get healthRule_radioBatteryLowTitle => '电台电量低';

  @override
  String get healthRule_radioChannelsTitle => '频道槽位需要处理';

  @override
  String get healthRule_radioChannelsWhy =>
      '有两个槽位使用同一个密钥、有密钥的槽位没有名称，或者两个频道在空中看起来一样。详情列在下方。';

  @override
  String get healthRule_radioSecondAppTitle => '似乎有另一个应用正在使用此电台';

  @override
  String get healthRule_radioSecondAppWhy =>
      '消息和设置可能会混乱。请关闭另一个应用。此警告会一直显示，直到你重新连接。';

  @override
  String get healthRule_regionsNoPlainNearbyTitle => '附近的转发节点只转发带区域的消息';

  @override
  String get healthRule_regionsNoPlainNearbyWhy =>
      '最近回应你的 Discover 的转发节点不会转发没有区域的消息，例如 Public 中的消息。请把你的频道放到它们承载的区域中：设置 → 区域里列出了这些区域。';

  @override
  String get healthRule_regionsChannelNotCarriedTitle => '频道的区域在附近没有转发';

  @override
  String get healthRule_regionsChannelNotCarriedWhy =>
      '最近回应你的 Discover 的转发节点都不承载这些区域，因此这些频道的消息只能传到范围内的电台。';

  @override
  String get healthRule_appMapWifiOnlyTitle => '允许使用移动数据下载';

  @override
  String get healthRule_appMapWifiOnlyFix => '仅通过 Wi-Fi 下载。';

  @override
  String get healthRule_appMapThemeTitle => '地图主题';

  @override
  String get healthRule_appMapThemeFix => '使用浅色地图主题。';

  @override
  String get healthRule_appNotificationsOffTitle => '通知已关闭';

  @override
  String get healthRule_appNotificationsOffWhy => '除非应用处于打开状态，否则你不会知道有新消息。';

  @override
  String get healthRule_appNotificationsOffFix => '打开通知。';

  @override
  String get healthRule_appNotificationsBlockedTitle => '此设备正在阻止通知';

  @override
  String get healthRule_appNotificationsBlockedWhy =>
      'MeshTrax 中的通知已开启，但此设备没有允许全部通知，因此部分或全部通知不会显示。';

  @override
  String get healthRule_appSosDndTitle => 'SOS 警报无法穿透勿扰模式';

  @override
  String get healthRule_appSosDndWhy =>
      '如果小组中有人在夜里发送 SOS，而这部手机处于勿扰模式，手机会让它保持静音，甚至根本不显示，所以不会把你叫醒。请允许 SOS 警报覆盖勿扰模式。';

  @override
  String get healthRule_appSosAlarmVolumeTitle => '闹钟音量已关闭或过低';

  @override
  String get healthRule_appSosAlarmVolumeWhy =>
      'SOS 警报使用这部手机的闹钟音量响铃，也就是闹钟所用的音量，而不是铃声或媒体音量。如果它已关闭或过低，夜里的 SOS 可能叫不醒你。';

  @override
  String get healthRule_appNotifyDmTitle => '私信通知已关闭';

  @override
  String get healthRule_appNotifyDmWhy => '除非应用处于打开状态，否则你不会知道有人给你发了私信。';

  @override
  String get healthRule_appNotifyDmFix => '打开私信通知。';

  @override
  String get healthRule_appNotifyChannelTitle => '频道消息通知已关闭';

  @override
  String get healthRule_appNotifyChannelWhy =>
      '除非应用处于打开状态，否则你不会知道频道中有新消息。如果某个频道太热闹，请改为将该频道静音。';

  @override
  String get healthRule_appNotifyChannelFix => '打开频道消息通知。';

  @override
  String get healthRule_appNotifyMentionTitle => '提及通知已关闭';

  @override
  String get healthRule_appNotifyMentionWhy =>
      '有人提及你或回复你时，你不会知道。打开后，即使在已静音的频道中你也会收到通知。';

  @override
  String get healthRule_appNotifyMentionFix => '打开提及通知。';

  @override
  String get healthRule_appNotifyAdvertTitle => '广播通知已开启';

  @override
  String get healthRule_appNotifyAdvertWhy =>
      '每听到一个新的电台或转发节点，你都会收到通知，在繁忙的网络中很快就会积累很多。';

  @override
  String get healthRule_appNotifyAdvertFix => '关闭广播通知。';

  @override
  String get healthRule_appNotifyPublicChannelTitle => 'Public 频道正在向你发送通知';

  @override
  String get healthRule_appNotifyPublicChannelWhy =>
      '网络中的任何人都可以在 Public 发帖，所以它可能经常通知你。将它静音，并保持提及通知开启：有人在跟你说话或谈论你时，你仍然会知道。';

  @override
  String get healthRule_appNotifyPublicChannelFix => '将 Public 频道静音。';

  @override
  String get healthRule_appMessageTracingTitle => '消息追踪已关闭';

  @override
  String get healthRule_appMessageTracingFix => '打开消息追踪。';

  @override
  String get healthRule_appDmRetriesTitle => '私信的尝试次数太少';

  @override
  String get healthRule_appDmRetriesWhy =>
      '尝试次数少于 4 次时，私信会先按路由尝试一次，然后应用就会向整个网络泛洪。设为 4 或 5 次时，如果应用有可尝试的路由，私信可以先按路由进行第二次尝试，因此会有更多消息无需泛洪即可送达。如果没有，额外的尝试会泛洪。';

  @override
  String get healthRule_appDmRetriesFix => '将私信尝试次数设为 4 次。';

  @override
  String get healthRule_appChannelRetriesTitle => '频道消息重试';

  @override
  String get healthRule_appChannelRetriesFix => '将频道消息重试次数设为 1 次。';

  @override
  String get healthRule_appChannelRetriesObserversTitle => '给未被听到的频道消息更多尝试';

  @override
  String get healthRule_appChannelRetriesObserversWhy =>
      '当你的电台没有听到任何转发节点转发某条频道消息时，MeshTrax 最多会再发送一次。开启“通过观测站确认发送”后，它会先询问观测站服务器，并且从不重发观测站已听到的消息，因此额外的尝试只会用于真正没有发出去的消息。“修复”会把频道重试次数设为 2 次。';

  @override
  String get healthRule_appChannelRetriesObserversFix => '将频道消息重试次数设为 2 次。';

  @override
  String get healthRule_appAutoFavoriteTitle => '新聊天不会设为收藏';

  @override
  String get healthRule_appAutoFavoriteWhy =>
      '联系人列表满了以后，电台可能会覆盖非收藏的联系人。开始聊天时把对方设为收藏，就能让他们留在电台上。';

  @override
  String get healthRule_appAutoFavoriteFix => '自动将新聊天设为收藏。';

  @override
  String get healthRule_appJumpToOldestUnreadTitle => '聊天会在最新消息处打开';

  @override
  String get healthRule_appJumpToOldestUnreadWhy =>
      '有未读消息的聊天会在最新的一条处打开，因此你可能错过之前的消息。跳转到最早的未读消息后，会从你尚未读过的第一条开始。';

  @override
  String get healthRule_appJumpToOldestUnreadFix => '打开跳转到最早的未读消息。';

  @override
  String get healthRule_appSenderNameColorsTitle => '频道中的发送者名称都是同一种颜色';

  @override
  String get healthRule_appSenderNameColorsWhy =>
      '给每个发送者分配自己的颜色，能让你在热闹的频道里更容易看出谁说了什么。';

  @override
  String get healthRule_appSenderNameColorsFix => '打开彩色发送者名称。';

  @override
  String get healthRule_appTextFormattingTitle => '文本格式已关闭';

  @override
  String get healthRule_appTextFormattingWhy =>
      '消息会显示原始字符，例如 **粗体**，而不是它们所代表的格式。';

  @override
  String get healthRule_appTextFormattingFix => '打开文本格式。';

  @override
  String get healthRule_appAutoConnectTitle => '自动连接上次的电台已关闭';

  @override
  String get healthRule_appAutoConnectFix => '打开自动连接上次的电台。';

  @override
  String get healthRule_appIncrementalSyncTitle => '每次连接都会完整下载联系人';

  @override
  String get healthRule_appIncrementalSyncWhy =>
      '应用每次连接时都会下载你的完整联系人列表，联系人有几百个时可能需要 25 秒。增量同步只请求变化的部分，所以重新连接会快得多。';

  @override
  String get healthRule_appIncrementalSyncFix => '打开增量同步联系人。';

  @override
  String get healthRule_appPathfinderTitle => 'Pathfinder 已关闭';

  @override
  String get healthRule_appPathfinderWhy =>
      '你的电台为每个联系人只记住一条路由，这条路由失败时就会向整个网络泛洪。Pathfinder 会从电台听到的所有内容中学习路由，先尝试最好的路由，只把泛洪作为最后手段。它需要监听几个小时才能发挥作用，在学会某条路由之前，发给该联系人的消息会泛洪。';

  @override
  String get healthRule_appPathfinderFix => '打开 Pathfinder。';

  @override
  String get healthRule_appDebugLogTitle => '应用调试日志已开启';

  @override
  String get healthRule_appDebugLogWhy =>
      '调试日志在内存和文件中最多保存 20,000 行。除非你在排查问题，否则请将其关闭。';

  @override
  String get healthRule_appDebugLogFix => '关闭调试日志。';

  @override
  String get healthRule_appBatterySleepTitle => '你的手机可能会让 MeshTrax 休眠';

  @override
  String get healthRule_appBatterySleepWhy =>
      '这部手机可能会为了省电而停止后台应用，从而断开与电台的连接。屏幕关闭时，消息可能会停止送达。';
}
