import 'package:flutter/material.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/constants/fk_size.dart';
import 'package:flyert/core/extensions/object_extension.dart';
import 'package:flyert/core/extensions/string_extension.dart';
import 'package:flyert/core/shared/widgets/base/base_vm.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/custom_navigation_bar.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/network_loading_view.dart';
import 'package:flyert/core/vendor/debug_print.dart';
import 'package:flyert/core/wrappers/toast_wrapper.dart';
import 'package:flyert/core/wrappers/web_view/webview_wrapper.dart';
import 'package:flyert/pages/detail/thread_article/view/detail_float_view.dart';
import 'package:flyert/pages/detail/thread_article/vm/thread_reply_vm.dart';
import 'package:provider/provider.dart';

class FKThreadReplyPage extends StatefulWidget {
  final int tid;
  final int page;
  const FKThreadReplyPage({super.key, required this.tid, this.page = 1});

  @override
  State<FKThreadReplyPage> createState() => _FKThreadReplyPageState();
}

class _FKThreadReplyPageState extends State<FKThreadReplyPage> {
  late FKThreadFloatController _floatController;
  @override
  void initState() {
    super.initState();
    _floatController = FKThreadFloatController();
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = FKThreadReplyVM(
        tid: widget.tid,
        initPage: widget.page,
        floatController: _floatController);

    Widget view = ChangeNotifierProvider(
      create: (context) {
        return vm;
      },
      child: Scaffold(
        appBar: _buildAppBar(),
        body: _buildBodyView(vm),
      ),
    );
    return view;
  }

  FKNavigationBar _buildAppBar() {
    Widget titleView =
        Selector<FKThreadReplyVM, int>(builder: (ctx, replies, _) {
      String titleStr = '';
      if (replies > 0) {
        titleStr = '（$replies）';
      }
      return Text('回复$titleStr');
    }, selector: (ctx, vm) {
      return vm.totalreplies;
    });

    Widget lzBtn = Selector<FKThreadReplyVM, bool>(builder: (ctx, zklz, _) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () async {
          FKToast.showLoadingToast(context);
          final vm = ctx.read<FKThreadReplyVM>();
          await vm.changeReplyLzIfNeed();
          FKToast.dismissToast();
        },
        child: SizedBox(
          width: 30 + 12,
          height: FKSize.navigationBarHeight,
          child: Center(
            child: Image.asset(
                FKEXString.assetsImagePath(
                    zklz ? 'reply_lz_selected.png' : 'reply_lz_normal.png',
                    type: 'forum'),
                width: 30,
                height: 20),
          ),
        ),
      );
    }, selector: (ctx, vm) {
      return vm.zklz;
    });
    Widget sortBtn = Selector<FKThreadReplyVM, String>(builder: (ctx, asc, _) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () async {
          FKToast.showLoadingToast(context);
          final vm = ctx.read<FKThreadReplyVM>();
          await vm.changeSortIfNeed();
          FKToast.dismissToast();
        },
        child: Container(
          padding: const EdgeInsets.only(left: 6, right: FKSize.commonEdge),
          width: 24 + 6 + FKSize.commonEdge,
          height: FKSize.navigationBarHeight,
          child: Center(
            child: Image.asset(
                FKEXString.assetsImagePath(
                    asc == 'asc' ? 'sort_asc.png' : 'sort_desc.png',
                    type: 'forum'),
                width: 24,
                height: 24),
          ),
        ),
      );
    }, selector: (ctx, vm) {
      return vm.sortStr;
    });
    return FKNavigationBar(
      title: titleView,
      rightAction: (value) async {},
      actions: [lzBtn, sortBtn],
    );
  }

  Widget _buildBodyView(FKThreadReplyVM vm) {
    Widget webView = FKWebView(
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
      },
      onScrollChanged: (controller, x, y) {
        vm.updateScrollViewDidScroll(x, y);
      },
    );

    Widget floatView = Positioned(
      right: FKSize.commonEdge,
      bottom: 80,
      child: FKThreadDetailFloatView(
        controller: _floatController,
      ),
    );

    Widget statusView = _buildStatusView(vm);

    return Stack(
      children: [
        webView,
        floatView,
        statusView,
      ],
    );
  }

  Widget _buildStatusView(FKThreadReplyVM vm) {
    Widget view = Selector<FKThreadReplyVM, FKNetWorkingStatus>(
        builder: (ctx, status, __) {
      if (status == FKNetWorkingStatus.successValid) {
        return const SizedBox.shrink();
      }
      Widget view;
      if (status == FKNetWorkingStatus.failed) {
        view = FKNetworkingLoadingView(
          status,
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
