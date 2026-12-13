import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../music/chords.dart';
import '../music/notes.dart';
import '../music/progressions.dart';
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
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            children: [
              SectionHeader(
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
                spacing: 10,
                runSpacing: 10,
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
              if (module != LessonModule.progressions) ...[
                SectionHeader(
                  icon: Icons.music_note_rounded,
                  title: l10n.chordQualities,
                ),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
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
                  spacing: 10,
                  runSpacing: 10,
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
                  style: TextStyle(color: c.muted, fontSize: 14),
                ),
              ],
              if (module == LessonModule.progressions) ...[
                SectionHeader(
                  icon: Icons.queue_music_rounded,
                  title: l10n.progressionsSection,
                ),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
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
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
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
                icon: Icons.settings_rounded,
                title: l10n.lessonOptions,
              ),
              OptionBlock(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.showHints,
                      style: TextStyle(color: c.muted, fontSize: 17),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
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
                label: l10n.strictMode,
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
        const gap = 6.0;
        final w = math.min(84.0, (constraints.maxWidth - 8 * gap) / 7.8);
        final allW = w * 0.8;
        double whiteLeft(int i) => allW + gap + i * (w + gap);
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
              height: 40,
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
            const SizedBox(height: 8),
            SizedBox(
              height: 40,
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
