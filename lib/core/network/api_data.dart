import 'package:flyert/core/extensions/object_extension.dart';

class FKApiResponse {
  final bool? success;
  final String? messageval;
  final String? messagestr;
  Map<String, dynamic>? variables;

  FKApiResponse({
    this.success,
    this.messageval,
    this.messagestr,
    this.variables,
  });

  factory FKApiResponse.fromJson(Map<String, dynamic> json) {
    final variables = json.fkSafeMap('Variables');
    final success = variables.fkSafeBool('success');

    var msgDic = variables.fkSafeMap('Message');
    msgDic ??= json.fkSafeMap('Message');

    String? messageval;
    String? messagestr;
    if (msgDic != null) {
      messageval = msgDic.fkSafeString('messageval');
      messagestr = msgDic.fkSafeNoHtmlString('messagestr');
    }
    return FKApiResponse(
      variables: variables,
      success: success,
      messageval: messageval,
      messagestr: messagestr,
    );
  }
}

enum FKApiErrorType {
  connectionTimeout,
  sendTimeout,
  receiveTimeout,
  badCertificate,
  badResponse,
  cancel,
  connectionError,
  unknown,
}

class FKApiError implements Exception {
  final FKApiErrorType type;
  final String message;

  FKApiError({
    this.type = FKApiErrorType.unknown,
    this.message = '未知错误',
  });

  factory FKApiError.fromType(FKApiErrorType type, {String? message}) {
    if (message == null || message.isEmpty) {
      message = '未知错误';
      switch (type) {
        case FKApiErrorType.connectionTimeout:
          message = '连接超时';
          break;
        case FKApiErrorType.sendTimeout:
          message = '发送超时';
          break;
        case FKApiErrorType.receiveTimeout:
          message = '接收超时';
          break;
        case FKApiErrorType.badCertificate:
          message = '证书错误';
          break;
        case FKApiErrorType.badResponse:
          message = '响应错误';
          break;
        case FKApiErrorType.cancel:
          message = '取消请求';
          break;
        case FKApiErrorType.connectionError:
          message = '连接错误';
          break;
        case FKApiErrorType.unknown:
          message = '未知错误';
          break;
      }
    }
    return FKApiError(
      type: type,
      message: message,
    );
  }
  @override
  String toString() {
    return 'FKApiError{type: $type, message: $message}';
  }
}
