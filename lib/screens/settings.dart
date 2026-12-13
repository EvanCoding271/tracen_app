import 'package:flutter/material.dart';

import '../state.dart';
import '../theme.dart';
import '../widgets.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = Palette.of(context);
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(26, 16, 26, 16),
        children: [
          Row(
            children: [
              RoundButton(
                icon: Icons.chevron_left,
                label: 'Back',
                onTap: () => Navigator.of(context).maybePop(),
              ),
              const SizedBox(width: 12),
              Text('Settings', style: inter(18, color: p.text)),
            ],
          ),
          const SizedBox(height: 18),
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: p.border),
            ),
            title: Text(
              'Lightmode',
              style: TextStyle(
                fontFamily: 'InriaSerif',
                fontWeight: FontWeight.w700,
                fontSize: 15,
                color: p.text,
              ),
            ),
            value: state.themeMode == ThemeMode.light,
            onChanged: state.setLightMode,
          ),
        ],
      ),
    );
  }
}
