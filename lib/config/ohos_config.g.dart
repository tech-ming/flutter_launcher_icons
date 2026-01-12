// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ohos_config.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OhosConfig _$OhosConfigFromJson(Map json) => $checkedCreate(
      'OhosConfig',
      json,
      ($checkedConvert) {
        final val = OhosConfig(
          generate: $checkedConvert('generate', (v) => v as bool? ?? false),
          imagePath: $checkedConvert('image_path', (v) => v as String?),
          adaptiveIconForeground:
              $checkedConvert('adaptive_icon_foreground', (v) => v as String?),
          adaptiveIconBackground:
              $checkedConvert('adaptive_icon_background', (v) => v as String?),
        );
        return val;
      },
      fieldKeyMap: const {
        'imagePath': 'image_path',
        'adaptiveIconForeground': 'adaptive_icon_foreground',
        'adaptiveIconBackground': 'adaptive_icon_background'
      },
    );

Map<String, dynamic> _$OhosConfigToJson(OhosConfig instance) =>
    <String, dynamic>{
      'generate': instance.generate,
      'image_path': instance.imagePath,
      'adaptive_icon_foreground': instance.adaptiveIconForeground,
      'adaptive_icon_background': instance.adaptiveIconBackground,
    };
