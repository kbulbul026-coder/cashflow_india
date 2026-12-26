import 'package:material_ui/material_ui.dart';

import '../../domain/entities/player.dart';

class TwoTrackBoardPainter extends CustomPainter {
  TwoTrackBoardPainter({
    required this.players,
    this.ratRaceSpaces = 12,
    this.fastTrackSpaces = 16,
  });

  final List<Player> players;
  final int ratRaceSpaces;
  final int fastTrackSpaces;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = (size.shortestSide / 2) - 20;
    if (maxRadius <= 0) return;

    final fastTrackRadius = maxRadius;
    final ratRaceRadius = maxRadius * 0.62;

    final fastTrackPath = Path()
      ..addOval(Rect.fromCircle(center: center, radius: fastTrackRadius));
    final ratRacePath = Path()
      ..addOval(Rect.fromCircle(center: center, radius: ratRaceRadius));

    final fastTrackPaint = Paint()
      ..color = Colors.amber.shade700
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10;

    final ratRacePaint = Paint()
      ..color = Colors.teal.shade700
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10;

    canvas.drawPath(fastTrackPath, fastTrackPaint);
    canvas.drawPath(ratRacePath, ratRacePaint);

    _drawSpaces(canvas, fastTrackPath, fastTrackSpaces, Colors.amber.shade200);
    _drawSpaces(canvas, ratRacePath, ratRaceSpaces, Colors.teal.shade200);

    final tokenColors = <Color>[
      Colors.deepOrange,
      Colors.indigo,
      Colors.pink,
      Colors.green,
    ];

    for (var i = 0; i < players.length; i++) {
      final player = players[i];
      final isFastTrack = player.track == TrackType.fastTrack;
      final path = isFastTrack ? fastTrackPath : ratRacePath;
      final spaceCount = isFastTrack ? fastTrackSpaces : ratRaceSpaces;
      final metric = path.computeMetrics().first;
      final fraction = (player.boardPosition % spaceCount) / spaceCount;
      final tangent = metric.getTangentForOffset(metric.length * fraction);
      if (tangent == null) continue;

      final fillPaint = Paint()..color = tokenColors[i % tokenColors.length];
      final borderPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;

      canvas.drawCircle(tangent.position, 8, fillPaint);
      canvas.drawCircle(tangent.position, 8, borderPaint);
    }
  }

  void _drawSpaces(Canvas canvas, Path path, int count, Color color) {
    final metrics = path.computeMetrics();
    final spacePaint = Paint()..color = color;
    for (final metric in metrics) {
      if (metric.length == 0 || count <= 0) continue;
      for (var i = 0; i < count; i++) {
        final offset = (metric.length * i) / count;
        final tangent = metric.getTangentForOffset(offset);
        if (tangent != null) {
          canvas.drawCircle(tangent.position, 4, spacePaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant TwoTrackBoardPainter oldDelegate) {
    return oldDelegate.players != players ||
        oldDelegate.ratRaceSpaces != ratRaceSpaces ||
        oldDelegate.fastTrackSpaces != fastTrackSpaces;
  }
}
