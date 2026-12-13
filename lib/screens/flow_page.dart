import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets.dart';

/// Title, divider, scrolling content and a main button pinned to the bottom.
class FlowPage extends StatelessWidget {
  const FlowPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
    this.buttonLabel,
    this.onButton,
  });

  final String title, subtitle;
  final List<Widget> children;
  final String? buttonLabel;
  final VoidCallback? onButton;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
            child: Row(
              children: [
                if (Navigator.of(context).canPop()) ...[
                  RoundButton(
                    icon: Icons.chevron_left,
                    label: 'Back',
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: inter(24, weight: 700, color: p.text)),
                      Text(subtitle, style: inter(12, color: p.muted)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, indent: 18, endIndent: 18, color: p.border),
          Expanded(
            child: ListView(padding: const EdgeInsets.fromLTRB(18, 20, 18, 20), children: children),
          ),
          if (buttonLabel != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
              child: SizedBox(
                width: double.infinity,
                child: PinkButton(label: buttonLabel!, height: 50, onTap: onButton),
              ),
            ),
        ],
      ),
    );
  }
}

/// A full-width card with its content left aligned, followed by a gap.
class FlowCard extends StatelessWidget {
  const FlowCard({super.key, required this.children, this.onTap});
  final List<Widget> children;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: AppCard(
        radius: 16,
        padding: const EdgeInsets.all(16),
        onTap: onTap,
        child: SizedBox(
          width: double.infinity,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
        ),
      ),
    );
  }
}

/// Small capital heading inside a card.
class FlowLabel extends StatelessWidget {
  const FlowLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(text, style: inter(11, weight: 700, color: Palette.of(context).muted)),
  );
}

/// Label on the left, amount on the right.
class AmountRow extends StatelessWidget {
  const AmountRow(this.label, this.amount, {super.key, this.strong = false});
  final String label, amount;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: inter(strong ? 15 : 13, weight: strong ? 600 : 400, color: strong ? p.text : p.muted),
            ),
          ),
          Text(
            amount,
            style: inter(strong ? 18 : 13, weight: strong ? 700 : 500, color: strong ? Palette.pink : p.text),
          ),
        ],
      ),
    );
  }
}

/// Green tick with a headline and a short explanation.
class SuccessCard extends StatelessWidget {
  const SuccessCard({super.key, required this.title, required this.message});
  final String title, message;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return FlowCard(
      children: [
        const SizedBox(height: 8),
        const Center(
          child: CircleAvatar(
            radius: 41,
            backgroundColor: Palette.green,
            child: Icon(Icons.check, size: 44, color: Color(0xFF080A12)),
          ),
        ),
        const SizedBox(height: 22),
        Text(title, style: inter(22, weight: 700, color: p.text)),
        const SizedBox(height: 10),
        Text(message, style: inter(13, color: p.muted, height: 1.45)),
        const SizedBox(height: 14),
      ],
    );
  }
}
