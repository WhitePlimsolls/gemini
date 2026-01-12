import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flyert/core/vendor/debug_print.dart';
import 'package:flyert/core/vendor/platform.dart';

/// WebView控制器封装，提供常用功能
class FKWebViewController {
  final InAppWebViewController controller;

  FKWebViewController(this.controller);

  static bool get useDebugHtml {
    return false;
  }

  /// 加载URL
  Future<void> loadUrl(String url, {Map<String, String>? headers}) async {
    return await controller.loadUrl(
      urlRequest: URLRequest(
        url: WebUri(url),
        headers: headers,
      ),
    );
  }

  /// 加载HTML字符串
  Future<void> loadHtml(String html) async {
    final baseUrl = _getWebBaseUri();
    return await controller.loadData(
      data: html,
      mimeType: 'text/html',
      encoding: 'utf-8',
      // baseUrl: baseUrl != null ? WebUri(baseUrl) : null,
      baseUrl: WebUri(baseUrl),
      // baseUrl: WebUri(''),
    );
  }

  String _getWebBaseUri() {
    String uri = 'assets/web/';
    if (FKWebViewController.useDebugHtml) {
      uri = '${uri}test_debug/';
    }
    if (FKPlatform.isOhos) {
      uri = 'resource://rawfile/flutter_assets/$uri';
    } else if (FKPlatform.isAndroid) {
      uri = 'file:///android_asset/flutter_assets/$uri';
    } else {
      lhyDebuger();
    }
    return uri;
  }

  /// 加载HTML文件
  Future<void> loadFile(String assetFilePath) async {
    await controller.loadFile(assetFilePath: assetFilePath);
  }

  /// 重新加载页面
  Future<void> reload() async {
    await controller.reload();
  }

  /// 停止加载
  Future<void> stopLoading() async {
    await controller.stopLoading();
  }

  /// 执行JavaScript
  Future<dynamic> evaluateJavascript(String script) async {
    return await controller.evaluateJavascript(source: script);
  }

  /// 后退
  Future<bool> canGoBack() async {
    return await controller.canGoBack();
  }

  Future<void> goBack() async {
    if (await canGoBack()) {
      await controller.goBack();
    }
  }

  /// 前进
  Future<bool> canGoForward() async {
    return await controller.canGoForward();
  }

  Future<void> goForward() async {
    if (await canGoForward()) {
      await controller.goForward();
    }
  }

  /// 获取当前URL
  Future<String?> getCurrentUrl() async {
    final url = await controller.getUrl();
    return url?.toString();
  }

  /// 获取页面标题
  Future<String?> getTitle() async {
    return await controller.getTitle();
  }

  /// 清除缓存
  Future<void> clearCache() async {
    await controller.clearCache();
  }

  /// 添加JavaScript处理器
  void addJavaScriptHandler({
    required String handlerName,
    required dynamic Function(List<dynamic> arguments) callback,
  }) {
    controller.addJavaScriptHandler(
      handlerName: handlerName,
      callback: callback,
    );
  }

  /// 移除JavaScript处理器
  void removeJavaScriptHandler(String handlerName) {
    controller.removeJavaScriptHandler(handlerName: handlerName);
  }

  /// 调用JavaScript函数并获取结果
  Future<dynamic> callJsFunction(
      String functionName, List<dynamic> arguments) async {
    return await controller.callAsyncJavaScript(
      functionBody: """
        return $functionName(${arguments.map((arg) => json.encode(arg)).join(', ')});
      """,
    );
  }

  Future<dynamic> callJsString(String functionBody) async {
    FKPrint.error('callJsString-$controller body- $functionBody');
    return await controller.callAsyncJavaScript(
      functionBody: functionBody,
    );
  }

  /// 设置页面缩放
  Future<void> setZoom(double zoomFactor) async {
    // await controller.zoomBy(zoomValue: zoomFactor, animated: true);
  }

  /// 截取页面
  // Future<Uint8List?> takeScreenshot({ScreenshotConfiguration? config}) async {
  //   return await controller.takeScreenshot(
  //     screenshotConfiguration: config,
  //   );
  // }

