import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../domain/entities/board_space.dart';
import '../../domain/entities/player.dart';

class TwoTrackBoardPainter extends CustomPainter {
  TwoTrackBoardPainter({
    required this.players,
    required this.animation,
    this.animatingPlayerId,
    this.animFromPosition = 0,
    this.animSteps = 0,
    this.activePlayerId,
  }) : super(repaint: animation);

  final List<Player> players;
  final Animation<double> animation;
  final String? animatingPlayerId;
  final int animFromPosition;
  final int animSteps;
  final String? activePlayerId;

  Path _buildCurvedLoopPath(Rect rect, double cornerRadius) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(cornerRadius)),
      );
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final padding = 24.0;
    final usableWidth = size.width - (padding * 2);
    final usableHeight = size.height - (padding * 2);
    if (usableWidth <= 40 || usableHeight <= 40) return;

    final outerRect = Rect.fromLTWH(padding, padding, usableWidth, usableHeight);
    final outerCorner = math.min(outerRect.width, outerRect.height) * 0.42;
    final fastTrackPath = _buildCurvedLoopPath(outerRect, outerCorner);

    final innerInset = math.min(usableWidth, usableHeight) * 0.19;
    final innerRect = outerRect.deflate(innerInset);
    final innerCorner = math.min(innerRect.width, innerRect.height) * 0.45;
    final ratRacePath = _buildCurvedLoopPath(innerRect, innerCorner);

    // Subtle track drop shadows for depth
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 26
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawPath(fastTrackPath, shadowPaint);
    canvas.drawPath(ratRacePath, shadowPaint);

    // Fast Track (outer curved loop)
    canvas.drawPath(
      fastTrackPath,
      Paint()
        ..color = Colors.amber.shade100
        ..style = PaintingStyle.stroke
        ..strokeWidth = 24,
    );
    canvas.drawPath(
      fastTrackPath,
      Paint()
        ..color = Colors.amber.shade700
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // Rat Race (inner curved loop)
    canvas.drawPath(
      ratRacePath,
      Paint()
        ..color = Colors.teal.shade50
        ..style = PaintingStyle.stroke
        ..strokeWidth = 22,
    );
    canvas.drawPath(
      ratRacePath,
      Paint()
        ..color = Colors.teal.shade700
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    _drawDirectionChevrons(canvas, fastTrackPath, Colors.amber.shade800);
    _drawDirectionChevrons(canvas, ratRacePath, Colors.teal.shade800);
    _drawFastTrackSpaces(canvas, fastTrackPath);
    _drawRatRaceSpaces(canvas, ratRacePath);
    _drawTokens(canvas, ratRacePath, fastTrackPath);
  }

  void _drawDirectionChevrons(Canvas canvas, Path path, Color color) {
    final metric = path.computeMetrics().first;
    final paint = Paint()
      ..color = color.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < 4; i++) {
      final offset = (metric.length * (i + 0.5)) / 4;
      final tangent = metric.getTangentForOffset(offset);
      if (tangent == null) continue;
      final angle = math.atan2(tangent.vector.dy, tangent.vector.dx);
      canvas.save();
      canvas.translate(tangent.position.dx, tangent.position.dy);
      canvas.rotate(angle);
      final chevron = Path()
        ..moveTo(-4, -3.5)
        ..lineTo(2, 0)
        ..lineTo(-4, 3.5);
      canvas.drawPath(chevron, paint);
      canvas.restore();
    }
  }

  void _drawRatRaceSpaces(Canvas canvas, Path path) {
    final metric = path.computeMetrics().first;
    const count = BoardLayouts.ratRaceLength;
    for (var i = 0; i < count; i++) {
      final offset = (metric.length * i) / count;
      final tangent = metric.getTangentForOffset(offset);
      if (tangent == null) continue;
      final spaceColor = _ratRaceColor(BoardLayouts.ratRaceSpaces[i]);
      canvas.drawCircle(tangent.position, 6.2, Paint()..color = spaceColor);
      canvas.drawCircle(
        tangent.position,
        6.2,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }
  }

  void _drawFastTrackSpaces(Canvas canvas, Path path) {
    final metric = path.computeMetrics().first;
    const count = BoardLayouts.fastTrackLength;
    for (var i = 0; i < count; i++) {
      final offset = (metric.length * i) / count;
      final tangent = metric.getTangentForOffset(offset);
      if (tangent == null) continue;
      final spaceColor = _fastTrackColor(BoardLayouts.fastTrackSpaces[i].type);
      canvas.drawCircle(tangent.position, 6.8, Paint()..color = spaceColor);
      canvas.drawCircle(
        tangent.position,
        6.8,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }
  }

  void _drawTokens(Canvas canvas, Path ratRacePath, Path fastTrackPath) {
    final ratMetric = ratRacePath.computeMetrics().first;
    final fastMetric = fastTrackPath.computeMetrics().first;
    final isAnimating = animation.value > 0 && animation.value < 1;

    final occupancyCounts = <String, int>{};
    final seenCounts = <String, int>{};
    for (final player in players) {
      final key = '${player.track.name}_${player.boardPosition}';
      occupancyCounts[key] = (occupancyCounts[key] ?? 0) + 1;
    }

    for (final player in players) {
      final isFastTrack = player.track == TrackType.fastTrack;
      final metric = isFastTrack ? fastMetric : ratMetric;
      final length =
          isFastTrack ? BoardLayouts.fastTrackLength : BoardLayouts.ratRaceLength;
      final isThisTokenAnimating =
          isAnimating && animatingPlayerId == player.id && animSteps > 0;
      final rawPos = isThisTokenAnimating
          ? animFromPosition + (animSteps * animation.value)
          : player.boardPosition.toDouble();
      final wrapped = ((rawPos % length) + length) % length;
      final tangent =
          metric.getTangentForOffset((wrapped / length) * metric.length);
      if (tangent == null) continue;

      final key = '${player.track.name}_${player.boardPosition}';
      final totalAtSpace = occupancyCounts[key] ?? 1;
      final idxAtSpace = seenCounts[key] ?? 0;
      seenCounts[key] = idxAtSpace + 1;

      var drawPos = tangent.position;
      if (totalAtSpace > 1 && !isThisTokenAnimating) {
        final angle = (2 * math.pi * idxAtSpace) / totalAtSpace;
        drawPos = drawPos + Offset(math.cos(angle) * 6, math.sin(angle) * 6);
      }

      final isActive = player.id == activePlayerId;
      if (isActive) {
        canvas.drawCircle(
          drawPos,
          12,
          Paint()..color = Color(player.colorValue).withValues(alpha: 0.30),
        );
      }

      canvas.drawCircle(
        drawPos,
        isActive ? 8.5 : 7,
        Paint()..color = Color(player.colorValue),
      );
      canvas.drawCircle(
        drawPos,
        isActive ? 8.5 : 7,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = isActive ? 2.2 : 1.5,
      );
    }
  }

  Color _ratRaceColor(RatRaceSpaceType type) {
    return switch (type) {
      RatRaceSpaceType.opportunity => Colors.green.shade600,
      RatRaceSpaceType.paycheck => Colors.amber.shade700,
      RatRaceSpaceType.doodad => Colors.red.shade400,
      RatRaceSpaceType.market => Colors.blue.shade600,
      RatRaceSpaceType.charity => Colors.orange.shade600,
      RatRaceSpaceType.baby => Colors.purple.shade400,
      RatRaceSpaceType.downsized => Colors.blueGrey.shade700,
    };
  }

  Color _fastTrackColor(FastTrackSpaceType type) {
    return switch (type) {
      FastTrackSpaceType.cashFlowDay => Colors.amber.shade800,
      FastTrackSpaceType.business => Colors.green.shade700,
      FastTrackSpaceType.dream => Colors.pink.shade500,
      FastTrackSpaceType.taxAudit => Colors.deepOrange.shade700,
      FastTrackSpaceType.lawsuit => Colors.red.shade700,
      FastTrackSpaceType.divorce => Colors.black87,
    };
  }

  @override
  bool shouldRepaint(covariant TwoTrackBoardPainter oldDelegate) {
    return oldDelegate.players != players ||
        oldDelegate.activePlayerId != activePlayerId ||
        oldDelegate.animatingPlayerId != animatingPlayerId ||
        oldDelegate.animFromPosition != animFromPosition ||
        oldDelegate.animSteps != animSteps ||
        oldDelegate.animation != animation;
  }
}
