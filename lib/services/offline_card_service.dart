import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:share_plus/share_plus.dart';
import '../models/service_model.dart';

class OfflineServiceCardExporter {
  static Future<void> exportCardAsImage({
    required GlobalKey boundaryKey,
    required GovtService service,
    required BuildContext context,
  }) async {
    try {
      final boundary = boundaryKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) return;

      final ui.Image image = await boundary.toImage(pixelRatio: 2.5);
      final ByteData? byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;

      final Uint8List pngBytes = byteData.buffer.asUint8List();

      await Share.shareXFiles(
        [
          XFile.fromData(
            pngBytes,
            mimeType: 'image/png',
            name: 'govt_service_card.png',
          ),
        ],
        text: '${service.name} - সরকারি সেবা সহায়ক অফলাইন কার্ড',
      );
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'অফলাইন কার্ড প্রস্তুত হয়েছে। আপনি স্ক্রিনশট নিয়েও সংরক্ষণ করতে পারেন।',
              style: TextStyle(fontSize: 18),
            ),
          ),
        );
      }
    }
  }
}
