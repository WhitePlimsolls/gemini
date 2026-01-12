import 'package:flutter/material.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/constants/fk_font.dart';
import 'package:flyert/core/constants/fk_size.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/custom_navigation_bar.dart';

class FKBusinessPage extends StatefulWidget {
  const FKBusinessPage({super.key});

  @override
  State<FKBusinessPage> createState() => _FKBusinessPageState();
}

class _FKBusinessPageState extends State<FKBusinessPage> {
  late List<String> list;
  @override
  void initState() {
    super.initState();
    list = [
      '商务合作请联系：',
      '联系人：陈女士',
      '电话： +86-21-61101368',
      'E-mail：BD@flyertea.com',
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FKColor.whiteColor,
      appBar: const FKNavigationBar(
        title: Text('商务合作'),
      ),
      body: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        itemBuilder: (ctx, index) {
          return _itemForIndex(ctx, index);
        },
        itemCount: list.length,
      ),
    );
  }

  Widget _itemForIndex(BuildContext ctx, int index) {
    final str = list.elementAtOrNull(index);
    Widget view = Text(
      str ?? '',
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FkFont.normalFontWeight,
        color: FKColor.blackColor,
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(
          left: FKSize.commonEdge, top: 2, bottom: 2, right: FKSize.commonEdge),
      child: view,
    );
  }
}
