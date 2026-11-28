import 'package:cuco_mobile/core/network/api_exception.dart';
import 'package:cuco_mobile/data/models/auth_response.dart';
import 'package:cuco_mobile/data/models/shift.dart';
import 'package:cuco_mobile/data/models/shift_page.dart';
import 'package:cuco_mobile/data/models/shift_summary.dart';
import 'package:cuco_mobile/data/models/user.dart';
import 'package:cuco_mobile/data/services/auth_service.dart';
import 'package:cuco_mobile/data/services/shift_service.dart';
import 'package:cuco_mobile/scenes/home/home_coordinator.dart';
import 'package:cuco_mobile/scenes/login/login_coordinator.dart';
import 'package:cuco_mobile/scenes/login/server_login.dart';
import 'package:cuco_mobile/scenes/profile/profile_coordinator.dart';
import 'package:cuco_mobile/scenes/shift_detail/shift_detail_coordinator.dart';

const fakeUser = User(
  id: 'user-1',
  name: 'Ana Ribeiro',
  email: 'ana@cuco.com.br',
  role: 'collaborator',
);

const fakeAuthResponse = AuthResponse(
  token: 'mock-jwt-user-1',
  tokenType: 'Bearer',
  expiresIn: 3600,
  user: fakeUser,
);

Shift fakeShift({
  String id = 'shift-001',
  ShiftStatus status = ShiftStatus.confirmed,
}) {
  return Shift(
    id: id,
    title: 'Recepção — Turno da manhã',
    sector: 'Recepção',
    date: '2026-11-28',
    startTime: '08:00',
    endTime: '16:00',
    status: status,
    collaboratorId: fakeUser.id,
    collaboratorName: fakeUser.name,
    notes: 'Levar crachá.',
    createdAt: '2026-11-20T10:00:00Z',
  );
}

final fakeShiftPage = ShiftPage(
  items: [
    fakeShift(),
    fakeShift(id: 'shift-002', status: ShiftStatus.pending),
  ],
  page: 1,
  perPage: 20,
  total: 2,
  totalPages: 1,
);

const fakeSummary = ShiftSummary(
  total: 2,
  confirmed: 1,
  pending: 1,
  cancelled: 0,
  totalHours: 16,
  weekHours: 16,
);

class FakeAuthService implements AuthService {
  FakeAuthService({this.error, this.logoutCalls = 0});

  Object? error;
  int logoutCalls;
  int loginCalls = 0;
  int currentUserCalls = 0;

  @override
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    loginCalls++;
    if (error != null) throw error!;
    return fakeAuthResponse;
  }

  @override
  Future<User> currentUser({String? token}) async {
    currentUserCalls++;
    if (error != null) throw error!;
    return fakeUser;
  }

  @override
  Future<void> logout() async {
    logoutCalls++;
    if (error != null) throw error!;
  }
}

class FakeShiftService implements ShiftService {
  FakeShiftService({
    ShiftPage? page,
    ShiftSummary? summary,
    Shift? detail,
    this.error,
  }) : _page = page ?? fakeShiftPage,
       _summary = summary ?? fakeSummary,
       // ignore: prefer_initializing_formals
       _detail = detail;

  final ShiftPage _page;
  final ShiftSummary _summary;
  final Shift? _detail;
  Object? error;
  ShiftStatus? lastStatus;
  String? confirmedId;
  String? removedId;

  @override
  Future<ShiftPage> listShifts({
    ShiftStatus? status,
    int page = 1,
    int perPage = 20,
  }) async {
    lastStatus = status;
    if (error != null) throw error!;
    return _page;
  }

  @override
  Future<ShiftSummary> summary() async {
    if (error != null) throw error!;
    return _summary;
  }

  @override
  Future<Shift> detail(String id) async {
    if (error != null) throw error!;
    return _detail ?? fakeShift(id: id);
  }

  @override
  Future<Shift> create({
    required String title,
    required String sector,
    required String date,
    required String startTime,
    required String endTime,
    String? notes,
  }) async {
    if (error != null) throw error!;
    return fakeShift();
  }

  @override
  Future<Shift> update(String id, Map<String, dynamic> changes) async {
    if (error != null) throw error!;
    return fakeShift(id: id);
  }

  @override
  Future<Shift> confirm(String id) async {
    confirmedId = id;
    if (error != null) throw error!;
    return fakeShift(id: id, status: ShiftStatus.confirmed);
  }

  @override
  Future<void> remove(String id) async {
    removedId = id;
    if (error != null) throw error!;
  }
}

class FakeLoginCoordinator implements LoginCoordinator {
  int calls = 0;
  int forgotCalls = 0;
  User? user;
  String? token;

  @override
  void goToHome(User user, String token) {
    calls++;
    this.user = user;
    this.token = token;
  }

  @override
  void goToForgotPassword() => forgotCalls++;
}

class FakeLoginServer implements ServerLogin {
  FakeLoginServer({this.error});

  Object? error;
  int calls = 0;

  @override
  Future<AuthResponse> fetchLogin({
    required String email,
    required String password,
  }) async {
    calls++;
    if (error != null) throw error!;
    return fakeAuthResponse;
  }
}

class FakeHomeCoordinator implements HomeCoordinator {
  int detailCalls = 0;
  int profileCalls = 0;
  int loginCalls = 0;
  int calendarCalls = 0;
  int shiftsCalls = 0;
  int swapsCalls = 0;
  int notificationsCalls = 0;
  int attendanceCalls = 0;
  Shift? openedShift;
  User? profileUser;

  @override
  void openShiftDetail(Shift shift) {
    detailCalls++;
    openedShift = shift;
  }

  @override
  void openProfile(User user) {
    profileCalls++;
    profileUser = user;
  }

  @override
  void goToProfile(User user) => openProfile(user);

  @override
  void goToLogin() => loginCalls++;

  @override
  void openCalendar() => calendarCalls++;

  @override
  void openShifts() => shiftsCalls++;

  @override
  void openSwaps() => swapsCalls++;

  @override
  void openNotifications() => notificationsCalls++;

  @override
  void openAttendance() => attendanceCalls++;
}

class FakeShiftDetailCoordinator implements ShiftDetailCoordinator {
  int calls = 0;
  int swapCalls = 0;
  int attendanceCalls = 0;

  @override
  void goBack() => calls++;

  @override
  void openSwap() => swapCalls++;

  @override
  void openAttendance() => attendanceCalls++;
}

class FakeProfileCoordinator implements ProfileCoordinator {
  int loginCalls = 0;
  int backCalls = 0;

  @override
  void goToLogin() => loginCalls++;

  @override
  void goBack() => backCalls++;
}

class ApiError extends ApiException {
  const ApiError(String message)
    : super(statusCode: 500, code: 'test_error', message: message);
}
