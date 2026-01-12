import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/page_tab_bar.dart';
import 'package:flyert/core/vendor/debug_print.dart';
import 'package:flyert/core/shared/widgets/extensions/widget_border_extension.dart';
import 'package:flyert/pages/home/main/model/home_tab_config.dart';
import 'package:flyert/pages/home/main/view/home_topic_page_view.dart';

class FKHomeActivityPageView extends StatefulWidget {
  final List<FKHomeTabTopicModel> topicList;
  const FKHomeActivityPageView({super.key, required this.topicList});

  @override
  State<FKHomeActivityPageView> createState() => FKHomeActivityPageViewState();
}

class FKHomeActivityPageViewState extends State<FKHomeActivityPageView>
    with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  late List<Widget> _subPages;
  late List<String> _subTitles;
  late List<GlobalKey<FKHomeTopicPageViewState>> _subKeys;
  late TabController _tabController;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();

    List<Widget> subPages = [];
    List<String> subTitles = [];
    List<GlobalKey<FKHomeTopicPageViewState>> subKeys = [];
    for (var ele in widget.topicList) {
      final key = GlobalKey<FKHomeTopicPageViewState>();
      final page = FKHomeTopicPageView(
        key: key,
        model: ele,
      );
      subKeys.add(key);
      subPages.add(page);
      subTitles.add(ele.ctname ?? '话题');
    }

    _subKeys = subKeys;
    _subPages = subPages;
    _subTitles = subTitles;
    _tabController = TabController(length: subPages.length, vsync: this);
  }

  @override
  void dispose() {
    super.dispose();
    _tabController.dispose();
  }

  void refreshCurrentPage() {
    if (_tabController.indexIsChanging) {
      return;
    }
    final state = _subKeys.elementAtOrNull(_tabController.index)?.currentState;
    state?.refreshCurrentPage();
    // await vm.scrollToTop(FKTabBarPageType.home,
    //       outer: false, animated: false);
    //   await Future.delayed(const Duration(milliseconds: 100));
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    List<Widget> list = [];
    if (_subPages.length > 1) {
      list.add(FKCustomPageTabBar(
          tabTitles: _subTitles, tabController: _tabController));
    }
    list.add(Expanded(
        child: TabBarView(
      physics: const NeverScrollableScrollPhysics(),
      controller: _tabController,
      children: _subPages,
    )));
    return Column(
      children: list,
    );
  }
}
