import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/legal_repository.dart';

/// Política de privacidad de la pantalla `/privacy` (HU-01). Se pide cada
/// vez que se abre: la versión puede cambiar (RN-50).
class PrivacyPolicyViewModel extends AsyncNotifier<PrivacyPolicy> {
  @override
  Future<PrivacyPolicy> build() =>
      ref.read(legalRepositoryProvider).privacyPolicy();

  /// Vuelve a pedirla después de un error (botón "Reintentar").
  void retry() => ref.invalidateSelf();
}

final privacyPolicyProvider =
    AsyncNotifierProvider.autoDispose<PrivacyPolicyViewModel, PrivacyPolicy>(
      PrivacyPolicyViewModel.new,
      // Sin reintentos solos: el reintento lo decide la persona.
      retry: (_, _) => null,
    );
