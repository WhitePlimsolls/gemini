import 'package:flutter/cupertino.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/pages/forum/forum_detail/vm/forum_detail_common_vm.dart';
import 'package:flyert/pages/forum/froum_list/model/forum_info_model.dart';

class FKForumDetailCommonPage extends StatefulWidget {
  final FKForumDetailType type;
  final FKForumInfoModel forumInfo;
  const FKForumDetailCommonPage(
      {super.key, required this.type, required this.forumInfo});

  @override
  State<FKForumDetailCommonPage> createState() =>
      _FKForumDetailCommonPageState();
}

class _FKForumDetailCommonPageState extends State<FKForumDetailCommonPage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Container(
      color: FKColor.grayColor,
    );
  }
}
