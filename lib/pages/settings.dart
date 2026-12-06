import 'dart:io';

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:forui/forui.dart';
import 'package:get/get.dart';
import 'package:netplayer_mobile/operations/account.dart';
import 'package:netplayer_mobile/operations/operations.dart';
import 'package:netplayer_mobile/operations/play_check.dart';
import 'package:netplayer_mobile/pages/components/progress_dialog.dart';
import 'package:netplayer_mobile/pages/components/quality_dialog.dart';
import 'package:netplayer_mobile/pages/components/title_area.dart';
import 'package:netplayer_mobile/pages/dev.dart';
import 'package:netplayer_mobile/variables/dialog_var.dart';
import 'package:netplayer_mobile/variables/download_var.dart';
import 'package:netplayer_mobile/variables/player_var.dart';
import 'package:netplayer_mobile/variables/settings_var.dart';
import 'package:netplayer_mobile/variables/user_var.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Settings extends StatefulWidget {
  const Settings({super.key});

  @override
  State<Settings> createState() => _SettingsState();
}

class _SettingsState extends State<Settings> {

  final DownloadVar downloadVar=Get.find();
  final Operations operations=Operations();
  late SharedPreferences prefs;

  SettingsVar s=Get.find();
  int cacheSize=0;
  int downloadSize=0;
  bool loading=false;
  UserVar u = Get.find();
  PlayerVar p=Get.find();
  DialogVar d=Get.find();
  Account account=Account();

  Future<void> init() async {
    prefs=await SharedPreferences.getInstance();
  }

  @override
  void initState(){
    super.initState();
    getCacheSize();
    getDownloadSize();
    init();
  }

