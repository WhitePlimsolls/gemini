import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flyert/app/routes/route_utils.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/constants/fk_font.dart';
import 'package:flyert/core/constants/fk_size.dart';
import 'package:flyert/core/shared/model/thread_model.dart';
import 'package:flyert/core/extensions/object_extension.dart';
import 'package:flyert/core/extensions/string_extension.dart';
import 'package:flyert/core/wrappers/cache_image_wrapper.dart';
import 'package:flyert/pages/airport_hotel/main/view_model/global_list_sort_vm.dart';
import 'dart:ui' as ui show PlaceholderAlignment;
import 'package:flyert/pages/detail/thread_article/controller/thread_detail_page.dart';

Widget fkCommonListCell(
    FKThreadModel? model, BuildContext ctx, FKListSortType sortType) {
  return _buildCell(model, ctx, sortType);
}

Widget _buildCell(
    FKThreadModel? model, BuildContext ctx, FKListSortType sortType) {
  if (model == null) {
    return const SizedBox.shrink();
  }
  Widget top = Row(
    children: [
      FKCacheImageView(
        url: model.avatar ?? '',
        isAvatar: true,
        width: 24,
        height: 24,
      ),
      const SizedBox(
        width: 10,
      ),
      Text(
        model.author ?? '',
        style: const TextStyle(
            fontSize: 12,
            fontWeight: FkFont.boldFontWeight,
            color: FKColor.grayColor),
      ),
      const SizedBox(
        width: 10,
      ),
      Text(
        _threadTimeString(model, sortType),
        style: const TextStyle(
            fontSize: 12,
            fontWeight: FkFont.normalFontWeight,
            color: Color(0xFFB9BFC4)),
      )
    ],
  );

  Widget subject = Text(
    model.subject ?? '',
    style: const TextStyle(
        fontSize: 16,
        color: FKColor.blackColor,
        fontWeight: FkFont.normalFontWeight),
  );

  Widget image = _buildImage(model);

  Widget bottom = _buildBottom(model);
  List<Widget> list = [
    top,
    const SizedBox(
      height: 3,
    ),
    Padding(
      padding: const EdgeInsets.only(left: 34),
      child: subject,
    ),
  ];
  if (!model.attachments.fkIsEmpty()) {
    list.add(const SizedBox(
      height: 10,
    ));
    list.add(Padding(
      padding: const EdgeInsets.only(left: 34),
      child: image,
    ));
  }
  list.add(const SizedBox(
    height: 10,
  ));
  list.add(Padding(
    padding: const EdgeInsets.only(left: 34),
    child: bottom,
  ));

  Widget view = Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: list,
  );
  view = Container(
    color: FKColor.whiteColor,
    padding: const EdgeInsets.only(
        top: 14, bottom: 14, left: FKSize.commonEdge, right: FKSize.commonEdge),
    child: view,
  );

  view = GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: () {
      FKRouteUtils.push(ctx, FKThreadDetailPage(tid: model.tid ?? 0));
    },
    child: view,
  );
  return view;
}

String _threadTimeString(FKThreadModel model, FKListSortType type) {
  if (type == FKListSortType.post) {
    if (model.postTimeString.fkIsEmpty()) {
      final time = FKEXString.formateTimeInterval(model.dbdateline ?? 0);
      model.postTimeString = '$time发表';
    }
    return model.postTimeString ?? '';
  }

  if (model.replyTimeString.fkIsEmpty()) {
    final time = FKEXString.formateTimeInterval(model.dblastpost ?? 0);
    model.replyTimeString = '$time回复';
  }
  return model.replyTimeString ?? '';
}

Widget _buildImage(FKThreadModel model) {
  final attachNum = model.attachments?.length ?? 0;

  if (attachNum < 1) {
    return const SizedBox.shrink();
  }
  final width = ScreenUtil().screenWidth - 34 - FKSize.commonEdge * 2;
  const picMargin = 6;
  const itemCount = 3;
  final itemW = (width - picMargin * (itemCount - 1)) / itemCount;
  final itemH = itemW * 3 / 4;
  if (attachNum == 1) {
    final url = FKEXString.kImageUrl(model.attachments?.first.imageurl);
    return FKCacheImageView(
      url: url,
      width: itemW * 2,
      minHeight: itemH,
      maxHeight: itemW * 2 * 4 / 3,
    );
  }

  List<Widget> list = [];
  for (var element in model.attachments!) {
    final url = FKEXString.sImageUrl(element.imageurl);
    final view = FKCacheImageView(
      url: url,
      width: itemW,
      height: itemH,
    );
    list.add(view);
  }
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: list,
  );
}

Widget _buildBottom(FKThreadModel model) {
  Widget left = Text(
    model.forumname ?? '',
    style: const TextStyle(
        fontSize: 12,
        fontWeight: FkFont.normalFontWeight,
        color: Color(0xFFB9BFC4)),
  );
  Widget right = fkCommentFlowerView(
    replies: model.replies,
    flower: model.flowers,
  );

  return Row(
    children: [
      left,
      const Spacer(),
      right,
    ],
  );
}

Widget fkCommentFlowerView({int? replies, int? flower}) {
  List<InlineSpan> rightList = [];
  if (replies != null && replies > 0) {
    rightList.add(WidgetSpan(
        alignment: ui.PlaceholderAlignment.middle,
        child: Padding(
          padding: const EdgeInsets.only(right: 3),
          child: Image.asset(
            FKEXString.assetsImagePath('forum_comment', type: 'forum'),
            width: 14,
            height: 14,
          ),
        )));
    rightList.add(TextSpan(text: '$replies'));
  }
  if (flower != null && flower > 0) {
    if (rightList.isNotEmpty) {
      rightList.add(const WidgetSpan(
          child: SizedBox(
        width: 10,
      )));
    }

    rightList.add(WidgetSpan(
        alignment: ui.PlaceholderAlignment.middle,
        child: Padding(
          padding: const EdgeInsets.only(right: 3),
          child: Image.asset(
            FKEXString.assetsImagePath('forum_flower', type: 'forum'),
            width: 14,
            height: 14,
          ),
        )));
    rightList.add(TextSpan(text: '$flower'));
  }
  return Text.rich(
    TextSpan(children: rightList),
    style: const TextStyle(
        fontSize: 13,
        fontWeight: FkFont.normalFontWeight,
        color: FKColor.grayColor),
  );
}
