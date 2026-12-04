import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netplayer_mobile/operations/operations.dart';
import 'package:netplayer_mobile/pages/components/album_item.dart';
import 'package:netplayer_mobile/pages/components/artist_item.dart';
import 'package:netplayer_mobile/pages/components/empty.dart';
import 'package:netplayer_mobile/pages/components/multi_option.dart';
import 'package:netplayer_mobile/pages/components/search_box.dart';
import 'package:netplayer_mobile/pages/components/song_item.dart';
import 'package:netplayer_mobile/pages/components/title_area.dart';
import 'package:netplayer_mobile/variables/settings_var.dart';

class Search extends StatefulWidget {
  const Search({super.key});

  @override
  State<Search> createState() => _SearchState();
}

class _SearchState extends State<Search> {

  TextEditingController textController=TextEditingController();
  FocusNode focus=FocusNode();
  ScrollController controller=ScrollController();
  bool showAppbarTitle=false;
  bool hasSearched=false;

  @override
  void dispose(){
    controller.dispose();
    textController.dispose();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      s.selectList.clear();
      s.selectMode.value=false;
    });
    focus.dispose();
    super.dispose();
  }

  Map ls={
    "songs": [],
    "albums": [],
    "artists": []
  };
  String mode='song';
  void changeMode(val){
    setState(() {
      mode=val;
    });
  }

  Future<void> searchHandler(BuildContext context) async {
    if(textController.text.isEmpty){
      if(hasSearched){
        setState(() {
          hasSearched=false;
          ls={
            "songs": [],
            "albums": [],
            "artists": []
          };
        });
      }
      return;
    }
    Map data=await Operations().search(textController.text, context);
    if(!mounted){
      return;
    }
    // 搜索失败时保留上一次结果，避免误显示“无结果”占位。
    if(data['songs']==null || data['albums']==null || data['artists']==null){
      return;
    }
    setState(() {
      ls=data;
      hasSearched=true;
    });
  }

  @override
  void initState() {
    super.initState();
    controller.addListener((){
      if(controller.offset>60){
        setState(() {
          showAppbarTitle=true;
        });
      }else{
        setState(() {
          showAppbarTitle=false;
        });
      }
    });
    // 清空输入框时回到“等待搜索”的占位状态。
    textController.addListener((){
      if(textController.text.isEmpty && hasSearched){
        setState(() {
          hasSearched=false;
          ls={
            "songs": [],
            "albums": [],
            "artists": []
          };
        });
      }
    });
  }

  SettingsVar s=Get.find();

  @override
  Widget build(BuildContext context) {
    return Obx(()=>
      Scaffold(
        backgroundColor: s.darkMode.value ? s.bgColor1 : Colors.grey[100],
        resizeToAvoidBottomInset: false,
        appBar: AppBar(
          backgroundColor: s.darkMode.value ? s.bgColor1 : Colors.grey[100],
          scrolledUnderElevation:0.0,
          toolbarHeight: 70,
          title: Align(
            alignment: Alignment.centerLeft,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: showAppbarTitle ? Text('search'.tr, key: const Key("1"),) : null,
            ),
          ),
          centerTitle: false,
          actions: [
            Obx(()=>
              s.selectMode.value ? TextButton(
                onPressed: (){
                  s.selectMode.value=false;
                  s.selectList.clear();
                }, 
                child: Text('unselect'.tr)
              ) : Container()
            ),
            Obx(()=> 
              s.selectMode.value ? MultiOption(fromPlaylist: false, listId: "",) : Container()
            ),
            const SizedBox(width: 10,)
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                onRefresh: ()=>searchHandler(context),
                child: CupertinoScrollbar(
                  controller: controller,
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    controller: controller,
                    slivers: [
                      SliverToBoxAdapter(
                        child: SearchTitleArea(mode: mode, changeMode: (val)=>changeMode(val))
                      ),
                      SliverPersistentHeader(
                        pinned: true,
                        delegate: SearchBox(
                          (context)=>SearchInput(
                            textController: textController, focus: focus, search: ()=>searchHandler(context), mode: mode,
                          ),
                        ),
                      ),
                      (mode=='song' ? ls['songs'] : mode=='album' ? ls['albums'] : ls['artists']).isEmpty ? SliverFillRemaining(
                        hasScrollBody: false,
                        child: Container(
                          color: s.darkMode.value ? s.bgColor2 : Colors.white,
                          child: hasSearched ? SearchPlaceholder(
                            keyword: textController.text,
                          ) : const SizedBox.shrink(),
                        )
                      ) : mode=='song' ? SliverList.builder(
                        itemCount: ls['songs'].length,
                        itemBuilder: (context, index){
                          return SongItem(item: ls['songs'][index], index: index, ls: ls['songs'], from: 'search', listId: textController.text, );
                        }
                      ) : mode=='album' ? SliverList.builder(
                        itemCount: ls['albums'].length,
                        itemBuilder: (context, index){
                          return AlbumItem(index: index, item: ls['albums'][index]);
                        }
                      ) :  SliverList.builder(
                        itemCount: ls['artists'].length,
                        itemBuilder: (context, index){
                          return ArtistItem(index: index, item: ls['artists'][index]);
                        }
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}