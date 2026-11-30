// Dobles de legal compartidos por los tests (sin `main`).
import 'package:memories/repositories/legal_repository.dart';

/// Doble del repositorio: responde lo que el test indique y cuenta pedidos.
class FakeLegalRepository implements LegalRepository {
  Future<PrivacyPolicy> Function() onPrivacyPolicy = () async => samplePolicy;
  int calls = 0;

  @override
  Future<PrivacyPolicy> privacyPolicy() {
    calls++;
    return onPrivacyPolicy();
  }
}

const samplePolicy = PrivacyPolicy(
  version: '2026-11-borrador',
  text:
      '# Política de privacidad de Memories\n'
      '\n'
      'Memories es un espacio **privado**.\n'
      '\n'
      '## 1. Quién es responsable\n'
      '\n'
      '- **Tu cuenta:** nombre y correo.\n',
);
