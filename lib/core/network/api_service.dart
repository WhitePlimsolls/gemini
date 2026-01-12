import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:flyert/core/constants/fk_string.dart';
import 'package:flyert/core/shared/model/ad_model.dart';
import 'package:flyert/core/network/api_data.dart';
import 'package:flyert/core/shared/model/api_settings_model.dart';
import 'package:flyert/core/shared/model/app_version_info.dart';
import 'package:flyert/core/shared/model/thread_model.dart';
import 'package:flyert/core/extensions/object_extension.dart';
import 'package:flyert/core/vendor/platform.dart';
import 'package:flyert/core/wrappers/dio_wrapper.dart';
import 'package:flyert/pages/detail/thread_article/model/comment_model.dart';
import 'package:flyert/pages/forum/froum_list/model/forum_info_model.dart';
import 'package:flyert/pages/forum/froum_list/model/forum_model.dart';
import 'package:flyert/pages/home/main/model/home_selection_topic_model.dart';
import 'package:flyert/pages/home/main/model/home_tab_config.dart';
import 'package:flyert/pages/home/main/model/search_key_model.dart';
import 'package:flyert/pages/search/main/model/search_thread_model.dart';

class FKApiService {
  //---------------------  home  -----------------------
  static Future<
      ({
        List<FKHomeSearchKeyModel>? defaultList,
        List<FKHomeSearchKeyModel>? hotList
      })> getHomeSearchKeyList() async {
    try {
      FKApiResponse res = await FKNetworkingWrapper()
          .get('api/mobile/index.php?module=hotkey&version=6');
      final defaultWord = res.variables.fkSafeList('default_word');
      final hotword = res.variables.fkSafeList('hotword');
      var keyList = FKHomeSearchKeyModel.fromList(defaultWord);
      var hotLiist = FKHomeSearchKeyModel.fromList(hotword);
      return (defaultList: keyList, hotList: hotLiist);
    } catch (e) {
      rethrow;
    }
  }

  static Future<FKHomeTabConfigModel?> getHomeTabConfigData() async {
    try {
      FKApiResponse res = await FKNetworkingWrapper().get(
          'api/mobile/index.php?action=index&module=collection&page=1&op=home&version=6');
      return FKHomeTabConfigModel.fromJson(res.variables);
    } catch (e) {
      rethrow;
    }
  }

  static Future<List<dynamic>?> getHomeSlectionList(int? page) async {
    try {
      final para = {'page': page ?? 1, 'pagesize': 2};
      FKApiResponse res = await FKNetworkingWrapper().get(
          'api/mobile/index.php?module=collection&action=index&op=getalllists&version=6',
          queryParameters: para);
      return FKHomeSelectionTopicModel.homeSelectionListFromList(
          res.variables.fkSafeList('data'));
    } catch (e) {
      rethrow;
    }
  }

  static Future<List<FKThreadModel>?> getHomeTopicList(
      {required int ctid, int? page}) async {
    try {
      final para = {'ctid': ctid, 'page': page ?? 1};
      FKApiResponse res = await FKNetworkingWrapper().get(
          'api/mobile/index.php?module=collection&action=index&version=6&pagesize=20&op=newview',
          queryParameters: para);
      return FKThreadModel.fromList(res.variables.fkSafeList('data'));
    } catch (e) {
      rethrow;
    }
  }

