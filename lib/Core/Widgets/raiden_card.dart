import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ride_on/Config/Themes/app_colors.dart';
import 'package:ride_on/Config/Themes/app_theme.dart';

// ============================================================================
// RAIDEN DESIGN SYSTEM - Card Components
// Consistent card styling with selection states and elevation
// ============================================================================

/// Standard Raiden card with consistent styling.
///
/// Features:
/// - Automatic dark/light mode support
/// - Optional elevation with shadows
/// - Selection state with gold border
/// - Customizable padding and border radius
class RaidenCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final bool isSelected;
  final bool showShadow;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Color? borderColor;

  const RaidenCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius = RaidenRadius.lg,
    this.isSelected = false,
    this.showShadow = true,
    this.onTap,
    this.backgroundColor,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final notifier = Provider.of<ColorNotifires>(context);

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: isSelected
            ? notifier.getSelectedCardBackground
            : (backgroundColor ?? notifier.getCardBackground),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: isSelected
              ? raidenGold
              : (borderColor ?? notifier.getCardBorder),
          width: isSelected ? 2.0 : 1.0,
        ),
        boxShadow: showShadow
            ? (notifier.getIsDark
                ? RaidenShadows.elevation2Dark
                : RaidenShadows.elevation1)
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(borderRadius),
          child: Padding(
            padding: padding ??
                const EdgeInsets.all(RaidenSpacing.lg),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Ride option card for vehicle selection.
///
/// Features:
/// - Vehicle icon/image
/// - Type name and ETA
/// - Price display
/// - Selection state
class RideOptionCard extends StatelessWidget {
  final Widget vehicleIcon;
  final String typeName;
  final String eta;
  final String price;
  final String? description;
  final bool isSelected;
  final VoidCallback? onTap;
  final bool showSurge;
  final double? surgeMultiplier;

  const RideOptionCard({
    super.key,
    required this.vehicleIcon,
    required this.typeName,
    required this.eta,
    required this.price,
    this.description,
    this.isSelected = false,
    this.onTap,
    this.showSurge = false,
    this.surgeMultiplier,
  });

  @override
  Widget build(BuildContext context) {
    return RaidenCard(
      isSelected: isSelected,
      onTap: onTap,
      padding: const EdgeInsets.all(RaidenSpacing.lg),
      child: Row(
        children: [
          // Vehicle icon
          SizedBox(
            width: 60,
            height: 40,
            child: vehicleIcon,
          ),
          const SizedBox(width: RaidenSpacing.md),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      typeName,
                      style: titleMedium(context),
                    ),
                    if (showSurge && surgeMultiplier != null) ...[
                      const SizedBox(width: RaidenSpacing.xs),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: RaidenSpacing.xs,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: raidenGold,
                          borderRadius: BorderRadius.circular(RaidenRadius.xs),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.bolt,
                              size: 12,
                              color: raidenBlack,
                            ),
                            Text(
                              '${surgeMultiplier}x',
                              style: TextStyle(
                                fontFamily: RaidenTypography.fontFamilyFallback,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: raidenBlack,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  eta,
                  style: captionText(context),
                ),
                if (description != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    description!,
                    style: captionText(context),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),

          // Price
          Text(
            price,
            style: titleLarge(context, color: isSelected ? raidenGold : null),
          ),
        ],
      ),
    );
  }
}

/// Driver info card with photo, rating, and vehicle details.
class DriverInfoCard extends StatelessWidget {
  final String driverName;
  final String? driverPhotoUrl;
  final double rating;
  final String vehicleModel;
  final String licensePlate;
  final String? vehicleColor;
  final bool isVerified;
  final VoidCallback? onCallTap;
  final VoidCallback? onMessageTap;

  const DriverInfoCard({
    super.key,
    required this.driverName,
    this.driverPhotoUrl,
    required this.rating,
    required this.vehicleModel,
    required this.licensePlate,
    this.vehicleColor,
    this.isVerified = false,
    this.onCallTap,
    this.onMessageTap,
  });

  @override
  Widget build(BuildContext context) {
    final notifier = Provider.of<ColorNotifires>(context);

    return RaidenCard(
      padding: const EdgeInsets.all(RaidenSpacing.lg),
      child: Column(
        children: [
          // Driver info row
          Row(
            children: [
              // Photo
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: raidenGold, width: 2),
                ),
                child: ClipOval(
                  child: driverPhotoUrl != null
                      ? Image.network(
                          driverPhotoUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _buildDefaultAvatar(),
                        )
                      : _buildDefaultAvatar(),
                ),
              ),
              const SizedBox(width: RaidenSpacing.md),

              // Name and rating
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            driverName,
                            style: headlineMedium(context),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (isVerified) ...[
                          const SizedBox(width: RaidenSpacing.xs),
                          Container(
                            padding: const EdgeInsets.all(2),
                            decoration: const BoxDecoration(
                              color: raidenGold,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.bolt,
                              size: 12,
                              color: raidenBlack,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.star,
                          size: 16,
                          color: raidenGold,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          rating.toStringAsFixed(1),
                          style: labelLarge(context),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Action buttons
              if (onCallTap != null || onMessageTap != null) ...[
                if (onCallTap != null)
                  _buildActionButton(
                    icon: Icons.call,
                    onTap: onCallTap!,
                    notifier: notifier,
                  ),
                if (onMessageTap != null) ...[
                  const SizedBox(width: RaidenSpacing.sm),
                  _buildActionButton(
                    icon: Icons.chat_bubble_outline,
                    onTap: onMessageTap!,
                    notifier: notifier,
                  ),
                ],
              ],
            ],
          ),

          const SizedBox(height: RaidenSpacing.lg),
          Divider(color: notifier.getDividerColor, height: 1),
          const SizedBox(height: RaidenSpacing.lg),

          // Vehicle info row
          Row(
            children: [
              Icon(
                Icons.directions_car,
                color: notifier.getTextSecondary,
                size: 20,
              ),
              const SizedBox(width: RaidenSpacing.sm),
              Expanded(
                child: Text(
                  vehicleModel,
                  style: bodyMedium(context),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: RaidenSpacing.md,
                  vertical: RaidenSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: notifier.getInputFillColor,
                  borderRadius: BorderRadius.circular(RaidenRadius.sm),
                ),
                child: Text(
                  licensePlate,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: RaidenTypography.labelLarge,
                    fontWeight: FontWeight.w600,
                    color: notifier.getwhiteblackColor,
                    letterSpacing: 1,
                  ),
                ),
              ),
              if (vehicleColor != null) ...[
                const SizedBox(width: RaidenSpacing.sm),
                Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: _parseColor(vehicleColor!),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: notifier.getCardBorder,
                      width: 1,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDefaultAvatar() {
    return Container(
      color: grey8,
      child: const Icon(
        Icons.person,
        size: 32,
        color: grey4,
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required VoidCallback onTap,
    required ColorNotifires notifier,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: raidenGold, width: 2),
          ),
          child: Icon(
            icon,
            color: raidenGold,
            size: 22,
          ),
        ),
      ),
    );
  }

  Color _parseColor(String colorName) {
    switch (colorName.toLowerCase()) {
      case 'white':
        return Colors.white;
      case 'black':
        return Colors.black;
      case 'silver':
      case 'grey':
      case 'gray':
        return Colors.grey;
      case 'red':
        return Colors.red;
      case 'blue':
        return Colors.blue;
      case 'green':
        return Colors.green;
      case 'yellow':
        return Colors.yellow;
      case 'gold':
        return raidenGold;
      default:
        return Colors.grey;
    }
  }
}

/// Bottom sheet handle widget.
class RaidenSheetHandle extends StatelessWidget {
  const RaidenSheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 40,
        height: 4,
        margin: const EdgeInsets.symmetric(vertical: RaidenSpacing.md),
        decoration: BoxDecoration(
          color: thunderGray,
          borderRadius: BorderRadius.circular(RaidenRadius.full),
        ),
      ),
    );
  }
}

/// Route visualization widget showing pickup to destination.
class RouteVisualization extends StatelessWidget {
  final String pickupAddress;
  final String? pickupDetail;
  final String destinationAddress;
  final String? destinationDetail;

  const RouteVisualization({
    super.key,
    required this.pickupAddress,
    this.pickupDetail,
    required this.destinationAddress,
    this.destinationDetail,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Route line visualization
        Column(
          children: [
            // Pickup dot (green)
            Container(
              width: 12,
              height: 12,
              decoration: const BoxDecoration(
                color: successGreen,
                shape: BoxShape.circle,
              ),
            ),
            // Dashed line
            Container(
              width: 2,
              height: 40,
              margin: const EdgeInsets.symmetric(vertical: 4),
              child: CustomPaint(
                painter: _DashedLinePainter(color: thunderGray),
              ),
            ),
            // Destination dot (gold)
            Container(
              width: 12,
              height: 12,
              decoration: const BoxDecoration(
                color: raidenGold,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
        const SizedBox(width: RaidenSpacing.md),

        // Address texts
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Pickup
              Text(
                pickupAddress,
                style: bodyMedium(context),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (pickupDetail != null)
                Text(
                  pickupDetail!,
                  style: captionText(context),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),

              const SizedBox(height: 28),

              // Destination
              Text(
                destinationAddress,
                style: bodyMedium(context),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (destinationDetail != null)
                Text(
                  destinationDetail!,
                  style: captionText(context),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Dashed line painter for route visualization.
class _DashedLinePainter extends CustomPainter {
  final Color color;

  _DashedLinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    const dashHeight = 4.0;
    const dashSpace = 4.0;
    double startY = 0;

    while (startY < size.height) {
      canvas.drawLine(
        Offset(size.width / 2, startY),
        Offset(size.width / 2, startY + dashHeight),
        paint,
      );
      startY += dashHeight + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// ETA display widget with prominent styling.
class ETADisplay extends StatelessWidget {
  final int minutes;
  final String? label;

  const ETADisplay({
    super.key,
    required this.minutes,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$minutes',
          style: etaText(context),
        ),
        Text(
          label ?? 'min away',
          style: bodyMedium(context),
        ),
      ],
    );
  }
}
