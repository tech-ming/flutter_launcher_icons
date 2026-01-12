import 'package:json_annotation/json_annotation.dart';

part 'ohos_config.g.dart';

/// flutter_launcher_icons 的 OpenHarmony 平台配置
@JsonSerializable(
  anyMap: true,
  checked: true,
)
class OhosConfig {
  /// 是否生成 OpenHarmony 平台图标
  @JsonKey()
  final bool generate;

  /// OpenHarmony 平台图标路径
  @JsonKey(name: 'image_path')
  final String? imagePath;

  /// 自适应图标前景图路径
  @JsonKey(name: 'adaptive_icon_foreground')
  final String? adaptiveIconForeground;

  /// 自适应图标背景（可以是颜色或图片路径）
  @JsonKey(name: 'adaptive_icon_background')
  final String? adaptiveIconBackground;

  /// 创建 [OhosConfig] 实例
  const OhosConfig({
    this.generate = false,
    this.imagePath,
    this.adaptiveIconForeground,
    this.adaptiveIconBackground,
  });

  /// 从 [json] 创建 [OhosConfig]
  factory OhosConfig.fromJson(Map json) => _$OhosConfigFromJson(json);

  /// 将 [OhosConfig] 转换为 [Map]
  Map<String, dynamic> toJson() => _$OhosConfigToJson(this);

  @override
  String toString() => '$runtimeType: ${toJson()}';
}
