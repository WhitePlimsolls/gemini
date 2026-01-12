import 'package:flutter/material.dart';
import 'package:flyert/app/routes/route_utils.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/constants/fk_font.dart';
import 'package:flyert/core/constants/fk_string.dart';
import 'package:flyert/core/extensions/html_string_extension.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/ios_alert.dart';
import 'package:flyert/core/vendor/debug_print.dart';
import 'package:flyert/core/wrappers/toast_wrapper.dart';
import 'package:flyert/pages/detail/thread_article/controller/info_report_page.dart';
import 'package:flyert/pages/detail/thread_article/model/comment_model.dart';
import 'package:flyert/pages/detail/thread_article/vm/base_thread_vm.dart';
import 'package:flyert/pages/detail/thread_article/vm/info_report_vm.dart';

mixin FKThreadDetailDecidePolicyMixin<T extends StatefulWidget> on State<T> {
  void dealThreadWebViewDecidePolicy(
      {required String host,
      required String path,
      required FKBaseThreadVM vm}) async {
    host = host.toLowerCase();
    path = path.toLowerCase();
    if (path.startsWith('/')) {
      path = path.substring(1);
    }

    if (host == 'reply_sort') {
      FKToast.showLoadingToast(context);
      try {
        await vm.changeSortIfNeed();
        FKToast.dismissToast();
      } catch (e) {
        if (mounted) {
          var string = FKConString.networkingErrorDefault;
          if (e is String) {
            string = e;
          }
          FKToast.showTextToast(string, context: context);
        } else {
          FKToast.dismissToast();
        }
      }
      return;
    }

    if (host == 'reply_lz' || host == "reply_number") {
      // [self replaySortForLZ];
      // [self replaySortForNum];
      FKToast.showLoadingToast(context);
      try {
        await vm.changeReplyLzIfNeed();
        FKToast.dismissToast();
      } catch (e) {
        if (mounted) {
          var string = FKConString.networkingErrorDefault;
          if (e is String) {
            string = e;
          }
          FKToast.showTextToast(string, context: context);
        } else {
          FKToast.dismissToast();
        }
      }
      return;
    }

//     if ([host isEqualToString:@"clickOnVedio"]) {
//         NSArray *array = [path componentsSeparatedByString:@"-"];
//         [self _playVideoAlertForVid:array.lastObject];
//         return;
//     }
//     if ([host isEqualToString:@"clickOnContentImage"]) {
//         [self _showImageWithPath:path viewModel:viewModel];
//         return;
//     }
//     if ([host isEqualToString:@"clickOnContentQuoteImage"]) {
//         [self _quoteContentImageWithIndex:path];
//         return;
//     }
//     if ([host isEqualToString:@"clickOnAddFriend"]) {
//         [self _addFriend];
//         return;
//     }
//     if ([host isEqualToString:@"clickOnTopic"]) {
//         [self _gotoTopicVc:path];
//         return;
//     }
//     if ([host isEqualToString:@"clickOnVote"]) {
//         [self _clickOnVote:path];
//         return;
//     }
//     if ([host isEqualToString:@"clickOnAttention"]) {
//         [self _clickOnAttention:path];
//         return;
//     }
//     if ([host isEqualToString:@"clickOnUnAttention"]) {
//         [self _clickOnUnAttention:path];
//         return;
//     }
//     if ([host isEqualToString:@"clickOnReward"]) {
//         [self _clickOnReward:path];
//         return;
//     }
//     if ([host isEqualToString:@"clickOnRewardDetail"]) {
//         [self _clickOnRewardDetail:path];
//         return;
//     }
//     if ([host isEqualToString:@"clickOnShare"]) {
//         [self _clickOnShare:path];
//         return;
//     }

//     if ([host isEqualToString:@"clickOnHaoWen"]) {
//         [self _clickOnHaoWenThread:path];
//         return;
//     }
//     if ([host isEqualToString:@"clickOnVideoadv"]) {
//         [self _clickOnVideoadv:path];
//         return;
//     }
//     if ([host isEqualToString:@"threadVideoAdvClose"]) {
//         [self _closeVideoAdv];
//         return;
//     }
//     if ([host isEqualToString:@"clickOnHaoWenReward"]) {
//         [self _clickOnHaoWenReward:path];
//         return;
//     }
//     if ([host isEqualToString:@"clickOnHotNum"]) {
//         [self _clickOnHotNum:path];
//         return;
//     }
//     if ([host isEqualToString:@"clickOnLocation"]) {
//         [self _clickOnLocation:path];
//         return;
//     }
//     if ([host isEqualToString:@"authorMaginToTop"]) {
//         [self _authorMaginToTop:path];
//         return;
//     }
//     if ([host containsString:@"clickOnChangeCover"]) {
//         [self _changeCover];
//         return;
//     }
//     if ([host isEqualToString:@"clickOnXiaobianzhu"]) {
//         [self _gotoXiaobianzhu:path];
//         return;
//     }
//     if ([host isEqualToString:@"clickOnThreadRefer"]) {
//         [self _gotoThreadRefer:path bottom:NO];
//         return;
//     }
//     if ([host isEqualToString:@"clickOnThreadReferBottom"]) {
//         [self _gotoThreadRefer:path bottom:YES];
//         return;
//     }
//     if ([host isEqualToString:@"mainThreadHeight"]) {
//         [self _getMainThreadHeihgt:path];
//         return;
//     }
//     if ([host isEqualToString:@"threadAdFrame"]) {
//         [self _getThreadAdFrame:path];
//         return;
//     }
//     if ([host isEqualToString:@"commentBottomAdFrame"]) {
//         [self _getCommentBottomAdFrame:path];
//         return;
//     }
//     if ([host isEqualToString:@"commentVideoAdFrames"]) {
//         [self _getCommentVideoAdFrames:path];
//         return;
//     }
//     if ([host isEqualToString:@"clickOnGoodPriceBtn"]) {
// //        [self gotoGoodPriceBuy];
//         return;
//     }
//     if ([host isEqualToString:@"clickOnGPGetCouponBtn"]) {
//         [self _getGoodPriceGetCoupon];
//         return;
//     }
//     if ([host isEqualToString:@"clickOnRecommendVideo"]) {
//         [self _recommendVideoForVid:path];
//         return;
//     }
//     if ([host isEqualToString:@"quoteReferImgClick"]) {
//         [self _quoteReferImgClick:path];
//         return;
//     }
//     if ([host isEqualToString:@"clickOnZhuanlan"]) {
//         [self _clickZhuanlanBottomWithIndex:path];
//         return;
//     }

//     //comment
    if (host == "clickoncomment") {
      _clickOnComment(path, vm, false);
      return;
    }
    if (host == "clickoncommentmore") {
      _clickOnComment(path, vm, true);
      return;
    }

//     if ([host isEqualToString:@"clickOnCommentImage"]) {

//         [self _showImageWithPath:path viewModel:viewModel];
//         return;
//     }

//     if ([host containsString:@"clickOnRecommand"]) {
//         [self _clickOnRecommend:path viewModel:viewModel];
//         return;
//     }
//     if ([host isEqualToString:@"clickOnGPRelated"]) {
//         [self _clickOnGPRelated:path viewModel:viewModel];
//         return;
//     }

//     if ([host isEqualToString:@"clickOnGPReport"]) {
//         [self _clickOnGPReport:path];
//         return;
//     }

//     //common
//     if ([host isEqualToString:@"clickOnMedal"]) {
//         [self _clickOnMedal:path];
//         return;
//     }
//     if ([host isEqualToString:@"clickOnAvatar"]) {
//         [self _showUserProfileWithValue:path viewModel:viewModel];
//         return;
//     }
//     if ([host isEqualToString:@"sendFlower"]) {

//         FKComment *comment = nil;

//         if ([path isEqualToString:@"-1"]) {

//             [FKUMengVender event:@"notedetail_sendFlower_click" attributes:@{@"type":@"1"}];

//         }else{
//             comment = [self _getCommentWithHtmlId:path viewModel:viewModel commentIndex:nil goodComment:nil referImage:nil imageIndex:nil];
//             if (!comment) {
//                 return;
//             }
//         }
//         [self sendFlowerWithComment:comment viewModel:viewModel];
//         return;
//     }

//     if ([host isEqualToString:@"ai_infoAction"]) {

//         FKDetailReplyAiTipsView *view = [FKDetailReplyAiTipsView new];
//         __weak typeof(self)weakSelf = self;

//         view.userActionHandle = ^(FKDetailReplyAiTipsView * _Nonnull view) {
//             [weakSelf _aiTipsActionWithType:1];
//         };
//         view.feedbackHandle = ^(FKDetailReplyAiTipsView * _Nonnull view) {
//             [weakSelf _aiTipsActionWithType:2];
//         };
//         view.knowHandle = ^(FKDetailReplyAiTipsView * _Nonnull view) {
//             [weakSelf _aiTipsActionWithType:0];
//         };
//         [[FKAlertShowController shareAlertControlle] showViewFade:view];
//         return;
//     }

//     if ([host isEqualToString:@"clickOnLinkCard"]) {
//         [self _clickOnLinkCard:path];
//         return;
//     }

//     if ([host isEqualToString:@"clickOnCommentAdv"]) {
//         if (path.length > 0) {
//             [FKUMengVender event:@"notedetail_commentAd_click" attributes:@{@"name" : path}];
//         }else{
//             [FKUMengVender event:@"notedetail_commentAd_click"];
//         }
//         return;
//     }

//     if ([host isEqualToString:@"commentAdClose"]) {

//         if (path.length > 0) {
//             long long aid = path.longLongValue;

//             for (FKADShowView *view in self.commentVideoAdViews) {
//                 if (aid == view.adModel.aid) {

//                     [view.adModel pauseVideoIfNeed];
//                     [view removeFromSuperview];
//                     [self.commentVideoAdViews removeObject:view];
//                     break;
//                 }
//             }
//             [FKAdPVModel addTodayCloseForFid:self.viewModel.actionThread.fid aid:aid];
//         }
//         return;
//     }

//     if ([host isEqualToString:@"commentAdClick"]) {

//         if (path.length > 0) {

//             NSArray *array = [path componentsSeparatedByString:@"_"];
//             NSString *aidStr = array.firstObject;
//             NSInteger aid = aidStr.longValue;
//             FKLaunchAdModel *adModel = nil;
//             if (aid > 0) {
//                 for (FKLaunchAdModel *ad in self.viewModel.actionThread.commentAds) {
//                     if (aid == ad.aid) {
//                         adModel = ad;
//                         break;
//                     }
//                 }
//                 if (adModel) {
//                     [FKAdPVModel updateTodayClickForAd:adModel sendToServer:NO];
//                 }
//             }
//             [self pushForThreadAdSelected:adModel];

// //            NSString *url = nil;
// //            if (array.count > 1) {
// //                url = array[1];
// //            }
// //            [self openBrowser:url];
//         }
//         return;
//     }

//     if ([host isEqualToString:@"clickOnTopicAd"]) {
//         NSInteger ctid = path.integerValue;
//         if (ctid == 0) {
//             return;
//         }

//         FKLaunchAdModel *adModel = nil;
//         for (FKLaunchAdModel *model in self.viewModel.actionThread.topicAds) {
//             if (model.topic.ctid == ctid){
//                 adModel = model;
//             }
//         }
//         if (adModel){
//             [adModel sendClickToService];
//         }

//         FKThreadTopic *topic = [FKThreadTopic new];
//         topic.ctid = ctid;
//         FKTopicThreadViewController *vc = [FKTopicThreadViewController new];
//         vc.topic = topic;
//         [self.navigationController pushViewController:vc animated:YES];
//         return;
//     }
//     if ([host isEqualToString:@"windowSize"]) {

//         CGFloat height = 0;
//         if ([path containsString:@"_"]) {
//             NSString *str = [path componentsSeparatedByString:@"_"].lastObject;
//             height = str.floatValue;
//         }
//         self.windowHeight = height;
//         return;
//     }

//     if ([host isEqualToString:@"clickOnBeginComment"]){

//         if (![self requireAuthutm_source:@"comment"] && self.replyView) {
//             FKThreadDetailBaseViewModel *viewModel = nil;
//             if (self.isVideoDetail){
//                 viewModel = self.replyAlertView.viewModel;
//             }
//             if (!viewModel){
//                 viewModel = self.viewModel;
//             }
//             [self replyForComment:NO referImage:nil viewModel:viewModel offset:0];
//         }
//         return;
//     }
  }

  void _clickOnComment(String path, FKBaseThreadVM vm, bool more) {
    String htmlid = path;
    // String offset = "";
    if (path.contains(",")) {
      List<String> strs = path.split(",");
      htmlid = strs.first;
      // offset = strs.last;
    }

    bool isGood = false;
    bool isRefer = false;
    String indexStr = "";
    List<FKCommentModel> commentList = vm.commmentList;

    if (htmlid.contains('g_')) {
      indexStr = htmlid.replaceAll('g_', '');
      isGood = true;
      commentList = vm.goodCommentList;
    }
    if (htmlid.contains('c_')) {
      indexStr = htmlid.replaceAll('c_', '');
    }
    if (htmlid.contains('_r')) {
      indexStr = htmlid.replaceAll('_r', '');
      isRefer = true;
    }

    final index = int.tryParse(indexStr.split('-').first);
    if (index == null || index >= commentList.length) {
      return;
    }
    final comment = commentList.elementAtOrNull(index);
    if (comment == null) {
      return;
    }
    // comment.message.fkDeleteHtmlString;

    Widget? titleView;
    final title = comment.message?.fkDeleteHtmlString();
    if (title != null && title.isNotEmpty) {
      titleView = Text(
        title,
        style: const TextStyle(
            fontSize: 14,
            fontWeight: FkFont.normalFontWeight,
            color: FKColor.grayColor),
      );
    }

    showIOSActionSheet(
      context,
      titleView: titleView,
      titles: [
        "举报",
      ],
      ontap: (value, cancel) {
        if (!cancel && value != null) {
          reportThreadOrComment(
            ctx: context,
            fid: comment.fid,
            tid: comment.tid,
            pid: comment.pid,
          );
        }
      },
    );

    // showal

    // String htmlid = value;
    // String offset = nil;
    // if (value.contains(@","){
    //     List<String> strs = htmlid.split(@",");
    //     htmlid = strs.firstObject;
    //     offset = strs.lastObject;
    // }

    // FKComment *comment = [self _getCommentWithHtmlId:htmlid viewModel:viewModel commentIndex:nil goodComment:nil referImage:nil imageIndex:nil];
    // viewModel.comment = comment;
    // if (!comment) {
    //     return;
    // }

    // if (viewModel.comment.inblacklist) {
    //     [FKMBManager showAlertUnChoke:FKLocalizedString(@"User Block") inView:self.view hideAfterDelay:1.5];
    //     return;
    // }
    // if (more){
    //     if (!self.wkWebView.scrollView.isDragging){
    //         [self _showCommentActionSheetInView:nil forViewModel:viewModel offset:offset.floatValue];
    //     }
    //     return;
    // }
    // [self _replyForCommentWithViewModel:viewModel offset:offset.floatValue];
  }

  void reportThreadOrComment(
      {required BuildContext ctx, int? fid, int? tid, int? pid}) {
    if (fid == 0 || tid == 0 || pid == 0) {
      return;
    }
    FKRouteUtils.push(
        ctx,
        FKInfoReportPage(
          type: FKReportType.thread,
          fid: fid,
          tid: tid,
          pid: pid,
        ));
  }
}
