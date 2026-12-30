import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:sprint/core/tokens/context_extensions.dart';
import 'package:sprint/core/tokens/sprint_extras.dart';
import 'package:sprint/core/tokens/sprint_radius.g.dart';
import 'package:sprint/core/tokens/sprint_size.g.dart';
import 'package:sprint/core/widgets/ticket/ticket_path.dart';

/// The cut ticket, the shape of the app: a [body] that holds the choice and a
/// [stub] that holds the result and the button, with a dashed line and two
/// real holes between them (BookingTicket README).
///
/// - [Axis.vertical], a phone and an upright tablet: the stub is under the
///   body. With a bounded height the stub keeps its size and the body takes
///   the rest, so a long body can scroll above a fixed stub.
/// - [Axis.horizontal], a wide window: the stub is on the end side.
/// - With no stub it is one sheet, and [tornEdge] gives it the edge of a
///   ticket whose stub is gone.
///
/// [Ticket.card] is the small one of a list: its parts paint themselves.
class Ticket extends StatelessWidget {
  const Ticket({
    required this.body,
    this.stub,
    this.axis = Axis.vertical,
    this.stubWidth = SprintExtras.ticketStubWidth,
    this.tornEdge,
    this.overPhoto = false,
    super.key,
  }) : isCard = false,
       assert(tornEdge == null || stub == null, 'a torn ticket has no stub');

  const Ticket.card({
    required this.body,
    this.stub,
    this.axis = Axis.horizontal,
    this.tornEdge,
    super.key,
  }) : isCard = true,
       stubWidth = SprintSize.stubWidth,
       overPhoto = false,
       assert(tornEdge == null || stub == null, 'a torn ticket has no stub');

  final Widget body;
  final Widget? stub;
  final Axis axis;

  /// The stub's width when [axis] is horizontal.
  final double stubWidth;
  final TicketEdge? tornEdge;
  final bool isCard;

  /// A photo behind it needs the deep shadow; the page takes the card's.
  final bool overPhoto;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final direction = Directionality.of(context);
    return _TicketBox(
      body: body,
      stub: stub,
      axis: axis,
      stubWidth: stubWidth,
      radius: isCard ? SprintRadius.lg : SprintRadius.xl,
      tear: switch (tornEdge) {
        null => null,
        TicketEdge.foot => TicketTear.foot,
        TicketEdge.end =>
          direction == TextDirection.rtl ? TicketTear.left : TicketTear.right,
      },
      color: isCard ? null : colors.surface,
      cutColor: isCard
          ? colors.onPhotoLight.withValues(alpha: SprintExtras.photoCutAlpha)
          : colors.ticketCut,
      shadows: switch (this) {
        // What is left of a small one lies flat on the page.
        Ticket(isCard: true, tornEdge: TicketEdge()) => const [],
        Ticket(overPhoto: true) => colors.shadowSheet,
        _ => colors.shadowCard,
      },
      textDirection: direction,
    );
  }
}

/// The edge the stub was torn off.
enum TicketEdge { foot, end }

enum _Slot { body, stub }

class _TicketBox extends SlottedMultiChildRenderObjectWidget<_Slot, RenderBox> {
  const _TicketBox({
    required this.body,
    required this.stub,
    required this.axis,
    required this.stubWidth,
    required this.radius,
    required this.tear,
    required this.color,
    required this.cutColor,
    required this.shadows,
    required this.textDirection,
  });

  final Widget body;
  final Widget? stub;
  final Axis axis;
  final double stubWidth;
  final double radius;
  final TicketTear? tear;

  /// Null when the parts paint themselves.
  final Color? color;
  final Color cutColor;
  final List<BoxShadow> shadows;
  final TextDirection textDirection;

  @override
  Iterable<_Slot> get slots => _Slot.values;

  @override
  Widget? childForSlot(_Slot slot) => switch (slot) {
    _Slot.body => body,
    _Slot.stub => stub,
  };

  @override
  _RenderTicket createRenderObject(BuildContext context) => _RenderTicket(this);

  @override
  void updateRenderObject(BuildContext context, _RenderTicket renderObject) {
    renderObject.look = this;
  }
}

