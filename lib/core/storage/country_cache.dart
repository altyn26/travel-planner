import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

class CountryCache {
  Future<File> _getFile() async {
    final directory = await getApplicationDocumentsDirectory();

    return File('${directory.path}/countries_cache.json');
  }

  Future<void> save(Map<String, dynamic> json) async {
    final file = await _getFile();

    await file.writeAsString(jsonEncode(json));
  }

  Future<Map<String, dynamic>?> read() async {
    final file = await _getFile();

    if (!await file.exists()) {
      return null;
    }

    final content = await file.readAsString();

    return jsonDecode(content) as Map<String, dynamic>;
  }

  Future<void> clear() async {
    final file = await _getFile();

    if (await file.exists()) {
      await file.delete();
    }
  }
}
