class BannerData {
  final String image;
  const BannerData({required this.image});
}

class MenuItem {
  final String name;
  final String description;
  final String price;
  final String image;
  final double rating;

  const MenuItem({
    required this.name,
    required this.description,
    required this.price,
    required this.image,
    this.rating = 4.5,
  });
}

final List<BannerData> banners = [
  const BannerData(image: "assets/Property 1=1.png"),
  const BannerData(image: 'assets/Property 1=2.png'),
  const BannerData(image: 'assets/Property 1=3.png'),
];

final List<MenuItem> coffeeItems = [
  const MenuItem(
    name: 'Coffee Milk',
    description: 'Ice americano + fresh milk',
    price: 'Rp28.000',
    image: 'assets/coffe milk.png',
    rating: 4.9,
  ),
  const MenuItem(
    name: 'Flat White',
    description: 'Smooth ristretto shots of espresso with milk',
    price: 'Rp25.000',
    image: 'assets/flat_white.png',
    rating: 4.7,
  ),
  const MenuItem(
    name: 'Machiato',
    description: 'Espresso and cream machiato',
    price: 'Rp18.000',
    image: 'assets/machiato.png',
    rating: 4.3,
  ),
  const MenuItem(
    name: 'Caffe Mocha',
    description: 'Espresso with mocha sauce, milk and whipped cream.',
    price: 'Rp29.000',
    image: 'assets/coffe macha.png',
    rating: 4.7,
  ),
  const MenuItem(
    name: 'Caramel Latte',
    description: 'Espresso, Fresh Milk and Caramel',
    price: 'Rp25.000',
    image: 'assets/carmel latte.png',
    rating: 4.8,
  ),
  const MenuItem(
    name: 'Coco Carmel',
    description: 'Rich espresso with hot water',
    price: 'Rp24.000',
    image: 'assets/coco carmel.png',
    rating: 4.2,
  ),
  const MenuItem(
    name: 'Nitro Cold Brew',
    description: 'Rich espresso with hot water',
    price: 'Rp31.000',
    image: 'assets/nitro.png',
    rating: 4.4,
  ),
  const MenuItem(
    name: 'Carmel Latte',
    description: 'Smooth ristretto shots of espresso with milk',
    price: 'Rp25.000',
    image: 'assets/carmel latte.png',
    rating: 4.6,
  ),
];

final List<MenuItem> nonCoffeeItems = [
  const MenuItem(
    name: 'Matcha Latte',
    description: 'Premium matcha with steamed milk',
    price: 'Rp26.000',
    image: 'assets/matcha_latte.png',
    rating: 4.8,
  ),
  const MenuItem(
    name: 'Chocolate Milk',
    description: 'Rich chocolate blended with fresh milk',
    price: 'Rp22.000',
    image: 'assets/choco_milk.png',
    rating: 4.6,
  ),
  const MenuItem(
    name: 'Strawberry Juice',
    description: 'Fresh blended strawberries',
    price: 'Rp20.000',
    image: 'assets/strawberry.png',
    rating: 4.3,
  ),
];

final List<MenuItem> pastryItems = [
  const MenuItem(
    name: 'Croissant',
    description: 'Buttery flaky croissant, freshly baked',
    price: 'Rp18.000',
    image: 'assets/croissant.png',
    rating: 4.7,
  ),
  const MenuItem(
    name: 'Chocolate Muffin',
    description: 'Double chocolate chip muffin',
    price: 'Rp15.000',
    image: 'assets/choco_muffen.png',
    rating: 4.5,
  ),
  const MenuItem(
    name: 'Cinnamon Roll',
    description: 'Soft roll with cinnamon and cream cheese icing',
    price: 'Rp20.000',
    image: 'assets/unsplash_s3SbayfZJ94 (4).png',
    rating: 4.9,
  ),
];
