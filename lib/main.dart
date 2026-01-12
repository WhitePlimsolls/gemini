import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flyert/app/routes/route_utils.dart';
import 'package:flyert/app/routes/routes.dart';
import 'package:flyert/app/theme/fk_ui_theme.dart';
import 'package:flyert/core/shared/view_model/api_setting_vm.dart';
import 'package:flyert/core/vendor/debug_print.dart';
import 'package:flyert/core/vendor/platform.dart';
import 'package:flyert/core/wrappers/app_info.dart';
import 'package:flyert/core/wrappers/connectivity.dart';
import 'package:flyert/core/wrappers/preferences.dart';
import 'package:flyert/core/wrappers/web_view/webview_wrapper.dart';
import 'package:flyert/pages/airport_hotel/main/view_model/global_list_sort_vm.dart';
import 'package:flyert/pages/auth/user/user_login_state_vm.dart';
import 'package:flyert/pages/home/main/view_model/home_search_key_vm.dart';
import 'package:flyert/pages/launch/controller/launch_privicy_page.dart';
import 'package:flyert/pages/launch/controller/screen_launch_page.dart';
import 'package:flyert/pages/tab_bar/popup/popup_vm.dart';
import 'package:flyert/pages/tab_bar/tabbar/tab_bar_page.dart';
import 'package:flyert/pages/tab_bar/tabbar/tab_bar_vm.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:provider/provider.dart';

import 'package:package_info_plus/package_info_plus.dart';

void main() async {
  try {
    //单元测试
    WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
    FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
    await _initSupport();
    final priKey =
        await FKPreference.stringForKey(FKPreference.firstPrivicyLoad);

    final packageInfo = await PackageInfo.fromPlatform();

    ///添加全局状态管理  用户 暗黑模式 等
    runApp(MyApp(
      showPrivicy: priKey == null || priKey.isEmpty,
      appName: packageInfo.appName,
    ));
  } catch (e) {
    FKPrint.error('main 启动失败-$e');
  }
}

Future<void> _initSupport() async {
  //全屏设置 android底部的线问题
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent, // 关键
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  //网页模块初始化debug等
  await FKWebView.setup();

  await FKAppInfo.init();
}

class MyApp extends StatelessWidget {
  final bool showPrivicy;
  final String appName;
  const MyApp({super.key, required this.showPrivicy, required this.appName});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    FKPrint.error('build显示');
    return ScreenUtilInit(
      ///default 360 690
      designSize: const Size(375, 667),
      //是否启用最小文本自适应，默认为 false 文字大小将在小屏幕上自动调整
      minTextAdapt: true,
      // 是否启用分屏模式，默认为 false 平板等分屏设备
      splitScreenMode: true,
      //在这里设置 useInheritedMediaQuery: true 或 false 没有实际影响
      // 因为这是第一个 ScreenUtilInit,上层没有其他 MediaQuery
      // useInheritedMediaQuery: false,
      builder: (ctx, child) {
        return _appContent(ctx);
      },
    );
  }

  Widget _appContent(BuildContext ctx) {
    FKPrint.error('_appContent显示');
    return MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) {
              return FKUserLoginStateVM();
            },
          ),
          ChangeNotifierProvider(
            create: (_) {
              return FKApiSettingVM();
            },
          ),
          ChangeNotifierProvider(
            create: (_) {
              return FKHomeSearchKeyVM()..startNetWorking();
            },
          ),
          ChangeNotifierProvider(
            create: (_) {
              return FKGlobalListSortVM()..initialize();
            },
          ),
          ChangeNotifierProvider(
            create: (_) {
              return FKPopupVM()..getAppVersionsInfo();
            },
          ),
          ChangeNotifierProvider(
            create: (_) {
              return FKNetConnectivity()..getCurrentNetStatus();
            },
          ),
          ChangeNotifierProvider(
            create: (_) {
              return FKTabBarPageVM(initIndex: 0);
            },
          ),
        ],
        child: MaterialApp(
          title: appName,
          debugShowCheckedModeBanner: false,

          theme: FkUITheme.buildThemeData(), // 抽离主题配置
          darkTheme: FkUITheme.buildDarkThemeData(), // 建议添加暗黑主题支持
          themeMode: ThemeMode.light, // 跟随系统主题

          onGenerateRoute: FKRoute.generateRoute,
          // initialRoute: FKRoutePath.tabBar,
          home: _homeWidget(ctx),

          // localizationsDelegates: _buildLocalizationsDelegates(), // 建议添加国际化支持
          // supportedLocales: const [
          //   Locale('en', 'US'),
          //   Locale('zh', 'CN'),
          // ],

          // builder: (context, child) {
          //   // 添加全局配置，如错误处理、屏幕适配等
          //   return MediaQuery(
          //     // 设置文字大小不随系统设置改变
          //     data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
          //     child: child!,
          //   );
          // },
        ));
  }

  // 国际化配置
  // List<LocalizationsDelegate> _buildLocalizationsDelegates() {
  //   return const [
  //     GlobalMaterialLocalizations.delegate,
  //     GlobalWidgetsLocalizations.delegate,
  //     GlobalCupertinoLocalizations.delegate,
  //   ];
  // }

  Widget _homeWidget(BuildContext ctx) {
    // 确保在第一帧渲染后移除启动页
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FlutterNativeSplash.remove();
      FKPrint.error('启动并移除启动图 (PostFrameCallback)');
    });

    // if (FKPlatform.isAndroid) {
    //   return FKScreenLaunchPage(
    //     nextHandle: () {
    //       return _privicyLaunchIfNeed();
    //     },
    //   );
    // }
    return _privicyLaunchIfNeed();
  }

  Widget _privicyLaunchIfNeed() {
    if (showPrivicy) {
      return const FKLaunchPrivicyPage();
    }
    return const FKTabBarPage();
  }
}
