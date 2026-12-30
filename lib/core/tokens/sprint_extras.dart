import 'package:flutter/painting.dart';
import 'package:sprint/core/tokens/sprint_size.g.dart';

/// Constants that the design docs state in prose but that `tokens.json` does
/// not carry. They are NOT tokens: if one is promoted to a token, move it to
/// `tokens.json` and the generator instead.
abstract final class SprintExtras {
  /// Focus ring: 2px solid line, 2px away from the element
  /// (README § الوصولية).
  static const double focusRingWidth = 2;
  static const double focusRingOffset = 2;

  /// The iOS app bar: translucent over the content (adaptive.md). The blur
  /// strength is the `blur-bar` token (`SprintBlur.barSigma`).
  static const double tabBarTranslucentAlpha = 0.85;

  /// AppNavigation README: the room between the capsule and its items, and
  /// the scale the tab name (11) stops at, 13.
  static const double tabBarPadding = 5;
  static const double tabLabelMaxTextScale = 13 / 11;

  /// The words of the top bar and a few fixed labels stop growing at this text scale
  /// and stay visible; the rest of the app scales to 200% (decision T2,
  /// refactor 000).
  static const double navLabelMaxTextScale = 1.3;

  /// Lowest opacity of the skeleton pulse (a design judgement; the docs only
  /// fix the cycle length, `duration-pulse`).
  static const double skeletonMinOpacity = 0.5;

  /// Under reduced motion the loader stops spinning and shows a fixed
  /// three-quarter ring, so the busy state stays visible without motion.
  static const double reducedMotionLoaderProgress = 0.75;

  /// The least width of a button, for a word like "تم".
  static const double buttonMinWidth = 72;

  /// A busy button with no icon shows its loader in the start padding, this
  /// far from the label and from the edge.
  static const double buttonLoaderGap = 3;
  static const double buttonLoaderStroke = 2;

  /// The old day pill height (64), still the unit of a few skeletons.
  static const double dayPillHeight = 64;

  /// DayStrip: the ring round the date (README: 1.5).
  static const double dayRingWidth = 1.5;

  /// DayStrip: a day never spreads wider than this, so the days stay together
  /// on a wide window (Osman, 2026-12-29).
  static const double dayItemMaxWidth = 64;

  /// Between the open days and the week that is not open yet, and how much of
  /// that week shows on a phone to say that the strip scrolls.
  static const double dayLockedGap = 6;
  static const double dayLockedPeek = 12;

  /// The confirmation code: between two boxes, and around the perforation in
  /// the middle.
  static const double codeBoxGap = 6;
  static const double codePerforationWidth = 18;

  /// The narrowest day item: the tap target, `control-height` (48); at large
  /// text the circle plus `space-1` on each side.
  static const double dayItemMinWidth = SprintSize.controlHeight;

  /// The place's material behind the chosen hour: drawn 420 wide from a 500
  /// picture, and it drifts once over 16 seconds.
  static const double materialPixelScale = 500 / 420;
  static const Duration materialDrift = Duration(seconds: 16);

  /// How much the place's colour darkens its material on hover and press.
  static const double materialHoverShade = 0.2;
  static const double materialPressedShade = 0.4;

  /// No gap between day items (compact week); the selected capsule's own
  /// `space-1` padding separates it from its neighbours.
  static const double dayStripGap = 0;

  /// StatusBadge README § الشكل: pill height 28.
  static const double statusBadgeHeight = 28;

  /// The widest an upright booking ticket gets, on any window.
  static const double ticketWidth = 390;

  /// From this width on the booking ticket turns on its side, with the QR on
  /// a stub of [ticketStubWidth].
  static const double ticketWideMinWidth = 600;
  static const double ticketStubWidth = 236;

  /// The QR itself, without its quiet margin: upright, and on the side stub.
  static const double ticketQr = 172;
  static const double ticketQrWide = 156;

  /// The dashed line of the cut (BookingTicket README § الشكل).
  static const double ticketCutWidth = 2;
  static const double ticketCutInset = 20;
  static const double ticketCutDash = 6;

  /// The torn edge: a half hole of 5 every 16.
  static const double ticketTearStep = 16;
  static const double ticketTearRadius = 5;

  /// FacilityCard README § المقاسات: the least height of each form. It grows
  /// with its text.
  static const double facilityWideHeight = 126;
  static const double facilityWideHeightTablet = 296;
  static const double facilityWideHeightWeb = 338;

  /// The home's mosaic: the lead tile, the two beside it, and the row under.
  static const double facilityLeadHeight = 276;
  static const double facilityTileHeight = 134;
  static const double facilityPairHeight = 146;
  static const double facilityLeadHeightWide = 436;
  static const double facilityTileHeightWide = 212;
  static const double facilityPairHeightWide = 230;

