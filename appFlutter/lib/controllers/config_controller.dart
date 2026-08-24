import 'package:shared_preferences/shared_preferences.dart';
import '../models/config_model.dart';

class ConfigController {
  Future<ConfigModel> loadConfig() async {
    final prefs = await SharedPreferences.getInstance();
    final config = {
      'vendor': prefs.getString('vendor'),
      'model': prefs.getString('model'),
      'phone': prefs.getString('phone'),
      'vehicle': prefs.getString('vehicle'),
      'kmvehi': prefs.getInt('kmvehi'),
      'txgpsi': prefs.getInt('txgpsi'),
      'txaccel': prefs.getInt('txaccel'),
    };
    return ConfigModel.fromPreferences(config);
  }

  Future<void> saveConfig(ConfigModel config) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('vendor', config.vendor);
    await prefs.setString('model', config.model);
    await prefs.setString('phone', config.phone);
    await prefs.setString('vehicle', config.vehicle);
    await prefs.setInt('kmvehi', config.kmvehi);
    await prefs.setInt('txgpsi', config.txgpsi);
    await prefs.setInt('txaccel', config.txaccel);
  }
}
