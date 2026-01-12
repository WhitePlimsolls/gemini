import 'package:flyert/core/extensions/html_string_extension.dart';

extension FKEXObject on Object? {
  bool fkIsURLLink() {
    final value = this;
    if (value == null) {
      return false;
    }
    if (value is String) {
      if (value.toLowerCase().startsWith('http')) {
        return true;
      }
    }
    return false;
  }

  bool fkIsEmpty() {
    final value = this;

    // 处理 null 值
    if (value == null) {
      return true;
    }

    // 处理集合类型
    if (value is List) {
      return value.isEmpty;
    }
    if (value is Map) {
      return value.isEmpty;
    }
    if (value is Set) {
      return value.isEmpty;
    }
    if (value is Iterable) {
      return value.isEmpty;
    }

    // 处理字符串
    if (value is String) {
      return value.trim().isEmpty;
    }

    // 处理数字类型
    if (value is num) {
      return value == 0;
    }

    // 处理布尔值
    if (value is bool) {
      return !value;
    }

    // 处理日期时间
    if (value is DateTime) {
      return value.millisecondsSinceEpoch == 0;
    }

    // 处理 Duration
    if (value is Duration) {
      return value.inMilliseconds == 0;
    }

    // 处理自定义对象
    if (value is Map<String, dynamic>) {
      return value.isEmpty;
    }

    // 尝试将对象转换为字符串后判断
    try {
      final stringValue = value.toString();
      return stringValue.trim().isEmpty || stringValue == 'null';
    } catch (_) {
      // 忽略错误，继续执行
    }

    // 默认情况下，认为对象有值
    return false;
  }

  bool fkIsNotEmpty() {
    return !fkIsEmpty();
  }

  Map<String, dynamic>? fkSafeMap(String key) {
    final rawValue = this;
    if (rawValue == null) return null;
    if (rawValue is! Map<String, dynamic>) {
      return null;
    }
    final value = rawValue[key];
    if (value == null) {
      return null;
    }
    if (value is Map<String, dynamic>) {
      return value;
    }
    return null;
  }

  // 安全获取 List<dynamic>
  List<dynamic>? fkSafeList(String key) {
    final rawValue = this;
    if (rawValue == null) return null;
    if (rawValue is! Map<String, dynamic>) {
      return null;
    }
    final value = rawValue[key];
    if (value == null) {
      return null;
    }
    if (value is List<dynamic>) {
      return value;
    }
    return null;
  }

  // 安全转换数字字符串
  int? fkSafeInt(String key) {
    final rawValue = this;
    if (rawValue == null) return null;
    if (rawValue is! Map<String, dynamic>) {
      return null;
    }
    final value = rawValue[key];
    if (value == null) return null;
    if (value is int) return value;
    if (value is double) return value.toInt();
    try {
      return int.parse(value.toString());
    } catch (_) {
      return null;
    }
  }

  // 安全转换布尔值（处理 0/1 或字符串 "true"/"false"）
  bool? fkSafeBool(String key) {
    final rawValue = this;
    if (rawValue == null) return null;
    if (rawValue is! Map<String, dynamic>) {
      return null;
    }
    final value = rawValue[key];
    if (value == null) return null;
    if (value is bool) return value;
    final strVal = value.toString().toLowerCase();
    if (strVal == 'true' || strVal == '1') return true;
    if (strVal == 'false' || strVal == '0') return false;
    return null;
  }

  String? fkSafeString(String key) {
    final rawValue = this;
    if (rawValue == null) return null;
    if (rawValue is! Map<String, dynamic>) {
      return null;
    }
    final value = rawValue[key];
    if (value == null) return null;
    if (value is String) return value;
    try {
      final str = value.toString().trim();
      return str;
    } catch (_) {
      return null;
    }
  }

  String? fkSafeNoHtmlString(String key) {
    final rawValue = this;
    final res = rawValue.fkSafeString(key);
    if (res != null && res.isNotEmpty) {
      return res.fkConvertHtmlCode();
    }
    return res;
  }

  // 安全转换浮点数
  double? fkSafeDouble(String key) {
    final rawValue = this;
    if (rawValue == null) return null;
    if (rawValue is! Map<String, dynamic>) {
      return null;
    }
    final value = rawValue[key];
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    try {
      return double.parse(value.toString());
    } catch (_) {
      return null;
    }
  }
}
