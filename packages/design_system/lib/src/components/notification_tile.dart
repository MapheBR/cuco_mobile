import 'package:flutter/material.dart';

import '../tokens/app_radius.dart';

/// One notification row. Unread rows get a subtle tint and a dot.
class NotificationTile extends StatelessWidget {
  const NotificationTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.unread,
    super.key,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool unread;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: onTap != null,
      label: '$title. $subtitle',
      child: ListTile(
        onTap: onTap,
        leading: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: unread
                ? theme.colorScheme.primaryContainer
                : theme.colorScheme.surfaceContainerHighest,
            borderRadius: AppRadius.smAll,
          ),
          child: Icon(icon, size: 18, color: theme.colorScheme.primary),
        ),
        title: Text(
          title,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: unread ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
        subtitle: Text(subtitle, style: theme.textTheme.bodySmall),
        trailing: unread
            ? Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: theme.colorScheme.secondary,
                  shape: BoxShape.circle,
                ),
              )
            : null,
      ),
    );
  }
}
