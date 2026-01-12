import 'dart:ffi';

import 'package:flutter/material.dart';
import 'package:flyert/core/extensions/object_extension.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/page_tab_bar.dart';
import 'package:flyert/pages/home/main/model/home_tab_config.dart';
import 'package:flyert/pages/home/main/view/home_activity_page_view.dart';
import 'package:flyert/pages/home/main/view/home_brand_page_view.dart';
import 'package:flyert/pages/home/main/view/home_selection_page_view.dart';
import 'package:flyert/pages/home/main/view/home_topic_page_view.dart';

class FKHomePageContentView extends StatefulWidget {
  final FKHomeTabConfigModel configModel;
  final double width;
  final double height;
  const FKHomePageContentView(
      {super.key,
      required this.configModel,
      required this.width,
      required this.height});

  @override
  State<FKHomePageContentView> createState() => FKHomePageContentViewState();
}

class FKHomePageContentViewState extends State<FKHomePageContentView>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late List<Widget> _subPages;
  late List<String> _subTitles;
  late List<GlobalKey> _subKeys;
  @override
  void initState() {
    super.initState();

    List<Widget> subPages = [];
    List<String> subTitles = [];
    List<GlobalKey> subKeys = [];

    for (var ele in widget.configModel.configList) {
      switch (ele.type) {
        case FKHomeSubTabType.selection:
          final key = GlobalKey<FKHomeSelectionPageViewState>();
          subKeys.add(key);
          subPages.add(FKHomeSelectionPageView(
            key: key,
          ));
          subTitles.add(ele.title);
          break;
        case FKHomeSubTabType.brand:
          final key = GlobalKey();
          subKeys.add(key);
          subPages.add(FKHomeBrandPageView(
            key: key,
          ));
          subTitles.add(ele.title);
          break;
        case FKHomeSubTabType.acitivity:
          if (!ele.children.fkIsEmpty()) {
            final key = GlobalKey();
            subKeys.add(key);
            subPages.add(FKHomeActivityPageView(
              key: key,
              topicList: ele.children ?? [],
            ));
            subTitles.add(ele.title);
          }
          break;
        case FKHomeSubTabType.topic:
          final model = ele.model;
          if (model != null) {
            final key = GlobalKey();
            subKeys.add(key);
            subPages.add(FKHomeTopicPageView(
              key: key,
              model: model,
            ));
            subTitles.add(ele.title);
          }
          break;
      }
    }
    _tabController = TabController(length: subPages.length, vsync: this);
    _subPages = subPages;
    _subTitles = subTitles;
    _subKeys = subKeys;
  }

  void refreshCurrentPage() {
    //...
    //_tabController.index
    if (_tabController.indexIsChanging) {
      return;
    }
    final key = _subKeys.elementAtOrNull(_tabController.index);
    final keyState = key?.currentState;

    if (keyState is FKHomeSelectionPageViewState) {
      keyState.refreshCurrentPage();
    } else if (keyState is FKHomeTopicPageViewState) {
      keyState.refreshCurrentPage();
    } else if (keyState is FKHomeActivityPageViewState) {
      keyState.refreshCurrentPage();
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = widget.width;
    final height = widget.height;
    return SizedBox(
      width: width,
      height: height,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          FKPageTabBar(
            tabController: _tabController,
            tabTitles: _subTitles,
          ),
          Expanded(
              child: TabBarView(
            physics: const PageScrollPhysics(),
            controller: _tabController,
            children: _subPages,
          ))
        ],
      ),
    );
  }
}
