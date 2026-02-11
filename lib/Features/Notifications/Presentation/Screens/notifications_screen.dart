import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shimmer/shimmer.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Config/Themes/app_theme.dart';
import 'package:riden_user_app/Core/Utils/translate.dart';
import 'package:riden_user_app/Core/Widgets/connectivity_wrapper.dart';
import 'package:riden_user_app/Features/Notifications/Domain/Entities/notification_data.dart';
import 'package:riden_user_app/Features/Notifications/Presentation/Cubit/notification_cubit.dart';
import 'package:riden_user_app/Features/Notifications/Presentation/Widgets/notification_card.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  String _selectedFilter = 'All';

  @override
  void initState() {
    super.initState();
    context.read<NotificationCubit>().getNotifications(params: {});
  }

  NotificationType _mapType(String? type) {
    switch (type?.toLowerCase()) {
      case 'ride':
        return NotificationType.ride;
      case 'promotion':
        return NotificationType.promotion;
      case 'system':
        return NotificationType.system;
      default:
        return NotificationType.system;
    }
  }

  String _formatTimeAgo(String? createdAt) {
    if (createdAt == null) return '';
    final date = DateTime.tryParse(createdAt);
    if (date == null) return '';
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 1) return 'now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    if (diff.inDays < 7) return '${diff.inDays}d';
    return '${(diff.inDays / 7).floor()}w';
  }

  List<NotificationItem> _filterNotifications(List<NotificationItem> items) {
    if (_selectedFilter == 'All') return items;
    return items.where((n) {
      switch (_selectedFilter) {
        case 'Rides':
          return n.type?.toLowerCase() == 'ride';
        case 'Promotions':
          return n.type?.toLowerCase() == 'promotion';
        case 'System':
          return n.type?.toLowerCase() == 'system';
        default:
          return true;
      }
    }).toList();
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
                child: BlocBuilder<NotificationCubit, NotificationState>(
                  builder: (context, state) {
                    if (state is NotificationLoading) {
                      return _buildShimmerList();
                    }
                    if (state is NotificationError) {
                      return _buildErrorState(context, state.errorMessage);
                    }
                    if (state is NotificationSuccess) {
                      final allItems = state.notifications ?? [];
                      final filtered = _filterNotifications(allItems);
                      if (filtered.isEmpty) {
                        return _buildEmptyState(context);
                      }
                      return _buildNotificationList(filtered);
                    }
                    return _buildShimmerList();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return BlocBuilder<NotificationCubit, NotificationState>(
      builder: (context, state) {
        final unreadCount =
            state is NotificationSuccess ? (state.unreadCount ?? 0) : 0;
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
                  onPressed: () {
                    context.read<NotificationCubit>().markAllAsRead();
                    // Refresh to reflect changes
                    context
                        .read<NotificationCubit>()
                        .getNotifications(params: {});
                  },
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
      },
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
                    color: isSelected ? raidenGold : grey4,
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

  Widget _buildNotificationList(List<NotificationItem> items) {
    return RefreshIndicator(
      color: raidenGold,
      onRefresh: () async {
        context.read<NotificationCubit>().getNotifications(params: {});
      },
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = items[index];
          return NotificationCard(
            title: item.title ?? '',
            message: item.message ?? '',
            timeAgo: _formatTimeAgo(item.createdAt),
            type: _mapType(item.type),
            isRead: item.isRead ?? true,
            onTap: () {
              if (item.isRead != true && item.id != null) {
                context.read<NotificationCubit>().markAsRead(item.id!);
                // Refresh to reflect changes
                context
                    .read<NotificationCubit>()
                    .getNotifications(params: {});
              }
            },
            onDismissed: () {
              // Refresh after dismissal
              context
                  .read<NotificationCubit>()
                  .getNotifications(params: {});
            },
          );
        },
      ),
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

  Widget _buildErrorState(BuildContext context, String? message) {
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
                color: errorRed.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline_rounded,
                size: 48,
                color: errorRed.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Something went wrong'.translate(context),
              style: regularBlack(context).copyWith(fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(
              message ?? '',
              style: heading3Grey1(context).copyWith(
                fontSize: 14,
                color: grey3,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            TextButton(
              onPressed: () {
                context
                    .read<NotificationCubit>()
                    .getNotifications(params: {});
              },
              child: Text(
                'Retry'.translate(context),
                style: const TextStyle(
                  color: raidenGold,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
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
}
