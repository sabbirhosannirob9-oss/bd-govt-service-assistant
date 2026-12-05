import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';

class CloudinaryUploadService {
  Future<String> uploadDocumentBytes({
    required Uint8List bytes,
    required String fileName,
  }) async {
    final uri = Uri.parse(AppConfig.cloudinaryUploadEndpoint);

    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = AppConfig.cloudinaryUploadPreset
      ..fields['folder'] = AppConfig.cloudinaryFolder
      ..files.add(
        http.MultipartFile.fromBytes(
          'file',
          bytes,
          filename: fileName,
        ),
      );

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = jsonDecode(response.body);
      return data['secure_url'] as String;
    } else {
      throw Exception(
        'Cloudinary আপলোড ব্যর্থ হয়েছে (${response.statusCode}): ${response.body}',
      );
    }
  }
}
