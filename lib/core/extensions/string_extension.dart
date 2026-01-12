import 'package:flyert/core/constants/fk_string.dart';
import 'package:flyert/core/extensions/date_time_extension.dart';
import 'package:flyert/core/extensions/object_extension.dart';
import 'package:intl/intl.dart';

extension FKEXString on String {
  //------------ time  -------------------------
  static String formateTimeInterval(int time) {
    if (time <= 0) {
      return '刚刚';
    }
    int current = (DateTime.now().millisecondsSinceEpoch / 1000.0).toInt();

    String timeString = '';
    if (time <= current) {
      int diff = current - time;
      if (diff == 0) {
        timeString = '刚刚';
      } else if (diff < 60) {
        timeString = '$diff秒前';
      } else if (diff < 60 * 60) {
        timeString = '${diff ~/ 60}分钟前';
      } else if (diff < 60 * 60 * 24) {
        timeString = '${diff ~/ 3600}小时前';
      }
    }
    if (timeString.isEmpty) {
      final date = FKEXDateTime.fromSecondsSinceEpoch(time);
      if (date.isToday()) {
        timeString = dateFormatDate(date, formateString: 'MM-dd');
      } else if (date.isSameYear()) {
        timeString = dateFormatDate(date, formateString: 'MM-dd');
      } else {
        timeString = dateFormatDate(date);
      }
    }
    return timeString;
  }

  static String dateFormatInterval(int time,
      {String formateString = 'yyyy-MM-dd'}) {
    final date = DateTime.fromMillisecondsSinceEpoch(time * 1000);
    return dateFormatDate(date);
  }

  static String dateFormatDate(DateTime date,
      {String formateString = 'yyyy-MM-dd'}) {
    return DateFormat(formateString).format(date);
  }

  //------------  user ---------------------------
  static ({String name, String icon, int type}) flyertGroupInfo({
    required int groupid,
  }) {
    String groupName = '';
    String groupIcon = '';
    int groupType = 0;

    switch (groupid) {
      case 9:
        groupName = "无卡会员";
        groupIcon = "noCard";
        groupType = 0;
        break;
      case 10:
        groupName = "新手会员";
        groupIcon = "newCard";
        groupType = 0;
        break;
      case 11:
        groupName = "蓝卡会员";
        groupIcon = "greenCard";
        groupType = 0;
        break;
      case 12:
        groupName = "银卡会员";
        groupIcon = "silverCard";
        groupType = 0;
        break;
      case 13:
        groupName = "金卡会员";
        groupIcon = "goldenCard";
        groupType = 0;
        break;
      case 14:
        groupName = "白金会员";
        groupIcon = "whiteGold";
        groupType = 0;
        break;
      case 15:
        groupName = "钻石会员";
        groupIcon = "brick";
        groupType = 0;
        break;
      case 28:
        groupName = "蓝钻会员";
        groupIcon = "blueBrick";
        groupType = 0;
        break;
      case 32:
        groupName = "黑钻会员";
        groupIcon = "blackBrick";
        groupType = 0;
        break;
      case 18:
        groupName = "终钻会员";
        groupIcon = "ultimateBrick";
        groupType = 0;
        break;

      case 1:
        groupName = "乘务长";
        groupIcon = "captain";
        groupType = 1;
        break;
      case 2:
        groupName = "职员";
        groupIcon = "ykzy";
        groupType = 1;
        break;
      case 3:
        groupName = "空乘";
        groupIcon = "crew";
        groupType = 1;
        break;

      case 4:
        groupName = "禁止发言";
        groupIcon = "jzfy";
        groupType = 2;
        break;
      case 5:
        groupName = "禁止访问";
        groupIcon = "jzfw";
        groupType = 2;
        break;
      case 6:
        groupName = "禁止IP";
        groupIcon = "jzip";
        groupType = 2;
        break;
//        case 7:
//            groupName = "游客";
//            groupType = 2;
//            break;
//        case 8:
//            groupName = "等待验证会员";
//            groupType = 2;
//            break;
//
//        case 21:
//            groupName = "QQ游客";
//            groupIcon = "";
//            groupType = 3;
//            break;
      case 37:
        groupName = "官方客服";
        groupIcon = "service";
        groupType = 3;
        break;
      case 42:
        groupName = "认证航空公司";
        groupIcon = "rzhkgs";
        groupType = 3;
        break;
      case 48:
        groupName = "浦发钻石会员";
        groupIcon = "pfzshy";
        groupType = 3;
        break;

      case 51:
        groupName = "旅行家";
        groupIcon = "vip_1";
        groupType = 4;
        break;
      case 52:
        groupName = "鉴赏家";
        groupIcon = "vip_2";
        groupType = 4;
        break;
      case 53:
        groupName = "艺术家";
        groupIcon = "vip_3";
        groupType = 4;
        break;

      default:
        break;
    }
    return (name: groupName, icon: groupIcon, type: groupType);
  }

  static String vipImagePath({
    required int vipid,
    bool full = false,
    bool webload = false,
  }) {
    if (vipid == 0) {
      return '';
    }
    if (vipid > 50) {
      vipid -= 50;
    }
    String icon = 'vip_$vipid';
    if (full) {
      icon = '${icon}_full';
    }
    String path = 'img/vip_icon/$icon.png';
    if (!webload) {
      path = 'assets/web/$path';
    }
    return path;
  }

