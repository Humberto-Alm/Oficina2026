import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../controllers/config_controller.dart';
import '../models/config_model.dart';
import '../l10n/app_localizations.dart';

class ConfigScreen extends StatefulWidget {
  const ConfigScreen({super.key});

  @override
  ConfigScreenState createState() => ConfigScreenState();
}

class ConfigScreenState extends State<ConfigScreen> {
  final ConfigController _controller = ConfigController();
  late ConfigModel _config;

  final TextEditingController _manufactureController = TextEditingController();
  final TextEditingController _modelController = TextEditingController();
  final TextEditingController _vehicleController = TextEditingController();
  final TextEditingController _kmvehiController = TextEditingController();
  final TextEditingController _txgpsiController = TextEditingController();
  final TextEditingController _txaccelController = TextEditingController();

  String _isPortrait = 'Portrait';

  @override
  void initState() {
    super.initState();
    _loadConfig();
  }

  Future<void> _loadConfig() async {
    _config = await _controller.loadConfig();
    setState(() {
      _isPortrait = _config.phone;
      _manufactureController.text = _config.vendor;
      _modelController.text = _config.model;
      _vehicleController.text = _config.vehicle;
      _kmvehiController.text = _config.kmvehi.toString();
      _txgpsiController.text = _config.txgpsi.toString();
      _txaccelController.text = _config.txaccel.toString();
    });
  }

  Future<void> _saveConfig() async {
    FocusScope.of(context).unfocus();
    final config = ConfigModel(
      vendor: _manufactureController.text,
      model: _modelController.text,
      phone: _isPortrait,
      vehicle: _vehicleController.text,
      kmvehi: int.parse(_kmvehiController.text),
      txgpsi: int.parse(_txgpsiController.text),
      txaccel: int.parse(_txaccelController.text),
    );
    await _controller.saveConfig(config);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.saveConfig)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.titleSettings),
      ),
      body: SafeArea( 
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  cursorColor: Colors.black,
                  controller: _manufactureController,
                  decoration: InputDecoration(labelText: AppLocalizations.of(context)!.vendor),
                ),
                TextFormField(
                  cursorColor: Colors.black,
                  controller: _modelController,
                  decoration: InputDecoration(labelText: AppLocalizations.of(context)!.model),
                ),
                const SizedBox(height: 10),
                Text(AppLocalizations.of(context)!.position),
                const SizedBox(height: 10),
                DropdownButton<String>(
                  value: _isPortrait,
                  isExpanded: true,
                  items: [
                    DropdownMenuItem(
                      value: 'Portrait',
                      child: Text(AppLocalizations.of(context)!.portrait),
                    ),
                    DropdownMenuItem(
                      value: 'Landscape',
                      child: Text(AppLocalizations.of(context)!.landscape),
                    ),
                  ],
                  onChanged: (String? newValue) {
                    setState(() {
                      _isPortrait = newValue!;
                    });
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  cursorColor: Colors.black,            
                  controller: _vehicleController,
                  decoration: InputDecoration(labelText: AppLocalizations.of(context)!.vehicle),
                ),
                TextFormField(
                  cursorColor: Colors.black,
                  controller: _kmvehiController,
                  decoration: InputDecoration(labelText: AppLocalizations.of(context)!.mileage),
                  keyboardType: TextInputType.number,
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                ),
                TextFormField(
                  cursorColor: Colors.black,
                  controller: _txgpsiController,
                  decoration: InputDecoration(labelText: AppLocalizations.of(context)!.gpsSampleRate),
                  keyboardType: TextInputType.number,
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                ),
                TextFormField(
                  cursorColor: Colors.black,
                  controller: _txaccelController,
                  decoration: InputDecoration(labelText: AppLocalizations.of(context)!.sensorSampleRate),
                  keyboardType: TextInputType.number,
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                ),
                const SizedBox(height: 20),
                Center(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      foregroundColor: Colors.white, 
                      backgroundColor: Colors.yellow[800], 
                    ),
                    onPressed: _saveConfig,
                    child: Text(AppLocalizations.of(context)!.save),
                  ),
                ),

              ],
            ),
          ),
        ),
      ),
    );
  }
}
