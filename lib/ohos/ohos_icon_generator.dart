import 'dart:io';

import 'package:flutter_launcher_icons/abs/icon_generator.dart';
import 'package:flutter_launcher_icons/constants.dart' as constants;
import 'package:flutter_launcher_icons/custom_exceptions.dart';
import 'package:flutter_launcher_icons/ohos/ohos_icon_template.dart';
import 'package:flutter_launcher_icons/utils.dart' as utils;
import 'package:image/image.dart';
import 'package:path/path.dart' as path;

/// OpenHarmony 平台的 [IconGenerator] 实现
class OhosIconGenerator extends IconGenerator {
  /// 创建 [OhosIconGenerator] 实例
  OhosIconGenerator(IconGeneratorContext context)
      : super(context, 'OpenHarmony');

  @override
  Future<void> createIcons() async {
    final ohosConfig = context.ohosConfig!;

    // 获取前景图路径
    final foregroundPath = path.join(
      context.prefixPath,
      ohosConfig.adaptiveIconForeground ??
          ohosConfig.imagePath ??
          context.config.imagePath,
    );

    context.logger.verbose('正在解码和加载前景图文件：$foregroundPath...');
    final foregroundImage = await utils.decodeImageFile(foregroundPath);
    if (foregroundImage == null) {
      context.logger.error('在路径 $foregroundPath 未找到前景图文件...');
      throw FileNotFoundException(foregroundPath);
    }

    // 创建资源目录
    context.logger.verbose('正在创建 OpenHarmony 资源目录...');
    final resourcesDir = await utils.createDirIfNotExist(
      path.join(context.prefixPath, constants.ohosResourcesDirPath),
    );

    // 生成前景图
    context.logger.verbose('正在生成前景图标...');
    await _generateForegroundIcon(foregroundImage, resourcesDir.path);

    // 生成背景图
    context.logger.verbose('正在生成背景图标...');
    await _generateBackgroundIcon(resourcesDir.path, ohosConfig);

    // 生成 layered_image.json 配置文件
    context.logger.verbose('正在生成 layered_image.json 配置文件...');
    _generateLayeredImageConfig(resourcesDir.path);

    // 更新 app.json5 配置文件
    context.logger.verbose('正在更新 app.json5 配置文件...');
    await _updateAppConfigIcon();

    // 更新 module.json5 配置文件，删除可能覆盖 app.json5 的 icon 和 label 配置
    context.logger.verbose('正在检查并更新 module.json5 配置文件...');
    await _updateModuleConfigIcon();

    context.logger.verbose('OpenHarmony 图标生成完成！');
  }

  @override
  bool validateRequirements() {
    context.logger.verbose('正在检查 $platformName 配置...');
    final ohosConfig = context.ohosConfig;

    if (ohosConfig == null || !ohosConfig.generate) {
      context.logger
        ..verbose(
          '$platformName 配置缺失或 "flutter_launcher_icons.ohos.generate" 为 false。已跳过...',
        )
        ..verbose(ohosConfig);
      return false;
    }

    // 检查是否提供了图标路径
    final hasImagePath = ohosConfig.adaptiveIconForeground != null ||
        ohosConfig.imagePath != null ||
        context.config.imagePath != null;

    if (!hasImagePath) {
      context.logger
        ..verbose({
          'flutter_launcher_icons.ohos.adaptive_icon_foreground':
              ohosConfig.adaptiveIconForeground,
          'flutter_launcher_icons.ohos.image_path': ohosConfig.imagePath,
          'flutter_launcher_icons.image_path': context.config.imagePath,
        })
        ..error(
          '缺少 image_path。请提供 "flutter_launcher_icons.ohos.image_path"、'
          '"flutter_launcher_icons.ohos.adaptive_icon_foreground" 或 '
          '"flutter_launcher_icons.image_path"',
        );
      return false;
    }

    // 检查 ohos 目录是否存在
    final ohosDirPath = path.join(context.prefixPath, constants.ohosDirPath);
    if (!Directory(ohosDirPath).existsSync()) {
      context.logger.error(
        '未找到 OpenHarmony 目录：$ohosDirPath。'
        '请确保这是一个有效的 Flutter OpenHarmony 项目。',
      );
      return false;
    }

    return true;
  }

