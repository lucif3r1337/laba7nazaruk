import 'package:flutter/foundation.dart';
import 'hotel.dart';

class Session extends ChangeNotifier {
  String? _name;
  bool get isSignedIn => _name != null;
  String? get name => _name;

  void signIn(String name) {
    final value = name.trim();
    if (value.isEmpty) return;
    _name = value;
    notifyListeners();
  }

  void signOut() {
    if (_name == null) return;
    _name = null;
    notifyListeners();
  }
}

class Trip {
  const Trip({
    required this.hotel,
    required this.room,
    required this.nights,
    required this.guests,
    required this.note,
    required this.past,
  });
  final Hotel hotel;
  final Room room;
  final int nights;
  final int guests;
  final String note;
  final bool past;
  int get total => nights * room.price;
}

class TripState extends ChangeNotifier {
  final _favorites = <String>{};
  final _trips = <Trip>[
    Trip(
      hotel: hotels[2],
      room: hotels[2].rooms.first,
      nights: 2,
      guests: 1,
      note: '',
      past: true,
    ),
  ];

  List<Trip> get trips => List.unmodifiable(_trips);
  bool isFavorite(String id) => _favorites.contains(id);

  void toggleFavorite(String id) {
    if (!_favorites.add(id)) _favorites.remove(id);
    notifyListeners();
  }

  void addTrip(Trip trip) {
    _trips.insert(0, trip);
    notifyListeners();
  }
}
