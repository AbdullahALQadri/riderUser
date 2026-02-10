import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Config/Themes/app_theme.dart';

// ============================================================================
// RAIDEN DESIGN SYSTEM - Navigation Bar
// Floating bottom navigation with gold accent
// ============================================================================

/// Raiden-styled floating bottom navigation bar.
///
/// Features:
/// - Floating design with rounded corners
/// - Gold accent for active item
/// - Smooth animations
/// - Dark/light mode support
class RaidenBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<RaidenNavItem> items;
  final bool showLabels;

  const RaidenBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
    this.showLabels = true,
  });

  @override
  Widget build(BuildContext context) {
    final notifier = Provider.of<ColorNotifires>(context);
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Container(
      margin: EdgeInsets.fromLTRB(
        RaidenSpacing.lg,
        0,
        RaidenSpacing.lg,
        RaidenSpacing.lg + bottomPadding,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: RaidenSpacing.sm,
        vertical: RaidenSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: notifier.getNavBarColor,
        borderRadius: BorderRadius.circular(RaidenRadius.xl),
        boxShadow: RaidenShadows.elevation3,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(
          items.length,
          (index) => _NavBarItem(
            item: items[index],
            isActive: currentIndex == index,
            onTap: () => onTap(index),
            showLabel: showLabels,
            notifier: notifier,
          ),
        ),
      ),
    );
  }
}

/// Navigation item data.
class RaidenNavItem {
  final IconData icon;
  final IconData? activeIcon;
  final String label;

  const RaidenNavItem({
    required this.icon,
    this.activeIcon,
    required this.label,
  });
}

class _NavBarItem extends StatelessWidget {
  final RaidenNavItem item;
  final bool isActive;
  final VoidCallback onTap;
  final bool showLabel;
  final ColorNotifires notifier;

  const _NavBarItem({
    required this.item,
    required this.isActive,
    required this.onTap,
    required this.showLabel,
    required this.notifier,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: RaidenAnimations.fast,
        curve: RaidenAnimations.swift,
        padding: EdgeInsets.symmetric(
          horizontal: isActive ? RaidenSpacing.lg : RaidenSpacing.md,
          vertical: RaidenSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: isActive ? goldTint : Colors.transparent,
          borderRadius: BorderRadius.circular(RaidenRadius.lg),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isActive ? (item.activeIcon ?? item.icon) : item.icon,
              color: isActive ? raidenGold : notifier.getNavBarInactiveColor,
              size: 24,
            ),
            if (showLabel && isActive) ...[
              const SizedBox(width: RaidenSpacing.sm),
              Text(
                item.label,
                style: TextStyle(
                  fontFamily: RaidenTypography.fontFamilyFallback,
                  fontSize: RaidenTypography.labelMedium,
                  fontWeight: FontWeight.w600,
                  color: raidenGold,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Full-width bottom navigation bar (alternative style).
class RaidenBottomNavBarFull extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<RaidenNavItem> items;

  const RaidenBottomNavBarFull({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final notifier = Provider.of<ColorNotifires>(context);

    return Container(
      decoration: BoxDecoration(
        color: notifier.getNavBarColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            offset: const Offset(0, -2),
            blurRadius: 8,
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: RaidenSpacing.lg,
            vertical: RaidenSpacing.sm,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(
              items.length,
              (index) => _NavBarItemFull(
                item: items[index],
                isActive: currentIndex == index,
                onTap: () => onTap(index),
                notifier: notifier,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavBarItemFull extends StatelessWidget {
  final RaidenNavItem item;
  final bool isActive;
  final VoidCallback onTap;
  final ColorNotifires notifier;

  const _NavBarItemFull({
    required this.item,
    required this.isActive,
    required this.onTap,
    required this.notifier,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: RaidenSpacing.md,
          vertical: RaidenSpacing.xs,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isActive ? (item.activeIcon ?? item.icon) : item.icon,
              color: isActive ? raidenGold : notifier.getNavBarInactiveColor,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              item.label,
              style: TextStyle(
                fontFamily: RaidenTypography.fontFamilyFallback,
                fontSize: 10,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                color: isActive ? raidenGold : notifier.getNavBarInactiveColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// App bar with Raiden styling.
class RaidenAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final Widget? titleWidget;
  final List<Widget>? actions;
  final Widget? leading;
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final bool centerTitle;
  final Color? backgroundColor;
  final double elevation;

  const RaidenAppBar({
    super.key,
    this.title,
    this.titleWidget,
    this.actions,
    this.leading,
    this.showBackButton = true,
    this.onBackPressed,
    this.centerTitle = true,
    this.backgroundColor,
    this.elevation = 0,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final notifier = Provider.of<ColorNotifires>(context);
    final canPop = Navigator.of(context).canPop();

    return AppBar(
      backgroundColor: backgroundColor ?? notifier.getAppBarColor,
      elevation: elevation,
      centerTitle: centerTitle,
      leading: leading ??
          (showBackButton && canPop
              ? IconButton(
                  icon: Icon(
                    Icons.arrow_back,
                    color: notifier.getwhiteblackColor,
                  ),
                  onPressed: onBackPressed ?? () => Navigator.of(context).pop(),
                )
              : null),
      title: titleWidget ??
          (title != null
              ? Text(
                  title!,
                  style: titleLarge(context),
                )
              : null),
      actions: actions,
    );
  }
}

/// Sliver app bar with Raiden styling for scrollable screens.
class RaidenSliverAppBar extends StatelessWidget {
  final String title;
  final List<Widget>? actions;
  final Widget? flexibleSpace;
  final double expandedHeight;
  final bool pinned;
  final bool floating;

  const RaidenSliverAppBar({
    super.key,
    required this.title,
    this.actions,
    this.flexibleSpace,
    this.expandedHeight = 120,
    this.pinned = true,
    this.floating = false,
  });

  @override
  Widget build(BuildContext context) {
    final notifier = Provider.of<ColorNotifires>(context);

    return SliverAppBar(
      backgroundColor: notifier.getAppBarColor,
      expandedHeight: expandedHeight,
      pinned: pinned,
      floating: floating,
      elevation: 0,
      actions: actions,
      flexibleSpace: flexibleSpace ??
          FlexibleSpaceBar(
            title: Text(
              title,
              style: TextStyle(
                fontFamily: RaidenTypography.fontFamilyFallback,
                fontSize: RaidenTypography.titleMedium,
                fontWeight: FontWeight.w600,
                color: notifier.getwhiteblackColor,
              ),
            ),
            centerTitle: true,
          ),
    );
  }
}