  static String vipName({required int vipid}) {
    if (vipid == 0) {
      return '';
    }
    if (vipid > 50) {
      vipid -= 50;
    }
    if (vipid == 1) {
      return "旅行家";
    }
    if (vipid == 2) {
      return "鉴赏家";
    }
    if (vipid == 3) {
      return "艺术家";
    }
    if (vipid == 4) {
      return "领航者";
    }
    return "艺术家";
  }

  static String formateAvatarUrl({required int uid}) {
    if (uid == 0) {
      return '';
    }
    final uidStr = '$uid';
    final length = 9 - uidStr.length;

    String result = '';
    for (int i = 0; i < length; i++) {
      result = '${result}0';
    }
    result = '$result$uid';

    final str1 = result.substring(0, 3);
    final str2 = result.substring(3, 5);
    final str3 = result.substring(5, 7);
    final str4 = result.substring(7, 9);
    return 'https://${FKConString.upyunHost}/avatar/$str1/$str2/$str3/${str4}_avatar_middle.jpg';
  }

  ///----------------   path -----------------------------
  static String? getImageUrlWithObj({dynamic obj, String? suffix}) {
    String image = '';
    if (obj is String) {
      image = obj;
    } else if (obj is Map<String, dynamic>) {
      final dic = obj;
      var tmp = dic.fkSafeString('imageurl');
      if (tmp.fkIsEmpty()) {
        tmp = dic.fkSafeString('filename');
      }
      if (tmp.fkIsEmpty()) {
        tmp = dic.fkSafeString('kimageurl');
      }
      if (tmp.fkIsEmpty()) {
        tmp = dic.fkSafeString('pic');
      }
      if (tmp != null && tmp.isNotEmpty) {
        image = tmp;
      }
    }
    if (image.isNotEmpty) {
      if (!image.fkIsURLLink()) {
        image = FKEXString.fixImageUrlIfNeed(image);
      }
    }

    if (image.fkIsURLLink()) {
      if (suffix.fkIsNotEmpty()) {
        image = suffixImageUrl(image, suffix: suffix);
      }
      return image;
    }
    return null;
  }

  static String fixImageUrlIfNeed(String? image) {
    if (image == null || image.isEmpty) {
      return '';
    }

    if (image.startsWith('http')) {
      return image;
    }
    if (image.contains('/') == false) {
      return image;
    }
    if (image.contains('myqcloud.com')) {
      if (image.startsWith('//')) {
        return 'http:$image';
      }
      return image;
    }
    if (image.startsWith('/forum/')) {
      return 'https://${FKConString.upyunHost}$image';
    }
    if (!image.startsWith('/')) {
      return 'https://${FKConString.upyunHost}/forum/$image';
    }
    return 'https://${FKConString.upyunHost}/forum$image';
  }

  static String kImageUrl(
    String? url,
  ) {
    return suffixImageUrl(url, suffix: '!k');
  }

  static String sImageUrl(
    String? url,
  ) {
    return suffixImageUrl(url, suffix: '!s');
  }

  static String suffixImageUrl(String? url, {String? suffix}) {
    if (url is String) {
      if (url.contains(FKConString.upyunHost)) {
        if (url.contains('!')) {
          final real = url.split('!').first;
          return '$real${suffix ?? ''}';
        } else {
          return '$url${suffix ?? ''}';
        }
      }
    }
    return url ?? '';
  }

  static String assetsImagePath(String name, {String? type}) {
    String iconName = name;
    if (!iconName.contains('.')) {
      iconName = '$iconName.png';
    }
    return '$assetsImageBasePath${type != null ? '$type/' : ''}$iconName';
  }

  static const String assetsImageBasePath = 'assets/images/';
  bool get fkIsAssetPath {
    return startsWith(assetsImageBasePath);
  }

  bool get fkAssetImageCanChangeColor {
    return fkIsAssetPath && (fkLastComponent.startsWith('ori_') == false);
  }

  String fkAssetImagePath({String? subPath}) {
    if (subPath == null || subPath.isEmpty) {
      return assetsImageBasePath.fkAppendPath(this);
    }
    return assetsImageBasePath.fkAppendPath(subPath).fkAppendPath(this);
  }

  /// 获取路径的最后一个组件
  String get fkLastComponent {
    final index = lastIndexOf('/');
    return index >= 0 ? substring(index + 1) : this;
  }

  /// 获取文件扩展名 .png
  String get fkExtension {
    final index = lastIndexOf('.');
    return index >= 0 ? substring(index) : '';
  }

  /// 获取不带扩展名的文件名
  String get fkNameWithoutExtension {
    final fileName = fkLastComponent;
    final dotIndex = fileName.lastIndexOf('.');
    return dotIndex >= 0 ? fileName.substring(0, dotIndex) : fileName;
  }

  /// 获取父路径
  String get fkParentPath {
    final index = lastIndexOf('/');
    return index >= 0 ? substring(0, index) : '';
  }

  /// 添加路径组件
  String fkAppendPath(String component) {
    var appen = component.fkRemoveLeadingSlash();
    return endsWith('/') ? '$this$appen' : '$this/$appen';
  }

  /// 移除开头的斜杠
  String fkRemoveLeadingSlash() {
    return startsWith('/') ? substring(1) : this;
  }

  /// 移除结尾的斜杠
  String flRemoveTrailingSlash() {
    return endsWith('/') ? substring(0, length - 1) : this;
  }
}
