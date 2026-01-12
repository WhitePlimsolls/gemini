import 'package:flutter/material.dart';
import 'package:flyert/app/routes/route_utils.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/constants/fk_font.dart';
import 'package:flyert/core/constants/fk_size.dart';
import 'package:flyert/core/extensions/html_string_extension.dart';
import 'package:flyert/core/shared/model/thread_model.dart';
import 'package:flyert/core/wrappers/toast_wrapper.dart';
import 'package:flyert/pages/creditcard/main/view_model/creditcart_read_vm.dart';
import 'package:flyert/pages/detail/thread_article/controller/thread_detail_page.dart';
import 'package:flyert/pages/web/main/common_web_page.dart';
import 'package:provider/provider.dart';

class FKCreditcardAnnouncementView extends StatefulWidget {
  const FKCreditcardAnnouncementView({super.key});

  @override
  State<FKCreditcardAnnouncementView> createState() =>
      _FKCreditcardAnnouncementViewState();
}

class _FKCreditcardAnnouncementViewState
    extends State<FKCreditcardAnnouncementView> {
  @override
  Widget build(BuildContext context) {
    return Selector<FKCreditcardReadVM, FKThreadModel?>(
        builder: (ctx, model, _) {
      return _buildContentView(model);
    }, selector: (ctx, vm) {
      return vm.announcementThread;
    });
  }

  Widget _buildContentView(FKThreadModel? thread) {
    String subject = thread?.subject ?? '';
    if (subject.isEmpty) {
      return const SizedBox.shrink();
    }
    subject = subject.fkConvertHtmlCode();
    Widget view = Text.rich(
      maxLines: 2,
      TextSpan(
        style: const TextStyle(
            color: FKColor.blackColor,
            fontSize: 13,
            fontWeight: FkFont.normalFontWeight),
        children: [
          const TextSpan(
              text: '公告',
              style: TextStyle(
                  color: FKColor.orangeColor,
                  fontWeight: FkFont.boldFontWeight,
                  fontSize: 12)),
          const WidgetSpan(
            child: SizedBox(width: 5),
          ),
          TextSpan(
            text: subject,
          ),
        ],
      ),
    );
    view = Container(
      padding: const EdgeInsets.only(top: 9, bottom: 9, left: 10, right: 10),
      decoration: BoxDecoration(
        color: FKColor.whiteColor,
        borderRadius: BorderRadius.circular(4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: view,
    );
    view = Padding(
      padding: const EdgeInsets.only(
          left: FKSize.commonEdge,
          right: FKSize.commonEdge,
          top: 10,
          bottom: 5),
      child: view,
    );
    view = GestureDetector(
      onTap: () {
        final url = thread?.url;
        final tid = thread?.tid;
        if (url != null && url.isNotEmpty) {
          FKRouteUtils.push(context, FKCommonWebPage(url: url));
        } else if (tid != null && tid > 0) {
          FKRouteUtils.push(context, FKThreadDetailPage(tid: tid));
        }
      },
      child: view,
    );
    return view;
  }
}
