import 'dart:async';
import 'package:intl/intl.dart';
import 'package:roadify_logger/controllers/config_controller.dart';
import 'package:roadify_logger/models/config_model.dart';
import 'package:roadify_logger/models/gps_data_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/sensordata_model.dart';
import '../services/location_service.dart';
import '../services/sensor_service.dart';
import 'file_controller.dart';

class SensorController {
  
  final LocationService _locationService = LocationService();
  final SensorService _sensorService = SensorService();
  final FileService _fileService = FileService();
  late ConfigModel _config;
  Timer? _timerSensors;
  Timer? _timerGps;
  Timer? _timerSave;
  late Duration _sensorSamplingRate;
  late int _gpsSamplingRate;
  late int samplingRate;
  List<SensorData> _sensorDataList = [];
  List<SensorData> _sensorDataTmp = [];
  List<GpsData> _gpsDataList = [];
  List<GpsData> _gpsDataTmp = [];

  StreamController<SensorData> _sensorDataController = StreamController<SensorData>.broadcast();
  StreamController<GpsData> _gpsDataController = StreamController<GpsData>.broadcast();
  bool _isStreamClosed = false;

  Stream<SensorData> get sensorDataStream => _sensorDataController.stream;
  Stream<GpsData> get gpsDataStream => _gpsDataController.stream;

  Future<ConfigModel> getConfig() async {
    final config = await ConfigController().loadConfig();
    return config;
  }

  Future<void> getPreferences() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    samplingRate = prefs.getInt('txaccel') ?? 200;
    _gpsSamplingRate = prefs.getInt('txgpsi') ?? 1000;
    convertSamplingRate();
  }

  void convertSamplingRate() {
    _sensorSamplingRate = Duration(milliseconds: 1000 ~/ samplingRate);
  }

  void startCollectingData() async {
 
    await getPreferences();
    await _fileService.createNewDirectory(); 

    if (_isStreamClosed) {
      _sensorDataController = StreamController<SensorData>.broadcast();
      _gpsDataController = StreamController<GpsData>.broadcast();
      _isStreamClosed = false;
    }

    _sensorService.startCollectingSensorData(_sensorSamplingRate);
    _timerGps = Timer.periodic(Duration(milliseconds: _gpsSamplingRate), (timer) async {
      try {
        final position = await _locationService.getCurrentLocation();

        final timestamp = DateFormat('yyyy-MM-dd HH:mm:ss.SSS').format(DateTime.now());

        final gpsData = GpsData(
            latitude: position.latitude,
            longitude: position.longitude,
            speed: position.speed*(3.6),
            timestamp: timestamp);

        _gpsDataController.add(gpsData);
        _gpsDataList.add(gpsData);
      } catch (e) {
        print('Erro ao coletar dados do gps: $e');
      }
    });

    _timerSensors = Timer.periodic(_sensorSamplingRate, (timer) async {
      try {
        final accelerometerEvent = _sensorService.accelerometerEvent;
        final gyroscopeEvent = _sensorService.gyroscopeEvent;

        final timestamp = DateFormat('yyyy-MM-dd HH:mm:ss.SSS').format(DateTime.now());

        final sensorData = SensorData(
            accelerometerX: accelerometerEvent?.x ?? 0.0,
            accelerometerY: accelerometerEvent?.y ?? 0.0,
            accelerometerZ: accelerometerEvent?.z ?? 0.0,
            gyroscopeX: gyroscopeEvent?.x ?? 0.0,
            gyroscopeY: gyroscopeEvent?.y ?? 0.0,
            gyroscopeZ: gyroscopeEvent?.z ?? 0.0,
            timestamp: timestamp);

        _sensorDataController.add(sensorData);
        _sensorDataList.add(sensorData);
  
      } catch (e) {
        print('Erro ao coletar dados do acc e gyro: $e');
      }
    });

    _timerSave = Timer.periodic(const Duration(seconds: 10), (timer) async {
      _sensorDataTmp.addAll(_sensorDataList);
      _gpsDataTmp.addAll(_gpsDataList);
      _sensorDataList.clear();
      _gpsDataList.clear();
      await saveData(_sensorDataTmp, _gpsDataTmp);
      _sensorDataTmp.clear();
      _gpsDataTmp.clear();
    });



  }

  void stopCollectingData() async{

    _config = await getConfig();
    _sensorDataTmp.addAll(_sensorDataList);
    _gpsDataTmp.addAll(_gpsDataList);
    _sensorDataList.clear();
    _gpsDataList.clear();
    await _fileService.saveConfig(_config);
    await saveData(_sensorDataTmp, _gpsDataTmp);
    _sensorDataTmp.clear();
    _gpsDataTmp.clear();
    _timerSensors?.cancel();
    _timerSensors = null;
    _timerGps?.cancel();
    _timerGps = null;
    _timerSave?.cancel();
    _timerSave = null;
    _sensorService.stopCollectingSensorData();
    if (!_isStreamClosed) {
      _sensorDataController.close();
      _gpsDataController.close();
      _isStreamClosed = true;
    }
  }

  Future<void> saveData(List<SensorData> sensorData, List<GpsData> gpsData) async {
    await _fileService.writeGeo(gpsData);
    await _fileService.writeGyroscope(sensorData);
    await _fileService.writeAcc(sensorData);
  }

  String? get currentDirectory => _fileService.currentDirectoryPath;

}
