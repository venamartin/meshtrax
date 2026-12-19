/// Data transfer for MeshTrax ("data transfer protocol"): a thing of any
/// MeshTrax kind sent over the mesh as packets, put together again, one lost
/// packet rebuilt from the repair packet, the rest asked for. Pure Dart: it
/// sends, receives and times nothing. The app hands the packets to the radio,
/// feeds the ones it receives to a [DtpReassembler], and keeps the timers.
///
/// - [DtpLayout]: the packets of one kind, byte for byte.
/// - [DtpPackets]: one transfer being put together, and its bodies.
/// - [DtpReassembler]: the transfers coming in, by [DtpKey], for their
///   window.
/// - [DtpSent]: the sender's record of a transfer, and what it answers.
/// - [DtpRules]: the times, and when and what a receiver asks.
/// - [DtpRequest]: the body of an ask.
/// - [DtpRepairer]: answering another phone's ask in its sender's place,
///   with the area's [DtpRepairBudget].
/// - [DtpIdAllocator]: a sender's ids.
library;

export 'src/ids.dart';
export 'src/layout.dart';
export 'src/packets.dart';
export 'src/reassembler.dart';
export 'src/repair.dart';
export 'src/request.dart';
export 'src/rules.dart';
export 'src/sent.dart';
