import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'models/trip_state.dart';
import 'router.dart';

void main() => runApp(const TripApp());

class TripApp extends StatefulWidget {
  const TripApp({super.key});
  @override
  State<TripApp> createState() => _TripAppState();
}

class _TripAppState extends State<TripApp> {
  final _session = Session();
  final _data = TripState();
  late final GoRouter _router = createRouter(_session, _data);

  @override
  void dispose() {
    _router.dispose();
    _session.dispose();
    _data.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'Обрій',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xff156571),
        surface: const Color(0xfff8f6f0),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
    ),
    routerConfig: _router,
  );
}
