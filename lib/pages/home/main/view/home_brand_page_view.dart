import 'package:flutter/material.dart';

class FKHomeBrandPageView extends StatefulWidget {
  const FKHomeBrandPageView({super.key});

  @override
  State<FKHomeBrandPageView> createState() => _FKHomeBrandPageViewState();
}

class _FKHomeBrandPageViewState extends State<FKHomeBrandPageView>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return ListView.builder(
      itemBuilder: (ctx, index) {
        return SizedBox(
          height: 50,
          child: Text('page-brand index-$index'),
        );
      },
      itemCount: 100,
    );
  }
}
