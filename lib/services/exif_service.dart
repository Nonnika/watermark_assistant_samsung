import 'dart:typed_data';
import '../models/exif_info.dart';
import 'exif/exif_injector.dart';
import 'exif/exif_reader.dart';
import 'exif/tiff_container_extractor.dart';

/// EXIF 能力门面：读取解析（[ExifReader]）、容器剥离与 Orientation 处理
/// （[TiffContainerExtractor]）、注入回写（[ExifInjector]）的统一对外出口，
/// 保持既有 `ExifService.xxx` 调用点不变。
class ExifService {
  ExifService._();

  /// 异步提取 EXIF 信息（结合纯 Dart 提取器与 Android 原生 ExifInterface 双重保障）
  static Future<ExifInfo> extractExifAsync(
    Uint8List bytes, {
    String? path,
    String? uri,
  }) {
    return ExifReader.extractExifAsync(bytes, path: path, uri: uri);
  }

  /// 从图片字节流中解析 EXIF 拍摄参数（支持 JPEG、WebP、PNG、HEIC/HEIF、TIFF/DNG）
  static ExifInfo extractExif(Uint8List bytes) => ExifReader.extractExif(bytes);

  /// 标准化摄影快门速度 (支持各种分数/比率、十进制秒、APEX Tv 转换与智能约分)
  static String formatExposureTime(dynamic expVal, [dynamic shutterSpeedVal]) {
    return ExifReader.formatExposureTime(expVal, shutterSpeedVal);
  }

  /// 从各类图像容器中精准剥离 TIFF EXIF 数据块
  static Uint8List? extractTiffBytes(Uint8List bytes) {
    return TiffContainerExtractor.extractTiffBytes(bytes);
  }

  /// 将 APP1 EXIF 段或 TIFF 结构中的 Orientation 旋转标签重置为 1 (正常朝向)
  static Uint8List normalizeExifOrientation(Uint8List app1OrTiffBytes) {
    return TiffContainerExtractor.normalizeExifOrientation(app1OrTiffBytes);
  }

  /// 从 JPEG 字节流中直接提取完整的 APP1 EXIF 数据段
  static Uint8List? extractApp1ExifSegment(Uint8List bytes) {
    return ExifInjector.extractApp1ExifSegment(bytes);
  }

  /// 从原图字节中提取 EXIF 并完整写回合成导出的图片中 (支持 JPG 与 PNG)
  static Uint8List preserveExif({
    required Uint8List outputBytes,
    required Uint8List originalBytes,
    required String format,
  }) {
    return ExifInjector.preserveExif(
      outputBytes: outputBytes,
      originalBytes: originalBytes,
      format: format,
    );
  }
}
