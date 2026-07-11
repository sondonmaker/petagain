import 'package:flutter/material.dart';

/// Pet Again 공통 색·간격 — 따뜻한 추모 톤 (초록·앰버·브라운)
abstract final class AppColors {
  static const ink = Color(0xFF4E342E);
  static const inkSoft = Color(0xFF6D4C41);
  static const muted = Color(0xFF8D6E63);
  static const cream = Color(0xFFFFF8F0);
  static const creamDeep = Color(0xFFFFF1E0);
  static const leaf = Color(0xFF66BB6A);
  static const leafDeep = Color(0xFF43A047);
  static const leafSoft = Color(0xFFE8F5E9);
  static const amber = Color(0xFFFFB74D);
  static const coral = Color(0xFFFF8A65);
  static const line = Color(0xFFFFE0B2);
  static const card = Color(0xFFFFFFF8);
  static const skyTop = Color(0xFFE3F2E8);
  static const skyBottom = Color(0xFFFFF6EB);
}

class MemorialPageScaffold extends StatelessWidget {
  const MemorialPageScaffold({
    super.key,
    required this.child,
    this.floatingActionButton,
    this.topColor = AppColors.skyTop,
    this.bottomColor = AppColors.skyBottom,
  });

  final Widget child;
  final Widget? floatingActionButton;
  final Color topColor;
  final Color bottomColor;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: floatingActionButton,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [topColor, bottomColor],
          ),
        ),
        child: SafeArea(child: child),
      ),
    );
  }
}

class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.pageTitle,
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: AppTextStyles.caption.copyWith(fontSize: 13, height: 1.35),
                ),
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 8),
            trailing!,
          ],
        ],
      ),
    );
  }
}

class SoftCard extends StatelessWidget {
  const SoftCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.color = AppColors.card,
    this.borderColor = AppColors.line,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(18);
    return Material(
      color: color,
      elevation: 0,
      shadowColor: Colors.transparent,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: borderColor.withValues(alpha: 0.85)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF5D4037).withValues(alpha: 0.04),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

class SoftFilterChip extends StatelessWidget {
  const SoftFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Text(label),
      ),
      selected: selected,
      onSelected: onSelected,
      showCheckmark: false,
      selectedColor: AppColors.leafSoft,
      backgroundColor: Colors.white.withValues(alpha: 0.7),
      side: BorderSide(
        color: selected ? AppColors.leafDeep : AppColors.line,
        width: selected ? 1.6 : 1,
      ),
      labelStyle: TextStyle(
        fontSize: 13,
        fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
        color: selected ? AppColors.leafDeep : AppColors.inkSoft,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
  }
}

class EmptyStateHint extends StatelessWidget {
  const EmptyStateHint({
    super.key,
    required this.emoji,
    required this.message,
    this.action,
  });

  final String emoji;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 40)),
          const SizedBox(height: 14),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.inkSoft,
              height: 1.4,
            ),
          ),
          if (action != null) ...[
            const SizedBox(height: 18),
            action!,
          ],
        ],
      ),
    );
  }
}

class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text, style: AppTextStyles.section);
  }
}

/// 공통 타이포 계층 (제목 / 본문 / 캡션)
abstract final class AppTextStyles {
  static const pageTitle = TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.w800,
    color: AppColors.ink,
    letterSpacing: -0.4,
    height: 1.2,
  );

  static const section = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w700,
    color: AppColors.ink,
    letterSpacing: -0.2,
  );

  static const cardTitle = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w700,
    color: AppColors.ink,
  );

  static const body = TextStyle(
    fontSize: 14,
    height: 1.45,
    color: AppColors.inkSoft,
  );

  static const bodyItalic = TextStyle(
    fontSize: 14,
    height: 1.55,
    fontStyle: FontStyle.italic,
    color: AppColors.inkSoft,
  );

  static const caption = TextStyle(
    fontSize: 12,
    color: AppColors.muted,
  );
}
