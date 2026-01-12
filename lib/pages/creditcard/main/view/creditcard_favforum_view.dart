import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flyert/app/routes/route_utils.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/constants/fk_constant.dart';
import 'package:flyert/core/constants/fk_font.dart';
import 'package:flyert/core/constants/fk_size.dart';
import 'package:flyert/core/extensions/object_extension.dart';
import 'package:flyert/core/extensions/string_extension.dart';
import 'package:flyert/core/shared/widgets/base/base_vm.dart';
import 'package:flyert/core/wrappers/cache_image_wrapper.dart';
import 'package:flyert/pages/creditcard/main/view_model/creditcart_read_vm.dart';
import 'package:flyert/pages/forum/forum_detail/controller/forum_detail_page.dart';
import 'package:flyert/pages/forum/froum_list/controlller/forum_list_page.dart';
import 'package:flyert/pages/forum/froum_list/model/forum_model.dart';
import 'package:provider/provider.dart';
import 'dart:ui' as ui show PlaceholderAlignment;

class FKCreditcardFavForumView extends StatefulWidget {
  const FKCreditcardFavForumView({super.key});

  @override
  State<FKCreditcardFavForumView> createState() =>
      _FKCreditcardFavForumViewState();
}

class _FKCreditcardFavForumViewState extends State<FKCreditcardFavForumView> {
  final double _itemH = 70;
  late double _edge;
  late double _itemW;
  late double _spacing;

  @override
  void initState() {
    super.initState();
    final screenW = ScreenUtil().screenWidth;
    double itemW = 46;
    double edge = FKSize.commonEdge;
    double spacing = 10;

    //最大数量
    int rowCount =
        ((screenW - edge * 2 - itemW * 0.4 + spacing) / (spacing + itemW))
            .toInt();
    spacing =
        (screenW - edge * 2 - itemW * rowCount - itemW * 0.4) / (rowCount - 1);

    if (spacing > edge * 2) {
      itemW += edge * 2;
      spacing -= edge * 2;
      edge = 0;
    } else {
      itemW += spacing;
      edge -= spacing / 2;
      spacing = 0;
    }
    _itemW = itemW;
    _edge = edge;
    _spacing = spacing;
  }

  @override
  Widget build(BuildContext context) {
    return Selector<FKCreditcardReadVM, FKNetWorkingStatus>(
        builder: (ctx, status, _) {
      return _buildContentView(ctx);
    }, selector: (_, vm) {
      return vm.forumStatus;
    });
  }

  Widget _buildContentView(BuildContext context) {
    final dataList = context.read<FKCreditcardReadVM>().forumList;
    if (dataList.fkIsEmpty()) {
      return const SizedBox.shrink();
    }

    Widget view = SizedBox(
      height: _itemH,
      child: GridView.builder(
          padding: EdgeInsets.only(
              top: 0, left: _edge, bottom: 0, right: _edge + 50),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 1,
            childAspectRatio: _itemH / _itemW,
            mainAxisSpacing: _spacing,
          ),
          scrollDirection: Axis.horizontal,
          itemCount: dataList?.length,
          itemBuilder: (ctx, index) {
            return _buildItem(dataList?.elementAtOrNull(index));
          }),
    );

    view = Stack(
      children: [
        view,
        Positioned(top: 0, right: 0, child: _buildRightControl())
      ],
    );
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 6),
      child: view,
    );
  }

  Widget _buildItem(FKForumModel? model) {
    if (model == null) {
      return const SizedBox.shrink();
    }
    Widget view = Column(
      children: [
        Container(
          width: 46,
          height: 46,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(23),
            border: Border.all(color: const Color(0xFFD5DBE2), width: 1),
          ),
          child: FKCacheImageView(
            url: model.icon ?? '',
            width: 46,
            height: 46,
            borderRadius: BorderRadius.circular(23),
          ),
        ),
        const Spacer(),
        Text(
          _getShortName(model),
          style: const TextStyle(
              fontSize: 12,
              fontWeight: FkFont.normalFontWeight,
              color: FKColor.grayColor),
        )
      ],
    );
    view = GestureDetector(
      onTap: () {
        final fid = model.fid ?? 0;
        if (fid > 0) {
          FKRouteUtils.push(context, FKForumDetailPage(fid: fid));
        }
      },
      child: view,
    );
    return view;
  }

  String _getShortName(FKForumModel model) {
    if (!model.shortname.fkIsEmpty()) {
      return model.shortname ?? '';
    }
    if (!model.name.fkIsEmpty()) {
      return model.name ?? '';
    }
    return '';
  }

  Widget _buildRightControl() {
    Widget view = Container(
      decoration: const BoxDecoration(
        color: FKColor.whiteColor,
        boxShadow: [
          BoxShadow(
              color: FKColor.whiteColor, offset: Offset(-15, 0), blurRadius: 15)
        ],
      ),
      width: 30 + FKSize.commonEdge,
      height: _itemH,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
              style: const TextStyle(fontSize: 13, color: FKColor.grayColor),
              TextSpan(children: [
                const TextSpan(text: '全部\n版块\n'),
                const WidgetSpan(
                    child: SizedBox(
                  width: 7,
                )),
                WidgetSpan(
                    alignment: ui.PlaceholderAlignment.top,
                    child: Image.asset(
                      FKEXString.assetsImagePath('arrow_right', type: 'func'),
                      width: 13,
                      height: 13,
                    ))
              ]))
        ],
      ),
    );

    return GestureDetector(
      onTap: () {
        FKRouteUtils.push(
            context,
            const FKForumListPage(
              initFid: FkConstant.cardFid,
            ));
      },
      child: view,
    );
  }
}
