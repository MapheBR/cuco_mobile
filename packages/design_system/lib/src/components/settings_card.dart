import 'package:flutter/material.dart';

/// Preference rows of the profile scene, including LGPD and help entries.
class SettingsCard extends StatelessWidget {
  const SettingsCard({
    required this.reminder,
    required this.swapAlert,
    required this.onReminderChanged,
    required this.onSwapAlertChanged,
    required this.onPrivacy,
    required this.onHelp,
    super.key,
  });

  final bool reminder;
  final bool swapAlert;
  final ValueChanged<bool> onReminderChanged;
  final ValueChanged<bool> onSwapAlertChanged;
  final VoidCallback onPrivacy;
  final VoidCallback onHelp;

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
          const Divider(height: 1),
          ListTile(
            title: const Text('Privacidade e dados (LGPD)'),
            trailing: const Icon(Icons.chevron_right),
            onTap: onPrivacy,
          ),
          const Divider(height: 1),
          ListTile(
            title: const Text('Ajuda e contato com o gestor'),
            trailing: const Icon(Icons.chevron_right),
            onTap: onHelp,
          ),
        ],
      ),
    );
  }
}
