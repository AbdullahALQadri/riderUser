import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Config/Themes/app_theme.dart';
import 'package:riden_user_app/Core/Utils/translate.dart';
import 'package:riden_user_app/Core/Widgets/connectivity_wrapper.dart';
import 'package:riden_user_app/Features/Notifications/Presentation/Widgets/notification_card.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  String _selectedFilter = 'All';
  bool _isLoading = true;

  final List<_NotificationItem> _notifications = [
    _NotificationItem(
      title: 'Ride Completed',
      message:
          'Your ride to Downtown Mall has been completed. Thank you for riding with us!',
      timeAgo: '2m',
      type: NotificationType.ride,
      isRead: false,
    ),
    _NotificationItem(
      title: 'Weekend Special!',
      message:
          'Get 30% off on your next 3 rides this weekend. Use code WEEKEND30.',
      timeAgo: '15m',
      type: NotificationType.promotion,
      isRead: false,
    ),
    _NotificationItem(
      title: 'Driver Assigned',
      message:
          'Ahmed is on his way to pick you up. Estimated arrival: 4 minutes.',
      timeAgo: '1h',
      type: NotificationType.ride,
      isRead: true,
    ),
    _NotificationItem(
      title: 'App Update Available',
      message:
          'A new version of the app is available with improved performance and bug fixes.',
      timeAgo: '3h',
      type: NotificationType.system,
      isRead: true,
    ),
    _NotificationItem(
      title: 'Ride Cancelled',
      message:
          'Your ride request has been cancelled. No charges were applied to your account.',
      timeAgo: '5h',
      type: NotificationType.ride,
      isRead: true,
    ),
    _NotificationItem(
      title: 'Earn Rewards!',
      message:
          'Complete 5 rides this week and earn bonus points. Start riding now!',
      timeAgo: '1d',
      type: NotificationType.promotion,
      isRead: true,
    ),
    _NotificationItem(
      title: 'Payment Confirmed',
      message:
          'Your payment of \$12.50 for the ride to Airport has been processed successfully.',
      timeAgo: '1d',
      type: NotificationType.system,
      isRead: true,
    ),
    _NotificationItem(
      title: 'Rate Your Driver',
      message:
          'How was your ride with Omar? Tap to leave a rating and help improve the experience.',
      timeAgo: '2d',
      type: NotificationType.ride,
      isRead: true,
    ),
  ];

  List<_NotificationItem> get _filteredNotifications {
    if (_selectedFilter == 'All') return _notifications;
    return _notifications.where((n) {
      switch (_selectedFilter) {
        case 'Rides':
          return n.type == NotificationType.ride;
        case 'Promotions':
          return n.type == NotificationType.promotion;
        case 'System':
          return n.type == NotificationType.system;
        default:
          return true;
      }
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    // Simulate loading
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) setState(() => _isLoading = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return ConnectivityWrapper(
      showBanner: true,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildAppBar(context),
              _buildFilterChips(context),
              const SizedBox(height: 8),
              Expanded(
                child: _isLoading
                    ? _buildShimmerList()
                    : _filteredNotifications.isEmpty
                        ? _buildEmptyState(context)
                        : _buildNotificationList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    final unreadCount = _notifications.where((n) => !n.isRead).length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 12, 20, 0),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: Icon(Icons.arrow_back_ios, size: 22, color: grey2),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Notifications'.translate(context),
                  style: regularBlack(context).copyWith(fontSize: 24),
                ),
                if (unreadCount > 0)
                  Text(
                    '$unreadCount ${'unread'.translate(context)}',
                    style: heading3Grey1(context).copyWith(
                      fontSize: 13,
                      color: grey3,
                    ),
                  ),
              ],
            ),
          ),
          if (unreadCount > 0)
            TextButton(
              onPressed: _markAllAsRead,
              child: Text(
                'Mark all as read'.translate(context),
                style: const TextStyle(
                  color: raidenGold,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFilterChips(BuildContext context) {
    final filters = ['All', 'Rides', 'Promotions', 'System'];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
      child: Row(
        children: filters.map((filter) {
          final isSelected = _selectedFilter == filter;
          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: GestureDetector(
              onTap: () => setState(() => _selectedFilter = filter),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? raidenGold : Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: isSelected
                        ? raidenGold
                        : grey4,
                    width: 1.5,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: raidenGold.withValues(alpha: 0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          )
                        ]
                      : null,
                ),
                child: Text(
                  filter.translate(context),
                  style: TextStyle(
                    color: isSelected ? Colors.white : grey2,
                    fontSize: 13,
                    fontWeight:
                        isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildNotificationList() {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      itemCount: _filteredNotifications.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = _filteredNotifications[index];
        return NotificationCard(
          title: item.title.translate(context),
          message: item.message.translate(context),
          timeAgo: item.timeAgo,
          type: item.type,
          isRead: item.isRead,
          onTap: () {
            setState(() => item.isRead = true);
          },
          onDismissed: () {
            setState(() => _notifications.remove(item));
          },
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: raidenGold.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.notifications_off_outlined,
                size: 48,
                color: raidenGold.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No notifications yet'.translate(context),
              style: regularBlack(context).copyWith(fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(
              "You're all caught up!".translate(context),
              style: heading3Grey1(context).copyWith(
                fontSize: 14,
                color: grey3,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerList() {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      itemCount: 5,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Shimmer.fromColors(
            baseColor: grey5,
            highlightColor: grey4,
            child: Container(
              height: 90,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        );
      },
    );
  }

  void _markAllAsRead() {
    setState(() {
      for (final n in _notifications) {
        n.isRead = true;
      }
    });
  }
}

class _NotificationItem {
  final String title;
  final String message;
  final String timeAgo;
  final NotificationType type;
  bool isRead;

  _NotificationItem({
    required this.title,
    required this.message,
    required this.timeAgo,
    required this.type,
    this.isRead = false,
  });
}
