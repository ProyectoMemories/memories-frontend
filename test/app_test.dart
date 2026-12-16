import 'dart:async';

import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/main.dart';
import 'package:memories/view_models/auth/session_notifier.dart';

import 'view_models/albums/photos_fakes.dart' show FakeImage;
import 'views/app_router_test.dart' show FakeSessionNotifier;

void main() {
  testWidgets('la app arranca y, sin sesión, muestra Iniciar sesión', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionProvider.overrideWith(
            () => FakeSessionNotifier(SessionStatus.signedOut),
          ),
        ],
        child: const MemoriesApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Pantalla "Iniciar sesión" del mockup.
    expect(find.text('Memories'), findsOneWidget);
    expect(find.text('Entrar'), findsOneWidget);
  });

  testWidgets('al cambiar la sesión se vacía la caché de imágenes (RNF-02)', (
    tester,
  ) async {
    final session = FakeSessionNotifier(SessionStatus.checking);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sessionProvider.overrideWith(() => session)],
        child: const MemoriesApp(),
      ),
    );
    final cache = PaintingBinding.instance.imageCache;
    final image = FakeImage('foto-de-la-cuenta-anterior');
    cache.putIfAbsent(
      image,
      () => OneFrameImageStreamCompleter(Completer<ImageInfo>().future),
    );
    expect(cache.containsKey(image), isTrue);

    session.emit(SessionStatus.signedOut);
    await tester.pumpAndSettle();

    expect(cache.containsKey(image), isFalse);
  });
}
