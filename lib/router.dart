import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'models/hotel.dart';
import 'models/trip_state.dart';
import 'screens/booking_screens.dart';
import 'screens/hotel_screens.dart';
import 'screens/tab_screens.dart';

bool _isBooking(Uri uri) {
  final parts = uri.pathSegments;
  return (parts.length == 3 || (parts.length == 4 && parts.last == 'guests')) &&
      parts.first == 'hotels' &&
      parts[1].isNotEmpty &&
      parts[2] == 'book';
}

String? _safeReturn(String? location) {
  final uri = Uri.tryParse(location ?? '');
  if (uri == null || uri.hasScheme || uri.hasAuthority || !_isBooking(uri)) {
    return null;
  }
  return uri.toString();
}

GoRouter createRouter(
  Session session,
  TripState data, {
  String initialLocation = '/hotels',
}) {
  final rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');
  final searchKey = GlobalKey<NavigatorState>(debugLabel: 'search');
  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: initialLocation,
    refreshListenable: session,
    redirect: (context, state) {
      var uri = state.uri;
      final isDeepLink = uri.scheme == 'trip';
      if (isDeepLink) {
        if (uri.host != 'app') return '/not-found';
        uri = Uri(
          path: uri.path,
          query: uri.hasQuery ? uri.query : null,
        );
      }
      if (uri.path == '/') return '/hotels';
      if (_isBooking(uri) && !session.isSignedIn) {
        return Uri(
          path: '/login',
          queryParameters: {'from': uri.toString()},
        ).toString();
      }
      if (uri.path == '/login' && session.isSignedIn) {
        return _safeReturn(uri.queryParameters['from']) ?? '/trips';
      }
      return isDeepLink ? uri.toString() : null;
    },
    errorBuilder: (context, state) =>
        ErrorScreen(message: 'Невідомий маршрут: ${state.uri.path}'),
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => LoginScreen(
          session: session,
          originalAddress: _safeReturn(state.uri.queryParameters['from']),
        ),
      ),
      GoRoute(
        path: '/hotels/:hotelId/book/guests',
        builder: (context, state) {
          final hotel = findHotel(state.pathParameters['hotelId']);
          final room = _bookingRoom(hotel, state.uri);
          if (hotel == null || room == null) {
            return const ErrorScreen(message: 'Номер не знайдено.');
          }
          final extra = state.extra;
          return GuestsScreen(
            initialValue: extra is int ? extra : 1,
            capacity: room.capacity,
            fallbackAddress: StayQuery.from(
              state.uri,
              fallbackCity: hotel.city,
            ).address('/hotels/${hotel.id}/book', room: room.id),
          );
        },
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => _Shell(shell: shell),
        branches: [
          StatefulShellBranch(
            navigatorKey: searchKey,
            routes: [
              GoRoute(
                path: '/hotels',
                builder: (context, state) =>
                    SearchScreen(query: StayQuery.from(state.uri)),
                routes: [
                  GoRoute(
                    path: ':hotelId',
                    builder: (context, state) {
                      final hotel = findHotel(state.pathParameters['hotelId']);
                      if (hotel == null) {
                        return const ErrorScreen(
                          message: 'Готель не знайдено.',
                        );
                      }
                      return HotelScreen(
                        hotel: hotel,
                        query: StayQuery.from(
                          state.uri,
                          fallbackCity: hotel.city,
                        ),
                        state: data,
                      );
                    },
                    routes: [
                      GoRoute(
                        path: 'rooms/:roomId',
                        builder: (context, state) {
                          final hotel = findHotel(
                            state.pathParameters['hotelId'],
                          );
                          final room = hotel?.findRoom(
                            state.pathParameters['roomId'] ?? '',
                          );
                          if (hotel == null || room == null) {
                            return const ErrorScreen(
                              message: 'Номер не знайдено.',
                            );
                          }
                          return RoomScreen(
                            hotel: hotel,
                            room: room,
                            query: StayQuery.from(
                              state.uri,
                              fallbackCity: hotel.city,
                            ),
                          );
                        },
                      ),
                      GoRoute(
                        parentNavigatorKey: rootKey,
                        path: 'book',
                        builder: (context, state) {
                          final hotel = findHotel(
                            state.pathParameters['hotelId'],
                          );
                          final room = _bookingRoom(hotel, state.uri);
                          if (hotel == null || room == null) {
                            return const ErrorScreen(
                              message: 'Готель або номер не знайдено.',
                            );
                          }
                          return BookingScreen(
                            hotel: hotel,
                            room: room,
                            query: StayQuery.from(
                              state.uri,
                              fallbackCity: hotel.city,
                            ),
                            state: data,
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/trips',
                builder: (_, _) => TripsScreen(state: data, session: session),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/favorites',
                builder: (_, _) => FavoritesScreen(state: data),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

Room? _bookingRoom(Hotel? hotel, Uri uri) {
  if (hotel == null) return null;
  final room = uri.queryParameters['room'];
  return room == null ? hotel.rooms.first : hotel.findRoom(room);
}

class _Shell extends StatelessWidget {
  const _Shell({required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: shell,
    bottomNavigationBar: NavigationBar(
      selectedIndex: shell.currentIndex,
      onDestinationSelected: (index) =>
          shell.goBranch(index, initialLocation: index == shell.currentIndex),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.search), label: 'Пошук'),
        NavigationDestination(
          icon: Icon(Icons.luggage_outlined),
          label: 'Поїздки',
        ),
        NavigationDestination(
          icon: Icon(Icons.favorite_outline),
          label: 'Обране',
        ),
      ],
    ),
  );
}
