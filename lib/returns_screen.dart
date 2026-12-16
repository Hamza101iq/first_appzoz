import 'package:flutter/material.dart';

import 'profile_screen.dart';
import 'core/constants/app_colors.dart';
import 'core/widgets/section_box.dart';
import 'core/widgets/step_item.dart';
import 'core/widgets/return_item_card.dart';
import 'models/return_item.dart';

const List<ReturnItem> returnItems = [
  ReturnItem(
    order: 'Order#ORD-10234',
    product: 'Blush Filter Liquid Blush',
    reason: 'Wrong item received',
    date: 'Jul 25, 2026',
    status: 'Approved',
  ),
  ReturnItem(
    order: 'Order#ORD-10234',
    product: 'Blush Filter Liquid Blush',
    reason: 'Wrong item received',
    date: 'Jul 25, 2026',
    status: 'Approved',
  ),
  ReturnItem(
    order: 'Order#ORD-10234',
    product: 'Blush Filter Liquid Blush',
    reason: 'Wrong item received',
    date: 'Jul 25, 2026',
    status: 'Approved',
  ),
  ReturnItem(
    order: 'Order#ORD-10234',
    product: 'Blush Filter Liquid Blush',
    reason: 'Wrong item received',
    date: 'Jul 25, 2026',
    status: 'Approved',
  ),
];

class ReturnScreen extends StatelessWidget {
  const ReturnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pinkLight,
      appBar: AppBar(
        backgroundColor: AppColors.pinkLight,
        elevation: 0,
        centerTitle: true,
        leading: const Icon(Icons.menu),
        title: Text(
          'Elara',
          style: TextStyle(
            color: AppColors.primary,
            fontSize: 26,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ProfileScreen(),
                ),
              );
            },
          ),
          const Icon(Icons.search),
          const SizedBox(width: 12),
          const Icon(Icons.favorite),
          const SizedBox(width: 12),
          const Icon(Icons.shopping_cart),
          const SizedBox(width: 12),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          const Text(
            'home / profile / returns',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.only(bottom: 8, right: 16),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(width: 2)),
                ),
                child: const Text(
                  'Returns',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 24),
              const Text(
                'Return Requests',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ],
          ),
          const Divider(height: 1),
          const SizedBox(height: 12),

          SectionBox(
            child: Column(
              children: [
                for (int i = 0; i < returnItems.length; i++) ...[
                  ReturnItemCard(item: returnItems[i]),
                  if (i != returnItems.length - 1) const Divider(),
                ],
              ],
            ),
          ),

          SectionBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.verified_user),
                    SizedBox(width: 8),
                    Text(
                      'Our Return Policy',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'You can request a return within 14 days of receiving '
                  'your order. Items must be unused and in their original '
                  'packaging.',
                ),
                const SizedBox(height: 8),
                Text(
                  'Read full policy  >',
                  style: TextStyle(color: AppColors.primary),
                ),
              ],
            ),
          ),

          const SectionBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Return Process',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 12),
                StepItem(
                  number: '1',
                  title: 'Submit a Return Request',
                  text:
                      'Log in to your account and select the item you '
                      'want to return.',
                ),
                StepItem(
                  number: '2',
                  title: 'Print the Return Label',
                  text: "We'll send you a prepaid return label via email.",
                ),
                StepItem(
                  number: '3',
                  title: 'Ship the Item',
                  text:
                      'Package the item securely and drop it off at the '
                      'nearest courier location.',
                ),
                StepItem(
                  number: '4',
                  title: 'Get Your Refund',
                  text:
                      "Once we receive and inspect the item, we'll "
                      'process your refund within 5-7 days.',
                ),
              ],
            ),
          ),

          SectionBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.headset_mic_outlined),
                    SizedBox(width: 8),
                    Text(
                      'Need Help?',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  "If you have any questions about your order, we're here "
                  'to help.',
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {},
                    child: const Text('Contact Support'),
                  ),
                ),
              ],
            ),
          ),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.greyLight,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Be the first one to know about new products, offers',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Expanded(
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: 'Your Email',
                          filled: true,
                          fillColor: AppColors.white,
                          isDense: true,
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.black,
                        foregroundColor: AppColors.white,
                      ),
                      onPressed: () {},
                      child: const Text('Subscribe'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Row(
                  children: [
                    Icon(Icons.phone),
                    SizedBox(width: 8),
                    Text('0123456789'),
                  ],
                ),
                const SizedBox(height: 8),
                const Row(
                  children: [
                    Icon(Icons.email),
                    SizedBox(width: 8),
                    Text('elarashop23@gmail.com'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
