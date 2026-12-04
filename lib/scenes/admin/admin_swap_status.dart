import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:flutter/material.dart';

/// Traducao visual sem alterar o contrato original da troca.
abstract final class AdminSwapStatus {
  static String label(String status) => switch (status) {
        'awaiting' => 'Aguardando',
        'accepted' => 'Aceita',
        _ => status,
      };

  static Color color(BuildContext context, String status) {
    final semantic = context.semanticColors;
    return switch (status) {
      'awaiting' => semantic.pending,
      'accepted' => semantic.confirmed,
      _ => semantic.muted,
    };
  }

  static SwapStatus visual(String status) => switch (status) {
        'accepted' => SwapStatus.approved,
        'rejected' => SwapStatus.rejected,
        _ => SwapStatus.awaiting,
      };
}
