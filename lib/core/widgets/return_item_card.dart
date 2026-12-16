import 'package:flutter/material.dart';

import '../../models/return_item.dart';
import '../constants/app_colors.dart';

class ReturnItemCard extends StatelessWidget {
  final ReturnItem item;

  const ReturnItemCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 80,
          height: 80,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.pinkLight,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Image.network(
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTq0ud9JXDj65XMUiKxKOqG9G_htZDf0gUClE0bsc_T8Q&s=10',
            fit: BoxFit.cover,
            cacheWidth: 200,
            errorBuilder: (context, error, stackTrace) =>
                Icon(Icons.brush, color: AppColors.error, size: 36),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.order,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                item.product,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                'Reason: ${item.reason}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                'Requested on ${item.date}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.success,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            item.status,
            style: TextStyle(fontSize: 12, color: AppColors.success),
          ),
        ),
      ],
    );
  }
}
