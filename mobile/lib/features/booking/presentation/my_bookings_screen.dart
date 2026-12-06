import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/editorial_widgets.dart';
import '../data/booking_provider.dart';

class MyBookingsScreen extends ConsumerWidget {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookings = ref.watch(bookingsProvider);
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('My Bookings')),
      body: bookings.isEmpty
          ? EmptyStateView(
              icon: Icons.receipt_long_outlined,
              title: 'No reservations yet',
              subtitle: 'Book a guided tour, mountain resort, or 4x4 vehicle to see your itinerary receipts here.',
              actionLabel: 'Browse Guided Tours',
              onAction: () => context.go('/tours'),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: bookings.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (ctx, idx) {
                final b = bookings[idx];
                final canCancel = b.status != 'cancelled';

                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              b.id,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: p.primary,
                              ),
                            ),
                            StatusChip(label: b.status, statusType: b.status),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(b.itemTitle, style: textTheme.titleLarge),
                        const SizedBox(height: 4),
                        Text(
                          '${AppFormatters.dateRange(b.startDate, b.endDate)} · ${b.guests} guest(s)',
                          style: textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Traveller: ${b.travelerName} · Payment: ${b.paymentMethod.toUpperCase()} (${b.paymentReference})',
                          style: textTheme.bodySmall,
                        ),
                        const SizedBox(height: 12),
                        Divider(color: p.borderSubtle),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              AppFormatters.pkr(b.totalPkr),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: p.textPrimary,
                              ),
                            ),
                            if (canCancel)
                              TextButton.icon(
                                onPressed: () => _confirmCancel(context, ref, b.id),
                                icon: Icon(Icons.cancel_outlined,
                                    size: 16, color: p.ruby),
                                label: Text(
                                  'Cancel Booking',
                                  style: TextStyle(
                                    color: p.ruby,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  void _confirmCancel(BuildContext context, WidgetRef ref, String bookingId) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Reservation?'),
        content: Text('Are you sure you want to cancel booking $bookingId?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Keep Booking'),
          ),
          FilledButton(
            onPressed: () {
              ref.read(bookingsProvider.notifier).cancelBooking(bookingId);
              Navigator.pop(ctx);
            },
            child: const Text('Confirm Cancel'),
          ),
        ],
      ),
    );
  }
}
