// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get titleSettings => 'Settings';

  @override
  String get titleFiles => 'Files';

  @override
  String get titleSensors => 'Sensors data';

  @override
  String get position => 'Phone position';

  @override
  String get vendor => 'Smartphone Manufacturer';

  @override
  String get model => 'Smartphone Model';

  @override
  String get landscape => 'Landscape';

  @override
  String get portrait => 'Portrait';

  @override
  String get vehicle => 'Car Model/Brand';

  @override
  String get mileage => 'Mileage';

  @override
  String get gpsSampleRate => 'GPS Sample Rate(ms)';

  @override
  String get sensorSampleRate => 'Sensors Sample Rate(Hz)';

  @override
  String get save => 'Save';

  @override
  String get files => 'Files';

  @override
  String get latitude => 'Latitude';

  @override
  String get longitude => 'Longitude';

  @override
  String get speed => 'Speed';

  @override
  String get accelerometer => 'Accelerometer';

  @override
  String get gyroscope => 'Gyroscope';

  @override
  String get start => 'Start';

  @override
  String get stop => 'Stop';

  @override
  String get saveConfig => 'Settings saved successfully!';

  @override
  String get confirmDeleteTitle => 'Delete all files';

  @override
  String get confirmDeleteMessage =>
      'Are you sure you want to delete all files? (this action cannot be undone)';

  @override
  String get delete => 'Delete';

  @override
  String get cancel => 'Cancel';

  @override
  String get renameFolder => 'Rename folder';

  @override
  String get enterNewName => 'Enter new name';

  @override
  String get rename => 'Rename';
}
