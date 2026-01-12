import 'package:flutter/material.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/constants/fk_font.dart';
import 'package:flyert/pages/test_demo/test_vm.dart';

class FKTestView extends StatefulWidget {
  final FKTestVM controller;
  const FKTestView({super.key, required this.controller});

  @override
  State<FKTestView> createState() => _FKTestViewState();
}

class _FKTestViewState extends State<FKTestView> {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: FKColor.whiteColor,
      child: Column(
        children: [
          _buildNoti(),
          TextButton(
            onPressed: () {
              widget.controller.testHandle?.call(1);
            },
            child: const Text('button'),
          ),
        ],
      ),
    );
  }

  Widget _buildNoti() {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (ctx, child) {
        return Text(
          '${widget.controller.count}',
          style: const TextStyle(
              fontSize: 16,
              fontWeight: FkFont.boldFontWeight,
              color: FKColor.redColor),
        );
      },
    );

    // return Selector<FKTestVM, int>(builder: (ctx, count, _) {
    //   return Text(
    //     '${widget.controller.count}',
    //     style: const TextStyle(
    //         fontSize: 16,
    //         fontWeight: FkFont.boldFontWeight,
    //         color: FKColor.redColor),
    //   );
    // }, selector: (ctx, vm) {
    //   return vm.count;
    // });
    // return ListenableBuilder(
    //   listenable: controller,
    //   builder: (context, _) {
    //     return Text(
    //       '${controller.count}',
    //       style: const TextStyle(
    //         fontSize: 16,
    //         fontWeight: FkFont.boldFontWeight,
    //         color: FKColor.redColor,
    //       ),
    //     );
    //   },
    // );
  }
}
