import 'package:html_unescape/html_unescape.dart';

extension FKHtmlString on String {
  String fkConvertHtmlCode() {
    final unescape = HtmlUnescape();
    return unescape.convert(this);
  }

  String fkDeleteHtmlString() {
    final html = _deleteAllTagsWithReg(r'<[^>]*>');
    return html.fkConvertHtmlCode();
  }

  String fkDeletePstatusHtml() {
    var html = this;
    if (!html.contains('<i class="pstatus">')) {
      return html;
    }
    html = _deleteAllTagsWithReg(r'<i class="pstatus">.*?</i>');
    return html;
  }

  String fkDeleteEditTime() {
    var html = this;
    if (!html.contains('[i=s]')) {
      return html;
    }
    html = _deleteAllTagsWithReg(r'\[i=s\](.*?)\[/i\]');
    return html;
  }

  String fkDeleteAttach() {
    var html = this;
    if (!html.contains('[attach]')) {
      return html;
    }
    html = _deleteAllTagsWithReg(r'\[attach\][0-9]+\[/attach\]');
    return html;
  }

  String fkDeleteAtext() {
    var html = this;
    if (!html.contains('[atext=')) {
      return html;
    }
    html = _deleteAllTagsWithReg(r'\[atext=[0-9]+\](.*)\[/atext\]');
    return html;
  }

  String fkDeleteEmptyAtexthtml() {
    var html = this;
    if (!html.contains('[atext=')) {
      return html;
    }
    html = _deleteAllTagsWithReg(r'<div class="atext" .*?></div>');
    return html;
  }

  String fkDeleteBlockQuoteHtml() {
    var html = this;
    if (!html.contains('<blockquote>')) {
      return html;
    }
    html = _deleteAllTagsWithReg(r'<blockquote>.*?</blockquote>');
    return html;
  }

  String fkDeletePrefixNl2pHtml() {
    var string = this;
    const delete = "<div class='nl2p'></div>";
    while (string.startsWith(delete)) {
      string = string.substring(delete.length);
    }
    return string;
  }

  String fkDeleteSuffixNl2pHtml() {
    var string = this;
    const delete = "<div class='nl2p'></div>";
    while (string.endsWith(delete)) {
      string = string.substring(0, string.length - delete.length);
    }
    return string;
  }

  String fkDeleteAllNl2pHtml() {
    var string = this;
    const delete = "<div class='nl2p'></div>";
    if (string.contains(delete)) {
      string = string.replaceAll(delete, '');
    }
    return string;
  }

  String fkFormateOliveColor() {
    final string = this;
    if (!string.contains('[color=Olive]')) {
      return string;
    }
    final res = _replaceAllTagsWithReg(
        reg: r'\[color=Olive\](.*?)\[/color\]', groupIndex: 1);
    return res;
  }

  String _deleteAllTagsWithReg(String reg) {
    final html = this;
    // 使用空字符串替换所有匹配的标签
    RegExp exp = RegExp(reg, multiLine: true, caseSensitive: true);
    return html.replaceAll(exp, '');
  }

  String _replaceAllTagsWithReg({required String reg, int? groupIndex}) {
    final string = this;
    final RegExp regExp = RegExp(reg, multiLine: true, caseSensitive: true);
    String result = string.replaceAllMapped(regExp, (Match match) {
      if (groupIndex != null) {
        return match.group(groupIndex) ?? '';
      }
      return '';
    });
    return result;
  }
}
