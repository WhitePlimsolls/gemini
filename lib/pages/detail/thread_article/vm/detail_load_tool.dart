import 'package:flutter/services.dart';
import 'package:flyert/core/constants/fk_constant.dart';
import 'package:flyert/core/extensions/html_string_extension.dart';
import 'package:flyert/core/shared/model/attachment_model.dart';
import 'package:flyert/core/shared/model/thread_model.dart';
import 'package:flyert/core/shared/model/topic_model.dart';
import 'package:flyert/core/extensions/object_extension.dart';
import 'package:flyert/core/extensions/string_extension.dart';
import 'package:flyert/core/vendor/debug_print.dart';
import 'package:flyert/core/wrappers/web_view/webview_controller.dart';
import 'package:flyert/pages/detail/thread_article/model/comment_model.dart';

class FKDetailLoadTool {
  static Future<String> loadThreadDetailHtml({
    required FKThreadModel thread,
    List<FKCommentModel>? goodComments,
    List<FKCommentModel>? comments,
    bool shareImage = false,
    bool isWifi = true,
    bool hasNext = false,
  }) async {
    if (FKWebViewController.useDebugHtml) {
      return _testHtml();
    }
    var html = await _appendHtmlWithThread(
        thread: thread, hasComment: comments != null && comments.isNotEmpty);
    //精彩评论
    if (goodComments != null && goodComments.isNotEmpty && !shareImage) {
      final goodReplies = await loadRepliesHtmlWithCommentList(
          thread: thread,
          list: goodComments,
          currenPage: 1,
          idIndex: 0,
          isThread: true,
          isGoodReply: true,
          isWifi: isWifi);
      final goodTitle = '精彩评论&nbsp;<i>${goodComments.length}</i>';
      html = html.replaceAll('<!-- THREAD GOOD REPLY COUNT -->', goodTitle);
      html = html.replaceAll('<!-- THREAD GOOD COMMENT LIST -->', goodReplies);
      html =
          html.replaceAll('<!-- THREAD GOOD REPLY SHOW -->', 'display:block;');
    } else {
      html =
          html.replaceAll('<!-- THREAD GOOD REPLY SHOW -->', 'display:none;');
    }

    if (comments != null && comments.isNotEmpty && !shareImage) {
      final replies = await loadRepliesHtmlWithCommentList(
          thread: thread,
          list: comments,
          currenPage: 1,
          idIndex: 0,
          isThread: true,
          isGoodReply: false,
          isWifi: isWifi);
      final title = '全部评论&nbsp;<i>${thread.replies ?? 0}</i>';
      html = html.replaceAll('<!-- THREAD REPLY COUNT -->', title);
      html = html.replaceAll('<!-- ARTICLE COMMENT LIST -->', replies);
      html = html.replaceAll('<!-- THREAD REPLY NUM CLASS -->', 'current');

      if (goodComments.fkIsNotEmpty()) {
        html = html.replaceAll('<!-- THREAD REPLY SHOW -->', 'display:block;');
      } else {
        html = html.replaceAll(
            '<!-- THREAD REPLY SHOW -->', 'display:block;margin-top:0;');
      }
    } else {
      html = html.replaceAll('<!-- THREAD REPLY NUM CLASS -->', 'current');
      html = html.replaceAll('<!-- THREAD REPLY SHOW -->', 'display:none;');
    }

    html = html.replaceAll('<!-- THREAD REPLY LZ TITLE -->', '只看楼主');
    html = html.replaceAll('<!-- THREAD REPLY LZ EMPTY -->', '楼主还没有评论哦');

    //评论底部广告
    final bottomadv = thread.bottomadv;
    if ((bottomadv == null || bottomadv.isEmpty) ||
        (comments?.length ?? 0) < 5 ||
        shareImage) {
      html = html.replaceAll(
          '<!-- THREAD COMMENTBOTTOMADV SHOW -->', 'display:none;');
    } else {
      if (hasNext) {
        html = html.replaceAll(
            '<!-- THREAD COMMENTBOTTOMADV SHOW -->', 'display:none;');
      }
      //拼接数据
      html = html.replaceAll(
          '<!-- THREAD COMMENTBOTTOMADV CONTENT -->', bottomadv);
    }

    //相关推荐
    // final relatedrecommend = thread.relatedrecommend;
    final relatedrecommend = null;
    if (relatedrecommend == null || relatedrecommend.isEmpty || shareImage) {
      html = html.replaceAll('<!-- THREAD RECOMMAND SHOW -->', 'display:none;');
    } else {
      var title = '也许您还会喜欢';
      // if (thread.special == 6) {
      //     title = FKLocalizedString(@"相关报告");
      // }
      html = html.replaceAll('<!-- THREAD RECOMMAND TITLE -->', title);
      if (hasNext) {
        html =
            html.replaceAll('<!-- THREAD RECOMMAND SHOW -->', 'display:none;');
      }
      //拼接数据
      final relatedHtml =
          getRelatedHtmlForThreadRelatedrecommends(relatedrecommend);
      html = html.replaceAll('<!-- THREAD RECOMMAND CONTENT -->', relatedHtml);
    }

    //相关好价
    html = html.replaceAll('<!-- THREAD GPRELATED SHOW -->', 'display:none;');
    // if (thread.goods.relatedgoodprice.count == 0 || shareImage) {
    //     contentHtml = [contentHtml stringByReplacingOccurrencesOfString:@"<!-- THREAD GPRELATED SHOW -->" withString:@"display:none;"];
    // }else{
    //     contentHtml = [contentHtml stringByReplacingOccurrencesOfString:@"<!-- THREAD GPRELATED TITLE -->" withString:FKLocalizedString(@"相关好价")];
    //     if (hasNext) {
    //         contentHtml = [contentHtml stringByReplacingOccurrencesOfString:@"<!-- THREAD GPRELATED SHOW -->" withString:@"display:none;"];
    //     }
    //     //拼接数据
    //     NSString *relatedHtml = [self getRelatedHTMLForThreadRelatedGPs:thread.goods.relatedgoodprice];
    //     contentHtml = [contentHtml stringByReplacingOccurrencesOfString:@"<!-- THREAD GPRELATED CONTENT -->" withString:relatedHtml];
    // }
    if (hasNext) {
      html = html.replaceAll('<!-- THREAD COPYRIGHT SHOW -->', 'display:none;');
    }
    return html;
  }

  static Future<String> _testHtml() async {
    try {
      String testHtml =
          await rootBundle.loadString('assets/web/test_debug/test.html');
      return testHtml;
    } catch (e) {
      FKPrint.error('error-$e');
      rethrow;
    }
  }

  //回复详情Dom页面
  static Future<String> loadReplyDetailHtml({
    //帖子楼主功能
    required FKThreadModel thread,
    List<FKCommentModel>? goodComments,
    List<FKCommentModel>? comments,
  }) async {
    // //回复页面
    var htmlString = await _getReplyDetailPageHtmlString(
        thread: thread,
        goodComments: goodComments,
        comments: comments,
        isThread: true,
        isWifi: true);

    //评论底部广告
    htmlString = htmlString.replaceAll(
        '<!-- THREAD COMMENTBOTTOMADV SHOW -->', 'display:none;');
    // if (self.thread.bottomadv.length == 0 || (list.count < 5 && self.currentPage == 1)) {
    //     htmlString = [htmlString stringByReplacingOccurrencesOfString:@"<!-- THREAD COMMENTBOTTOMADV SHOW -->" withString:@"display:none;"];
    // }else{
    //     if (self.hasNext) {
    //         htmlString = [htmlString stringByReplacingOccurrencesOfString:@"<!-- THREAD COMMENTBOTTOMADV SHOW -->" withString:@"display:none;"];
    //     }
    //     //拼接数据
    //     htmlString = [htmlString stringByReplacingOccurrencesOfString:@"<!-- THREAD COMMENTBOTTOMADV CONTENT -->" withString:self.thread.bottomadv];
    // }

    //相关推荐
    var relatedrecommend = thread.relatedrecommend;
    relatedrecommend = null;
    if (relatedrecommend == null || relatedrecommend.isEmpty) {
      htmlString = htmlString.replaceAll(
          '<!-- THREAD RECOMMAND SHOW -->', 'display:none;');
    } else {
      // NSString *title = FKLocalizedString(@"Maybe you'll like it");
      // if (self.actionThread.special == 6) {
      //     title = FKLocalizedString(@"相关报告");
      // }
      // htmlString = [htmlString stringByReplacingOccurrencesOfString:@"<!-- THREAD RECOMMAND TITLE -->" withString:title];

      // if (self.hasNext) {
      //     htmlString = [htmlString stringByReplacingOccurrencesOfString:@"<!-- THREAD RECOMMAND SHOW -->" withString:@"display:none;"];
      // }
      // //拼接数据
      // NSString *relatedHtml = [FKThreadLoadTool getRelatedHtmlForThreadRelatedrecommends:relatedrecommend];
      // htmlString = [htmlString stringByReplacingOccurrencesOfString:@"<!-- THREAD RECOMMAND CONTENT -->" withString:relatedHtml];
    }

    //
    htmlString = htmlString.replaceAll(
        '<!-- THREAD GPRELATED SHOW -->', 'display:none;');

    // if (self.hasNext) {
    //     htmlString = [htmlString stringByReplacingOccurrencesOfString:@"<!-- THREAD COPYRIGHT SHOW -->" withString:@"display:none;"];
    // }
    // return htmlString;
    return htmlString;
  }

