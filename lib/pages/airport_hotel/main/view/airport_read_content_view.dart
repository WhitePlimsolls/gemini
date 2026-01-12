import 'package:flutter/material.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/constants/fk_size.dart';
import 'package:flyert/core/extensions/string_extension.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/page_tab_bar.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/sub_sort_page_tab_bar.dart';
import 'package:flyert/core/shared/widgets/extensions/widget_border_extension.dart';
import 'package:flyert/core/vendor/debug_print.dart';
import 'package:flyert/pages/airport_hotel/main/view/airport_read_sub_view.dart';
import 'package:flyert/pages/airport_hotel/main/view_model/airport_read_sub_vm.dart';

class FKAirportReadContentView extends StatefulWidget {
  final String fid;
  const FKAirportReadContentView({super.key, required this.fid});

  @override
  State<FKAirportReadContentView> createState() =>
      FKAirportReadContentViewState();
}

class FKAirportReadContentViewState extends State<FKAirportReadContentView>
    with SingleTickerProviderStateMixin {
  late List<String> _subtitles;
  late List<Widget> _pages;
  late List<GlobalKey<FKAirportReadSubPageViewState>> _pageKeys;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();

    List<String> titles = [];
    List<Widget> pages = [];
    List<GlobalKey<FKAirportReadSubPageViewState>> pageKeys = [];
    // String fid = '19_57';
    // String fid = '226';

    final allKey = GlobalKey<FKAirportReadSubPageViewState>();
    final hotKey = GlobalKey<FKAirportReadSubPageViewState>();
    final goodKey = GlobalKey<FKAirportReadSubPageViewState>();

    final all = FKAirportReadSubPageView(
      key: allKey,
      type: FKAirportReadSubPageType.all,
      fid: widget.fid,
    );
    final hot = FKAirportReadSubPageView(
      key: hotKey,
      type: FKAirportReadSubPageType.hot,
      fid: widget.fid,
    );
    final good = FKAirportReadSubPageView(
      key: goodKey,
      type: FKAirportReadSubPageType.good,
      fid: widget.fid,
    );

    titles.add('全部');
    pages.add(all);
    pageKeys.add(allKey);

    titles.add('热门');
    pages.add(hot);
    pageKeys.add(hotKey);

    titles.add('好文');
    pages.add(good);
    pageKeys.add(goodKey);

    _subtitles = titles;
    _pages = pages;
    _pageKeys = pageKeys;

    _tabController = TabController(length: titles.length, vsync: this);
  }

  void refreshCurrentPage() {
    if (_tabController.indexIsChanging) {
      return;
    }
    final key = _pageKeys.elementAtOrNull(_tabController.index);
    final keyStatus = key?.currentState;
    keyStatus?.refreshCurrentPage();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        FKSubSortPageTabBar(
          titles: _subtitles,
          tabController: _tabController,
        ),
        Expanded(
            child: TabBarView(
          physics: const NeverScrollableScrollPhysics(),
          controller: _tabController,
          children: _pages,
        )),
      ],
    );
  }
}
