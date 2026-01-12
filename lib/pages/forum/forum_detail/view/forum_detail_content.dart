import 'package:extended_nested_scroll_view/extended_nested_scroll_view.dart';
import 'package:flutter/material.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/normal_sliver_header_delegate.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/page_tab_bar.dart';
import 'package:flyert/pages/forum/forum_detail/view/forum_detail_common_page.dart';
import 'package:flyert/pages/forum/forum_detail/view/forum_detail_read_page.dart';
import 'package:flyert/pages/forum/forum_detail/view/forum_header_view.dart';
import 'package:flyert/pages/forum/forum_detail/view/forum_scroll_float_view.dart';
import 'package:flyert/pages/forum/forum_detail/vm/forum_detail_common_vm.dart';
import 'package:flyert/pages/forum/froum_list/model/forum_info_model.dart';

class FKForumDetailContentView extends StatefulWidget {
  final FKForumInfoModel forumInfo;
  const FKForumDetailContentView({super.key, required this.forumInfo});

  @override
  State<FKForumDetailContentView> createState() =>
      _FKForumDetailContentViewState();
}

class _FKForumDetailContentViewState extends State<FKForumDetailContentView>
    with SingleTickerProviderStateMixin {
  late List<Widget> _pages;
  late List<String> _titles;
  late TabController _tabController;

  late GlobalKey<FKForumDetailReadPageState> _readKey;

  @override
  void initState() {
    super.initState();
    _readKey = GlobalKey<FKForumDetailReadPageState>();

    final config = _getConfigWithModel(widget.forumInfo);
    _pages = config.pages;
    _titles = config.titles;
    _tabController = TabController(length: config.titles.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> headers = [
      SliverToBoxAdapter(
        child: FKForumDetailHeaderView(model: widget.forumInfo),
      )
    ];

    if (_titles.length > 1) {
      headers.add(SliverPersistentHeader(
        pinned: true,
        delegate: FKNoramlSliverHeaderDelegate(
          child: FKPageTabBar(
            showIndicator: true,
            tabTitles: _titles,
            tabController: _tabController,
          ),
        ),
      ));
    }
    Widget view = ExtendedNestedScrollView(
      onlyOneScrollInBody: true,
      headerSliverBuilder: (context, innerBoxIsScrolled) {
        return headers;
      },
      body: TabBarView(
        controller: _tabController,
        children: _pages,
      ),
    );
    view = FKForumFloatView(
      child: view,
      onTopAction: () {
        //refresh
        _readKey.currentState?.refreshCurrentPage();
      },
    );
    return view;
  }

  ({List<Widget> pages, List<String> titles}) _getConfigWithModel(
      FKForumInfoModel model) {
    List<Widget> pages = [];
    List<String> titles = [];

    pages.add(FKForumDetailReadPage(
      key: _readKey,
      forumInfo: model,
    ));
    titles.add('帖子');

    // if (model.hasMustTab ?? false) {
    //   pages.add(FKForumDetailCommonPage(
    //     type: FKForumDetailType.must,
    //     forumInfo: model,
    //   ));
    //   titles.add('必读');
    // }
    // final extend = model.extend;
    // if (extend != null && extend.isNotEmpty) {
    //   for (var ele in extend) {
    //     final num = int.tryParse(ele);
    //     if (num == 1) {
    //       pages.add(FKForumDetailCommonPage(
    //         type: FKForumDetailType.report,
    //         forumInfo: model,
    //       ));
    //       titles.add('报告');
    //     } else if (num == 2) {
    //       pages.add(FKForumDetailCommonPage(
    //         type: FKForumDetailType.discount,
    //         forumInfo: model,
    //       ));
    //       titles.add('优惠');
    //     } else if (num == 3) {
    //       pages.add(FKForumDetailCommonPage(
    //         type: FKForumDetailType.strategy,
    //         forumInfo: model,
    //       ));
    //       titles.add('攻略');
    //     }
    //   }
    // }
    // //会籍
    // if (forumInfo.gidStr.length > 0) {
    //     [array addObject:FKLocalizedString(@"Check membership")];
    // }
    // //选卡
    // if (forumInfo.creditcardName.length > 0) {
    //     [array addObject:forumInfo.creditcardName];
    // }

    // if (forumInfo.segExten.length > 0) {
    //     [array addObject:forumInfo.segExten];
    // }

    return (pages: pages, titles: titles);
  }
}