  static Future<String> _getReplyDetailPageHtmlString({
    required FKThreadModel thread,
    List<FKCommentModel>? goodComments,
    List<FKCommentModel>? comments,
    bool isThread = true,
    bool isWifi = false,
  }) async {
    if (comments.fkIsEmpty()) {
      return '';
    }
    //回复页面
    String template =
        await rootBundle.loadString('assets/web/comment_list.html');

    //夜间模式
    // if ([AppSettings sharedSettings].nightMode) {
    //     template = [template stringByReplacingOccurrencesOfString:@"FK_NIGHT_MODE_TYPE" withString:@"1"];
    // }else{
    //     template = [template stringByReplacingOccurrencesOfString:@"FK_NIGHT_MODE_TYPE" withString:@"0"];
    // }
    template = template.replaceAll('FK_NIGHT_MODE_TYPE', '0');

    if (goodComments != null && goodComments.isNotEmpty) {
      final goodReplies = await loadRepliesHtmlWithCommentList(
          thread: thread,
          list: goodComments,
          currenPage: 0,
          idIndex: 0,
          isThread: true,
          isGoodReply: true,
          isWifi: isWifi);
      final goodStr = '精彩评论&nbsp;<i>${goodComments.length}</i>';
      template =
          template.replaceAll('<!-- THREAD GOOD REPLY COUNT -->', goodStr);
      template =
          template.replaceAll('<!-- THREAD GOOD COMMENT LIST -->', goodReplies);
    } else {
      template =
          template.replaceAll('<!-- THREAD REPLY SHOW -->', 'margin-top:0;');
      template = template.replaceAll(
          '<!-- THREAD GOOD REPLY SHOW -->', 'display:none;');
    }
    if (comments != null && comments.isNotEmpty) {
      final replyHtml = await loadRepliesHtmlWithCommentList(
          thread: thread,
          list: comments,
          currenPage: 1,
          idIndex: 0,
          isThread: true,
          isGoodReply: true,
          isWifi: isWifi);
      // NSInteger count = comments.count;
      //   if (flag) {
      //       if (thread.replies > 0) {
      //           count = thread.replies;
      //       }
      //   }
      final titleStr = '全部评论&nbsp;<i>${thread.replies}</i>';
      template = template.replaceAll('<!-- THREAD REPLY COUNT -->', titleStr);
      template = template.replaceAll('<!-- THREAD COMMENT LIST -->', replyHtml);
    }
    return template;
  }

  //拼接所有评论内容
  static Future<String> loadRepliesHtmlWithCommentList({
    required FKThreadModel thread,
    required List<FKCommentModel> list,
    bool isWifi = true,
    int currenPage = 1,
    int idIndex = 0,
    bool isThread = true,
    bool isGoodReply = false,
  }) async {
    if (list.isEmpty) {
      return '';
    }
    String template =
        await rootBundle.loadString('assets/web/comment_reply.html');
    String html = '';

    //插入广告
    // if (thread && isThread){
    //     if (!thread.allComments) thread.allComments = [NSMutableArray array];
    //     if (!thread.withoutAdComments) thread.withoutAdComments = [NSMutableArray array];

    //     if (page == 1){
    //         [thread.allComments removeAllObjects];
    //         [thread.withoutAdComments removeAllObjects];
    //     }
    //     NSInteger lastCount = thread.allComments.count;
    //     [FKBaseViewModel baseInsertForCurrentList:thread.allComments newlist:comments page:page insertData:thread.commentAds withoutAdList:thread.withoutAdComments ignore:0 sepNum:0 randomNum:10 order:YES updatePv:YES];
    //     list = [self _getAddListForThread:thread page:page lastCount:lastCount];
    // }

    for (int index = 0; index < list.length; index++) {
      final comment = list[index];
      // NSString *commentHtml = nil;
      // if ([comment isKindOfClass:[FKLaunchAdModel class]]){
      //     FKLaunchAdModel *tmp = (FKLaunchAdModel *)comment;
      //     BOOL isClose = [FKAdPVModel todayAdClose:tmp.aid inFid:thread.fid];
      //     if (isClose) {
      //         continue;
      //     }
      //     //插入时候已经更新pv了
      //     NSString *adStr = [self _getThreadCommentWithAd:tmp];
      //     [html appendString:adStr];
      //     continue;
      // }else if ([comment isKindOfClass:[FKComment class]]){
      // }
      //拼接html
      final commentHtml = _getCommentHtmlWithTemplete(
        templete: template,
        comment: comment,
        thread: thread,
        idIndex: idIndex,
        isGoodReply: isGoodReply,
        isThread: isThread,
        isWifi: isWifi,
      );
      html = '$html$commentHtml';
      ++idIndex;
    }
    return html;
  }

