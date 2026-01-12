import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/shared/widgets/base/base_vm.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/network_loading_view.dart';
import 'package:flyert/pages/search/main/view/history/search_history_hot_view.dart';
import 'package:flyert/pages/search/main/view/history/search_history_list_view.dart';
import 'package:flyert/pages/search/main/vm/search_history_vm.dart';
import 'package:provider/provider.dart';

class FKSearchHistoryView extends StatefulWidget {
  const FKSearchHistoryView({super.key});

  @override
  State<FKSearchHistoryView> createState() => _FKSearchHistoryViewState();
}

class _FKSearchHistoryViewState extends State<FKSearchHistoryView> {
  @override
  Widget build(BuildContext context) {
    Widget view = Selector<FKSearchHistoryVM, FKNetWorkingStatus>(
        builder: (ctx, status, _) {
      if (status != FKNetWorkingStatus.successValid &&
          status != FKNetWorkingStatus.successEmpty) {
        return FKNetworkingLoadingView(status);
      }
      return const CustomScrollView(
        physics: AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverToBoxAdapter(
            child: FKSearchHistoryListView(),
          ),
          SliverToBoxAdapter(
            child: FKSearchHistoryHotView(),
          )
        ],
      );
    }, selector: (_, vm) {
      return vm.status;
    });
    return view;
  }
}
