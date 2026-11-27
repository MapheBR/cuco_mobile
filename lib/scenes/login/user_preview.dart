import '../../data/models/user.dart';

/// Preview user used by the offline login implementation.
abstract final class UserPreview {
  static const User fake = User(
    id: 'user-preview',
    name: 'Ana Ribeiro',
    email: 'ana@cuco.com.br',
    role: 'collaborator',
  );
}
