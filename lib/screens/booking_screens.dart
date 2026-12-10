import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/hotel.dart';
import '../models/trip_state.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.session, this.originalAddress});
  final Session session;
  final String? originalAddress;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _name = TextEditingController();
  final _form = GlobalKey<FormState>();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Вхід')),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Увійдіть для бронювання',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          const Text('У навчальному застосунку достатньо ввести ім’я.'),
          if (widget.originalAddress != null) ...[
            const SizedBox(height: 8),
            Text('Продовжимо: ${widget.originalAddress}'),
          ],
          const SizedBox(height: 18),
          TextFormField(
            key: const Key('login-name'),
            controller: _name,
            decoration: const InputDecoration(labelText: 'Ваше ім’я'),
            validator: (value) =>
                (value ?? '').trim().isEmpty ? 'Вкажіть ім’я.' : null,
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: () {
              if (_form.currentState!.validate()) {
                widget.session.signIn(_name.text);
              }
            },
            child: const Text('Увійти'),
          ),
          TextButton(
            onPressed: () => context.go('/hotels'),
            child: const Text('До пошуку'),
          ),
        ],
      ),
    ),
  );
}

class BookingScreen extends StatefulWidget {
  const BookingScreen({
    super.key,
    required this.hotel,
    required this.room,
    required this.query,
    required this.state,
  });
  final Hotel hotel;
  final Room room;
  final StayQuery query;
  final TripState state;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _note = TextEditingController();
  int _guests = 1;
  bool _allowExit = false;
  bool _asking = false;

  bool get _dirty => _guests != 1 || _note.text.trim().isNotEmpty;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _selectGuests() async {
    final address = widget.query.address(
      '/hotels/${widget.hotel.id}/book/guests',
      room: widget.room.id,
    );
    final result = await context.push<int>(address, extra: _guests);
    if (mounted && result != null) setState(() => _guests = result);
  }

  Future<void> _askToLeave() async {
    if (_asking) return;
    _asking = true;
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Відкинути зміни?'),
        content: const Text('Кількість гостей або примітку ще не збережено.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Залишитися'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Відкинути'),
          ),
        ],
      ),
    );
    _asking = false;
    if (!mounted || discard != true) return;
    setState(() => _allowExit = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<void>(
      canPop: _allowExit || !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _dirty) _askToLeave();
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Бронювання')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              widget.hotel.name,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            Text(
              '${widget.room.name} · ${cities[widget.query.city]} · Ночей: ${widget.query.nights}',
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: _selectGuests,
              icon: const Icon(Icons.people_outline),
              label: Text('Гостей: $_guests'),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('booking-note'),
              controller: _note,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Примітка (необов’язково)',
              ),
            ),
            const SizedBox(height: 16),
            Text('Разом: ${widget.query.nights * widget.room.price} ₴'),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () {
                widget.state.addTrip(
                  Trip(
                    hotel: widget.hotel,
                    room: widget.room,
                    nights: widget.query.nights,
                    guests: _guests,
                    note: _note.text.trim(),
                    past: false,
                  ),
                );
                context.go('/trips');
              },
              child: const Text('Підтвердити бронювання'),
            ),
          ],
        ),
      ),
    );
  }
}

class GuestsScreen extends StatefulWidget {
  const GuestsScreen({
    super.key,
    required this.initialValue,
    required this.capacity,
    required this.fallbackAddress,
  });
  final int initialValue;
  final int capacity;
  final String fallbackAddress;

  @override
  State<GuestsScreen> createState() => _GuestsScreenState();
}

class _GuestsScreenState extends State<GuestsScreen> {
  late int _guests;

  @override
  void initState() {
    super.initState();
    _guests = widget.initialValue.clamp(1, widget.capacity);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Кількість гостей')),
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('До ${widget.capacity} гостей у номері'),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                tooltip: 'Менше гостей',
                onPressed: _guests > 1 ? () => setState(() => _guests--) : null,
                icon: const Icon(Icons.remove),
              ),
              Text(
                '$_guests',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              IconButton(
                tooltip: 'Більше гостей',
                onPressed: _guests < widget.capacity
                    ? () => setState(() => _guests++)
                    : null,
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          FilledButton(
            onPressed: () {
              if (context.canPop()) {
                context.pop(_guests);
              } else {
                context.go(widget.fallbackAddress);
              }
            },
            child: const Text('Обрати гостей'),
          ),
        ],
      ),
    ),
  );
}
