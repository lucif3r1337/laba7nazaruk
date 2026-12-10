import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/hotel.dart';
import '../models/trip_state.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key, required this.state});
  final TripState state;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Обране')),
    body: ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final favorites = hotels
            .where((hotel) => state.isFavorite(hotel.id))
            .toList();
        if (favorites.isEmpty) {
          return const Center(
            child: Text('Додайте готель за допомогою сердечка.'),
          );
        }
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            for (final hotel in favorites)
              Card(
                child: ListTile(
                  title: Text(hotel.name),
                  subtitle: Text(cities[hotel.city]!),
                  trailing: IconButton(
                    tooltip: 'Прибрати з обраного',
                    icon: const Icon(Icons.favorite),
                    onPressed: () => state.toggleFavorite(hotel.id),
                  ),
                  onTap: () => context.go(
                    StayQuery(hotel.city, 1).address('/hotels/${hotel.id}'),
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}

class TripsScreen extends StatelessWidget {
  const TripsScreen({super.key, required this.state, required this.session});
  final TripState state;
  final Session session;

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 2,
    child: Scaffold(
      appBar: AppBar(
        title: const Text('Поїздки'),
        actions: [
          ListenableBuilder(
            listenable: session,
            builder: (context, _) => session.isSignedIn
                ? IconButton(
                    tooltip: 'Вийти з акаунта',
                    onPressed: session.signOut,
                    icon: const Icon(Icons.logout),
                  )
                : TextButton(
                    onPressed: () => context.go('/login'),
                    child: const Text('Увійти'),
                  ),
          ),
        ],
        bottom: const TabBar(
          tabs: [
            Tab(text: 'Майбутні'),
            Tab(text: 'Минулі'),
          ],
        ),
      ),
      body: ListenableBuilder(
        listenable: state,
        builder: (context, _) => TabBarView(
          children: [
            for (final past in [false, true])
              _TripList(
                trips: state.trips.where((trip) => trip.past == past).toList(),
              ),
          ],
        ),
      ),
    ),
  );
}

class _TripList extends StatelessWidget {
  const _TripList({required this.trips});
  final List<Trip> trips;

  @override
  Widget build(BuildContext context) {
    if (trips.isEmpty) {
      return const Center(child: Text('У цьому розділі немає поїздок.'));
    }
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        for (final trip in trips)
          Card(
            child: ListTile(
              leading: const Icon(Icons.luggage_outlined),
              title: Text(trip.hotel.name),
              subtitle: Text(
                '${trip.room.name} · ${trip.nights} ноч. · ${trip.guests} гост.\n${trip.total} ₴',
              ),
              isThreeLine: true,
            ),
          ),
      ],
    );
  }
}

class ErrorScreen extends StatelessWidget {
  const ErrorScreen({super.key, required this.message});
  final String message;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Адресу не знайдено')),
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message),
            const SizedBox(height: 10),
            FilledButton(
              onPressed: () => context.go('/hotels'),
              child: const Text('До пошуку'),
            ),
          ],
        ),
      ),
    ),
  );
}
