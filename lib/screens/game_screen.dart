import 'dart:async';
import 'package:flutter/material.dart';
import '../models/game.dart';
import '../models/skin_pack.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  //------------------------------------------------------------//
  //  État                                                      //
  //------------------------------------------------------------//

  late Game game;
  SkinPack? _skin;
  Timer? _timer;
  int _seconds = 0;
  bool _firstClick = true;

  // TODO : rendre configurable via un écran de sélection
  static const int _rows = 9;
  static const int _cols = 9;
  static const int _mines = 10;
  static const String _packId = 'classic';

  //------------------------------------------------------------//
  //  Cycle de vie                                              //
  //------------------------------------------------------------//

  @override
  void initState() {
    super.initState();
    _newGame();
    _loadSkin();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  //------------------------------------------------------------//
  //  Initialisation                                            //
  //------------------------------------------------------------//

  /// Charge le skin depuis les assets.
  Future<void> _loadSkin() async {
    final skin = await SkinPack.load(_packId);
    setState(() => _skin = skin);
  }

  /// Démarre une nouvelle partie (utilisé à l'init et au rejouer).
  void _newGame() {
    _timer?.cancel();
    game = Game(rows: _rows, cols: _cols, totalMines: _mines);
    _seconds = 0;
    _firstClick = true;
    _startTimer();
  }

  /// Démarre le timer.
  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() => _seconds++);
    });
  }

  //------------------------------------------------------------//
  //  Build                                                     //
  //------------------------------------------------------------//

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('💣 ${game.remainingMines}'),
            Text('⏱ $_seconds s'),
          ],
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          // on prend le plus petit côté pour que la grille tienne toujours
          final availableSize = constraints.maxWidth < constraints.maxHeight
              ? constraints.maxWidth
              : constraints.maxHeight;

          final cellSize = availableSize / game.cols;
          final gridHeight = cellSize * game.rows;

          return Center(
            child: SizedBox(
              width: availableSize,
              height: gridHeight,
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: game.cols,
                  childAspectRatio: 1,
                ),
                itemCount: game.rows * game.cols,
                itemBuilder: (context, index) {
                  int r = index ~/ game.cols;
                  int c = index % game.cols;
                  return _buildCell(r, c);
                },
              ),
            ),
          );
        },
      ),
    );
  }

  //------------------------------------------------------------//
  //  Widgets                                                   //
  //------------------------------------------------------------//

  /// Construit une case de la grille avec la bonne texture.
  Widget _buildCell(int r, int c) {
    if (_skin == null) return const SizedBox();
    final cell = game.grid[r][c];

    // Résolution de la clé de texture selon l'état de la case
    final String key;
    if (!cell.isRevealed) {
      key = cell.hasFlag ? 'flag' : 'hidden';
    } else if (cell.isMine) {
      key = 'mine';
    } else if (cell.adjacentMines > 0) {
      key = '${cell.adjacentMines}';
    } else {
      key = 'revealed';
    }

    return GestureDetector(
      onTap: () => _onCellTap(r, c),
      onLongPress: () => _onCellLongPress(r, c),
      child: Image.asset(
        _skin!.resolve(key),
        fit: BoxFit.cover,
        filterQuality: FilterQuality.none,
      ),
    );
  }

  //------------------------------------------------------------//
  //  Actions joueur                                            //
  //------------------------------------------------------------//

  /// Gère le clic court sur une case.
  void _onCellTap(int r, int c) {
    setState(() {
      if (_firstClick) {
        _firstClick = false;
        game.firstClick(r, c);
      } else {
        game.revealCell(r, c);
      }
    });
    if (game.isLost) _showEndDialog(false);
    if (game.isWon) _showEndDialog(true);
  }

  /// Gère le clic long sur une case (pose/retire un drapeau).
  void _onCellLongPress(int r, int c) {
    setState(() => game.toggleFlag(r, c));
  }

  //------------------------------------------------------------//
  //  Dialogue de fin                                           //
  //------------------------------------------------------------//

  /// Affiche le dialogue de fin de partie (victoire ou défaite).
  void _showEndDialog(bool won) {
    _timer?.cancel();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: Text(won ? '🎉 Victoire !' : '💥 Défaite !'),
        content: Text(won
            ? 'Bravo, tu as trouvé toutes les mines en $_seconds secondes !'
            : 'Tu as cliqué sur une mine...'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() => _newGame());
            },
            child: const Text('Rejouer'),
          ),
        ],
      ),
    );
  }
}