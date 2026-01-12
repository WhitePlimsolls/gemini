import 'package:flyert/core/constants/fk_constant.dart';
import 'package:flyert/core/shared/model/attachment_model.dart';
import 'package:flyert/core/shared/model/base_model.dart';
import 'package:flyert/core/shared/model/topic_model.dart';
import 'package:flyert/core/extensions/object_extension.dart';

class FKThreadModel extends FKBaseModel {
  int? tid;
  int? fid;
  int? pid;
  int? special; // Added special property

  int? typeid;
  int? subtypeid;

  String? author;
  int? authorid;
  String? avatar;
  String? subject;
  String? displaysubject;
  String? groupName;
  int? groupId;

  int? dateline;
  int? dbdateline;
  int? lastpost;
  int? dblastpost;

  int? views;
  int? replies;
  int? attachnum;

  int? flowers;
  int? heats;
  int? hot;
  int? digest;

  int? favtimes;
  int? sharetimes;
  int? pushedaid;
  int? pushedaidreward;

  String? forumname;
  String? pic;
  String? pushedaidPic;

  bool? isflower;
  bool? isfriend;

  String? url;

  bool? isTop;
  int? type;

  String? coverPic;

  List<FKAttachmentModel>? attachments;
  List<FKAttachmentModel>? attachmentsNew;

//---------------- thread detail -------------
  String? xiaobianzhu;
  int? xiaobianzhuctid;
  //xiaobianzhu_url
  String? xiaobianzhuurl;

  String? message;
  String? originalmessage;

  String? tagadv;
  String? bottomadv;

  int? vipid;

  String? useragent;

  String? avatarwidget;
  String? avatarwidgetelse;
  String? avatarwidgetwear;
  String? avatarwidgetwearurl;

  String? ipprovince;
  String? useip;
  String? iplocationcity;

  String? apptip;

  int? threadlength;
  int? updateat;

  int? hassm;

  bool? isfollow;

  bool? isgod;

  String? location;

  bool? bestdisplay;

  List<FKTopicModel>? otherTopics;
  List<FKTopicModel>? activityTopics;
  List<FKTopicModel>? zhuanlans;

  List<FKThreadModel>? relatedrecommend;

//-------------------------------------------------
  //储存图片显示的宽高
  double? netImgWidth;
  double? netImgHeight;

  String? replyTimeString;
  String? postTimeString;

  FKThreadModel({
    this.tid,
    this.fid,
    this.typeid,
    this.subtypeid,
    this.author,
    this.authorid,
    this.subject,
    this.dateline,
    this.lastpost,
    this.views,
    this.replies,
    this.attachnum,
    this.flowers,
    this.hot,
    this.heats,
    this.favtimes,
    this.sharetimes,
    this.pushedaid,
    this.forumname,
    this.dbdateline,
    this.dblastpost,
    this.pic,
    this.isfriend,
    this.isflower,
    this.avatar,
    this.pid,
    this.attachments,
    this.pushedaidPic,
    this.attachmentsNew,
    this.digest,
    this.url,
    this.isfollow,
    this.special, // Added special
  });

  factory FKThreadModel.fromJson(Map<String, dynamic> json) {
    final model = FKThreadModel(
        tid: json.fkSafeInt('tid'),
        fid: json.fkSafeInt('fid'),
        special: json.fkSafeInt('special'), // Added parsing
        typeid: json.fkSafeInt('typeid'),
        subtypeid: json.fkSafeInt('subtypeid'),
        author: json.fkSafeString('author'),
        authorid: json.fkSafeInt('authorid'),
        subject: json.fkSafeNoHtmlString('subject'),
        dateline: json.fkSafeInt('dateline'),
        lastpost: json.fkSafeInt('lastpost'),
        views: json.fkSafeInt('views'),
        replies: json.fkSafeInt('replies'),
        attachnum: json.fkSafeInt('attachnum'),
        digest: json.fkSafeInt('digest'),
        flowers: json.fkSafeInt('flowers'),
        hot: json.fkSafeInt('heatlevel'),
        heats: json.fkSafeInt('heats'),
        favtimes: json.fkSafeInt('favtimes'),
        sharetimes: json.fkSafeInt('sharetimes'),
        pushedaid: json.fkSafeInt('pushedaid'),
        forumname: json.fkSafeString('forumname'),
        dbdateline: json.fkSafeInt('dbdateline'),
        dblastpost: json.fkSafeInt('dblastpost'),
        pic: json.fkSafeString('pic'),
        isfriend: json.fkSafeBool('isfriend'),
        isflower: json.fkSafeBool('isflower'),
        avatar: _analysisAvatar(json),
        pid: json.fkSafeInt('pid'),
        pushedaidPic: json.fkSafeString('pushedaid_pic'),
        attachments: FKAttachmentModel.fromList(json.fkSafeList('attachments')),
        attachmentsNew:
            FKAttachmentModel.fromList(json.fkSafeList('attachments_new')),
        url: json.fkSafeString('url'),
        isfollow: json.fkSafeBool('isfollow') ?? json.fkSafeBool('is_follow'));

    model._updateCommonForJson(json);
    return model;
  }

  void _updateCommonForJson(Map<String, dynamic>? json) {
    if (json == null) {
      return;
    }
    pushedaidreward = json.fkSafeInt('pushedaid_reward');
    isgod = json.fkSafeBool('isgod');
    location = json.fkSafeString('location');
    type = json.fkSafeInt('type');
    coverPic = json.fkSafeString('cover_pic');
  }

