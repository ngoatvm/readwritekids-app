import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../audio/audio_service.dart';
import '../network/api_client.dart';
import '../storage/local_store.dart';
import '../storage/token_storage.dart';

/// On-device persistence for learner data.
final localStoreProvider = Provider<LocalStore>((ref) => LocalStore());

/// Shared audio player. The learner controller keeps its muted flag in sync.
final audioServiceProvider = Provider<AudioService>((ref) {
  final audio = AudioService();
  ref.onDispose(audio.stop);
  return audio;
});

/// Session tokens in the platform keystore.
final tokenStorageProvider = Provider<TokenStorage>((ref) => TokenStorage());

/// Shared HTTP client. The auth controller wires up `onSessionExpired`.
final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(tokenStorage: ref.watch(tokenStorageProvider));
});
