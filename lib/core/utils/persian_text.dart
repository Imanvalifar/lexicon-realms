import 'package:flutter/widgets.dart';

/// True when [text] contains Persian / Arabic script characters.
bool containsPersianScript(String text) {
  return RegExp(r'[\u0600-\u06FF\uFB8A\u0670]').hasMatch(text);
}

TextDirection directionForText(String text) =>
    containsPersianScript(text) ? TextDirection.rtl : TextDirection.ltr;
