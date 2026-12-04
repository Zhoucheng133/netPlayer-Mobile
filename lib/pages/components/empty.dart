import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// 通用空状态占位提示。
///
/// [icon] 顶部图标，[title] 主标题，[message] 补充说明，
/// [compact] 为 true 时使用更小的尺寸，适合嵌入卡片等狭窄区域。
class Empty extends StatelessWidget {
  final IconData icon;
  final String? title;
  final String? message;
  final bool compact;

  const Empty({
    super.key,
    this.icon = Icons.inbox_rounded,
    this.title,
    this.message,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return _PlaceholderLayout(
      icon: icon,
      title: title ?? 'empty'.tr,
      message: message,
      compact: compact,
    );
  }
}

/// 搜索页专用的占位提示。
///
/// 搜索已完成但没有匹配结果时展示，并把 [keyword] 显示出来。
class SearchPlaceholder extends StatelessWidget {
  final String keyword;

  const SearchPlaceholder({
    super.key,
    required this.keyword,
  });

  @override
  Widget build(BuildContext context) {
    return _PlaceholderLayout(
      icon: Icons.search_off_rounded,
      title: 'searchEmpty'.tr,
      message: 'searchNoResultTip'.tr,
      keyword: keyword,
    );
  }
}

class NoPlaylist extends StatelessWidget {
  const NoPlaylist({super.key});

  @override
  Widget build(BuildContext context) {
    return _PlaceholderLayout(
      icon: Icons.queue_music_rounded,
      title: 'noplaylist'.tr,
    );
  }
}

class _PlaceholderLayout extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? message;
  final String? keyword;
  final bool compact;

  const _PlaceholderLayout({
    required this.icon,
    required this.title,
    this.message,
    this.keyword,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final colors = theme.colorScheme;
    final accent = colors.primary;

    final badgeSize = compact ? 46.0 : 84.0;
    final badgeRadius = compact ? 14.0 : 26.0;
    final iconSize = compact ? 19.0 : 34.0;

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 8 : 24,
          vertical: compact ? 8 : 20,
        ),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) => Opacity(
            opacity: value,
            child: Transform.translate(
              offset: Offset(0, (1 - value) * 8),
              child: child,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: badgeSize,
                height: badgeSize,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(badgeRadius),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      accent.withAlpha(dark ? 54 : 34),
                      accent.withAlpha(dark ? 14 : 8),
                    ],
                  ),
                  border: Border.all(color: accent.withAlpha(dark ? 70 : 46)),
                ),
                child: Icon(icon, size: iconSize, color: accent),
              ),
              SizedBox(height: compact ? 10 : 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: compact ? 12 : 16,
                  fontWeight: FontWeight.w600,
                  letterSpacing: .1,
                  color: colors.onSurface,
                ),
              ),
              if (message != null) ...[
                const SizedBox(height: 6),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: compact ? 170 : 330),
                  child: Text(
                    message!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: compact ? 11 : 12.5,
                      height: 1.5,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
              if (keyword != null && keyword!.isNotEmpty) ...[
                const SizedBox(height: 14),
                _KeywordPill(keyword: keyword!, accent: accent),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _KeywordPill extends StatelessWidget {
  final String keyword;
  final Color accent;

  const _KeywordPill({required this.keyword, required this.accent});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      constraints: const BoxConstraints(maxWidth: 280),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: accent.withAlpha(18),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: accent.withAlpha(45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search_rounded, size: 13, color: accent),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              '“$keyword”',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}
