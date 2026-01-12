import 'package:flutter/material.dart';
import 'package:flyert/pages/search/main/view/result/search_result_sub_view.dart';

class FKSearchResultView extends StatefulWidget {
  final String kw;
  const FKSearchResultView({super.key, required this.kw});

  @override
  State<FKSearchResultView> createState() => _FKSearchResultViewState();
}

class _FKSearchResultViewState extends State<FKSearchResultView> {
  @override
  Widget build(BuildContext context) {
    return FKSearchResultSubView(
      type: 'thread',
      kw: widget.kw,
    );
  }
}
