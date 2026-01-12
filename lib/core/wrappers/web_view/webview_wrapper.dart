import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import 'package:flyert/core/vendor/debug_print.dart';
import 'package:flyert/core/vendor/platform.dart';
import 'package:flyert/core/wrappers/web_view/webview_controller.dart';

class FKWebView extends StatefulWidget {
  /// 初始URL
  final String? initialUrl;

  /// 初始请求头
  final Map<String, String>? initialHeaders;

  /// 初始HTML内容
  final String? initialHtml;
  final WebUri? baseUrl;

  ///本地文件路径
  final String? initialFile;

  /// 创建WebView回调
  final void Function(FKWebViewController)? onWebViewCreated;

  /// 页面开始加载回调
  final void Function()? onPageStarted;

  /// 页面加载完成回调
  final void Function()? onPageLoadStop;

  /// 进度变化回调
  final void Function(int progress)? onProgressChanged;

  /// 是否启用JavaScript
  final bool javaScriptEnabled;

  /// 是否启用缓存
  final bool cacheEnabled;

  /// 是否允许水平拖动
  final bool horizontalScrollEnabled;

  /// 是否允许垂直拖动
  final bool verticalScrollEnabled;

  /// 是否允许缩放
  final bool zoomEnabled;

  /// 用户脚本
  final List<UserScript>? userScripts;

  /// 自定义处理URL加载
  final Future<NavigationActionPolicy> Function(
          InAppWebViewController controller, NavigationAction navigationAction)?
      shouldOverrideUrlLoading;

  /// 自定义JavaScript通道处理器
  final Map<String, JavaScriptHandlerCallback>? javascriptHandlers;

  final void Function(FKWebViewController controller, int x, int y)?
      onScrollChanged;

  const FKWebView({
    Key? key,
    this.initialFile,
    this.initialHtml,
    this.baseUrl,
    this.initialUrl,
    this.initialHeaders,
    this.onWebViewCreated,
    this.onPageStarted,
    this.onPageLoadStop,
    this.onProgressChanged,
    this.javaScriptEnabled = true,
    this.cacheEnabled = true,
    this.horizontalScrollEnabled = true,
    this.verticalScrollEnabled = true,
    this.zoomEnabled = true,
    this.userScripts,
    this.shouldOverrideUrlLoading,
    this.javascriptHandlers,
    this.onScrollChanged,
  }) : super(key: key);

  @override
  State<FKWebView> createState() => _FKWebViewState();

  static setup() async {
    if (kDebugMode) {
      try {
        if (FKPlatform.isOhos) {
          await InAppWebViewController.setWebContentsDebuggingEnabled(true);
        } else if (FKPlatform.isAndroid) {
          await InAppWebViewController.setWebContentsDebuggingEnabled(true);
        }
      } catch (e) {
        FKPrint.error('平台验证失败-$e');
      }
    }
  }
}

