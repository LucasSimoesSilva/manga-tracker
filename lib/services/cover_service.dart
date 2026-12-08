import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CoverService {
  static final _picker = ImagePicker();
  static final _supabase = Supabase.instance.client;

  static Future<Uint8List?> pickAndCompressCover() async {
    final XFile? file = await _picker.pickImage(source: ImageSource.gallery);
    if (file == null) return null;

    final rawBytes = await file.readAsBytes();
    final decoded = img.decodeImage(rawBytes);
    if (decoded == null) return null;

    final resized = decoded.width > 400
        ? img.copyResize(decoded, width: 400)
        : decoded;

    return Uint8List.fromList(img.encodeJpg(resized, quality: 80));
  }

  static Future<String> uploadCover({
    required String mangaId,
    required Uint8List bytes,
  }) async {
    final userId = _supabase.auth.currentUser!.id;
    final path = '$userId/$mangaId.jpg';

    await _supabase.storage.from('covers').uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(
            contentType: 'image/jpeg',
            upsert: true,
            cacheControl: '31536000',
          ),
        );

    final publicUrl = _supabase.storage.from('covers').getPublicUrl(path);
    return '$publicUrl?v=${DateTime.now().millisecondsSinceEpoch}';
  }
}