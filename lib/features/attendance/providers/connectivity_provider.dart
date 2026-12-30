import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

final connectivityProvider = StreamProvider<bool>((ref) async* {
  final connectivity = Connectivity();

  // App start cheyyumbol current network check cheyyum
  final initialResults = await connectivity.checkConnectivity();

  yield initialResults.any(
    (result) => result != ConnectivityResult.none,
  );

  // Pinne network changes monitor cheyyum
  await for (final results in connectivity.onConnectivityChanged) {
    yield results.any(
      (result) => result != ConnectivityResult.none,
    );
  }
});