  static String _getCommentHtmlWithTemplete({
    required String templete,
    required FKCommentModel comment,
    required FKThreadModel thread,
    int idIndex = 0,
    bool isGoodReply = false,
    bool isThread = true,
    bool isWifi = true,
  }) {
    String idStr;
    if (isGoodReply) {
      idStr = 'g_$idIndex';
    } else {
      idStr = 'c_$idIndex';
    }
    comment.htmlid = idStr;
    var html = templete;
    if (comment.avatar.fkIsNotEmpty()) {
      html = html.replaceAll('<!-- COMMENT AVATAR -->', comment.avatar ?? '');
    }
    html = html.replaceAll('<!--  COMMENT ITEM INDEX  -->', idStr);
    html = html.replaceAll('<!--  COMMENT AVATAR INDEX  -->', idStr);
    html = html.replaceAll('<!--  SEND FLOWER INDEX  -->', idStr);
    html = html.replaceAll('<!--  SHOW MORE INDEX  -->', idStr);

    if (comment.isGod == true) {
      html = html.replaceAll('<!--COMMENT GENDER SHOW -->', 'display:block;');
    } else {
      html = html.replaceAll('<!--COMMENT GENDER SHOW -->', 'display:none;');
    }
    if (comment.author.fkIsNotEmpty()) {
      html =
          html.replaceAll('<!-- COMMENT USER NAME -->', comment.author ?? '');
    }
    //是否显示楼主
    if (!isThread ||
        thread.authorid != comment.authorid ||
        comment.hidelz == true) {
      html = html.replaceAll('<!-- COMMENT AUTHOR SHOW-->', 'display:none;');
    }
    if (comment.hassm != 2) {
      html = html.replaceAll('<!-- COMMENT SM SHOW-->', 'display:none;');
    }
    if (comment.authentication == true) {
      html = html.replaceAll('<!-- COMMENT AUTH SHOW-->', 'display:block;');
    } else {
      html = html.replaceAll('<!-- COMMENT AUTH SHOW-->', 'display:none;');
    }
    if (comment.vipid.fkIsNotEmpty()) {
      final vipicon = FKEXString.vipImagePath(
          vipid: comment.vipid ?? 0, webload: true, full: true);
      html = html.replaceAll('<!-- COMMENT VIPICON IMG-->', vipicon);
    } else {
      html = html.replaceAll('<!-- COMMENT VIPICON SHOW-->', 'display:none;');
    }
    if (comment.avatarwidgetwear.fkIsURLLink()) {
      html = html.replaceAll(
          '<!-- COMMENT MEDAL IMG-->', comment.avatarwidgetwear ?? '');
      html = html.replaceAll('<!-- COMMENT MEDAL SHOW-->', '');
    } else {
      html = html.replaceAll('<!-- COMMENT MEDAL SHOW-->', 'display:none;');
    }
    final groupInfo = FKEXString.flyertGroupInfo(groupid: comment.groupid ?? 0);
    if (groupInfo.name.fkIsNotEmpty()) {
      html = html.replaceAll('<!-- COMMENT GROUP NAME -->', groupInfo.name);
    }
    if (comment.dateline.fkIsNotEmpty()) {
      final timeStr = FKEXString.formateTimeInterval(comment.dateline ?? 0);
      html = html.replaceAll('<!-- COMMENT DATALINE -->', timeStr);
    } else {
      html = html.replaceAll('<!-- COMMENT DATALINE -->', '');
    }
    if (comment.ipprovince.fkIsNotEmpty()) {
      html = html.replaceAll('<!-- COMMENT IP -->', comment.ipprovince ?? '');
    } else {
      html = html.replaceAll('<!-- COMMENT IP -->', '');
    }
    if (isThread) {
      html = html.replaceAll('<!-- FLOWER IMAGE -->', 'flowerImage$idStr');
      html = html.replaceAll(
          '<!-- FLOWER IMAGE COUNT -->', 'flowerImageCount$idStr');
      if (comment.isflower ?? false) {
        html = html.replaceAll(
            '<!-- COMMENT ISFLOWER -->', 'img/flower-light.png');
      } else {
        html = html.replaceAll('<!-- COMMENT ISFLOWER -->', 'img/flower.png');
      }
      if (comment.flowers.fkIsNotEmpty()) {
        html = html.replaceAll(
            '<!-- COMMENT FLOWER COUNT -->', '${comment.flowers ?? ' '}');
      } else {
        html = html.replaceAll('<!-- COMMENT FLOWER COUNT -->', ' ');
      }
    } else {
      html = html.replaceAll('<!--  SHOW FLOWER IMAGE  -->', 'display:none;');
      html = html.replaceAll('<!--  SHOW MORE ICON -->', 'display:none;');
    }
    html.replaceAll('<!--  SHOW BEST ANSER ID -->', 'showBest$idStr');
    if (!isThread || !(comment.isbest ?? false)) {
      html = html.replaceAll('<!--  SHOW BEST ANSER  -->', 'display:none;');
    }
    //屏蔽
    if (comment.inblacklist ?? false) {
      html = html.replaceAll('<!-- REPLY MESSAGE SHOW -->', 'display:none;');
      html = html.replaceAll('<!-- REPLY REFER PIC SHOW -->', 'display:none;');
    } else {
      html =
          html.replaceAll('<!-- REPLY MESSAGE BLOCK SHOW -->', 'display:none;');
      String? pic;
      if (comment.replyvid.fkIsNotEmpty()) {
        pic =
            FKEXString.getImageUrlWithObj(obj: comment.replyvid, suffix: '!k');
      }
      if (pic.fkIsNotEmpty()) {
        html =
            html.replaceAll('<!-- REPLY REFER PIC SHOW -->', 'display:block;');
        var srcStr = '<span>图片已删除</span>';
        final isUse = comment.replyvid.fkSafeBool('nowisused') ?? true;
        if (isUse) {
          final rIndex = '${idIndex}_r';
          srcStr = _getContentImageHtmlWithImageUrl(
            imageurl: pic ?? '',
            isWifi: isWifi,
            allowQuote: false,
            imageClass: 'commentImage',
            imageIndex: rIndex,
            shareImage: false,
          );
          srcStr = '<div class="refer-pic-cover">$srcStr</div>';
        }
        html = html.replaceAll('<!-- REPLY REFER CONTENT -->', srcStr);
      } else {
        html =
            html.replaceAll('<!-- REPLY REFER PIC SHOW -->', 'display:none;');
      }
    }
    if ((comment.toinblacklist ?? false) &&
        !(comment.replypidhidden ?? false)) {
      //无内容优先级高于屏蔽
      html = html.replaceAll('<!-- REPLY PHRASE SHOW -->', 'display:none;');
    } else {
      html =
          html.replaceAll('<!-- REPLY PHRASE BLOCK SHOW -->', 'display:none;');
    }
    if (comment.message.fkIsNotEmpty()) {
      var message = _getCommentDisplayStringWithComment(
        comment: comment,
        idIndex: idIndex,
        isWifi: isWifi,
        indexString: idStr,
      );
      if (comment.subject.fkIsNotEmpty()) {
        message =
            '<h4 class="comment_margin_subject">${comment.subject ?? ''}</h4>$message';
      }
      html = html.replaceAll('<!-- COMMENT MESSAGE -->', message);

      if (comment.authorid == 81680) {
        html = html.replaceAll('<!-- REPLY AI INFO SHOW -->', '');
      } else {
        html = html.replaceAll('<!-- REPLY AI INFO SHOW -->', 'display:none;');
      }

      final showToAuth =
          comment.toauthor.fkIsNotEmpty() && comment.tomessage.fkIsNotEmpty();
      if (comment.replypidhidden ?? false) {
        html = html.replaceAll('<!-- COMMENT TO MESSAGE  -->', '评论内容不可见');
      } else if (showToAuth) {
        final toAuthor = '${comment.toauthor ?? ''}：';
        html = html.replaceAll('<!-- COMMENT REPLY AUTHOR  -->', toAuthor);

        final msg = _getCommentReferWithComment(
            model: comment,
            idIndex: idIndex,
            isWifi: isWifi,
            indexString: idStr);
        html = html.replaceAll('<!-- COMMENT TO MESSAGE  -->', msg);
      } else {
        html = html.replaceAll('<!-- REPLY PHRASE SHOW -->', 'display:none;');
      }
    }
    return html;
  }

  static String _getCommentReferWithComment({
    required FKCommentModel model,
    int idIndex = 0,
    bool isWifi = true,
    String? indexString,
  }) {
    var msg = model.tomessage ?? '';
    msg = msg.fkDeleteEditTime();
    msg = msg.fkDeleteAttach();
    msg = msg.fkDeleteAtext();
    //删除多余的换行
    while (msg.endsWith('\r\n')) {
      msg = msg.substring(0, msg.length - 2);
    }
    msg = msg.fkDeleteSuffixNl2pHtml();
    if (model.quotereplyvid.fkIsNotEmpty()) {
      final isuse = model.quotereplyvid.fkSafeBool('nowisused') ?? true;
      final img = model.quotereplyvid.fkSafeString('imageurl') ?? '';
      if (isuse) {
        msg = '$msg<span class="quote_referimg" url="$img">[引用图片]</span>';
      } else {
        msg = '$msg[图片已删除]';
      }
    }
    return msg;
  }

