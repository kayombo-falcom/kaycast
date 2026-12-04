import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/api_constants.dart';

/// Tells a dead internet connection apart from a broken channel, by
/// reaching the server the channel list comes from.
class ConnectionChecker {
  const ConnectionChecker();

  Future<bool> isOnline() async {
    try {
      final socket = await Socket.connect(
          Uri.parse(ApiConstants.baseUrl).host, 443,
          timeout: const Duration(seconds: 3));
      socket.destroy();
      return true;
    } on SocketException {
      return false;
    }
  }
}

final connectionCheckerProvider =
    Provider<ConnectionChecker>((ref) => const ConnectionChecker());

/// Whether the internet is reachable, as last checked. While offline it
/// checks again every [recheckEvery], so the app recovers by itself.
class Connection extends Notifier<bool> {
  static const Duration recheckEvery = Duration(seconds: 10);

  Timer? _recheck;

  @override
  bool build() {
    ref.onDispose(() => _recheck?.cancel());
    return true;
  }

  Future<bool> check() async {
    _recheck?.cancel();
    final online = await ref.read(connectionCheckerProvider).isOnline();
    state = online;
    if (!online) _recheck = Timer(recheckEvery, check);
    return online;
  }
}

final connectionProvider = NotifierProvider<Connection, bool>(Connection.new);
