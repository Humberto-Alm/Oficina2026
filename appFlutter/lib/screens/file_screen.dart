import 'package:flutter/material.dart';
import '../controllers/file_controller.dart';
import 'dart:io';
import '../l10n/app_localizations.dart';

class FileScreen extends StatefulWidget {
  @override
  _FileScreenState createState() => _FileScreenState();
}

class _FileScreenState extends State<FileScreen> {
  final FileService _fileService = FileService();
  List<FileSystemEntity> _files = [];
  Directory? _currentDirectory;
  bool _showShareButton = false;

  @override
  void initState() {
    super.initState();
    _loadFiles();
  }

  Future<void> _loadFiles() async {
    final path = await _fileService.getLocalPath();
    final entities = await _fileService.getEntities(path: path);

    setState(() {
      _files = entities.where((entity) {
        final name = entity.path.split('/').last;
        return !name.startsWith('res') && name != 'flutter_assets';
      }).toList();
      _currentDirectory = Directory(path);
      _showShareButton = false;
    });
  }

  Future<void> _backDire() async {
    if (_currentDirectory != null) {
      final parentDirectory = _currentDirectory!.parent;
      final rootPath = await _fileService.getLocalPath();
      if (_currentDirectory!.path != rootPath) {
        final entities = await _fileService.getEntities(path: parentDirectory.path);
        setState(() {
          _files = entities.where((entity) {
            final name = entity.path.split('/').last;
            return !name.startsWith('res') && name != 'flutter_assets';
          }).toList();
          _currentDirectory = parentDirectory;
          _showShareButton = parentDirectory.path != rootPath;
        });
      }
    }
  }

  Future<void> _deleteFile(File file) async {
    await _fileService.deleteFile(file);
    _loadFiles();
  }

  Future<void> _shareFile(File file) async {
    await _fileService.shareFile(file);
  }

  Future<void> _deleteAllFiles() async {
    await _fileService.deleteAllFiles();
    _loadFiles();
  }

  Future<void> _navigateToDirectory(Directory directory) async {
    final entities = await _fileService.getEntities(path: directory.path);
    setState(() {
      _files = entities;
      _currentDirectory = directory;
      _showShareButton = directory.path != _fileService.getLocalPath();
    });
  }

  Future<void> _shareDireZip() async {
    if (_currentDirectory != null) {
      await _fileService.shareDire(_currentDirectory!);
    }
  }

  Future<void> _showDeleteConfirmationDialog() async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(AppLocalizations.of(context)!.confirmDeleteTitle),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text(AppLocalizations.of(context)!.confirmDeleteMessage),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.yellow[800],
              ),
              child: Text(AppLocalizations.of(context)!.cancel),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.yellow[800],
              ),
              child: Text(AppLocalizations.of(context)!.delete),
              onPressed: () {
                Navigator.of(context).pop();
                _deleteAllFiles();
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _showDeleteConfirmationDialogSingle(File file) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(AppLocalizations.of(context)!.confirmDeleteTitle),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text(AppLocalizations.of(context)!.confirmDeleteMessage),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.yellow[800],
              ),
              child: Text(AppLocalizations.of(context)!.cancel),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.yellow[800],
              ),
              child: Text(AppLocalizations.of(context)!.delete),
              onPressed: () {
                Navigator.of(context).pop();
                _deleteFile(file);
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _showRenameDialog() async {
    final currentFolderName = _currentDirectory!.path.split('/').last;
    final TextEditingController _controller = TextEditingController(text: currentFolderName);
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(AppLocalizations.of(context)!.renameFolder),
          content: TextField(
            controller: _controller,
            decoration: InputDecoration(
              hintText: AppLocalizations.of(context)!.enterNewName,
            ),
          ),
          actions: <Widget>[
            TextButton(
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.yellow[800],
              ),
              child: Text(AppLocalizations.of(context)!.cancel),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.yellow[800],
              ),
              child: Text(AppLocalizations.of(context)!.rename),
              onPressed: () async {
                if (_currentDirectory != null) {
                  await _fileService.renameDirectory(_currentDirectory!.path, _controller.text);
                  _loadFiles();
                }
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.titleFiles),
        leading: _currentDirectory != null
            ? FutureBuilder<String>(
          future: _fileService.getLocalPath(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Container();
            } else {
              final rootPath = snapshot.data!;
              if (_currentDirectory!.path != rootPath) {
                return IconButton(
                  icon: Icon(Icons.arrow_back),
                  onPressed: _backDire,
                );
              } else {
                return Container();
              }
            }
          },
        )
            : null,
        actions: [
          if (_showShareButton)
            IconButton(
              icon: Icon(Icons.share),
              onPressed: _shareDireZip,
            ),
          IconButton(
            icon: Icon(Icons.delete_forever),
            onPressed: _showDeleteConfirmationDialog,
          ),
          if (_showShareButton)
            IconButton(
            icon: Icon(Icons.edit),
            onPressed: _showRenameDialog,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView.builder(
          itemCount: _files.length,
          itemBuilder: (context, index) {
            final entity = _files[index];
            bool isDirectory = FileSystemEntity.isDirectorySync(entity.path);

            return ListTile(
              title: Text(entity.path.split('/').last),
              leading: Icon(
                isDirectory ? Icons.folder : Icons.insert_drive_file,
              ),
              onTap: isDirectory
                  ? () => _navigateToDirectory(entity as Directory)
                  : null,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!isDirectory)
                    IconButton(
                      icon: Icon(Icons.share),
                      onPressed: () => _shareFile(entity as File),
                    ),
                  if (!isDirectory)
                    IconButton(
                      icon: Icon(Icons.delete),
                      onPressed: () => _showDeleteConfirmationDialogSingle(entity as File),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
