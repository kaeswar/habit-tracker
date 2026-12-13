import 'dart:convert';

import 'package:file_picker/file_picker.dart';

abstract interface class BackupFiles {
  Future<bool> save(String name, String text);
  Future<String?> open();
}

class PhoneBackupFiles implements BackupFiles {
  const PhoneBackupFiles();

  @override
  Future<bool> save(String name, String text) async {
    final saved = await FilePicker.saveFile(
      dialogTitle: 'Save backup',
      fileName: name,
      bytes: utf8.encode(text),
    );
    return saved != null;
  }

  @override
  Future<String?> open() async {
    final file = await FilePicker.pickFile(dialogTitle: 'Choose a backup file');
    return file == null ? null : utf8.decode(await file.readAsBytes(), allowMalformed: true);
  }
}
