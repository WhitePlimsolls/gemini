import 'package:flutter/material.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/constants/fk_font.dart';
import 'package:flyert/core/constants/fk_size.dart';
import 'package:flyert/core/extensions/string_extension.dart';
import 'package:flyert/core/shared/widgets/extensions/widget_border_extension.dart';
import 'package:flyert/pages/search/main/vm/main_search_vm.dart';
import 'package:flyert/pages/search/main/vm/search_history_vm.dart';
import 'package:provider/provider.dart';

class FKSearchHistoryListView extends StatelessWidget {
  const FKSearchHistoryListView({super.key});

  @override
  Widget build(BuildContext context) {
    return Selector<FKSearchHistoryVM, List<String>?>(builder: (ctx, list, _) {
      if (list == null || list.isEmpty) {
        return const SizedBox.shrink();
      }
      return _buildForContentView(list, ctx);
    }, selector: (ctx, vm) {
      return vm.historyList;
    });
  }

  Widget _buildForContentView(List<String> list, BuildContext ctx) {
    List<Widget> subViews = [];
    for (var ele in list) {
      Widget subView = Container(
        decoration: BoxDecoration(
            color: FKColor.grayForeBgColor,
            borderRadius: BorderRadius.circular(3)),
        padding:
            const EdgeInsets.only(left: 12, right: 12, top: 10, bottom: 10),
        child: Text(
          ele,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: FKColor.blackColor,
            fontSize: 14,
            fontWeight: FkFont.normalFontWeight,
          ),
        ),
      );
      subView = GestureDetector(
        onTap: () {
          final vm = ctx.read<FKMainSearchVM>();
          final hisVM = ctx.read<FKSearchHistoryVM>();
          hisVM.insertHistData(ele);
          vm.getSearchResult(ele);
        },
        child: subView,
      );
      subViews.add(subView);
    }
    final collection = Wrap(
      alignment: WrapAlignment.start, // 对齐方式
      spacing: 10.0, // 水平间距
      runSpacing: 10.0, // 垂直间距（行间距）
      children: subViews,
    );
    Widget view = Padding(
      padding: const EdgeInsets.only(
        left: FKSize.commonEdge,
        right: FKSize.commonEdge,
        bottom: 14,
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
              '历史搜索',
              style: TextStyle(
                fontSize: 14,
                color: FKColor.grayColor,
                fontWeight: FkFont.normalFontWeight,
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: () {
                final vm = ctx.read<FKSearchHistoryVM>();
                vm.deleteHistData();
              },
              child: SizedBox(
                width: 48,
                height: 17 + 14 + 17,
                child: Center(
                  child: Image.asset(
                    FKEXString.assetsImagePath('func_delete.png', type: 'func'),
                    width: 16,
                    height: 16,
                  ),
                ),
              ),
            )
          ],
        ),
        view,
      ],
    );
    return view;
  }
}
