import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netplayer_mobile/operations/account.dart';
import 'package:netplayer_mobile/operations/data_get.dart';
import 'package:netplayer_mobile/operations/operations.dart';
import 'package:netplayer_mobile/operations/player_control.dart';
import 'package:netplayer_mobile/pages/about.dart';
import 'package:netplayer_mobile/pages/components/empty.dart';
import 'package:netplayer_mobile/pages/components/index_item.dart';
import 'package:netplayer_mobile/pages/components/playlist_sheet.dart';
import 'package:netplayer_mobile/pages/remote.dart';
import 'package:netplayer_mobile/pages/settings.dart';
import 'package:netplayer_mobile/pages/skeletons/playlist_skeleton.dart';
import 'package:netplayer_mobile/variables/dialog_var.dart';
import 'package:netplayer_mobile/variables/ls_var.dart';
import 'package:netplayer_mobile/variables/page_var.dart';
import 'package:netplayer_mobile/variables/player_var.dart';
import 'package:netplayer_mobile/variables/settings_var.dart';

class IndexContent extends StatefulWidget {
  const IndexContent({super.key});

  @override
  State<IndexContent> createState() => _IndexContentState();
}

class _IndexContentState extends State<IndexContent> {

  Account account=Account();
  int pageIndex=0;
  DataGet dataGet=DataGet();
  PageVar p=Get.find();
  LsVar l=Get.find();
  PlayerVar pl=Get.find();
  SettingsVar s=Get.find();
  final DialogVar d=Get.find();

  bool loading=true;