/// Lays out both parts and draws the paper once: the shadow, the fill, the
/// parts clipped to the outline, then the dashed line.
class _RenderTicket extends RenderBox
    with SlottedContainerRenderObjectMixin<_Slot, RenderBox> {
  _RenderTicket(this._look);

  _TicketBox _look;
  set look(_TicketBox value) {
    final old = _look;
    _look = value;
    if (old.axis != value.axis ||
        old.stubWidth != value.stubWidth ||
        old.textDirection != value.textDirection) {
      markNeedsLayout();
    }
    markNeedsPaint();
  }

  final LayerHandle<ClipPathLayer> _clip = LayerHandle<ClipPathLayer>();
  TicketCut? _cut;

  RenderBox get _body => childForSlot(_Slot.body)!;
  RenderBox? get _stub => childForSlot(_Slot.stub);
  bool get _wide => _look.axis == Axis.horizontal;

  /// Never more than half of the ticket.
  double _stubWidth(double width) => math.min(_look.stubWidth, width / 2);

  @override
  Iterable<RenderBox> get children => [
    ?childForSlot(_Slot.body),
    ?childForSlot(_Slot.stub),
  ];

  @override
  double computeMinIntrinsicWidth(double height) => _widths(
    (child) => child.getMinIntrinsicWidth(double.infinity),
  );

  @override
  double computeMaxIntrinsicWidth(double height) => _widths(
    (child) => child.getMaxIntrinsicWidth(double.infinity),
  );

  double _widths(double Function(RenderBox child) of) {
    final body = of(_body);
    final stub = _stub;
    if (stub == null) return body;
    return _wide ? body + _look.stubWidth : math.max(body, of(stub));
  }

  @override
  double computeMinIntrinsicHeight(double width) => _heights(
    width,
    (child, width) => child.getMinIntrinsicHeight(width),
  );

  @override
  double computeMaxIntrinsicHeight(double width) => _heights(
    width,
    (child, width) => child.getMaxIntrinsicHeight(width),
  );

  double _heights(double width, double Function(RenderBox, double) of) {
    final stub = _stub;
    if (stub == null) return of(_body, width);
    if (!_wide) return of(_body, width) + of(stub, width);
    final stubWidth = _stubWidth(width);
    return math.max(of(_body, width - stubWidth), of(stub, stubWidth));
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.constrain(
    Size(
      constraints.maxWidth,
      _heights(
        constraints.maxWidth,
        (child, width) =>
            child.getDryLayout(BoxConstraints.tightFor(width: width)).height,
      ),
    ),
  );

  @override
  void performLayout() {
    assert(constraints.hasBoundedWidth, 'a ticket fills the width it is given');
    final width = constraints.maxWidth;
    final body = _body;
    final stub = _stub;

    if (stub == null) {
      body.layout(
        BoxConstraints(
          minWidth: width,
          maxWidth: width,
          maxHeight: constraints.maxHeight,
        ),
        parentUsesSize: true,
      );
      _place(body, Offset.zero);
      _cut = null;
      size = constraints.constrain(Size(width, body.size.height));
      return;
    }

    if (!_wide) {
      stub.layout(BoxConstraints.tightFor(width: width), parentUsesSize: true);
      body.layout(
        BoxConstraints(
          minWidth: width,
          maxWidth: width,
          maxHeight: math.max(0, constraints.maxHeight - stub.size.height),
        ),
        parentUsesSize: true,
      );
      final cut = body.size.height;
      _place(body, Offset.zero);
      _place(stub, Offset(0, cut));
      _cut = TicketCutAcross(cut);
      size = constraints.constrain(Size(width, cut + stub.size.height));
      return;
    }

    final stubWidth = _stubWidth(width);
    final bodyWidth = width - stubWidth;
    body.layout(BoxConstraints.tightFor(width: bodyWidth), parentUsesSize: true);
    stub.layout(BoxConstraints.tightFor(width: stubWidth), parentUsesSize: true);
    // Both take the taller one's height, so the stub can centre its content.
    final height = math.max(body.size.height, stub.size.height);
    // Not a fixed height: a fixed one cuts the side off from the ticket, and
    // it would overflow when its content grows instead of making both taller.
    body.layout(
      BoxConstraints(
        minWidth: bodyWidth,
        maxWidth: bodyWidth,
        minHeight: height,
      ),
      parentUsesSize: true,
    );
    stub.layout(
      BoxConstraints(
        minWidth: stubWidth,
        maxWidth: stubWidth,
        minHeight: height,
      ),
      parentUsesSize: true,
    );
    final rtl = _look.textDirection == TextDirection.rtl;
    _place(body, Offset(rtl ? stubWidth : 0, 0));
    _place(stub, Offset(rtl ? 0 : bodyWidth, 0));
    _cut = TicketCutDown(rtl ? stubWidth : bodyWidth);
    size = constraints.constrain(Size(width, height));
  }

  void _place(RenderBox child, Offset offset) =>
      (child.parentData! as BoxParentData).offset = offset;

  Path get _path => ticketPath(
    size,
    radius: _look.radius,
    notch: _wide ? SprintSize.notchSm : SprintSize.notch,
    cut: _cut,
    tear: _look.tear,
  );

  @override
  void paint(PaintingContext context, Offset offset) {
    final path = _path;
    final placed = path.shift(offset);
    for (final shadow in _look.shadows) {
      context.canvas.drawPath(placed.shift(shadow.offset), shadow.toPaint());
    }
    if (_look.color case final color?) {
      context.canvas.drawPath(placed, Paint()..color = color);
    }
    _clip.layer = context.pushClipPath(
      needsCompositing,
      offset,
      Offset.zero & size,
      path,
      (context, offset) {
        for (final child in children) {
          context.paintChild(
            child,
            offset + (child.parentData! as BoxParentData).offset,
          );
        }
        _paintCut(context.canvas, offset);
      },
      oldLayer: _clip.layer,
    );
  }

  void _paintCut(Canvas canvas, Offset offset) {
    final cut = _cut;
    if (cut == null) return;
    final paint = Paint()
      ..color = _look.cutColor
      ..strokeWidth = SprintExtras.ticketCutWidth;
    final across = cut is TicketCutAcross;
    final end =
        (across ? size.width : size.height) - SprintExtras.ticketCutInset;
    const dash = SprintExtras.ticketCutDash;
    for (var at = SprintExtras.ticketCutInset; at < end; at += dash * 2) {
      final to = math.min(at + dash, end);
      canvas.drawLine(
        offset + (across ? Offset(at, cut.at) : Offset(cut.at, at)),
        offset + (across ? Offset(to, cut.at) : Offset(cut.at, to)),
        paint,
      );
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in children) {
      final hit = result.addWithPaintOffset(
        offset: (child.parentData! as BoxParentData).offset,
        position: position,
        hitTest: (result, at) => child.hitTest(result, position: at),
      );
      if (hit) return true;
    }
    return false;
  }

  @override
  void dispose() {
    _clip.layer = null;
    super.dispose();
  }
}
