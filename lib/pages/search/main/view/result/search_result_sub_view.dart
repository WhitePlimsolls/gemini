import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flyert/app/routes/route_utils.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/constants/fk_font.dart';
import 'package:flyert/core/constants/fk_size.dart';
import 'package:flyert/core/extensions/html_string_extension.dart';
import 'package:flyert/core/extensions/object_extension.dart';
import 'package:flyert/core/extensions/string_extension.dart';
import 'package:flyert/core/shared/widgets/base/base_vm.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/common_list_cell.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/network_loading_view.dart';
import 'package:flyert/core/wrappers/pull_to_refresh_wrapper.dart';
import 'package:flyert/pages/detail/thread_article/controller/thread_detail_page.dart';
import 'package:flyert/pages/search/main/model/search_thread_model.dart';
import 'package:flyert/pages/search/main/vm/search_result_sub_vm.dart';
import 'package:provider/provider.dart';

class FKSearchResultSubView extends StatefulWidget {
  final String type;
  final String kw;

  const FKSearchResultSubView({
    super.key,
    required this.type,
    required this.kw,
  });

  @override
  State<FKSearchResultSubView> createState() => _FKSearchResultSubViewState();
}

class _FKSearchResultSubViewState extends State<FKSearchResultSubView> {
  late FKRefreshController _refreshController;

  @override
  void initState() {
    super.initState();
    _refreshController = FKRefreshController();
  }

  @override
  void dispose() {
    _refreshController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) {
        return FKSearchResultSubVM(type: widget.type, kw: widget.kw)
          ..startNetWorking();
      },
      child: Selector<FKSearchResultSubVM, FKNetWorkingStatus>(
          builder: (ctx, status, _) {
        final vm = ctx.read<FKSearchResultSubVM>();
        if (status != FKNetWorkingStatus.successValid && vm.list.fkIsEmpty()) {
          return FKNetworkingLoadingView(status);
        }
        return _buildForList(ctx);
      }, selector: (_, vm) {
        return vm.status;
      }),
    );
  }

  Widget _buildForList(BuildContext ctx) {
    final vm = ctx.read<FKSearchResultSubVM>();

    Widget view = ListView.builder(
      physics:
          const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemBuilder: (ctx, index) {
        return _buildItem(vm.list.elementAtOrNull(index));
      },
      itemCount: vm.list.length,
    );
    _refreshController.endloadingWithStatus(vm.status);
    view = FKRefresher(
      controller: _refreshController,
      onLoading: () {
        vm.loadNextPage();
      },
      enablePullUp: vm.hasNext,
      child: view,
    );
    return view;
  }

  Widget _buildItem(FKSearchResultModel? model) {
    if (model == null) {
      return const SizedBox.shrink();
    }
    String leftStr = '';
    if (model.forumname.fkIsNotEmpty()) {
      leftStr = model.forumname ?? '';
    }

    final time = model.dbdateline;
    if (time != null && time > 0) {
      final str = FKEXString.dateFormatInterval(time);
      if (leftStr.isNotEmpty) {
        leftStr = '$leftStr · $str';
      } else {
        leftStr = str;
      }
    }
    Widget bottom = Row(
      children: [
        Text(
          leftStr,
          style: const TextStyle(
              color: FKColor.grayColor,
              fontSize: 12,
              fontWeight: FkFont.normalFontWeight),
        ),
        const Spacer(),
        fkCommentFlowerView(
          replies: model.replies,
          flower: model.flowers,
        ),
      ],
    );
    Widget view = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSubjectView(model.subject),
        const SizedBox(
          height: 2,
        ),
        bottom
      ],
    );
    view = Padding(
      padding: const EdgeInsets.only(
          left: FKSize.commonEdge, right: FKSize.commonEdge),
      child: view,
    );
    view = Container(
      color: FKColor.whiteColor,
      height: 68.sp,
      child: Center(
        child: view,
      ),
    );
    view = Stack(
      children: [
        view,
        Positioned(
          left: FKSize.commonEdge,
          right: FKSize.commonEdge,
          bottom: 0,
          child: Container(
            height: 0.5,
            color: FKColor.graySeperatorColor, // 你自己的分割线颜色
          ),
        ),
      ],
    );
    view = GestureDetector(
      onTap: () {
        final tid = model.tid;
        if (tid != null && tid > 0) {
          FKRouteUtils.push(context, FKThreadDetailPage(tid: tid));
        }
      },
      child: view,
    );
    return view;
  }

  Widget _buildSubjectView(String? str) {
    String subject = str ?? '';
    subject = subject.fkDeleteHtmlString();

    List<TextSpan> spans = [];

    final kw = widget.kw;
    int index = subject.indexOf(kw);
    if (index == -1) {
      spans.add(TextSpan(text: subject));
    } else {
      final prefix = subject.substring(0, index);
      final suffix = subject.substring(index + kw.length);
      spans.add(TextSpan(text: prefix));
      spans.add(TextSpan(
        text: kw,
        style: const TextStyle(color: FKColor.orangeColor),
      ));
      spans.add(TextSpan(text: suffix));
    }
    return RichText(
      overflow: TextOverflow.ellipsis,
      text: TextSpan(
        style: const TextStyle(
            fontSize: 16,
            color: FKColor.blackColor,
            fontWeight: FkFont.normalFontWeight),
        children: spans,
      ),
    );
  }
}