  /// 生成前景图标
  Future<void> _generateForegroundIcon(Image image, String targetDir) async {
    final resizedImg = utils.createResizedImage(constants.ohosIconSize, image);
    final foregroundFile = await utils.createFileIfNotExist(
      path.join(context.prefixPath, constants.ohosForegroundFilePath),
    );
    await foregroundFile.writeAsBytes(encodePng(resizedImg));
    context.logger.verbose('前景图已保存到：${foregroundFile.path}');
  }

  /// 生成背景图标
  Future<void> _generateBackgroundIcon(
    String targetDir,
    dynamic ohosConfig,
  ) async {
    final background = ohosConfig.adaptiveIconBackground;

    if (background == null) {
      // 如果没有指定背景，使用白色背景
      context.logger
          .verbose('未指定背景，使用默认白色背景 (#FFFFFF)...');
      await _createSolidColorBackground('#FFFFFF', targetDir);
    } else if (OhosIconTemplate.isValidColor(background)) {
      // 背景是颜色
      context.logger.verbose('使用纯色背景：$background');
      await _createSolidColorBackground(background, targetDir);
    } else {
      // 背景是图片路径
      context.logger.verbose('使用图片背景：$background');
      final backgroundImagePath = path.join(context.prefixPath, background);
      final backgroundImage = await utils.decodeImageFile(backgroundImagePath);
      if (backgroundImage == null) {
        context.logger
            .error('在路径 $backgroundImagePath 未找到背景图文件，使用白色背景');
        await _createSolidColorBackground('#FFFFFF', targetDir);
      } else {
        final resizedImg =
            utils.createResizedImage(constants.ohosIconSize, backgroundImage);
        final backgroundFile = await utils.createFileIfNotExist(
          path.join(context.prefixPath, constants.ohosBackgroundFilePath),
        );
        await backgroundFile.writeAsBytes(encodePng(resizedImg));
        context.logger.verbose('背景图已保存到：${backgroundFile.path}');
      }
    }
  }

  /// 创建纯色背景图片
  Future<void> _createSolidColorBackground(
    String color,
    String targetDir,
  ) async {
    // 解析颜色
    final colorValue = _parseColor(color);

    // 创建纯色图片
    final image = Image(
      width: constants.ohosIconSize,
      height: constants.ohosIconSize,
    );

    // 填充颜色
    fill(image, color: colorValue);

    final backgroundFile = await utils.createFileIfNotExist(
      path.join(context.prefixPath, constants.ohosBackgroundFilePath),
    );
    await backgroundFile.writeAsBytes(encodePng(image));
    context.logger.verbose('背景图已保存到：${backgroundFile.path}');
  }

  /// 解析十六进制颜色字符串为 Color 对象
  ColorRgba8 _parseColor(String hexColor) {
    // 移除 # 号
    var color = hexColor.replaceAll('#', '');

    // 如果是 6 位，添加 FF 作为 alpha 通道
    if (color.length == 6) {
      color = 'FF$color';
    }

    final a = int.parse(color.substring(0, 2), radix: 16);
    final r = int.parse(color.substring(2, 4), radix: 16);
    final g = int.parse(color.substring(4, 6), radix: 16);
    final b = int.parse(color.substring(6, 8), radix: 16);

    return ColorRgba8(r, g, b, a);
  }

