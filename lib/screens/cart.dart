import 'package:flutter/material.dart';

import '../transitions.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'dine_in.dart';
import 'flow_page.dart';
import 'routes.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = Palette.of(context);
    if (state.order.isEmpty) {
      return FlowPage(
        title: 'Your cart',
        subtitle: 'Review your dishes before checkout.',
        buttonLabel: 'Browse themed menus',
        onButton: () => openThemedMenu(context, null),
        children: [Text('Your cart is empty.', style: inter(14, color: p.muted))],
      );
    }
    return FlowPage(
      title: 'Your cart',
      subtitle: 'Review your dishes before checkout.',
      buttonLabel: 'Proceed to checkout',
      onButton: () =>
          Navigator.of(context)
              .push(motionRoute<void>(motion: Motion.fade, builder: (_) => const CheckoutScreen())),
      children: [
        for (final line in state.order)
          FlowCard(
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Art(line.dish.heroImage, width: 82, height: 82),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(line.dish.name, style: inter(15, weight: 600, color: p.text)),
                        const SizedBox(height: 4),
                        Text(line.dish.menuName, style: inter(11, color: p.muted)),
                        const SizedBox(height: 10),
                        Text('₱${line.total}', style: inter(14, weight: 700, color: Palette.pink)),
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      IconButton(
                        tooltip: 'Remove ${line.dish.name}',
                        onPressed: () => state.removeLine(line),
                        icon: Icon(Icons.close, size: 18, color: p.muted),
                      ),
                      Pill('Qty ${line.quantity}', accent: true),
                    ],
                  ),
                ],
              ),
            ],
          ),
        FlowCard(
          children: [
            AmountRow('Subtotal', '₱${state.orderTotal}'),
            const AmountRow('Service fee', '₱0.00'),
            Divider(color: p.border),
            AmountRow('Total', '₱${state.orderTotal}', strong: true),
          ],
        ),
      ],
    );
  }
}

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  bool _dineIn = false;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = Palette.of(context);
    Widget mode(String label, bool dineIn) => Expanded(
      child: PinkButton(
        label: label,
        filled: _dineIn == dineIn,
        height: 36,
        onTap: () => setState(() => _dineIn = dineIn),
      ),
    );
    return FlowPage(
      title: 'Checkout',
      subtitle: 'Choose how you want to enjoy your order.',
      buttonLabel: _dineIn ? 'Continue to table selection' : 'Continue with pickup',
      onButton: state.order.isEmpty
          ? null
          : () {
              if (_dineIn) {
                openFullScreen(
                  context,
                  DineInScreen(world: state.order.first.dish.world),
                  motion: Motion.fade,
                );
              } else {
                final cartPages = state.tabKeys[1].currentState;
                state.placeOrder();
                openInTab(context, 0, const PickupConfirmedScreen(), fresh: true);
                cartPages?.popUntil((route) => route.isFirst);
              }
            },
      children: [
        FlowCard(
          children: [
            const FlowLabel('ORDER TYPE'),
            Row(children: [mode('Pickup', false), const SizedBox(width: 9), mode('Dine-in', true)]),
            const SizedBox(height: 12),
            Text(
              'Pickup: collect your order at the restaurant. Dine-in: choose a table and time.',
              style: inter(11, color: p.muted, height: 1.45),
            ),
          ],
        ),
        FlowCard(
          children: [
            const FlowLabel('CONTACT DETAILS'),
            Text('Evan Prodigo', style: inter(14, weight: 500, color: p.text)),
            const SizedBox(height: 4),
            Text(state.email, style: inter(11, color: p.muted)),
          ],
        ),
        FlowCard(
          children: [
            const FlowLabel('ORDER SUMMARY'),
            AmountRow('Food subtotal', '₱${state.orderTotal}'),
            AmountRow(
              _dineIn ? 'Due now' : 'Pickup due now',
              _dineIn ? '₱0.00' : '₱${state.orderTotal}',
              strong: true,
            ),
            const SizedBox(height: 6),
            Text(
              'Dine-in meals are paid at the venue. Choose Dine-in to continue to table selection.',
              style: inter(11, color: p.muted, height: 1.45),
            ),
          ],
        ),
      ],
    );
  }
}

class PickupConfirmedScreen extends StatelessWidget {
  const PickupConfirmedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return FlowPage(
      title: 'Order confirmed',
      subtitle: 'Your pickup order has been received.',
      buttonLabel: 'Back to home',
      onButton: () => goToTab(context, 0),
      children: [
        const SuccessCard(
          title: "You're all set!",
          message: 'Your order has been received. Show this screen when you arrive.',
        ),
        FlowCard(
          children: [
            const FlowLabel('PICKUP CODE'),
            Text(AppState.pickupCode, style: inter(22, weight: 700, color: Palette.pink)),
            const SizedBox(height: 6),
            Text('Tracen Restaurant • Main counter', style: inter(12, color: p.text)),
          ],
        ),
      ],
    );
  }
}