  void updateThreadForJson(Map<String, dynamic>? json) {
    if (json == null) {
      return;
    }
    message = json.fkSafeString('message');
    originalmessage = json.fkSafeString('original_message');

    tagadv = json.fkSafeString('tagadv');
    bottomadv = json.fkSafeString('bottomadv');
    // NSArray *vedios = [dictionary getArrayValueForKey:@"videos" defaultValue:nil];
    // if (vedios.count > 0) {
    //     NSMutableArray *lists = [NSMutableArray new];
    //     for (NSDictionary *d in vedios) {
    //         FKThreadVedioModel *model = [FKThreadVedioModel objectWithDictionary:d];
    //         [lists addObject:model];
    //     }
    //     self.videos = lists;
    // }

    // self.latitude = [dictionary getLongLongValueValueForKey:@"latitude" defaultValue:0];
    // self.longitude = [dictionary getLongLongValueValueForKey:@"longitude" defaultValue:0];

    // self.subforumname = [dictionary getStringValueForKey:@"subforumname" defaultValue:nil];
    // self.subtypeid = [dictionary getLongLongValueValueForKey:@"subtypeid" defaultValue:0];
    // self.forumicon = [dictionary getStringValueForKey:@"forumicon" defaultValue:nil];

    if (groupName.fkIsEmpty()) {
      groupName = json.fkSafeString('authortitle');
    }
    groupId = json.fkSafeInt('groupid');

    // self.typeapp = [dictionary getIntegerValueForKey:@"typeapp" defaultValue:0];
    // self.is_no_subject = [dictionary getBoolValueForKey:@"is_no_subject" defaultValue:NO];

    // self.editable = [dictionary getBoolValueForKey:@"editable" defaultValue:NO];
    // self.deleteable = [dictionary getBoolValueForKey:@"deleteable" defaultValue:NO];
    // self.digestmoderator = [dictionary getBoolValueForKey:@"digestmoderator" defaultValue:NO];

    relatedrecommend =
        FKThreadModel.fromList(json.fkSafeList('relatedrecommend'));

    vipid = json.fkSafeInt('extgroupvip');
    xiaobianzhu = json.fkSafeString('xiaobianzhu');
    xiaobianzhuctid = json.fkSafeInt('xiaobianzhuctid');
    xiaobianzhuurl = json.fkSafeString('xiaobianzhu_url');

    // self.has_must_tab = [dictionary getBoolValueForKey:@"has_must_tab" defaultValue:NO];
    bestdisplay = json.fkSafeBool('bestdisplay');
    useragent = json.fkSafeString('useragent');

    if (avatarwidget.fkIsEmpty()) {
      avatarwidget = json.fkSafeString('avatar_widget');
    }
    if (avatarwidgetelse.fkIsEmpty()) {
      avatarwidgetelse = json.fkSafeString('avatar_widgetelse');
    }
    if (avatarwidgetwear.fkIsEmpty()) {
      avatarwidgetwear = json.fkSafeString('avatar_widgetwear');
    }
    if (avatarwidgetwearurl.fkIsEmpty()) {
      avatarwidgetwearurl = json.fkSafeString('avatar_widgetwear_url');
    }

    ipprovince = json.fkSafeString('ip_province');
    useip = json.fkSafeString('useip');
    iplocationcity = json.fkSafeString('iplocation_city');

    apptip = json.fkSafeString('app_tip');
    threadlength = json.fkSafeInt('threadlength');
    updateat = json.fkSafeInt('update_at');

    hassm = json.fkSafeInt('has_sm');

    displaysubject = json.fkSafeString('display_subject');

    //活动专题
    final relatecollection = json.fkSafeList('relatecollection');
    if (relatecollection is List<dynamic>) {
      List<FKTopicModel> otherM = [];
      List<FKTopicModel> activityM = [];
      List<FKTopicModel> zhuanlanM = [];
      for (var element in relatecollection) {
        if (element is Map<String, dynamic>) {
          final model = FKTopicModel.fromJson(element);
          if (model.permission == FkConstant.topicZhuanlan) {
            zhuanlanM.add(model);
          } else if (model.permission == FkConstant.topicHuodongzhuanti) {
            activityM.add(model);
          } else {
            otherM.add(model);
          }
        }
      }
      activityTopics = activityM;
      otherTopics = otherM;
      zhuanlans = zhuanlanM;
    }
  }

  static String? _analysisAvatar(Map<String, dynamic> json) {
    String? avatar = json.fkSafeString('avatar');
    if (avatar.fkIsEmpty()) {
      final authorprofile = json.fkSafeMap('authorprofile');
      if (authorprofile is Map<String, dynamic>) {
        avatar = authorprofile.fkSafeString('avatar');
      }
    }
    return avatar;
  }

  static List<FKThreadModel>? fromList(List<dynamic>? list) {
    if (list is List<dynamic>) {
      List<FKThreadModel> dataList = [];
      for (var ele in list) {
        if (ele is Map<String, dynamic>) {
          dataList.add(FKThreadModel.fromJson(ele));
        }
      }
      return dataList;
    }
    return null;
  }

  String? getDisplaySubject() {
    if (displaysubject.fkIsNotEmpty()) {
      return displaysubject;
    }
    return subject;
  }
}
