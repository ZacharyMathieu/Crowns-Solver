enum CellState {
  unknown,
  empty,
  crown;

  CellState next() {
    switch (this) {
      case CellState.unknown:
        return CellState.empty;
      case CellState.empty:
        return CellState.crown;
      case CellState.crown:
        return CellState.unknown;
    }
  }
}
