import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/descriptions_repository.dart';
import 'package:memories/view_models/albums/album_texts_view_model.dart';
import 'package:memories/view_models/auth/session_notifier.dart';

import '../../views/app_router_test.dart' show FakeSessionNotifier;
import 'texts_fakes.dart';

const albumId = 'a1';

void main() {
  late FakeDescriptionsRepository repository;

  ProviderContainer buildContainer([
    SessionStatus session = SessionStatus.signedIn,
  ]) {
    final container = ProviderContainer.test(
      overrides: [
        descriptionsRepositoryProvider.overrideWithValue(repository),
        sessionProvider.overrideWith(() => FakeSessionNotifier(session)),
      ],
    );
    container.listen(albumTextsProvider(albumId), (_, _) {});
    return container;
  }

  Future<TextList> loaded(ProviderContainer container) =>
      container.read(albumTextsProvider(albumId).future);

  AlbumTextsViewModel notifier(ProviderContainer container) =>
      container.read(albumTextsProvider(albumId).notifier);

  List<String> ids(ProviderContainer container) => [
    for (final text in container.read(albumTextsProvider(albumId)).value!.items)
      text.id,
  ];

  setUp(() => repository = FakeDescriptionsRepository());

  test('pide la primera página del álbum', () async {
    final list = await loaded(buildContainer());

    expect(list.items.map((text) => text.id), ['t2', 't1']);
    expect(list.hasMore, isFalse);
    expect(repository.listCalls, [(albumId, null)]);
  });

  test('sin sesión no pide nada', () async {
    final list = await loaded(buildContainer(SessionStatus.signedOut));

    expect(list.items, isEmpty);
    expect(repository.listCalls, isEmpty);
  });

  test('un error queda como AsyncError y reload vuelve a pedir', () async {
    repository.onList = (_) async => throw const ApiError(ApiErrorCode.network);
    final container = buildContainer();
    await expectLater(loaded(container), throwsA(isA<ApiError>()));

    repository.onList = (_) async =>
        DescriptionPage(items: [fakeText('t1')], nextCursor: null);
    notifier(container).reload();

    expect((await loaded(container)).items.single.id, 't1');
  });

  test('loadMore suma la página siguiente con el cursor', () async {
    repository.onList = (cursor) async => cursor == null
        ? DescriptionPage(items: [fakeText('t3')], nextCursor: 'c-1')
        : DescriptionPage(items: [fakeText('t2')], nextCursor: null);
    final container = buildContainer();
    await loaded(container);

    await notifier(container).loadMore();

    expect(ids(container), ['t3', 't2']);
    expect(repository.listCalls.last, (albumId, 'c-1'));
    expect(container.read(albumTextsProvider(albumId)).value!.hasMore, isFalse);
  });

  test('si loadMore falla, los de antes siguen', () async {
    repository.onList = (cursor) async => cursor == null
        ? DescriptionPage(items: [fakeText('t3')], nextCursor: 'c-1')
        : throw const ApiError(ApiErrorCode.network);
    final container = buildContainer();
    await loaded(container);

    await notifier(container).loadMore();

    final list = container.read(albumTextsProvider(albumId)).value!;
    expect(list.items.single.id, 't3');
    expect(list.loadMoreFailed, isTrue);
  });

  test('un segundo loadMore mientras carga no pide otra vez', () async {
    final next = Completer<DescriptionPage>();
    repository.onList = (cursor) async => cursor == null
        ? DescriptionPage(items: [fakeText('t3')], nextCursor: 'c-1')
        : next.future;
    final container = buildContainer();
    await loaded(container);

    final first = notifier(container).loadMore();
    await notifier(container).loadMore();
    next.complete(const DescriptionPage(items: [], nextCursor: null));
    await first;

    expect(repository.listCalls, hasLength(2));
  });

  test('added pone el texto primero', () async {
    final container = buildContainer();
    await loaded(container);

    notifier(container).added(fakeText('nuevo'));

    expect(ids(container), ['nuevo', 't2', 't1']);
  });

  test('replaced lo deja en su lugar con el texto nuevo', () async {
    final container = buildContainer();
    await loaded(container);

    notifier(container).replaced(fakeText('t1', text: 'Corregido'));

    final list = container.read(albumTextsProvider(albumId)).value!;
    expect(list.items.map((text) => text.id), ['t2', 't1']);
    expect(list.items.last.text, 'Corregido');
  });

  test('removed lo quita', () async {
    final container = buildContainer();
    await loaded(container);

    notifier(container).removed('t2');

    expect(ids(container), ['t1']);
  });
}
