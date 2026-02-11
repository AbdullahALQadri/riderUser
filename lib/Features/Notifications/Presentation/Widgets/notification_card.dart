import 'package:flutter/material.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Config/Themes/app_theme.dart';

class NotificationCard extends StatelessWidget {
  final String title;
  final String message;
  final String timeAgo;
  final NotificationType type;
  final bool isRead;
  final VoidCallback? onTap;
  final VoidCallback? onDismissed;

  const NotificationCard({
    super.key,
    required this.title,
    required this.message,
    required this.timeAgo,
    required this.type,
    this.isRead = false,
    this.onTap,
    this.onDismissed,
  });

  @override
  Widget build(BuildContext context) {
    final cardContent = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isRead ? Colors.white : const Color(0xFFFFF9EB),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isRead ? grey5 : raidenGold.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildIcon(),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: headingBlackBold(context).copyWith(
                            fontSize: 15,
                            fontWeight:
                                isRead ? FontWeight.w500 : FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        timeAgo,
                        style: heading3Grey1(context).copyWith(
                          fontSize: 12,
                          color: grey3,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    message,
                    style: headingBlack(context).copyWith(
                      fontSize: 13,
                      color: grey2,
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (!isRead) ...[
              const SizedBox(width: 8),
              Container(
                margin: const EdgeInsets.only(top: 6),
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: raidenGold,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
        ),
      ),
    );

    if (onDismissed != null) {
      return Dismissible(
        key: ValueKey('$title$timeAgo'),
        direction: DismissDirection.endToStart,
        onDismissed: (_) => onDismissed?.call(),
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 24),
          decoration: BoxDecoration(
            color: errorRed.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(Icons.delete_outline, color: errorRed, size: 24),
        ),
        child: cardContent,
      );
    }

    return cardContent;
  }

  Widget _buildIcon() {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: type.backgroundColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(
        type.icon,
        color: type.iconColor,
        size: 22,
      ),
    );
  }
}

enum NotificationType {
  ride,
  promotion,
  system;

  Color get backgroundColor {
    switch (this) {
      case NotificationType.ride:
        return raidenGold.withValues(alpha: 0.15);
      case NotificationType.promotion:
        return successGreen.withValues(alpha: 0.15);
      case NotificationType.system:
        return infoBlue.withValues(alpha: 0.15);
    }
  }

  Color get iconColor {
    switch (this) {
      case NotificationType.ride:
        return raidenGold;
      case NotificationType.promotion:
        return successGreen;
      case NotificationType.system:
        return infoBlue;
    }
  }

  IconData get icon {
    switch (this) {
      case NotificationType.ride:
        return Icons.directions_car_rounded;
      case NotificationType.promotion:
        return Icons.local_offer_rounded;
      case NotificationType.system:
        return Icons.info_outline_rounded;
    }
  }

  String get label {
    switch (this) {
      case NotificationType.ride:
        return 'Rides';
      case NotificationType.promotion:
        return 'Promotions';
      case NotificationType.system:
        return 'System';
    }
  }
}
