import 'package:flutter/material.dart';

/// Preference switches of the profile scene.
///
/// Rows without a real action were removed: a chevron that does nothing is
/// worse than no row at all.
class SettingsCard extends StatelessWidget {
  const SettingsCard({
    required this.reminder,
    required this.swapAlert,
    required this.onReminderChanged,
    required this.onSwapAlertChanged,
    super.key,
  });

  final bool reminder;
  final bool swapAlert;
  final ValueChanged<bool> onReminderChanged;
  final ValueChanged<bool> onSwapAlertChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          SwitchListTile(
            value: reminder,
            title: const Text('Lembrar escala na véspera'),
            onChanged: onReminderChanged,
          ),
          const Divider(height: 1),
          SwitchListTile(
            value: swapAlert,
            title: const Text('Aviso de troca recebida'),
            onChanged: onSwapAlertChanged,
          ),
        ],
      ),
    );
  }
}
