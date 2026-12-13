import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../music/chords.dart';
import '../music/notes.dart';
import '../music/progressions.dart';
import '../music/scales.dart';
import '../music/slash_chords.dart';
import '../state/settings.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class LessonSettingsScreen extends StatelessWidget {
  const LessonSettingsScreen({super.key, required this.module});

  final LessonModule module;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final app = context.watch<AppSettings>();
    final s = app.lesson(module);
    void update(LessonSettings v) => app.setLesson(module, v);

    /// Toggles [value] in [set], never leaving it empty.
    Set<T> toggled<T>(Set<T> set, T value) {
      final next = {...set};
      if (!next.remove(value)) next.add(value);
      return next.isEmpty ? set : next;
    }

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: Text(l10n.lessonSettings),
      ),
      body: SafeArea(
        child: PageWidth(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 32),
            children: [
              SectionHeader(
                top: 28,
                bottom: 4,
                icon: Icons.piano,
                title: module == LessonModule.progressions
                    ? l10n.keys
                    : l10n.root,
              ),
              _RootSelector(
                roots: s.roots,
                accidentals: s.accidentals,
                onChanged: (r) => update(s.copyWith(roots: r)),
              ),
              SectionHeader(
                icon: Icons.music_note_rounded,
                title: l10n.accidentalNotation,
              ),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [
                  PillChip(
                    label: l10n.sharps,
                    selected: s.accidentals == Accidentals.sharps,
                    onTap: () =>
                        update(s.copyWith(accidentals: Accidentals.sharps)),
                  ),
                  PillChip(
                    label: l10n.flats,
                    selected: s.accidentals == Accidentals.flats,
                    onTap: () =>
                        update(s.copyWith(accidentals: Accidentals.flats)),
                  ),
                ],
              ),
              if (module != LessonModule.progressions &&
                  module != LessonModule.scales) ...[
                SectionHeader(
                  icon: Icons.music_note_rounded,
                  title: l10n.chordQualities,
                ),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    for (final g in QualityGroup.values)
                      PillChip(
                        label: l10n.qualityGroup(g),
                        selected: s.qualities.contains(g),
                        onTap: () => update(
                          s.copyWith(qualities: toggled(s.qualities, g)),
                        ),
                      ),
                  ],
                ),
              ],
              if (module == LessonModule.inversions) ...[
                SectionHeader(
                  icon: Icons.swap_vert_rounded,
                  title: l10n.inversionsSection,
                ),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    for (var i = 0; i < 4; i++)
                      PillChip(
                        label: l10n.inversionChip(i),
                        selected: s.inversions.contains(i),
                        onTap: () => update(
                          s.copyWith(inversions: toggled(s.inversions, i)),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.inversionThirdNote,
                  style: TextStyle(color: c.muted, fontSize: 13),
                ),
              ],
              if (module == LessonModule.slashChords) ...[
                SectionHeader(
                  icon: Icons.vertical_align_bottom_rounded,
                  title: l10n.bassSection,
                ),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    for (final b in SlashBass.values)
                      PillChip(
                        label: l10n.slashBass(b),
                        selected: s.slashBasses.contains(b),
                        onTap: () => update(
                          s.copyWith(slashBasses: toggled(s.slashBasses, b)),
                        ),
                      ),
                  ],
                ),
              ],
              if (module == LessonModule.scales) ...[
                SectionHeader(
                  icon: Icons.stacked_line_chart_rounded,
                  title: l10n.scalesSection,
                ),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    for (final t in ScaleType.values)
                      PillChip(
                        label: l10n.scaleType(t),
                        selected: s.scales.contains(t),
                        onTap: () =>
                            update(s.copyWith(scales: toggled(s.scales, t))),
                      ),
                  ],
                ),
                SectionHeader(
                  icon: Icons.swap_vert_rounded,
                  title: l10n.directionSection,
                ),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    for (final d in ScaleDirection.values)
                      PillChip(
                        label: l10n.scaleDirection(d),
                        selected: s.scaleDirections.contains(d),
                        onTap: () => update(
                          s.copyWith(
                            scaleDirections: toggled(s.scaleDirections, d),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
              if (module == LessonModule.progressions) ...[
                SectionHeader(
                  icon: Icons.queue_music_rounded,
                  title: l10n.progressionsSection,
                ),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    for (final p in Progression.values)
                      PillChip(
                        label: p.numerals,
                        selected: s.progressions.contains(p),
                        onTap: () => update(
                          s.copyWith(progressions: toggled(s.progressions, p)),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 4,
                  children: [
                    PillChip(
                      label: l10n.sevenths,
                      selected: s.sevenths,
                      onTap: () => update(s.copyWith(sevenths: !s.sevenths)),
                    ),
                  ],
                ),
              ],
              SectionHeader(
                top: 20,
                bottom: 14,
                icon: Icons.settings_rounded,
                title: l10n.lessonOptions,
              ),
              OptionBlock(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.showHints,
                      style: TextStyle(
                        color: c.muted,
                        fontSize: 14,
                        height: 1.43,
                        letterSpacing: 0.25,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final (mode, label) in [
                          (HintMode.none, l10n.hintsNone),
                          (HintMode.all, l10n.hintsAll),
                          (HintMode.rootOnly, l10n.hintsRoot),
                          (HintMode.onWrong, l10n.hintsOnWrong),
                        ])
                          PillChip(
                            label: label,
                            selected: s.hints == mode,
                            onTap: () => update(s.copyWith(hints: mode)),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              SwitchOption(
                label: module == LessonModule.scales
                    ? l10n.strictModeScales
                    : l10n.strictMode,
                value: s.strict,
                onChanged: (v) => update(s.copyWith(strict: v)),
              ),
              SwitchOption(
                label: l10n.moveOnWrong,
                value: s.moveOnWrong,
                onChanged: (v) => update(s.copyWith(moveOnWrong: v)),
              ),
              SwitchOption(
                label: l10n.hintsBaseOctave,
                value: s.hintsBaseOctaveOnly,
                onChanged: (v) => update(s.copyWith(hintsBaseOctaveOnly: v)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Root chips laid out like a keyboard: sharps (or flats) above, between the naturals.
class _RootSelector extends StatelessWidget {
  const _RootSelector({
    required this.roots,
    required this.accidentals,
    required this.onChanged,
  });

  final Set<int> roots;
  final Accidentals accidentals;
  final ValueChanged<Set<int>> onChanged;

  static const _blackAfterWhite = {0: 1, 1: 3, 3: 6, 4: 8, 5: 10};

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return LayoutBuilder(
      builder: (context, constraints) {
        // Sizes of the reference layout, narrowed only on very small screens.
        const gap = 4.0, allW = 28.0, allGap = 6.0, rowHeight = 34.0;
        final w = math.min(
          37.0,
          (constraints.maxWidth - allW - allGap - 6 * gap) / 7,
        );
        double whiteLeft(int i) => allW + allGap + i * (w + gap);
        final blacks = blackPitchClasses.toList()..sort();
        final allBlack = roots.containsAll(blacks);
        final allWhite = roots.containsAll(whitePitchClasses);

        void toggle(int pc) {
          final next = {...roots};
          if (!next.remove(pc)) next.add(pc);
          if (next.isNotEmpty) onChanged(next);
        }

        void toggleAll(Iterable<int> pcs, bool allSelected) {
          final next = {...roots};
          if (allSelected) {
            next.removeAll(pcs);
          } else {
            next.addAll(pcs);
          }
          if (next.isNotEmpty) onChanged(next);
        }

        Widget chip(
          String label,
          bool selected,
          VoidCallback onTap,
          double width,
        ) => PillChip(
          label: label,
          selected: selected,
          onTap: onTap,
          width: width,
          dense: true,
        );

        return Column(
          children: [
            SizedBox(
              height: rowHeight,
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    child: chip(
                      l10n.all,
                      allBlack,
                      () => toggleAll(blacks, allBlack),
                      allW,
                    ),
                  ),
                  for (final e in _blackAfterWhite.entries)
                    Positioned(
                      left: whiteLeft(e.key) + (w + gap) / 2,
                      child: chip(
                        pitchClassName(e.value, accidentals),
                        roots.contains(e.value),
                        () => toggle(e.value),
                        w,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 2),
            SizedBox(
              height: rowHeight,
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    child: chip(
                      l10n.all,
                      allWhite,
                      () => toggleAll(whitePitchClasses, allWhite),
                      allW,
                    ),
                  ),
                  for (var i = 0; i < 7; i++)
                    Positioned(
                      left: whiteLeft(i),
                      child: chip(
                        pitchClassName(whitePitchClasses[i], accidentals),
                        roots.contains(whitePitchClasses[i]),
                        () => toggle(whitePitchClasses[i]),
                        w,
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
