import 'package:flutter/material.dart';

import '../models.dart';
import '../theme.dart';
import '../widgets.dart';
import 'flow_page.dart';
import 'routes.dart';

class UmamusumeScreen extends StatelessWidget {
  const UmamusumeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return FlowPage(
      title: 'Umamusume menu',
      subtitle: 'Tracen-inspired favorites and race-day specials.',
      buttonLabel: 'Explore themed menu',
      // The prototype leads to the Astral themed menu from here.
      onButton: () => openThemedMenu(context, World.astral),
      children: [
        FlowCard(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: const Art('spica', width: double.infinity, height: 110),
            ),
            const SizedBox(height: 14),
            Text('Spica Saturdays~!', style: inter(18, weight: 700, color: p.text)),
            const SizedBox(height: 6),
            Text('A limited themed dining set for race-day fans.', style: inter(11, color: p.muted)),
          ],
        ),
        FlowCard(
          children: [
            Text('Victory Set Meal', style: inter(15, weight: 600, color: p.text)),
            const SizedBox(height: 6),
            Text('Three-course menu with a seasonal dessert.', style: inter(11, color: p.muted)),
            const SizedBox(height: 14),
            Text('₱599', style: inter(15, weight: 700, color: Palette.pink)),
          ],
        ),
      ],
    );
  }
}
