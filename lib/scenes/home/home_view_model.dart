import 'package:cuco_design_system/cuco_design_system.dart' as ds;
import 'package:flutter/foundation.dart';

import '../../core/network/api_exception.dart';
import '../../data/models/shift.dart';
import '../../data/models/shift_page.dart';
import '../../data/models/shift_summary.dart';
import '../../data/models/user.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/attendance_service.dart';
import '../../data/services/notification_service.dart';
import '../../data/services/shift_service.dart';
import '../../shared/app_events.dart';
import '../../shared/shift_formatter.dart';
import 'home_coordinator.dart';

/// State and actions of the dashboard scene.
class HomeViewModel extends ChangeNotifier {
  HomeViewModel({
    required this._shiftService,
    required this._authService,
    required this._user,
    required this._coordinator,
    required this.notifications,
    required this.attendance,
  }) {
    notificationRevision.addListener(_onNotificationRevision);
  }

  void _onNotificationRevision() => _refreshUnreadCount();

  Future<void> _refreshUnreadCount() async {
    try {
      final snapshot = await notifications.list();
      _unreadCount = snapshot.unreadCount;
      notifyListeners();
    } catch (_) {
      // Silencioso: o sino mantém o último valor conhecido.
    }
  }

  final ShiftService _shiftService;
  final AuthService _authService;
  final User _user;
  final HomeCoordinator _coordinator;
  final NotificationService notifications;
  final AttendanceService attendance;

  ShiftPage _page = const ShiftPage(
    items: <Shift>[],
    page: 1,
    perPage: 20,
    total: 0,
    totalPages: 0,
  );
  ShiftSummary? _summary;
  ds.ShiftFilter _filter = ds.ShiftFilter.all;
  bool _isLoading = false;
  bool _isSigningOut = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  bool get isSigningOut => _isSigningOut;
  String? get errorMessage => _errorMessage;
  ds.ShiftFilter get filter => _filter;
  String get userName => _user.name;
  String get greeting => 'Olá, ${_user.name.split(' ').first}';
  String get monthLabel => ShiftFormatter.monthLabel();
  bool get isEmpty => _page.isEmpty;

  int _unreadCount = 0;
  bool _isOnShift = false;
  String? _exitMessage;

  int get unreadCount => _unreadCount;

  /// True while there is an entry without an exit in today's attendance.
  bool get isOnShift => _isOnShift;

  String? get exitMessage => _exitMessage;

  void openCalendar() => _coordinator.openCalendar();
  void openShifts() => _coordinator.openShifts();
  void openSwaps() => _coordinator.openSwaps();
  void openNotifications() => _coordinator.openNotifications();
  void openAttendance() => _coordinator.openAttendance();

  /// Registra a saída do turno em andamento no servidor.
  Future<void> registerExit() async {
    try {
      final data = await attendance.clock('exit');
      _isOnShift = false;
      _exitMessage = 'Saída registrada às ${data.exit}.';
    } catch (_) {
      _exitMessage = 'Não foi possível registrar a saída. Tente novamente.';
    }
    notifyListeners();
  }

  /// "quinta, 27 de novembro" — shown under the greeting.
  String get todayLabel => ShiftFormatter.fullDayLabel(DateTime.now());

  /// Closest non-cancelled shift that has not already passed (`date >= agora`).
  Shift? get _nextShiftModel {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final candidates = _page.items
        .where((shift) => shift.status != ShiftStatus.cancelled)
        .where((shift) {
      final date = ShiftFormatter.parseDate(shift.date);
      return date == null || !date.isBefore(today);
    }).toList();
    if (candidates.isEmpty) return null;
    candidates.sort(
      (a, b) => '${a.date}${a.startTime}'.compareTo('${b.date}${b.startTime}'),
    );
    return candidates.first;
  }

  ds.ShiftViewData? get nextShift {
    final shift = _nextShiftModel;
    return shift == null ? null : _toViewData(shift);
  }