  /// 生成 layered_image.json 配置文件
  void _generateLayeredImageConfig(String targetDir) {
    final configContent = OhosIconTemplate.generateLayeredImageConfig();
    final configFile = File(
      path.join(context.prefixPath, constants.ohosLayeredImageConfigPath),
    );

    // 创建目录（如果不存在）
    configFile.parent.createSync(recursive: true);

    // 写入 JSON 配置
    configFile.writeAsStringSync(
      utils.prettifyJsonEncode(configContent),
    );

    context.logger.verbose('配置文件已保存到：${configFile.path}');
  }

  /// 更新 app.json5 配置文件，将 icon 指向分层图标
  Future<void> _updateAppConfigIcon() async {
    final appConfigFile = File(
      path.join(context.prefixPath, constants.ohosAppConfigFilePath),
    );

    if (!appConfigFile.existsSync()) {
      context.logger.error('未找到 app.json5 配置文件：${appConfigFile.path}');
      return;
    }

    // 读取文件内容
    final content = appConfigFile.readAsStringSync();

    // 替换 icon 字段，将 $media:app_icon 替换为 $media:layered_image
    // 使用正则表达式匹配 "icon": "$media:app_icon" 或 'icon': '$media:app_icon'
    final updatedContent = content.replaceAllMapped(
      RegExp(r'("icon"\s*:\s*)"?\$media:app_icon"?'),
      (match) => '${match.group(1)}"\$media:layered_image"',
    );

    // 写回文件
    appConfigFile.writeAsStringSync(updatedContent);

    context.logger.verbose('app.json5 已更新，icon 现在指向分层图标');
  }

  /// 更新 module.json5 配置文件，删除 abilities 中的 icon 和 label 配置
  /// 以确保 app.json5 的配置优先级生效
  Future<void> _updateModuleConfigIcon() async {
    final moduleConfigFile = File(
      path.join(context.prefixPath, constants.ohosModuleConfigFilePath),
    );

    if (!moduleConfigFile.existsSync()) {
      context.logger.verbose(
        '未找到 module.json5 配置文件：${moduleConfigFile.path}，跳过处理',
      );
      return;
    }

    // 读取文件内容
    final content = moduleConfigFile.readAsStringSync();

    // 检查是否存在包含 entity.system.home 的 ability
    if (!content.contains('entity.system.home')) {
      context.logger.verbose('module.json5 中未找到 entity.system.home，无需处理');
      return;
    }

    var updatedContent = content;
    var hasChanges = false;

    // 删除 icon 配置行（包含可能的注释和尾部逗号）
    // 匹配模式：可能的空格 + "icon": + 任意值 + 可能的逗号 + 可能的注释 + 换行
    updatedContent = updatedContent.replaceAllMapped(
      RegExp(r'''^\s*["']icon["']\s*:\s*[^,\n]+,?\s*(?://.*)?$''', multiLine: true),
      (match) {
        hasChanges = true;
        context.logger.verbose('移除 module.json5 中的 icon 配置：${match.group(0)?.trim()}');
        return '';
      },
    );

    // 删除 label 配置行（包含可能的注释和尾部逗号）
    updatedContent = updatedContent.replaceAllMapped(
      RegExp(r'''^\s*["']label["']\s*:\s*[^,\n]+,?\s*(?://.*)?$''', multiLine: true),
      (match) {
        hasChanges = true;
        context.logger.verbose('移除 module.json5 中的 label 配置：${match.group(0)?.trim()}');
        return '';
      },
    );

    // 清理可能产生的多余空行（连续超过2个换行符）
    updatedContent = updatedContent.replaceAll(RegExp(r'\n{3,}'), '\n\n');

    if (hasChanges) {
      // 写回文件
      moduleConfigFile.writeAsStringSync(updatedContent);
      context.logger.verbose(
        'module.json5 已更新，已移除 abilities 中的 icon 和 label 配置，'
        '以确保 app.json5 的配置生效',
      );
    } else {
      context.logger.verbose('module.json5 中未找到需要移除的 icon 或 label 配置');
    }
  }
}
