import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:sprint/core/adaptive/adaptive_dialog.dart';
import 'package:sprint/core/l10n/sprint_format.dart';
import 'package:sprint/core/motion/skeleton.dart';
import 'package:sprint/core/tokens/sprint_extras.dart';
import 'package:sprint/core/widgets/avatar/avatar.dart';
import 'package:sprint/core/widgets/banner/banner.dart';
import 'package:sprint/core/widgets/booking_card/booking_card.dart';
import 'package:sprint/core/widgets/list_row/list_row.dart';
import 'package:sprint/core/widgets/list_row/row_card.dart';
import 'package:sprint/core/widgets/list_row/settings_row.dart';
import 'package:sprint/core/widgets/menu/sprint_menu.dart';
import 'package:sprint/core/widgets/notification_bell/notification_bell.dart';
import 'package:sprint/core/widgets/notification_card/notification_card.dart';
import 'package:sprint/core/widgets/place/place_look.dart';
import 'package:sprint/core/widgets/segmented_control/segmented_control.dart';
import 'package:sprint/core/widgets/sprint_button/sprint_button.dart';
import 'package:sprint/core/widgets/sprint_text_field/sprint_text_field.dart';
import 'package:sprint/features/demo/presentation/component_gallery/gallery_section.dart';
import 'package:sprint/l10n/gen/app_localizations.dart';

const double _frameWidth = SprintExtras.confirmationColumn;

/// The feature 007 components with their states: bell, notification card,
/// booking card (open, over), segmented control, settings rows, avatar, banner
/// tones, locked and search fields, dialog, menu and skeletons.
class Feature007Section extends StatefulWidget {
  const Feature007Section({required this.l10n, super.key});

  final AppLocalizations l10n;

  @override
  State<Feature007Section> createState() => _Feature007SectionState();
}

class _Feature007SectionState extends State<Feature007Section> {
  int _segment = 0;

