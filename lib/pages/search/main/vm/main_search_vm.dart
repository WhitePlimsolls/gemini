import 'package:flutter/widgets.dart';
import 'package:flyert/core/network/api_service.dart';
import 'package:flyert/core/shared/widgets/base/base_vm.dart';

enum FKMainSearchShowType {
  history,
  association,
  result,
}

class FKMainSearchVM extends FKSingleBaseVm {
  final TextEditingController editingController;
  final FocusNode focusNode;
  FKMainSearchVM({required this.editingController, required this.focusNode});

  FKMainSearchShowType showType = FKMainSearchShowType.history;

  String assKey = '';
  List<String>? assList;
  FKNetWorkingStatus assStatus = FKNetWorkingStatus.idle;

  void changeShowType(FKMainSearchShowType type) {
    if (showType == type) {
      return;
    }
    showType = type;
    notifyListeners();
  }

  void getKeyWordAssociation(String keyword) async {
    changeShowType(FKMainSearchShowType.association);
    if (assStatus == FKNetWorkingStatus.loading) {
      return;
    }
    assStatus = FKNetWorkingStatus.loading;
    notifyListeners();

    try {
      assList = await FKApiService.searchAssociation(keyword);
      assKey = keyword;
      assStatus = successStatusForValue(assList);
      notifyListeners();
    } catch (e) {
      assStatus = FKNetWorkingStatus.failed;
      notifyListeners();
    }
  }

  void getSearchResult(String keyword) async {
    focusNode.unfocus();
    editingController.text = keyword;
    changeShowType(FKMainSearchShowType.result);
  }
}
