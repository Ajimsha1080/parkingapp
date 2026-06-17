import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../theme/app_theme.dart';

// ── Design System Widgets ──

class SkeletonLoader extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;

  const SkeletonLoader({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 8,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Shimmer.fromColors(
      baseColor: isDark ? AppColors.surfaceDark : AppColors.backgroundLight,
      highlightColor: isDark ? AppColors.borderDark : Colors.white,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}

class LotCardSkeleton extends StatelessWidget {
  const LotCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SkeletonLoader(width: double.infinity, height: 120, borderRadius: 14),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: const [
              SkeletonLoader(width: 150, height: 18),
              SkeletonLoader(width: 60, height: 18, borderRadius: 20),
            ]),
            const SizedBox(height: 8),
            const SkeletonLoader(width: 200, height: 14),
            const SizedBox(height: 12),
            const SkeletonLoader(width: double.infinity, height: 6, borderRadius: 99),
            const SizedBox(height: 12),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: const [
              SkeletonLoader(width: 80, height: 14),
              SkeletonLoader(width: 60, height: 18),
            ]),
          ]),
        ),
      ]),
    );
  }
}

class BookingSkeleton extends StatelessWidget {
  const BookingSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: const [
          SkeletonLoader(width: 140, height: 18),
          SkeletonLoader(width: 70, height: 20, borderRadius: 20),
        ]),
        const SizedBox(height: 12),
        const SkeletonLoader(width: 180, height: 14),
        const SizedBox(height: 12),
        Row(children: const [
          SkeletonLoader(width: 60, height: 16),
          SizedBox(width: 12),
          SkeletonLoader(width: 100, height: 16),
        ]),
        const SizedBox(height: 16),
        const Divider(color: AppColors.border),
        const SizedBox(height: 12),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: const [
          SkeletonLoader(width: 80, height: 24),
          SkeletonLoader(width: 120, height: 36),
        ]),
      ]),
    );
  }
}

// ── App Badge ──
class AppBadge extends StatelessWidget {
  final String text;
  final Color background;
  final Color color;
  const AppBadge({super.key, required this.text, required this.background, required this.color});

  factory AppBadge.success(String text) => AppBadge(text: text, background: AppColors.successLight, color: AppColors.success);
  factory AppBadge.warning(String text) => AppBadge(text: text, background: AppColors.warningLight, color: AppColors.warning);
  factory AppBadge.danger(String text) => AppBadge(text: text, background: AppColors.dangerLight, color: AppColors.danger);
  factory AppBadge.primary(String text) => AppBadge(text: text, background: AppColors.primaryLight, color: AppColors.primaryDark);
  factory AppBadge.neutral(String text) => AppBadge(text: text, background: AppColors.background, color: AppColors.text2);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(20)),
      child: Text(text, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
    );
  }
}

// ── License Plate ──
class LicensePlate extends StatelessWidget {
  final String text;
  const LicensePlate({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.warningLight,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: AppColors.warning, width: 1),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: 'monospace',
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: AppColors.warning,
        ),
      ),
    );
  }
}

// ── Info Row ──
class InfoRow extends StatelessWidget {
  final String label;
  final Widget value;
  final bool isLast;
  const InfoRow({super.key, required this.label, required this.value, this.isLast = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: BoxDecoration(
        border: isLast ? null : const Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: AppColors.text2)),
          value,
        ],
      ),
    );
  }
}

// ── Metric Card ──
class MetricCard extends StatelessWidget {
  final String value;
  final String label;
  final Color? valueColor;
  const MetricCard({super.key, required this.value, required this.label, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: valueColor ?? AppColors.text1)),
          const SizedBox(height: 3),
          Text(label, style: const TextStyle(fontSize: 11, color: AppColors.text2)),
        ],
      ),
    );
  }
}

// ── Progress Bar ──
class AppProgressBar extends StatelessWidget {
  final double value; // 0.0 to 1.0
  final Color color;
  const AppProgressBar({super.key, required this.value, this.color = AppColors.primary});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 6,
      decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(99)),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: value.clamp(0.0, 1.0),
        child: Container(
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(99)),
        ),
      ),
    );
  }
}

// ── Section Header ──
class SectionHeader extends StatelessWidget {
  final String text;
  final Widget? action;
  const SectionHeader({super.key, required this.text, this.action});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.text1)),
          if (action != null) action!,
        ],
      ),
    );
  }
}

// ── Divider Dashed ──
class DashedDivider extends StatelessWidget {
  const DashedDivider({super.key});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: LayoutBuilder(builder: (context, constraints) {
        const dashWidth = 6.0;
        const dashSpace = 4.0;
        final count = (constraints.maxWidth / (dashWidth + dashSpace)).floor();
        return Row(
          children: List.generate(count, (_) => Container(
            width: dashWidth, height: 1.5, margin: const EdgeInsets.only(right: dashSpace),
            color: AppColors.border,
          )),
        );
      }),
    );
  }
}

// ── Star Rating Display ──
class StarRating extends StatelessWidget {
  final double rating;
  final double size;
  const StarRating({super.key, required this.rating, this.size = 14});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        return Icon(
          i < rating.floor() ? Icons.star : (i < rating ? Icons.star_half : Icons.star_border),
          size: size,
          color: const Color(0xFFFFB800),
        );
      }),
    );
  }
}

// ── App Card ──
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final VoidCallback? onTap;
  const AppCard({super.key, required this.child, padding, this.onTap}) : padding = padding;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).cardTheme.color,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Container(
          padding: padding ?? const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: Theme.of(context).dividerColor),
          ),
          child: child,
        ),
      ),
    );
  }
}

// ── Toast helper ──
void showAppToast(BuildContext context, String message) {
  ScaffoldMessenger.of(context).clearSnackBars();
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(message, style: const TextStyle(fontWeight: FontWeight.w500)),
    backgroundColor: AppColors.text1,
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    margin: const EdgeInsets.all(12),
    duration: const Duration(milliseconds: 2800),
  ));
}

// ── Bottom Sheet helper ──
Future<void> showAppSheet(BuildContext context, {required Widget child}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: child,
    ),
  );
}

// ── Loading & Empty States ──

class AppLoadingIndicator extends StatelessWidget {
  final String? message;
  const AppLoadingIndicator({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(strokeWidth: 3, color: AppColors.primary),
          if (message != null) ...[
            const SizedBox(height: 16),
            Text(message!, style: const TextStyle(fontSize: 14, color: AppColors.text2)),
          ]
        ],
      ),
    );
  }
}

class AppEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(color: AppColors.background, shape: BoxShape.circle),
              child: Icon(icon, size: 48, color: AppColors.text3),
            ),
            const SizedBox(height: 24),
            Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.text1)),
            const SizedBox(height: 8),
            Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, color: AppColors.text2, height: 1.5)),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 24),
              SizedBox(
                width: 200,
                child: ElevatedButton(onPressed: onAction, child: Text(actionLabel!)),
              ),
            ]
          ],
        ),
      ),
    );
  }
}
