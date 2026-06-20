import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:provider/provider.dart';
import '../models/service_model.dart';
import '../models/user_model.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/chat_viewmodel.dart';
import '../views/chat/chat_screen.dart';
import 'review_list_widget.dart';
import 'booking_form_widget.dart';

/// Displays full provider profile with services, ratings, and booking/chat buttons.
class ProviderProfileWidget extends StatelessWidget {
  final ServiceModel service;

  const ProviderProfileWidget({super.key, required this.service});

  @override
  Widget build(BuildContext context) {
    final authVM = context.read<AuthViewModel>();
    final currentUser = authVM.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text(service.providerName),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Service header card
            _buildServiceHeader(context),
            const Divider(height: 1),

            // Action buttons (Book & Chat) — only for customers
            if (currentUser != null && currentUser.isCustomer)
              _buildActionButtons(context, currentUser),

            const Divider(height: 1),

            // Reviews section
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Reviews',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            SizedBox(
              height: 400,
              child: ReviewListWidget(serviceId: service.serviceId),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Provider avatar and name
          Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: Theme.of(context).colorScheme.primary,
                child: Text(
                  service.providerName.isNotEmpty
                      ? service.providerName[0].toUpperCase()
                      : 'P',
                  style: const TextStyle(
                    fontSize: 24,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.providerName,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    Text(
                      service.category,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[600],
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Service name
          Text(
            service.name,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 8),

          // Description
          Text(
            service.description,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.grey[700],
                ),
          ),
          const SizedBox(height: 16),

          // Price and Rating row
          Row(
            children: [
              // Price chip
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.green[300]!),
                ),
                child: Text(
                  '\$${service.price.toStringAsFixed(0)}',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.green[700],
                  ),
                ),
              ),
              const SizedBox(width: 16),

              // Rating
              RatingBarIndicator(
                rating: service.averageRating,
                itemBuilder: (_, __) =>
                    const Icon(Icons.star, color: Colors.amber),
                itemCount: 5,
                itemSize: 22,
              ),
              const SizedBox(width: 8),
              Text(
                '${service.averageRating.toStringAsFixed(1)} (${service.reviewCount})',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),

          // Availability badge
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: service.isAvailable ? Colors.green[50] : Colors.red[50],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              service.isAvailable ? '● Available' : '● Unavailable',
              style: TextStyle(
                color: service.isAvailable ? Colors.green[700] : Colors.red[700],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, UserModel currentUser) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Book Service button
          Expanded(
            child: ElevatedButton.icon(
              onPressed: service.isAvailable
                  ? () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        builder: (_) => BookingFormWidget(service: service),
                      );
                    }
                  : null,
              icon: const Icon(Icons.calendar_today),
              label: const Text('Book Service'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Chat button
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () async {
                final chatVM = context.read<ChatViewModel>();
                final chatId = await chatVM.startChat(
                  currentUserId: currentUser.uid,
                  currentUserName: currentUser.name,
                  otherUserId: service.providerId,
                  otherUserName: service.providerName,
                );
                if (context.mounted) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChatScreen(
                        chatId: chatId,
                        otherUserName: service.providerName,
                        otherUserId: service.providerId,
                      ),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.chat_bubble_outline),
              label: const Text('Chat'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
