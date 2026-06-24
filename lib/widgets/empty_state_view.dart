import 'package:flutter/material.dart';

/// Reusable friendly error / empty state widget.
/// Reused for: API errors, offline with empty cache, empty search results, filter no-match.
class EmptyStateView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  /// Convenience constructor for the "no internet, no cache" case.
  factory EmptyStateView.offline({VoidCallback? onRetry}) => EmptyStateView(
        icon: Icons.cloud_off_rounded,
        title: 'Kamu sedang offline',
        message:
            'Koneksi internet tidak tersedia dan belum ada data tersimpan.\nHubungkan ke internet dan coba lagi.',
        actionLabel: 'Coba Lagi',
        onAction: onRetry,
      );

  /// Convenience constructor for "no search results".
  factory EmptyStateView.noResults(String query) => EmptyStateView(
        icon: Icons.search_off_rounded,
        title: 'Tidak ada hasil',
        message: 'Tidak ditemukan kota yang cocok dengan "$query".',
      );

  /// Generic error.
  factory EmptyStateView.error({
    required String message,
    VoidCallback? onRetry,
  }) =>
      EmptyStateView(
        icon: Icons.error_outline_rounded,
        title: 'Ups, terjadi kesalahan',
        message: message,
        actionLabel: onRetry != null ? 'Coba Lagi' : null,
        onAction: onRetry,
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 80, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              title,
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: Colors.grey.shade600),
              textAlign: TextAlign.center,
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.refresh),
                label: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
