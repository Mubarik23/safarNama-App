import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// SafarNama circular calligraphy emblem with automatic dark-mode inversion.
class SafarLogo extends StatelessWidget {
  final double size;

  const SafarLogo({super.key, this.size = 36});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final p = context.palette;

    Widget img = Image.asset(
      'assets/images/logo-icon.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: p.primary,
          borderRadius: BorderRadius.circular(2),
        ),
        alignment: Alignment.center,
        child: Icon(
          Icons.landscape_outlined,
          size: size * 0.58,
          color: const Color(0xFFF6F4EE),
        ),
      ),
    );

    if (isDark) {
      img = ColorFiltered(
        colorFilter: const ColorFilter.matrix(<double>[
          -1, 0, 0, 0, 255, //
          0, -1, 0, 0, 255, //
          0, 0, -1, 0, 255, //
          0, 0, 0, 1, 0, //
        ]),
        child: img,
      );
    }

    return SizedBox(width: size, height: size, child: img);
  }
}

/// Editorial print kicker badge (uppercase tracked label with 1px hairline border).
class SectionKicker extends StatelessWidget {
  final String label;
  final IconData? icon;

  const SectionKicker({super.key, required this.label, this.icon});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: p.bgElevated,
        border: Border.all(color: p.borderSubtle),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: p.primary),
            const SizedBox(width: 5),
          ],
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
              color: p.primary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Semantic status chip for road clearance & booking status.
class StatusChip extends StatelessWidget {
  final String label;
  final String statusType; // open | confirmed | paid | restricted | pending | closed | cancelled

  const StatusChip({
    super.key,
    required this.label,
    required this.statusType,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final norm = statusType.toLowerCase();

    Color bg = p.bgElevated;
    Color fg = p.textSecondary;
    Color border = p.borderSubtle;

    if (norm == 'open' || norm == 'confirmed' || norm == 'paid') {
      bg = p.primarySubtle;
      fg = p.primary;
      border = p.primary.withValues(alpha: 0.45);
    } else if (norm == 'restricted' || norm == 'pending' || norm == 'warning') {
      bg = p.goldTint;
      fg = p.gold;
      border = p.gold.withValues(alpha: 0.45);
    } else if (norm == 'closed' || norm == 'cancelled' || norm == 'failed') {
      bg = p.rubyTint;
      fg = p.ruby;
      border = p.ruby.withValues(alpha: 0.45);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        color: bg,
        border: Border.all(color: border),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.7,
          color: fg,
        ),
      ),
    );
  }
}

/// Primary Alpine Pine CTA button.
class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool fullWidth;

  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.isLoading = false,
    this.fullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final button = FilledButton(
      onPressed: isLoading ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: p.primary,
        foregroundColor: const Color(0xFFF6F4EE),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        elevation: 0,
      ),
      child: isLoading
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Color(0xFFF6F4EE),
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 17),
                  const SizedBox(width: 7),
                ],
                Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13.5,
                  ),
                ),
              ],
            ),
    );

    if (fullWidth) {
      return SizedBox(width: double.infinity, child: button);
    }
    return button;
  }
}

/// Editorial 1px outlined secondary action button.
class EditorialOutlineButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  const EditorialOutlineButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: p.textPrimary,
        backgroundColor: p.bgElevated,
        side: BorderSide(color: p.borderSubtle),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: p.textPrimary),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: p.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Resilient cached network image with crisp editorial fallback for slow 3G/offline.
class NetworkCoverImage extends StatelessWidget {
  final String imageUrl;
  final double height;
  final double? width;
  final String? fallbackLabel;

  const NetworkCoverImage({
    super.key,
    required this.imageUrl,
    required this.height,
    this.width,
    this.fallbackLabel,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    if (imageUrl.isEmpty) {
      return _fallback(p);
    }

    return CachedNetworkImage(
      imageUrl: imageUrl,
      height: height,
      width: width ?? double.infinity,
      fit: BoxFit.cover,
      placeholder: (_, __) => Container(
        height: height,
        width: width ?? double.infinity,
        color: p.bgElevated,
        alignment: Alignment.center,
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 1.8, color: p.textMuted),
        ),
      ),
      errorWidget: (_, __, ___) => _fallback(p),
    );
  }

  Widget _fallback(EditorialPalette p) {
    return Container(
      height: height,
      width: width ?? double.infinity,
      color: p.bgElevated,
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.landscape_outlined, size: 32, color: p.textMuted),
          if (fallbackLabel != null) ...[
            const SizedBox(height: 6),
            Text(
              fallbackLabel!,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11.5, color: p.textMuted),
            ),
          ],
        ],
      ),
    );
  }
}

/// Skeleton loading list for async states.
class LoadingSkeletonList extends StatelessWidget {
  final int count;
  final double cardHeight;

  const LoadingSkeletonList({super.key, this.count = 3, this.cardHeight = 160});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: count,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (_, __) => Container(
        height: cardHeight,
        decoration: BoxDecoration(
          color: p.bgElevated,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: p.borderSubtle),
        ),
      ),
    );
  }
}

/// Editorial empty state widget with optional reset button.
class EmptyStateView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: p.bgElevated,
                border: Border.all(color: p.borderSubtle),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Icon(icon, color: p.primary, size: 26),
            ),
            const SizedBox(height: 14),
            Text(title, style: textTheme.headlineMedium, textAlign: TextAlign.center),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              EditorialOutlineButton(
                label: actionLabel!,
                onPressed: onAction,
                icon: Icons.refresh,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