  /// Window-independent: they follow the width the cards are given.
  static const double facilityGridMinWidth = 600;
  static const double facilityGridWebWidth = 960;

  /// How much of the place's dark colour covers its photo under white text.
  /// White keeps 4.5:1 from 0.72 up even on a white photo, and the "few left"
  /// colour from 0.82.
  static const double photoScrim = 0.72;
  static const double photoScrimFew = 0.82;
  static const double photoScrimFoot = 0.95;
  static const double photoScrimSide = 0.86;
  static const double photoHoverVeil = 0.08;

  /// The line through an old price on a photo, times the font's own.
  static const double photoStrikeThickness = 2.5;

  /// The whole card shrinks a little while it is pressed.
  static const double facilityPressedScale = 0.98;

  /// The details page's photo.
  static const double facilityPhotoAspect = 16 / 9;

  /// BookingTicket README § الشكل: a quiet margin of 12 around the QR.
  static const double qrQuietMargin = 12;

  /// SprintLogo README: never drawn below 16.
  static const double logoMinSize = 16;

  /// SprintLogo README: a bare mark needs 3:1 contrast with its background
  /// of the `primary` mark on its background; below it the mark is white.
  static const double logoMarkContrastThreshold = 3;

  /// AppNavigation README: a badge count above 99 reads "99+".
  static const int navigationBadgeCap = 99;

  /// Auth forms (feature 003, contracts/ui.md): the centred form column is
  /// capped at 480, and the ID card preview is 200 high. Follow-up: promote
  /// both to `tokens.json` and the generator, then remove them here.
  static const double authFormMaxWidth = 480;
  static const double idCardPreviewHeight = 200;

  /// One tick of a visible countdown (resend code). A clock step, not
  /// motion, so it is not a `SprintMotion` token.
  static const Duration countdownTick = Duration(seconds: 1);

  /// Booking schedule (feature 005): the side panel on wide windows, and the
  /// narrowest pane that still has room for it beside the slot grid.
  static const double bookingPanelWidth = 200;
  static const double bookingPanelMinPaneWidth = 480;

  /// From this text scale the booking bar stacks its text above its action
  /// instead of beside it, so large text never squeezes either.
  static const double bookingBarStackTextScale = 1.3;

  /// How many slot-shaped skeletons the schedule shows while it loads.
  static const int bookingSkeletonChips = 8;

  /// Checkout, provider page and confirmation (feature 006, design-pack
  /// adaptive.md). Widths the tokens lack, from the Figma frames.
  /// TODO(tokens): promote these to `tokens.json` with the other `SprintExtras`
  /// sizes (decisions.md 2026-11-15 follow-up), then remove them here.

  /// The payment column of the two-column checkout (Figma "الدفع" 372).
  static const double checkoutPaymentColumn = 372;

  /// The narrowest the booking-summary column may get beside it (Figma 260);
  /// it takes the rest of the pane when the pane is wider.
  static const double checkoutSummaryColumnMin = 260;

  /// The centred single column of the provider page, processing, awaiting and
  /// receipt screens (Figma 480).
  static const double centredColumn = 480;

  /// One column of the two-column confirmation from the expanded class (Figma
  /// 358), and the gap between them (48).
  /// How long processing may last before the screen says it is still waiting
  /// (research R14): a presentation timing, not a BRD setting.
  static const Duration checkoutProcessingWait = Duration(seconds: 20);

  /// The success and failure moments' stand-in: a disc of 160 with a 72 icon
  /// (decision 19 of refactor 000 replaced the brand tile with a check).
  /// The widest share of a label-and-value row a label may take (the value
  /// takes the rest), so values stay on one line where they fit.
  static const double rowLabelShare = 0.45;

  /// The hourglass disc of the waiting and expired states (design: 96, icon 40).
  static const double stateDisc = 96;
  static const double stateDiscIcon = 40;

  static const double momentOuter = 160;
  static const double momentIcon = 72;
  static const double momentBadge = 44;
  static const double momentBadgeInset = 8;

  /// The loader on the processing screen (design: a ring of about 72).
  static const double processingLoader = 72;

  static const double confirmationColumn = 358;

  /// A `PhotoPage` sample in the component gallery.
  static const double galleryPhotoPageHeight = 800;

  /// The receipt PDF (feature 006, R9): print metrics in points, not screen
  /// layout. TODO(tokens): promote with the others (decisions.md 2026-11-15).
  static const double receiptPdfMargin = 32;
  static const double receiptPdfTitleSize = 20;
  static const double receiptPdfBodySize = 12;
  static const double receiptPdfRowGap = 8;
  /// BookingCard README: the least height in "حجوزاتي" and the frame around
  /// the open one. The words keep to this much of the photo, where the place's
  /// colour is dark enough under them.
  static const double bookingCardHeight = 118;
  static const double bookingCardRing = 7;
  static const double bookingCardWords = 0.86;
  static const List<double> bookingScrim = [0.9, 0.72, 0.08];
  static const List<double> bookingScrimOver = [0.9, 0.82, 0.5];
  static const List<double> bookingScrimStops = [0, 0.76, 1];

