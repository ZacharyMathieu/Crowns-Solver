import 'package:crowns_solver/cell_state.dart';

class Cell {
  CellState state;
  int color;

  Cell({
    required this.color,
    this.state = CellState.unknown,
  });

  void tap() {
    state = state.next();
  }

  bool isUnknown() {
    return state == CellState.unknown;
  }
}
