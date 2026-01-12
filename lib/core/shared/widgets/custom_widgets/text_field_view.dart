import 'package:flutter/cupertino.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/constants/fk_font.dart';
import 'package:flyert/core/constants/fk_string.dart';

class FKTextField extends StatelessWidget {
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final double? fontSize;
  final FontWeight? fontWeight;
  final Color? color;
  final String? placeholder;
  final double? placeholderFontSize;
  final FontWeight? placeholderFontWeight;
  final Color? placeholderColor;
  final EdgeInsets? contentPadding;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final OverlayVisibilityMode? clearButtonMode;
  final Color? cursorColor;

  final BoxDecoration? decoration;

  final Widget? prefix;
  final Widget? suffix;

  final void Function(String)? onChange;
  final void Function(String)? onSubmit;

  const FKTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.fontSize,
    this.fontWeight,
    this.color,
    this.placeholder,
    this.placeholderFontSize,
    this.placeholderFontWeight,
    this.placeholderColor,
    this.contentPadding,
    this.keyboardType,
    this.textInputAction,
    this.clearButtonMode,
    this.cursorColor,
    this.decoration,
    this.prefix,
    this.suffix,
    this.onChange,
    this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return CupertinoTextField(
      controller: controller,
      focusNode: focusNode,
      decoration: decoration ?? const BoxDecoration(),
      style: TextStyle(
        fontSize: fontSize ?? 15,
        fontWeight: fontWeight ?? FkFont.normalFontWeight,
        color: color ?? FKColor.blackColor,
      ),
      placeholder: placeholder ?? FKConString.searchPlaceholder,
      placeholderStyle: TextStyle(
        fontSize: placeholderFontSize ?? 15,
        fontWeight: placeholderFontWeight ?? FkFont.normalFontWeight,
        color: placeholderColor ?? FKColor.grayColor,
      ),
      keyboardType: keyboardType ?? TextInputType.text,
      textInputAction: textInputAction,
      padding: contentPadding ?? const EdgeInsets.all(5),
      cursorColor: cursorColor ?? FKColor.blackColor,
      prefix: prefix,
      suffix: suffix,
      clearButtonMode: clearButtonMode ?? OverlayVisibilityMode.never,
      onChanged: onChange,
      onSubmitted: onSubmit,
    );
  }
}
