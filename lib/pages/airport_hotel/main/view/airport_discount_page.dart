import 'package:flutter/material.dart';
import 'package:flyert/core/constants/fk_color.dart';

class FKAirportDiscountPage extends StatefulWidget {
  const FKAirportDiscountPage({super.key});

  @override
  State<FKAirportDiscountPage> createState() => _FKAirportDiscountPageState();
}

class _FKAirportDiscountPageState extends State<FKAirportDiscountPage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Container(
      color: FKColor.blueColor,
    );
  }
}
