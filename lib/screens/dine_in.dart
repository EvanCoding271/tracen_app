import 'package:flutter/material.dart';

import '../transitions.dart';
import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'reservation.dart';
import 'routes.dart';

/// Table-only reservation: nothing is charged, the meal is paid at the venue.
class DineInScreen extends StatelessWidget {
  const DineInScreen({super.key, required this.world});
  final World world;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = Palette.of(context);
    void reserve() {
      state.setGuests(2);
      state.setTime(const TimeOfDay(hour: 18, minute: 30));
      goToTab(context, 2);
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(title: world.dining, subtitle: 'TABLE RESERVATION', world: world),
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
                        Text('Reserve a table • Dine-in', style: inter(14, weight: 800, color: p.text)),
                        const SizedBox(height: 6),
                        Text(
                          'Choose your date, time, and party size. Pay for your meal at the venue.',
                          style: inter(12, color: p.muted, height: 1.45),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: PinkButton(
                                label: 'Order food',
                                icon: Icons.shopping_bag_outlined,
                                onTap: () => Navigator.of(context).pushReplacement(
                                  motionRoute<void>(builder: (_) => ReservationScreen(world: world)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: PinkButton(label: 'Reserve table', filled: false, onTap: reserve),
                            ),
                          ],
                        ),
                      ],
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
                          onTap: reserve,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text('No charge now • Pay for your meal at the venue', style: inter(11, color: p.muted)),
                ],
              ),
            ),
            TotalBar(caption: 'DUE NOW', total: 0, label: 'Confirm reservation', onTap: reserve),
          ],
        ),
      ),
    );
  }
}
