import 'package:flyert/core/extensions/html_string_extension.dart';
import 'package:flyert/core/extensions/object_extension.dart';
import 'package:flyert/core/shared/model/attachment_model.dart';

class FKCommentModel {
  String? htmlid;

  String? subject;
  int? tid;
  int? pid;
  int? fid;
  int? authorid;
  int? toauthorid;
  String? author;
  String? toauthor;
  bool? replypidhidden;

  String? avatar;
  int? gender;
  bool? isModerators;
  bool? isGod;
  int? vipid;

  bool? authentication;
  int? hassm;
  int? flowers;
  bool? isflower;

  String? groupname;
  int? groupid;
  String? message;
  String? originalmessage;
  String? editorquotemsg;

  int? dateline;

  String? useip;
  String? ipprovince;
  String? iplocationcity;

  bool? excellentable;
  bool? isbest;

  String? tomessage;
  int? quoteid;
  String? quotemsg;

  bool? editable;
  bool? deleteable;
  //该层主是否被拉黑
  bool? inblacklist;
  //引用拉黑
  bool? toinblacklist;
  //判断是否是精彩评论
  bool? isgoodcomment;
  //是否要显示楼主
  bool? hidelz;

  String? avatarwidgetwear;
  String? avatarwidgetwearurl;

  Map? replyvid;
  Map? quotereplyvid;

  List<FKAttachmentModel>? attachments;

  //链接tids
  List? flyerLinkTids;
  //链接aids
  List? flyerLinkAids;

  FKCommentModel({this.tid, this.fid, this.pid});

  static List<FKCommentModel>? fromList(List<dynamic>? list) {
    if (list == null || list.isEmpty) {
      return null;
    }
    List<FKCommentModel> dataList = [];
    for (var ele in list) {
      if (ele is Map<String, dynamic>) {
        dataList.add(FKCommentModel.fromJson(ele));
      }
    }
    return dataList;
  }

  factory FKCommentModel.fromJson(Map<String, dynamic> json) {
    final model = FKCommentModel(
      tid: json.fkSafeInt('key'),
      fid: json.fkSafeInt('key'),
      pid: json.fkSafeInt('key'),
    );
    model._updateComment(json);
    return model;
  }
  void _updateComment(Map<String, dynamic> json) {
    subject = json.fkSafeNoHtmlString('subject');
    if (subject == '0') {
      subject = null;
    }
    authorid = json.fkSafeInt('authorid');
    author = json.fkSafeString('author');

    var toauthorStr = json.fkSafeString('toauthor');
    if (toauthorStr != null && toauthorStr.contains('<font color="Olive">')) {
      toauthorStr.replaceAll('<font color="Olive">', '');
    }
    toauthor = toauthorStr;
    toauthorid = json.fkSafeInt('toauthorid');
    replypidhidden = json.fkSafeBool('replypid_hidden');

    avatar = json.fkSafeString('avatar');
    if (!avatar.fkIsURLLink()) {
      avatar = null;
    }

    final messageStr = json.fkSafeString('message') ?? '';
    message = _dealMessageString(messageStr);

    final originStr = json.fkSafeString('original_message');
    originalmessage = _dealOriginMessage(originStr);

    dateline = json.fkSafeInt('dateline');
    if (dateline == null || dateline == 0) {
      dateline = json.fkSafeInt('dbdateline');
    }
    excellentable = json.fkSafeBool('isexcellent');
    isbest = json.fkSafeBool('isbest');
    isModerators = json.fkSafeBool('ismoderators');
    isGod = json.fkSafeBool('isgod');

    gender = json.fkSafeInt('gender');
    hassm = json.fkSafeInt('has_sm');
    flowers = json.fkSafeInt('flowers');
    isflower = json.fkSafeBool('islike');

    attachments = FKAttachmentModel.fromList(json.fkSafeList('attachments'));
    groupname = json.fkSafeString('authortitle');
    groupid = json.fkSafeInt('groupid');

    var tomessageStr = json.fkSafeString('tomessage');
    if (tomessageStr != null && tomessageStr.isNotEmpty) {
      tomessageStr = tomessageStr.fkDeletePrefixNl2pHtml();
    }
    tomessage = tomessageStr;

    quoteid = json.fkSafeInt('quoteid');
    quotemsg = json.fkSafeString('quotemsg');

    replyvid = json.fkSafeMap('replyvid');
    quotereplyvid = json.fkSafeMap('quotereplyvid');

    inblacklist = json.fkSafeBool('inblacklist');
    toinblacklist = json.fkSafeBool('toinblacklist');

    vipid = json.fkSafeInt('extgroupvip');
    editable = json.fkSafeBool('editable');
    deleteable = json.fkSafeBool('deleteable');

    ipprovince = json.fkSafeString('ip_province');
    useip = json.fkSafeString('useip');
    iplocationcity = json.fkSafeString('iplocation_city');

    avatarwidgetwear = json.fkSafeString('avatar_widgetwear');
    avatarwidgetwearurl = json.fkSafeString('avatar_widgetwear_url');
  }

  String? _dealMessageString(String? message) {
    if (message != null && message.isNotEmpty) {
      String res = message;
      res = res.replaceAll('\n', '');
      res = res.replaceAll('<br />', '');
      res = res.fkDeletePstatusHtml();
      if (res.contains('<blockquote>')) {
        res = res.fkDeleteBlockQuoteHtml();
        const quote = '<div class="quote"></div>';
        while (res.startsWith(quote)) {
          res = res.substring(quote.length);
        }
      }
      res = res.fkDeletePrefixNl2pHtml();
      //评论替换link为标签
      FKCommentModel.analysisMessageForFlyerLink();
      return res;
    }
    return message;
  }

  static analysisMessageForFlyerLink() {}

  String? _dealOriginMessage(String? originmessage) {
    if (originmessage != null && originmessage.isNotEmpty) {
      String res = originmessage;
      res = res.fkFormateOliveColor();

      // if ([origin containsString:@"[quote]"]) {
      //       NSString *quote = nil;
      //       self.original_message = [self _dealOriginMessage:origin quote:&quote];
      //       self.editor_quotemsg = quote;
      //   }else{
      //       self.original_message = origin;
      //   }
      return res;
    }
    return originmessage;
  }
}