  @override
  Widget build(BuildContext context) {
    final l = widget.l10n;
    return GallerySection(
      title: l.gallery007Section,
      caption: l.gallerySampleNote,
      children: [
        NotificationBell(unread: 3, onTap: () {}),
        NotificationBell(unread: 0, onTap: () {}),
        SizedBox(
          width: _frameWidth,
          child: NotificationCard(
            icon: PhosphorIconsRegular.checkCircle,
            tone: NotificationTone.success,
            title: l.gallery007SampleTitle,
            body: l.gallery007SampleBody,
            time: l.gallery007SampleTime,
            unread: true,
            onTap: () {},
          ),
        ),
        SizedBox(
          width: _frameWidth,
          child: NotificationCard(
            icon: PhosphorIconsRegular.xCircle,
            tone: NotificationTone.danger,
            title: l.gallery007SampleTitle,
            body: l.gallery007SampleBody,
            time: l.gallery007SampleTime,
            unread: false,
            onTap: () {},
          ),
        ),
        for (final (place, selected) in const [
          (PlaceLook.tennis, false),
          (PlaceLook.pool, true),
        ])
          SizedBox(
            width: _frameWidth,
            child: BookingCard.coming(
              place: place,
              name: l.gallery007SampleBody,
              time: l.gallery007SampleTime,
              note: selected ? l.bookingsNoteHold(8) : l.gallery007SampleName,
              urgent: selected,
              day: BookingCardDay(
                name: l.dayTomorrow,
                number: '14',
                month: SprintFormat.of(context).monthName(DateTime(2026, 11)),
                soon: true,
              ),
              onTap: () {},
              semanticLabel: l.gallery007SampleDate,
              selected: selected,
            ),
          ),
        for (final attended in const [true, false])
          SizedBox(
            width: _frameWidth,
            child: BookingCard.over(
              place: attended ? PlaceLook.pitch : PlaceLook.hall,
              name: l.gallery007SampleBody,
              date: l.gallery007SampleDate,
              time: l.gallery007SampleTime,
              end: BookingCardEnd(
                word: attended ? l.statusAttended : l.statusCancelled,
                attended: attended,
                note: attended ? l.bookingsNoteFree : l.bookingsNoteNoRefund,
              ),
              onTap: () {},
              semanticLabel: l.gallery007SampleDate,
            ),
          ),
        SizedBox(
          width: _frameWidth,
          child: SegmentedControl(
            labels: [l.gallery007SampleUpcoming, l.gallery007SamplePast],
            selected: _segment,
            onChanged: (v) => setState(() => _segment = v),
          ),
        ),
        SizedBox(
          width: _frameWidth,
          child: RowCard.settings(
            children: [
              SettingsRow(
                icon: PhosphorIconsRegular.globe,
                label: l.gallery007SampleLanguage,
                value: l.gallery007SampleLanguageValue,
                opensMenu: true,
                onTap: () {},
              ),
              SettingsRow(
                icon: PhosphorIconsRegular.user,
                label: l.gallery007SampleName,
                selected: true,
                onTap: () {},
              ),
              SettingsRow(
                icon: PhosphorIconsRegular.signOut,
                mirrorIcon: true,
                label: l.gallery007SampleSignOut,
                danger: true,
                onTap: () {},
              ),
            ],
          ),
        ),
        SizedBox(
          width: _frameWidth,
          child: RowCard.list(
            children: [
              for (final selected in [true, false])
                ListRow(
                  title: l.gallery007SampleName,
                  subtitle: l.gallery007SampleBody,
                  note: l.gallery007SampleTime,
                  selected: selected,
                  onTap: () {},
                ),
            ],
          ),
        ),
        Avatar(name: l.gallery007SampleName),
        Avatar(name: l.gallery007SampleName, size: 48),
        for (final tone in SprintBannerTone.values)
          SizedBox(
            width: _frameWidth,
            child: SprintBanner(tone: tone, text: l.gallery007SampleBanner),
          ),
        SizedBox(
          width: _frameWidth,
          child: SprintTextField(
            label: l.gallery007SampleEmailLabel,
            type: SprintTextFieldType.email,
            locked: true,
            lockedValue: 'mona@tanta.edu.eg',
            helper: l.gallery007SampleLockedHelper,
          ),
        ),
        SizedBox(
          width: _frameWidth,
          child: SprintTextField(
            label: l.gallery007SampleSearch,
            type: SprintTextFieldType.search,
            controller: TextEditingController(text: l.gallery007SampleSearch),
            onClear: () {},
            cancelLabel: l.gallery007SampleSearchCancel,
            onCancel: () {},
          ),
        ),
        SprintButton(
          label: l.gallery007OpenDialog,
          variant: SprintButtonVariant.surface,
          onPressed: () => showSprintDialog<void>(
            context: context,
            title: l.gallery007DialogTitle,
            message: l.gallery007SampleBanner,
            actions: [
              SprintDialogAction(label: l.gallery007DialogBack),
              SprintDialogAction(
                label: l.gallery007DialogTitle,
                isDestructive: true,
              ),
            ],
          ),
        ),
        Builder(
          builder: (anchor) => SprintButton(
            label: l.gallery007OpenPopover,
            variant: SprintButtonVariant.surface,
            onPressed: () => showSprintMenu<String>(
              anchorContext: anchor,
              label: l.languageTitle,
              options: [
                SprintMenuOption(
                  value: 'ar',
                  label: l.gallery007SampleLanguageValue,
                  selected: true,
                ),
                SprintMenuOption(value: 'en', label: l.languageEn),
              ],
            ),
          ),
        ),
        // Notes at the end of the rows, and one that cannot be chosen.
        SprintMenu<int>(
          label: l.bookingUnitLabel,
          options: [
            SprintMenuOption(
              value: 0,
              label: l.gallery007SampleUpcoming,
              note: l.gallery007SampleTime,
              selected: true,
            ),
            SprintMenuOption(
              value: 1,
              label: l.gallery007SamplePast,
              note: l.slotFull,
              enabled: false,
            ),
          ],
          onSelected: (_) {},
        ),
        const SizedBox(width: _frameWidth, child: ProfileCardSkeleton()),
        const SizedBox(width: _frameWidth, child: SettingsRowSkeleton()),
      ],
    );
  }
}
