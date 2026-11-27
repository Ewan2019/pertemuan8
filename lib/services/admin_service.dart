import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/admin_model.dart';

class AdminService {
  static const String fileName = 'admins.json';
  static const int nimN = 523;
  static const int baseAdminId = 2000 + nimN; // 2523

  static const _defaultAdmins = [
    {
      'id': 2523,
      'name': 'Shafwan Awaludin',
      'email': 'shafwan.admin@esaunggul.ac.id',
      'department': 'IT & System Infrastructure',
    },
    {
      'id': 2524,
      'name': 'Budi Santoso',
      'email': 'budi.admin@esaunggul.ac.id',
      'department': 'Academic Administration',
    },
    {
      'id': 2525,
      'name': 'Siti Aminah',
      'email': 'siti.admin@esaunggul.ac.id',
      'department': 'Finance & Operations',
    },
  ];

  static Future<File> getLocalFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/$fileName');
  }

  static Future<String> getJsonFilePath() async {
    final file = await getLocalFile();
    return file.path;
  }

  static Future<File> _ensureFileInitialized() async {
    final file = await getLocalFile();

    if (!await file.exists()) {
      await file.writeAsString(
        const JsonEncoder.withIndent('  ').convert(_defaultAdmins),
      );
    }

    return file;
  }

  static Future<List<dynamic>> _readJsonFile() async {
    final file = await _ensureFileInitialized();
    final contents = await file.readAsString();
    return jsonDecode(contents) as List<dynamic>;
  }

  static Future<void> _writeJsonFile(List<dynamic> admins) async {
    final file = await getLocalFile();
    await file.writeAsString(
      const JsonEncoder.withIndent('  ').convert(admins),
    );
  }

  // GET: Mengambil seluruh data Admin
  static Future<List<Admin>> getAdmins() async {
    await Future.delayed(const Duration(milliseconds: 250));
    final data = await _readJsonFile();
    return data.map((json) => Admin.fromJson(json)).toList();
  }

  // GET: Mengambil satu data Admin berdasarkan ID
  static Future<Admin> getAdmin(int id) async {
    await Future.delayed(const Duration(milliseconds: 250));
    final data = await _readJsonFile();

    final adminMap = data.firstWhere(
      (element) => element['id'] == id,
      orElse: () => null,
    );

    if (adminMap != null) {
      return Admin.fromJson(Map<String, dynamic>.from(adminMap));
    }

    throw Exception('Data admin dengan ID $id tidak ditemukan');
  }

  // DELETE: Menghapus data Admin berdasarkan ID
  static Future<bool> deleteAdmin(int id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final data = await _readJsonFile();

    final index = data.indexWhere((element) => element['id'] == id);

    if (index == -1) {
      return false;
    }

    data.removeAt(index);
    await _writeJsonFile(data);

    return true;
  }

  // Reset data file admins.json kembali ke data awal
  static Future<void> resetToDefault() async {
    final file = await getLocalFile();
    if (await file.exists()) {
      await file.delete();
    }
    await _ensureFileInitialized();
  }
}