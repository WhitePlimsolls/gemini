import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/constants/fk_font.dart';
import 'package:flyert/core/constants/fk_size.dart';
import 'package:flyert/core/extensions/string_extension.dart';
import 'package:flyert/core/shared/widgets/extensions/widget_border_extension.dart';
import 'package:flyert/core/vendor/debug_print.dart';
import 'package:flyert/pages/home/main/model/search_key_model.dart';
import 'package:flyert/pages/search/main/controller/main_search_page.dart';
import 'package:flyert/pages/search/main/vm/main_search_vm.dart';
import 'package:flyert/pages/search/main/vm/search_history_vm.dart';
import 'package:provider/provider.dart';

class FKSearchHistoryHotView extends StatelessWidget {
  const FKSearchHistoryHotView({super.key});

  @override
  Widget build(BuildContext context) {
    return Selector<FKSearchHistoryVM, List<FKHomeSearchKeyModel>?>(
        builder: (ctx, list, _) {
      if (list == null || list.isEmpty) {
        return const SizedBox.shrink();
      }
      return _buildForContentView(list, ctx);
    }, selector: (ctx, vm) {
      return vm.recommendList;
    });
  }

  Widget _buildForContentView(
      List<FKHomeSearchKeyModel> list, BuildContext ctx) {
    List<Widget> subViews = [];
    final width = ScreenUtil().screenWidth / 2 - FKSize.commonEdge;
    for (var index = 0; index < list.length; index++) {
      var ele = list[index];
      subViews.add(_buildForItem(ele, width, index, ctx));
    }

    final collection = Wrap(
      alignment: WrapAlignment.start, // 对齐方式
      spacing: 0.0, // 水平间距
      runSpacing: 0.0, // 垂直间距（行间距）
      children: subViews,
    );
    Widget view = Padding(
      padding: const EdgeInsets.only(
        left: FKSize.commonEdge,
        right: FKSize.commonEdge,
        bottom: 10,
      ),
      child: collection,
    );
    view = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const SizedBox(
              width: FKSize.commonEdge,
            ),
            const Text(
              '热门搜索',
              style: TextStyle(
                fontSize: 14,
                color: FKColor.grayColor,
                fontWeight: FkFont.normalFontWeight,
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: () {},
              child: const SizedBox(
                width: 48,
                height: 17 + 14 + 17,
                // child: Center(
                //   child: Image.asset(
                //     FKEXString.assetsImagePath('func_delete.png', type: 'func'),
                //     width: 16,
                //     height: 16,
                //   ),
                // ),
              ),
            )
          ],
        ),
        view,
      ],
    );
    return view;
  }

  Widget _buildForItem(
      FKHomeSearchKeyModel model, double width, int index, BuildContext ctx) {
    const double margin = 6;
    const double indexW = 16;
    const double textM = 9;
    final textWidth = width - margin - indexW - textM;
    Widget view = SizedBox(
      width: textWidth,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            model.displaytitle ?? '',
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 15,
              color: FKColor.blackColor,
              fontWeight: FkFont.normalFontWeight,
            ),
          ),
          Text(
            model.displaydesc ?? '',
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              color: FKColor.grayColor,
              fontWeight: FkFont.normalFontWeight,
            ),
          ),
        ],
      ),
    );

    Widget indexText = Container(
      width: indexW,
      height: indexW,
      decoration: BoxDecoration(
        color: FKColor.orangeColor,
        borderRadius: BorderRadius.circular(2),
      ),
      child: Center(
        child: Text(
          '${index + 1}',
          overflow: TextOverflow.clip,
          style: const TextStyle(
            fontSize: 12,
            color: FKColor.whiteColor,
            fontWeight: FkFont.normalFontWeight,
          ),
        ),
      ),
    );
    indexText = Column(
      children: [
        const SizedBox(
          height: 2.5,
        ),
        indexText
      ],
    );
    List<Widget> rows = [
      indexText,
      const SizedBox(
        width: textM,
      ),
      view,
    ];
    if (index % 2 == 0) {
      //左侧
      rows.add(const SizedBox(
        width: margin,
      ));
    } else {
      rows.insert(
        0,
        const SizedBox(
          width: margin,
        ),
      );
    }
    view = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: rows,
    );
    view = Container(
      padding: const EdgeInsets.only(top: 10),
      width: width,
      height: 54,
      child: view,
    );
    view = GestureDetector(
      onTap: () {
        onSelectedSearchModel(model, ctx);
      },
      child: view,
    );
    return view;
  }
}
