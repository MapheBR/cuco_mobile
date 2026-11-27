import 'package:flutter/material.dart';

import '../tokens/app_spacing.dart';

/// Candidate shown in the swap request sheet.
class SwapCandidate {
  const SwapCandidate({
    required this.id,
    required this.name,
    required this.initials,
    required this.available,
  });

  final String id;
  final String name;
  final String initials;
  final bool available;
}

/// Bottom sheet for requesting a shift swap.
Future<String?> showSwapRequestSheet({
  required BuildContext context,
  required List<SwapCandidate> candidates,
}) {
  final selected = ValueNotifier<String?>(
    candidates.where((c) => c.available).firstOrNull?.id,
  );

  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (context) => SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Solicitar troca',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Escolha quem pode cobrir seu turno.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
            ValueListenableBuilder<String?>(
              valueListenable: selected,
              builder: (context, value, _) => Column(
                children: [
                  for (final candidate in candidates)
                    ListTile(
                      onTap: candidate.available
                          ? () => selected.value = candidate.id
                          : null,
                      title: Text(candidate.name),
                      subtitle: Text(
                        candidate.available ? 'Disponível' : 'Conflito no dia',
                      ),
                      trailing: Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: value == candidate.id
                                ? Theme.of(context).colorScheme.primary
                                : Theme.of(context).colorScheme.outline,
                            width: 2,
                          ),
                        ),
                        child: value == candidate.id
                            ? Center(
                                child: Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).colorScheme.primary,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              )
                            : null,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton(
              onPressed: () => Navigator.pop(context, selected.value),
              child: const Text('Enviar solicitação'),
            ),
          ],
        ),
      ),
    ),
  );
}
