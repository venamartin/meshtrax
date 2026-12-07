import 'package:traxdtp/traxdtp.dart';

// The photo's times, as MeshTrax has them today.
const DtpRules rules = DtpRules(
  window: Duration(minutes: 20),
  askWithin: Duration(hours: 24),
  keepFor: Duration(hours: 24, minutes: 20),
  askSilence: Duration(minutes: 3),
  askRest: Duration(minutes: 2),
  askWaitLeast: Duration(seconds: 5),
  askWaitMost: Duration(seconds: 30),
  askGather: Duration(seconds: 10),
  askRounds: 6,
);
