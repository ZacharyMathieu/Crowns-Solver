import 'package:crowns_solver/cell_state.dart';
import 'package:crowns_solver/game_rules.dart';
import 'package:crowns_solver/puzzle.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class Board extends StatefulWidget {
  final Puzzle puzzle;

  const Board({Key? key, required this.puzzle}) : super(key: key);

  @override
  State<Board> createState() => BoardState();
}

class BoardState extends State<Board> {
  late FocusNode _focusNode;

  void reset() {
    setState(() {
      widget.puzzle.reset();
    });
  }

  void solve() {
    setState(() {
      GameRules.solve(widget.puzzle);
    });
  }

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _handleKeyEvent(KeyEvent event) {
    if (event is KeyUpEvent) return;

    if (event.character == ' ') {
      solve();
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final pixelWidth = constraints.maxWidth / widget.puzzle.size;
        final pixelHeight = constraints.maxHeight / widget.puzzle.size;
        final pixelSize = pixelWidth < pixelHeight ? pixelWidth : pixelHeight;

        final gridWidth = pixelSize * widget.puzzle.size;
        final gridHeight = pixelSize * widget.puzzle.size;

        return Center(
          child: SizedBox(
            width: gridWidth,
            height: gridHeight,
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: widget.puzzle.size,
                childAspectRatio: 1,
              ),
              itemCount: widget.puzzle.size * widget.puzzle.size,
              itemBuilder: (context, index) {
                final row = index ~/ widget.puzzle.size;
                final col = index % widget.puzzle.size;
                final cell = widget.puzzle.grid[row][col];

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      cell.tap();
                    });
                  },
                  child: KeyboardListener(
                    focusNode: _focusNode,
                    autofocus: true,
                    onKeyEvent: _handleKeyEvent,
                    child: Container(
                      width: pixelSize,
                      height: pixelSize,
                      decoration: BoxDecoration(
                        color: GameRules.colors[cell.color],
                        border: Border.all(color: Colors.black),
                      ),
                      child: (cell.state == CellState.empty)
                          ? CustomPaint(
                              size: Size(gridWidth, gridHeight),
                              painter: CircleInPixelPainter(),
                            )
                          : (cell.state == CellState.crown)
                              ? Image.asset("crown2.png")
                              : Container(),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class CircleInPixelPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.shortestSide / 10;
    final center = Offset(size.width / 2, size.height / 2);

    final paint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
