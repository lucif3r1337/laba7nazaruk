import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:trip_haven/models/trip_state.dart';
import 'package:trip_haven/router.dart';

Future<GoRouter> open(WidgetTester tester, String path) async {
  final session = Session();
  final data = TripState();
  final router = createRouter(session, data, initialLocation: path);
  addTearDown(() {
    router.dispose();
    session.dispose();
    data.dispose();
  });
  await tester.pumpWidget(MaterialApp.router(routerConfig: router));
  await tester.pumpAndSettle();
  return router;
}

Future<void> tap(WidgetTester tester, String label) async {
  final target = find.text(label).hitTestable();
  await tester.tap(target.last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('guard returns to booking with all query parameters', (
    tester,
  ) async {
    final router = await open(
      tester,
      'trip://app/hotels/dnipro/book?city=Kyiv&nights=3&room=terrace',
    );
    expect(find.text('Увійдіть для бронювання'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('login-name')), 'Роман');
    await tap(tester, 'Увійти');
    final uri = router.routeInformationProvider.value.uri;
    expect(uri.path, '/hotels/dnipro/book');
    expect(uri.queryParameters, {
      'city': 'Kyiv',
      'nights': '3',
      'room': 'terrace',
    });
    expect(find.text('З терасою · Київ · Ночей: 3'), findsOneWidget);
    await tap(tester, 'Гостей: 1');
    await tester.tap(find.byTooltip('Більше гостей'));
    await tester.pumpAndSettle();
    await tap(tester, 'Обрати гостей');
    expect(find.text('Гостей: 2'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('booking-note')),
      'Пізнє заселення',
    );
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Відкинути зміни?'), findsOneWidget);
    await tap(tester, 'Залишитися');
    expect(find.text('Пізнє заселення'), findsOneWidget);
    await tap(tester, 'Підтвердити бронювання');
    expect(router.routeInformationProvider.value.uri.path, '/trips');
    expect(find.text('Дніпрова Тераса').hitTestable(), findsOneWidget);
    await tap(tester, 'Минулі');
    expect(find.text('Лев і Місто').hitTestable(), findsOneWidget);
  });

  testWidgets('indexed stack restores the hotel after switching tabs', (
    tester,
  ) async {
    final router = await open(tester, '/hotels/dnipro?city=Kyiv&nights=4');
    await tap(tester, 'Обране');
    expect(
      find.text('Додайте готель за допомогою сердечка.').hitTestable(),
      findsOneWidget,
    );
    await tap(tester, 'Пошук');
    expect(router.routeInformationProvider.value.uri.path, '/hotels/dnipro');
    expect(find.text('Київ · Ночей: 4').hitTestable(), findsOneWidget);
  });

  testWidgets(
    'custom URI keeps the nights parameter and creates a back stack',
    (tester) async {
      final router = await open(tester, '/favorites');
      router.go('trip://app/hotels/leva?nights=3');
      await tester.pumpAndSettle();
      expect(find.text('Львів · Ночей: 3').hitTestable(), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, '/hotels');
    },
  );

  testWidgets('unknown routes show errorBuilder and can recover', (
    tester,
  ) async {
    await open(tester, '/missing');
    expect(find.text('Невідомий маршрут: /missing'), findsOneWidget);
    await tap(tester, 'До пошуку');
    expect(find.text('Житло для подорожі'), findsOneWidget);
  });
}
