import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flyert/app/routes/route_utils.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/constants/fk_constant.dart';
import 'package:flyert/core/constants/fk_font.dart';
import 'package:flyert/core/constants/fk_size.dart';
import 'package:flyert/core/extensions/string_extension.dart';
import 'package:flyert/pages/forum/froum_list/controlller/forum_list_page.dart';

class FKAirportForumView extends StatefulWidget {
  const FKAirportForumView({super.key});

  @override
  State<FKAirportForumView> createState() => _FKAirportForumViewState();
}

class _FKAirportForumViewState extends State<FKAirportForumView> {
  @override
  Widget build(BuildContext context) {
    return _buildForNoShowList();
  }

  Widget _buildForNoShowList() {
    const margin = 11.0;
    final width =
        (ScreenUtil().screenWidth - margin - FKSize.commonEdge * 2) / 2;
    const height = 68.0;
    Widget view = Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildNoShowChildView(
          width,
          height,
          true,
        ),
        _buildNoShowChildView(
          width,
          height,
          false,
        )
      ],
    );
    view = Padding(
      padding: const EdgeInsets.only(
          top: 10,
          bottom: 6,
          left: FKSize.commonEdge,
          right: FKSize.commonEdge),
      child: view,
    );
    return view;
  }

  Widget _buildNoShowChildView(double width, double height, bool isHotel) {
    String title = '酒店版块';
    String des = '酒店会员专区';
    String img = 'forum_hotel';
    if (!isHotel) {
      title = '航空版块';
      des = '航司会员专区';
      img = 'forum_fly';
    }
    Widget view = Container(
      decoration: BoxDecoration(
        color: FKColor.whiteColor,
        borderRadius: BorderRadius.circular(4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.11),
            offset: const Offset(0, 4),
            blurRadius: 4,
          )
        ],
      ),
      width: width,
      height: height,
      padding: const EdgeInsets.only(left: 12, top: 8, right: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            style: const TextStyle(
                fontSize: 17,
                fontWeight: FkFont.boldFontWeight,
                fontFamily: FkFont.pingFangTCRegular,
                color: FKColor.blackColor),
          ),
          const SizedBox(
            height: 3,
          ),
          Text(
            des,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FkFont.normalFontWeight,
                color: FKColor.grayColor),
          )
        ],
      ),
    );

    view = Stack(
      children: [
        view,
        Positioned(
            right: 0,
            bottom: 0,
            child: Image.asset(
              FKEXString.assetsImagePath(img, type: 'forum'),
              width: 49,
              height: 51,
            )),
      ],
    );
    view = GestureDetector(
      onTap: () {
        if (isHotel) {
          FKRouteUtils.push(
              context,
              const FKForumListPage(
                initFid: FkConstant.hotelFid,
              ));
        } else {
          FKRouteUtils.push(
              context,
              const FKForumListPage(
                initFid: FkConstant.airportFid,
              ));
        }
      },
      child: view,
    );
    return view;
  }
}
