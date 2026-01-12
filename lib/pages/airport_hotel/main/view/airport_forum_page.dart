import 'package:flutter/material.dart';
import 'package:flyert/pages/forum/froum_list/controlller/forum_list_page.dart';

class FKAirportForumPage extends StatefulWidget {
  const FKAirportForumPage({super.key});

  @override
  State<FKAirportForumPage> createState() => _FKAirportForumPageState();
}

class _FKAirportForumPageState extends State<FKAirportForumPage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return const FKForumListPage();
  }
}
