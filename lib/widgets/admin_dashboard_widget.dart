import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/admin_viewmodel.dart';
import 'loading_widget.dart';

/// Admin dashboard widget with analytics, provider approval, and review moderation.
class AdminDashboardWidget extends StatefulWidget {
  const AdminDashboardWidget({super.key});

  @override
  State<AdminDashboardWidget> createState() => _AdminDashboardWidgetState();
}

class _AdminDashboardWidgetState extends State<AdminDashboardWidget> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final adminVM = context.read<AdminViewModel>();
      adminVM.loadAnalytics();
      adminVM.listenToProviders();
      adminVM.listenToReviews();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AdminViewModel>(
      builder: (context, adminVM, child) {
        if (adminVM.isLoading && adminVM.analytics.isEmpty) {
          return const LoadingWidget(message: 'Loading dashboard...');
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Analytics cards
              _buildAnalyticsSection(context, adminVM),
              const SizedBox(height: 24),

              // Pending providers
              _buildPendingProviders(context, adminVM),
              const SizedBox(height: 24),

              // Recent reviews
              _buildReviewModeration(context, adminVM),
              const SizedBox(height: 24),

              // Seed data button
              _buildSeedDataButton(context, adminVM),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAnalyticsSection(BuildContext context, AdminViewModel adminVM) {
    final analytics = adminVM.analytics;
    final userCounts = adminVM.userCounts;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Analytics Overview',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.8,
          children: [
            _analyticsCard(
              'Total Users',
              '${analytics['users'] ?? 0}',
              Icons.people,
              Colors.blue,
            ),
            _analyticsCard(
              'Services',
              '${analytics['services'] ?? 0}',
              Icons.build,
              Colors.green,
            ),
            _analyticsCard(
              'Bookings',
              '${analytics['bookings'] ?? 0}',
              Icons.calendar_today,
              Colors.orange,
            ),
            _analyticsCard(
              'Reviews',
              '${analytics['reviews'] ?? 0}',
              Icons.star,
              Colors.purple,
            ),
            _analyticsCard(
              'Customers',
              '${userCounts['customers'] ?? 0}',
              Icons.person,
              Colors.teal,
            ),
            _analyticsCard(
              'Providers',
              '${userCounts['providers'] ?? 0}',
              Icons.storefront,
              Colors.indigo,
            ),
          ],
        ),
      ],
    );
  }

  Widget _analyticsCard(
      String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPendingProviders(
      BuildContext context, AdminViewModel adminVM) {
    final pending = adminVM.pendingProviders;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Pending Providers',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(width: 8),
            if (pending.isNotEmpty)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${pending.length}',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (pending.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('No pending provider approvals.'),
            ),
          )
        else
          ...pending.map((provider) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text(provider.name[0].toUpperCase()),
                  ),
                  title: Text(provider.name),
                  subtitle: Text(provider.email),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon:
                            const Icon(Icons.check_circle, color: Colors.green),
                        onPressed: () =>
                            adminVM.approveProvider(provider.uid),
                        tooltip: 'Approve',
                      ),
                      IconButton(
                        icon: const Icon(Icons.cancel, color: Colors.red),
                        onPressed: () =>
                            adminVM.rejectProvider(provider.uid),
                        tooltip: 'Reject',
                      ),
                    ],
                  ),
                ),
              )),
      ],
    );
  }

  Widget _buildReviewModeration(
      BuildContext context, AdminViewModel adminVM) {
    final reviews = adminVM.reviews.take(10).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent Reviews (Moderation)',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        if (reviews.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('No reviews to moderate.'),
            ),
          )
        else
          ...reviews.map((review) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            review.customerName,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const Spacer(),
                          Row(
                            children: List.generate(
                              5,
                              (i) => Icon(
                                Icons.star,
                                size: 14,
                                color: i < review.rating
                                    ? Colors.amber
                                    : Colors.grey[300],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(review.comment),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: review.isApproved
                                  ? Colors.green[50]
                                  : Colors.orange[50],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              review.isApproved ? 'Approved' : 'Pending',
                              style: TextStyle(
                                fontSize: 11,
                                color: review.isApproved
                                    ? Colors.green
                                    : Colors.orange,
                              ),
                            ),
                          ),
                          const Spacer(),
                          if (!review.isApproved)
                            TextButton(
                              onPressed: () =>
                                  adminVM.approveReview(review.reviewId),
                              child: const Text('Approve'),
                            ),
                          TextButton(
                            onPressed: () =>
                                adminVM.deleteReview(review.reviewId),
                            child: const Text('Delete',
                                style: TextStyle(color: Colors.red)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              )),
      ],
    );
  }

  Widget _buildSeedDataButton(BuildContext context, AdminViewModel adminVM) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Data Management',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            const Text('Seed sample data for testing. This creates test accounts, services, bookings, reviews, and chats.'),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: adminVM.isLoading
                  ? null
                  : () async {
                      final passwordController = TextEditingController();
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Confirm Seeding'),
                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text('Enter your admin password to seed data. This will create test Firebase accounts.'),
                              const SizedBox(height: 12),
                              TextField(
                                controller: passwordController,
                                obscureText: true,
                                decoration: const InputDecoration(
                                  labelText: 'Admin Password',
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ],
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text('Cancel'),
                            ),
                            ElevatedButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              child: const Text('Seed Data'),
                            ),
                          ],
                        ),
                      );
                      if (confirmed == true && passwordController.text.isNotEmpty) {
                        final success = await adminVM.seedData(passwordController.text);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(success
                                  ? 'Sample data seeded successfully!'
                                  : adminVM.errorMessage ?? 'Failed to seed data.'),
                              backgroundColor:
                                  success ? Colors.green : Colors.red,
                            ),
                          );
                          if (success) adminVM.loadAnalytics();
                        }
                      }
                      passwordController.dispose();
                    },
              icon: const Icon(Icons.dataset),
              label: const Text('Seed Sample Data'),
            ),
          ],
        ),
      ),
    );
  }
}
