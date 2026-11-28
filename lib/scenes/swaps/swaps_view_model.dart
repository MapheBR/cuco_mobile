import 'package:cuco_design_system/cuco_design_system.dart' as ds;
import 'package:flutter/foundation.dart';

import '../../shared/main_tab_coordinator.dart';
import 'swaps_coordinator.dart';

/// Presentation data of one swap request.
class SwapItem {
  const SwapItem({
    required this.id,
    required this.title,
    required this.statusLabel,
    required this.subtitle,
    required this.status,
    this.canCancel = false,
  });

  final String id;
  final String title;
  final String statusLabel;
  final String subtitle;
  final ds.SwapStatus status;
  final bool canCancel;
}

class SwapsViewModel extends ChangeNotifier {
  SwapsViewModel({required this.coordinator});

  final SwapsCoordinator coordinator;

  bool _showHistory = false;
  String? _lastRequest;

  bool get showHistory => _showHistory;
  String? get lastRequest => _lastRequest;

  void openTab(int index) => const MainTabCoordinator().open(index);

  /// Candidates supplied by the coordinator/data layer, not by the View.
  List<ds.SwapCandidate> get candidates => const <ds.SwapCandidate>[
        ds.SwapCandidate(
          id: 'Carlos Mendes',
          name: 'Carlos Mendes',
          initials: 'CM',
          available: true,
        ),
        ds.SwapCandidate(
          id: 'Julia Santos',
          name: 'Julia Santos',
          initials: 'JS',
          available: false,
        ),
      ];

  final List<SwapItem> _items = <SwapItem>[
    const SwapItem(
      id: 's1',
      title: 'Sábado 28',
      statusLabel: 'Aguardando aceite',
      subtitle: 'Para Carlos Mendes',
      status: ds.SwapStatus.awaiting,
      canCancel: true,
    ),
    const SwapItem(
      id: 's2',
      title: 'Sábado 5',
      statusLabel: 'Aguardando gestor',
      subtitle: 'Carlos aceitou. Falta aprovação.',
      status: ds.SwapStatus.awaiting,
    ),
    const SwapItem(
      id: 's3',
      title: 'Quarta 2',
      statusLabel: 'Recusada',
      subtitle: 'Motivo: sem cobertura para o horário.',
      status: ds.SwapStatus.rejected,
    ),
  ];

  List<SwapItem> get items => _showHistory
      ? _items.where((item) => item.status != ds.SwapStatus.awaiting).toList()
      : _items.where((item) => item.status == ds.SwapStatus.awaiting).toList();

  void setHistory(bool value) {
    _showHistory = value;
    notifyListeners();
  }

  void cancel(String id) {
    _items.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  void requestSwap(String? candidateId) {
    if (candidateId == null) return;
    _lastRequest = 'Solicitação enviada para $candidateId.';
    notifyListeners();
  }

  void back() => coordinator.goBack();
}
