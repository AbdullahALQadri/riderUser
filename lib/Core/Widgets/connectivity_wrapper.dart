import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Config/Themes/app_theme.dart';
import 'package:riden_user_app/Core/Utils/translate.dart';
import 'package:riden_user_app/Features/Connectivity/Presentation/Cubit/connectivity_cubit.dart';

/// A widget that wraps content with connectivity awareness.
///
/// Provides two modes:
/// 1. Banner mode (showBanner: true) - Shows a banner at the top while keeping content visible
/// 2. Replacement mode (showBanner: false) - Replaces content with offline widget when offline
///
/// Example:
/// ```dart
/// ConnectivityWrapper(
///   showBanner: true,
///   child: Scaffold(...),
/// )
/// ```
class ConnectivityWrapper extends StatelessWidget {
  /// The main content to display when online.
  final Widget child;

  /// Whether to show a banner (true) or replace content (false) when offline.
  /// Defaults to true for a less intrusive UX.
  final bool showBanner;

  /// Custom widget to show when offline (only used when showBanner: false).
  final Widget? offlineWidget;

  /// Callback when connection is restored.
  final VoidCallback? onConnectionRestored;

  const ConnectivityWrapper({
    super.key,
    required this.child,
    this.showBanner = true,
    this.offlineWidget,
    this.onConnectionRestored,
  });

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ConnectivityCubit, ConnectivityState>(
      listener: (context, state) {
        if (state is ConnectivityOnline && onConnectionRestored != null) {
          onConnectionRestored!();
        }
      },
      builder: (context, state) {
        final isOffline = state is ConnectivityOffline;

        if (showBanner) {
          // Banner mode - show banner at top, content remains visible
          return Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                height: isOffline ? null : 0,
                child: isOffline
                    ? const _OfflineBanner()
                    : const SizedBox.shrink(),
              ),
              Expanded(child: child),
            ],
          );
        } else {
          // Replacement mode - replace content when offline
          if (isOffline) {
            return offlineWidget ?? const NoInternetScreen();
          }
          return child;
        }
      },
    );
  }
}

/// A simple offline banner that appears at the top of the screen.
class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 16.w),
      decoration: BoxDecoration(
        color: Colors.red.shade700,
        boxShadow: [
          BoxShadow(
            color: Colors.red.shade700.withValues(alpha: 0.3),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.wifi_off_rounded, color: Colors.white, size: 18.sp),
            SizedBox(width: 8.w),
            Text(
              'No Internet Connection'.translate(context),
              style: TextStyle(
                color: Colors.white,
                fontSize: 13.sp,
                fontFamily: 'Poppins Medium',
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A full-screen offline indicator widget.
///
/// Use this when you want to completely block interaction until
/// connection is restored.
class NoInternetScreen extends StatelessWidget {
  final VoidCallback? onRetry;

  const NoInternetScreen({super.key, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: whiteColor,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Lottie animation or icon
              _buildOfflineIcon(),
              SizedBox(height: 24.h),
              Text(
                'No Internet Connection'.translate(context),
                style: heading2(context),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 12.h),
              Text(
                'Please check your connection and try again.'
                    .translate(context),
                style: regular2(context).copyWith(
                  color: grey2,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 32.h),
              if (onRetry != null)
                SizedBox(
                  width: 200.w,
                  child: ElevatedButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh, color: Colors.white),
                    label: Text(
                      'Retry'.translate(context),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: themeColor,
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOfflineIcon() {
    // Try to use Lottie animation if available, otherwise fallback to icon
    return Container(
      width: 150,
      height: 150,
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.wifi_off_rounded,
        size: 80,
        color: Colors.red.shade400,
      ),
    );
  }
}

/// A mixin that provides connectivity-aware functionality.
///
/// Use this mixin in StatefulWidgets that need to react to connectivity changes.
mixin ConnectivityAwareMixin<T extends StatefulWidget> on State<T> {
  /// Check if currently online.
  bool get isOnline {
    final state = context.read<ConnectivityCubit>().state;
    return state is! ConnectivityOffline;
  }

  /// Execute a function only if online, otherwise show an error message.
  void executeIfOnline(VoidCallback action, {String? offlineMessage}) {
    if (isOnline) {
      action();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            offlineMessage ?? 'No internet connection. Please try again.',
          ),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  /// Execute an async function only if online.
  Future<R?> executeIfOnlineAsync<R>(
    Future<R> Function() action, {
    String? offlineMessage,
  }) async {
    if (isOnline) {
      return await action();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            offlineMessage ?? 'No internet connection. Please try again.',
          ),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return null;
    }
  }
}
