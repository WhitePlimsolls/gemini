//单例
import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

enum FKNetStatus {
  unknow,
  wifi, //蓝牙、以太网、vpn
  mobile,
  none,
}

class FKNetConnectivity extends ChangeNotifier {
  FKNetStatus _netStatus = FKNetStatus.unknow;
  FKNetStatus get netStatus => _netStatus;
  set netStatus(FKNetStatus value) {
    if (_netStatus == value) {
      return;
    }
    _netStatus = value;
    notifyListeners();
  }

  bool get isWifi {
    return netStatus == FKNetStatus.wifi;
  }

  StreamSubscription<ConnectivityResult>? _connectivitySubscription;
  FKNetConnectivity() {
    _connectivitySubscription =
        Connectivity().onConnectivityChanged.listen((result) {
      _updateConnectivityStatus(result);
    });
  }
  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    super.dispose();
  }

  void _updateConnectivityStatus(ConnectivityResult result) {
    FKNetStatus status = FKNetStatus.unknow;

    switch (result) {
      case ConnectivityResult.bluetooth:
        status = FKNetStatus.wifi;
        break;
      case ConnectivityResult.wifi:
        status = FKNetStatus.wifi;
        break;
      case ConnectivityResult.ethernet:
        status = FKNetStatus.wifi;
        break;
      case ConnectivityResult.mobile:
        status = FKNetStatus.mobile;
        break;
      case ConnectivityResult.none:
        status = FKNetStatus.none;
        break;
      case ConnectivityResult.vpn:
        status = FKNetStatus.wifi;
        break;
      case ConnectivityResult.other:
        status = FKNetStatus.wifi;
        break;
      default:
        status = FKNetStatus.unknow;
    }
    netStatus = status;
  }

  void getCurrentNetStatus() async {
    final result = await Connectivity().checkConnectivity();
    _updateConnectivityStatus(result);
  }
}
