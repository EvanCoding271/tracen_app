import 'package:flutter/material.dart';

import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'cart.dart';
import 'flow_page.dart';
import 'routes.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = Palette.of(context);
    Widget item(String title, String body, {String? when, VoidCallback? onTap}) => FlowCard(
      onTap: onTap,
      children: [
        Text(title, style: inter(14, weight: 600, color: p.text)),
        const SizedBox(height: 6),
        Text(body, style: inter(11, color: p.muted)),
        if (when != null) ...[const SizedBox(height: 8), Text(when, style: inter(10, color: Palette.pink))],
      ],
    );
    final ordered = state.pickupOrderedAt;
    return FlowPage(
      title: 'Notifications',
      subtitle: 'Updates about orders, bookings, and rewards.',
      buttonLabel: 'Set a reminder',
      onButton: () {
        if (state.booking == null) {
          showMessage(context, 'Confirm a booking first.');
          return;
        }
        state.setReminder();
        openInTab(context, 3, const ReminderSetScreen());
      },
      children: [
        if (state.booking != null)
          item('Booking confirmed', 'Your table reservation is confirmed.', onTap: () => goToTab(context, 2)),
        if (ordered != null)
          item(
            'Pickup order received',
            'Your order is being prepared.',
            when: 'Today • ${TimeOfDay.fromDateTime(ordered).format(context)}',
            onTap: () => openInTab(context, 0, const PickupConfirmedScreen()),
          ),
        item(
          'Reservation reminder',
          state.reminderSet ? 'Your reminder is set.' : 'Get a reminder before your reservation.',
        ),
      ],
    );
  }
}

// This screen could not be read from Figma (request limit), so its layout and
// wording follow the other confirmation screens.
class ReminderSetScreen extends StatelessWidget {
  const ReminderSetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FlowPage(
      title: 'Reminder set',
      subtitle: 'For your upcoming reservation.',
      buttonLabel: 'Done',
      onButton: () => openInTab(context, 3, const NotificationsScreen(), fresh: true),
      children: const [
        SuccessCard(
          title: "You're all set!",
          message: 'This demo records the reminder but does not send a phone notification.',
        ),
      ],
    );
  }
}

class SavedMenusScreen extends StatelessWidget {
  const SavedMenusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = Palette.of(context);
    final List<Dish> saved = dishes.where((d) => state.saved.contains(d.world)).toList();
    return FlowPage(
      title: 'Saved menus',
      subtitle: 'Your bookmarked themed dishes in one place.',
      buttonLabel: 'Browse themed menus',
      onButton: () => openThemedMenu(context, null),
      children: [
        if (saved.isEmpty)
          Text(
            'Nothing saved yet. Tap the heart on a dish page to save it.',
            style: inter(13, color: p.muted),
          ),
        for (final dish in saved)
          FlowCard(
            onTap: () => openDish(context, dish),
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Art(dish.heroImage, width: 88, height: 88),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(dish.name, style: inter(15, weight: 600, color: p.text)),
                        const SizedBox(height: 4),
                        Text(dish.menuName, style: inter(11, color: p.muted)),
                        const SizedBox(height: 10),
                        Text('₱${dish.price}', style: inter(13, weight: 700, color: Palette.pink)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
      ],
    );
  }
}
