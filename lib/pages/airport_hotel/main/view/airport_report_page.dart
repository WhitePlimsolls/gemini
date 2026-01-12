import 'package:flutter/material.dart';
import 'package:flyert/core/constants/fk_color.dart';

class FKAirportReportPage extends StatefulWidget {
  const FKAirportReportPage({super.key});

  @override
  State<FKAirportReportPage> createState() => _FKAirportReportPageState();
}

class _FKAirportReportPageState extends State<FKAirportReportPage>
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
