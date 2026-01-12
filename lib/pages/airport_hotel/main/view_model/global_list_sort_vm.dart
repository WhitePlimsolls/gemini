import 'package:flutter/material.dart';
import 'package:flyert/core/wrappers/preferences.dart';

enum FKListSortType {
  reply,
  post,
}
//notification

class FKGlobalListSortVM extends ChangeNotifier {
  static const replyTitle = '最新回复';
  static const postTitle = '最新发帖';
  static const replySort = 'lastpost';
  static const postSort = 'dateline';

  FKListSortType _sortType = FKListSortType.reply;

  FKListSortType get sortType => _sortType;

  set sortType(FKListSortType value) {
    if (_sortType == value) return;
    _sortType = value;
    notifyListeners();
    _cacheSortType(value); // 自动缓存
  }

  void changeSortWithTitle(String title) {
    if (title == postTitle) {
      sortType = FKListSortType.post;
    } else if (title == replyTitle) {
      sortType = FKListSortType.reply;
    }
  }

  /// 初始化时加载缓存
  Future<void> initialize() async {
    _sortType = await loadCacheType();
    notifyListeners(); // 通知 UI 更新
  }

  /// 获取排序类型对应的数据
  static ({String sort, String title}) sortDataForType(FKListSortType type) {
    return switch (type) {
      FKListSortType.reply => (sort: replySort, title: replyTitle),
      FKListSortType.post => (sort: postSort, title: postTitle),
    };
  }

  /// 从缓存加载排序类型
  static Future<FKListSortType> loadCacheType() async {
    final sort = await FKPreference.stringForKey(FKPreference.listDataSort);
    //default is reply
    return sort == postSort ? FKListSortType.post : FKListSortType.reply;
  }

  /// 缓存当前排序类型
  Future<void> _cacheSortType(FKListSortType type) async {
    final sortData = sortDataForType(type);
    await FKPreference.setStringForKey(
        FKPreference.listDataSort, sortData.sort);
  }
}
