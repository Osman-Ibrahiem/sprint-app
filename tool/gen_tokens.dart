// Generates lib/core/tokens/*.g.dart and docs/design-system-v2/tokens.css from
// docs/design-system-v2/tokens.json.
//
// Run: dart run tool/gen_tokens.dart
// Contract: specs/001-foundation/contracts/tokens.md
//
// `generateTokens` is pure so the drift test can regenerate in memory.
import 'dart:convert';
import 'dart:io';

const tokensPath = 'docs/design-system-v2/tokens.json';
const outDir = 'lib/core/tokens';
const cssPath = 'docs/design-system-v2/tokens.css';

const _header = '''// GENERATED CODE - DO NOT EDIT.
// Source: docs/design-system-v2/tokens.json (run `dart run tool/gen_tokens.dart`).
// dart format off
''';

void main() {
  final json =
      jsonDecode(File(tokensPath).readAsStringSync()) as Map<String, dynamic>;
  final files = generateTokens(json);
  Directory(outDir).createSync(recursive: true);
  files.forEach((name, content) {
    File('$outDir/$name').writeAsStringSync(content);
  });
  File(cssPath).writeAsStringSync(generateCss(json));
  stdout.writeln('Wrote ${files.length} token files to $outDir and $cssPath');
}

/// Returns file name -> generated source for every token file.
Map<String, String> generateTokens(Map<String, dynamic> json) {
  return {
    'sprint_colors.g.dart': _colors(json),
    'sprint_spacing.g.dart': _spacing(json),
    'sprint_radius.g.dart': _radius(json),
    'sprint_size.g.dart': _size(json),
    'sprint_motion.g.dart': _motion(json),
    'sprint_text.g.dart': _text(json),
    'sprint_blur.g.dart': _blur(json),
    'sprint_opacity.g.dart': _opacity(json),
    'sprint_stroke.g.dart': _stroke(json),
  };
}

// ---------------------------------------------------------------- helpers

String camel(String kebab) {
  final parts = kebab.split('-');
  return parts.first +
      parts.skip(1).map((p) => p[0].toUpperCase() + p.substring(1)).join();
}

num _px(String v) => num.parse(v.replaceAll('px', '').replaceAll('ms', ''));

String _num(num v) {
  final d = v.toDouble();
  return d == d.roundToDouble() ? d.toStringAsFixed(1) : d.toString();
}

List<Map<String, dynamic>> _tokens(Map<String, dynamic> json, String group) =>
    ((json[group] as Map<String, dynamic>)['tokens'] as List)
        .cast<Map<String, dynamic>>();

String _color(String v) {
  final s = v.trim();
  if (s.startsWith('#')) {
    final hex = s.substring(1).toUpperCase();
    return 'Color(0xFF$hex)';
  }
  final m = RegExp(r'rgba\((\d+),\s*(\d+),\s*(\d+),\s*([\d.]+)\)').firstMatch(s);
  if (m != null) {
    final a = (double.parse(m.group(4)!) * 255).round();
    String h(String x) => int.parse(x).toRadixString(16).padLeft(2, '0');
    final hex = '${a.toRadixString(16).padLeft(2, '0')}'
            '${h(m.group(1)!)}${h(m.group(2)!)}${h(m.group(3)!)}'
        .toUpperCase();
    return 'Color(0x$hex)';
  }
  throw FormatException('Unsupported colour: $v');
}

// ----------------------------------------------------------------- colors

