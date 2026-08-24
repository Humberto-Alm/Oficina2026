import 'dart:async';
import 'package:sensors_plus/sensors_plus.dart';

class SensorService {
  AccelerometerEvent? _accelerometerEvent;
  GyroscopeEvent? _gyroscopeEvent;

  StreamSubscription<AccelerometerEvent>? _accelerometerSubscription;
  StreamSubscription<GyroscopeEvent>? _gyroscopeSubscription;

  AccelerometerEvent? get accelerometerEvent => _accelerometerEvent;
  GyroscopeEvent? get gyroscopeEvent => _gyroscopeEvent;

  void startCollectingSensorData(Duration interval) {
    _accelerometerSubscription = accelerometerEventStream(samplingPeriod: interval).listen((event) {
      _accelerometerEvent = event;
    });

    _gyroscopeSubscription = gyroscopeEventStream(samplingPeriod: interval).listen((event) {
      _gyroscopeEvent = event;
    });
  }

  void stopCollectingSensorData() {
    _accelerometerSubscription?.cancel();
    _gyroscopeSubscription?.cancel();
    _accelerometerEvent = null;
    _gyroscopeEvent = null;
  }
}
