/// OpenHarmony 分层图标 JSON 模板
class OhosIconTemplate {
  /// 生成 OpenHarmony layered_image.json 配置内容
  static Map<String, dynamic> generateLayeredImageConfig() {
    return {
      'layered-image': {
        'background': r'$media:background',
        'foreground': r'$media:foreground',
      },
    };
  }

  /// 检查颜色字符串格式是否有效（支持 #RRGGBB 或 #AARRGGBB）
  static bool isValidColor(String color) {
    final colorRegex = RegExp(r'^#([0-9A-Fa-f]{6}|[0-9A-Fa-f]{8})$');
    return colorRegex.hasMatch(color);
  }
}
