import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import 'supabase_service.dart';

class StorageService {
  StorageService._();

  static const _bucket = 'product-images';
  static const _uuid = Uuid();

  static Future<String> uploadProductImage({
    required String vendorId,
    required XFile file,
    String? productId,
  }) async {
    final ext = _extension(file.name);
    final id = productId ?? _uuid.v4();
    final path = '$vendorId/$id.$ext';
    final bytes = await file.readAsBytes();
    final mime = _mimeType(ext);

    await supabase.storage.from(_bucket).uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(
            contentType: mime,
            upsert: true,
            cacheControl: '3600',
          ),
        );

    return supabase.storage.from(_bucket).getPublicUrl(path);
  }

  static String _extension(String name) {
    final dot = name.lastIndexOf('.');
    if (dot == -1) return 'jpg';
    final ext = name.substring(dot + 1).toLowerCase();
    if (ext == 'jpeg') return 'jpg';
    if (['jpg', 'png', 'webp', 'gif'].contains(ext)) return ext;
    return 'jpg';
  }

  static String _mimeType(String ext) {
    switch (ext) {
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'gif':
        return 'image/gif';
      default:
        return 'image/jpeg';
    }
  }
}
