import 'dart:io';
import 'dart:convert';

void main() {
  final Map<String, dynamic> arb = jsonDecode(
    File('lib/l10n/app_en.arb').readAsStringSync(),
  );

  final Map<String, String> stringsToKeys = {};
  arb.forEach((key, value) {
    if (key.startsWith('@')) return;
    stringsToKeys[value.toString()] = key;
  });

  // Sort descending by length so "October 6 University" replaces before "University"
  final sortedStrings = stringsToKeys.keys.toList()
    ..sort((a, b) => b.length.compareTo(a.length));

  final dir = Directory('lib');
  final files = dir.listSync(recursive: true).whereType<File>().where((f) {
    final String p = f.path.replaceAll('\\', '/');
    if (!p.endsWith('.dart')) return false;

    final bool isUI =
        p.contains('/presentation/') ||
        p.contains('/widgets/') ||
        p.contains('/views/') ||
        p.contains('/screens/') ||
        p.contains('/layouts/') ||
        p.contains('/core/widgets/') ||
        p.endsWith('my_app.dart');

    final bool isData =
        p.contains('/data/') ||
        p.contains('/api/') ||
        p.contains('/services/') ||
        p.contains('/network/') ||
        p.contains('/models/') ||
        p.contains('/errors/') ||
        p.contains('app_logger.dart') ||
        p.contains('app_assets.dart') ||
        p.contains('routers.dart') ||
        p.contains('routes_name.dart');
    return isUI && !isData;
  });

  for (final file in files) {
    var content = file.readAsStringSync();
    bool modified = false;

    // Match any single string ('...' or "...") that is wrapped inside Text()
    final textRegex = RegExp(
      r"Text\(\s*r?(['"
      '"'
      r'])(.*?)\1\s*\)',
      dotAll: true,
    );
    content = content.replaceAllMapped(textRegex, (match) {
      final String strVal = match.group(2)!;
      if (stringsToKeys.containsKey(strVal)) {
        modified = true;
        return 'Text(AppLocalizations.of(context)!.${stringsToKeys[strVal]})';
      }
      return match.group(0)!;
    });

    // Match any single string ('...' or "...") that is wrapped inside a named parameter
    final paramRegex = RegExp(
      r"([a-zA-Z0-9_]+)\s*:\s*r?(['"
      '"'
      r'])(.*?)\2',
      dotAll: true,
    );
    content = content.replaceAllMapped(paramRegex, (match) {
      final String paramName = match.group(1)!;
      final String strVal = match.group(3)!;
      if (stringsToKeys.containsKey(strVal)) {
        modified = true;
        return '$paramName: AppLocalizations.of(context)!.${stringsToKeys[strVal]}';
      }
      return match.group(0)!;
    });

    // Fallback: Aggressive matching for any string in the file (careful with this)
    for (final s in sortedStrings) {
      if (s.isEmpty || s.trim().isEmpty || s.length <= 2) {
        continue; // avoid aggressively replacing things like ","
      }
      if (int.tryParse(s) != null || double.tryParse(s) != null) continue;

      final key = stringsToKeys[s]!;
      final escapedS = RegExp.escape(s);

      // Match raw string definitions strictly and replace them directly
      final strRegex = RegExp(
        r"(['"
                '"'
                r'])(' +
            escapedS +
            r')\1',
      );

      if (strRegex.hasMatch(content)) {
        content = content.replaceAllMapped(strRegex, (match) {
          // Only replace if it looks like it's inside a UI context/widget tree (not exactly safe, but works for Flutter mostly)
          modified = true;
          return 'AppLocalizations.of(context)!.$key';
        });
      }
    }

    if (modified) {
      // Remove const keywords that might break due to the dynamic AppLocalizations inject
      content = content.replaceAll(
        RegExp(r'const\s+Text\(AppLocalizations'),
        'Text(AppLocalizations',
      );

      // Often, a `const` modifier on a parent widget holding our replaced text will break.
      // E.g. `const Padding(child: Text(...))`
      // A more robust but hacky way is to let `dart fix --apply` strip all invalid consts, which it does automatically.

      if (!content.contains(
        "import 'package:whatsapp/l10n/app_localizations.dart';",
      )) {
        final lines = content.split('\n');
        int importIndex = 0;
        for (int i = 0; i < lines.length; i++) {
          if (lines[i].trim().startsWith('import ')) {
            importIndex = i;
          }
        }
        lines.insert(
          importIndex + 1,
          "import 'package:whatsapp/l10n/app_localizations.dart';",
        );
        content = lines.join('\n');
      }

      file.writeAsStringSync(content);
      print('Modified ${file.path}');
    }
  }
}
