import 'dart:ffi';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flyert/app/routes/route_utils.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/constants/fk_font.dart';
import 'package:flyert/core/constants/fk_page_key.dart';
import 'package:flyert/core/constants/fk_size.dart';
import 'package:flyert/core/extensions/object_extension.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/custom_navigation_bar.dart';
import 'package:flyert/core/wrappers/preferences.dart';
import 'package:flyert/core/wrappers/toast_wrapper.dart';
import 'package:flyert/pages/detail/thread_article/controller/thread_detail_page.dart';
import 'package:flyert/pages/home/main/model/search_key_model.dart';
import 'package:flyert/pages/home/main/view_model/home_search_key_vm.dart';
import 'package:flyert/pages/search/main/view/association/search_association_view.dart';
import 'package:flyert/pages/search/main/view/history/search_history_view.dart';
import 'package:flyert/pages/search/main/view/search_input_view.dart';
import 'package:flyert/pages/search/main/view/result/search_result_view.dart';
import 'package:flyert/pages/search/main/vm/main_search_vm.dart';
import 'package:flyert/pages/search/main/vm/search_history_vm.dart';
import 'package:flyert/pages/web/main/common_web_page.dart';
import 'package:provider/provider.dart';
import 'package:visibility_detector/visibility_detector.dart';

class FKMainSearchPage extends StatefulWidget {
  final FKHomeSearchKeyModel? model;
  const FKMainSearchPage({super.key, this.model});

  @override
  State<FKMainSearchPage> createState() => _FKMainSearchPageState();
}

class _FKMainSearchPageState extends State<FKMainSearchPage> {
  FKHomeSearchKeyModel? _keyModel;
  late TextEditingController _editingController;
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    //init model
    _keyModel = widget.model;
    if (_keyModel == null) {
      final vm = context.read<FKHomeSearchKeyVM>();
      _keyModel = _randomModelFromList(vm.keywordList);
      if (_keyModel == null) {
        vm.startNetWorking();
      }
    }
    _editingController = TextEditingController();
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _editingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = FKMainSearchVM(
        editingController: _editingController, focusNode: _focusNode);
    final hisVm = FKSearchHistoryVM();
    return VisibilityDetector(
        key: const Key(FKPageKey.searchPage),
        child: MultiProvider(
          providers: [
            ChangeNotifierProvider(
              create: (_) {
                return vm;
              },
            ),
            ChangeNotifierProvider(
              create: (_) {
                hisVm.startNetWorking();
                return hisVm;
              },
            ),
          ],
          child: Scaffold(
            backgroundColor: FKColor.whiteColor,
            appBar: _buildAppBar(vm, hisVm),
            body: _buildContentView(),
          ),
        ),
        onVisibilityChanged: (VisibilityInfo info) {
          if (info.visibleFraction == 1) {
          } else {
            _focusNode.unfocus();
          }
        });
  }

  FKNavigationBar _buildAppBar(FKMainSearchVM vm, FKSearchHistoryVM hisVM) {
    Widget view;
    if (_keyModel == null) {
      view = Selector<FKHomeSearchKeyVM, List<FKHomeSearchKeyModel>?>(
          builder: (ctx, list, _) {
        _keyModel = _randomModelFromList(list);
        return _buildInputView(vm, hisVM);
      }, selector: (ctx, vm) {
        return vm.keywordList;
      });
    } else {
      view = _buildInputView(vm, hisVM);
    }
    final btn = GestureDetector(
      onTap: () {
        FKRouteUtils.pop(context);
      },
      child: const SizedBox(
        width: 44,
        height: FKSize.navigationBarHeight,
        child: Center(
          child: Text(
            '取消',
            style: TextStyle(
                fontSize: 16,
                fontWeight: FkFont.normalFontWeight,
                color: FKColor.blackColor),
          ),
        ),
      ),
    );
    view = Row(
      children: [view, btn],
    );

    return FKNavigationBar(
      showNavBack: false,
      title: view,
    );
  }

  Widget _buildInputView(FKMainSearchVM vm, FKSearchHistoryVM hisVM) {
    final inputW = ScreenUtil().screenWidth - FKSize.commonEdge * 2 - 44;
    return FKSearchInputView(
      editingController: _editingController,
      focusNode: _focusNode,
      width: inputW,
      placeholder: _keyModel?.displaytitle,
      onChange: (str) {
        if (str.isEmpty) {
          vm.changeShowType(FKMainSearchShowType.history);
        } else {
          vm.getKeyWordAssociation(str);
        }
      },
      onSubmit: (str) {
        if (str.isEmpty) {
          onSelectedSearchModel(widget.model, context);
          return;
        }

        if (str.startsWith('tid_')) {
          final tid = int.tryParse(str.substring(4));
          if (tid != null && tid > 0) {
            FKRouteUtils.push(
              context,
              FKThreadDetailPage(tid: tid),
            );
            hisVM.insertHistData(str);
            return;
          }
        }

        hisVM.insertHistData(str);
        vm.getSearchResult(str);
      },
    );
  }

  FKHomeSearchKeyModel? _randomModelFromList(List<FKHomeSearchKeyModel>? list) {
    if (list != null && list.isNotEmpty) {
      if (list.length > 1) {
        return list[Random().nextInt(list.length)];
      } else {
        return list.first;
      }
    }
    return null;
  }

  Widget _buildContentView() {
    return Selector<FKMainSearchVM, FKMainSearchShowType>(
        builder: (ctx, type, _) {
      if (type == FKMainSearchShowType.association) {
        return const FKSearchAssociationView();
      }
      if (type == FKMainSearchShowType.result) {
        return FKSearchResultView(
          kw: _editingController.text,
        );
      }
      return const FKSearchHistoryView();
    }, selector: (_, vm) {
      return vm.showType;
    });
  }
}

void onSelectedSearchModel(FKHomeSearchKeyModel? model, BuildContext ctx) {
  if (model != null) {
    if (model.type == 'thread') {
      final tid = int.tryParse(model.urlid ?? '');
      if (tid != null && tid > 0) {
        FKRouteUtils.push(ctx, FKThreadDetailPage(tid: tid));
      }
    } else if (model.type == 'h5') {
      if (model.urlid.fkIsURLLink()) {
        FKRouteUtils.push(
          ctx,
          FKCommonWebPage(
            url: model.urlid ?? '',
          ),
        );
      }
    }
  }
}
