import 'package:flutter/material.dart';

import '../transitions.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'activity.dart';
import 'login.dart';
import 'routes.dart';
import 'settings.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = Palette.of(context);
    final rows = <(IconData, String, VoidCallback)>[
      (
        Icons.settings_outlined,
        'Settings',
        () => Navigator.of(context).push(motionRoute<void>(builder: (_) => const SettingsScreen())),
      ),
      (Icons.bookmark, 'Saved Menus', () => openInTab(context, 3, const SavedMenusScreen())),
      (Icons.notifications_none, 'Notifications', () => openInTab(context, 3, const NotificationsScreen())),
      (Icons.menu_book_outlined, 'My Bookings', () => state.selectTab(2)),
    ];
    Widget counter(int value, String label) => Expanded(
      child: Container(
        height: 96,
        decoration: BoxDecoration(
          color: p.surface,
          border: Border.all(color: const Color(0xFF515151)),
          borderRadius: BorderRadius.circular(17),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('$value', style: inter(27, color: Palette.green)),
            Text(label, style: inter(11, color: p.faint)),
          ],
        ),
      ),
    );
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
        children: [
          Text('Profile', style: inter(27, color: p.text)),
          const SizedBox(height: 20),
          Row(
            children: [
              Icon(Icons.account_circle, size: 108, color: p.text),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(state.userName, style: inter(21, color: p.text)),
                    const SizedBox(height: 6),
                    Text(
                      state.email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: inter(11, color: p.faint),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              counter(5, 'Visits'),
              const SizedBox(width: 14),
              counter(state.booking == null ? 3 : 4, 'Upcoming'),
            ],
          ),
          const SizedBox(height: 20),
          for (final (icon, label, onTap) in rows)
            Padding(
              padding: const EdgeInsets.only(bottom: 13),
              child: AppCard(
                radius: 12,
                onTap: onTap,
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 19),
                child: Row(
                  children: [
                    Icon(icon, color: Palette.pink),
                    const SizedBox(width: 18),
                    Text(label, style: inter(16, color: p.text)),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 14),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: p == Palette.dark ? const Color(0xFF2C2C2C) : p.surface,
              foregroundColor: Palette.pink,
              side: p == Palette.dark ? null : const BorderSide(color: Colors.black),
              minimumSize: const Size.fromHeight(44),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () => Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
              motionRoute<void>(motion: Motion.signOut, builder: (_) => const LoginScreen()),
              (_) => false,
            ),
            child: Text('Sign Out', style: inter(16, weight: 700, color: Palette.pink)),
          ),
        ],
      ),
    );
  }
}
