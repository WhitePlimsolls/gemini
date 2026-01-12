import 'package:flutter/material.dart';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flyert/app/routes/route_utils.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/constants/fk_font.dart';
import 'package:flyert/core/constants/fk_size.dart';
import 'package:flyert/core/extensions/object_extension.dart';
import 'package:flyert/core/shared/widgets/base/base_vm.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/custom_navigation_bar.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/network_loading_view.dart';
import 'package:flyert/core/wrappers/cache_image_wrapper.dart';
import 'package:flyert/core/wrappers/toast_wrapper.dart';
import 'package:flyert/pages/forum/forum_detail/controller/forum_detail_page.dart';
import 'package:flyert/pages/forum/froum_list/model/forum_model.dart';
import 'package:flyert/pages/forum/froum_list/vm/forum_list_vm.dart';
import 'package:flyert/pages/search/main/controller/main_search_page.dart';
import 'package:flyert/pages/web/main/common_web_page.dart';
import 'package:provider/provider.dart';

class FKForumListPage extends StatefulWidget {
  final int? initFid;
  const FKForumListPage({super.key, this.initFid});

  @override
  State<FKForumListPage> createState() => _FKForumListPageState();
}

class _FKForumListPageState extends State<FKForumListPage> {
  @override
  Widget build(BuildContext context) {
    final canpop = ModalRoute.of(context)?.canPop ?? false;
    return ChangeNotifierProvider(
      create: (_) {
        var vm = FKFroumListVM(initFid: widget.initFid);
        vm.startNetWorking();
        return vm;
      },
      child: Scaffold(
          backgroundColor: Colors.white,
          appBar: canpop
              ? FKNavigationBar(
                  title: const Text('全部版块'),
                  rightlist: const ['assets/images/func/nav_search.png'],
                  rightAction: (value) {
                    FKRouteUtils.push(context, const FKMainSearchPage());
                  },
                )
              : null,
          body: _contentView()),
    );
  }

  Widget _contentView() {
    return Selector<FKFroumListVM, FKNetWorkingStatus>(
        builder: (ctx, status, __) {
      var vm = Provider.of<FKFroumListVM>(ctx, listen: false);

      if (status != FKNetWorkingStatus.successValid) {
        return FKNetworkingLoadingView(
          status,
          onErrorPressed: () {
            vm.startNetWorking();
          },
        );
      }

      return Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Container(
              decoration: const BoxDecoration(
                color: FKColor.grayForeBgColor,
              ),
              // color: FKColor.grayForeBgColor,
              width: 105,
              child: _leftListView()),
          Expanded(
            child: _rightListView(),
          ),
          // _rightListView()
        ],
      );
    }, selector: (_, vm) {
      return vm.status;
    });
  }

  Widget _leftListView() {
    return Selector<FKFroumListVM, int>(builder: (ctx, selectedIndex, __) {
      final vm = Provider.of<FKFroumListVM>(ctx, listen: false);
      return ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics()),
        itemCount: vm.forumList?.length ?? 0,
        addAutomaticKeepAlives: false,
        addRepaintBoundaries: false,
        itemBuilder: (context, index) {
          return _leftItem(vm, index, selectedIndex == index);
        },
      );
    }, selector: (_, vm) {
      return vm.selectedIndex;
    });
  }

  Widget _leftItem(FKFroumListVM vm, int index, bool selected) {
    final model = vm.forumList?[index];
    return Container(
      color: selected ? FKColor.whiteColor : FKColor.grayForeBgColor,
      child: ListTile(
        contentPadding:
            const EdgeInsets.only(left: 0, right: 0, top: 2, bottom: 2),
        selected: selected,
        title: Text(model?.name ?? '',
            textAlign: TextAlign.center,
            style: TextStyle(
                color: selected ? FKColor.blueColor : FKColor.blackColor,
                fontSize: selected ? 20.r.sp : 16.sp,
                fontWeight: selected
                    ? FkFont.boldFontWeight
                    : FkFont.normalFontWeight)),
        onTap: () {
          vm.changeSelectedIndex(index);
        },
      ),
    );
  }

  Widget _rightListView() {
    return Selector<FKFroumListVM, int>(builder: (ctx, selectedIndex, __) {
      final vm = Provider.of<FKFroumListVM>(ctx, listen: false);
      final model = vm.forumList?[selectedIndex];
      return ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics()),
        itemCount: model?.subforums?.length ?? 0,
        addAutomaticKeepAlives: false,
        addRepaintBoundaries: false,
        itemBuilder: (context, index) {
          return _rightItem(model?.subforums?[index], index);
        },
      );
    }, selector: (_, vm) {
      return vm.selectedIndex;
    });
  }

  Widget _rightItem(FKForumModel? model, int index) {
    return ListTile(
      contentPadding: const EdgeInsets.only(
          left: 10, right: FKSize.commonEdge, top: 2, bottom: 2),
      leading: _rightItemLeadingWidget(model),
      title: Text(
        model?.name ?? '',
        style: TextStyle(
            fontSize: 16.sp,
            color: FKColor.blackColor,
            fontWeight: FkFont.normalFontWeight),
      ),
      trailing: Text(
        '${model?.todayposts ?? 0}',
        style: TextStyle(fontSize: 12.sp, color: const Color(0xFFBAB9B9)),
      ),
      onTap: () {
        final redirect = model?.redirect;
        final fid = model?.fid ?? 0;
        if (redirect.fkIsURLLink()) {
          FKRouteUtils.push(context, FKCommonWebPage(url: redirect ?? ''));
        } else if (fid > 0) {
          final page = FKForumDetailPage(fid: fid);
          FKRouteUtils.push(context, page);
        }
      },
    );
  }

  Widget _rightItemLeadingWidget(FKForumModel? model) {
    final imageWidget = SizedBox(
      width: 48,
      height: 48,
      child: FKCacheImageView(
        url: model?.icon ?? '',
        width: 48,
        height: 48,
        borderRadius: BorderRadius.circular(8),
      ),
    );
    if (model != null && model.isNew != null && model.isNew == true) {
      return Stack(
        clipBehavior: Clip.none,
        children: [
          imageWidget,
          Positioned(
            right: -5,
            top: -1,
            child: Image.asset(
              'assets/images/forum/post_new_tips.png',
              width: 20,
              height: 11,
            ),
          ),
        ],
      );
    }
    return imageWidget;
  }
}
