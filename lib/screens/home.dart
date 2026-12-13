import 'package:flutter/material.dart';

import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'activity.dart';
import 'routes.dart';
import 'walk_in.dart';

/// The restaurant banner art used on Home and on the booking pages.
class HeroBackdrop extends StatelessWidget {
  const HeroBackdrop({super.key});

  @override
  Widget build(BuildContext context) {
    return const Stack(
      fit: StackFit.expand,
      children: [
        Art('hero_back'),
        OverflowBox(minWidth: 590, maxWidth: 590, minHeight: 538, maxHeight: 538, child: Art('hero_art')),
      ],
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = Palette.of(context);
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(color: Palette.pink, borderRadius: BorderRadius.circular(10)),
                child: const Art('emblem'),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('TRACEN', style: inter(16, color: p.text)),
                    Text('RESTAURANT', style: inter(8, weight: 700, color: Palette.pink)),
                  ],
                ),
              ),
              RoundButton(
                icon: Icons.notifications_none,
                label: 'Notifications',
                onTap: () => openInTab(context, 3, const NotificationsScreen()),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            height: 361,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
            child: Stack(
              fit: StackFit.expand,
              children: [
                const HeroBackdrop(),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.center,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Color(0xAA000000)],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xCC08150F),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.circle, size: 7, color: Palette.green),
                            const SizedBox(width: 6),
                            Text('OPEN', style: inter(10, weight: 800, color: Palette.green)),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Text('TONIGHT AT TRACEN', style: inter(10, weight: 800, color: Palette.cyan)),
                      const SizedBox(height: 9),
                      const Text(
                        'TRACEN RestaurGRAND',
                        style: TextStyle(fontFamily: 'Aladin', fontSize: 24, color: Colors.white),
                      ),
                      const SizedBox(height: 9),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          PinkButton(
                            label: 'Reserve a seat',
                            icon: Icons.calendar_month_outlined,
                            height: 40,
                            onTap: () => state.selectTab(2),
                          ),
                          PinkButton(
                            label: 'Walk in',
                            icon: Icons.directions_walk,
                            height: 40,
                            filled: false,
                            onTap: () => openInTab(context, 0, const WalkInScreen()),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SectionHeader(
            'Featured game menus',
            action: 'View all',
            onAction: () => openThemedMenu(context, null),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              for (final (world, image, name) in const [
                (World.astral, 'card_astral', 'Astral Cafe'),
                (World.teyvat, 'card_teyvat', 'Teyvat Cuisine'),
              ]) ...[
                if (world == World.teyvat) const SizedBox(width: 12),
                Expanded(
                  child: AppCard(
                    padding: EdgeInsets.zero,
                    radius: 20,
                    onTap: () => openReservation(context, world),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Art(image, height: 104),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 10, 12, 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                world.game.toUpperCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: inter(9, weight: 800, color: world.color),
                              ),
                              const SizedBox(height: 4),
                              Text(name, style: inter(14, color: p.text)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
