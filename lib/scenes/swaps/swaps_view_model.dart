import 'package:cuco_design_system/cuco_design_system.dart' as ds;
import 'package:flutter/foundation.dart';

import '../../data/services/swap_service.dart';
import '../../shared/app_events.dart';
import 'swaps_coordinator.dart';
import '../../core/network/api_exception.dart';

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
  SwapsViewModel({required this.coordinator, required this.service}) {
    swapRevision.addListener(_onSwapRevision);
    load();
  }

  void _onSwapRevision() => load();

  final SwapsCoordinator coordinator;
  final SwapService service;

  bool _showHistory = false;
  String? _lastRequest;
  String? _errorMessage;
  List<SwapItem> _items = <SwapItem>[];

  bool get showHistory => _showHistory;
  String? get lastRequest => _lastRequest;
  String? get errorMessage => _errorMessage;

  /// Candidates supplied by the data layer, not by the View.
  List<ds.SwapCandidate> get candidates => const <ds.SwapCandidate>[
    ds.SwapCandidate(
      id: 'Carlos Mendes',
      name: 'Carlos Mendes',
      initials: 'CM',
    ),
    ds.SwapCandidate(id: 'Julia Santos', name: 'Julia Santos', initials: 'JS'),
  ];

  List<SwapItem> get items {
    final visible = _showHistory
        ? _items.where((item) => item.status != ds.SwapStatus.awaiting)
        : _items.where((item) => item.status == ds.SwapStatus.awaiting);
    return visible.toList(growable: false);
  }

  static ds.SwapStatus _status(String value) => switch (value) {
    'accepted' => ds.SwapStatus.approved,
    'rejected' => ds.SwapStatus.rejected,
    _ => ds.SwapStatus.awaiting,
  };

  static String _statusLabel(String value) => switch (value) {
    'accepted' => 'Aceita',
    'rejected' => 'Recusada',
    _ => 'Aguardando aceite',
  };

  Future<void> load() async {
    try {
      final data = await service.list();
      _items = data
          .map(
            (item) => SwapItem(
              id: item.id,
              title: item.title,
              subtitle: item.subtitle,
              statusLabel: _statusLabel(item.status),
              status: _status(item.status),
              canCancel: item.status == 'awaiting',
            ),
          )
          .toList(growable: false);
      _errorMessage = null;
    } on ApiException catch (error) {
      _errorMessage = error.message;
    } catch (_) {
      _errorMessage = 'Não foi possível carregar as trocas.';
    }
    notifyListeners();
  }

  void setHistory(bool value) {
    _showHistory = value;
    notifyListeners();
  }

  Future<void> cancel(String id) async {
    try {
      await service.cancel(id);
      _items = _items.where((item) => item.id != id).toList();
      _lastRequest = 'Solicitação cancelada.';
      swapRevision.value++;
    } catch (_) {
      _lastRequest = 'Não foi possível cancelar. Tente novamente.';
    }
    notifyListeners();
  }

  Future<void> requestSwap(String? candidateId) async {
    if (candidateId == null) return;
    try {
      final created = await service.create(
        title: 'Próximo turno',
        subtitle: 'Para $candidateId',
      );
      _items = <SwapItem>[
        SwapItem(
          id: created.id,
          title: created.title,
          subtitle: created.subtitle,
          statusLabel: _statusLabel(created.status),
          status: _status(created.status),
          canCancel: true,
        ),
        ..._items,
      ];
      _showHistory = false;
      _lastRequest = 'Solicitação enviada para $candidateId.';
      swapRevision.value++;
    } catch (_) {
      _lastRequest = 'Não foi possível enviar. Tente novamente.';
    }
    notifyListeners();
  }

  void back() => coordinator.goBack();

  @override
  void dispose() {
    swapRevision.removeListener(_onSwapRevision);
    super.dispose();
  }
}
