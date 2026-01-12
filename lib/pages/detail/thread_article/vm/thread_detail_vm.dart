import 'package:extended_image/extended_image.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flyert/core/network/api_service.dart';
import 'package:flyert/core/shared/model/thread_model.dart';
import 'package:flyert/core/shared/widgets/base/base_vm.dart';
import 'package:flyert/core/vendor/debug_print.dart';
import 'package:flyert/core/wrappers/toast_wrapper.dart';
import 'package:flyert/core/wrappers/web_view/webview_controller.dart';
import 'package:flyert/pages/detail/thread_article/model/comment_model.dart';
import 'package:flyert/pages/detail/thread_article/view/detail_float_view.dart';
import 'package:flyert/pages/detail/thread_article/vm/base_thread_vm.dart';
import 'package:flyert/pages/detail/thread_article/vm/detail_load_tool.dart';

class FKThreadDetailVM extends FKBaseThreadVM {
  //totalreplies

  FKThreadDetailVM({required super.tid, required super.floatController});

  @override
  void startNetWorking() async {
    if (status == FKNetWorkingStatus.loading) {
      return;
    }
    status = FKNetWorkingStatus.loading;

    try {
      await getThreadDataWithPage(1);

      final currentThread = thread;
      if (currentThread is FKThreadModel) {
        final html = await FKDetailLoadTool.loadThreadDetailHtml(
            thread: currentThread,
            goodComments: goodCommentList,
            comments: commmentList,
            shareImage: false);
        await webController?.loadHtml(
          html,
        );
        status = FKNetWorkingStatus.successValid;
      } else {
        status = FKNetWorkingStatus.failed;
      }
      FKPrint.error('');
    } catch (e) {
      FKPrint.error('\n error-$e \n');
      status = FKNetWorkingStatus.failed;
    }
  }

  @override
  void loadNextPage() async {
    // await getThreadDataWithPage(currentPage + 1);
  }

  // @override
  // Future<void> changeSortIfNeed() async {
  //   final newSort = sortStr == 'asc' ? 'desc' : 'asc';

  //   await getThreadDataWithPage(1, sort: newSort);
  //   await reloadCommentHtml();
  //   await webController
  //       ?.evaluateJavascript("HTMLLabelScroll('#reply-header','0');");

  //   await reloadSortForWeb();
  // }

  // @override
  // Future<void> changeReplyLzIfNeed() async {
  //   zklz = !zklz;
  //   await getThreadDataWithPage(1);
  //   await reloadCommentHtml();
  //   await reloadZklzForWeb();
  // }
}
