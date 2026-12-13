import 'package:flutter/material.dart';

import '../models.dart';
import '../theme.dart';
import '../widgets.dart';
import 'routes.dart';
import 'themed_menu.dart';

/// The "Search" screen, opened by the Menu tab.
class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final query = _query.trim().toLowerCase();
    final results = dishes
        .where((d) => '${d.name} ${d.shortName} ${d.world.game}'.toLowerCase().contains(query))
        .toList();

    Widget searchField() => TextField(
      onChanged: (value) => setState(() => _query = value),
      style: inter(16, color: p.text),
      decoration: InputDecoration(
        hintText: 'Search Dishes',
        hintStyle: inter(16, color: p.muted),
        suffixIcon: Icon(Icons.search, color: p.muted),
        filled: true,
        fillColor: p.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: BorderSide.none,
        ),
      ),
    );

    if (query.isNotEmpty) {
      return Scaffold(
        body: ListView.builder(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
          itemCount: results.isEmpty ? 3 : results.length + 2,
          itemBuilder: (context, index) {
            if (index == 0) return searchField();
            if (index == 1) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 12,
                  children: [
                    for (final (label, world) in const [
                      ('All', null),
                      ('Honkai: SR', World.astral),
                      ('Genshin Impact', World.teyvat),
                    ])
                      ActionChip(label: Text(label), onPressed: () => openThemedMenu(context, world)),
                  ],
                ),
              );
            }
            if (results.isEmpty) {
              return Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text('No dishes match "${_query.trim()}".', style: inter(13, color: p.muted)),
              );
            }
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: DishCard(results[index - 2]),
            );
          },
        ),
      );
    }

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
        children: [
          searchField(),
          const SizedBox(height: 24),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            children: [
              for (final (label, world) in const [
                ('All', null),
                ('Honkai: SR', World.astral),
                ('Genshin Impact', World.teyvat),
              ])
                ActionChip(label: Text(label), onPressed: () => openThemedMenu(context, world)),
            ],
          ),
          const SizedBox(height: 24),
          if (query.isEmpty) ...[
            SectionHeader(
              'Featured Items',
              action: 'View All',
              onAction: () => openThemedMenu(context, null),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 327,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _Feature(World.umamusume, 'spica', 'Spica Saturdays~!', '3 courses for as low as ₱599!'),
                  const SizedBox(width: 14),
                  _Feature(World.teyvat, 'teyvat_banner', 'Teyvat Cuisine!', '3 courses for as low as ₱699!'),
                ],
              ),
            ),
          ] else if (results.isEmpty)
            Text('No dishes match "${_query.trim()}".', style: inter(13, color: p.muted))
          else
            for (final dish in results)
              Padding(padding: const EdgeInsets.only(bottom: 10), child: DishCard(dish)),
        ],
      ),
    );
  }
}

class _Feature extends StatelessWidget {
  const _Feature(this.world, this.image, this.title, this.offer);
  final World world;
  final String image, title, offer;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return SizedBox(
      width: MediaQuery.sizeOf(context).width - 40,
      child: AppCard(
        padding: EdgeInsets.zero,
        radius: 20,
        onTap: () => openThemedMenu(context, world),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: Art(image)),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(world.game.toUpperCase(), style: inter(9, weight: 800, color: Palette.violet)),
                        const SizedBox(height: 8),
                        Text(title, style: inter(16, color: p.text)),
                        const SizedBox(height: 12),
                        Text(offer, style: inter(11, color: const Color(0xFF9A9A9A))),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, size: 32, color: p.text),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
