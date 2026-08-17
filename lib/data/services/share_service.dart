import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// 截图与分享服务
class ShareService {
  ShareService._();
  static final ShareService instance = ShareService._();

  /// 捕获 RepaintBoundary 为 PNG 字节
  Future<Uint8List?> captureBoundary(RenderRepaintBoundary boundary) async {
    try {
      final image = await boundary.toImage(pixelRatio: 2.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      return byteData?.buffer.asUint8List();
    } catch (_) {
      return null;
    }
  }

  /// 保存图片到相册（仅 Android/iOS；其他平台跳过）
  Future<bool> saveToGallery(Uint8List bytes) async {
    if (!Platform.isAndroid && !Platform.isIOS) return false;
    try {
      if (!await Gal.hasAccess()) {
        await Gal.requestAccess();
      }
      await Gal.putImageBytes(bytes);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// 分享图片
  Future<bool> shareImage(Uint8List bytes, {String? text}) async {
    try {
      final dir = await getTemporaryDirectory();
      final file = File(
        '${dir.path}/skillforge_share_${DateTime.now().millisecondsSinceEpoch}.png',
      );
      await file.writeAsBytes(bytes);
      await Share.shareXFiles([XFile(file.path)], text: text);
      return true;
    } catch (_) {
      return false;
    }
  }
}
