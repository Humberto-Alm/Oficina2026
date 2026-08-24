import 'dart:async';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:roadify_logger/models/config_model.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import 'package:archive/archive_io.dart';
import '../models/gps_data_model.dart';
import '../models/sensordata_model.dart';

class FileService {
  String? _directoryPath;

  Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  Future<String> getLocalPath() async {
    return await _localPath;
  }
  
  Future<void> createNewDirectory() async {
    final path = await _localPath;
    String timestamp = DateFormat('yyyy-MM-dd_HH-mm-ss').format(DateTime.now());
    _directoryPath = '$path/$timestamp';

    Directory directory = Directory(_directoryPath!);
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
  }

  Future<void> writeGeo(List<GpsData> gpsDataList) async {
    if (_directoryPath != null) {
      File file = File('$_directoryPath/gps.txt');
      if (!(await file.exists())) {
        await file.writeAsString('lon;lat;kmh;date\n');
      }
      for (var gpsData in gpsDataList) {
        await file.writeAsString(
          '${gpsData.longitude};${gpsData.latitude};${gpsData.speed.toStringAsFixed(2)};${gpsData.timestamp}\n',
          mode: FileMode.append,
        );
      }
    }
  }

  Future<void> writeGyroscope(List<SensorData> sensorDataList) async {
    if (_directoryPath != null) {
      File file = File('$_directoryPath/gyro.txt');
      if (!(await file.exists())) {
        await file.writeAsString('x;y;z;date\n');
      }
      for (var sensorData in sensorDataList) {
        await file.writeAsString(
          '${sensorData.gyroscopeX.toStringAsFixed(8)};'
          '${sensorData.gyroscopeY.toStringAsFixed(8)};'
          '${sensorData.gyroscopeZ.toStringAsFixed(8)};'
          '${sensorData.timestamp}\n',
          mode: FileMode.append,
        );
      }
    }
  }

  Future<void> writeAcc(List<SensorData> sensorDataList) async {
    if (_directoryPath != null) {
      File file = File('$_directoryPath/acc.txt');
      if (!(await file.exists())) {
        await file.writeAsString('x;y;z;date\n');
      }
      for (var sensorData in sensorDataList) {
        await file.writeAsString(
          '${sensorData.accelerometerX.toStringAsFixed(8)};'
          '${sensorData.accelerometerY.toStringAsFixed(8)};'
          '${sensorData.accelerometerZ.toStringAsFixed(8)};'
          '${sensorData.timestamp}\n',
          mode: FileMode.append,
        );
      }
    }
  }

  Future<void> saveConfig(ConfigModel config) async {
    if (_directoryPath != null) {
      File file = File('$_directoryPath/config.txt');
      if (!(await file.exists())) {
        await file.writeAsString(
            'Manufacture;Model;Position;Vehicle;Mileage;Txgpsi;Txaccel\n');
      }
      await file.writeAsString(
        '${config.vendor};${config.model};${config.phone};${config.vehicle};${config.kmvehi};${config.txgpsi};${config.txaccel}\n',
        mode: FileMode.append,
      );
    }
  }


  Future<List<FileSystemEntity>> getEntities({String path = '/'}) async {
    final directory = Directory(path);
    List<FileSystemEntity> entities = await directory.list().toList();
    return entities;
  }

  Future<List<File>> getFiles() async {
    if (_directoryPath != null) {
      final directory = Directory(_directoryPath!);
      List<FileSystemEntity> entities = directory.listSync();
      return entities.whereType<File>().toList();
    } else {
      return [];
    }
  }

  Future<List<Directory>> getDirectories({String path = '/'}) async {
    final directory = Directory(path);
    List<FileSystemEntity> entities = directory.listSync();
    return entities.whereType<Directory>().toList();
  }

  Future<void> shareFile(File file) async {
    try {
      Share.shareXFiles([XFile(file.path)], text: 'Dados Coletados');
    } catch (e) {
      print(e);
    }
  }

  Future<void> deleteFile(File file) async {
    try {
      await file.delete();
    } catch (e) {
      print(e);
    }
  }

  Future<void> deleteDirectory(Directory directory) async {
    try {
      await directory.delete(recursive: true);
    } catch (e) {
      print(e);
    }
  }

  Future<void> deleteAllFiles() async {
    final path = await _localPath;
    final entities = await getEntities(path: path);
    for (var entity in entities) {
      if (entity is File) {
        await deleteFile(entity);
      } else if (entity is Directory) {
        await deleteDirectory(entity);
      }
    }
  }

  Future<void> shareDire(Directory directory) async {
    try {
      
      final zipPath = '${directory.path}.zip';
      final zipFile = File(zipPath);

      final encoder = ZipEncoder();
      final output = OutputFileStream(zipPath);
      encoder.startEncode(output);

      for (var file in directory.listSync(recursive: true)) {
        if (file is File) {
          final data = file.readAsBytesSync();
          final archiveFile = ArchiveFile(file.path.split('/').last, data.length, data);
          encoder.add(archiveFile);
        }
      }

      encoder.endEncode();
      output.close();

      await Share.shareXFiles([XFile(zipFile.path)], text: 'Dados Coletados');

      await zipFile.delete();
    } catch (e) {
      print('Erro ao criar e compartilhar ZIP: $e');
    }
  }

  Future<void> renameDirectory(String currentPath, String newName) async {
    try {
      final directory = Directory(currentPath);
      if (await directory.exists()) {
        final newPath = '${directory.parent.path}/$newName';
        await directory.rename(newPath);
      } else {
        print('Diretório não encontrado');
      }
    } catch (e) {
      print('Error renaming directory: $e');
    }
  }

  String? get currentDirectoryPath => _directoryPath;


}
