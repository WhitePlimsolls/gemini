import 'package:flutter/material.dart';
import 'package:flyert/core/extensions/object_extension.dart';
import 'package:flyert/core/shared/widgets/base/base_vm.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/common_list_cell.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/network_loading_view.dart';
import 'package:flyert/core/shared/widgets/extensions/widget_border_extension.dart';
import 'package:flyert/core/vendor/debug_print.dart';
import 'package:flyert/core/wrappers/pull_to_refresh_wrapper.dart';
import 'package:flyert/pages/airport_hotel/main/view_model/airport_read_sub_vm.dart';
import 'package:flyert/pages/airport_hotel/main/view_model/global_list_sort_vm.dart';
import 'package:provider/provider.dart';

class FKAirportReadSubPageView extends StatefulWidget {
  final FKAirportReadSubPageType type;
  final String fid;
  const FKAirportReadSubPageView(
      {super.key, required this.type, required this.fid});

  @override
  State<FKAirportReadSubPageView> createState() =>
      FKAirportReadSubPageViewState();
}

class FKAirportReadSubPageViewState extends State<FKAirportReadSubPageView>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;
  late FKRefreshController _refreshController;
  late FKGlobalListSortVM _sortVM;
  late FKAirportReadSubVM _VM;

  @override
  void initState() {
    super.initState();
    _refreshController = FKRefreshController();

    _VM = FKAirportReadSubVM(type: widget.type, fid: widget.fid);
    _sortVM = context.read<FKGlobalListSortVM>();
    _VM.sortString = FKGlobalListSortVM.sortDataForType(_sortVM.sortType).sort;
    _VM.startNetWorking();
    _sortVM.addListener(_sortDidChange);
  }

  @override
  void dispose() {
    _sortVM.removeListener(_sortDidChange);
    _VM.dispose();
    _refreshController.dispose();
    super.dispose();
  }

  void refreshCurrentPage() {
    _refreshController.beginRefresh();
  }

  void _sortDidChange() {
    _VM.sortString = FKGlobalListSortVM.sortDataForType(_sortVM.sortType).sort;

    if (_VM.status != FKNetWorkingStatus.idle &&
        _VM.status != FKNetWorkingStatus.loading &&
        mounted) {
      _refreshController.beginRefresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    Widget view = ChangeNotifierProvider(
      create: (ctx) {
        return _VM;
      },
      child: Selector<FKAirportReadSubVM, FKNetWorkingStatus>(
          builder: (ctx, status, _) {
        _refreshController.endloadingWithStatus(status);

        final vm = ctx.read<FKAirportReadSubVM>();
        if (status != FKNetWorkingStatus.successValid &&
            vm.dataList.fkIsEmpty()) {
          return FKNetworkingLoadingView(
            status,
            topPercent: 0.1,
          );
        }
        return _buildContentView(ctx);
      }, selector: (_, vm) {
        return vm.status;
      }),
    );
    return view;
  }

  Widget _buildContentView(BuildContext context) {
    final vm = context.read<FKAirportReadSubVM>();

    Widget view = ListView.builder(
      key: PageStorageKey(
          'FKAirportReadSubPageType-${widget.fid}-${widget.type}}'),
      itemBuilder: (ctx, index) {
        var model = vm.dataList.elementAtOrNull(index);
        FKListSortType type = FKListSortType.reply;
        if (_VM.sortString == FKGlobalListSortVM.postSort) {
          type = FKListSortType.post;
        }
        return fkCommonListCell(model, ctx, type);
      },
      itemCount: vm.dataList.length,
    );
    return FKRefresher(
      controller: _refreshController,
      onLoading: () async {
        if (!mounted) {
          return;
        }
        vm.loadNextPage();
      },
      enablePullUp: true,
      enablePullDown: true,
      onRefresh: () {
        if (!mounted) {
          return;
        }
        vm.startNetWorking();
      },
      child: view,
    );
  }
}
