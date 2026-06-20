import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../viewmodels/review_viewmodel.dart';
import 'loading_widget.dart';

/// Displays a list of reviews for a specific service.
class ReviewListWidget extends StatefulWidget {
  final String serviceId;

  const ReviewListWidget({super.key, required this.serviceId});

  @override
  State<ReviewListWidget> createState() => _ReviewListWidgetState();
}

class _ReviewListWidgetState extends State<ReviewListWidget> {
  @override
  void initState() {
    super.initState();
    // Start listening to reviews for this service
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReviewViewModel>().listenToServiceReviews(widget.serviceId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ReviewViewModel>(
      builder: (context, reviewVM, child) {
        if (reviewVM.isLoading) {
          return const LoadingWidget(message: 'Loading reviews...');
        }

        if (reviewVM.reviews.isEmpty) {
          return const EmptyStateWidget(
            icon: Icons.rate_review_outlined,
            title: 'No reviews yet',
            subtitle: 'Be the first to leave a review!',
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: reviewVM.reviews.length,
          itemBuilder: (context, index) {
            final review = reviewVM.reviews[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 16,
                          child: Text(
                            review.customerName.isNotEmpty
                                ? review.customerName[0].toUpperCase()
                                : 'U',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            review.customerName,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        RatingBarIndicator(
                          rating: review.rating,
                          itemBuilder: (_, __) =>
                              const Icon(Icons.star, color: Colors.amber),
                          itemCount: 5,
                          itemSize: 16,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(review.comment),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
