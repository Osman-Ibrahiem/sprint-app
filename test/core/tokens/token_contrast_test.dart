import 'dart:math' as math;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sprint/core/tokens/sprint_colors.g.dart';

/// WCAG contrast over the token pairs the design system promises in
/// `tokens.json` usages (refactor 000, decisions C1 and C2): text 4.5:1,
/// controls and focus 3:1, in both themes. A future token value that drops a
/// pair below its floor fails here.
void main() {
  double channel(double c) =>
      c <= 0.03928 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();

  double luminance(Color c) =>
      0.2126 * channel(c.r) + 0.7152 * channel(c.g) + 0.0722 * channel(c.b);

  double ratio(Color a, Color b) {
    final la = luminance(a);
    final lb = luminance(b);
    final hi = math.max(la, lb);
    final lo = math.min(la, lb);
    return (hi + 0.05) / (lo + 0.05);
  }

  const text = 4.5;
  const control = 3.0;

  /// (name, foreground, background, floor) for one theme.
  List<(String, Color, Color, double)> pairs(SprintColors c) => [
    // Text and icons on every ground.
    for (final (g, ground) in [
      ('bg', c.bg),
      ('surface', c.surface),
      ('surface-raised', c.surfaceRaised),
      ('surface-sunken', c.surfaceSunken),
    ]) ...[
      ('ink on $g', c.ink, ground, text),
      ('ink-muted on $g', c.inkMuted, ground, text),
      // C1: a bordered control may sit on any ground.
      ('control-border on $g', c.controlBorder, ground, control),
    ],
    // Orange as text or an icon is primary-ink; primary itself is a fill.
    ('primary-ink on surface', c.primaryInk, c.surface, text),
    ('primary-ink on bg', c.primaryInk, c.bg, text),
    ('primary-ink on surface-raised', c.primaryInk, c.surfaceRaised, text),
    // What is chosen, and the grounds of tracks and selected rows.
    ('on-selected on selected', c.onSelected, c.selected, text),
    ('on-selected on selected-hover', c.onSelected, c.selectedHover, text),
    ('on-selected on selected-pressed', c.onSelected, c.selectedPressed, text),
    ('ink-muted on surface-track', c.inkMuted, c.surfaceTrack, text),
    ('ink on segment-on', c.ink, c.segmentOn, text),
    ('ink-muted on row-selected', c.inkMuted, c.rowSelected, text),
    ('on-photo-dark on photo-mist', c.onPhotoDark, c.photoMist, text),
    ('ink-muted on card-selected', c.inkMuted, c.cardSelected, text),
    ('paper-ink on paper', c.paperInk, c.paper, text),
    ('paper-ink-muted on paper', c.paperInkMuted, c.paper, text),
    ('paper-accent on paper', c.paperAccent, c.paper, text),
    ('on-badge on badge', c.onBadge, c.badge, text),
    // Fills and their labels, every state (U1 hover and pressed).
    ('on-primary on primary', c.onPrimary, c.primary, text),
    ('on-primary on primary-hover', c.onPrimary, c.primaryHover, text),
    ('on-primary on primary-pressed', c.onPrimary, c.primaryPressed, text),
    ('on-primary-soft on primary-soft', c.onPrimarySoft, c.primarySoft, text),
    (
      'on-primary-soft on primary-soft-hover',
      c.onPrimarySoft,
      c.primarySoftHover,
      text,
    ),
    (
      'on-primary-soft on primary-soft-pressed',
      c.onPrimarySoft,
      c.primarySoftPressed,
      text,
    ),
    ('on-danger on danger', c.onDanger, c.danger, text),
    ('on-danger on danger-hover', c.onDanger, c.dangerHover, text),
    ('on-danger on danger-pressed', c.onDanger, c.dangerPressed, text),
    // Status colours as text on their soft grounds and on surface (C2).
    ('success on surface', c.success, c.surface, text),
    ('success on success-soft', c.success, c.successSoft, text),
    ('warning on surface', c.warning, c.surface, text),
    ('warning on warning-soft', c.warning, c.warningSoft, text),
    ('danger on surface', c.danger, c.surface, text),
    ('danger on danger-soft', c.danger, c.dangerSoft, text),
    ('danger on danger-soft-hover', c.danger, c.dangerSoftHover, text),
    ('danger on danger-soft-pressed', c.danger, c.dangerSoftPressed, text),
    // Focus ring and the selected fill are controls.
    ('focus-ring on bg', c.focusRing, c.bg, control),
    ('focus-ring on surface', c.focusRing, c.surface, control),
    ('focus-ring on surface-raised', c.focusRing, c.surfaceRaised, control),
    ('primary fill on surface', c.primary, c.surface, control),
    // Scanners need dark modules on a light ground in both themes.
    ('qr-ink on qr-ground', c.qrInk, c.qrGround, text),
  ];

  for (final (theme, colors) in [
    ('light', SprintColors.light),
    ('dark', SprintColors.dark),
  ]) {
    test('every token pair reaches its contrast floor: $theme', () {
      final failures = <String>[];
      for (final (name, fg, bg, floor) in pairs(colors)) {
        final r = ratio(fg, bg);
        if (r < floor) {
          failures.add('$name ${r.toStringAsFixed(2)} < $floor');
        }
      }
      expect(failures, isEmpty, reason: failures.join('\n'));
    });
  }

  test('the measured values of control-border (C1) and success (C2)', () {
    final l = SprintColors.light;
    final d = SprintColors.dark;
    expect(ratio(l.controlBorder, l.bg), closeTo(3.28, 0.01));
    expect(ratio(l.controlBorder, l.surface), closeTo(3.49, 0.01));
    expect(ratio(l.controlBorder, l.surfaceSunken), closeTo(3.16, 0.01));
    expect(ratio(d.controlBorder, d.surfaceRaised), closeTo(3.35, 0.01));
    expect(ratio(l.success, l.successSoft), closeTo(5.59, 0.01));
    expect(ratio(l.success, l.surface), closeTo(6.5, 0.01));
  });

  test('hover and pressed fills differ from their resting fill (U1)', () {
    for (final c in [SprintColors.light, SprintColors.dark]) {
      expect(c.primarySoftHover, isNot(c.primarySoft));
      expect(c.primarySoftPressed, isNot(c.primarySoftHover));
      expect(c.dangerHover, isNot(c.danger));
      expect(c.dangerPressed, isNot(c.dangerHover));
    }
  });

  // H1: Increase Contrast sets: text 7:1, controls and borders 4.5:1.
  for (final (theme, colors) in [
    ('light', SprintColors.lightHighContrast),
    ('dark', SprintColors.darkHighContrast),
  ]) {
    test('high-contrast set reaches 7:1 for text and 4.5:1 for controls: '
        '$theme', () {
      final failures = <String>[];
      for (final (name, fg, bg, floor) in pairs(colors)) {
        // Fills and their labels, status text and the QR are text pairs; a
        // control pair is a border or a focus ring.
        final need = floor == control ? 4.5 : 7.0;
        if (name.startsWith('qr-')) continue;
        final r = ratio(fg, bg);
        if (r < need) failures.add('$name ${r.toStringAsFixed(2)} < $need');
      }
      expect(failures, isEmpty, reason: failures.join('\n'));
    });
  }

  // X14: the tonal steps are perceivable against the resting fill.
  test('tonal hover and pressed steps against primary-soft (X14)', () {
    final l = SprintColors.light;
    expect(
      ratio(l.primarySoftHover, l.primarySoft),
      greaterThanOrEqualTo(1.15),
    );
    expect(
      ratio(l.primarySoftPressed, l.primarySoft),
      greaterThanOrEqualTo(1.35),
    );
    for (final c in [SprintColors.light, SprintColors.dark]) {
      expect(
        ratio(c.onPrimarySoft, c.primarySoftHover),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        ratio(c.onPrimarySoft, c.primarySoftPressed),
        greaterThanOrEqualTo(4.5),
      );
    }
  });

  // X6: chart series are 3:1 on surface and stay apart for colour-blind users.
  for (final (theme, c) in [
    ('light', SprintColors.light),
    ('dark', SprintColors.dark),
  ]) {
    test('chart series: 3:1 on surface and distinct under colour-blind '
        'simulation: $theme', () {
      final series = [c.chart1, c.chart2, c.chart3, c.chart4, c.chart5];
      for (final s in series) {
        expect(ratio(s, c.surface), greaterThanOrEqualTo(3.0));
      }
      expect(c.chartGrid, c.line);
      const matrices = {
        'protan': [
          0.152286,
          1.052583,
          -0.204868,
          0.114503,
          0.786281,
          0.099216,
          -0.003882,
          -0.048116,
          1.051998,
        ],
        'deutan': [
          0.367322,
          0.860646,
          -0.227968,
          0.280085,
          0.672501,
          0.047413,
          -0.011820,
          0.042940,
          0.968881,
        ],
        'tritan': [
          1.255528,
          -0.076749,
          -0.178779,
          -0.078411,
          0.930809,
          0.147602,
          0.004733,
          0.691367,
          0.303900,
        ],
      };
      List<double> lab(List<double> rgb) {
        final x = 0.4124 * rgb[0] + 0.3576 * rgb[1] + 0.1805 * rgb[2];
        final y = 0.2126 * rgb[0] + 0.7152 * rgb[1] + 0.0722 * rgb[2];
        final z = 0.0193 * rgb[0] + 0.1192 * rgb[1] + 0.9505 * rgb[2];
        double f(double t) =>
            t > 0.008856 ? math.pow(t, 1 / 3).toDouble() : 7.787 * t + 16 / 116;
        final fx = f(x / 0.95047), fy = f(y), fz = f(z / 1.08883);
        return [116 * fy - 16, 500 * (fx - fy), 200 * (fy - fz)];
      }

      List<double> lin(Color k) => [channel(k.r), channel(k.g), channel(k.b)];
      for (final entry in [...matrices.entries.map((e) => e.value), null]) {
        final labs = [
          for (final s in series)
            lab(
              entry == null
                  ? lin(s)
                  : [
                      for (var i = 0; i < 3; i++)
                        (entry[i * 3] * lin(s)[0] +
                                entry[i * 3 + 1] * lin(s)[1] +
                                entry[i * 3 + 2] * lin(s)[2])
                            .clamp(0.0, 1.0),
                    ],
            ),
        ];
        for (var a = 0; a < labs.length; a++) {
          for (var b = a + 1; b < labs.length; b++) {
            final d = math.sqrt(
              math.pow(labs[a][0] - labs[b][0], 2) +
                  math.pow(labs[a][1] - labs[b][1], 2) +
                  math.pow(labs[a][2] - labs[b][2], 2),
            );
            expect(d, greaterThan(12), reason: 'series ${a + 1} and ${b + 1}');
          }
        }
      }
    });
  }

  // X5: information text on past slots and closed days is ink-muted.
  test('ink-muted is at least 4.5:1 on every ground (X5)', () {
    for (final c in [SprintColors.light, SprintColors.dark]) {
      for (final g in [c.bg, c.surface, c.surfaceRaised, c.surfaceSunken]) {
        expect(ratio(c.inkMuted, g), greaterThanOrEqualTo(4.5));
      }
    }
  });
}
