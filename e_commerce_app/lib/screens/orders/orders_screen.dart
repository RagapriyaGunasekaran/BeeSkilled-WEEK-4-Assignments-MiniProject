import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../services/order_service.dart';
import '../../models/order.dart' as app_order;

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final orderService = OrderService();

    return Scaffold(
      appBar: AppBar(
  title: const Text('My Orders'),
  leading: IconButton(
    icon: const Icon(Icons.arrow_back_ios_rounded),
    onPressed: () {
      // If can pop, pop. Otherwise go home.
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/home');
      }
    },
  ),
),
      body: StreamBuilder<List<app_order.Order>>(
        stream: orderService.getUserOrders(authProvider.user!.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(
                    color: AppColors.mochaBerry));
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline,
                        size: 60, color: AppColors.error),
                    const SizedBox(height: 12),
                    Text('Something went wrong',
                        style: Theme.of(context).textTheme.titleMedium),
                  ],
                ),
              ),
            );
          }

          final orders = snapshot.data ?? [];

          if (orders.isEmpty) {
            return _buildEmptyOrders(context);
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              return _OrderCard(order: orders[index]);
            },
          );
        },
      ),
    );
  }

  Widget _buildEmptyOrders(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.receipt_long_outlined,
              size: 90,
              color: AppColors.mochaBerry.withOpacity(0.3)),
          const SizedBox(height: 16),
          Text('No orders yet',
              style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text('Your placed orders will appear here',
              style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
                minimumSize: const Size(180, 48)),
            onPressed: () => context.go('/home'),
            icon: const Icon(Icons.shopping_bag_outlined),
            label: const Text('Start Shopping'),
          ),
        ],
      ),
    );
  }
}

// ── Order Card ────────────────────────────────────────────────────────────────

class _OrderCard extends StatelessWidget {
  final app_order.Order order;

  const _OrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Theme(
        data: Theme.of(context)
            .copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          childrenPadding:
              const EdgeInsets.fromLTRB(16, 0, 16, 16),
          leading: _StatusIcon(status: order.status),
          title: Text(
            'Order #${order.id.substring(0, 8).toUpperCase()}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Text(
                DateFormat('dd MMM yyyy  •  hh:mm a')
                    .format(order.createdAt),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 6),
              _StatusBadge(
                  status: order.status, label: order.statusLabel),
            ],
          ),
          trailing: Text(
            '₹${order.totalAmount.toStringAsFixed(0)}',
            style: const TextStyle(
              color: AppColors.mochaBerry,
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
          children: [
            const Divider(),
            const SizedBox(height: 8),

            // Order items
            ...order.items.map((item) => _OrderItemRow(item: item)),

            const Divider(),
            const SizedBox(height: 8),

            // Shipping address
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.location_on_outlined,
                    size: 18, color: AppColors.mochaBerry),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Shipping Address',
                          style: Theme.of(context).textTheme.labelLarge),
                      const SizedBox(height: 2),
                      Text(order.shippingAddress,
                          style: Theme.of(context).textTheme.bodyMedium),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Payment method
            Row(
              children: [
                const Icon(Icons.payment_outlined,
                    size: 18, color: AppColors.mochaBerry),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Payment',
                        style: Theme.of(context).textTheme.labelLarge),
                    const SizedBox(height: 2),
                    Text(order.paymentMethod,
                        style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Timeline
            _OrderTimeline(status: order.status),
          ],
        ),
      ),
    );
  }
}

// ── Order Item Row ────────────────────────────────────────────────────────────

class _OrderItemRow extends StatelessWidget {
  final app_order.OrderItem item;

