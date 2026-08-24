import 'dart:async';
import 'package:flutter/material.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../controllers/sensor_controller.dart';
import '../models/gps_data_model.dart';
import '../models/sensordata_model.dart';
import '../services/location_service.dart';
import '../l10n/app_localizations.dart';
import 'package:camera/camera.dart';
import 'camera_screen.dart';



class DataScreen extends StatefulWidget {
  final Function(bool) onCollectingStatusChanged;
  final Function(int) onTabTapped;

  const DataScreen({
    Key? key,
    required this.onCollectingStatusChanged,
    required this.onTabTapped,
  }) : super(key: key);

  @override
  _DataScreenState createState() => _DataScreenState();
}

class _DataScreenState extends State<DataScreen> {
  final SensorController _controller = SensorController();

  SensorData? _currentSensorData;
  GpsData? _currentGpsData;
  SensorData? _latestSensor;
  GpsData? _latestGps;

  bool _isCollecting = false;
  late Timer _uiUpdateTimer;
  final int _uiUpdateRate = 500;

  @override
  void initState() {
    super.initState();

    _controller.sensorDataStream.listen((data) {
      if (_isCollecting) {
        _latestSensor = data;
        _currentSensorData = _latestSensor;
      }
    });

    _controller.gpsDataStream.listen((data) {
      if (_isCollecting) {
        _latestGps = data;
        _currentGpsData = _latestGps;
      }
    });

    _uiUpdateTimer =
        Timer.periodic(Duration(milliseconds: _uiUpdateRate), (timer) {
      if (_isCollecting) {
        setState(() {
          _currentSensorData = _latestSensor;
          _currentGpsData = _latestGps;
        });
      }
    });
  }

  @override
  void dispose() {
    _uiUpdateTimer.cancel();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.titleSensors),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 15),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDataRow(
                    AppLocalizations.of(context)!.latitude,
                    _currentGpsData != null && _isCollecting
                        ? '${_currentGpsData!.latitude}'
                        : ':',
                  ),
                  _buildDataRow(
                    AppLocalizations.of(context)!.longitude,
                    _currentGpsData != null && _isCollecting
                        ? '${_currentGpsData!.longitude}'
                        : ':',
                  ),
                  _buildDataRow(
                    AppLocalizations.of(context)!.accelerometer,
                    _currentSensorData != null && _isCollecting
                        ? 'x: ${_currentSensorData!.accelerometerX.toStringAsFixed(3)}\n'
                            'y: ${_currentSensorData!.accelerometerY.toStringAsFixed(3)}\n'
                            'z: ${_currentSensorData!.accelerometerZ.toStringAsFixed(3)}'
                        : 'x: \ny: \nz: ',
                  ),
                  _buildDataRow(
                    AppLocalizations.of(context)!.gyroscope,
                    _currentSensorData != null && _isCollecting
                        ? 'x: ${_currentSensorData!.gyroscopeX.toStringAsFixed(3)}\n'
                            'y: ${_currentSensorData!.gyroscopeY.toStringAsFixed(3)}\n'
                            'z: ${_currentSensorData!.gyroscopeZ.toStringAsFixed(3)}'
                        : 'x: \ny: \nz: ',
                  ),
                  _buildDataRow(
                    AppLocalizations.of(context)!.speed,
                    _currentGpsData != null && _isCollecting
                        ? '${_currentGpsData!.speed.toStringAsFixed(0)}'
                        : ':',
                  ),
                ],
              ),
            ),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor:
                          _isCollecting ? Colors.red[600] : Colors.yellow[800],
                    ),
                    onPressed: () async {
                      if (_isCollecting) {
                        _controller.stopCollectingData();
                        WakelockPlus.disable();
                        setState(() {
                          _isCollecting = false;
                          _currentGpsData = null;
                          _currentSensorData = null;
                        });
                        widget.onCollectingStatusChanged(false);
                        widget.onTabTapped(2);
                      } else {
                        try {
                          await LocationService().requestLocationActivate();
                          _controller.startCollectingData();
                          WakelockPlus.enable();
                          setState(() {
                            _isCollecting = true;
                          });
                          widget.onCollectingStatusChanged(true);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content:
                                    Text("Coleta de dados iniciada com sucesso!")),
                          );
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("Erro: $e")),
                          );
                        }
                      }
                    },
                    icon: Icon(_isCollecting ? Icons.stop : Icons.play_arrow),
                    label: Text(_isCollecting
                        ? AppLocalizations.of(context)!.stop
                        : AppLocalizations.of(context)!.start),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor: Colors.grey[700],
                    ),
                    onPressed: () async {

                      final cameras = await availableCameras();
                      final firstCamera = cameras.first;
                      final saveDirectory = _controller.currentDirectory;

                      if (saveDirectory == null) {
                        print('Diretório de coleta ainda não foi criado.');
                        return;
                      }

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CameraScreen(
                            camera: firstCamera,
                            saveDirectory: saveDirectory,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.camera_alt, size: 18),
                    label: const Text(""),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 5),
          Text(value, style: const TextStyle(fontSize: 18)),
        ],
      ),
    );
  }
}

