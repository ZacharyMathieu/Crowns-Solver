import 'package:crowns_solver/cell.dart';

import 'game_rules.dart';

class Puzzle {
  final String str;
  final int size;
  final String lineDelimiter;
  final String cellDelimiter;
  late List<List<Cell>> grid;

  Puzzle(
      {required this.str,
      required this.size,
      this.lineDelimiter = "/",
      this.cellDelimiter = " "}) {
    reset();
  }

  void reset() {
    grid = GameRules.generateGrid(size, str);
  }
}
