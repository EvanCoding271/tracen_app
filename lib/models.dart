import 'package:flutter/material.dart';

import 'theme.dart';

enum World {
  astral('Honkai: Star Rail', 'Astral Express', 'Astral Dining', Palette.violet),
  teyvat('Genshin Impact', 'Teyvat', 'Teyvat Dining', Palette.cyan),
  umamusume('Umamusume: Pretty Derby', 'Umamusume', 'Spica Saturdays', Palette.violet);

  const World(this.game, this.chip, this.dining, this.color);
  final String game, chip, dining;
  final Color color;
}

class Upgrade {
  const Upgrade(this.name, this.detail, this.price, {this.cards = false});
  final String name, detail;
  final int price;

  /// Shows the two collectible card thumbnails.
  final bool cards;
}

class Dish {
  const Dish({
    required this.world,
    required this.menuName,
    required this.shortName,
    required this.name,
    required this.description,
    required this.price,
    required this.image,
    required this.heroImage,
    required this.heroAspect,
    required this.upgrades,
  });

  final World world;
  final String menuName, shortName, name, description, image, heroImage;
  final int price;
  final double heroAspect;
  final List<Upgrade> upgrades;

  /// Returns the dish price plus the selected optional upgrades.
  int priceWithUpgrades(Iterable<Upgrade> selectedUpgrades) {
    return price + selectedUpgrades.fold<int>(0, (sum, upgrade) => sum + upgrade.price);
  }
}

const _candle = Upgrade('Birthday voice-line candle', 'Character audio plays tableside', 3);

const neko = Dish(
  world: World.teyvat,
  menuName: 'Teyvat Cuisine',
  shortName: 'Neko Soup',
  name: 'Neko in a soup eggs dish',
  description: 'Prepare yourself with one of the delicious soup with ton of nutrients!',
  price: 150,
  image: 'neko_soup',
  heroImage: 'neko_soup',
  heroAspect: 2,
  upgrades: [Upgrade('Add Meat', 'Guaranteed holographic card', 4, cards: true), _candle],
);

// The Astral dish page could not be read from Figma (request limit), so the
// description and the second upgrade are placeholders. Check them against it.
const dreamCone = Dish(
  world: World.astral,
  menuName: 'Astral Cafe',
  shortName: 'Ice Cream Stuff!',
  name: 'Dream Cone',
  description: 'A sweet treat from the Astral Express.',
  price: 100,
  image: 'ice_cream',
  heroImage: 'dream_cone',
  heroAspect: 390 / 322.5,
  upgrades: [Upgrade('Add Strawberry', 'Guaranteed holographic card', 4), _candle],
);

const dishes = [neko, dreamCone];
