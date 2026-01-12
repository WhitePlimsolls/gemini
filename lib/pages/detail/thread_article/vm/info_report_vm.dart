import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/network/api_service.dart';
import 'package:flyert/core/shared/widgets/base/base_vm.dart';
import 'package:flyert/core/wrappers/toast_wrapper.dart';

enum FKReportType {
  unknow,
  thread,
  comment,
  user,
  photo,
}

class FKInfoReportVM extends FKBaseVM {
  final FKReportType type;
  final int? tid;
  final int? fid;
  final int? pid; // rid in API
  final int? uid;
  final int? aid;
  final int? threadSpecial; // Added to support logic found in original page

  FKInfoReportVM({
    required this.type,
    this.tid,
    this.fid,
    this.pid,
    this.uid,
    this.aid,
    this.threadSpecial,
  });

  List<String> _reportReasons = [];
  List<String> get reportReasons => _reportReasons;

  int _selectedIndex = -1;
  int get selectedIndex => _selectedIndex;

  String _errorMsg = '';
  String get errorMsg => _errorMsg;

  void setSelectedIndex(int index) {
    if (_selectedIndex == index) return;
    _selectedIndex = index;
    notifyListeners();
  }

  Future<void> fetchReportReasons() async {
    String reasonType = 'reportreason';

    // type: reportreason thread, reportmemreason user, reportattachreason photo, haowenreason special
    switch (type) {
      case FKReportType.thread:
        if (threadSpecial == 6) {
          reasonType = 'haowenreason';
        }
        break;
      case FKReportType.user:
        reasonType = 'reportmemreason';
        break;
      case FKReportType.photo:
        reasonType = 'reportattachreason';
        break;
      default:
        break;
    }

    try {
      if (status == FKNetWorkingStatus.loading) return;
      status = FKNetWorkingStatus.loading;

      final reasons = await FKApiService.getReportReasons(type: reasonType);
      _reportReasons = reasons;
      _selectedIndex = -1;
      status = successStatusForValue(_reportReasons);
    } catch (e) {
      _errorMsg = e.toString();
      status = FKNetWorkingStatus.failed;
    }
  }

  Future<bool> submitReport() async {
    if (_reportReasons.isEmpty ||
        _selectedIndex < 0 ||
        _selectedIndex >= _reportReasons.length) {
      return false;
    }
    final reason = _reportReasons[_selectedIndex];

    try {
      bool success = false;
      switch (type) {
        case FKReportType.thread:
          success = await FKApiService.reportThread(
            fid: fid ?? 0,
            tid: tid ?? 0,
            rid: pid ?? (tid ?? 0),
            reason: reason,
          );
          break;
        case FKReportType.user:
          success = await FKApiService.reportUser(
            uid: uid ?? 0,
            reason: reason,
          );
          break;
        case FKReportType.photo:
          success = await FKApiService.reportPhoto(
            aid: aid ?? 0,
            tid: tid ?? 0,
            fid: fid ?? 0,
            reason: reason,
          );
          break;
        default:
          break;
      }
      return success;
    } catch (e) {
      return false;
    }
  }
}
