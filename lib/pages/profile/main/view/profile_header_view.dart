import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/shared/widgets/extensions/widget_border_extension.dart';

class FKProfileHeaderView extends StatefulWidget {
  const FKProfileHeaderView({super.key});

  @override
  State<FKProfileHeaderView> createState() => _FKProfileHeaderViewState();
}

class _FKProfileHeaderViewState extends State<FKProfileHeaderView> {
  @override
  Widget build(BuildContext context) {
    return _unloginHeader();
  }

  Widget _unloginHeader() {
    return Column(
      children: [
        const SizedBox(
          height: 10,
        ),
        SizedBox(
          width: 120,
          height: 36,
          child: TextButton(
            style: TextButton.styleFrom(
              backgroundColor: FKColor.blueColor, // 正常状态背景色
              foregroundColor: Colors.white, // 文字颜色
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              padding: EdgeInsets.zero, // 移除默认内边距
              tapTargetSize: MaterialTapTargetSize.shrinkWrap, // 精确点击区域
              animationDuration: Duration.zero, // 禁用动画（可选）
            ),
            onPressed: () {},
            child: Text(
              '登录/注册',
              style: TextStyle(
                fontSize: 14.sp,
              ),
            ),
          ),
        ),
        const SizedBox(
          height: 10,
        ),
        Container(
          constraints: const BoxConstraints.tightFor(width: 120, height: 36),
          decoration: BoxDecoration(
              color: FKColor.blueColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.transparent)), // 添加透明边框触发抗锯齿
          child: TextButton(
            style: TextButton.styleFrom(
              backgroundColor: Colors.transparent, // 去除按钮默认背景
              foregroundColor: Colors.white, // 设置文字颜色
              padding: EdgeInsets.zero, // 去除默认 padding
              shape: RoundedRectangleBorder(
                // 同步圆角
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            onPressed: () {},
            child: Container(
              alignment: Alignment.center, // 内容居中
              child: const Text('登录注册'),
            ),
          ),
        ),
        const SizedBox(
          height: 10,
        ),
        const Text('邀请码快速注册通道，享专属权益 >>'),
        const Row(
          children: [],
        )
      ],
    );
  }
}
