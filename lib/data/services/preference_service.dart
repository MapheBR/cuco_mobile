import '../../core/network/api_client.dart';

/// Preferências persistidas no MockServer.
class PreferencesData {
  const PreferencesData({required this.reminder, required this.swapAlert});

  final bool reminder;
  final bool swapAlert;

  factory PreferencesData.fromJson(Map<String, dynamic> json) =>
      PreferencesData(
        reminder: json['reminder'] == true,
        swapAlert: json['swapAlert'] == true,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'reminder': reminder,
    'swapAlert': swapAlert,
  };

  PreferencesData copyWith({bool? reminder, bool? swapAlert}) =>
      PreferencesData(
        reminder: reminder ?? this.reminder,
        swapAlert: swapAlert ?? this.swapAlert,
      );
}

class PreferenceService {
  const PreferenceService(this._client);

  final ApiClient _client;

  Future<PreferencesData> get() async =>
      PreferencesData.fromJson(await _client.get('/me/preferences'));

  Future<PreferencesData> update(PreferencesData value) async =>
      PreferencesData.fromJson(
        await _client.patch('/me/preferences', body: value.toJson()),
      );
}
