import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/constants/fk_font.dart';
import 'package:flyert/core/shared/widgets/extensions/widget_border_extension.dart';
import 'package:flyert/core/vendor/debug_print.dart';

void showIOSActionSheet(BuildContext context,
    {List<String>? titles,
    Function(String? title, bool cancel)? ontap,
    Widget? titleView,
    Widget? messageView}) {
  if (titles == null || titles.isEmpty) {
    return;
  }
  List<Widget> list = [];
  for (var ele in titles) {
    final view = Container(
      color: const Color(0xFFF2F2F2),
      child: CupertinoActionSheetAction(
        onPressed: () {
          Navigator.pop(context, ele);
        },
        child: Text(
          ele,
          style: const TextStyle(
            fontSize: 16,
            color: FKColor.blueColor,
            fontWeight: FkFont.normalFontWeight,
          ),
        ),
      ),
    );
    list.add(view);
  }

  if (titleView != null || messageView != null) {
    var header = Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 15),
      color: const Color(0xFFF2F2F2),
      child: Material(
        color: Colors.transparent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (titleView != null) titleView,
            if (titleView != null && messageView != null)
              const SizedBox(height: 10),
            if (messageView != null) messageView,
          ],
        ),
      ),
    );
    list.insert(0, header);
  }

  showCupertinoModalPopup(
    context: context,
    builder: (BuildContext ctx) => CupertinoActionSheet(
      actions: list,
      cancelButton: CupertinoActionSheetAction(
        onPressed: () {
          Navigator.pop(context, '取消');
        },
        child: const Text('取消',
            style: TextStyle(
              fontSize: 16,
              color: FKColor.grayColor,
              fontWeight: FkFont.boldFontWeight,
            )),
      ),
    ),
  ).then((value) {
    if (value is String?) {
      ontap?.call(value, value == '取消');
    }
  });
}

void showIosTestAlert(BuildContext ctx) {
  // showCupertinoDialog(
  //   context: ctx,
  //   builder: (BuildContext ctx) {
  //     return Container(
  //       width: 100,
  //       height: 100,
  //       color: FKColor.blueColor,
  //       child: Text('124'),
  //     );
  //   },
  // );
  // showCupertinoModalPopup(
  //     context: ctx,
  //     builder: (ctx) {
  //       return Container(
  //         width: 100,
  //         height: 100,
  //         color: FKColor.blueColor,
  //         child: Center(
  //           child: const Text('124'),
  //         ),
  //       );
  //     });
  // showCupertinoModalPopup(
  //   context: ctx,
  //   builder: (BuildContext context) {

  //     return Dialog(
  //       child: Padding(
  //         padding: const EdgeInsets.all(8.0),
  //         child: Text(
  //           "hello world",
  //           textAlign: TextAlign.center,
  //         ),
  //       ),
  //     );
  //   },
  // );
  // showCupertinoModalPopup(
  //   context: ctx,
  //   builder: (BuildContext context) {
  //     return Container(
  //       height: 300,
  //       color: CupertinoColors.white,
  //       child: CupertinoDatePicker(
  //         mode: CupertinoDatePickerMode.date,
  //         initialDateTime: DateTime.now(),
  //         onDateTimeChanged: (DateTime newDate) {
  //           print('选择的日期: $newDate');
  //         },
  //       ),
  //     );
  //   },
  // );

  Widget view = Container(
    height: 300,
    decoration: BoxDecoration(
      color: CupertinoColors.white,
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(14.0),
      ),
    ),
    child: Column(
      children: [
        // 拖动指示器
        Container(
          height: 6,
          width: 40,
          margin: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: CupertinoColors.systemGrey,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(8),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 5,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1,
            ),
            itemBuilder: (ctx, index) {
              return Container(
                decoration: BoxDecoration(
                  color: CupertinoColors.systemGrey5,
                  borderRadius: BorderRadius.circular(8),
                ),
                // 关键修复：使用FittedBox确保文本适应容器
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Text(
                      '$index',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              );
            },
            itemCount: 40,
          ),
        ),
      ],
    ),
  );
  showModalBottomSheet(
    constraints: BoxConstraints(maxHeight: 200),
    context: ctx,
    builder: (BuildContext context) {
      return view;
    },
  );
}
