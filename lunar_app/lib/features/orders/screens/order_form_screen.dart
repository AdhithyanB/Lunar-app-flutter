// lib/features/orders/screens/order_form_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/order_provider.dart';
import '../models/order_model.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../core/theme/app_theme.dart';

class OrderFormScreen extends ConsumerStatefulWidget {
  const OrderFormScreen({super.key});

  @override
  ConsumerState<OrderFormScreen> createState() =>
      _OrderFormScreenState();
}

class _OrderFormScreenState
    extends ConsumerState<OrderFormScreen> {
  final _formKey     = GlobalKey<FormState>();
  final _notesCtrl   = TextEditingController();
  final _addressCtrl = TextEditingController();
  bool _useProfileAddress = true;

  String _userName       = '';
  String _userPhone      = '';
  String _profileAddress = '';

  @override
  void dispose() {
    _notesCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final cart = ref.read(cartProvider);
    if (cart.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(
        content: Text('Your order is empty'),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
      ));
      return;
    }

    final address = _useProfileAddress
        ? _profileAddress
        : _addressCtrl.text.trim();

    if (address.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(
        content: Text('Please enter a delivery address'),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
      ));
      return;
    }

    final orderId = await ref
        .read(placeOrderProvider.notifier)
        .placeOrder(
          userName:        _userName,
          userPhone:       _userPhone,
          deliveryAddress: address,
          items:           cart,
          notes: _notesCtrl.text.trim().isNotEmpty
              ? _notesCtrl.text.trim()
              : null,
        );

    if (!mounted) return;

    if (orderId != null) {
      ref.read(placeOrderProvider.notifier).reset();
      context.go('/order-confirmation', extra: {
        'orderId':         orderId,
        'userName':        _userName,
        'userPhone':       _userPhone,
        'deliveryAddress': address,
        'items':           cart,
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart       = ref.watch(cartProvider);
    final orderState = ref.watch(placeOrderProvider);
    final userAsync  = ref.watch(userProfileProvider);

    ref.listen<PlaceOrderState>(placeOrderProvider,
        (_, next) {
      if (next.error != null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(
          content: Text(next.error!),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ));
        ref.read(placeOrderProvider.notifier).reset();
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Order'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios,
              size: 18),
          onPressed: () => context.pop(),
        ),
      ),
      body: userAsync.when(
        data: (user) {
          if (user == null) {
            return const Center(
              child: Text('Please login again',
                  style: TextStyle(
                      color: AppColors.textSecondary)),
            );
          }

          _userName       = user.name;
          _userPhone      = user.phone;
          _profileAddress =
              '${user.address}, ${user.city} - ${user.pincode}';

          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [

                // ── Items ────────────────────────────
                Text('Items',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge),
                const SizedBox(height: 12),

                if (cart.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.bgCard,
                      borderRadius:
                          BorderRadius.circular(12),
                      border: Border.all(
                          color: AppColors.divider),
                    ),
                    child: Column(children: [
                      const Icon(
                          Icons.shopping_bag_outlined,
                          color: AppColors.textHint,
                          size: 40),
                      const SizedBox(height: 8),
                      Text('No items in order',
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: () =>
                            context.go('/catalogue'),
                        child: const Text(
                            'Browse Catalogue'),
                      ),
                    ]),
                  )
                else ...[
                  ...cart.map((item) => _OrderItemTile(
                        item: item,
                        onRemove: () => ref
                            .read(cartProvider.notifier)
                            .removeItem(item.productId),
                        onQtyChange: (q) => ref
                            .read(cartProvider.notifier)
                            .updateQuantity(
                                item.productId, q),
                      )),

                  const SizedBox(height: 8),

                  // ── Total grams summary ────────────
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: AppColors.bgCard,
                      borderRadius:
                          BorderRadius.circular(12),
                      border: Border.all(
                          color: AppColors.goldDark
                              .withValues(alpha: 0.5)),
                    ),
                    child: Row(children: [
                      const Icon(Icons.scale_outlined,
                          color: AppColors.gold,
                          size: 20),
                      const SizedBox(width: 10),
                      Text('Total Weight',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium),
                      const Spacer(),
                      Text(
                        '${ref.watch(cartProvider.notifier).totalGrams.toStringAsFixed(0)} grams',
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(
                              color: AppColors.gold,
                              fontSize: 18,
                            ),
                      ),
                    ]),
                  ),
                ],

                const SizedBox(height: 24),

                // ── Delivery address ──────────────────
                Text('Delivery Address',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge),
                const SizedBox(height: 12),

                Row(children: [
                  Switch(
                    value: _useProfileAddress,
                    activeColor: AppColors.gold,
                    onChanged: (v) => setState(
                        () => _useProfileAddress = v),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text('Use my saved address',
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium),
                  ),
                ]),

                if (_useProfileAddress)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.bgCard,
                      borderRadius:
                          BorderRadius.circular(12),
                      border: Border.all(
                          color: AppColors.divider),
                    ),
                    child: Row(children: [
                      const Icon(Icons.home_outlined,
                          color: AppColors.gold,
                          size: 18),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          user.address.isNotEmpty
                              ? _profileAddress
                              : 'No address saved. Please update your profile.',
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium,
                        ),
                      ),
                    ]),
                  )
                else ...[
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _addressCtrl,
                    maxLines: 3,
                    style: const TextStyle(
                        color: AppColors.textPrimary),
                    decoration: const InputDecoration(
                      hintText:
                          'Enter delivery address…',
                      prefixIcon: Icon(
                          Icons.location_on_outlined),
                    ),
                    validator: (v) {
                      if (!_useProfileAddress &&
                          (v == null ||
                              v.trim().isEmpty)) {
                        return 'Enter delivery address';
                      }
                      return null;
                    },
                  ),
                ],

                const SizedBox(height: 20),

                // ── Notes ─────────────────────────────
                Text('Special Instructions (optional)',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _notesCtrl,
                  maxLines: 3,
                  style: const TextStyle(
                      color: AppColors.textPrimary),
                  decoration: const InputDecoration(
                      hintText:
                          'Any special requests…'),
                ),

                const SizedBox(height: 32),

                // ── Place order button ─────────────────
                ElevatedButton.icon(
                  onPressed:
                      (orderState.isLoading ||
                              cart.isEmpty)
                          ? null
                          : _placeOrder,
                  icon: orderState.isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child:
                              CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation(
                                    AppColors.bgDark),
                          ))
                      : const Icon(
                          Icons.check_circle_outline),
                  label: const Text('PLACE ORDER'),
                ),

                const SizedBox(height: 16),
              ],
            ),
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation(
                  AppColors.gold)),
        ),
        error: (e, _) => Center(
            child: Text('Error: $e',
                style: const TextStyle(
                    color: AppColors.error))),
      ),
    );
  }
}

