import 'package:flutter/material.dart';

import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'cart.dart';
import 'reservation.dart';
import 'routes.dart';

class DishScreen extends StatefulWidget {
  const DishScreen({super.key, required this.dish, this.fromReservation = false});
  final Dish dish;

  /// True when opened from a reservation page, so adding returns there.
  final bool fromReservation;

  @override
  State<DishScreen> createState() => _DishScreenState();
}

class _DishScreenState extends State<DishScreen> {
  late final Set<Upgrade> _picked = {widget.dish.upgrades.first};
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = Palette.of(context);
    final dish = widget.dish;
    final line = OrderLine(dish, _picked.toList(), _quantity);
    return GestureDetector(
      onHorizontalDragEnd: (details) {
        if ((details.primaryVelocity ?? 0) > 300) Navigator.of(context).maybePop();
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              PageHeader(title: dish.menuName, subtitle: dish.world.game.toUpperCase(), world: dish.world),
              Expanded(
                child: ListView(
                  children: [
                    AspectRatio(aspectRatio: dish.heroAspect, child: Art(dish.heroImage)),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 15, 18, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(dish.name, style: inter(21, color: p.text, height: 1.1)),
                              ),
                              const SizedBox(width: 10),
                              Text('₱${dish.price}', style: inter(18, color: Palette.pink)),
                            ],
                          ),
                          const SizedBox(height: 7),
                          Text(dish.description, style: inter(11, color: p.muted, height: 1.45)),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Collector upgrades',
                                  style: inter(13, weight: 800, color: p.text),
                                ),
                              ),
                              Text('OPTIONAL', style: inter(9, color: p.faint)),
                            ],
                          ),
                          for (final upgrade in dish.upgrades)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: _UpgradeRow(
                                upgrade: upgrade,
                                selected: _picked.contains(upgrade),
                                onTap: () => setState(() {
                                  if (!_picked.remove(upgrade)) _picked.add(upgrade);
                                }),
                              ),
                            ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: Text('Quantity', style: inter(12, color: p.text)),
                              ),
                              Stepper2(value: _quantity, onChanged: (v) => setState(() => _quantity = v)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              TotalBar(
                total: line.total,
                label: 'Add to order',
                onTap: () {
                  state.addToOrder(line);
                  final navigator = Navigator.of(context);
                  if (widget.fromReservation) {
                    navigator.pop(true);
                  } else {
                    openInTab(context, 1, const CartScreen());
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UpgradeRow extends StatelessWidget {
  const _UpgradeRow({required this.upgrade, required this.selected, required this.onTap});
  final Upgrade upgrade;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Semantics(
      checked: selected,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: selected ? Palette.pink.withValues(alpha: 0.08) : p.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? Palette.pink : p.border),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              child: Row(
                children: [
                  Icon(
                    selected ? Icons.check_circle : Icons.circle_outlined,
                    size: 20,
                    color: selected ? Palette.pink : p.faint,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(upgrade.name, style: inter(12, weight: 700, color: p.text)),
                        if (upgrade.cards)
                          const Row(
                            children: [
                              Art('upgrade_card_1', width: 26, height: 26),
                              Art('upgrade_card_2', width: 19, height: 26),
                            ],
                          ),
                        Text(upgrade.detail, style: inter(9, color: p.muted)),
                      ],
                    ),
                  ),
                  Text('+₱${upgrade.price}', style: inter(11, weight: 700, color: p.muted)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