  static String _getCommentDisplayStringWithComment({
    required FKCommentModel comment,
    int idIndex = 0,
    bool isWifi = true,
    String? indexString,
  }) {
    var message = _filterMessageHtmlWithMessage(comment.message ?? '');
    message = _convertMessageSmileyImage(message);
    //注入代码问题
    if (message.contains('<script>') && message.contains('</script>')) {
      message.replaceAll('<script>', '&#60;script&#62;');
      message.replaceAll('</script>', '&#60;/script&#62;');
    }
    //attaches
    int imageIndex = 1;

    String imgHtml = "";
    List<FKAttachmentModel> realImages = [];
    List<FKAttachmentModel> attachs = [];
    if (comment.attachments.fkIsNotEmpty()) {
      attachs.addAll(comment.attachments!);
    }
    const classString = 'commentImage comment-image-list';

    //应该根据文本内容 去修改attachment中的内容
    RegExp reg = RegExp(r'\[attach\]([0-9]+)\[/attach\]',
        caseSensitive: true, multiLine: true);

    message = message.replaceAllMapped(reg, (Match match) {
      // final attachString = message.substring(match.start, match.end);
      final idString = match.group(1) ?? '';
      final imgId = int.tryParse(idString);
      if (imgId == null || imgId == 0) {
        return '';
      }
      //查找对应的dic
      FKAttachmentModel? imageData;
      for (var ele in attachs) {
        if (ele.aid == imgId) {
          imageData = ele;
          break;
        }
      }
      if (imageData == null) {
        return '';
      }
      var imageurl = imageData?.imageurl;
      if (imageurl == null || imageurl.isEmpty) {
        return '';
      }
      imageurl = FKEXString.kImageUrl(imageurl);
      //替换
      final value = '$indexString-$imageIndex';
      var srcString = _getContentImageHtmlWithImageUrl(
        imageurl: imageurl,
        isWifi: isWifi,
        allowQuote: false,
        imageClass: classString,
        imageIndex: value,
        shareImage: false,
      );
      imgHtml = '$imgHtml$srcString';
      ++imageIndex;
      attachs.remove(imageData);
      realImages.add(imageData);
      return '';
    });
    //更新图片列表
    comment.attachments = realImages;
    if (imageIndex == 2) {
      //只有一个
      imgHtml =
          imgHtml.replaceAll(classString, 'commentImage comment-images-single');
    }

    // //删除空的atext
    message = message.fkDeleteEmptyAtexthtml();
    message = message.fkDeleteSuffixNl2pHtml();
    if (imgHtml.isNotEmpty) {
      return '$message<div class="comment-images-container">$imgHtml</div>';
    }
    return message;
  }

  static String _filterMessageHtmlWithMessage(String message) {
    return message;
    // if (string.length == 0) {
    //       return nil;
    //   }

    //   NSRegularExpression *regularExpretion=[NSRegularExpression regularExpressionWithPattern:@"<img[^>]*>" options:0 error:nil];
    //   NSArray<NSTextCheckingResult *> *array = [regularExpretion matchesInString:string options:kNilOptions range:NSMakeRange(0, string.length)];

    //   NSString *smilePath = [FK_UpYUN_URL_HOST stringByAppendingString:@"/static/image/smiley/"];
    //   for (NSTextCheckingResult *result in array) {
    //       NSString *message = [string substringWithRange:result.range];
    //       if (message && ![message containsString:smilePath]) {
    //           [string stringByReplacingOccurrencesOfString:message withString:@""];
    //       }
    //   }
    //   return string;
  }

  static String _convertMessageSmileyImage(String message) {
    return message;
    // if (message.length == 0) {
    //       return message;
    //   }
    //   NSArray *images = [self parseHtmlImage:message];
    //   NSString *str = message;
    //   for (EmojiImage *image in images) {
    //       NSRange range = [image.src rangeOfString:@"image/smiley"];
    //       if (range.location != NSNotFound) {
    //           NSString *imgTag = [NSString stringWithFormat:@"<img src=\"%@\" class=\"small\">", image.src];
    //           str = [str stringByReplacingOccurrencesOfString:image.tag withString:imgTag];
    //       }
    //   }
    //   return str;
  }