String _colors(Map<String, dynamic> json) {
  final tokens = _tokens(json, 'color');
  final names = tokens.map((t) => t['name'] as String).toList();

  final hcAll =
      (json['highContrast'] as Map<String, dynamic>?) ?? <String, dynamic>{};

  // [hc] true applies the Increase Contrast overrides of that theme.
  String resolve(Map<String, dynamic> t, String theme, {bool hc = false}) {
    final over = hc
        ? (hcAll[theme] as Map<String, dynamic>? ?? <String, dynamic>{})
        : <String, dynamic>{};
    String value(Map<String, dynamic> x) {
      final name = x['name'] as String;
      if (over.containsKey(name)) return over[name] as String;
      final raw = x['value'];
      var v = raw is Map ? raw[theme] as String : raw as String;
      if (v.startsWith('{') && v.endsWith('}')) {
        final ref = v.substring(1, v.length - 1);
        v = value(tokens.firstWhere((y) => y['name'] == ref));
      }
      return v;
    }

    return _color(value(t));
  }

  final shadows = _tokens(json, 'shadow');

  String boxShadows(String value) {
    if (value.trim() == 'none') return '<BoxShadow>[]';
    final layers = RegExp(
      r'(-?\d+)(?:px)?\s+(-?\d+)(?:px)?\s+(\d+)(?:px)?\s+(rgba\([^)]*\))',
    ).allMatches(value);
    final items = layers.map((m) {
      return 'BoxShadow(offset: Offset(${_num(num.parse(m.group(1)!))}, '
          '${_num(num.parse(m.group(2)!))}), blurRadius: '
          '${_num(num.parse(m.group(3)!))}, color: ${_color(m.group(4)!)})';
    }).join(',\n    ');
    return '<BoxShadow>[\n    $items,\n  ]';
  }

  final b = StringBuffer(_header)
    ..writeln("import 'package:flutter/material.dart';")
    ..writeln()
    ..writeln('@immutable')
    ..writeln('class SprintColors extends ThemeExtension<SprintColors> {')
    ..writeln('  const SprintColors({');
  for (final n in names) {
    b.writeln('    required this.${camel(n)},');
  }
  for (final s in shadows) {
    b.writeln('    required this.${camel(s['name'] as String)},');
  }
  b.writeln('  });\n');
  for (final n in names) {
    b.writeln('  final Color ${camel(n)};');
  }
  for (final s in shadows) {
    b.writeln('  final List<BoxShadow> ${camel(s['name'] as String)};');
  }

  for (final (theme, base, hc) in [
    ('light', 'light', false),
    ('dark', 'dark', false),
    ('lightHighContrast', 'light', true),
    ('darkHighContrast', 'dark', true),
  ]) {
    b.writeln('\n  static const SprintColors $theme = SprintColors(');
    for (final t in tokens) {
      b.writeln('    ${camel(t['name'] as String)}: ${resolve(t, base, hc: hc)},');
    }
    for (final s in shadows) {
      final v = (s['value'] as Map)[base] as String;
      b.writeln('    ${camel(s['name'] as String)}: ${boxShadows(v)},');
    }
    b.writeln('  );');
  }

  b
    ..writeln('\n  @override')
    ..writeln('  SprintColors copyWith({');
  for (final n in names) {
    b.writeln('    Color? ${camel(n)},');
  }
  for (final s in shadows) {
    b.writeln('    List<BoxShadow>? ${camel(s['name'] as String)},');
  }
  b.writeln('  }) {\n    return SprintColors(');
  for (final n in names) {
    b.writeln('      ${camel(n)}: ${camel(n)} ?? this.${camel(n)},');
  }
  for (final s in shadows) {
    final c = camel(s['name'] as String);
    b.writeln('      $c: $c ?? this.$c,');
  }
  b
    ..writeln('    );\n  }\n')
    ..writeln('  @override')
    ..writeln('  SprintColors lerp(ThemeExtension<SprintColors>? other, double t) {')
    ..writeln('    if (other is! SprintColors) return this;')
    ..writeln('    return SprintColors(');
  for (final n in names) {
    final c = camel(n);
    b.writeln('      $c: Color.lerp($c, other.$c, t)!,');
  }
  for (final s in shadows) {
    final c = camel(s['name'] as String);
    b.writeln('      $c: BoxShadow.lerpList($c, other.$c, t)!,');
  }
  b
    ..writeln('    );')
    ..writeln('  }')
    ..writeln('}');
  return b.toString();
}

// ------------------------------------------------------- spacing / radius

String _spacing(Map<String, dynamic> json) {
  final b = StringBuffer(_header)
    ..writeln('abstract final class SprintSpacing {');
  for (final t in _tokens(json, 'spacing')) {
    final n = (t['name'] as String).replaceFirst('space-', 'space');
    b.writeln('  static const double $n = ${_num(_px(t['value'] as String))};');
  }
  b.writeln('}');
  return b.toString();
}

