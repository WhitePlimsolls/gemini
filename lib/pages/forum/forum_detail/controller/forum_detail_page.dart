import 'package:flutter/material.dart';
import 'package:flyert/app/routes/route_utils.dart';
import 'package:flyert/core/shared/widgets/base/base_vm.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/custom_navigation_bar.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/network_loading_view.dart';
import 'package:flyert/core/wrappers/connectivity.dart';
import 'package:flyert/core/wrappers/toast_wrapper.dart';
import 'package:flyert/pages/forum/forum_detail/view/forum_detail_content.dart';
import 'package:flyert/pages/forum/forum_detail/vm/forum_detail_vm.dart';
import 'package:flyert/pages/search/main/controller/main_search_page.dart';
import 'package:provider/provider.dart';

class FKForumDetailPage extends StatefulWidget {
  final int fid;
  const FKForumDetailPage({super.key, required this.fid});

  @override
  State<FKForumDetailPage> createState() => _FKForumDetailPageState();
}

class _FKForumDetailPageState extends State<FKForumDetailPage> {
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget view = Selector<FKForumDetailVM, FKNetWorkingStatus>(
      builder: (ctx, status, _) {
        return _buildContenntView(ctx);
      },
      selector: (_, vm) {
        return vm.status;
      },
    );
    view = ChangeNotifierProvider(
      create: (ctx) {
        return FKForumDetailVM(fid: widget.fid)..startNetWorking();
      },
      child: view,
    );

    return view;
  }

  Widget _buildContenntView(BuildContext ctx) {
    final vm = ctx.read<FKForumDetailVM>();
    return Scaffold(
      appBar: _buildAppBar(vm),
      body: _buildBody(vm),
    );
  }

  FKNavigationBar _buildAppBar(FKForumDetailVM vm) {
    return FKNavigationBar(
      title: Text(vm.forumInfo?.name ?? ''),
      rightlist: const [
        // 'assets/images/func/nav_share.png',
        'assets/images/func/nav_search.png',
      ],
      rightAction: (value) {
        FKRouteUtils.push(context, const FKMainSearchPage());
        // if (value == 0) {
        //   //share
        // } else if (value == 1) {
        //   FKRouteUtils.push(context, const FKMainSearchPage());
        // }
      },
    );
  }

  Widget _buildBody(FKForumDetailVM vm) {
    final forumInfo = vm.forumInfo;
    if (forumInfo == null || vm.status != FKNetWorkingStatus.successValid) {
      if (vm.status == FKNetWorkingStatus.failed) {
        return FKNetworkingLoadingView(
          FKNetWorkingStatus.successEmpty,
          emptyString: vm.errorString,
        );
      }
      return FKNetworkingLoadingView(vm.status);
    }
    return FKForumDetailContentView(forumInfo: forumInfo);
  }
}