  const _OrderItemRow({required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              item.productImage,
              width: 50,
              height: 50,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 50,
                height: 50,
                color: AppColors.softVanilla,
                child: const Icon(Icons.image_not_supported_outlined,
                    size: 20, color: AppColors.warmGrey),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.productName,
                    style: Theme.of(context).textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                Text(
                  '${item.quantity} × ₹${item.price.toStringAsFixed(0)}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          Text(
            '₹${item.subtotal.toStringAsFixed(0)}',
            style: const TextStyle(
              color: AppColors.mochaBerry,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Status Badge ──────────────────────────────────────────────────────────────

class _StatusBadge extends StatelessWidget {
  final app_order.OrderStatus status;
  final String label;

  const _StatusBadge({required this.status, required this.label});

  Color get _color {
    switch (status) {
      case app_order.OrderStatus.pending:
        return AppColors.warning;
      case app_order.OrderStatus.confirmed:
        return AppColors.info;
      case app_order.OrderStatus.shipped:
        return const Color(0xFF7B1FA2);
      case app_order.OrderStatus.delivered:
        return AppColors.success;
      case app_order.OrderStatus.cancelled:
        return AppColors.error;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: _color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

// ── Status Icon ───────────────────────────────────────────────────────────────

class _StatusIcon extends StatelessWidget {
  final app_order.OrderStatus status;

  const _StatusIcon({required this.status});

  IconData get _icon {
    switch (status) {
      case app_order.OrderStatus.pending:
        return Icons.access_time_rounded;
      case app_order.OrderStatus.confirmed:
        return Icons.check_circle_outline_rounded;
      case app_order.OrderStatus.shipped:
        return Icons.local_shipping_outlined;
      case app_order.OrderStatus.delivered:
        return Icons.done_all_rounded;
      case app_order.OrderStatus.cancelled:
        return Icons.cancel_outlined;
    }
  }

  Color get _color {
    switch (status) {
      case app_order.OrderStatus.pending:
        return AppColors.warning;
      case app_order.OrderStatus.confirmed:
        return AppColors.info;
      case app_order.OrderStatus.shipped:
        return const Color(0xFF7B1FA2);
      case app_order.OrderStatus.delivered:
        return AppColors.success;
      case app_order.OrderStatus.cancelled:
        return AppColors.error;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: _color.withOpacity(0.12),
        shape: BoxShape.circle,
      ),
      child: Icon(_icon, color: _color, size: 22),
    );
  }
}

// ── Order Timeline ────────────────────────────────────────────────────────────

class _OrderTimeline extends StatelessWidget {
  final app_order.OrderStatus status;

  const _OrderTimeline({required this.status});

  static const List<app_order.OrderStatus> _steps = [
    app_order.OrderStatus.pending,
    app_order.OrderStatus.confirmed,
    app_order.OrderStatus.shipped,
    app_order.OrderStatus.delivered,
  ];

  bool _isCompleted(app_order.OrderStatus step) {
    if (status == app_order.OrderStatus.cancelled) return false;
    return _steps.indexOf(step) <= _steps.indexOf(status);
  }

  String _stepLabel(app_order.OrderStatus step) {
    switch (step) {
      case app_order.OrderStatus.pending:
        return 'Placed';
      case app_order.OrderStatus.confirmed:
        return 'Confirmed';
      case app_order.OrderStatus.shipped:
        return 'Shipped';
      case app_order.OrderStatus.delivered:
        return 'Delivered';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (status == app_order.OrderStatus.cancelled) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.error.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Row(
          children: [
            Icon(Icons.cancel_outlined,
                color: AppColors.error, size: 20),
            SizedBox(width: 8),
            Text('This order was cancelled',
                style: TextStyle(
                    color: AppColors.error,
                    fontWeight: FontWeight.w500)),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Order Progress',
            style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 12),
        Row(
          children: List.generate(_steps.length * 2 - 1, (index) {
            if (index.isOdd) {
              final stepIndex = index ~/ 2;
              final filled = _isCompleted(_steps[stepIndex + 1]);
              return Expanded(
                child: Container(
                  height: 3,
                  color: filled
                      ? AppColors.mochaBerry
                      : AppColors.mochaBerry.withOpacity(0.2),
                ),
              );
            }
            final stepIndex = index ~/ 2;
            final step = _steps[stepIndex];
            final completed = _isCompleted(step);
            final isCurrent = step == status;

            return Column(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: completed
                        ? AppColors.mochaBerry
                        : AppColors.mochaBerry.withOpacity(0.15),
                    shape: BoxShape.circle,
                    border: isCurrent
                        ? Border.all(
                            color: AppColors.mochaBerry, width: 2)
                        : null,
                  ),
                  child: Icon(
                    completed ? Icons.check_rounded : Icons.circle,
                    color: completed
                        ? Colors.white
                        : AppColors.mochaBerry.withOpacity(0.3),
                    size: completed ? 16 : 8,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _stepLabel(step),
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: isCurrent
                        ? FontWeight.w700
                        : FontWeight.normal,
                    color: completed
                        ? AppColors.mochaBerry
                        : AppColors.warmGrey,
                  ),
                ),
              ],
            );
          }),
        ),
      ],
    );
  }
}