  static Future<String> _appendHtmlWithThread({
    required FKThreadModel thread,
    bool hasComment = false,
    bool isWifi = true,
    bool shareImage = false,
  }) async {
    String html = await rootBundle.loadString('assets/web/thread_detail.html');
    // //夜间模式
    // if ([AppSettings sharedSettings].nightMode) {
    //     html = [html stringByReplacingOccurrencesOfString:@"FK_NIGHT_MODE_TYPE" withString:@"1"];
    // }else{
    //     html = [html stringByReplacingOccurrencesOfString:@"FK_NIGHT_MODE_TYPE" withString:@"0"];
    // }
    // html = [html stringByReplacingOccurrencesOfString:@"FK_TEXT_SIZE" withString:[NSString stringWithFormat:@"%ld", (long)[AppSettings sharedSettings].textSize]];
    html = html.replaceAll('FK_NIGHT_MODE_TYPE', '0');
    html = html.replaceAll('FK_TEXT_SIZE', '1');

    //封面图  <!-- ARTICLE COVER BTN STRING -->
    if (shareImage && !thread.attachments.fkIsEmpty()) {
      html =
          html.replaceAll('<!-- ARTICLE COVER BTN SHOW -->', 'display:none;');
      final imageurl = FKEXString.suffixImageUrl(
          thread.attachments?.first.imageurl,
          suffix: '!k');
      html = html.replaceAll('<!-- ARTICLE COVER URL -->', imageurl);
      html = html.replaceAll('<!-- ARTICLE COVER SHOW -->', "display:block;");
    } else {
      html = html.replaceAll('<!-- ARTICLE COVER SHOW -->', "display:none;");
    }
    //好价内容
    // if (thread.goods) {
    //<!-- THREAD GOOD PRICE CONTENT -->
    //     html = [self _getHtmlForGoodPrice:thread html:html shareImage:shareImage];
    // }else{
    //     html = [html stringByReplacingOccurrencesOfString:@"<!-- THREAD GOOD PRICE SHOW -->" withString:@"display:none;"];
    //     html = [html stringByReplacingOccurrencesOfString:@"<!-- THREAD GOOD PRICE CORRECTION SHOW -->" withString:@"display:none;"];
    //     html = [html stringByReplacingOccurrencesOfString:@"<!-- THREAD SUBJECT SHOW -->" withString:@"display:block;"];
    //     html = [html stringByReplacingOccurrencesOfString:@"<!-- THREAD SUBJECT -->" withString:[self _threadSubjectWithArticle:nil thread:thread]];
    // }
    html = html.replaceAll('<!-- THREAD GOOD PRICE CONTENT -->', '');
    html = html.replaceAll(
        '<!-- THREAD GOOD PRICE CORRECTION SHOW -->', 'display:none;');
    html = html.replaceAll('<!-- THREAD SUBJECT SHOW -->', 'display:block;');
    html = html.replaceAll(
        '<!-- THREAD SUBJECT -->', _subjectHtmlWithModel(thread));

    // //回复威望奖励
    html = html.replaceAll('<!-- THREAD NEWUSER SHOW -->', 'display:none;');

    //小编注
    if (!thread.xiaobianzhu.fkIsEmpty() && !thread.pushedaid.fkIsEmpty()) {
      final content = '小编注：${thread.xiaobianzhu ?? ''}';
      html = html.replaceAll('<!-- THREAD XIAOBIANZHU CONTENT -->', content);
      html =
          html.replaceAll('<!-- THREAD XIAOBIANZHU SHOW -->', 'display:block;');
    } else {
      html =
          html.replaceAll('<!-- THREAD XIAOBIANZHU SHOW -->', 'display:none;');
    }

    //专栏
    if (!thread.zhuanlans.fkIsEmpty()) {
      final result = _getZhuanlanContentWithList(thread.zhuanlans);
      html =
          html.replaceAll('<!-- THREAD ZUANKAN TOP SHOW -->', 'display:flex;');
      html = html.replaceAll(
          '<!-- THREAD ZUANKAN BOTTOM SHOW -->', 'display:block;');

      html =
          html.replaceAll('<!-- THREA ZUANKAN TOP NAME -->', result.topString);
      html = html.replaceAll(
          '<!-- THREAD ZUANKAN BOTTOM CONTENT -->', result.html);
    } else {
      html =
          html.replaceAll('<!-- THREAD ZUANKAN TOP SHOW -->', 'display:none;');
      html = html.replaceAll(
          '<!-- THREAD ZUANKAN BOTTOM SHOW -->', 'display:none;');
    }
    if (thread.author.fkIsNotEmpty()) {
      html = html.replaceAll('<!-- THREAD USER NAME -->', thread.author ?? '');
    }
    if (thread.hassm == 2) {
      html = html.replaceAll('<!-- THREAD SM SHOW-->', 'display:block;');
    } else {
      html = html.replaceAll('<!-- THREAD SM SHOW-->', 'display:none;');
    }

    if (!thread.vipid.fkIsEmpty()) {
      final vipIcon = FKEXString.vipImagePath(
          vipid: thread.vipid ?? 0, webload: true, full: true);
      html = html.replaceAll('<!-- THREAD VIPICON IMG-->', vipIcon);
      html = html.replaceAll('<!-- THREAD VIPICON SHOW-->', 'display:block;');
    } else {
      html = html.replaceAll('<!-- THREAD VIPICON IMG-->', '');
      html = html.replaceAll('<!-- THREAD VIPICON SHOW-->', 'display:none;');
    }

    if (thread.avatarwidgetwear.fkIsURLLink()) {
      html = html.replaceAll(
          '<!-- THREAD MEDAL IMG-->', thread.avatarwidgetwear ?? '');
      html = html.replaceAll('<!-- THREAD MEDAL SHOW-->', 'display:block;');
    } else {
      html = html.replaceAll('<!-- THREAD MEDAL IMG-->', '');
      html = html.replaceAll('<!-- THREAD MEDAL SHOW-->', 'display:none;');
    }

    final groupInfo = FKEXString.flyertGroupInfo(groupid: thread.groupId ?? 0);

    if (!groupInfo.name.fkIsEmpty()) {
      html = html.replaceAll('<!-- THREAD GROUP NAME -->', groupInfo.name);
    }

    // dbdateline
    // dateline

    int dateline = thread.dbdateline ?? thread.dateline ?? 0;
    String dateStr = '';

    if (shareImage) {
      dateStr = FKEXString.dateFormatInterval(dateline);
    } else {
      dateStr = FKEXString.formateTimeInterval(dateline);
    }
    html = html.replaceAll('<!-- THREAD DATELINE -->', dateStr);

    if (!thread.ipprovince.fkIsEmpty()) {
      html = html.replaceAll('<!-- THREAD IP -->', thread.ipprovince ?? '');
    } else {
      html = html.replaceAll('<!-- THREAD IP -->', '');
    }

    bool isAuthor = false;
    //取消关注按钮
    html =
        html.replaceAll('<!-- THREAD AUTHOR USERBTN SHOW -->', 'display:none;');
    if (isAuthor || shareImage) {
      html = html.replaceAll(
          '<!-- THREAD USERINFO ATTEN SHOW -->', 'display:none;');
      html = html.replaceAll(
          '<!-- THREAD USERINFO ATTENED SHOW -->', 'display:none;');
    } else {
      if (thread.isfollow ?? false) {
        html = html.replaceAll(
            '<!-- THREAD USERINFO ATTEN SHOW -->', 'display:none;');
        html = html.replaceAll(
            '<!-- THREAD USERINFO ATTENED SHOW -->', 'display:flex;');
      } else {
        html = html.replaceAll(
            '<!-- THREAD USERINFO ATTEN SHOW -->', 'display:flex;');
        html = html.replaceAll(
            '<!-- THREAD USERINFO ATTENED SHOW -->', 'display:none;');
      }
      html = html.replaceAll('<!-- THREAD USERINFO ATTEN TITLE -->', '关注');
    }

    if (thread.hot == 0) {
      //热帖
      html = html.replaceAll('<!-- THREAD HOT SHOW -->', 'display:none;');
    } else {
      html =
          html.replaceAll('<!-- THREAD HOT SHOW -->', 'display:inline-flex;');

      String heats = "999+";
      if ((thread.heats ?? 0) <= 999) {
        heats = '${thread.heats ?? ''}';
      }
      html = html.replaceAll('<!-- THREAD HOT CONTENT -->', heats);
    }

    if (thread.digest == 0) {
      //精华
      html = html.replaceAll('<!-- THREAD DIGEST SHOW -->', 'display:none;');
    } else {
      html = html.replaceAll(
          '<!-- THREAD DIGEST SHOW -->', 'display:inline-flex;');
    }

    if (thread.pushedaid == 0) {
      //好文
      html =
          html.replaceAll('<!-- THREAD GOODARTICLE SHOW -->', 'display:none;');
      html =
          html.replaceAll('<!-- THREAD GOOD REWARD SHOW -->', 'display:none;');
    } else {
      if ((thread.pushedaidreward ?? 0) > 0) {
        html = html.replaceAll(
            '<!-- THREAD GOODARTICLE SHOW -->', 'display:none;');
        html = html.replaceAll('<!-- THREAD GOOD REWARD NUM -->',
            '${thread.pushedaidreward ?? 0}');
        html =
            html.replaceAll('<!-- THREAD GOOD REWARD SHOW -->', 'inline-flex;');
      } else {
        html = html.replaceAll(
            '<!-- THREAD GOOD REWARD SHOW -->', 'display:none;');
      }
    }

    if (!thread.avatar.fkIsEmpty()) {
      //...
      html = html.replaceAll('<!--  THREAD AVATAR INDEX  -->', '-1');
      html =
          html.replaceAll('<!-- THREAD USER AVATAR -->', thread.avatar ?? '');
    } else {
      html = html.replaceAll('<!--  THREAD AVATAR INDEX  -->', '');
      html = html.replaceAll('<!-- THREAD USER AVATAR -->', '');
    }

    if (thread.avatarwidget.fkIsURLLink()) {
      html = html.replaceAll(
          '<!-- THREAD USER AVATAR WIDGET -->', thread.avatarwidget ?? '');
      html = html.replaceAll(
          '<!-- THREAD USER AVATAR WIDGET SHOW -->', 'display:block;');
    } else {
      html = html.replaceAll(
          '<!-- THREAD USER AVATAR WIDGET SHOW -->', 'display:none;');
    }

    if (thread.avatarwidgetelse.fkIsURLLink()) {
      html = html.replaceAll(
          '<!-- THREAD AUTHOR USERTAG LINK -->', thread.avatarwidgetelse ?? '');
      html = html.replaceAll(
          '<!-- THREAD AUTHOR USERTAG SHOW -->', 'display:inline-flex;');
    } else {
      html = html.replaceAll(
          '<!-- THREAD AUTHOR USERTAG SHOW -->', 'display:none;');
    }

    if (thread.isgod ?? false) {
      html = html.replaceAll('<!-- GOD SHOW -->', 'display:block;');
    } else {
      html = html.replaceAll('<!-- GOD SHOW -->', 'display:none;');
    }

    bool forumIsHotelClock = thread.fid == FkConstant.hotelClockFid;

    if (!thread.location.fkIsEmpty()) {
      if (forumIsHotelClock) {
        html = html.replaceAll(
            '<!-- THREAD LOCATION TOP SHOW -->', 'display:inline-block;');
        html = html.replaceAll(
            '<!-- THREAD LOCATION BOTTOM SHOW -->', 'display:none;');
      } else {
        html = html.replaceAll(
            '<!-- THREAD LOCATION TOP SHOW -->', 'display:none;');
        html = html.replaceAll(
            '<!-- THREAD LOCATION BOTTOM SHOW -->', 'display:inline-block;');
      }
      html = html.replaceAll('<!-- THREAD LOCATION -->', thread.location ?? '');
    } else {
      html =
          html.replaceAll('<!-- THREAD LOCATION TOP SHOW -->', 'display:none;');
      html = html.replaceAll(
          '<!-- THREAD LOCATION BOTTOM SHOW -->', 'display:none;');
    }
    String message = thread.message ?? '';
    //表格
    if (message.contains('class="t_table"')) {
      message = _dealTableHtml(message);
    }

    //推荐 video  以后再加
    // if (thread.videos.count > 0 && [message containsString:@"class=\"video\""] && thread.digestmoderator && !forumIsHotelClock && !shareImage) {
    //     message = [self _replaceThreadVideoWithMessage:message thread:thread];
    // }

    if (!message.fkIsEmpty()) {
      message = message.replaceAll('border="0"', 'class="small"');
      final attachments = thread.attachments;
      if (attachments is List<FKAttachmentModel>) {
        const imgClass = 'contentImage';
        for (int index = 0; index < attachments.length; index++) {
          final model = attachments[index];
          final attachString = '[attach]${model.aid ?? 0}[/attach]';

          final imgUrl = FKEXString.kImageUrl(model.imageurl);
          final imgIndex = '$imgClass$index';
          String srcString = _getContentImageHtmlWithImageUrl(
            imageurl: imgUrl,
            isWifi: isWifi,
            allowQuote: true,
            imageClass: imgClass,
            imageIndex: imgIndex,
            shareImage: shareImage,
          );
          if ((model.imageurl ?? '').endsWith('.attach')) {
            //附件不显示
            srcString = '';
          }
          message = message.replaceAll(attachString, srcString);
        }
      }
    }

    //link
    if (!message.fkIsEmpty()) {
      // NSArray *gpLinks = nil;
      // NSArray *shopLinks = nil;
      // message = [FKThreadBaseModel analysisMessageForFlyerLink:message flyertids:nil shopLinks:&gpLinks newShopLinks:&shopLinks];
      // thread.gpLinks = gpLinks;
      // thread.shopLinks = shopLinks;

      // if (thread.goods) {
      //     html = [html stringByReplacingOccurrencesOfString:@"<!-- THREAD GOODS RECOMMEND REASON SHOW-->" withString:@"display:block;"];

      //     html = [html stringByReplacingOccurrencesOfString:@"<!-- THREAD GOODS RECOMMEND REASON CONTENT -->" withString:message];
      // }else{
      html = html.replaceAll(
          '<!-- THREAD GOODS RECOMMEND REASON SHOW-->', 'display:none;');
      html = html.replaceAll('<!-- THREAD CONTENT -->', message);
      // }
    } else {
      html = html.replaceAll(
          '<!-- THREAD GOODS RECOMMEND REASON SHOW-->', 'display:none;');
    }

    // //topic 广告
    // if (thread.topicAds.count > 0) {
    //     html = [html stringByReplacingOccurrencesOfString:@"<!-- THREAD TOPIC AD SHOW -->" withString:@"display:block;"];

    //     NSString *topicAds = [self getTopicAdContentWithList:thread.topicAds];
    //     if (topicAds) {
    //         html = [html stringByReplacingOccurrencesOfString:@"<!-- THREAD TOPIC ADS CONTENT -->" withString:topicAds];
    //     }
    // }else{
    //   html = html.replaceAll('<!-- THREAD TOPIC AD SHOW -->', 'display:none;');
    // }
    html = html.replaceAll('<!-- THREAD TOPIC AD SHOW -->', 'display:none;');

    //投票数据
    // if (thread.pollString.length > 0) {
    //     html = [html stringByReplacingOccurrencesOfString:@"<!-- THREAD POLL LIST -->" withString:thread.pollString];
    // }else{
    //     html = [html stringByReplacingOccurrencesOfString:@"<!-- THREAD POLL LIST -->" withString:@"null"];
    // }
    html = html.replaceAll('<!-- THREAD POLL LIST -->', 'null');

    // html.replaceAll('<!-- COMMENT GUIDE TIPS SHOW -->', 'display:none;');
    // if (hasComment) {
    //   html =
    //       html.replaceAll('<!-- COMMENT GUIDE TIPS SHOW -->', 'display:none;');
    // } else {
    //   html =
    //       html.replaceAll('<!-- COMMENT GUIDE TIPS SHOW -->', 'display:block;');
    // }

    // if (thread.bestable && hasComment && !shareImage) {
    //     html = [html stringByReplacingOccurrencesOfString:@"<!-- BEST ANSWER TITLE -->" withString:FKLocalizedString(@"Please click back to set the best answer, encourage enthusiastic members!")];
    //     html = [html stringByReplacingOccurrencesOfString:@"<!-- BEST ANSWER PROMPT -->" withString:@"display:block;"];
    // }else{
    //     html = [html stringByReplacingOccurrencesOfString:@"<!-- BEST ANSWER PROMPT -->" withString:@"display:none;"];
    // }
    html = html.replaceAll('<!-- BEST ANSWER PROMPT -->', 'display:none;');

    //tags
    // if (thread.plusTags.count > 0 && thread.special != 6 && !shareImage) {

    //     html = [html stringByReplacingOccurrencesOfString:@"<!-- THREAD REFER SHOW -->" withString:@"display:block;"];
    //     NSString *refrer = [self _getThreadReferContentWithData:thread.plusTags];
    //     if (refrer.length > 0) {
    //         html = [html stringByReplacingOccurrencesOfString:@"<!-- THREAD REFER CONTENT -->" withString:refrer];
    //     }
    //     if (thread.plusTags.count > 3) {

    //         html = [html stringByReplacingOccurrencesOfString:@"<!-- THREAD LOOK MORE CONTENT -->" withString:@"<li class=\"look-more\" id=\"mentionMore\">展开更多<i class=\"arrow-down\"></i></li><li class=\"look-more\" id=\"mentionPackUp\">收起<i class=\"arrow-up\"></i></li>"];
    //     }
    // }else{
    //     html = html.replaceAll('<!-- THREAD REFER SHOW -->', 'display:none;');
    // }
    html = html.replaceAll('<!-- THREAD REFER SHOW -->', 'display:none;');

    //话题
    // if ((thread.topic || thread.otherTopics.count > 0) && !shareImage) {
    //     FKThreadTopic *topicObj = thread.topic;
    //     if (!topicObj) {
    //         topicObj = thread.otherTopics.firstObject;
    //     }
    //     if (topicObj.name.length > 0) {
    //         html = [html stringByReplacingOccurrencesOfString:@"<!-- THREAD TOPIC NAME -->" withString:[topicObj localizableNameHant:[AppSettings sharedSettings].languageHant]];
    //     }
    //     if (topicObj.views > 0 || topicObj.users > 0) {
    //         NSString *views = nil;

    //         views = [NSString stringWithFormat:@"%@%@%@    %@%@%@", FKLocalizedString(@"Browse"),[@(topicObj.views) stringValue],FKLocalizedString(@"Ci"), FKLocalizedString(@"participation"),[@(topicObj.users) stringValue],FKLocalizedString(@"People")];

    //         if (views.length > 0) {
    //             html = [html stringByReplacingOccurrencesOfString:@"<!-- THREAD TOPIC VIEWS -->" withString:views];
    //         }
    //     }else{
    //         html = [html stringByReplacingOccurrencesOfString:@"<!-- THREAD TOPIC COMMENTS -->" withString:@""];
    //     }
    //     if (topicObj.permission == 2) {
    //         html = [html stringByReplacingOccurrencesOfString:@"<!-- THREAD TOPIC FROM NAME -->" withString:FKLocalizedString(@"From activity")];
    //     }else if (topicObj.permission == 1){
    //         html = [html stringByReplacingOccurrencesOfString:@"<!-- THREAD TOPIC FROM NAME -->" withString:FKLocalizedString(@"From topic")];
    //     }else{
    //         html = [html stringByReplacingOccurrencesOfString:@"<!-- THREAD TOPIC FROM NAME -->" withString:FKLocalizedString(@"From project")];
    //     }
    // }else{
    //     html = html.replaceAll('<!-- THREAD TOPIC SHOW -->', 'display:none;');
    // }
    html = html.replaceAll('<!-- THREAD TOPIC SHOW -->', 'display:none;');

    //tag广告
    if (!thread.tagadv.fkIsEmpty() && !shareImage) {
      html = html.replaceAll('<!-- ARTICLE TAGADV SHOW -->', 'display:block;');
      html =
          html.replaceAll('<!-- THREAD MESSAGE TAGAD -->', thread.tagadv ?? '');
    } else {
      html = html.replaceAll('<!-- ARTICLE TAGADV SHOW -->', 'display:none;');
    }

    //其他广告
    if (shareImage) {
      html = html.replaceAll('<!-- THREAD AD SHOW -->', 'display:none;');
      html = html.replaceAll('<!-- VIDEO AD SHOW -->', 'display:none;');
      html = html.replaceAll('<!-- PINGYOU AD SHOW -->', 'display:none;');
    } else {
      html = html.replaceAll('<!-- THREAD AD SHOW -->', 'display:none;');

      // //广告展示  优先级 视频 > middle > 品友
      // if (thread.videoAd) {
      //     //视频广告
      //     html = [html stringByReplacingOccurrencesOfString:@"<!-- VIDEO AD SHOW -->" withString:@"display:block;"];
      //     html = [html stringByReplacingOccurrencesOfString:@"<!-- PINGYOU AD SHOW -->" withString:@"display:none;"];

      //     html = [html stringByReplacingOccurrencesOfString:@"<!-- VIDEO AD IMAGE -->" withString:thread.videoAd.imageurl];
      //     html = [html stringByReplacingOccurrencesOfString:@"<!-- VIDEO AD SOURCE -->" withString:thread.videoAd.videourl];
      //     //下面条
      //     if (thread.videoAd.videomessage.length > 0) {
      //         html = [html stringByReplacingOccurrencesOfString:@"<!-- VIDEO AD TITLE -->" withString:thread.videoAd.videomessage];
      //         if (thread.videoAd.videobutton.length > 0) {
      //             html = [html stringByReplacingOccurrencesOfString:@"<!-- VIDEO AD BUTTON -->" withString:thread.videoAd.videobutton];
      //         }
      //     }else{
      //         html = [html stringByReplacingOccurrencesOfString:@"<!-- VIDEO AD TITLE SHOW -->" withString:@"display:none;"];
      //     }
      // }else if (thread.middleadv.length > 0) {
      //     html = [html stringByReplacingOccurrencesOfString:@"<!-- VIDEO AD SHOW -->" withString:@"display:none;"];
      //     html = [html stringByReplacingOccurrencesOfString:@"<!-- PINGYOU AD SHOW -->" withString:@"display:none;"];

      //     html = [html stringByReplacingOccurrencesOfString:@"<!-- THREAD MESSAGE AD -->" withString:thread.middleadv];
      // }else if (thread.pinyouAd){
      //     //展示品友
      //     html = [html stringByReplacingOccurrencesOfString:@"<!-- VIDEO AD SHOW -->" withString:@"display:none;"];
      //     html = [html stringByReplacingOccurrencesOfString:@"<!-- PINGYOU AD SHOW -->" withString:@"display:block;"];
      //     //计算高度
      //     CGFloat height = (SCREEN_WIDTH - 26)/thread.pinyouAd.w*thread.pinyouAd.h * SCREEN_SCALE;
      //     html = [html stringByReplacingOccurrencesOfString:@"<!-- PINGYOU AD HEIGHT -->" withString:[NSString stringWithFormat:@"%f", height]];
      //     html = [html stringByReplacingOccurrencesOfString:@"<!-- ARTICLE PINGYOU AD -->" withString:thread.pinyouAd.adm];
      // }else{
      //     if (qqAd) {
      //         *qqAd = YES;
      //     }
      //     //隐藏广告内标签
      //     html = [html stringByReplacingOccurrencesOfString:@"<!-- VIDEO AD SHOW -->" withString:@"display:none;"];
      //     html = [html stringByReplacingOccurrencesOfString:@"<!-- PINGYOU AD SHOW -->" withString:@"display:none;"];
      // }
      html = html.replaceAll('<!-- VIDEO AD SHOW -->', 'display:none;');
      html = html.replaceAll('<!-- PINGYOU AD SHOW -->', 'display:none;');
    }

    //用户信息和打赏
    if (shareImage) {
      html = html.replaceAll('<!-- THREAD USERINFO SHOW -->', 'display:none;');
    } else {
      html = html.replaceAll('<!-- THREAD USERINFO SHOW -->', 'display:block;');
    }
    //用户信息
    // if (thread.pushedaid == 0 || thread.haowenThreads.count == 0) {//非好文
    //     html = [html stringByReplacingOccurrencesOfString:@"<!-- THREAD USERBOX SHOW -->" withString:@"display:none;"];
    // }else{
    //     html = [html stringByReplacingOccurrencesOfString:@"<!-- THREAD USERINFO TITLE -->" withString:FKLocalizedString(@"Pay attention to the author. They don't miss a good post")];

    //     html = [html stringByReplacingOccurrencesOfString:@"<!-- THREAD USERBOX SHOW -->" withString:@"display:block;"];

    //     if (thread.face.length > 0) {
    //         html = [html stringByReplacingOccurrencesOfString:@"<!-- THREAD USERINFO AVATAR -->" withString:thread.face];
    //     }else{
    //         html = [html stringByReplacingOccurrencesOfString:@"<!-- THREAD USERINFO AVATAR -->" withString:@"img/avatar_default.png"];
    //     }
    //     if (thread.author.length > 0) {
    //         html = [html stringByReplacingOccurrencesOfString:@"<!-- THREAD USERINFO USERNAME -->" withString:thread.author];
    //     }

    //     html = [html stringByReplacingOccurrencesOfString:@"<!-- THREAD USERINFO THREADS -->" withString:[NSString stringWithFormat:@"%@%lu", FKLocalizedString(@"Threads"), (unsigned long)thread.authorThreads]];
    //     html = [html stringByReplacingOccurrencesOfString:@"<!-- THREAD USERINFO FLOWERS -->" withString:[NSString stringWithFormat:@"%@%lu", FKLocalizedString(@"Flowers"), (unsigned long)thread.authorFlowers]];
    //     html = [html stringByReplacingOccurrencesOfString:@"<!-- THREAD USERINFO FANS -->" withString:[NSString stringWithFormat:@"%@%lu", FKLocalizedString(@"Follows"), (unsigned long)thread.authorFollower]];

    //     if (groupicon.length > 0) {
    //         groupicon = [groupicon stringByAppendingString:@".png"];
    //         html = [html stringByReplacingOccurrencesOfString:@"<!-- THREAD USERINFO GRADE -->" withString:groupicon];
    //     }

    //     NSString *vipfull = @"";
    //     if (thread.vipid > 0 && threadGroupType != 4) {
    //         vipfull = [[FKUser getVipImageNameWithVipid:thread.vipid full:YES] stringByAppendingString:@".png"];
    //     }
    //     html = [html stringByReplacingOccurrencesOfString:@"<!-- THREAD USERINFO VIP -->" withString:vipfull];

    //     //更多好文
    //     if (thread.haowenThreads.count > 0) {
    //         html = [html stringByReplacingOccurrencesOfString:@"<!-- THREAD MORE HAOWEN SHOW -->" withString:@"display:block;"];
    //         html = [html stringByReplacingOccurrencesOfString:@"<!-- THREAD TAMORETHREAD TITLE -->" withString:FKLocalizedString(@"More from him")];

    //         html = [html stringByReplacingOccurrencesOfString:@"<!-- THREAD MORE HAOWEN LIST -->" withString:[self getHaoWenStringWithArray:[thread localizableHaoWenThreadsHant:[AppSettings sharedSettings].languageHant]]];
    //     }else{
    //         html = [html stringByReplacingOccurrencesOfString:@"<!-- THREAD MORE HAOWEN SHOW -->" withString:@"display:none;"];
    //     }
    // }
    html = html.replaceAll('<!-- THREAD USERBOX SHOW -->', 'display:none;');

    // if (thread.goods) {
    //     html = [html stringByReplacingOccurrencesOfString:@"<!-- THREAD REWARD TITLE -->" withString:FKLocalizedString(@"Think it's worth it? Send flowers for encouragement!")];
    // }else{
    //     html = [html stringByReplacingOccurrencesOfString:@"<!-- THREAD REWARD TITLE -->" withString:FKLocalizedString(@"What the author writes is very laborious, encourage!")];
    // }
    html = html.replaceAll('<!-- THREAD REWARD TITLE -->', '作者写的很辛苦，鼓励一下吧！');

    //分享
    String shareString = '分享';
    if (!thread.sharetimes.fkIsEmpty()) {
      shareString = '$shareString  ${thread.sharetimes ?? 0}';
    }
    html = html.replaceAll('<!-- THREAD SHARE TEXT -->', shareString);

    //打赏
    // if (![[FKApiService sharedService] isUserAvailable]) {
    //     html = [html stringByReplacingOccurrencesOfString:@"<!-- THREAD REWARD SHOW -->" withString:@"display:none;"];
    // }else{
    //     html = [html stringByReplacingOccurrencesOfString:@"<!-- THREAD REWARD SHOW -->" withString:@"display:inline-flex;"];

    //     NSString *rewardString = FKLocalizedString(@"Reward");
    //     if (thread.rewardCount > 0) {
    //         rewardString = [rewardString stringByAppendingFormat:@"  %lu", (unsigned long)thread.rewardCount];
    //     }
    //     html = [html stringByReplacingOccurrencesOfString:@"<!-- THREAD REWARD TEXT -->" withString:rewardString];
    // }
    html = html.replaceAll('<!-- THREAD REWARD SHOW -->', 'display:none;');

    //送花
    String flowerString = '送花';
    if (!thread.flowers.fkIsEmpty()) {
      flowerString = '$flowerString  ${thread.flowers ?? 0}';
    }
    html = html.replaceAll('<!-- THREAD FLOWER TEXT -->', flowerString);

    // //打赏评分记录
    html = html.replaceAll('<!-- THREAD REWARD RECORD TITLE -->', '打赏评分记录');
    // html =
    //     html.replaceAll('<!-- THREAD REWARD RECORD SHOW -->', 'display:block;');
    html =
        html.replaceAll('<!-- THREAD REWARD RECORD SHOW -->', 'display:none;');

    //@标签
    // if (thread.atlistids.count > 0){
    //     NSMutableString *string = [NSMutableString string];
    //     for (NSDictionary *dic in thread.atlistids) {
    //         NSString *username = [dic getStringValueForKey:@"username" defaultValue:nil];
    //         long long uid = [dic getLongLongValueValueForKey:@"uid" defaultValue:0];
    //         if (username.length == 0 || uid == 0){
    //             continue;
    //         }
    //         if (string.length > 0){
    //             [string appendString:@" "];
    //         }
    //         [string appendFormat:@"<a href=\"https://%@/home.php?mod=space&uid=%lld\">@%@</a>", [FKApiService autoHost], uid, username];
    //     }
    //     html = [html stringByReplacingOccurrencesOfString:@"<!-- THREAD AT USERS LIST -->" withString:string];
    // }
    html = html.replaceAll('<!-- THREAD AT SHOW -->', 'display:none;');
    return html;
  }

