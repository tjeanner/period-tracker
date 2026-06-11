import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../errors/app_exception.dart';

class EncryptionService {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );
  static const _keyName = 'db_key';

  static Future<void> deleteKey() async {
    await _storage.delete(key: _keyName);
  }

  static Future<Uint8List> init() async {
    try {
      String? stored = await _storage.read(key: _keyName);
      if (stored == null) {
        final bytes = List<int>.generate(32, (_) => Random.secure().nextInt(256));
        stored = base64Encode(bytes);
        await _storage.write(key: _keyName, value: stored);
      }
      return base64Decode(stored);
    } on FormatException catch (e) {
      await _storage.delete(key: _keyName);
      throw DatabaseException('Encryption key corrupted — restart the app', cause: e);
    } catch (e) {
      throw DatabaseException('Cannot access secure storage', cause: e);
    }
  }
}
