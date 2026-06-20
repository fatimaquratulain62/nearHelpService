import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/booking_model.dart';
import '../viewmodels/booking_viewmodel.dart';
import 'loading_widget.dart';

/// Displays a list of bookings with status management.
/// Used by both providers (to confirm/complete) and customers (to view status).
class BookingListWidget extends StatelessWidget {
  final bool isProvider;

  const BookingListWidget({super.key, this.isProvider = false});

  @override
  Widget build(BuildContext context) {
    return Consumer<BookingViewModel>(
      builder: (context, bookingVM, child) {
        if (bookingVM.isLoading) {
          return const LoadingWidget(message: 'Loading bookings...');
        }

        if (bookingVM.bookings.isEmpty) {
          return const EmptyStateWidget(
            icon: Icons.calendar_today_outlined,
            title: 'No bookings yet',
            subtitle: 'Your bookings will appear here.',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: bookingVM.bookings.length,
          itemBuilder: (context, index) {
            final booking = bookingVM.bookings[index];
            return _BookingCard(
              booking: booking,
              isProvider: isProvider,
            );
          },
        );
      },
    );
  }
}

class _BookingCard extends StatelessWidget {
  final BookingModel booking;
  final bool isProvider;

  const _BookingCard({
    required this.booking,
    required this.isProvider,
  });

  Color _statusColor(String status) {
    switch (status) {
      case BookingStatus.pending:
        return Colors.orange;
      case BookingStatus.confirmed:
        return Colors.blue;
      case BookingStatus.completed:
        return Colors.green;
      case BookingStatus.cancelled:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case BookingStatus.pending:
        return Icons.hourglass_empty;
      case BookingStatus.confirmed:
        return Icons.check_circle_outline;
      case BookingStatus.completed:
        return Icons.task_alt;
      case BookingStatus.cancelled:
        return Icons.cancel_outlined;
      default:
        return Icons.help_outline;
    }
  }

  Color _paymentColor(String paymentStatus) {
    switch (paymentStatus) {
      case 'paid':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'refunded':
        return Colors.blue;
      default:
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM d, yyyy • h:mm a');
    final bookingVM = context.read<BookingViewModel>();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Service name and status badge
            Row(
              children: [
                Expanded(
                  child: Text(
                    booking.serviceName,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _statusColor(booking.status).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _statusColor(booking.status).withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _statusIcon(booking.status),
                        size: 14,
                        color: _statusColor(booking.status),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        booking.status.toUpperCase(),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: _statusColor(booking.status),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Customer / Provider name
            Text(
              isProvider
                  ? 'Customer: ${booking.customerName}'
                  : 'Provider: ${booking.providerName}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
            const SizedBox(height: 4),

            // Date/Time
            Row(
              children: [
                Icon(Icons.access_time, size: 16, color: Colors.grey[500]),
                const SizedBox(width: 4),
                Text(
                  dateFormat.format(booking.dateTime),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),

            // Notes
            if (booking.notes != null && booking.notes!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                'Notes: ${booking.notes}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontStyle: FontStyle.italic,
                      color: Colors.grey[600],
                    ),
              ),
            ],

            // Billing info
            if (booking.amount > 0) ...[
              const Divider(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.receipt_long, size: 16, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Text(
                        'Amount: \$${booking.amount.toStringAsFixed(2)}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: _paymentColor(booking.paymentStatus).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: _paymentColor(booking.paymentStatus).withValues(alpha: 0.4),
                      ),
                    ),
                    child: Text(
                      booking.paymentStatus.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: _paymentColor(booking.paymentStatus),
                      ),
                    ),
                  ),
                ],
              ),
            ],

            // Action buttons (for providers on pending bookings)
            if (isProvider && booking.status == BookingStatus.pending) ...[
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => bookingVM.cancelBooking(booking.bookingId),
                    child: const Text('Decline',
                        style: TextStyle(color: Colors.red)),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () =>
                        bookingVM.confirmBooking(booking.bookingId),
                    child: const Text('Confirm'),
                  ),
                ],
              ),
            ],

            // Complete button for confirmed bookings (provider)
            if (isProvider && booking.status == BookingStatus.confirmed) ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  onPressed: () =>
                      bookingVM.completeBooking(booking.bookingId),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                  child: const Text('Mark Complete'),
                ),
              ),
            ],

            // Cancel button for customers on pending bookings
            if (!isProvider && booking.status == BookingStatus.pending) ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () =>
                      bookingVM.cancelBooking(booking.bookingId),
                  child: const Text('Cancel Booking',
                      style: TextStyle(color: Colors.red)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
