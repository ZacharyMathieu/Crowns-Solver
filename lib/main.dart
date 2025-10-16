import 'package:crowns_solver/board.dart';
import 'package:crowns_solver/puzzle.dart';
import 'package:flutter/material.dart';

final puzzles = {
  1: Puzzle(
    str: "0 0 1 1 1/0 0 0 1 1/0 2 0 1 1/0 2 0 3 3/0 4 4 3 3",
    size: 5,
  ),
  569: Puzzle(
    str: "0 0 0 0 0 0 0 0 0 1/"
        "0 0 0 0 0 0 2 1 1 1/"
        "0 0 0 0 0 2 2 1 1 1/"
        "3 0 0 2 0 2 2 1 1 1/"
        "3 3 3 2 2 2 4 4 1 1/"
        "3 3 3 2 2 4 4 1 1 5/"
        "3 3 3 6 2 4 4 7 7 5/"
        "8 8 3 6 6 6 7 7 5 5/"
        "8 3 3 3 6 6 9 7 5 7/"
        "8 8 3 3 9 9 9 7 7 7",
    size: 10,
  ),
  574: Puzzle(
    str: "0 0 0 0 0 1 1 1 1 1/"
        "0 0 0 0 0 0 1 1 1 1/"
        "0 0 2 0 0 1 1 1 3 1/"
        "0 0 2 0 0 4 1 3 3 1/"
        "0 0 2 2 4 4 4 3 5 5/"
        "6 0 2 2 2 4 4 3 3 5/"
        "6 0 6 2 2 4 4 3 3 7/"
        "6 6 6 2 2 4 4 8 7 7/"
        "6 9 6 2 2 4 4 8 8 8/"
        "9 9 6 2 2 8 8 8 8 8",
    size: 10,
  ),
  579: Puzzle(
    str: "0 0 0 0 0 1 1 1 1 1/"
        "0 0 1 1 1 1 1 1 1 1/"
        "0 0 1 2 2 1 1 1 1 3/"
        "0 0 0 0 2 4 4 3 3 3/"
        "0 0 0 2 2 4 4 4 3 3/"
        "0 5 2 2 4 4 6 4 3 3/"
        "0 5 7 7 4 6 6 3 3 3/"
        "0 5 7 5 4 4 8 8 3 3/"
        "0 5 5 5 4 8 8 9 9 9/"
        "5 5 5 5 4 4 8 8 8 9",
    size: 10,
  ),
  583: Puzzle(
    str:"0 0 0 0 0 0 1 1 2 2 2/"
        "4 4 0 0 0 0 0 1 1 1 2/"
        "4 4 0 0 4 0 0 1 5 1 2/"
        "4 4 0 0 4 0 0 1 5 1 2/"
        "4 4 4 4 4 5 0 5 5 1 2/"
        "4 4 4 4 4 5 5 5 6 1 6/"
        "4 4 4 7 8 5 5 5 6 6 6/"
        "9 3 3 7 8 5 5 5 6 6 6/"
        "9 3 8 8 8 8 5 5 6 6 6/"
        "9 3 8 8 8 8 10 10 10 6 6/"
        "9 9 8 8 8 8 8 8 10 10 6",
    size: 11,
  ),
};
final puzzle = puzzles[583]!;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Crowns Solver',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      home: const MyHomePage(title: 'Crowns Solver'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final GlobalKey<BoardState> boardStateKey = GlobalKey<BoardState>();

  @override
  Widget build(BuildContext context) {
    final board = Board(
      key: boardStateKey,
      puzzle: puzzle,
    );

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
        actions: [
          FloatingActionButton(
            onPressed: () => boardStateKey.currentState?.reset(),
            child: const Icon(Icons.replay),
          ),
          FloatingActionButton(
            onPressed: () => boardStateKey.currentState?.solve(),
            child: const Icon(Icons.arrow_forward),
          ),
        ],
      ),
      body: Center(child: board),
    );
  }
}
