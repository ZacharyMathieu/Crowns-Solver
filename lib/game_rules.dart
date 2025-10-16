import 'package:crowns_solver/cell.dart';
import 'package:crowns_solver/cell_state.dart';
import 'package:crowns_solver/puzzle.dart';
import 'package:flutter/material.dart';

class GameRules {
  static const Map<int, Color> colors = {
    0: Color.fromRGBO(238, 212, 64, 1),
    1: Color.fromRGBO(146, 112, 85, 1),
    2: Color.fromRGBO(255, 255, 255, 1),
    3: Color.fromRGBO(206, 255, 183, 1),
    4: Color.fromRGBO(109, 177, 216, 1),
    5: Color.fromRGBO(235, 92, 88, 1),
    6: Color.fromRGBO(140, 84, 214, 1),
    7: Color.fromRGBO(129, 129, 129, 1),
    8: Color.fromRGBO(255, 175, 181, 1),
    9: Color.fromRGBO(202, 131, 65, 1),
    10: Color.fromRGBO(33, 138, 132, 1),
  };

  static List<List<Cell>> generateGrid(
    int size,
    String gridAsString, {
    String cellDelimiter = " ",
    String lineDelimiter = "/",
  }) {
    List<List<String>> stringGrid = gridAsString
        .split(lineDelimiter)
        .map((line) => line.split(cellDelimiter))
        .toList();
    if (stringGrid.length != size || stringGrid[0].length != size) {
      throw AssertionError("invalid grid as string for size: $size");
    }

    List<List<Cell>> grid = List.generate(
        size,
        (y) => List.generate(
            size, (x) => Cell(color: int.parse(stringGrid[y][x]))));

    return grid;
  }

  static void solve(Puzzle p) {
    List<(int, int)> emptyCells = [];
    List<(int, int)> crownCells = [];

    List<(int, int)> empty;
    List<(int, int)> crown;

    empty = crownRule(p);
    emptyCells.addAll(empty);

    if (emptyCells.isEmpty) {
      empty = colorLinesRule(p);
      emptyCells.addAll(empty);
    }

    if (emptyCells.isEmpty) {
      empty = fullyBlockingColorRule(p);
      emptyCells.addAll(empty);
    }

    if (emptyCells.isEmpty) {
      crown = singleCellForColorRule(p);
      crownCells.addAll(crown);
    }

    for (var cell in emptyCells) {
      p.grid[cell.$2][cell.$1].state = CellState.empty;
    }
    for (var cell in crownCells) {
      p.grid[cell.$2][cell.$1].state = CellState.crown;
    }
  }

  static List<(int, int)> crownRule(Puzzle p) {
    List<(int, int)> emptyCells = [];

    loopOverGrid(p, (c, x, y) {
      if (c.state == CellState.crown) {
        emptyCells.addAll(crownRuleAroundCrown(p, x, y, c.color));
      }
      return;
    });

    return emptyCells;
  }

  static List<(int, int)> crownRuleAroundCrown(
      Puzzle p, int x, int y, int color) {
    List<(int, int)> emptyCells = [];

    for (int y2 = 0; y2 < p.size; y2++) {
      if (y2 != y) addIfUnknown(p, x, y2, emptyCells);
    }
    for (int x2 = 0; x2 < p.size; x2++) {
      if (x2 != x) addIfUnknown(p, x2, y, emptyCells);
    }

    if (x - 1 >= 0) {
      if (y - 1 >= 0) addIfUnknown(p, x - 1, y - 1, emptyCells);
      if (y + 1 < p.size) addIfUnknown(p, x - 1, y + 1, emptyCells);
    }

    if (x + 1 < p.size) {
      if (y - 1 >= 0) addIfUnknown(p, x + 1, y - 1, emptyCells);
      if (y + 1 < p.size) addIfUnknown(p, x + 1, y + 1, emptyCells);
    }

    loopOverGrid(p, (c, x, y) {
      if (c.color == color) {
        addIfUnknown(p, x, y, emptyCells);
      }
      return;
    });

    return emptyCells;
  }

  static List<(int, int)> colorLinesRule(Puzzle p) {
    List<(int, int)> emptyCells = [];

    for (int i = 1; i < p.size - 1; i++) {
      emptyCells.addAll(nColorNLinesRuleHorizontal(p, i));
    }

    for (int i = 1; i < p.size - 1; i++) {
      emptyCells.addAll(nColorNLinesRuleVertical(p, i));
    }

    return emptyCells;
  }

  static List<(int, int)> nColorNLinesRuleHorizontal(Puzzle p, int n) {
    List<(int, int)> emptyCells = [];

    generateCombinations(n, p.size, 0).forEach((combination) {
      emptyCells
          .addAll(nColorNLinesRuleHorizontalCombination(p, n, combination));
    });

    return emptyCells;
  }

