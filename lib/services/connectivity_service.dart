import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  final Connectivity _connectivity = Connectivity();

  Future<bool> isOnline() async {
    final List<ConnectivityResult> result =
        await _connectivity.checkConnectivity();

    return !result.contains(ConnectivityResult.none);
  }
}