import 'package:flutter/material.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/constants/fk_font.dart';
import 'package:flyert/core/constants/fk_size.dart';
import 'package:flyert/core/shared/widgets/base/base_vm.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/network_loading_view.dart';
import 'package:flyert/pages/search/main/vm/main_search_vm.dart';
import 'package:flyert/pages/search/main/vm/search_history_vm.dart';
import 'package:provider/provider.dart';

class FKSearchAssociationView extends StatefulWidget {
  const FKSearchAssociationView({super.key});

  @override
  State<FKSearchAssociationView> createState() =>
      _FKSearchAssociationViewState();
}

class _FKSearchAssociationViewState extends State<FKSearchAssociationView> {
  @override
  Widget build(BuildContext context) {
    return Selector<FKMainSearchVM, FKNetWorkingStatus>(
        builder: (ctx, status, _) {
      if (status == FKNetWorkingStatus.loading) {
        return FKNetworkingLoadingView(status);
      }
      if (status == FKNetWorkingStatus.successValid) {
        return _buildForList(ctx);
      }
      return Container();
    }, selector: (_, vm) {
      return vm.assStatus;
    });
  }

  Widget _buildForList(BuildContext ctx) {
    final vm = ctx.read<FKMainSearchVM>();
    final list = vm.assList;
    if (list == null || list.isEmpty) {
      return Container();
    }

    Widget view = ListView.builder(
      physics:
          const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemBuilder: (ctx, index) {
        return _buildItem(vm, list.elementAtOrNull(index), ctx);
      },
      itemCount: list.length + 1,
    );
    return view;
  }

  Widget _buildItem(FKMainSearchVM vm, String? ass, BuildContext ctx) {
    Decoration? decoration;
    Widget view;
    if (ass == null) {
      decoration = const BoxDecoration(
          border: Border(
        top: BorderSide(color: FKColor.graySeperatorColor, width: 0.5),
        bottom: BorderSide(color: FKColor.graySeperatorColor, width: 0.5),
      ));
      view = Center(
        child: Text(
          '查看 “${vm.assKey}” 的搜索结果',
          style: const TextStyle(
              fontSize: 14,
              color: FKColor.blueColor,
              fontWeight: FkFont.normalFontWeight),
        ),
      );
    } else {
      List<TextSpan> spans = [];
      final assKey = vm.assKey;
      int index = ass.indexOf(assKey);
      if (index == -1) {
        spans.add(TextSpan(text: ass));
      } else {
        final prefix = ass.substring(0, index);
        final suffix = ass.substring(index + assKey.length);
        spans.add(TextSpan(text: prefix));
        spans.add(TextSpan(
          text: assKey,
          style: const TextStyle(color: FKColor.orangeColor),
        ));
        spans.add(TextSpan(text: suffix));
      }
      view = RichText(
          text: TextSpan(
              style: const TextStyle(
                  fontSize: 14,
                  color: FKColor.blackColor,
                  fontWeight: FkFont.normalFontWeight),
              children: spans));
      view = Align(
        alignment: Alignment.centerLeft,
        child: Padding(
          padding: const EdgeInsets.only(
              left: FKSize.commonEdge, right: FKSize.commonEdge),
          child: view,
        ),
      );
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        final str = ass ?? vm.assKey;
        final hisVM = ctx.read<FKSearchHistoryVM>();
        hisVM.insertHistData(str);
        vm.getSearchResult(str);
      },
      child: Container(
        decoration: decoration,
        height: 48,
        child: view,
      ),
    );
  }
}