// ── Order Item Tile ───────────────────────────────────────────────────────────
class _OrderItemTile extends StatelessWidget {
  final OrderItem item;
  final VoidCallback onRemove;
  final void Function(double) onQtyChange;
  const _OrderItemTile({
    required this.item,
    required this.onRemove,
    required this.onQtyChange,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(children: [
        Expanded(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(item.productName,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium),
              const SizedBox(height: 4),
              // Gross weight
              if (item.grossWeight.isNotEmpty)
                Text(
                  'GW: ${item.grossWeight}g',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                ),
              // Net weight
              if (item.netWeight.isNotEmpty)
                Text(
                  'NW: ${item.netWeight}g',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(
                        fontSize: 12,
                        color: AppColors.gold,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              // Quantity
              Text(
                'Qty: ${item.quantity.toStringAsFixed(0)} ${item.unit}',
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(fontSize: 12),
              ),
            ],
          ),
        ),
        Row(children: [
          _SmallBtn(
              icon: Icons.remove,
              onTap: () =>
                  onQtyChange(item.quantity - 1)),
          Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: 10),
            child: Text(
                item.quantity.toStringAsFixed(0),
                style: Theme.of(context)
                    .textTheme
                    .titleMedium),
          ),
          _SmallBtn(
              icon: Icons.add,
              onTap: () =>
                  onQtyChange(item.quantity + 1)),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onRemove,
            child: const Icon(Icons.delete_outline,
                color: AppColors.error, size: 20),
          ),
        ]),
      ]),
    );
  }
}

class _SmallBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _SmallBtn(
      {required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: AppColors.bgElevated,
            borderRadius: BorderRadius.circular(6),
            border:
                Border.all(color: AppColors.divider),
          ),
          child: Icon(icon,
              size: 14,
              color: AppColors.textPrimary),
        ),
      );
}
