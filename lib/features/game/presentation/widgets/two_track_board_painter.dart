import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../domain/entities/board_space.dart';
import '../../domain/entities/player.dart';

class TwoTrackBoardPainter extends CustomPainter {
  TwoTrackBoardPainter({
    required this.players,
    this.animatedPositions = const <String, double>{},
    this.activePlayerId,
  });

  final List<Player> players;
  final Map<String, double> animatedPositions;
  final String? activePlayerId;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = (size.shortestSide / 2) - 22;
    if (maxRadius <= 0) return;

    final fastTrackRadius = maxRadius;
    final ratRaceRadius = maxRadius * 0.62;

    final fastTrackPath = Path()
      ..addOval(Rect.fromCircle(center: center, radius: fastTrackRadius));
    final ratRacePath = Path()
      ..addOval(Rect.fromCircle(center: center, radius: ratRaceRadius));

    final fastTrackBasePaint = Paint()
      ..color = Colors.amber.shade100
      ..style = PaintingStyle.stroke
      ..strokeWidth = 22;

    final fastTrackBorderPaint = Paint()
      ..color = Colors.amber.shade700
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final ratRaceBasePaint = Paint()
      ..color = Colors.teal.shade50
      ..style = PaintingStyle.stroke
      ..strokeWidth = 20;

    final ratRaceBorderPaint = Paint()
      ..color = Colors.teal.shade700
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawPath(fastTrackPath, fastTrackBasePaint);
    canvas.drawPath(fastTrackPath, fastTrackBorderPaint);
    canvas.drawPath(ratRacePath, ratRaceBasePaint);
    canvas.drawPath(ratRacePath, ratRaceBorderPaint);

    _drawFastTrackSpaces(canvas, fastTrackPath);
    _drawRatRaceSpaces(canvas, ratRacePath);
    _drawTokens(canvas, ratRacePath, fastTrackPath);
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
      final rawPos =
          animatedPositions[player.id] ?? player.boardPosition.toDouble();
      final wrapped = ((rawPos % length) + length) % length;
      final tangent = metric.getTangentForOffset((wrapped / length) * metric.length);
      if (tangent == null) continue;

      final key = '${player.track.name}_${player.boardPosition}';
      final totalAtSpace = occupancyCounts[key] ?? 1;
      final idxAtSpace = seenCounts[key] ?? 0;
      seenCounts[key] = idxAtSpace + 1;

      var drawPos = tangent.position;
      if (totalAtSpace > 1 && !animatedPositions.containsKey(player.id)) {
        final angle = (2 * math.pi * idxAtSpace) / totalAtSpace;
        drawPos = drawPos + Offset(math.cos(angle) * 6, math.sin(angle) * 6);
      }

      final isActive = player.id == activePlayerId;
      if (isActive) {
        canvas.drawCircle(
          drawPos,
          11.5,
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
        oldDelegate.animatedPositions != animatedPositions ||
        oldDelegate.activePlayerId != activePlayerId;
  }
}
