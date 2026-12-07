class MembershipPlan {
  const MembershipPlan({
    required this.id,
    required this.name,
    required this.days,
    required this.price,
    required this.perks,
    this.badge,
  });

  final String id, name;
  final int days, price; // price in ETB
  final List<String> perks;
  final String? badge;

  String get priceText {
    final s = price.toString();
    final grouped =
        s.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
    return '$grouped ETB';
  }
}

const membershipPlans = <MembershipPlan>[
  MembershipPlan(
    id: 'monthly',
    name: 'Monthly',
    days: 30,
    price: 1200,
    perks: ['Full gym access', 'Group classes', 'Locker room'],
  ),
  MembershipPlan(
    id: 'quarterly',
    name: '3 months',
    days: 90,
    price: 3000,
    badge: 'Save 17%',
    perks: ['Everything in Monthly', '1 personal training session', 'Body check'],
  ),
  MembershipPlan(
    id: 'yearly',
    name: 'Yearly',
    days: 365,
    price: 10000,
    badge: 'Best value',
    perks: ['Everything in 3 months', '4 personal training sessions', 'Guest passes'],
  ),
];

MembershipPlan? membershipPlanById(String? id) {
  for (final p in membershipPlans) {
    if (p.id == id) return p;
  }
  return null;
}