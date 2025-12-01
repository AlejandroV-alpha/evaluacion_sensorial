import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:file_picker/file_picker.dart';
import '../data/supabase_client.dart';

class ImageUploader {
  static final _supabase = SupabaseClientManager.client;

  static Future<PlatformFile?> pickImage({required bool forWeb}) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: forWeb,
    );

    return result != null && result.files.isNotEmpty ? result.files.first : null;
  }

  static Future<String?> uploadImage(PlatformFile file, Uint8List? bytes) async {
    final fileName = 'platos/${DateTime.now().millisecondsSinceEpoch}_${file.name}';

    try {
      if (kIsWeb) {
        await _supabase.storage.from('platos').uploadBinary(fileName, bytes!);
      } else {
        final localFile = File(file.path!);
        await _supabase.storage.from('platos').upload(fileName, localFile);
      }

      return _supabase.storage.from('platos').getPublicUrl(fileName);
    } catch (_) {
      return null;
    }
  }
}