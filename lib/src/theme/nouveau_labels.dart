import 'package:flutter/widgets.dart';

/// Widget defaults follow the nearest locale. Labels supplied by the host
/// remain verbatim. Read these while building to support live locale changes.
extension NouveauLabels on BuildContext {
  String nouveauText(String chinese, String english) =>
      Localizations.maybeLocaleOf(this)?.languageCode == 'zh'
      ? chinese
      : english;
}
