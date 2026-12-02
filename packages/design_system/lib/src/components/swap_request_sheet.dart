import 'package:flutter/material.dart';

import '../tokens/app_spacing.dart';

/// Candidate shown in the swap request sheet.
class SwapCandidate {
  const SwapCandidate({
    required this.id,
    required this.name,
    required this.initials,
    this.available = true,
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
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: false,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (context) => _SwapSheet(candidates: candidates),
  );
}

class _SwapSheet extends StatefulWidget {
  const _SwapSheet({required this.candidates});

  final List<SwapCandidate> candidates;

  @override
  State<_SwapSheet> createState() => _SwapSheetState();
}

class _SwapSheetState extends State<_SwapSheet> {
  String? _selected;

  @override
  void initState() {
    super.initState();
    // A disponibilidade não vem de uma fonte real: não prometemos nada na UI.
    if (widget.candidates.isNotEmpty) _selected = widget.candidates.first.id;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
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
            if (widget.candidates.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                child: Text(
                  'Nenhum colega disponível para cobrir seu turno.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              )
            else
              for (final candidate in widget.candidates)
                ListTile(
                selected: _selected == candidate.id,
                onTap: () => setState(() => _selected = candidate.id),
                title: Text(candidate.name),
                trailing: Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: _selected == candidate.id
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).colorScheme.outline,
                      width: 2,
                    ),
                  ),
                  child: _selected == candidate.id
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
            const SizedBox(height: AppSpacing.md),
            FilledButton(
              onPressed: _selected == null
                  ? null
                  : () => Navigator.pop(context, _selected),
              child: const Text('Enviar solicitação'),
            ),
          ],
        ),
      ),
    );
  }
}
