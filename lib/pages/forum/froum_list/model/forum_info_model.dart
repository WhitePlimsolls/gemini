import 'package:flyert/core/shared/model/thread_model.dart';
import 'package:flyert/core/extensions/object_extension.dart';
import 'package:flyert/pages/forum/forum_detail/model/forum_type_model.dart';
import 'package:flyert/pages/forum/froum_list/model/forum_rank_user_model.dart';

class FKForumInfoModel {
  int? fid;
  int? parentFid;
  int? hid;
  String? icon;
  String? name;

  bool? isMainForum;
  bool? hasMustTab;
  //扩展 1报告  2优惠  3攻略
  List<dynamic>? extend;
  bool? isFav;

  FKForumRankUserModel? serverUser;
  String? ffpcall;
  String? ffpbuypointsurl;
  List<FKForumRankUserModel>? topUsers;
  List<FKForumRankUserModel>? godUsers;

  List<String>? subTitles;
  List<FKForumTypeModel>? subTypes;

  List<FKThreadModel>? topthreads;
  List<FKThreadModel>? newtopthreads;
  List<FKThreadModel>? annlist;

  FKForumInfoModel();

  factory FKForumInfoModel.fromJson(Map<String, dynamic> json) {
    final model = FKForumInfoModel();
    final f = json.fkSafeMap('f');
    if (f is Map<String, dynamic>) {
      model._updateForumInfo(f);
    }
    final getdisplaytab = json.fkSafeMap('getdisplaytab');
    if (getdisplaytab is Map<String, dynamic>) {
      model._updateForumConfig(getdisplaytab);
    }

    //list
    final topthreads = json.fkSafeList('topthreads');
    if (topthreads != null) {
      List<FKThreadModel> list = [];
      for (var ele in topthreads) {
        if (ele is Map<String, dynamic>) {
          final thread = FKThreadModel.fromJson(ele);
          thread.isTop = true;
          list.add(thread);
        }
      }
      model.topthreads = list;
    }
    model.newtopthreads =
        FKThreadModel.fromList(json.fkSafeList('newtopthreads'));
    model.annlist = FKThreadModel.fromList(json.fkSafeList('annlist'));

    return model;
  }

  void _updateForumInfo(Map<String, dynamic> json) {
    fid = json.fkSafeInt('fid');
    parentFid = json.fkSafeInt('parentfid');
    hid = json.fkSafeInt('hid');
    icon = json.fkSafeString('icon');
    name = json.fkSafeString('name');

    final topusers = json.fkSafeList('topusers');
    if (topusers is List) {
      List<FKForumRankUserModel> list = [];
      for (var ele in topusers) {
        if (ele is Map<String, dynamic>) {
          final model = FKForumRankUserModel.fromJson(ele);
          if (!model.uid.fkIsEmpty()) {
            list.add(model);
          }
        }
      }
      topUsers = list;
    }
    final gods = json.fkSafeList('gods');
    if (gods is List) {
      List<FKForumRankUserModel> list = [];
      for (var ele in gods) {
        if (ele is Map<String, dynamic>) {
          final model = FKForumRankUserModel.fromJson(ele);
          if (!model.uid.fkIsEmpty()) {
            list.add(model);
          }
        }
      }
      godUsers = list;
    }

    //subforums
    List<String> titles = [];
    List<FKForumTypeModel> forumTypes = [];

    final types = json.fkSafeList('types');

    List<dynamic>? relatedgroup;
    if (fid == 59) {
      //国内信用卡显示
      relatedgroup = json.fkSafeList('relatedgroup');
    }

    final subtypes = json.fkSafeList('subtypes');

    final allTypeModel = FKForumTypeModel();
    allTypeModel.name = '全部';
    allTypeModel.fid = -1;
    titles.add(allTypeModel.name);
    forumTypes.add(allTypeModel);

    if (parentFid != 400) {
      final hotType = FKForumTypeModel();
      hotType.fid = -2;
      hotType.name = '热门';
      titles.add(hotType.name);
      forumTypes.add(hotType);

      final goodType = FKForumTypeModel();
      goodType.fid = -3;
      goodType.name = '好文';
      titles.add(goodType.name);
      forumTypes.add(goodType);
    }

    bool hasData = false;
    if (relatedgroup != null && relatedgroup.isNotEmpty) {
      for (var ele in relatedgroup) {
        if (ele is Map<String, dynamic>) {
          final model = FKForumTypeModel();
          model.fid = ele.fkSafeInt('fid') ?? 0;
          model.name = ele.fkSafeString('fname') ?? '';
          model.related = true;
          model.isSubforum = true;
          if (model.fid > 0 && model.name.isNotEmpty) {
            titles.add(model.name);
            forumTypes.add(model);
            hasData = true;
          }
        }
      }
    }
    if (subtypes != null && subtypes.isNotEmpty) {
      for (var ele in subtypes) {
        if (ele is Map<String, dynamic>) {
          final model = FKForumTypeModel();
          model.fid = ele.fkSafeInt('fid') ?? 0;
          model.name = ele.fkSafeString('fname') ?? '';
          model.isSubforum = true;
          if (model.fid > 0 && model.name.isNotEmpty) {
            titles.add(model.name);
            forumTypes.add(model);
            hasData = true;
          }
        }
      }
    }

    if (!hasData && types != null && types.isNotEmpty) {
      for (var ele in types) {
        if (ele is Map<String, dynamic>) {
          final model = FKForumTypeModel();
          model.fid = ele.fkSafeInt('fid') ?? 0;
          model.name = ele.fkSafeString('fname') ?? '';
          if (model.fid > 0 && model.name.isNotEmpty) {
            titles.add(model.name);
            forumTypes.add(model);
            hasData = true;
          }
        }
      }
    }
    subTitles = titles;
    subTypes = forumTypes;
  }

  void _updateForumConfig(Map<String, dynamic> json) {
    isMainForum = json.fkSafeBool('is_main_forum');
    hasMustTab = json.fkSafeBool('has_must_tab');
    extend = json.fkSafeList('extend');
    isFav = json.fkSafeBool('is_fav');

    int serveruid = json.fkSafeInt('ffp_serviceuid') ?? 0;
    if (serveruid > 0) {
      var user = FKForumRankUserModel();
      user.uid = serveruid;
      user.avatar = json.fkSafeString('ffp_serviceavatar');
      user.userName = json.fkSafeString('ffp_serviceusername');
      serverUser = user;
    }
    ffpcall = json.fkSafeString('ffp_call');
    ffpbuypointsurl = json.fkSafeString('ffp_buy_points_url');
  }
}