  static String _subjectHtmlWithModel(FKThreadModel thread) {
    // if (article){
    //     return [NSString stringWithFormat:@"<span>%@</span>", [article localizableSubjectHant:[AppSettings sharedSettings].languageHant]];
    // }

    String subject = thread.getDisplaySubject() ?? '';

    FKTopicModel? permissionTopic;
    final activityTopics = thread.activityTopics;
    if (activityTopics is List<FKTopicModel>) {
      for (var topic in activityTopics) {
        // 检查主题标题是否包含话题名称
        if (thread.subject?.contains(topic.name ?? '') ?? false) {
          permissionTopic = topic;
          break;
        }
      }
    }
    if (permissionTopic != null) {
      String identify = '#${permissionTopic.name ?? ''}#';

      if (subject.contains(identify)) {
        final range = subject.indexOf(identify);
        String prefix = subject.substring(0, range);
        String suffix =
            subject.substring(range + identify.length, subject.length);

        prefix = '<span class="header-topic">$prefix</span>';
        String center =
            '<span class="header-topic" id="header-topic" data="${permissionTopic.ctid ?? ''}">$identify</span>';
        suffix = '<span>$suffix</span>';

        return '$prefix$center$suffix';
      }
    }
    return '<span>$subject</span>';
  }

  static ({String html, String topString}) _getZhuanlanContentWithList(
      List<FKTopicModel>? list) {
    String topM = '';
    String bottomM = '';

    if (list != null) {
      String top = '';
      String bottom = '';

      for (var ele in list) {
        top = '<a href="javascript:void(0);">${ele.name ?? ''}</a>';
        topM = '$topM$top';

        String pic = ele.picname ?? 'img/zhuanti_default.png';

        bottom =
            '<li class="special-item"><div class="left"><img src="$pic" alt="" class="cover"></div><div class="right"><h4 class="name">${ele.name ?? ''}</h4><p class="info">${ele.threadnum ?? 0}篇帖子</p></div><img src="img/right.png" class="icon"></li>';
        bottomM = '$bottomM$bottom';
      }
    }

    return (html: bottomM, topString: topM);
  }

