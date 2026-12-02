import 'package:flutter/material.dart';

import '../../core/config/app_config.dart';
import '../../core/network/api_client.dart';
import '../../data/services/admin_service.dart';
import '../../shared/app_session.dart';
import 'admin_employees_view.dart';
import 'admin_employees_view_model.dart';

/// Area administrativa; rota so renderiza quando role servidor == admin.
class AdminArea extends StatelessWidget {
  const AdminArea({super.key, required this.session});

  final AppSession session;

  @override
  Widget build(BuildContext context) {
    final client = ApiClient(baseUrl: AppConfig.baseUrl, token: session.token);
    final viewModel = AdminEmployeesViewModel(
      service: HttpAdminService(client),
    );
    return Scaffold(
      key: const Key('admin_shell'),
      appBar: AppBar(title: const Text('Administração')),
      body: AdminEmployeesView(viewModel: viewModel),
    );
  }
}