  /// 滚动到指定位置
  Future<void> scrollTo(int x, int y, {bool animated = true}) async {
    // await controller.scrollTo(x: x, y: y, animated: animated);
    await evaluateJavascript('HTMLLabelScroll("", "$y", "")');
  }

  /// 滚动到顶部
  Future<void> scrollToTop({bool animated = true}) async {
    // await controller.scrollTo(x: 0, y: 0, animated: animated);
    await evaluateJavascript('HTMLLabelScroll("", "0", "")');
  }

  /// 滚动到底部
  Future<void> scrollToBottom({bool animated = true}) async {
    // 先获取内容高度
    final contentHeight = await controller.evaluateJavascript(
      source:
          "document.documentElement.scrollHeight || document.body.scrollHeight",
    );

    if (contentHeight != null) {
      await controller.scrollTo(
        x: 0,
        y: int.parse(contentHeight.toString()),
        animated: animated,
      );
    }
  }

  /// 设置用户代理
  Future<void> setUserAgent(String userAgent) async {
    await controller.setSettings(
      settings: InAppWebViewSettings(userAgent: userAgent),
    );
  }

  /// 注入CSS
  Future<void> injectCSS(String css) async {
    await controller.injectCSSCode(source: css);
  }

  /// 注入JavaScript
  Future<void> injectJavaScript(String javaScript) async {
    // await controller.injectJavaScriptFileFromUrl(
    //   urlFile: WebUri(
    //       'data:text/javascript;base64,${base64Encode(utf8.encode(javaScript))}'),
    // );
  }

  /// 清除所有Cookie
  static Future<bool> clearAllCookies() async {
    return await CookieManager.instance().deleteAllCookies();
  }

  /// 清除特定域名的Cookie
  static Future<bool> clearCookiesForDomain(String domain) async {
    final cookies = await CookieManager.instance().getCookies(
      url: WebUri('https://$domain'),
    );

    bool result = true;
    for (final cookie in cookies) {
      final success = await CookieManager.instance().deleteCookie(
        url: WebUri('https://$domain'),
        name: cookie.name,
        domain: cookie.domain,
        path: cookie.path ?? '',
      );
      result = result && success;
    }

    return result;
  }

  /// 设置Cookie
  static Future<bool> setCookie({
    required String url,
    required String name,
    required String value,
    String? domain,
    String? path,
    int? expiresDate,
    bool? isSecure,
    bool? isHttpOnly,
  }) async {
    return await CookieManager.instance().setCookie(
      url: WebUri(url),
      name: name,
      value: value,
      domain: domain,
      path: path ?? '/',
      expiresDate: expiresDate,
      isSecure: isSecure ?? false,
      isHttpOnly: isHttpOnly ?? false,
    );
  }

  /// 获取特定URL的所有Cookie
  static Future<List<Cookie>> getCookies(String url) async {
    return await CookieManager.instance().getCookies(
      url: WebUri(url),
    );
  }

  /// 检查网络连接
  static Future<bool> hasInternetConnection() async {
    // try {
    //   final result = await InternetAddress.lookup('google.com');
    //   return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    // } on SocketException catch (_) {
    //   return false;
    // }
    return false;
  }

  /// 创建用户脚本
  static UserScript createUserScript({
    required String source,
    UserScriptInjectionTime injectionTime =
        UserScriptInjectionTime.AT_DOCUMENT_END,
    List<String> allowedOriginRules = const ['*'],
    ContentWorld? contentWorld,
  }) {
    return UserScript(
      source: source,
      injectionTime: injectionTime,
      contentWorld: contentWorld ?? ContentWorld.PAGE,
      allowedOriginRules: allowedOriginRules.toSet(),
    );
  }

  /// 生成基础认证头
  static Map<String, String> generateBasicAuthHeader(
      String username, String password) {
    final credentials = base64Encode(utf8.encode('$username:$password'));
    return {'Authorization': 'Basic $credentials'};
  }

  /// 检查URL是否有效
  static bool isValidUrl(String url) {
    final uri = Uri.tryParse(url);
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }
}
