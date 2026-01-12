import 'package:flutter/material.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/custom_navigation_bar.dart';
import 'package:flyert/core/wrappers/web_view/webview_controller.dart';
import 'package:flyert/core/wrappers/web_view/webview_wrapper.dart';
import 'package:flyert/pages/web/vm/common_web_vm.dart';
import 'package:provider/provider.dart';

class FKCommonWebPage extends StatefulWidget {
  final String url;
  const FKCommonWebPage({super.key, required this.url});

  @override
  State<FKCommonWebPage> createState() => _FKCommonWebPageState();
}

class _FKCommonWebPageState extends State<FKCommonWebPage> {
  FKWebViewController? _controller;

  @override
  Widget build(BuildContext context) {
    final vm = FKCommonWebViewVM();
    return ChangeNotifierProvider(
      create: (ctx) {
        return vm;
      },
      child: Scaffold(
        appBar: _buildAppBar(),
        body: _buildContentView(vm),
      ),
    );
  }

  Widget _buildContentView(FKCommonWebViewVM vm) {
    Widget view = FKWebView(
      initialUrl: widget.url,
      onPageStarted: () async {},
      onPageLoadStop: () async {
        final title = await _controller?.getTitle();
        if (!mounted) {
          return;
        }
        if (title != null) {
          vm.title = title;
        }
      },
      onProgressChanged: (progress) {
        vm.progress = progress;
      },
      onWebViewCreated: (controller) {
        _controller = controller;
      },
    );
    view = Stack(
      children: [
        view,
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: Selector<FKCommonWebViewVM, int>(builder: (_, progress, __) {
            if (progress < 100) {
              final value = progress / 100;
              return LinearProgressIndicator(
                value: value,
                backgroundColor: Colors.grey[200],
                valueColor:
                    const AlwaysStoppedAnimation<Color>(FKColor.blueColor),
              );
            }
            return const SizedBox.shrink();
          }, selector: (_, vm) {
            return vm.progress;
          }),
        ),
      ],
    );
    return view;
  }

  FKNavigationBar _buildAppBar() {
    return FKNavigationBar(
      title: Selector<FKCommonWebViewVM, String>(builder: (ctx, title, _) {
        return Text(title);
      }, selector: (_, vm) {
        return vm.title;
      }),
    );
  }
}