  Future<void> initGet(BuildContext context) async {
    if(context.mounted){
      await dataGet.getPlayLists(context);
      setState(() {
        loading=false;
      });
    }
    if(context.mounted){
      await dataGet.getLoved(context);
    }
  }
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      initGet(context);
    });
    controller.addListener((){
      if(controller.offset>200){
        p.index.value=1;
      }else{
        p.index.value=0;
      }
    });
  }

  Future<void> logout(BuildContext context) async {
    final rlt=await d.showOkCancelDialog (
      context: context,
      title: "logout".tr,
      content: "logoutContent".tr,
      okText: "logout".tr,
    );
    if(rlt){
      await account.logout();
    }
  }

  ScrollController controller=ScrollController();
  LsVar ls=Get.find();

  Future<void> searchPlaylists() async {
    final id = await showPlaylistSheet(context, ls.playList, searchOnly: true);
    if (!mounted || id == null) return;
    final playlist = ls.playList.firstWhereOrNull((item) => item['id'] == id);
    if (playlist != null) {
      openPlaylist(id, playlist['name'], playlist['songCount']);
    }
  }

  void jumpIndex(int index){
    controller.animateTo(index*230, duration: const Duration(milliseconds: 200), curve: Curves.easeInOut);
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      ()=> Scaffold(
        backgroundColor: s.darkMode.value ? s.bgColor2 : Colors.white,
        resizeToAvoidBottomInset: false,
        appBar: AppBar(
          backgroundColor: s.darkMode.value ? s.bgColor1 : Colors.grey[100],
          scrolledUnderElevation:0.0,
          toolbarHeight: 70,
          leading: Row(
            children: [
              Expanded(child: Container()),
              IconButton(
                onPressed: (){
                  Get.toNamed('/search', id: 1);
                }, 
                icon: const Icon(
                  Icons.search_rounded
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              onPressed: () async {
                final rlt=await d.showActionSheet(
                  context: context,
                  list: [
                    ActionItem(name: 'shuffleAllSongs'.tr, icon: Icons.shuffle_rounded, key: 'shuffle'),
                    ActionItem(name: 'settings'.tr, icon: Icons.settings_rounded, key: 'settings'),
                    if(!store) ActionItem(name: 'remote'.tr, icon: Icons.settings_remote, key: 'remote'),
                    ActionItem(name: 'about'.tr, icon: Icons.info_rounded, key: 'about'),
                    ActionItem(name: 'logout'.tr, icon: Icons.logout_rounded, key: 'logout'),
                  ]
                );
                if(rlt!=null){
                  if(rlt=='shuffle'){
                    PlayerControl().shufflePlay();
                  }else if(rlt=='settings'){
                    Get.to(()=>const Settings());
                  }else if(rlt=='about'){
                    Get.to(()=>const About());
                  }else if(rlt=='logout'){
                    if(context.mounted){
                      logout(context);
                    }
                  }else if(rlt=='remote'){
                    Get.to(()=>const Remote());
                  }
                }
              }, 
              icon: const Icon(
                Icons.more_vert_rounded,
              )
            ),
            const SizedBox(width: 10,)
          ],
        ),
        body: AbsorbPointer(
          absorbing: loading,
          child: Column(
            children: [
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: s.darkMode.value ? s.bgColor1 : Colors.grey[100]
                ),
                child: Padding(
                  padding: const EdgeInsets.only(left: 30, bottom: 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'home'.tr,
                        style: TextStyle(
                          fontSize: 35,
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                      const SizedBox(height: 20,),
                      Obx(()=>
                        Row(
                          children: [
                            MenuItem(isSet: p.index.value==0, name: 'fixed'.tr, func: ()=>jumpIndex(0),),
                            const SizedBox(width: 30,),
                            MenuItem(isSet: p.index.value==1, name: 'playlists'.tr, func: ()=>jumpIndex(1),)
                          ],
                        )
                      )
                    ],
                  ),
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: ()=>initGet(context),
                  child: Obx(()=>
                    CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      controller: controller,
                      slivers: [
                        const SliverToBoxAdapter(
                          child: SizedBox(height: 15,),
                        ),
                        SliverToBoxAdapter(
                          child: SizedBox(
                            height: 200,
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              children: [
                                const SizedBox(width: 20,),
                                IndexPinItem(
                                  icon: Icons.queue_music_rounded,
                                  label: 'allSongs'.tr,
                                  bgColor: s.themeAccentBgColor,
                                  contentColor: s.themeCardContentColor,
                                  func: ()=>Get.toNamed("/all", id: 1),
                                ),
                                const SizedBox(width: 10,),
                                IndexPinItem(
                                  icon: Icons.favorite_rounded,
                                  label: 'loved'.tr,
                                  bgColor: s.darkMode.value
                                      ? (s.themeColor.value == 'red'
                                          ? Color.alphaBlend(const Color(0xFFBE123C).withValues(alpha: 0.25), s.bgColor1)
                                          : Color.alphaBlend(Colors.red.withValues(alpha: 0.20), s.bgColor1))
                                      : (s.themeColor.value == 'red' ? const Color(0xFFFFE4E6) : Colors.red[50]!),
                                  contentColor: s.themeColor.value == 'red'
                                      ? (s.darkMode.value ? const Color(0xFFFDA4AF) : const Color(0xFFBE123C))
                                      : (s.darkMode.value ? const Color(0xFFFCA5A5) : Colors.red),
                                  func: ()=>Get.toNamed("/loved", id: 1),
                                ),
                                const SizedBox(width: 10,),
                                IndexPinItem(
                                  icon: Icons.download_rounded,
                                  label: 'download'.tr,
                                  bgColor: s.themeAccentBgColor,
                                  contentColor: s.themeCardContentColor,
                                  func: ()=>Get.toNamed('/download', id: 1),
                                ),
                                const SizedBox(width: 10,),
                                IndexPinItem(
                                  icon: Icons.mic_rounded,
                                  label: 'artists'.tr,
                                  bgColor: s.themeAccentBgColor,
                                  contentColor: s.themeCardContentColor,
                                  func: ()=>Get.toNamed('/artists', id: 1),
                                ),
                                const SizedBox(width: 10,),
                                IndexPinItem(
                                  icon: Icons.album_rounded,
                                  label: 'albums'.tr,
                                  bgColor: s.themeAccentBgColor,
                                  contentColor: s.themeCardContentColor,
                                  func: ()=>Get.toNamed('/albums', id: 1),
                                ),
                                const SizedBox(width: 20,),
                              ],
                            ),
                          )
                        ),
                        const SliverToBoxAdapter(
                          child: SizedBox(height: 20,),
                        ),
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.only(left: 20, right: 20),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          'playlists'.tr,
                                          style: const TextStyle(
                                            fontSize: 25,
                                            fontWeight: FontWeight.w300,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 5,),
                                      IconButton(
                                        onPressed: () async {
                                          final controller=TextEditingController();
                                          await d.showOkCancelDialogRaw(
                                            context: context,
                                            title: "createPlaylist".tr,
                                            okText: "create".tr,
                                            cancelText: "cancel".tr,
                                            child: StatefulBuilder(
                                              builder: (BuildContext context, StateSetter setState) {
                                                return TextField(
                                                  controller: controller,
                                                  autofocus: true,
                                                  decoration: InputDecoration(hintText: 'playlistName'.tr),
                                                );
                                              }
                                            ),
                                            okHandler: () async {
                                              if(context.mounted){
                                                await Operations().newPlayList(controller.text, context);
                                              }
                                            }
                                          );
                                        },
                                        icon: const Icon(
                                          Icons.add_rounded,
                                          size: 22,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'searchPlaylists'.tr,
                                  onPressed: searchPlaylists,
                                  icon: const Icon(Icons.search_rounded),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SliverToBoxAdapter(
                          child: SizedBox(height: 10,),
                        ),
                        loading ? SliverList.builder(
                          itemCount: 20,
                          itemBuilder: (context, index){
                            return PlaylistSkeleton();
                          }
                        ) : ls.playList.isNotEmpty ? SliverList.builder(
                          itemCount: ls.playList.length,
                          itemBuilder: (context, index){
                            return PlayListItem(
                              name: ls.playList[index]['name'], 
                              id: ls.playList[index]['id'], 
                              songCount: ls.playList[index]['songCount'], 
                              coverArt: ls.playList[index]['coverArt'], 
                              len: ls.playList[index]['duration'], 
                              created: ls.playList[index]['created'], 
                              changed: ls.playList[index]['changed'],
                            );
                          }
                        ) : SliverFillRemaining(
                          hasScrollBody: false,
                          child: NoPlaylist()
                        ),
                        const SliverToBoxAdapter(
                          child: SizedBox(height: 10,),
                        ),
                      ],
                    )
                  )
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}