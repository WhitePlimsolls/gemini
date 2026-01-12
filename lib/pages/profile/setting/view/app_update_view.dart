import 'package:flutter/material.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/constants/fk_font.dart';
import 'package:flyert/core/constants/fk_size.dart';
import 'package:flyert/core/extensions/string_extension.dart';
import 'package:flyert/core/shared/model/app_version_info.dart';
import 'package:flyert/core/shared/widgets/extensions/widget_border_extension.dart';
import 'package:flyert/core/wrappers/connectivity.dart';
import 'package:provider/provider.dart';

class FKAppUpdateView extends StatelessWidget {
  final FKAppVersionInfo model;
  final Function(FKAppVersionInfo model, bool close)? onTap;
  const FKAppUpdateView({super.key, required this.model, this.onTap});

  void _action(bool close) {
    onTap?.call(model, close);
  }

  @override
  Widget build(BuildContext context) {
    Widget view = _buildUpdateContent(context, model);
    // view = Scaffold(
    //   backgroundColor: Colors.transparent,
    //   body: GestureDetector(
    //     onTap: () {
    //       if (model.forceupdate ?? false) {
    //         return;
    //       }
    //       _action(true);
    //     },
    //     child: Container(
    //       color: Colors.black.withOpacity(0.6),
    //       child: Center(
    //         child: view,
    //       ),
    //     ),
    //   ),
    // );
    view = Scaffold(
      backgroundColor: Colors.black.withOpacity(0.6),
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (model.forceupdate ?? false) {
            return;
          }
          _action(true);
        },
        child: Center(
          child: view,
        ),
      ),
    );
    return view;
  }

  Widget _buildUpdateContent(BuildContext ctx, FKAppVersionInfo model) {
    Widget view = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(
          height: 35,
        ),
        GestureDetector(
          onTap: () {},
          child: Container(
            decoration: BoxDecoration(
              color: FKColor.whiteColor,
              borderRadius: BorderRadius.circular(8),
            ),
            width: 303,
            child: Column(
              children: [
                const SizedBox(
                  height: 61,
                ),
                Text.rich(TextSpan(children: [
                  WidgetSpan(
                      alignment: PlaceholderAlignment.top,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 1, right: 5),
                        child: Selector<FKNetConnectivity, FKNetStatus>(
                          builder: (ctx, status, _) {
                            final img = status == FKNetStatus.wifi
                                ? 'wifi.png'
                                : 'wifi-off.png';
                            final path =
                                FKEXString.assetsImagePath(img, type: 'other');
                            return Image.asset(
                              path,
                              height: 14,
                            );
                          },
                          selector: (ctx, vm) {
                            return vm.netStatus;
                          },
                        ),
                      )),
                  TextSpan(
                      text: model.title ?? '',
                      style: const TextStyle(
                        color: FKColor.blackColor,
                        fontSize: 18,
                        fontWeight: FkFont.boldFontWeight,
                      ))
                ])),
                const SizedBox(
                  height: 9,
                ),
                const Text(
                  '  99%的飞客已更新，就等您哟！',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FkFont.normalFontWeight,
                    color: Color.fromRGBO(93, 144, 211, 1),
                  ),
                ),
                const SizedBox(
                  height: 5,
                ),
                Container(
                  constraints: const BoxConstraints(
                    maxHeight: 150,
                  ),
                  padding: const EdgeInsets.only(
                      top: 5,
                      left: FKSize.commonEdge,
                      right: FKSize.commonEdge,
                      bottom: 10),
                  child: SingleChildScrollView(
                    child: Text(
                      model.updates ?? '',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FkFont.normalFontWeight,
                        color: FKColor.blackColor,
                      ),
                    ),
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                GestureDetector(
                  onTap: () async {
                    _action(false);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft, // 渐变起点
                        end: Alignment.bottomRight, // 渐变终点
                        colors: [
                          Color.fromRGBO(0, 153, 248, 1),
                          Color.fromRGBO(0, 96, 238, 1),
                        ], // 渐变色列表
                      ),
                    ),
                    width: 200,
                    height: 44,
                    child: const Center(
                      child: Text(
                        '立即更新',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FkFont.normalFontWeight,
                          color: FKColor.whiteColor,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(
                  height: 20,
                ),
              ],
            ),
          ),
        )
      ],
    );
    List<Widget> stacks = [
      view,
      Positioned(
        left: 0,
        right: 0,
        child: IgnorePointer(
          child: Image.asset(
            FKEXString.assetsImagePath('update_rocket.png', type: 'other'),
            width: 129,
            height: 96,
          ),
        ),
      ),
    ];
    if ((model.forceupdate ?? false) == false) {
      stacks.add(Positioned(
          top: 0,
          right: 0,
          child: Image.asset(
            FKEXString.assetsImagePath('update_close.png', type: 'func'),
            width: 24,
            height: 24,
          )));
    }
    return Stack(
      children: stacks,
    );
  }
}
