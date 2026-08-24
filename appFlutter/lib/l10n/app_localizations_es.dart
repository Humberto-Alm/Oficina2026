// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get titleSettings => 'Configuraciones';

  @override
  String get titleFiles => 'Archivos';

  @override
  String get titleSensors => 'Datos de los sensores';

  @override
  String get position => 'Orientación del teléfono';

  @override
  String get vendor => 'Fabricante';

  @override
  String get model => 'Modelo';

  @override
  String get landscape => 'Paisaje';

  @override
  String get portrait => 'Retrato';

  @override
  String get vehicle => 'Marca/Modelo del coche';

  @override
  String get mileage => 'Kilometraje';

  @override
  String get gpsSampleRate => 'Frecuencia de actualización GPS (ms)';

  @override
  String get sensorSampleRate =>
      'Frecuencia de actualización del sensores (Hz)';

  @override
  String get save => 'Guardar';

  @override
  String get files => 'Archivos';

  @override
  String get latitude => 'Latitud';

  @override
  String get longitude => 'Longitud';

  @override
  String get speed => 'Speed';

  @override
  String get accelerometer => 'Acelerómetro';

  @override
  String get gyroscope => 'Giroscopio';

  @override
  String get start => 'Empezar';

  @override
  String get stop => 'Acabar';

  @override
  String get saveConfig => '¡Configuración guardada!';

  @override
  String get confirmDeleteTitle => 'Eliminar todos los archivos';

  @override
  String get confirmDeleteMessage =>
      '¿Está seguro de que desea eliminar todos los archivos? (esta acción no se puede deshacer)';

  @override
  String get delete => 'Eliminar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get renameFolder => 'Renombrar carpeta';

  @override
  String get enterNewName => 'Nuevo nombre';

  @override
  String get rename => 'Renombrar';
}
