import 'package:material_ui/material_ui.dart';

import '../../domain/entities/player.dart';
import 'two_track_board_painter.dart';

class AnimatedBoardView extends StatefulWidget {
  const AnimatedBoardView({
    super.key,
    required this.players,
    required this.activePlayerId,
    required this.moveSequence,
    required this.lastMovedPlayerId,
    required this.lastMoveFromPosition,
    required this.lastMoveSteps,
    this.centerChild,
  });

  final List<Player> players;
  final String activePlayerId;
  final int moveSequence;
  final String? lastMovedPlayerId;
  final int lastMoveFromPosition;
  final int lastMoveSteps;
  final Widget? centerChild;

  @override
  State<AnimatedBoardView> createState() => _AnimatedBoardViewState();
}

class _AnimatedBoardViewState extends State<AnimatedBoardView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;
  String? _animatingPlayerId;
  int _animFrom = 0;
  int _animSteps = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  void didUpdateWidget(covariant AnimatedBoardView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.moveSequence != oldWidget.moveSequence &&
        widget.lastMovedPlayerId != null &&
        widget.lastMoveSteps > 0) {
      setState(() {
        _animatingPlayerId = widget.lastMovedPlayerId;
        _animFrom = widget.lastMoveFromPosition;
        _animSteps = widget.lastMoveSteps;
      });
      _controller
        ..stop()
        ..forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // RepaintBoundary + CustomPainter(repaint: _animation) repaints only the
    // canvas layer each frame with zero widget tree rebuilds.
    return RepaintBoundary(
      child: CustomPaint(
        painter: TwoTrackBoardPainter(
          players: widget.players,
          animation: _animation,
          animatingPlayerId: _animatingPlayerId,
          animFromPosition: _animFrom,
          animSteps: _animSteps,
          activePlayerId: widget.activePlayerId,
        ),
        child: Center(child: widget.centerChild),
      ),
    );
  }
}
