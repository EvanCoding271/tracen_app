import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'activity.dart';
import 'booking_status.dart';
import 'home.dart';
import 'routes.dart';

const _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];
const _weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
const bookingCode = 'AFK-6967-GBA0';

String formatDate(DateTime d) => '${_months[d.month - 1]} ${d.day}, ${d.year} | ${_weekdays[d.weekday - 1]}';

/// Pending reservation form, or the confirmed ticket once booked.
class BookingScreen extends StatelessWidget {
  const BookingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = Palette.of(context);
    final booking = state.booking;
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        children: [
          Row(
            children: [
              IconButton(
                tooltip: 'Back to home',
                icon: const Icon(Icons.arrow_back_ios_new),
                color: p.text,
                onPressed: () => state.selectTab(0),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text('Your Booking', style: inter(23, color: p.text)),
              ),
              IconButton(
                tooltip: 'Copy booking details',
                icon: const Icon(Icons.ios_share),
                color: p.text,
                onPressed: () async {
                  if (booking == null) {
                    showMessage(context, 'Confirm your booking first.');
                    return;
                  }
                  await Clipboard.setData(
                    ClipboardData(
                      text: 'Tracen Restaurant booking $bookingCode, ${formatDate(booking.date)}',
                    ),
                  );
                  if (context.mounted) showMessage(context, 'Booking details copied.');
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          BookingBanner(
            label: booking == null ? 'PENDING...' : 'CONFIRMED',
            color: booking == null ? Palette.orange : Palette.green,
          ),
          const SizedBox(height: 20),
          if (booking == null) const _BookingForm() else _Ticket(booking: booking),
        ],
      ),
    );
  }
}

/// Blurred artwork banner at the top of the booking pages.
class BookingBanner extends StatelessWidget {
  const BookingBanner({
    super.key,
    required this.label,
    required this.color,
    this.title = 'TRACEN RestaurGRAND',
  });
  final String label, title;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 111,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ImageFiltered(imageFilter: ImageFilter.blur(sigmaX: 16, sigmaY: 16), child: const HeroBackdrop()),
          const ColoredBox(color: Color(0x55171C2B)),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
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
                      Icon(Icons.circle, size: 10, color: color),
                      const SizedBox(width: 8),
                      Text(label, style: inter(10, weight: 800, color: color)),
                    ],
                  ),
                ),
                const Spacer(),
                Text('TONIGHT AT TRACEN', style: inter(10, weight: 800, color: Palette.cyan)),
                Text(
                  title,
                  style: const TextStyle(fontFamily: 'Aladin', fontSize: 24, color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BookingForm extends StatelessWidget {
  const _BookingForm();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = Palette.of(context);
    final today = DateUtils.dateOnly(DateTime.now());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Date & Time', style: inter(17, color: p.text)),
        const SizedBox(height: 8),
        AppCard(
          padding: const EdgeInsets.only(bottom: 4),
          child: Column(
            children: [
              CalendarDatePicker(
                initialDate: state.date.isBefore(today) ? today : state.date,
                firstDate: today,
                lastDate: today.add(const Duration(days: 365)),
                onDateChanged: state.setDate,
              ),
              ListTile(
                title: Text('Time', style: inter(16, color: p.text)),
                trailing: ActionChip(
                  label: Text(state.time.format(context)),
                  onPressed: () async {
                    final picked = await showTimePicker(context: context, initialTime: state.time);
                    if (picked != null) state.setTime(picked);
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
          child: Row(
            children: [
              Expanded(
                child: Text('Guests', style: inter(17, color: p.text)),
              ),
              Stepper2(value: state.guests, onChanged: state.setGuests),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text('Seating', style: inter(17, color: p.text)),
        const SizedBox(height: 8),
        const _SeatMap(),
        const SizedBox(height: 8),
        Text(
          '${state.seats.length} of ${state.guests} seats picked',
          textAlign: TextAlign.center,
          style: inter(12, color: p.muted),
        ),
        const SizedBox(height: 16),
        PinkButton(
          label: 'Book Now',
          height: 48,
          onTap: state.canBook
              ? () {
                  if (state.timeAvailable) {
                    state.book();
                  } else {
                    openInTab(context, 2, const TimeUnavailableScreen());
                  }
                }
              : null,
        ),
      ],
    );
  }
}

class _SeatMap extends StatelessWidget {
  const _SeatMap();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = Palette.of(context);
    return AppCard(
      child: Column(
        children: [
          Container(
            height: 8,
            margin: const EdgeInsets.symmetric(horizontal: 40),
            decoration: BoxDecoration(
              color: Palette.pink,
              borderRadius: BorderRadius.circular(8),
              boxShadow: const [BoxShadow(color: Palette.pink, blurRadius: 20)],
            ),
          ),
          const SizedBox(height: 10),
          Text('STAGE', style: inter(12, weight: 700, color: p.text).copyWith(letterSpacing: 2.4)),
          const SizedBox(height: 8),
          for (final row in ['A', 'B', 'C', 'D'])
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  SizedBox(
                    width: 18,
                    child: Text(row, style: inter(14, color: p.text)),
                  ),
                  for (var n = 1; n <= 6; n++)
                    Expanded(
                      child: _Seat(id: '$row$n', number: n),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final (label, color) in [
                ('Open', p.text),
                ('Taken', const Color(0xFF515151)),
                ('Yours', Palette.pink),
              ])
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    children: [
                      Icon(Icons.chair_outlined, size: 18, color: color),
                      const SizedBox(width: 4),
                      Text(label, style: inter(12, color: p.text)),
                    ],
                  ),
                ),
            ],
          ),
          if (state.seats.isNotEmpty) const SizedBox(height: 2),
        ],
      ),
    );
  }
}

class _Seat extends StatelessWidget {
  const _Seat({required this.id, required this.number});
  final String id;
  final int number;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = Palette.of(context);
    final taken = AppState.takenSeats.contains(id);
    final mine = state.seats.contains(id);
    final color = taken ? const Color(0xFF515151) : (mine ? Palette.pink : p.text);
    return Semantics(
      button: true,
      selected: mine,
      label: 'Seat $id${taken ? ', taken' : ''}',
      child: InkWell(
        onTap: taken
            ? null
            : () {
                if (!state.toggleSeat(id)) {
                  showMessage(context, 'Remove a seat or add a guest first.');
                }
              },
        child: Container(
          height: 36,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: mine ? Palette.pink.withValues(alpha: 0.15) : null,
            border: Border.all(color: color),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text('$number', style: inter(14, color: color)),
        ),
      ),
    );
  }
}

class _Ticket extends StatelessWidget {
  const _Ticket({required this.booking});
  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = Palette.of(context);
    Widget field(String label, String value) => Expanded(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 18, right: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: inter(11, color: const Color(0xFF9A9A9A))),
            const SizedBox(height: 6),
            Text(value, style: inter(13, color: p.text)),
          ],
        ),
      ),
    );
    const size = 130.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [field('DATE:', formatDate(booking.date)), field('TIME:', booking.time.format(context))],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            field('SEATS:', 'Table 7 (${booking.seats.join(', ')})'),
            field('GUESTS:', '${booking.guests}'),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            // A picture from the design; it is crop-zoomed the same way Figma does it.
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: const SizedBox(
                width: size,
                height: size,
                child: Stack(
                  children: [
                    Positioned(
                      left: -0.3026 * size,
                      top: -0.1709 * size,
                      width: 1.6065 * size,
                      height: 1.6076 * size,
                      child: Art('qr', fit: BoxFit.fill),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('BOOKING CODE', style: inter(10, weight: 700, color: const Color(0xFF9A9A9A))),
                  const SizedBox(height: 10),
                  FittedBox(
                    child: Text(bookingCode, style: inter(23, color: p.text)),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Show this at the host table when you arrive.',
                    style: inter(11, color: const Color(0xFF9A9A9A)),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: PinkButton(
                label: 'Remind Me',
                icon: Icons.calendar_month_outlined,
                height: 40,
                onTap: () {
                  state.setReminder();
                  openInTab(context, 3, const ReminderSetScreen());
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: PinkButton(label: 'Re-schedule', filled: false, height: 40, onTap: state.reschedule),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () {
            final cancelled = state.cancelBooking();
            if (cancelled != null) openInTab(context, 2, CancelledScreen(booking: cancelled));
          },
          child: Text('Cancel booking', style: inter(13, weight: 700, color: Palette.pink)),
        ),
      ],
    );
  }
}