  /// Big day number of the next shift, e.g. "28".
  String get nextShiftDayLabel {
    final shift = _nextShiftModel;
    if (shift == null) return '';
    final date = ShiftFormatter.parseDate(shift.date);
    return date == null ? shift.date : '${date.day}';
  }

  /// "quinta, novembro".
  String get nextShiftDateLabel {
    final shift = _nextShiftModel;
    if (shift == null) return '';
    final date = ShiftFormatter.parseDate(shift.date);
    return date == null ? '' : ShiftFormatter.weekdayAndMonth(date);
  }

  String get totalLabel => '${_page.total}';
  String get confirmedLabel => '${_summary?.confirmed ?? 0}';
  String get hoursLabel => ShiftFormatter.hours(_summary?.totalHours ?? 0);

  List<ds.ShiftViewData> get shifts =>
      _page.items.map(_toViewData).toList(growable: false);

  /// Maps the visual filter to the domain status expected by the service.
  ShiftStatus? get _apiStatus => switch (_filter) {
    ds.ShiftFilter.all => null,
    ds.ShiftFilter.confirmed => ShiftStatus.confirmed,
    ds.ShiftFilter.pending => ShiftStatus.pending,
    ds.ShiftFilter.cancelled => ShiftStatus.cancelled,
  };

  /// Cada seção carrega de forma independente: uma falha não apaga as demais.
  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    var failedSections = 0;

    try {
      _page = await _shiftService.listShifts(status: _apiStatus);
    } on ApiException catch (error) {
      _errorMessage = error.message;
      failedSections++;
    } catch (_) {
      _errorMessage = 'Não foi possível carregar suas escalas.';
      failedSections++;
    }

    try {
      _summary = await _shiftService.summary();
    } catch (_) {
      _errorMessage ??= 'Não foi possível carregar o resumo.';
      failedSections++;
    }

    try {
      _unreadCount = (await notifications.list()).unreadCount;
    } catch (_) {
      _errorMessage ??= 'Não foi possível carregar as notificações.';
      failedSections++;
    }

    try {
      final today = await attendance.today();
      _isOnShift = today.entry != null && today.exit == null;
    } catch (_) {
      _errorMessage ??= 'Não foi possível carregar o ponto.';
      failedSections++;
    }

    if (failedSections == 4) _errorMessage = 'Não foi possível carregar a Home.';
    _isLoading = false;
    notifyListeners();
  }

  Future<void> setFilter(ds.ShiftFilter value) async {
    if (_filter == value) return;
    _filter = value;
    notifyListeners();
    await load();
  }

  Future<void> refresh() => load();

  void openShift(String id) {
    for (final shift in _page.items) {
      if (shift.id == id) {
        _coordinator.openShiftDetail(shift);
        return;
      }
    }
  }

  void openProfile() => _coordinator.goToProfile(_user);

  Future<void> signOut() async {
    if (_isSigningOut) return;
    _isSigningOut = true;
    notifyListeners();
    try {
      await _authService.logout();
    } catch (_) {
      // Logging out locally must succeed even if the mock server is offline.
    } finally {
      _isSigningOut = false;
      notifyListeners();
      _coordinator.goToLogin();
    }
  }

  ds.ShiftViewData _toViewData(Shift shift) {
    return ds.ShiftViewData(
      id: shift.id,
      title: shift.title,
      sector: shift.sector,
      dateLabel: ShiftFormatter.dateLabel(shift.date),
      timeLabel: ShiftFormatter.timeRange(shift.startTime, shift.endTime),
      statusLabel: shift.status.label,
      status: switch (shift.status) {
        ShiftStatus.confirmed => ds.ShiftStatus.confirmed,
        ShiftStatus.pending => ds.ShiftStatus.pending,
        ShiftStatus.cancelled => ds.ShiftStatus.cancelled,
      },
      collaboratorName: shift.collaboratorName,
      notes: shift.notes,
    );
  }

  @override
  void dispose() {
    notificationRevision.removeListener(_onNotificationRevision);
    super.dispose();
  }
}