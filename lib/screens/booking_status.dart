import 'package:flutter/material.dart';

import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'booking.dart';
import 'flow_page.dart';
import 'routes.dart';

/// Two buttons and a note, shared by the cancelled and unavailable pages.
class _StatusPage extends StatelessWidget {
  const _StatusPage({
    required this.title,
    required this.banner,
    required this.details,
    required this.primary,
    required this.secondary,
    required this.secondaryTab,
    required this.noteTitle,
    required this.note,
  });

  final String title, primary, secondary, noteTitle, note;
  final Widget banner;
  final List<Widget> details;
  final int secondaryTab;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
        children: [
          Text(title, style: inter(23, color: p.text)),
          const SizedBox(height: 16),
          banner,
          const SizedBox(height: 20),
          ...details,
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: PinkButton(
                  label: primary,
                  icon: Icons.calendar_month_outlined,
                  height: 40,
                  onTap: () => goToTab(context, 2),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: PinkButton(
                  label: secondary,
                  filled: false,
                  height: 40,
                  onTap: () => goToTab(context, secondaryTab),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          FlowCard(
            children: [
              Text(noteTitle, style: inter(12, weight: 500, color: Palette.pink)),
              const SizedBox(height: 8),
              Text(note, style: inter(11, color: p.muted, height: 1.45)),
            ],
          ),
        ],
      ),
    );
  }
}

class CancelledScreen extends StatelessWidget {
  const CancelledScreen({super.key, required this.booking});
  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    Widget line(String label, String value) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: inter(11, color: p.muted)),
          const SizedBox(height: 4),
          Text(value, style: inter(13, color: p.text)),
        ],
      ),
    );
    return _StatusPage(
      title: 'Your Booking',
      banner: const BookingBanner(label: 'CANCELLED', color: Palette.pink),
      details: [
        line('DATE:', formatDate(booking.date)),
        line('TIME:', booking.time.format(context)),
        line('SEATS:', 'Table 7 (${booking.seats.join(', ')})'),
        line('GUESTS:', '${booking.guests}'),
      ],
      primary: 'Book Again',
      secondary: 'Home',
      secondaryTab: 0,
      noteTitle: 'This reservation is cancelled',
      note: 'Your table is no longer held. You can make a new reservation whenever you are ready.',
    );
  }
}

class TimeUnavailableScreen extends StatelessWidget {
  const TimeUnavailableScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _StatusPage(
      title: 'Time slot unavailable',
      banner: BookingBanner(label: 'TIME UNAVAILABLE', color: Palette.orange, title: 'Choose another time'),
      details: [],
      primary: 'Choose Another Time',
      secondary: 'Back',
      secondaryTab: 2,
      noteTitle: 'This time was just booked',
      note:
          'The selected time is no longer available. Return to the calendar and choose another open time. '
          'Your booking is not confirmed.',
    );
  }
}