  static String _dealTableHtml(String html) {
    final RegExp tableRegex = RegExp(
        r'<table(?:[^>]*?)class="t_table"(?:[^>]*?)>(.*?)</table>',
        dotAll: true); // dotAll 允许 . 匹配换行符
    // 替换匹配到的内容，在外部包裹 div 标签
    final String result = html.replaceAllMapped(tableRegex, (match) {
      // match.group(0) 是完整匹配的字符串
      return '<div class="t_table_super">${match.group(0)}</div>';
    });
    return result;
  }

  static String _getContentImageHtmlWithImageUrl({
    required String imageurl,
    bool isWifi = true,
    bool allowQuote = false,
    String imageClass = '',
    String imageIndex = '',
    bool shareImage = false,
  }) {
    if (imageurl.fkIsEmpty()) {
      return '';
    }
    imageurl = FKEXString.fixImageUrlIfNeed(imageurl);
    imageurl = FKEXString.kImageUrl(imageurl);
    String quotePrefix = "";
    String quoteSuffix = "";
    if (shareImage) {
      allowQuote = false;
    }
    if (allowQuote) {
      quotePrefix = '<div class="img-wrap">';
      quoteSuffix = '<div class="refer-reply">引用</div></div>';
    }

    // if ([AppSettings sharedSettings].downloadImageWifiOnly && !isWifi && !shareImage) {
    //     NSString *result = [NSString stringWithFormat:@"%@<img class=\"%@\" index=\"%@\" src=\"%@\" data-path=\"%@\">%@", quotePrefix,imageClass,imageIndex,@"img/image_default_wwan.png", imageurl, quoteSuffix];
    //     return result;
    // }
    String placeHolder = 'img/image_default.png';
    if (shareImage) {
      placeHolder = imageurl;
    }
    // else if ([AppSettings sharedSettings].nightMode) {
    //     placeHolder = @"img/image_default_night.png";
    // }
    return '$quotePrefix<img class="$imageClass" index="$imageIndex" src="$placeHolder" data-original="$imageurl">$quoteSuffix';
  }

  static String getRelatedHtmlForThreadRelatedrecommends(
      List<FKThreadModel> list) {
    var html = '';
    const placeHolder = 'img/image_default.png';
//    image_default.png recommend_default.png small_image_default.pdf

    for (int index = 0; index < list.length; index++) {
      final thread = list[index];
      var imageurl = placeHolder;
      if (thread.coverPic.fkIsNotEmpty()) {
        imageurl = thread.coverPic ?? placeHolder;
      } else if (thread.attachments.fkIsNotEmpty()) {
        final attach = thread.attachments?.first.imageurl;
        //kimageurl
        if (attach != null && attach.isNotEmpty) {
          imageurl = FKEXString.kImageUrl(attach);
        }
      }
      final recommendId = 'recommend_$index';
      final subHtml =
          '<div class="panel" id="$recommendId"> <div class="panel-left"> <img src="$imageurl"> </div> <div class="panel-right"> <h3 class="panel-right-tit">${thread.getDisplaySubject() ?? ''}</h3> <p class="panel-right-see">${thread.views ?? 0}</p></div></div>';
      html = '$html$subHtml';
    }

    return html;
  }
}
