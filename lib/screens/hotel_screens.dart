import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/hotel.dart';
import '../models/trip_state.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key, required this.query});
  final StayQuery query;

  @override
  Widget build(BuildContext context) {
    final matches = hotels.where((hotel) => hotel.city == query.city);
    return Scaffold(
      appBar: AppBar(title: const Text('Обрій')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Житло для подорожі',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          const Text('Виберіть місто та тривалість поїздки.'),
          const SizedBox(height: 18),
          DropdownButtonFormField<String>(
            key: ValueKey('city-${query.city}'),
            initialValue: query.city,
            decoration: const InputDecoration(labelText: 'Місто'),
            items: [
              for (final city in cities.entries)
                DropdownMenuItem(value: city.key, child: Text(city.value)),
            ],
            onChanged: (city) {
              if (city != null) {
                context.go(StayQuery(city, query.nights).address('/hotels'));
              }
            },
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<int>(
            key: ValueKey('nights-${query.nights}'),
            initialValue: query.nights,
            decoration: const InputDecoration(labelText: 'Кількість ночей'),
            items: List.generate(
              14,
              (i) =>
                  DropdownMenuItem(value: i + 1, child: Text('${i + 1} ноч.')),
            ),
            onChanged: (nights) {
              if (nights != null) {
                context.go(StayQuery(query.city, nights).address('/hotels'));
              }
            },
          ),
          const SizedBox(height: 16),
          for (final hotel in matches)
            Card(
              child: ListTile(
                leading: const Icon(Icons.apartment_outlined),
                title: Text(hotel.name),
                subtitle: Text('Від ${hotel.rooms.first.price} ₴ / ніч'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.go(query.address('/hotels/${hotel.id}')),
              ),
            ),
        ],
      ),
    );
  }
}

class HotelScreen extends StatelessWidget {
  const HotelScreen({
    super.key,
    required this.hotel,
    required this.query,
    required this.state,
  });
  final Hotel hotel;
  final StayQuery query;
  final TripState state;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(hotel.name),
      actions: [
        ListenableBuilder(
          listenable: state,
          builder: (context, _) => IconButton(
            tooltip: 'Змінити обране',
            onPressed: () => state.toggleFavorite(hotel.id),
            icon: Icon(
              state.isFavorite(hotel.id)
                  ? Icons.favorite
                  : Icons.favorite_border,
            ),
          ),
        ),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Card(
          color: Theme.of(context).colorScheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.bedroom_parent_outlined, size: 40),
                const SizedBox(height: 10),
                Text(
                  hotel.name,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                Text('${cities[hotel.city]} · Ночей: ${query.nights}'),
                const SizedBox(height: 8),
                Text(hotel.description),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text('Номери', style: Theme.of(context).textTheme.titleLarge),
        for (final room in hotel.rooms)
          Card(
            child: ListTile(
              leading: const Icon(Icons.king_bed_outlined),
              title: Text(room.name),
              subtitle: Text(
                '${room.price} ₴ / ніч · до ${room.capacity} гостей',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.go(
                query.address('/hotels/${hotel.id}/rooms/${room.id}'),
              ),
            ),
          ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: () =>
              context.go(query.address('/hotels/${hotel.id}/book')),
          icon: const Icon(Icons.event_available),
          label: const Text('Бронювати'),
        ),
      ],
    ),
  );
}

class RoomScreen extends StatelessWidget {
  const RoomScreen({
    super.key,
    required this.hotel,
    required this.room,
    required this.query,
  });
  final Hotel hotel;
  final Room room;
  final StayQuery query;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(room.name)),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(hotel.name, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 12),
        Text('До ${room.capacity} гостей · ${room.price} ₴ / ніч'),
        Text('За ${query.nights} ноч.: ${room.price * query.nights} ₴'),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: () => context.go(
            query.address('/hotels/${hotel.id}/book', room: room.id),
          ),
          child: const Text('Бронювати номер'),
        ),
      ],
    ),
  );
}
