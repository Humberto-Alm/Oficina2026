// lib/models/config_model.dart
class ConfigModel {
  String vendor;
  String model;
  String phone;
  String vehicle;
  int kmvehi;
  int txgpsi;
  int txaccel;

  ConfigModel({
    required this.vendor,
    required this.model,
    required this.phone,
    required this.vehicle,
    required this.kmvehi,
    required this.txgpsi,
    required this.txaccel,
  });

  factory ConfigModel.fromPreferences(Map<String, dynamic> prefs) {
    return ConfigModel(
      vendor: prefs['vendor'] ?? '',
      model: prefs['model'] ?? '',
      phone: prefs['phone'] ?? 'Portrait',
      vehicle: prefs['vehicle'] ?? '',
      kmvehi: prefs['kmvehi'] ?? 0,
      txgpsi: prefs['txgpsi'] ?? 0,
      txaccel: prefs['txaccel'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'vendor': vendor,
      'model': model,
      'phone': phone,
      'vehicle': vehicle,
      'kmvehi': kmvehi,
      'txgpsi': txgpsi,
      'txaccel': txaccel,
    };
  }
}
