import 'package:nocturne/data/models/venue.dart';

// (id, name, description, category, base price). Item "c1" takes the club's signature name.
const _menuRows = [
  ('b1', 'Grey Goose 1L', 'Vodka, served with four mixers', 'Bottles', 3800000),
  ('b2', 'Hennessy VSOP', 'Cognac, 70cl', 'Bottles', 4200000),
  (
    'b3',
    'Moët & Chandon Brut',
    'Champagne, with sparklers',
    'Bottles',
    3600000,
  ),
  (
    'b4',
    'Dom Pérignon',
    'Vintage champagne, ceremonial service',
    'Bottles',
    9800000,
  ),
  (
    'c1',
    '',
    'House signature, stirred over a single clear cube',
    'Cocktails',
    185000,
  ),
  (
    'c2',
    'Smoked Old Fashioned',
    'Bourbon, cherrywood smoke, demerara',
    'Cocktails',
    185000,
  ),
  ('c3', 'Yuzu Spritz', 'Yuzu, prosecco, bitter citrus', 'Cocktails', 150000),
  (
    'c4',
    'Espresso Martini',
    'Single-origin espresso, vodka, vanilla',
    'Cocktails',
    160000,
  ),
  (
    'f1',
    'Wagyu Sliders (6)',
    'Brioche, truffle aioli, pickled shallot',
    'Food',
    320000,
  ),
  (
    'f2',
    'Truffle Fries',
    'Parmesan, chive, black truffle salt',
    'Food',
    140000,
  ),
  ('f3', 'Tuna Tartare Cones', 'Sesame cone, ponzu, avocado', 'Food', 210000),
  (
    'f4',
    'Sharing Platter',
    'Satay, spring rolls, sambal matah, crudités',
    'Food',
    540000,
  ),
];

List<MenuItem> buildMenu(String signature, double factor) {
  int price(int base) => (base * factor / 5000).round() * 5000;
  return [
    for (final (id, name, desc, category, base) in _menuRows)
      MenuItem(
        id: id,
        name: id == 'c1' ? signature : name,
        description: desc,
        category: category,
        price: price(base),
        isFood: category == 'Food',
      ),
  ];
}

// (id, name, description, base price, includes)
const _packageRows = [
  (
    'p1',
    'Bottle Duo',
    'Two bottles, one night.',
    7200000,
    ['2 premium bottles', '8 mixers', 'Sparkler service'],
  ),
  (
    'p2',
    'Host Package',
    'For the person organising the night.',
    5400000,
    ['1 bottle', 'Sharing platter', 'Priority entry for 6'],
  ),
];

List<Package> buildPackages(double factor) => [
  for (final (id, name, desc, base, includes) in _packageRows)
    Package(
      id: id,
      name: name,
      description: desc,
      price: (base * factor / 50000).round() * 50000,
      includes: includes,
    ),
];

const promotions = [
  Promotion(
    id: 'early',
    title: 'Early Seating',
    description: '15% off your pre-order when seated by 22:00.',
    percentOff: 15,
    rule: PromoRule.earlySeating,
  ),
  Promotion(
    id: 'week',
    title: 'Weeknight Sessions',
    description: '10% off pre-orders Monday to Thursday.',
    percentOff: 10,
    rule: PromoRule.weekdays,
  ),
];
