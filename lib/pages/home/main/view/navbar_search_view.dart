import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flyert/app/routes/route_utils.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/constants/fk_font.dart';
import 'package:flyert/core/constants/fk_size.dart';
import 'package:flyert/core/shared/widgets/base/base_vm.dart';

import 'package:flyert/pages/home/main/view_model/home_search_key_vm.dart';
import 'package:flyert/pages/search/main/controller/main_search_page.dart';
import 'package:provider/provider.dart';

class FKHomeNavBarSearchView extends StatefulWidget {
  const FKHomeNavBarSearchView({super.key});

  @override
  State<FKHomeNavBarSearchView> createState() => _FKHomeNavBarSearchViewState();
}

class _FKHomeNavBarSearchViewState extends State<FKHomeNavBarSearchView> {
  int currentIndex = 0;
  final String defaultStr = '请输入关键字';

  @override
  Widget build(BuildContext context) {
    final width = ScreenUtil().screenWidth - FKSize.commonEdge * 2;

    Widget view = GestureDetector(
      onTap: () {
        var vm = context.read<FKHomeSearchKeyVM>();
        final model = vm.keywordList?.elementAtOrNull(currentIndex);
        FKRouteUtils.push(
            context,
            FKMainSearchPage(
              model: model,
            ));
      },
      child: SizedBox(
        width: width,
        height: FKSize.navigationBarHeight,
        child: Center(
          child: Container(
            decoration: BoxDecoration(
                color: FKColor.grayForeBgColor,
                borderRadius: BorderRadius.circular(15)),
            width: width,
            height: 30,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                const SizedBox(
                  width: 15,
                ),
                Image.asset(
                  'assets/images/func/nav_search.png',
                  width: 18,
                  height: 18,
                  color: FKColor.grayColor,
                ),
                const SizedBox(
                  width: 2,
                ),
                Expanded(
                    child: Consumer<FKHomeSearchKeyVM>(builder: (_, vm, __) {
                  if (vm.status != FKNetWorkingStatus.successValid) {
                    return Text(
                      defaultStr,
                      style: const TextStyle(
                          color: FKColor.grayColor,
                          fontSize: 12,
                          fontWeight: FontWeight.normal),
                    );
                  }
                  return CarouselSlider.builder(
                    itemCount: vm.keywordList?.length ?? 0,
                    itemBuilder:
                        (BuildContext context, int index, int realIndex) {
                      return Text(
                        vm.keywordList?[index].displaytitle ?? defaultStr,
                        style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FkFont.normalFontWeight,
                            color: FKColor.grayColor),
                      );
                    },
                    options: CarouselOptions(
                      scrollDirection: Axis.vertical,
                      autoPlay: true,
                      autoPlayInterval: const Duration(seconds: 5),
                      autoPlayAnimationDuration:
                          const Duration(milliseconds: 300),
                      scrollPhysics: const NeverScrollableScrollPhysics(),
                      onPageChanged: (index, reason) {
                        currentIndex = index;
                      },
                    ),
                  );
                })),
                const SizedBox(
                  width: 15,
                )
              ],
            ),
          ),
        ),
      ),
    );
    return view;
  }
}
