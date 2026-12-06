import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:get/get.dart';
import 'package:netplayer_mobile/variables/dialog_var.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeColorOption {
  final String key;
  final String nameKey;
  final Color preview;

  const ThemeColorOption({
    required this.key,
    required this.nameKey,
    required this.preview,
  });
}

final List<ThemeColorOption> themeColorOptions = [
  const ThemeColorOption(key: 'zinc', nameKey: 'themeZinc', preview: Color(0xFF18181B)),
  const ThemeColorOption(key: 'red', nameKey: 'themeRed', preview: Color(0xFFDC2626)),
  const ThemeColorOption(key: 'orange', nameKey: 'themeOrange', preview: Color(0xFFEA580C)),
  const ThemeColorOption(key: 'green', nameKey: 'themeGreen', preview: Color(0xFF16A34A)),
  const ThemeColorOption(key: 'blue', nameKey: 'themeBlue', preview: Color(0xFF2563EB)),
  const ThemeColorOption(key: 'yellow', nameKey: 'themeYellow', preview: Color(0xFFFACC15)),
  const ThemeColorOption(key: 'violet', nameKey: 'themeViolet', preview: Color(0xFF7C3AED)),
];

class CustomQuality{
  bool cellularOnly=false;
  int quality=0;
  Map<String, dynamic> toJson() {
    return {
      'cellularOnly': cellularOnly,
      'quality': quality,
    };
  }
}

class LanguageType{
  String name;
  Locale locale;

  LanguageType(this.name, this.locale);
}

enum ProgressStyle{
  off,
  ring,
  background,
}

List<LanguageType> get supportedLocales => [
  LanguageType("English", const Locale("en", "US")),
  LanguageType("简体中文", const Locale("zh", "CN")),
  LanguageType("繁體中文", const Locale("zh", "TW")),
  LanguageType("日本語", const Locale("ja", "JP")),
  LanguageType("한국어", const Locale("ko", "KR")),
  LanguageType("Deutsch", const Locale("de", "DE")),
  LanguageType("Русский", const Locale("ru", "RU")),
  LanguageType("Español", const Locale("es", "ES")),
  LanguageType("Português", const Locale("pt", "PT")),
  LanguageType("Français", const Locale("fr", "FR")),
];

// 发布到App Store的版本
bool store=false;

class SettingsVar extends GetxController{

  RxBool savePlay=true.obs;
  RxBool autoLogin=true.obs;
  RxBool wifi=true.obs;
  var quality=CustomQuality().obs;
  var progressStyle=ProgressStyle.ring.obs;
  RxBool showTranslation=true.obs;
  RxBool enableLyric=false.obs;

  RxBool showPlaylistCover=true.obs;
  RxBool resizeCoverImg=false.obs;
  RxBool wakeLockLyric=true.obs;

  Rx<LanguageType> lang=Rx(supportedLocales[0]);

  final bgColor1=const Color.fromARGB(255, 50, 50, 50);
  final bgColor2=const Color.fromARGB(255, 60, 60, 60);
  final bgColor3=const Color.fromARGB(255, 80, 80, 80);

  RxBool darkMode=false.obs;
  RxBool autoDark=true.obs;
  RxString themeColor='zinc'.obs;

  RxBool selectMode=false.obs;
  RxList<String> selectList=RxList<String>([]);

  void initDark(bool? auto, bool? mode, {String? theme}){
    autoDark.value=auto??true;
    darkMode.value=mode??false;
    final normalizedTheme = switch (theme) {
      'slate' => 'zinc',
      'rose' => 'red',
      _ => theme,
    };
    if (normalizedTheme != null && themeColorOptions.any((item) => item.key == normalizedTheme)) {
      themeColor.value = normalizedTheme;
    }
  }

  ThemeColorOption get currentThemeColor {
    final key = switch (themeColor.value) {
      'slate' => 'zinc',
      'rose' => 'red',
      _ => themeColor.value,
    };
    return themeColorOptions.firstWhere(
      (item) => item.key == key,
      orElse: () => themeColorOptions.first,
    );
  }

  Color get themeAccentColor {
    final base = currentThemeColor.preview;
    if (darkMode.value) {
      return switch (themeColor.value) {
        'zinc' => const Color(0xFFD4D4D8),
        'yellow' => const Color(0xFFFDE68A),
        _ => Color.lerp(base, Colors.white, 0.25)!,
      };
    }
    return switch (themeColor.value) {
      'yellow' => const Color(0xFFB45309),
      _ => base,
    };
  }

  Color get themeAccentBgColor {
    final base = currentThemeColor.preview;
    if (darkMode.value) {
      return Color.alphaBlend(base.withValues(alpha: 0.22), bgColor1);
    }
    return switch (themeColor.value) {
      'yellow' => const Color(0xFFFEF9C3),
      _ => base.withValues(alpha: 0.10),
    };
  }

  FColors get foruiColors {
    final dark = darkMode.value;
    switch (themeColor.value) {
      case 'red':
        return dark ? FThemes.red.dark.colors : FThemes.red.light.colors;
      case 'orange':
        return dark ? FThemes.orange.dark.colors : FThemes.orange.light.colors;
      case 'green':
        return dark ? FThemes.green.dark.colors : FThemes.green.light.colors;
      case 'blue':
        return dark ? FThemes.blue.dark.colors : FThemes.blue.light.colors;
      case 'yellow':
        return dark ? FThemes.yellow.dark.colors : FThemes.yellow.light.colors;
      case 'violet':
        return dark ? FThemes.violet.dark.colors : FThemes.violet.light.colors;
      case 'zinc':
      default:
        return dark ? FThemes.zinc.dark.colors : FThemes.zinc.light.colors;
    }
  }

  void autoDarkMode(bool dark){
    if(autoDark.value){
      darkMode.value=dark;
    }
  }

  late SharedPreferences prefs;

  Future<void> initLang() async {
    prefs=await SharedPreferences.getInstance();

    int? langIndex=prefs.getInt("langIndex");

    if(langIndex==null){
      final sysLang=PlatformDispatcher.instance.locale;
      // final languageCode = sysLang.split('_')[0];
      // final countryCode = sysLang.split('_').last;
      final local=Locale(sysLang.languageCode, sysLang.countryCode);
      int index=supportedLocales.indexWhere((element) => element.locale==local);
      if(index!=-1){
        lang.value=supportedLocales[index];
        lang.refresh();
      }
    }else{
      lang.value=supportedLocales[langIndex];
    }
  }

  Future<void> initLyric(BuildContext context) async {
    final value=prefs.getBool("enableLyric");
    if(store && value==null){
      final enable=await Get.find<DialogVar>().showLyricDialog(context);
      enableLyric.value=enable;
      await prefs.setBool("enableLyric", enable);
      return;
    }
    enableLyric.value=value??false;
  }

  void showLanguageDialog(BuildContext context){
    Get.find<DialogVar>().showOkDialogRaw(
      context: context, 
      title: 'language'.tr, 
      child: FSelect<int>.rich(
        control: .managed(initial: supportedLocales.indexWhere((item)=>item.locale==lang.value.locale), onChange: (value){
          if(value!=null){
            changeLanguage(value);
          }
        }), format: (s)=>supportedLocales[s].name,
        autoHide: true,
        children: List.generate(supportedLocales.length, (int index)=> FSelectItem(
          title:  Text(supportedLocales[index].name),
          value: index,
        )),
      )
    );
  }

  void changeLanguage(int index){
    lang.value=supportedLocales[index];
    prefs.setInt("langIndex", index);
    lang.refresh();
    Get.updateLocale(lang.value.locale);
  }
}
