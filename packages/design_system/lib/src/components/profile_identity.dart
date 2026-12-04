import 'package:flutter/material.dart';

import '../theme/app_semantic_colors.dart';
import 'app_avatar.dart';
import 'gap.dart';

/// Shared profile header used by collaborator and administrator scenes.
class ProfileIdentity extends StatelessWidget {
  const ProfileIdentity({
    super.key,
    required this.name,
    required this.email,
    required this.roleLabel,
    this.avatarKey,
    this.avatarSize = 76,
  });

  final String name;
  final String email;
  final String roleLabel;
  final Key? avatarKey;
  final double avatarSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: context.semanticColors.muted,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Gap.lg(),
        Center(
          child: AppAvatar(
            key: avatarKey,
            name: name,
            size: avatarSize,
          ),
        ),
        const Gap.md(),
        Text(
          name,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineMedium,
        ),
        const Gap.xxs(),
        Text(email, textAlign: TextAlign.center, style: muted),
        const Gap.xxs(),
        Text(roleLabel, textAlign: TextAlign.center, style: muted),
      ],
    );
  }
}
