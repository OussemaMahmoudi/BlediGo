import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/models/reclamation_model.dart';
import '../../core/theme/app_theme.dart';
import 'status_badge.dart';

class ReclamationCard extends StatelessWidget {
  final ReclamationModel reclamation;
  final VoidCallback onTap;

  const ReclamationCard({
    Key? key,
    required this.reclamation,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: AppTheme.cardShadow,
        margin: const EdgeInsets.only(bottom: 16),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (reclamation.images.isNotEmpty)
              CachedNetworkImage(
                imageUrl: reclamation.images.first,
                height: 140,
                fit: BoxFit.cover,
                placeholder: (context, url) => Shimmer.fromColors(
                  baseColor: Colors.grey[300]!,
                  highlightColor: Colors.grey[100]!,
                  child: Container(color: Colors.white, height: 140),
                ),
                errorWidget: (context, url, error) => Container(
                  height: 140,
                  color: Colors.grey[200],
                  child: const Icon(Icons.broken_image, size: 50, color: Colors.grey),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      StatusBadge(status: reclamation.status),
                      if (reclamation.urgency != null)
                        StatusBadge(
                          status: reclamation.urgency!.level,
                          isUrgency: true,
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    reclamation.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    reclamation.category,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.access_time, size: 16, color: AppColors.textSub),
                          const SizedBox(width: 4),
                          Text(
                            timeago.format(reclamation.createdAt, locale: 'fr'),
                            style: const TextStyle(color: AppColors.textSub, fontSize: 12),
                          ),
                        ],
                      ),
                      if (reclamation.assignedAgent != null)
                        Row(
                          children: [
                            const Icon(Icons.person_outline, size: 16, color: AppColors.agentGreen),
                            const SizedBox(width: 4),
                            Text(
                              reclamation.assignedAgent!.firstName,
                              style: const TextStyle(color: AppColors.agentGreen, fontSize: 12),
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
