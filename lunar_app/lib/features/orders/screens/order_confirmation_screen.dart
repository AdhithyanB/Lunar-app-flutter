// lib/features/orders/screens/order_confirmation_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/order_model.dart';
import '../../../core/theme/app_theme.dart';

class OrderConfirmationScreen extends StatefulWidget {
  final String orderId;
  final String userName;
  final String userPhone;
  final String deliveryAddress;
  final List<OrderItem> items;
  final double totalAmount;

  const OrderConfirmationScreen({
    super.key,
    required this.orderId,
    this.userName        = '',
    this.userPhone       = '',
    this.deliveryAddress = '',
    this.items           = const [],
    this.totalAmount     = 0,
  });

  @override
  State<OrderConfirmationScreen> createState() =>
      _OrderConfirmationScreenState();
}

class _OrderConfirmationScreenState
    extends State<OrderConfirmationScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;
  late final Animation<double> _fade;

  static const String _storeNumber = '919677198025';
  bool _whatsappSent = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 700));
    _scale = Tween<double>(begin: 0.3, end: 1).animate(
        CurvedAnimation(
            parent: _ctrl,
            curve: Curves.easeOutBack));
    _fade = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(
            parent: _ctrl, curve: Curves.easeIn));
    _ctrl.forward();

    // Auto open WhatsApp after animation
    Future.delayed(const Duration(milliseconds: 1400),
        _sendWhatsApp);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  String _buildMessage() {
    final itemsText = widget.items.isNotEmpty
        ? widget.items
            .map((i) =>
    '  • ${i.productName} x ${i.quantity.toStringAsFixed(0)}g')
            .join('\n')
        : '  • (no items)';

    return '*New Order - Lunar Jewellers*\n\n'
        '*Order ID:* #${widget.orderId}\n'
        '*Customer:* ${widget.userName}\n'
        '*Phone:* ${widget.userPhone}\n'
        '*Address:* ${widget.deliveryAddress}\n\n'
        '*Items:*\n$itemsText\n\n'
        '*Total Weight: ${widget.items.fold(0.0, (sum, i) => sum + i.quantity).toStringAsFixed(0)} grams*\n\n'
        'Please confirm this order. Thank you!';
  }

  Future<void> _sendWhatsApp() async {
    if (!mounted) return;
    try {
      final message =
          Uri.encodeComponent(_buildMessage());
      final url = Uri.parse(
          'https://wa.me/$_storeNumber?text=$message');
      if (await canLaunchUrl(url)) {
        await launchUrl(url,
            mode: LaunchMode.externalApplication);
        if (mounted) {
          setState(() => _whatsappSent = true);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                  'WhatsApp not installed. Please contact the store directly.'),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('WhatsApp error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (_, __) =>
          context.go('/home'),
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(children: [
              const Spacer(),

              // ── Success icon ─────────────────────
              ScaleTransition(
                scale: _scale,
                child: FadeTransition(
                  opacity: _fade,
                  child: Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: AppColors.gold,
                          width: 2),
                      color: AppColors.bgCard,
                    ),
                    child: const Icon(Icons.check,
                        color: AppColors.gold,
                        size: 54),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              FadeTransition(
                opacity: _fade,
                child: Column(children: [
                  Text('Order Placed!',
                      style: Theme.of(context)
                          .textTheme
                          .displayMedium),
                  const SizedBox(height: 8),
                  Text(
                    'Thank you for choosing\nLunar Jewellers.',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),

                  // ── Order ID ───────────────────
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.bgCard,
                      borderRadius:
                          BorderRadius.circular(14),
                      border: Border.all(
                          color: AppColors.goldDark
                              .withValues(
                                  alpha: 0.5)),
                    ),
                    child: Column(children: [
                      Text('Order ID',
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                  fontSize: 12)),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.center,
                        children: [
                          Text(
                            '#${widget.orderId}',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  color:
                                      AppColors.gold,
                                  fontSize: 22,
                                  letterSpacing: 2,
                                ),
                          ),
                          const SizedBox(width: 10),
                          GestureDetector(
                            onTap: () {
                              Clipboard.setData(
                                  ClipboardData(
                                      text: widget
                                          .orderId));
                              ScaffoldMessenger.of(
                                      context)
                                  .showSnackBar(
                                const SnackBar(
                                  content: Text(
                                      'Order ID copied'),
                                  behavior:
                                      SnackBarBehavior
                                          .floating,
                                ),
                              );
                            },
                            child: const Icon(
                                Icons.copy,
                                size: 16,
                                color: AppColors
                                    .textSecondary),
                          ),
                        ],
                      ),
                    ]),
                  ),

                  const SizedBox(height: 12),

                  // ── WhatsApp status ────────────
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF075E54)
                          .withValues(alpha: 0.15),
                      borderRadius:
                          BorderRadius.circular(12),
                      border: Border.all(
                          color:
                              const Color(0xFF25D366)
                                  .withValues(
                                      alpha: 0.4)),
                    ),
                    child: Row(children: [
                      Icon(
                        _whatsappSent
                            ? Icons.check_circle
                            : Icons
                                .chat_bubble_outline,
                        color:
                            const Color(0xFF25D366),
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _whatsappSent
                              ? 'Store notified via WhatsApp'
                              : 'Opening WhatsApp…',
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                fontSize: 13,
                                color: const Color(
                                    0xFF25D366),
                              ),
                        ),
                      ),
                    ]),
                  ),

                  const SizedBox(height: 12),

                  // ── What happens next ──────────
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.bgCard,
                      borderRadius:
                          BorderRadius.circular(14),
                      border: Border.all(
                          color: AppColors.divider),
                    ),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: const [
                        _NextStep(
                          icon: Icons
                              .notifications_outlined,
                          text:
                              'You will be notified when your order is confirmed.',
                        ),
                        _NextStep(
                          icon: Icons
                              .local_shipping_outlined,
                          text:
                              'Your order will be delivered to your address.',
                          isLast: true,
                        ),
                      ],
                    ),
                  ),
                ]),
              ),

              const Spacer(),

              // ── Buttons ──────────────────────────
              ElevatedButton(
                onPressed: () =>
                    context.go('/orders'),
                child: const Text('TRACK MY ORDER'),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: () => context.go('/home'),
                child: const Text('BACK TO HOME'),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: _sendWhatsApp,
                icon: const Icon(
                    Icons.chat_bubble_outline,
                    color: Color(0xFF25D366),
                    size: 16),
                label: const Text(
                  'Resend to WhatsApp',
                  style: TextStyle(
                      color: Color(0xFF25D366),
                      fontSize: 13),
                ),
              ),
              const SizedBox(height: 8),
            ]),
          ),
        ),
      ),
    );
  }
}

// ── Next Step widget ──────────────────────────────────────────────────────────
class _NextStep extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool isLast;
  const _NextStep({
    required this.icon,
    required this.text,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding:
            EdgeInsets.only(bottom: isLast ? 0 : 10),
        child: Row(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Icon(icon,
                color: AppColors.gold, size: 16),
            const SizedBox(width: 10),
            Expanded(
              child: Text(text,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(fontSize: 13)),
            ),
          ],
        ),
      );
}