String _radius(Map<String, dynamic> json) {
  final b = StringBuffer(_header)
    ..writeln("import 'package:flutter/widgets.dart';")
    ..writeln()
    ..writeln('abstract final class SprintRadius {');
  for (final t in _tokens(json, 'radius')) {
    final n = (t['name'] as String).replaceFirst('radius-', '');
    final v = _num(_px(t['value'] as String));
    b
      ..writeln('  static const double $n = $v;')
      ..writeln('  static const Radius ${n}Radius = Radius.circular($v);')
      ..writeln(
        '  static const BorderRadius ${n}Border = '
        'BorderRadius.all(${n}Radius);',
      );
  }
  b.writeln('}');
  return b.toString();
}

// -------------------------------------------------------------- size / bp

String _size(Map<String, dynamic> json) {
  final b = StringBuffer(_header)..writeln('abstract final class SprintSize {');
  for (final t in _tokens(json, 'size')) {
    b.writeln(
      '  static const double ${camel(t['name'] as String)} = '
      '${_num(_px(t['value'] as String))};',
    );
  }
  b.writeln();
  for (final t in _tokens(json, 'breakpoint')) {
    final n = camel((t['name'] as String).replaceFirst('bp-', 'bp-'));
    b.writeln(
      '  static const double $n = ${_num(_px(t['value'] as String))};',
    );
  }
  b.writeln('}');
  return b.toString();
}

// ----------------------------------------------------------------- motion

String _motion(Map<String, dynamic> json) {
  final b = StringBuffer(_header)
    ..writeln("import 'package:flutter/animation.dart';")
    ..writeln()
    ..writeln('abstract final class SprintMotion {');
  for (final t in _tokens(json, 'motion')) {
    final name = t['name'] as String;
    final v = t['value'] as String;
    if (name.startsWith('duration-')) {
      b.writeln(
        '  static const Duration ${camel(name)} = '
        'Duration(milliseconds: ${_px(v).toInt()});',
      );
    } else {
      final m = RegExp(r'cubic-bezier\(([^)]*)\)').firstMatch(v)!;
      final p = m.group(1)!.split(',').map((e) => _num(num.parse(e.trim())));
      b.writeln('  static const Cubic ${camel(name)} = Cubic(${p.join(', ')});');
    }
  }
  b.writeln('}');
  return b.toString();
}

// ------------------------------------------------------------------- text

String _text(Map<String, dynamic> json) {
  final type = json['type'] as Map<String, dynamic>;
  final families = type['families'] as Map<String, dynamic>;
  String family(String key) {
    final m = RegExp(r'"([^"]+)"').firstMatch(families[key] as String)!;
    return m.group(1)!;
  }

  // The generic families after the first name, e.g. `system-ui, sans-serif`.
  // They apply while a bundled font is still loading or if it fails, and the
  // explicit `height` keeps the line height the same either way (edge case in
  // the spec: "fonts fail to load").
  List<String> fallback(String key) {
    final rest = (families[key] as String)
        .replaceFirst(RegExp(r'^\s*"[^"]+"\s*,?'), '')
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty);
    return rest.toList();
  }

  final b = StringBuffer(_header)
    ..writeln("import 'package:flutter/painting.dart';")
    ..writeln()
    ..writeln('abstract final class SprintText {');
  for (final g in (type['groups'] as List).cast<Map<String, dynamic>>()) {
    final fam = family(g['family'] as String);
    final fall = fallback(g['family'] as String);
    for (final s in (g['styles'] as List).cast<Map<String, dynamic>>()) {
      final size = _px(s['fontSize'] as String);
      final lh = _px(s['lineHeight'] as String);
      final w = s['fontWeight'] as int;
      final ls = s['letterSpacing'] as String?;
      b
        ..writeln('  static const TextStyle ${camel(s['name'] as String)} = '
            'TextStyle(')
        ..writeln("    fontFamily: '$fam',")
        ..writeln(
          '    fontFamilyFallback: [${fall.map((e) => "'$e'").join(', ')}],',
        )
        ..writeln('    fontSize: ${_num(size)},')
        ..writeln('    fontWeight: FontWeight.w$w,')
        ..writeln('    height: ${_num(lh / size)},');
      if (ls != null && ls.endsWith('em')) {
        final em = double.parse(ls.replaceAll('em', ''));
        b.writeln('    letterSpacing: ${_num(em * size)},');
      }
      b.writeln('  );');
    }
  }
  b.writeln('}');
  return b.toString();
}

