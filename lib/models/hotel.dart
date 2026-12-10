class Room {
  const Room(this.id, this.name, this.price, this.capacity);
  final String id;
  final String name;
  final int price;
  final int capacity;
}

class Hotel {
  const Hotel(this.id, this.name, this.city, this.description, this.rooms);
  final String id;
  final String name;
  final String city;
  final String description;
  final List<Room> rooms;

  Room? findRoom(String id) {
    for (final room in rooms) {
      if (room.id == id) return room;
    }
    return null;
  }
}

const cities = {'Kyiv': 'Київ', 'Lviv': 'Львів', 'Odesa': 'Одеса'};

const hotels = [
  Hotel(
    'dnipro',
    'Дніпрова Тераса',
    'Kyiv',
    'Тихі номери неподалік набережної. Вранці можна пройтися берегом Дніпра.',
    [
      Room('standard', 'Стандарт', 1800, 2),
      Room('terrace', 'З терасою', 2800, 4),
    ],
  ),
  Hotel(
    'podil',
    'Подільський Двір',
    'Kyiv',
    'Невеликий готель біля Контрактової площі та старих вуличок Подолу.',
    [Room('studio', 'Студія', 1650, 2), Room('family', 'Сімейний', 2350, 4)],
  ),
  Hotel(
    'leva',
    'Лев і Місто',
    'Lviv',
    'Біля старого міста, з виходом до пішохідних вулиць і кав’ярень.',
    [Room('classic', 'Класичний', 1550, 2), Room('suite', 'Люкс', 2250, 3)],
  ),
  Hotel(
    'morye',
    'Лінія Моря',
    'Odesa',
    'Затишний готель із внутрішнім двориком недалеко від узбережжя.',
    [
      Room('yard', 'З видом у двір', 1900, 2),
      Room('sea', 'З видом на море', 2950, 4),
    ],
  ),
];

Hotel? findHotel(String? id) {
  for (final hotel in hotels) {
    if (hotel.id == id) return hotel;
  }
  return null;
}

class StayQuery {
  const StayQuery(this.city, this.nights);
  final String city;
  final int nights;

  factory StayQuery.from(Uri uri, {String fallbackCity = 'Kyiv'}) {
    final query = uri.queryParameters;
    return StayQuery(
      cities.containsKey(query['city']) ? query['city']! : fallbackCity,
      (int.tryParse(query['nights'] ?? '') ?? 1).clamp(1, 14),
    );
  }

  Map<String, String> get parameters => {'city': city, 'nights': '$nights'};

  String address(String path, {String? room}) => Uri(
    path: path,
    queryParameters: {...parameters, 'room': ?room},
  ).toString();
}
