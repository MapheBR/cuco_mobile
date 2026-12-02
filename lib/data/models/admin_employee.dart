import '../services/attendance_service.dart';
import '../services/swap_service.dart';
import 'shift.dart';

/// Funcionario retornado pelo MVP admin; nenhum dado de funcionario e fixo.
class AdminEmployee {
  const AdminEmployee({
    required this.id,
    required this.name,
    required this.nome,
    required this.email,
    required this.role,
    required this.cargo,
    required this.dadosDemonstracao,
    required this.escalas,
    required this.horasNoMes,
    required this.ponto,
    required this.trocas,
  });

  final String id;
  final String name;
  final String nome;
  final String email;
  final String role;
  final String cargo;
  final bool dadosDemonstracao;
  final List<Shift> escalas;
  final double horasNoMes;
  final AttendanceData? ponto;
  final List<SwapData> trocas;

  factory AdminEmployee.fromJson(Map<String, dynamic> json) {
    final name = '${json['name'] ?? json['nome'] ?? ''}';
    final pontoRaw = json['ponto'];
    final escalasRaw = json['escalas'] ?? json['schedules'] ?? const <Object>[];
    final trocasRaw = json['trocas'] ?? const <Object>[];
    return AdminEmployee(
      id: '${json['id'] ?? ''}',
      name: name,
      nome: '${json['nome'] ?? name}',
      email: '${json['email'] ?? ''}',
      role: '${json['role'] ?? 'collaborator'}',
      cargo: '${json['cargo'] ?? ''}',
      dadosDemonstracao: json['dadosDemonstracao'] == true ||
          json['dataDemonstracao'] == true,
      escalas: (escalasRaw is List ? escalasRaw : const <Object>[])
          .whereType<Map<String, dynamic>>()
          .map(Shift.fromJson)
          .toList(growable: false),
      horasNoMes: json['horasNoMes'] is num
          ? (json['horasNoMes'] as num).toDouble()
          : double.tryParse('${json['horasNoMes'] ?? 0}') ?? 0,
      ponto: pontoRaw is Map<String, dynamic>
          ? AttendanceData.fromJson(pontoRaw)
          : null,
      trocas: (trocasRaw is List ? trocasRaw : const <Object>[])
          .whereType<Map<String, dynamic>>()
          .map(SwapData.fromJson)
          .toList(growable: false),
    );
  }
}

/// Pagina simples de funcionarios.
class AdminEmployeePage {
  const AdminEmployeePage({required this.items, required this.total});

  final List<AdminEmployee> items;
  final int total;

  factory AdminEmployeePage.fromJson(Map<String, dynamic> json) {
    final raw = json['items'] ?? const <Object>[];
    return AdminEmployeePage(
      items: (raw is List ? raw : const <Object>[])
          .whereType<Map<String, dynamic>>()
          .map(AdminEmployee.fromJson)
          .toList(growable: false),
      total: json['total'] is num ? (json['total'] as num).toInt() : 0,
    );
  }
}
