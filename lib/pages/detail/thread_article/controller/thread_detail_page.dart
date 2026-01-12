// import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flyert/app/routes/route_utils.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/constants/fk_size.dart';
import 'package:flyert/core/extensions/string_extension.dart';
import 'package:flyert/core/shared/model/thread_model.dart';
import 'package:flyert/core/shared/widgets/base/base_vm.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/custom_navigation_bar.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/ios_alert.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/network_loading_view.dart';
import 'package:flyert/core/vendor/debug_print.dart';
import 'package:flyert/core/wrappers/toast_wrapper.dart';

import 'package:flyert/core/wrappers/web_view/webview_wrapper.dart';
import 'package:flyert/pages/detail/thread_article/controller/thread_reply_page.dart';
import 'package:flyert/pages/detail/thread_article/controller/thread_web_mixin.dart';
import 'package:flyert/pages/detail/thread_article/view/detail_float_view.dart';
import 'package:flyert/pages/detail/thread_article/vm/thread_detail_vm.dart';
import 'package:flyert/pages/detail/thread_article/controller/info_report_page.dart';
import 'package:flyert/pages/web/main/common_web_page.dart';
import 'package:provider/provider.dart';

class FKThreadDetailPage extends StatefulWidget {
  final int tid;
  const FKThreadDetailPage({super.key, required this.tid});

  @override
  State<FKThreadDetailPage> createState() => _FKThreadDetailPageState();
}

class _FKThreadDetailPageState extends State<FKThreadDetailPage>
    with FKThreadDetailDecidePolicyMixin {
  late FKThreadFloatController _floatController;
  // late EasyRefreshController _refreshController;

  @override
  void initState() {
    super.initState();
    _floatController = FKThreadFloatController();
    // _refreshController = EasyRefreshController(
    //     controlFinishLoad: true, controlFinishRefresh: true);
  }

  @override
  void dispose() {
    // _refreshController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm =
        FKThreadDetailVM(tid: widget.tid, floatController: _floatController);
    // final vm =
    //     FKThreadDetailVM(tid: 4764389, floatController: _floatController);
    Widget view = ChangeNotifierProvider(
      create: (context) {
        return vm;
      },
      child: Scaffold(
        appBar: _buildAppBar(vm),
        body: _buildBodyView(vm),
      ),
    );
    return view;
  }

  FKNavigationBar _buildAppBar(FKThreadDetailVM vm) {
    Widget view =
        Selector<FKThreadDetailVM, FKThreadModel?>(builder: (_, model, __) {
      String forumname = model?.forumname ?? '';
      return Text(forumname);
    }, selector: (_, vm) {
      return vm.thread;
    });
    return FKNavigationBar(
      title: view,
      rightAction: (value) async {
        _showMoreActionSheet(vm);
      },
      rightlist: [
        FKEXString.assetsImagePath('nav_more.png', type: 'func'),
      ],
    );
  }

  void _showMoreActionSheet(FKThreadDetailVM vm) {
    showIOSActionSheet(context, titles: [
      "举报",
    ], ontap: (value, cancel) {
      if (!cancel && value != null) {
        reportThreadOrComment(
          ctx: context,
          fid: vm.thread?.fid,
          tid: vm.thread?.tid,
          pid: vm.thread?.pid,
        );
      }
    });
  }

  Widget _buildBodyView(FKThreadDetailVM vm) {
    Widget view = FKWebView(
      onWebViewCreated: (controller) {
        vm.webController = controller;
        controller.addJavaScriptHandler(
            handlerName: 'consoleLog',
            callback: (args) {
              FKPrint.error("WebView控制台: $args");
            });
        vm.startNetWorking();
      },
      onPageLoadStop: () async {
        vm.webController?.evaluateJavascript('webDidFinishLoad();');
        vm.reloadSortForWeb();
      },
      onScrollChanged: (controller, x, y) {
        vm.updateScrollViewDidScroll(x, y);
      },
      shouldOverrideUrlLoading: (controller, navigationAction) async {
        final url = navigationAction.request.url;
        if (url == null) {
          return NavigationActionPolicy.CANCEL;
        }
        final scheme = url.scheme;
        if (scheme == 'webview-callback') {
          dealThreadWebViewDecidePolicy(host: url.host, path: url.path, vm: vm);
        } else if (scheme == 'http' || scheme == 'https') {
          FKRouteUtils.push(context, FKCommonWebPage(url: url.rawValue));
        }
        return NavigationActionPolicy.CANCEL;
      },
    );
    // view = EasyRefresh(
    //   controller: _refreshController,
    //   header: const ClassicHeader(),
    //   footer: const ClassicFooter(),
    //   onLoad: () {
    //     // await Future.delayed(const Duration(seconds: 4));
    //     //   if (!mounted) {
    //     //     return;
    //     //   }
    //     //   setState(() {
    //     //     _count += 5;
    //     //   });
    //     //   _controller.finishLoad(
    //     //       _count >= 20 ? IndicatorResult.noMore : IndicatorResult.success);
    //   },
    //   child: view,
    // );

    // view = FKRefresher(
    //   controller: _refreshController,
    //   onRefresh: () {},
    //   onLoading: () {},
    //   enablePullDown: false,
    //   enablePullUp: true,
    //   child: view,
    // );

    view = Stack(
      children: [
        view,
        Positioned(
            right: FKSize.commonEdge,
            bottom: 80,
            child: FKThreadDetailFloatView(
              controller: _floatController,
              onTopAction: () {
                vm.webController?.scrollToTop();
              },
              onTapPageSelected: (page) {
                if (page != null && page > 0) {
                  FKRouteUtils.push(
                      context,
                      FKThreadReplyPage(
                        tid: widget.tid,
                        page: page,
                      ));
                }
              },
            )),
        _buildStatusView(vm)
      ],
    );
    return view;
  }

  Widget _buildStatusView(FKThreadDetailVM vm) {
    Widget view = Selector<FKThreadDetailVM, FKNetWorkingStatus>(
        builder: (ctx, status, __) {
      if (status == FKNetWorkingStatus.successValid) {
        return const SizedBox.shrink();
      }
      Widget view;
      if (status == FKNetWorkingStatus.failed) {
        FKPrint.error('vm.apiMsg -${vm.apiMsg}');
        view = FKNetworkingLoadingView(
          status,
          errorString: vm.apiMsg ?? '加载失败，请重试',
          onErrorPressed: () {
            vm.startNetWorking();
          },
        );
      } else {
        view = const FKNetworkingLoadingView(
          FKNetWorkingStatus.loading,
          webLoading: true,
        );
      }
      return Container(
        color: FKColor.whiteColor,
        child: view,
      );
    }, selector: (_, vm) {
      return vm.status;
    });
    return view;
  }
}
