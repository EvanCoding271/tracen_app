import 'package:flutter/material.dart';

import '../transitions.dart';
import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'cart.dart';
import 'dine_in.dart';
import 'dish.dart';
import 'routes.dart';

/// Back button, title and favourite button used by the full-screen pages.
class PageHeader extends StatelessWidget {
  const PageHeader({super.key, required this.title, required this.subtitle, required this.world});
  final String title, subtitle;
  final World world;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = Palette.of(context);
    final saved = state.saved.contains(world);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
      child: Row(
        children: [
          RoundButton(icon: Icons.chevron_left, label: 'Back', onTap: () => Navigator.of(context).maybePop()),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: inter(18, color: p.text)),
                Text(subtitle, style: inter(11, color: p.muted)),
              ],
            ),
          ),
          RoundButton(
            icon: saved ? Icons.favorite : Icons.favorite_border,
            label: saved ? 'Remove from saved menus' : 'Save menu',
            color: saved ? Palette.pink : null,
            onTap: () => state.toggleSaved(world),
          ),
        ],
      ),
    );
  }
}

/// Item total with the main action, pinned to the bottom.
class TotalBar extends StatelessWidget {
  const TotalBar({
    super.key,
    required this.total,
    required this.label,
    required this.onTap,
    this.caption = 'ITEM TOTAL',
  });
  final String caption;
  final int total;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 16),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: p.border)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 84,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(caption, style: inter(9, color: p.muted)),
                FittedBox(
                  child: Text('₱$total.00', style: inter(18, color: p.text)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: PinkButton(label: label, icon: Icons.shopping_bag_outlined, height: 52, onTap: onTap),
          ),
        ],
      ),
    );
  }
}

class ReservationScreen extends StatelessWidget {
  const ReservationScreen({super.key, required this.world});
  final World world;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = Palette.of(context);
    // There is no Umamusume dish page in the design, so it uses the Teyvat one.
    final dish = world == World.astral ? dreamCone : neko;
    Future<void> openDishPage() async {
      final added = await Navigator.of(context)
          .push<bool>(motionRoute<bool>(builder: (_) => DishScreen(dish: dish, fromReservation: true)));
      if (added == true && context.mounted) {
        showMessage(context, 'Dish added to your order.');
      }
    }

    void reserve() {
      state.setGuests(2);
      goToTab(context, 2);
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(title: world.dining, subtitle: 'ORDER & RESERVE', world: world),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                children: [
                  AppCard(
                    padding: const EdgeInsets.all(16),
                    radius: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Pill('NOW OPEN', accent: true),
                        const SizedBox(height: 6),
                        Text('Order ahead • Pickup', style: inter(24, weight: 800, color: p.text)),
                        const SizedBox(height: 6),
                        Text(
                          'Choose your meal and extras for pickup, or book a table to dine in.',
                          style: inter(12, color: p.muted, height: 1.45),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: PinkButton(
                                label: 'Order food',
                                icon: Icons.shopping_bag_outlined,
                                onTap: openDishPage,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: PinkButton(
                                label: 'Reserve table',
                                filled: false,
                                onTap: () => Navigator.of(context).pushReplacement(
                                  motionRoute<void>(
                                    motion: Motion.fade,
                                    builder: (_) => DineInScreen(world: world),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  SectionHeader('Order for pickup', action: '${state.cartCount} items'),
                  const SizedBox(height: 10),
                  if (state.order.isEmpty)
                    _OrderCard(
                      dish: dish,
                      price: dish.price,
                      extras: [dish.upgrades.first.name],
                      onTap: openDishPage,
                    )
                  else
                    for (final line in state.order)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _OrderCard(
                          dish: line.dish,
                          price: line.total,
                          extras: [for (final u in line.upgrades) u.name, 'x${line.quantity}'],
                          onTap: openDishPage,
                        ),
                      ),
                  const SizedBox(height: 14),
                  const SectionHeader('Reserve a table', action: 'Today • 6:30 PM'),
                  const SizedBox(height: 10),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Table for 2 • 6:30 PM', style: inter(15, weight: 700, color: p.text)),
                                  const SizedBox(height: 6),
                                  Text('Window seat • 90 min booking', style: inter(11, color: p.muted)),
                                ],
                              ),
                            ),
                            const Pill('AVAILABLE', accent: true),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Wrap(spacing: 8, children: [Pill('2 guests'), Pill('90 min'), Pill('Window')]),
                        const SizedBox(height: 12),
                        PinkButton(
                          label: 'Reserve table',
                          icon: Icons.calendar_today_outlined,
                          onTap: () {
                            state.setTime(const TimeOfDay(hour: 18, minute: 30));
                            reserve();
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            TotalBar(
              total: state.orderTotal,
              label: 'View cart',
              onTap: state.order.isEmpty ? null : () => openInTab(context, 1, const CartScreen()),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.dish, required this.price, required this.extras, required this.onTap});
  final Dish dish;
  final int price;
  final List<String> extras;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Art(dish.heroImage, width: 72, height: 72),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(dish.name, style: inter(15, weight: 700, color: p.text)),
                    const SizedBox(height: 6),
                    Text('Pickup • 15 min', style: inter(11, color: p.muted)),
                  ],
                ),
              ),
              Text('₱$price', style: inter(15, weight: 700, color: Palette.pink)),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final e in extras) Pill(e, accent: true), const Pill('Pickup')],
          ),
        ],
      ),
    );
  }
}
