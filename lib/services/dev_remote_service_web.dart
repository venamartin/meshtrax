import '../connector/meshcore_connector.dart';

/// The remote bench needs a TCP port, which a browser cannot open: on the
/// web it is never built in. See dev_remote_service.dart.
class DevRemoteService {
  DevRemoteService(this.connector);

  final MeshCoreConnector connector;

  static bool get builtIn => false;

  Future<void> start() async {}
}