  static List<(int, int)> nColorNLinesRuleHorizontalCombination(
    Puzzle p,
    int n,
    List<int> combination,
  ) {
    Map<int, bool> candidates = {};

    for (int i = 0; i < p.size; i++) {
      candidates[i] = true;
    }

    for (int y = 0; y < p.size; y++) {
      if (!combination.contains(y)) {
        for (int x = 0; x < p.size; x++) {
          if (p.grid[y][x].state != CellState.empty) {
            candidates[p.grid[y][x].color] = false;
          }
        }
      }
    }

    int nTrue = 0;
    for (int i = 0; i < p.size; i++) {
      if (candidates[i]!) {
        nTrue++;
      }
    }

    List<(int, int)> emptyCells = [];

    if (nTrue >= n) {
      for (int y = 0; y < p.size; y++) {
        if (combination.contains(y)) {
          for (int x = 0; x < p.size; x++) {
            if (!candidates[p.grid[y][x].color]!) {
              addIfUnknown(p, x, y, emptyCells);
            }
          }
        }
      }
    }

    return emptyCells;
  }

  static List<(int, int)> nColorNLinesRuleVertical(Puzzle p, int n) {
    List<(int, int)> emptyCells = [];

    generateCombinations(n, p.size, 0).forEach((combination) {
      emptyCells.addAll(nColorNLinesRuleVerticalCombination(p, n, combination));
    });

    return emptyCells;
  }

  static List<(int, int)> nColorNLinesRuleVerticalCombination(
    Puzzle p,
    int n,
    List<int> combination,
  ) {
    Map<int, bool> candidates = {};

    for (int i = 0; i < p.size; i++) {
      candidates[i] = true;
    }

    for (int x = 0; x < p.size; x++) {
      if (!combination.contains(x)) {
        for (int y = 0; y < p.size; y++) {
          if (p.grid[y][x].state != CellState.empty) {
            candidates[p.grid[y][x].color] = false;
          }
        }
      }
    }

    int nTrue = 0;
    for (int i = 0; i < p.size; i++) {
      if (candidates[i]!) {
        nTrue++;
      }
    }

    List<(int, int)> emptyCells = [];

    if (nTrue >= n) {
      for (int x = 0; x < p.size; x++) {
        if (combination.contains(x)) {
          for (int y = 0; y < p.size; y++) {
            if (p.grid[y][x].isUnknown() && !candidates[p.grid[y][x].color]!) {
              emptyCells.add((x, y));
            }
          }
        }
      }
    }

    return emptyCells;
  }

  static List<(int, int)> singleCellForColorRule(Puzzle p) {
    List<(int, int)> crownCells = [];

    for (int i = 0; i < p.size; i++) {
      int unknownCount = 0;
      List<(int, int)> crowns = loopOverGrid<(int, int)>(p, (cell, x, y) {
        if (cell.color == i && cell.isUnknown()) {
          return ((x, y), ++unknownCount > 1);
        }
        return (null, false);
      });
      if (unknownCount == 1) {
        crownCells.addAll(crowns);
        break;
      }
    }

    return crownCells;
  }

  static List<(int, int)> fullyBlockingColorRule(Puzzle p) {
    List<(int, int)> emptyCells = [];

    loopOverGrid(p, (c, x, y) {
      if (c.isUnknown()) {
        for (int i = 0; i < p.size; i++) {
          if (i != c.color) {
            dynamic res = loopOverGrid<bool>(p, (c2, x2, y2) {
              if (c2.state == CellState.crown && c2.color == i) {
                return (true, true);
              }
              if (c2.isUnknown() && c2.color == i) {
                if (x != x2 &&
                    y != y2 &&
                    !(x2 == x - 1 && y2 == y - 1) &&
                    !(x2 == x + 1 && y2 == y - 1) &&
                    !(x2 == x - 1 && y2 == y + 1) &&
                    !(x2 == x + 1 && y2 == y + 1)) {
                  return (true, true);
                }
              }
              return null;
            });
            if (res.length == 0) {
              emptyCells.add((x, y));
            }
          }
        }
      }
      return;
    });

    return emptyCells;
  }

  static void addIfUnknown(Puzzle p, int x, int y, List<(int, int)> list) {
    if (p.grid[y][x].state == CellState.unknown) list.add((x, y));
  }

  static List<List<int>> generateCombinations(int n, int len, int offset) {
    List<List<int>> results = [];

    void backtrack(int start, List<int> current) {
      if (current.length == n) {
        results.add(List.from(current));
        return;
      }

      for (int i = start; i < len; i++) {
        current.add(i + offset);
        backtrack(i + 1, current);
        current.removeLast();
      }
    }

    backtrack(0, []);
    return results;
  }

  static List<T> loopOverGrid<T>(
      Puzzle p, (T?, bool)? Function(Cell, int, int) f) {
    List<T> result = [];
    for (int y = 0; y < p.size; y++) {
      bool breakLoop = false;
      for (int x = 0; x < p.size; x++) {
        T? res;
        dynamic ret = f(p.grid[y][x], x, y);
        if (ret != null) {
          (res, breakLoop) = ret;
          if (res != null) result.add(res);
          if (breakLoop) break;
        }
      }
      if (breakLoop) break;
    }
    return result;
  }
}
