import 'dart:ffi';

import 'package:flyert/core/network/api_service.dart';
import 'package:flyert/core/shared/model/thread_model.dart';
import 'package:flyert/core/shared/widgets/base/base_vm.dart';
import 'package:flyert/core/wrappers/web_view/webview_controller.dart';
import 'package:flyert/pages/detail/thread_article/model/comment_model.dart';
import 'package:flyert/pages/detail/thread_article/view/detail_float_view.dart';
import 'package:flyert/pages/detail/thread_article/vm/base_thread_vm.dart';
import 'package:flyert/pages/detail/thread_article/vm/detail_load_tool.dart';

class FKThreadReplyVM extends FKBaseThreadVM {
  int initPage;

  FKThreadReplyVM(
      {required super.tid, this.initPage = 1, required super.floatController});

  @override
  void startNetWorking() async {
    if (status == FKNetWorkingStatus.loading) {
      return;
    }
    status = FKNetWorkingStatus.loading;

    try {
      await getThreadDataWithPage(initPage);

      final currentThread = thread;
      if (currentThread is FKThreadModel) {
        final html = await FKDetailLoadTool.loadReplyDetailHtml(
          thread: currentThread,
          goodComments: goodCommentList,
          comments: commmentList,
        );
        await webController?.loadHtml(
          html,
        );
        status = FKNetWorkingStatus.successValid;
      } else {
        status = FKNetWorkingStatus.failed;
      }
    } catch (e) {
      status = FKNetWorkingStatus.failed;
    }
  }

  @override
  void loadNextPage() async {
    await getThreadDataWithPage(currentPage + 1);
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
  //   final limitUid = zklz ? 0 : thread?.authorid;
  //   await getThreadDataWithPage(1, limitUid: limitUid);
  //   await reloadCommentHtml();
  //   await reloadZklzForWeb();
  // }
}
