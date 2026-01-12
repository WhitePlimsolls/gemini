import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/constants/fk_font.dart';
import 'package:flyert/core/constants/fk_size.dart';
import 'package:flyert/core/wrappers/cache_image_wrapper.dart';
import 'package:flyert/pages/forum/froum_list/model/forum_info_model.dart';
import 'package:flyert/pages/forum/froum_list/model/forum_rank_user_model.dart';

class FKForumDetailHeaderView extends StatefulWidget {
  final FKForumInfoModel? model;
  const FKForumDetailHeaderView({super.key, this.model});

  @override
  State<FKForumDetailHeaderView> createState() =>
      _FKForumDetailHeaderViewState();
}

class _FKForumDetailHeaderViewState extends State<FKForumDetailHeaderView> {
  @override
  Widget build(BuildContext context) {
    final forumInfo = widget.model;
    if (forumInfo == null) {
      return const SizedBox.shrink();
    }

    Widget view = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(
          height: 8,
        ),
        _buildContentView(forumInfo),
        const SizedBox(
          height: 17,
        ),
        Container(
          height: 12,
          decoration: const BoxDecoration(
              color: FKColor.whiteColor,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              )),
        ),
      ],
    );
    // 8 64 29
    view = Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFDFDFE),
            Color(0xFFEEF2F6),
          ],
          stops: [0.0, 1.0], // 可选：控制颜色位置
        ),
      ),
      child: view,
    );
    return view;
  }

  Widget _buildContentView(FKForumInfoModel model) {
    final width = ScreenUtil().screenWidth;
    double height = 64;
    Widget imageView = FKCacheImageView(
      url: model.icon ?? '',
      width: height,
      height: height,
      borderRadius: BorderRadius.circular(8),
    );
    imageView = Container(
      decoration: BoxDecoration(
        color: FKColor.whiteColor,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF526072).withOpacity(0.2), // 阴影颜色及透明度
            offset: const Offset(0, 4), // 阴影偏移
            blurRadius: 10, // 模糊半径
            spreadRadius: 5, // 扩散半径
          ),
        ],
      ),
      child: imageView,
    );
    Widget view = Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        const SizedBox(
          width: FKSize.commonEdge,
        ),
        imageView,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 13),
              child: Text(
                model.name ?? '',
                style: const TextStyle(
                    fontSize: 20, fontWeight: FkFont.boldFontWeight),
              ),
            ),
            SizedBox(
              height: 30,
              width: width - height - FKSize.commonEdge,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding:
                    const EdgeInsets.only(left: 13, right: FKSize.commonEdge),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: _buildScrollList(model),
                ),
              ),
            ),
          ],
        ),
      ],
    );
    return view;
  }

  List<Widget> _buildScrollList(FKForumInfoModel model) {
    List<Widget> list = [];

    final serverUser = model.serverUser;
    if (serverUser != null) {
      var view = _buildScrollItem('官方客服：', [serverUser]);
      view = GestureDetector(
        onTap: () {},
        child: view,
      );
      list.add(view);
    }

    final topUsers = model.topUsers;
    if (topUsers != null && topUsers.isNotEmpty) {
      if (list.isNotEmpty) {
        list.add(const SizedBox(
          width: 10,
        ));
      }
      var view = _buildScrollItem('排行榜：', topUsers);
      view = GestureDetector(
        onTap: () {},
        child: view,
      );
      list.add(view);
    }
    final godUsers = model.godUsers;
    if (godUsers != null && godUsers.isNotEmpty) {
      if (list.isNotEmpty) {
        list.add(const SizedBox(
          width: 10,
        ));
      }
      var view = _buildScrollItem('大神榜：', godUsers);
      view = GestureDetector(
        onTap: () {},
        child: view,
      );
      list.add(view);
    }
    return list;
  }

  Widget _buildScrollItem(String title, List<FKForumRankUserModel> list) {
    List<Widget> views = [];

    for (var ele in list) {
      if (views.length >= 3) {
        views.add(Container(
          decoration: BoxDecoration(
            color: const Color(0xFFD8D8D8),
            borderRadius: BorderRadius.circular(6),
          ),
          width: 12,
          height: 12,
          child: const Icon(
            Icons.more_horiz, // 使用图标
            size: 12,
            color: FKColor.whiteColor,
          ),
        ));
        break;
      }
      views.add(FKCacheImageView(
        url: ele.avatar ?? '',
        width: 12,
        height: 12,
        isAvatar: true,
      ));
    }
    views.insert(
        0,
        Text(
          title,
          style: const TextStyle(
              fontSize: 13,
              fontWeight: FkFont.normalFontWeight,
              color: FKColor.grayColor),
        ));
    return SizedBox(
      height: 30,
      child: Row(
        children: views,
      ),
    );
  }
}