  //---------------------  basic  -----------------------
  static Future<FKApiSettingsModel?> getApiSettingsData() async {
    try {
      FKApiResponse res = await FKNetworkingWrapper().get(
          'api/mobile/index.php?module=basicdata&type=app_onoff&version=6');
      final data = res.variables.fkSafeMap('data');
      if (data is Map<String, dynamic>) {
        final model = FKApiSettingsModel.fromJson(data);
        return model;
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  static Future<FKAppVersionInfo?> getAppVersionInfo({
    bool beta = false,
  }) async {
    try {
      Map<String, dynamic> params = {};

      if (FKPlatform.isOhos) {
        if (beta) {
          params['platform'] = 'harmonytest';
        } else {
          params['platform'] = 'harmony';
        }
      } else if (FKPlatform.isAndroid) {
        params['platform'] = 'lite';
      } else {
        lhyDebuger();
        params['platform'] = 'harmony';
      }

      FKApiResponse res = await FKNetworkingWrapper().get(
        'api/mobile/index.php?module=basicdata&type=appinfo&app=flyertea&version=6',
        queryParameters: params,
      );
      final data = res.variables.fkSafeMap('data');
      if (data is Map<String, dynamic>) {
        final model = FKAppVersionInfo.fromJson(data);
        // await model.judgeShouldUpdate();
        return model;
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  //-------------   ad -----------------------
  static Future<List<FKAdModel>?> getAdListWithType(String advType,
      {bool? checkPv,
      bool? checkStartTime = true,
      bool? checkEndTime = true}) async {
    try {
      final para = {'advtype': advType};
      FKApiResponse res = await FKNetworkingWrapper().get(
          'api/mobile/index.php?module=advis&apptype=flyertea&version=5',
          queryParameters: para);

      final data = res.variables?.fkSafeMap('data')?.fkSafeList('data');
      final dataList = FKAdModel.fromList(data,
          pv: checkPv, startTime: checkStartTime, endTime: checkEndTime);
      return dataList;
    } catch (e) {
      rethrow;
    }
  }

  //--------------------- forum---------
  static Future<List<FKForumModel>?> getForumList() async {
    try {
      FKApiResponse res = await FKNetworkingWrapper().get(
          'api/mobile/index.php?version=5&mobile=yes&module=basicdata&type=forumlist');

      final newForums = res.variables.fkSafeList('new_forums');
      var newFids = <int>[];
      if (newForums is List<dynamic>) {
        for (var ele in newForums) {
          if (ele is Map<String, dynamic>) {
            final fid = ele.fkSafeInt('fid');
            if (fid != null && fid > 0) {
              newFids.add(fid);
            }
          }
        }
      }

      final data = res.variables.fkSafeList('data');
      var dataList = FKForumModel.fromList(data, newFids: newFids);
      return dataList;
    } catch (e) {
      rethrow;
    }
  }

  static Future<FKForumInfoModel?> getForumInfo(int fid) async {
    try {
      FKApiResponse res = await FKNetworkingWrapper().get(
          'api/mobile/index.php?module=basicdata&type=forumdetail&mod=forumdisplay&version=5&mobile=yes',
          queryParameters: {'fid': fid});

      final messageval = res.messageval;
      if (messageval != null && messageval.contains('success') == false) {
        throw FKApiError(
            message: res.messagestr ?? FKConString.networkingErrorDefault);
      }

      final data = res.variables.fkSafeMap('data');
      if (data is Map<String, dynamic>) {
        return FKForumInfoModel.fromJson(data);
      }

      return null;
    } catch (e) {
      rethrow;
    }
  }

  // static void _checkMessageVal(FKApiResponse res) {
  //   final messageval = res.messageval;
  //   if (messageval != null && messageval.contains('success') == false) {
  //     throw FKApiError(
  //         message: res.messagestr ?? FKConString.networkingErrorDefault);
  //   }
  // }

  static Future<({String? ver, List<FKThreadModel>? list})> getForumThreadList({
    int fid = 0,
    int page = 1,
    String orderby = 'lastpost',
    String? sum,
    String? filter,
    int? digist,
    String? verString,
    int? typeid,
    int? subtypeid,
    int? relatedgroupid,
  }) async {
    try {
      Map<String, dynamic> para = {};
      if (fid > 0) {
        para['fid'] = fid;
      }
      para['page'] = page;
      para['orderby'] = orderby;
      if (!sum.fkIsEmpty()) {
        para['sum'] = sum ?? '';
      }
      if (!filter.fkIsEmpty()) {
        para['filter'] = filter ?? '';
      }
      if (digist != null && digist > 0) {
        para['digest'] = digist;
      }
      if (!verString.fkIsEmpty()) {
        para['ver'] = verString ?? '';
      }
      if (typeid != null && typeid > 0) {
        para['typeid'] = typeid;
      }
      if (subtypeid != null && subtypeid > 0) {
        para['subtypeid'] = subtypeid;
      }
      if (relatedgroupid != null && relatedgroupid > 0) {
        para['relatedgroupid'] = relatedgroupid;
        para['relatedgroup'] = 1;
      }

      FKApiResponse res = await FKNetworkingWrapper().get(
          'api/mobile/index.php?module=forumdisplay&version=5',
          queryParameters: para);

      final data = res.variables.fkSafeMap('data');
      String? ver;
      List<FKThreadModel>? list;
      if (data is Map<String, dynamic>) {
        ver = data.fkSafeString('ver');
        list = FKThreadModel.fromList(data.fkSafeList('forum_threadlist'));
      }
      return (ver: ver, list: list);
    } catch (e) {
      rethrow;
    }
  }

  //-------------------- thread ----------------
  static Future<
      ({
        FKThreadModel? thread,
        int? totalpage,
        int? totalreplies,
        bool? hasnext,
        List<FKCommentModel>? comments,
        List<FKCommentModel>? goodComments,
        String? msg,
      })> getThreadDetail({
    required int tid,
    int page = 1,
    String sort = 'asc',
    int? limitUid,
  }) async {
    try {
      Map<String, dynamic> para = {};

      para['tid'] = tid;
      para['page'] = page;
      para['dateline'] = sort;
      if (limitUid != null && limitUid > 0) {
        para["authorid"] = limitUid;
        para["auid"] = limitUid;
      }
      FKApiResponse res = await FKNetworkingWrapper().get(
          'api/mobile/index.php?module=threadpost&version=5&ppp=20',
          queryParameters: para);

      final data = res.variables.fkSafeMap('data');
      final totalpage = data.fkSafeInt('totalpage');
      var hasnext = data.fkSafeBool('hasnext');
      final totalreplies = data.fkSafeInt('totalreplies');

      final threaddetail = data.fkSafeMap('threaddetail');
      FKThreadModel? thread;
      if (threaddetail is Map<String, dynamic>) {
        final model = FKThreadModel.fromJson(threaddetail);
        model.updateThreadForJson(threaddetail);
        thread = model;
      }
      List<FKCommentModel>? comments;
      List<FKCommentModel>? goodComments;

      final posts = data.fkSafeList('posts');
      if (posts != null && posts.isNotEmpty) {
        comments = FKCommentModel.fromList(posts);
      } else {
        hasnext = false;
      }
      if (thread != null && thread.bestdisplay == true) {
        final goodchooselist = data.fkSafeList('goodchooselist');
        if (goodchooselist != null && goodchooselist.isNotEmpty) {
          goodComments = [];
          for (var ele in goodchooselist) {
            if (ele is Map<String, dynamic>) {
              final gmodel = FKCommentModel.fromJson(ele);
              gmodel.isgoodcomment = true;
              goodComments.add(gmodel);
            }
          }
        }
      }
      return (
        thread: thread,
        totalpage: totalpage,
        totalreplies: totalreplies,
        hasnext: hasnext,
        comments: comments,
        goodComments: goodComments,
        msg: res.messagestr,
      );
    } catch (e) {
      rethrow;
    }
  }

  //---------------- search ----------------------

  static Future<List<String>?> searchAssociation(String kw) async {
    try {
      FKApiResponse res = await FKNetworkingWrapper().get(
          'api/mobile/index.php?module=assocword',
          queryParameters: {'kw': kw});

      final assocword = res.variables.fkSafeList('assocword');
      List<String> dataList = [];
      if (assocword != null) {
        for (var ele in assocword) {
          if (ele is Map<String, dynamic>) {
            final tagname = ele.fkSafeString('tagname');
            if (tagname != null) {
              dataList.add(tagname);
            }
          }
        }
      }
      return dataList;
    } catch (e) {
      rethrow;
    }
  }

  static Future<({List<FKSearchResultModel>? list, bool hasNext})>
      searchResult({
    required String kw,
    int page = 1,
    String? type,
    String? srchtype,
    int? fid,
    String? orderby,
  }) async {
    try {
      Map<String, dynamic> query = {};
      query['kw'] = kw;
      if (page > 0) {
        query['perpage'] = page;
      }
      if (type != null) {
        query['type'] = type;
      }
      if (srchtype != null) {
        query['srchtype'] = srchtype;
      }
      if (orderby != null) {
        query['orderby'] = orderby;
      }
      if (fid != null && fid > 0) {
        query['fid'] = fid;
      }
      FKApiResponse res = await FKNetworkingWrapper().get(
          'api/mobile/index.php?module=search&version=6',
          queryParameters: query);

      final data = res.variables.fkSafeMap('data');
      List<FKSearchResultModel>? dataList;
      bool hasNext = data.fkSafeBool('hasnext') ?? false;
      if (type == 'thread') {
        final threads = data.fkSafeList('threads');
        if (threads != null) {
          List<FKSearchResultModel> threadList = [];
          for (var ele in threads) {
            if (ele is Map<String, dynamic>) {
              final model = FKSearchResultModel.fromJson(ele);
              threadList.add(model);
            }
          }
          dataList = threadList;
        }
      }
      return (list: dataList, hasNext: hasNext);
    } catch (e) {
      rethrow;
    }
  }

  //---------------- report ----------------
  static Future<List<String>> getReportReasons({required String type}) async {
    // type: reportreason thread, reportmemreason user, reportattachreason photo, haowenreason special
    try {
      final para = {'type': type};

      FKApiResponse res = await FKNetworkingWrapper().get(
          'api/mobile/index.php?module=basicdata&version=6',
          queryParameters: para);

      final list = res.variables.fkSafeMap('data').fkSafeList('reportreason');

      List<String> reasons = [];
      if (list != null) {
        for (var item in list) {
          if (item is String) {
            reasons.add(item);
          }
        }
      }
      return reasons;
    } catch (e) {
      rethrow;
    }
  }

  static Future<bool> reportThread({
    required int fid,
    required int tid,
    required int rid,
    required String reason,
  }) async {
    try {
      final para = {
        'fid': fid,
        'tid': tid,
        'rid': rid,
        'reason': reason,
      };
      FKApiResponse res = await FKNetworkingWrapper().post(
          'api/mobile/index.php?module=report&rtype=post&version=6',
          data: para);

      final msg = res.messagestr;
      if (msg != null && msg.contains('success')) {
        return true;
      }
      throw msg ?? '举报失败';
    } catch (e) {
      rethrow;
    }
  }

  static Future<bool> reportUser({
    required int uid,
    required String reason,
  }) async {
    try {
      final para = {
        'uid': uid,
        'reason': reason,
        'report_select': reason,
      };
      // Assumption on endpoint for user report
      FKApiResponse res = await FKNetworkingWrapper().post(
          'api/mobile/index.php?module=miscreport&mod=report&version=5&type=user',
          data: para);

      final msg = res.messagestr;
      if (msg != null && msg.contains('success')) {
        return true;
      }
      throw msg ?? '举报失败';
    } catch (e) {
      rethrow;
    }
  }

  static Future<bool> reportPhoto({
    required int aid,
    required int tid,
    required int fid,
    required String reason,
  }) async {
    try {
      final para = {
        'aid': aid,
        'tid': tid,
        'fid': fid,
        'reason': reason,
        'report_select': reason,
      };
      // Assumption on endpoint for photo report
      FKApiResponse res = await FKNetworkingWrapper().post(
          'api/mobile/index.php?module=miscreport&mod=report&version=5&type=photo',
          data: para);

      final msg = res.messagestr;
      if (msg != null && msg.contains('success')) {
        return true;
      }
      throw msg ?? '举报失败';
    } catch (e) {
      rethrow;
    }
  }
}