  String sizeConvert(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1048576) {
      return '${(bytes / 1024).toStringAsFixed(2)} KB';
    } else if (bytes < 1073741824) {
      return '${(bytes / 1048576).toStringAsFixed(2)} MB';
    } else {
      return '${(bytes / 1073741824).toStringAsFixed(2)} GB';
    }
  }

  Future<int> getDirectorySize(Directory path) async {
    int size = 0;
    for (var entity in path.listSync(recursive: true)) {
      if (entity is File) {
        size += entity.lengthSync();
      }
    }
    return size;
  }

  Future<void> getCacheSize() async {
    try {
      final Directory tempDir = await getTemporaryDirectory();
      var size = await getDirectorySize(tempDir);
      setState(() {
        cacheSize=size;
      });
    } catch (_) {
      setState(() {
        cacheSize=0;
      });
    }
  }

  Future<void> getDownloadSize() async {
    try {
      final Directory downloadDir = await getApplicationDocumentsDirectory();
      var size = await getDirectorySize(Directory(path.join(downloadDir.path, 'downloads')));
      setState(() {
        downloadSize=size;
      });
    } catch (_) {
      setState(() {
        downloadSize=0;
      });
    }
  }

  Future<void> clearController() async {
    final cacheDir = await getTemporaryDirectory();
    if (cacheDir.existsSync()) {
      try {
        cacheDir.deleteSync(recursive: true);
      } catch (_) {}
    }
    getCacheSize();
  }

  void clearDownload() async {
    Directory downloadDir = await getApplicationDocumentsDirectory();
    downloadDir=Directory(path.join(downloadDir.path, 'downloads'));
    if (downloadDir.existsSync()) {
      try {
        downloadDir.deleteSync(recursive: true);
      } catch (_) {}
    }
    await getDownloadSize();
    await downloadVar.getDownloadList();
  }

  String qualityText(){
    String text='';
    if(s.quality.value.cellularOnly){
      text+='${"cellularOnly".tr}: ';
    }
    text+=s.quality.value.quality==0 ? 'original'.tr : '${s.quality.value.quality.toString()} Kbps';
    return text;
  }

  Future<void> showQualityWarning(BuildContext context) async {
    final rlt=await d.showOkCancelDialog(
      context: context,
      title: 'noRecommendSetting'.tr,
      content: 'noRecommendSettingContent'.tr,
      okText: 'continue'.tr,
    );
    if(rlt){
      if(context.mounted){
        showQualityDialog(context);
      }
    }
  }

  String progresStyle(){
    if(s.progressStyle.value==ProgressStyle.off){
      return 'close'.tr;
    }else if(s.progressStyle.value==ProgressStyle.ring){
      return 'ring'.tr;
    }
    return 'background'.tr;
  }

  Future<void> showThemeColorDialog(BuildContext context) async {
    final tmp = s.themeColor.value;
    await d.showOkCancelDialogRaw(
      context: context,
      title: 'themeColor'.tr,
      child: Obx(() => ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 360),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: themeColorOptions.map((option) {
              final selected = s.themeColor.value == option.key;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: GestureDetector(
                  onTap: () => s.themeColor.value = option.key,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: selected ? option.preview : Colors.transparent,
                        width: 1.5,
                      ),
                      color: selected ? option.preview.withValues(alpha: 0.08) : Colors.transparent,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: option.preview,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.black12),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            option.nameKey.tr,
                            style: const TextStyle(fontSize: 15),
                          ),
                        ),
                        if (selected)
                          Icon(Icons.check, size: 18, color: option.preview),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      )),
      okHandler: () async {
        prefs.setString('themeColor', s.themeColor.value);
      },
      cancelHandler: () {
        s.themeColor.value = tmp;
      },
      okText: 'ok'.tr,
    );
  }

  Future<void> showDarkModeDialog(BuildContext context) async {

    bool tmpDarkMode=s.darkMode.value;
    bool tmpAutoDark=s.autoDark.value;

    await d.showOkCancelDialogRaw(
      context: context, 
      title: 'darkMode'.tr, 
      child: Obx(()=>
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Text(
                  'followSystem'.tr,
                  style: TextStyle(
                    fontSize: 16,
                  ),
                ),
                Expanded(child: Container()),
                FSwitch(
                  value: s.autoDark.value, 
                  onChange: (val){
                    s.autoDark.value=val;
                    final Brightness brightness = MediaQuery.of(context).platformBrightness;
                    s.autoDarkMode(brightness==Brightness.dark);
                  }
                )
              ],
            ),
            const SizedBox(height: 5,),
            Row(
              children: [
                Text(
                  'darkMode'.tr,
                  style: TextStyle(
                    fontSize: 16,
                  ),
                ),
                Expanded(child: Container()),
                FSwitch(
                  value: s.darkMode.value, 
                  onChange: s.autoDark.value ? null : (val){
                    s.darkMode.value=val;
                  }
                )
              ],
            )
          ],
        )
      ), 
      okHandler: () async {
        prefs.setBool('autoDark', s.autoDark.value);
        prefs.setBool('darkMode', s.darkMode.value);
      },
      cancelHandler: (){
        s.darkMode.value=tmpDarkMode;
        s.autoDark.value=tmpAutoDark;
      },
      okText: 'ok'.tr,
    );
  }


  @override
  Widget build(BuildContext context) {
    return Obx(()=>
      Scaffold(
        backgroundColor: s.darkMode.value ? s.bgColor2 : Colors.white,
        appBar: AppBar(
          backgroundColor: s.darkMode.value ? s.bgColor1 : Colors.grey[100],
          scrolledUnderElevation:0.0,
          toolbarHeight: 70,
        ),
        body: Column(
          children: [
            TitleArea(title: 'settings'.tr, subtitle: ' '),
            Expanded(
              child: ListView(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 10, right: 10, bottom: 10),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FTileGroup(
                          label: Text(
                            'appSettings'.tr, 
                            style: TextStyle(
                              fontFamily: 'PuHui',
                            ),
                          ),
                          children: [
                            FTile(
                              title: Text(
                                'autoLogin'.tr, 
                              ),
                              details: Obx(()=>
                                FSwitch(
                                  value: s.autoLogin.value,
                                  onChange: (val) async {
                                    s.autoLogin.value=val;
                                    prefs.setBool('autoLogin', val);
                                  }
                                ),
                              ),
                            ),
                            FTile(
                              title: Text(
                                'savePlay'.tr, 
                              ),
                              details: Obx(()=>
                                FSwitch(
                                  value: s.savePlay.value, 
                                  onChange: (val) async {
                                    s.savePlay.value=val;
                                    prefs.setBool('savePlay', val);
                                  }
                                )
                              ),
                            ),
                            if(store) FTile(
                              title: Text('enableLyric'.tr),
                              details: Obx(()=>
                                FSwitch(
                                  value: s.enableLyric.value, 
                                  onChange: (val) async {
                                    if(val){
                                      if(await d.showLyricDialog(context)){
                                        s.enableLyric.value=val;
                                        prefs.setBool('enableLyric', val);
                                        operations.getLyric();
                                      }
                                    }else{
                                      s.enableLyric.value=val;
                                      prefs.setBool('enableLyric', val);
                                    }
                                  }
                                )
                              ),
                            ),
                            if(!store) FTile(
                              title: Text(
                                'showTranslations'.tr, 
                              ),
                              details: Obx(()=>
                                FSwitch(
                                  value: s.showTranslation.value, 
                                  onChange: (val) async {
                                    s.showTranslation.value=val;
                                    prefs.setBool('showTranslation', val);
                                  }
                                )
                              ),
                              subtitle: Text('showTranslationsIfExist'.tr, style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[400],
                              )),
                            ),
                            FTile(
                              title: Text(
                                'enableNavidromeAPI'.tr, 
                                style: TextStyle(
                                )
                              ),
                              details: Obx(()=>
                                FSwitch(
                                  value: p.useNavidrome.value, 
                                  onChange: (val) async {
                                    if(val){
                                      final ok=await d.showOkCancelDialog(
                                        context: context, 
                                        title: "enableNavidromeAPI".tr, 
                                        content: "useNavidromeApiFirst".tr,
                                        okText: u.password.value.isEmpty ? "enableAndRestart".tr : "continue".tr,
                                        cancelText: "cancel".tr
                                      );
                                      if(ok && u.password.value.isEmpty){
                                        account.logout();
                                        if(context.mounted) Navigator.pop(context);
                                      }else if(!ok){
                                        return;
                                      }
                                    }
                                    p.useNavidrome.value=val;
                                    prefs.setBool("useNavidrome", val);
                                  }
                                )
                              ),
                              subtitle: Text('showAllSongsAndAlbums'.tr, style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[400],
                              )),
                            ),
                            FTile(
                              title: Text('ignoreMissing'.tr),
                              details: Obx(()=>
                                FSwitch(
                                  value: p.removeMissing.value, 
                                  onChange: p.useNavidrome.value ? (val) async {
                                    p.removeMissing.value=val;
                                    prefs.setBool("removeMissing", val);
                                    if(p.nowPlay['playFrom']=="all" && context.mounted){
                                      PlayCheck().check(context);
                                    }
                                  } : null,
                                )
                              ),
                              subtitle: Text('avaliableForNavidromeApi'.tr, style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[400],
                              )),
                            ),
                            FTile(
                              title: Text('keepScreenOnInLyric'.tr),
                              subtitle: Text(
                                "keepScreenOnInLyricContent".tr, 
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[400],
                                ),
                              ),
                              details: Obx(()=>
                                FSwitch(
                                  value: s.wakeLockLyric.value,
                                  onChange: (val) async {
                                    s.wakeLockLyric.value=val;
                                    prefs.setBool("wakeLockLyric", val);
                                  },
                                )
                              )
                            ),
                            FTile( 
                              title: Text('showPlaylistCover'.tr),
                              subtitle: Text(
                                "showPlaylistCoverContent".tr, 
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[400],
                                ),
                              ),
                              details: Obx(()=>
                                FSwitch(
                                  value: s.showPlaylistCover.value, 
                                  onChange: (val) async {
                                    s.showPlaylistCover.value=val;
                                    prefs.setBool("showPlaylistCover", val);
                                  }
                                )
                              ),
                            ),
                            FTile(
                              title: Text("resizeCoverImg".tr),
                              subtitle: Text(
                                "resizeCoverImgContent".tr, 
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[400],
                                ),
                              ),
                              details: Obx(()=>
                                FSwitch(
                                  value: s.resizeCoverImg.value, 
                                  onChange: (val) async {
                                    s.resizeCoverImg.value=val;
                                    prefs.setBool("resizeCoverImg", val);
                                  }
                                )
                              ),
                            ),
                            FTile(
                              title: Row(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Text('language'.tr),
                                  const SizedBox(width: 5,),
                                  const FaIcon(
                                    FontAwesomeIcons.globe,
                                    size: 14,
                                  )
                                ],
                              ),
                              subtitle: Text(
                                s.lang.value.name, 
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[400],
                                ),
                              ),
                              onPress: () => s.showLanguageDialog(context),
                            ),
                            if(!store) FTile(
                              onPress: ()=>showQualityWarning(context),
                              title: Text(
                                'playQuality'.tr,
                              ),
                              subtitle: Obx(()=>
                                Text(
                                  qualityText(),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[400]
                                  ),
                                ),
                              ),
                            ),
                            FTile(
                              onPress: () async {
                                final rlt=await d.showOkCancelDialog(
                                  context: context, 
                                  title: 'clearCache'.tr, 
                                  content: 'noAffectForUse'.tr, 
                                  okText: 'continue'.tr,
                                );
                                if(rlt){
                                  clearController();
                                }
                              },
                              title: Text(
                                'clearCache'.tr,
                              ),
                              subtitle: Text(
                                sizeConvert(cacheSize),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[400]
                                ),
                              ),
                            ),
                          ]
                        ),
                        FTileGroup(
                          label: Text(
                            'apperanceSettings'.tr, 
                            style: TextStyle(
                              fontFamily: 'PuHui'
                            ),
                          ),
                          children: [
                            FTile(
                              onPress: ()=>showDarkModeDialog(context),
                              title: Text('darkMode'.tr),
                              subtitle: Obx(()=>
                                Text(
                                  s.autoDark.value ? 'auto'.tr : s.darkMode.value ? 'enable'.tr : 'disable'.tr,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[400]
                                  ),
                                )
                              ),
                            ),
                            FTile(
                              onPress: ()=>showThemeColorDialog(context),
                              title: Text('themeColor'.tr),
                              subtitle: Obx(()=>
                                Text(
                                  s.currentThemeColor.nameKey.tr,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[400]
                                  ),
                                )
                              ),
                            ),
                            FTile(
                              onPress: ()=>showProgressDialog(context),
                              title: Text(
                                'progressbarStyle'.tr,
                              ),
                              subtitle: Obx(()=>
                                Text(
                                  progresStyle(),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[400]
                                  ),
                                ),
                              ),
                            ),
                          ]
                        ),
                        FTileGroup(
                          label: Text(
                            'others'.tr,
                            style: TextStyle(
                              fontFamily: 'PuHui'
                            ),
                          ),
                          children: [
                            FTile(
                              onPress: () async {
                                final rlt=await d.showOkCancelDialog(
                                  context: context, 
                                  title: 'deleteAllDownloadedSongs'.tr, 
                                  content: 'deleteAllDownloadedSongsContent'.tr, 
                                  okText: 'delete'.tr,
                                );
                                if(rlt){
                                  clearDownload();
                                }
                              },
                              title: Text("deleteAllDownloadedSongs".tr),
                              subtitle: Text(
                                sizeConvert(downloadSize),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[400]
                                ),
                              ),
                            ),
                            FTile(
                              onPress: () async {
                                setState(() {
                                  loading=true;
                                });
                                await Operations().refreshLibrary(context);
                                setState(() {
                                  loading=false;
                                });
                              },
                              title: Text('rescanLibrary'.tr),
                              subtitle: Text(
                                "rescanLibraryContent".tr, 
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[400]
                                ),
                              ),
                              details: loading ? Transform.scale(
                                scale: 0.6,
                                child: const CircularProgressIndicator()
                              ) : null,
                            ),
                            if(!store) FTile(
                              title: Text('devTool'.tr),
                              onPress: ()=>Get.to(()=>const Dev()),
                            ),
                          ]
                        )
                      ],
                    ),
                  ),
                ],
              )
            ),
          ],
        ),
      ),
    );
  }
}