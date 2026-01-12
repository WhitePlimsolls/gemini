import 'package:flutter/cupertino.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/text_field_view.dart';

class FKSearchInputView extends StatefulWidget {
  final double width;
  final String? placeholder;
  final TextEditingController? editingController;
  final FocusNode? focusNode;
  final void Function(String)? onChange;
  final void Function(String)? onSubmit;

  const FKSearchInputView({
    super.key,
    required this.width,
    this.placeholder,
    this.editingController,
    this.focusNode,
    this.onChange,
    this.onSubmit,
  });

  @override
  State<FKSearchInputView> createState() => _FKSearchInputViewState();
}

class _FKSearchInputViewState extends State<FKSearchInputView> {
  late TextEditingController _editingController;
  @override
  void initState() {
    super.initState();
    _editingController = widget.editingController ?? TextEditingController();
  }

  @override
  void dispose() {
    if (widget.editingController == null) {
      //自行销毁
      _editingController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget textField = FKTextField(
      controller: _editingController,
      focusNode: widget.focusNode,
      placeholder: widget.placeholder,
      textInputAction: TextInputAction.search,
      clearButtonMode: OverlayVisibilityMode.editing,
      contentPadding:
          const EdgeInsets.only(left: 3, right: 15, top: 5, bottom: 5),
      onChange: widget.onChange,
      onSubmit: widget.onSubmit,
    );

    Widget view = Container(
      width: widget.width,
      height: 30,
      decoration: BoxDecoration(
          color: FKColor.grayForeBgColor,
          borderRadius: BorderRadius.circular(3)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Image.asset(
            'assets/images/func/nav_search.png',
            width: 18,
            height: 18,
            color: FKColor.grayColor,
          ),
          Expanded(child: textField),
        ],
      ),
    );
    return view;
  }
}
