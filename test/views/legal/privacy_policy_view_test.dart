import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/legal_repository.dart';
import 'package:memories/views/app_router.dart';
import 'package:memories/views/legal/policy_markdown.dart';

import '../../view_models/legal/legal_fakes.dart';
import '../signed_in_app.dart';
import '../signed_out_app.dart';

void main() {
  testWidgets('sin sesión, /privacy muestra la versión y el texto', (
    tester,
  ) async {
    final app = await SignedOutApp.pump(tester);

    app.router.go(AppRoutes.privacy);
    await tester.pumpAndSettle();

    expect(app.location, AppRoutes.privacy);
    expect(find.text('Política de privacidad'), findsOneWidget);
    expect(find.text('Versión 2026-11-borrador'), findsOneWidget);
    expect(find.text('Política de privacidad de Memories'), findsOneWidget);
    expect(find.text('1. Quién es responsable'), findsOneWidget);
  });

  testWidgets('en PC el texto llega a 720 px (HU-06)', (tester) async {
    final app = await SignedOutApp.pump(tester);
    tester.view.physicalSize = const Size(1280, 800) * 3;

    app.router.go(AppRoutes.privacy);
    await tester.pumpAndSettle();

    expect(tester.getSize(find.byType(PolicyMarkdown)).width, 720);
  });

  testWidgets('con sesión se ve igual', (tester) async {
    final app = await SignedInApp.pump(tester);

    app.container.read(routerProvider).go(AppRoutes.privacy);
    await tester.pumpAndSettle();

    expect(app.location, AppRoutes.privacy);
    expect(find.text('Versión 2026-11-borrador'), findsOneWidget);
  });

  testWidgets('mientras carga se ve la rueda', (tester) async {
    final app = await SignedOutApp.pump(tester);
    final pending = Completer<PrivacyPolicy>();
    app.legal.onPrivacyPolicy = () => pending.future;

    app.router.go(AppRoutes.privacy);
    await tester.pump();
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    pending.complete(samplePolicy);
    await tester.pumpAndSettle();
    expect(find.text('Versión 2026-11-borrador'), findsOneWidget);
  });

  testWidgets('si falla dice que no pudo y Reintentar la vuelve a pedir', (
    tester,
  ) async {
    final app = await SignedOutApp.pump(tester);
    app.legal.onPrivacyPolicy = () async =>
        throw const ApiError(ApiErrorCode.network);

    app.router.go(AppRoutes.privacy);
    await tester.pumpAndSettle();

    expect(find.text('No pudimos cargar la política.'), findsOneWidget);
    app.legal.onPrivacyPolicy = () async => samplePolicy;
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(find.text('Versión 2026-11-borrador'), findsOneWidget);
    expect(app.legal.calls, 2);
  });

  testWidgets('abierta directo, la flecha lleva a Iniciar sesión', (
    tester,
  ) async {
    final app = await SignedOutApp.pump(tester);
    app.router.go(AppRoutes.privacy);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();

    expect(app.location, AppRoutes.login);
  });
}