class _FKWebViewState extends State<FKWebView>
    with AutomaticKeepAliveClientMixin {
  final GlobalKey _webViewKey = GlobalKey();
  @override
  bool get wantKeepAlive => true;

  // @override
  // void initState() {
  //   super.initState();
  // }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    Widget view = _buildWebView();
    return view;
  }

  Widget _buildWebView() {
    Widget view = InAppWebView(
      key: _webViewKey,
      initialUrlRequest: widget.initialUrl != null
          ? URLRequest(
              url: WebUri(widget.initialUrl!),
              headers: widget.initialHeaders,
            )
          : null,
      initialFile: widget.initialFile,
      initialData: widget.initialHtml != null
          ? InAppWebViewInitialData(
              data: widget.initialHtml!,
              mimeType: 'text/html',
              encoding: 'UTF-8',
              baseUrl: widget.baseUrl,
            )
          : null,

      initialSettings: InAppWebViewSettings(
        javaScriptEnabled: widget.javaScriptEnabled,
        isInspectable: true,
        cacheEnabled: widget.cacheEnabled,
        supportZoom: widget.zoomEnabled,
        horizontalScrollBarEnabled: widget.horizontalScrollEnabled,
        verticalScrollBarEnabled: widget.verticalScrollEnabled,
        transparentBackground: true,
        useShouldOverrideUrlLoading: widget.shouldOverrideUrlLoading != null,
        mediaPlaybackRequiresUserGesture: false,
        allowsInlineMediaPlayback: true,

        // allowingReadAccessTo: true,
        allowContentAccess: true,
        allowFileAccess: true,
        allowFileAccessFromFileURLs: true,
        allowUniversalAccessFromFileURLs: true,

        // userAgent:
        //     'Mozilla/5.0 (iPhone; CPU iPhone OS 13_1_2 like Mac OS X) AppleWebKit/605.1.15' +
        //         ' (KHTML, like Gecko) Version/13.0.1 Mobile/15E148 Safari/604.1',
        //"Mozilla/5.0 (Phone; OpenHarmony 5.0; HarmonyOS 5.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/114.0.0.0 Safari/537.36  ArkWeb/4.1.6.1 Mobile"
        // 5.0 (iPhone; CPU iPhone OS 18_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 iOS;fromapp=1;version=7.59.1
      ),
      initialUserScripts: widget.userScripts != null
          ? UnmodifiableListView<UserScript>(widget.userScripts!)
          : null,
      onWebViewCreated: _onWebViewCreated,
      onLoadStart: _onWebViewLoadStart,
      onLoadStop: _onWebViewLoadStop,
      onProgressChanged: _onWebViewProgressChanged,
      onReceivedError: _onWebViewReceivedError,
      onReceivedHttpError: _onWebViewReceivedHttpError,

      // onLoadError: (controller, url, code, message) {
      //   FKPrint.error('这是个什么错误');
      //   FKPrint.error('onLoadError-$message');
      // },
      onLoadResource:
          (InAppWebViewController controller, LoadedResource resource) {
        // FKPrint.error('onLoadResource-${resource.url}');
      },
      shouldOverrideUrlLoading: _onWebViewShouldOverrideUrlLoading,
      onScrollChanged: (controller, x, y) {
        widget.onScrollChanged?.call(FKWebViewController(controller), x, y);
      },
    );
    return view;
  }

  void _onWebViewCreated(InAppWebViewController controller) {
    if (!mounted) return;
    // 注册JavaScript处理器
    if (widget.javascriptHandlers != null) {
      widget.javascriptHandlers!.forEach((handlerName, callback) {
        controller.addJavaScriptHandler(
          handlerName: handlerName,
          callback: callback,
        );
      });
    }
    final webController = FKWebViewController(controller);
    if (widget.onWebViewCreated != null) {
      widget.onWebViewCreated?.call(webController);
    }
  }

  void _onWebViewLoadStart(InAppWebViewController controller, WebUri? url) {
    if (!mounted) return;
    if (widget.onPageStarted != null) {
      widget.onPageStarted?.call();
    }
  }

  void _onWebViewLoadStop(InAppWebViewController controller, WebUri? url) {
    if (!mounted) return;
    if (widget.onPageLoadStop != null) {
      widget.onPageLoadStop?.call();
    }
  }

  void _onWebViewProgressChanged(
      InAppWebViewController controller, int progress) {
    if (!mounted) return;
    if (widget.onProgressChanged != null) {
      widget.onProgressChanged?.call(progress);
    }
  }

  void _onWebViewReceivedError(InAppWebViewController controller,
      WebResourceRequest request, WebResourceError error) {
    if (!mounted) return;
    FKPrint.error('收到加载错误WebView-_onWebViewReceivedError-${error.description}');
  }

  void _onWebViewReceivedHttpError(InAppWebViewController controller,
      WebResourceRequest request, WebResourceResponse errorResponse) {
    if (!mounted) return;
    FKPrint.error(
        '收到Http错误WebView-_onWebViewReceivedError-${errorResponse.reasonPhrase}');
  }

  Future<NavigationActionPolicy?> _onWebViewShouldOverrideUrlLoading(
      InAppWebViewController controller,
      NavigationAction navigationAction) async {
    if (widget.shouldOverrideUrlLoading != null) {
      return widget.shouldOverrideUrlLoading
          ?.call(controller, navigationAction);
    }
    return NavigationActionPolicy.ALLOW;
  }
}