// ------------------------------------------------------------------- blur

/// Blur tokens are CSS blur values, which are the same unit as Flutter's
/// `ImageFilter.blur` sigma (one standard deviation). Figma's background-blur
/// radius is twice that and lives in the token's `figma` field.
String _blur(Map<String, dynamic> json) {
  final b = StringBuffer(_header)..writeln('abstract final class SprintBlur {');
  for (final t in _tokens(json, 'blur')) {
    final n = camel((t['name'] as String).replaceFirst('blur-', ''));
    b
      ..writeln('  /// Flutter sigma (= CSS blur); Figma radius ${t['figma']}.')
      ..writeln(
        '  static const double ${n}Sigma = ${_num(_px(t['value'] as String))};',
      );
  }
  b.writeln('}');
  return b.toString();
}

// -------------------------------------------------------------------- css

/// The CSS custom properties the HTML previews read (`tokens.css`).
String generateCss(Map<String, dynamic> json) {
  final colors = _tokens(json, 'color');
  final shadows = _tokens(json, 'shadow');

  String colorValue(Map<String, dynamic> t, String theme) {
    final raw = t['value'];
    final v = raw is Map ? raw[theme] as String : raw as String;
    if (v.startsWith('{') && v.endsWith('}')) {
      return 'var(--${v.substring(1, v.length - 1)})';
    }
    return v;
  }

  void themeBlock(StringBuffer b, String theme) {
    for (final t in colors) {
      b.writeln('  --${t['name']}: ${colorValue(t, theme)};');
    }
    for (final s in shadows) {
      b.writeln('  --${s['name']}: ${(s['value'] as Map)[theme]};');
    }
  }

  final b = StringBuffer(
    '/* Sprint — generated from tokens.json. Do not edit by hand. */\n',
  )..writeln(':root, [data-theme="light"] {');
  themeBlock(b, 'light');
  b
    ..writeln('}')
    ..writeln('[data-theme="dark"] {');
  themeBlock(b, 'dark');
  b
    ..writeln('}')
    ..writeln(
      '@media (prefers-color-scheme: dark) { '
      ':root:not([data-theme="light"]) {',
    );
  themeBlock(b, 'dark');
  b
    ..writeln('} }')
    ..writeln(':root {');
  for (final group in [
    'spacing',
    'radius',
    'size',
    'breakpoint',
    'blur',
    'opacity',
    'stroke',
  ]) {
    for (final t in _tokens(json, group)) {
      b.writeln('  --${t['name']}: ${t['value']};');
    }
  }
  final families =
      (json['type'] as Map<String, dynamic>)['families'] as Map<String, dynamic>;
  families.forEach((k, v) => b.writeln('  --font-$k: $v;'));
  for (final g in ((json['type'] as Map<String, dynamic>)['groups'] as List)
      .cast<Map<String, dynamic>>()) {
    for (final t in (g['styles'] as List).cast<Map<String, dynamic>>()) {
      b.writeln(
        '  --type-${t['name']}: ${t['fontWeight']} ${t['fontSize']}/'
        '${t['lineHeight']} var(--font-${g['family']});',
      );
    }
  }
  for (final t in _tokens(json, 'motion')) {
    b.writeln('  --${t['name']}: ${t['value']};');
  }
  b.writeln('}');
  return b.toString();
}

// ----------------------------------------------------- opacity and stroke

String _opacity(Map<String, dynamic> json) {
  final b = StringBuffer(_header)..writeln('abstract final class SprintOpacity {');
  for (final t in _tokens(json, 'opacity')) {
    final n = camel((t['name'] as String).replaceFirst('opacity-', ''));
    b.writeln('  static const double $n = ${t['value']};');
  }
  b.writeln('}');
  return b.toString();
}

String _stroke(Map<String, dynamic> json) {
  final b = StringBuffer(_header)..writeln('abstract final class SprintStroke {');
  for (final t in _tokens(json, 'stroke')) {
    final n = camel((t['name'] as String).replaceFirst('stroke-', ''));
    b.writeln('  static const double $n = ${_num(_px(t['value'] as String))};');
  }
  b.writeln('}');
  return b.toString();
}
