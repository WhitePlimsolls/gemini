import 'package:dots_indicator/dots_indicator.dart';
import 'package:flutter/material.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:provider/provider.dart';

class FKDotsIndicatorView extends StatelessWidget {
  final FKDotsIndicatorController controller;
  const FKDotsIndicatorView({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) => controller,
      child: Consumer<FKDotsIndicatorController>(
        builder: (context, vm, child) {
          if (vm.count <= 1) {
            return const SizedBox.shrink();
          }
          return DotsIndicator(
              dotsCount: vm.count,
              position: vm.position,
              decorator: const DotsDecorator(
                color: FKColor.whiteColor,
                activeColor: Colors.transparent,
                size: Size.square(5),
                activeSize: Size.square(9),
                activeShape: CircleBorder(
                  side: BorderSide(
                    color: FKColor.whiteColor,
                    width: 1.5,
                  ),
                ),
                spacing: EdgeInsets.all(5),
              ));
        },
      ),
    );
  }
}

class FKDotsIndicatorController extends ChangeNotifier {
  double _position = 0;
  int _count = 0;
  double get position => _position;
  int get count => _count;

  set position(double position) {
    if (position == _position) {
      return;
    }
    if (position > _count - 1) {
      position = _count - 1;
    }
    if (position < 0) {
      position = 0;
    }
    _position = position;
    notifyListeners();
  }

  set count(int count) {
    if (count == _count) {
      return;
    }
    _count = count;
    notifyListeners();
  }
}