  /// The dashes of the cut over a photo.
  static const double photoCutAlpha = 0.75;

  /// The photo of a booking that is over: 35% of its colour.
  static const ColorFilter photoOverFilter = ColorFilter.matrix([
    0.4882, 0.4649, 0.0469, 0, 0, //
    0.1382, 0.8149, 0.0469, 0, 0, //
    0.1382, 0.4649, 0.3969, 0, 0, //
    0, 0, 0, 1, 0, //
  ]);

  static const double receiptPdfSectionGap = 16;
  static const double receiptPdfTagGap = 6;

  // Feature 007 layout constants of the design pack (R13). Figma states them
  // as raw numbers with no token; promote them with the others later.

  /// The edge of a selected SlotChip in Dark.
  static const double selectedBorderWidth = 2;

  /// Medium-class pane widths: list pane of My bookings and Notifications,
  /// Account column, edit-profile column and the wide dialog.
  static const double medium007ListPane = 300;

  /// The list takes this much of a tablet's width, up to the drawn 361.
  static const double listPaneShare = 0.44;
  static const double mediumListPaneMax = 361;
  static const double mediumFacilitiesPane = 260;
  static const double mediumAccountColumn = 360;
  static const double wideDialogWidth = 400;

  /// Menu README: 180 to 270 wide, 6 around the rows, and the height of six
  /// rows and a third of the seventh, so a longer menu shows that it scrolls.
  static const double menuMinWidth = 180;
  static const double menuMaxWidth = 270;
  static const double menuPadding = 6;
  static const double menuMaxHeight = 316;

  /// A radio's ring: 6 wide when selected (its 10 centre shows the ground
  /// through), 2 wide otherwise. A checkbox has the same 2 edge.
  static const double radioSelectedRing = 6;
  static const double radioRing = 2;

  static const double spacer32 = 32;

  /// Heights of rows and skeleton shapes drawn in Figma.
  static const double notificationCardHeight = 110;
  static const double profileCardHeight = 140;

  /// ListRow README: a row of people or things is 70 high. A settings row is
  /// a capsule 6 inside the card, with 10 after its arrow. Over this text
  /// scale the value or the note of a row goes under its name.
  static const double listRowHeight = 70;
  static const double settingsRowInset = 6;
  static const double settingsRowEnd = 10;
  static const double rowStackTextScale = 1.3;

  /// NotificationBell and NotificationCard anatomy.
  static const double bellBadgeMinWidth = 18;
  static const double bellBadgePaddingX = 5;
  static const double bellBadgeTop = 6;
  static const double bellBadgeOffset = 26;
  static const double notificationIconTile = 40;
  static const double unreadDot = 8;

  /// Avatar sizes (README of the pack): account card and edit profile.
  static const double avatarLarge = 64;
  static const double avatarSmall = 48;

  /// SegmentedControl: the track around the open segment. It belongs to the
  /// hit area, which makes 50 of the drawn 44.
  static const double segmentTrackPadding = 3;

  /// Search clear button and its icon.
  static const double searchClearTarget = 48;

  /// List pane of "حجوزاتي" from the expanded and the large class.
  static const double bookingsListPaneExpanded = 360;
  static const double bookingsListPaneLarge = 400;

  /// How often an open booking's details re-read the clock (hold countdown,
  /// cancellation cutoff); a presentation constant.
  static const Duration detailsRefreshPeriod = Duration(seconds: 15);

  /// Content columns of the wide layouts (Figma, design QA H2): notifications
  /// 800 on Large, accounts 560, edit profile 440 (Medium draws notifications
  /// at 512; Medium and Compact keep the full pane). Applied from the expanded
  /// window class by `ContentColumn`.
  static const double notificationsColumnMax = 800;
  static const double accountColumnMax = 560;
  static const double editProfileColumnMax = 440;

  /// SprintToast (decision X4): it stays 4 seconds and is never wider than
  /// 480 (the form column).
  static const Duration toastDuration = Duration(seconds: 4);
  static const double toastMaxWidth = 480;

  /// The visible mark of a radio or checkbox (Figma, decision X16): 22 inside
  /// a 48 target.
  static const double choiceMarkSize = 22;

  /// The longest the splash waits for the app's data (decision H3).
  static const Duration splashMaxWait = Duration(seconds: 10);

  /// The pause between the two taps of the failure haptic (decision H7).
  static const Duration hapticFailureGap = Duration(milliseconds: 90);

  /// The app-wide text scale clamp: 300%, the iOS Dynamic Type accessibility
  /// sizes (decision H2).
  static const double maxTextScale = 3;
}
