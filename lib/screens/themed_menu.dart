import 'package:flutter/material.dart';

import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'cart.dart';
import 'routes.dart';

class DishCard extends StatelessWidget {
  const DishCard(this.dish, {super.key});
  final Dish dish;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return GestureDetector(
      onLongPress: () {
        final state = AppScope.of(context);
        state.toggleSaved(dish.world);
        final saved = state.saved.contains(dish.world);
        showMessage(
          context,
          saved
              ? 'Saved ${dish.world.dining} to your menus.'
              : 'Removed ${dish.world.dining} from saved menus.',
        );
      },
      child: AppCard(
        padding: EdgeInsets.zero,
        radius: 14,
        onTap: () => openDish(context, dish),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 116,
                child: Stack(children: [Positioned.fill(child: Art(dish.image))]),
              ),
              Expanded(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 112),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              dish.world.game.toUpperCase(),
                              style: inter(8, weight: 800, color: dish.world.color),
                            ),
                            const SizedBox(height: 4),
                            Text(dish.shortName, style: inter(14, color: p.text)),
                            const SizedBox(height: 4),
                            Text(
                              'Character-inspired signature · collectible card included',
                              style: inter(9, color: p.muted, height: 1.35),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            // The menu price includes the first upgrade for Neko Soup, as in the design.
                            Expanded(
                              child: Text(
                                '₱${dish == neko ? dish.price + dish.upgrades.first.price : dish.price}',
                                style: inter(18, color: p.text),
                              ),
                            ),
                            Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: Palette.pink,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.add, size: 16, color: Colors.white),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ThemedMenuScreen extends StatefulWidget {
  const ThemedMenuScreen({super.key, this.initialWorld});

  /// Null means all worlds.
  final World? initialWorld;

  @override
  State<ThemedMenuScreen> createState() => _ThemedMenuScreenState();
}

class _ThemedMenuScreenState extends State<ThemedMenuScreen> {
  late World? _world = widget.initialWorld;

  String get _collection => switch (_world) {
    World.astral => 'Astral Express Dining',
    World.teyvat => 'Teyvat Cuisine',
    World.umamusume => 'Spica Saturdays',
    null => 'All worlds',
  };

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = Palette.of(context);
    final shown = dishes.where((d) => _world == null || d.world == _world).toList();
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('TRACEN RESTAURANT', style: inter(9, weight: 800, color: Palette.pink)),
                    Text('Themed menu', style: inter(20, color: p.text)),
                  ],
                ),
              ),
              RoundButton(icon: Icons.search, label: 'Search', onTap: () => Navigator.of(context).maybePop()),
              Badge(
                isLabelVisible: state.cartCount > 0,
                label: Text('${state.cartCount}'),
                backgroundColor: Palette.pink,
                child: RoundButton(
                  icon: Icons.shopping_bag_outlined,
                  label: 'Cart',
                  onTap: () => openInTab(context, 1, const CartScreen()),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final world in <World?>[null, ...World.values])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(world?.chip ?? 'All worlds'),
                      selected: _world == world,
                      showCheckmark: false,
                      selectedColor: Palette.pink,
                      backgroundColor: p.surface,
                      shape: StadiumBorder(side: BorderSide(color: p.border)),
                      labelStyle: inter(11, weight: 700, color: _world == world ? Colors.white : p.muted),
                      onSelected: (_) {
                        if (world == World.umamusume) {
                          openThemedMenu(context, world);
                        } else {
                          setState(() => _world = world);
                        }
                      },
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Container(
            height: 154,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
            foregroundDecoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Palette.violet),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                const Art('collection'),
                Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                        decoration: BoxDecoration(
                          color: Palette.violet.withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'LIMITED DROP · 12 DAYS',
                          style: inter(8, weight: 800, color: Colors.white),
                        ),
                      ),
                      Text(_collection, style: inter(20, color: Colors.white)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SectionHeader(
            'Popular right now',
            action: 'Filter',
            onAction: () => showMessage(context, 'Use the world chips above to filter.'),
          ),
          const SizedBox(height: 4),
          if (shown.isEmpty) Text('This menu is coming soon.', style: inter(13, color: p.muted)),
          for (final dish in shown)
            Padding(padding: const EdgeInsets.only(bottom: 10), child: DishCard(dish)),
        ],
      ),
    );
  }
}
