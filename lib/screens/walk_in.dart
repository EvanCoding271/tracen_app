import 'package:flutter/material.dart';

import '../transitions.dart';
import '../theme.dart';
import '../widgets.dart';
import 'flow_page.dart';
import 'routes.dart';

class WalkInScreen extends StatefulWidget {
  const WalkInScreen({super.key});

  @override
  State<WalkInScreen> createState() => _WalkInScreenState();
}

class _WalkInScreenState extends State<WalkInScreen> {
  int _guests = 2;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return FlowPage(
      title: 'Walk-in check-in',
      subtitle: "Let the host know you're here.",
      buttonLabel: 'Request walk-in table',
      onButton: () => Navigator.of(context).pushReplacement(
        motionRoute<void>(
          motion: Motion.fade,
          builder: (_) => WalkInConfirmedScreen(guests: _guests),
        ),
      ),
      children: [
        FlowCard(
          children: [
            Text('TRACEN RestaurGRAND', style: inter(17, weight: 700, color: p.text)),
            const SizedBox(height: 6),
            Text('Walk-ins are subject to table availability.', style: inter(12, color: p.muted)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text('Party size', style: inter(13, color: p.text)),
                ),
                Stepper2(value: _guests, onChanged: (v) => setState(() => _guests = v)),
              ],
            ),
          ],
        ),
        FlowCard(
          children: [
            const FlowLabel('YOUR NAME'),
            Text('Evan Prodigo', style: inter(15, weight: 500, color: p.text)),
            const SizedBox(height: 6),
            Text('A host will confirm your estimated wait.', style: inter(11, color: p.muted)),
          ],
        ),
      ],
    );
  }
}

class WalkInConfirmedScreen extends StatelessWidget {
  const WalkInConfirmedScreen({super.key, required this.guests});
  final int guests;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return FlowPage(
      title: 'Request received',
      subtitle: 'Your walk-in request has been sent to the host.',
      buttonLabel: 'Back to home',
      onButton: () => goToTab(context, 0),
      children: [
        const SuccessCard(
          title: "You're on the list",
          message: 'Please wait near the host stand. The team will confirm your table availability.',
        ),
        FlowCard(
          children: [
            const FlowLabel('PARTY SIZE'),
            Text(guests == 1 ? '1 guest' : '$guests guests', style: inter(14, weight: 600, color: p.text)),
          ],
        ),
      ],
    );
  }
}
