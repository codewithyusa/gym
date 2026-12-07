class Trainer {
  const Trainer({
    required this.id,
    required this.name,
    required this.specialty,
    required this.bio,
    required this.years,
    required this.rating,
    required this.price,
    required this.tags,
  });

  final String id, name, specialty, bio;
  final int years, price; // price in ETB per session
  final double rating;
  final List<String> tags;

  String get initial => name[0].toUpperCase();

  String get priceText {
    final s = price.toString();
    final grouped =
        s.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
    return '$grouped ETB';
  }
}

const trainers = <Trainer>[
  Trainer(
    id: 'dawit',
    name: 'Dawit Alemu',
    specialty: 'Strength & powerlifting',
    bio:
        'Helps lifters build a strong base with the squat, bench and deadlift, with clear progress tracking.',
    years: 8,
    rating: 4.9,
    price: 600,
    tags: ['Strength', 'Powerlifting', 'Technique'],
  ),
  Trainer(
    id: 'selam',
    name: 'Selam Bekele',
    specialty: 'Fat loss & conditioning',
    bio:
        'Builds simple, sustainable plans mixing weights and conditioning to lose fat and keep muscle.',
    years: 6,
    rating: 4.8,
    price: 500,
    tags: ['Fat loss', 'HIIT', 'Nutrition basics'],
  ),
  Trainer(
    id: 'hana',
    name: 'Hana Girma',
    specialty: 'Mobility & beginners',
    bio:
        'Perfect if you are new or coming back from a break. Focus on form, mobility and building confidence.',
    years: 5,
    rating: 4.9,
    price: 450,
    tags: ['Beginners', 'Mobility', 'Form'],
  ),
  Trainer(
    id: 'yonas',
    name: 'Yonas Kebede',
    specialty: 'Bodybuilding',
    bio:
        'Muscle-building splits, progressive overload and cutting phases for intermediate and advanced lifters.',
    years: 10,
    rating: 4.7,
    price: 700,
    tags: ['Hypertrophy', 'Cutting', 'Posing'],
  ),
];

Trainer? trainerById(String id) {
  for (final t in trainers) {
    if (t.id == id) return t;
  }
  return null;
}