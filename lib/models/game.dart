import 'dart:math';
import 'cell.dart';

/// Classe principale du jeu de Démineur.
/// Gère la grille, la logique de jeu et l'état de la partie.
class Game {
  final int rows;
  final int cols;
  final int totalMines;
  late List<List<Cell>> grid;

  //------------------------------------------------------------//
  //  Constructeur                                              //
  //------------------------------------------------------------//

  Game({
    required this.rows,
    required this.cols,
    required this.totalMines,
  }) {
    assert(totalMines <= rows * cols - 9, 'Trop de mines pour cette grille !');
    _initGrid();
  }

  //------------------------------------------------------------//
  //  Initialisation                                            //
  //------------------------------------------------------------//

  /// Crée la grille vide — les mines sont placées au premier clic.
  void _initGrid() {
    grid = List.generate(
      rows,
          (i) => List.generate(cols, (j) => Cell(isMine: false)),
    );
  }

  /// Place les mines aléatoirement en excluant la case [fr,fc]
  /// et ses 8 voisins (garantit que le premier clic est safe).
  void _placeMines(int fr, int fc) {
    var rng = Random();
    int placed = 0;
    while (placed < totalMines) {
      int r = rng.nextInt(rows);
      int c = rng.nextInt(cols);
      if (r >= fr - 1 && r <= fr + 1 && c >= fc - 1 && c <= fc + 1) continue;
      if (!grid[r][c].isMine) {
        grid[r][c].isMine = true;
        placed++;
      }
    }
  }

  /// Calcule le nombre de mines adjacentes pour chaque case non-minée.
  void _calcNumbers() {
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        if (grid[r][c].isMine) continue;
        int count = 0;
        for (int di = -1; di <= 1; di++) {
          for (int dj = -1; dj <= 1; dj++) {
            int ni = r + di;
            int nj = c + dj;
            if (ni >= 0 && ni < rows && nj >= 0 && nj < cols) {
              if (grid[ni][nj].isMine) count++;
            }
          }
        }
        grid[r][c].adjacentMines = count;
      }
    }
  }

  //------------------------------------------------------------//
  //  Actions joueur                                            //
  //------------------------------------------------------------//

  /// Premier clic : place les mines, calcule les chiffres, révèle la case.
  void firstClick(int r, int c) {
    _placeMines(r, c);
    _calcNumbers();
    revealCell(r, c);
  }

  /// Révèle une case. Si elle est vide (0 mines adjacentes),
  /// propage automatiquement aux voisins (flood fill récursif).
  void revealCell(int row, int col) {
    if (row < 0 || row >= rows || col < 0 || col >= cols) return;
    if (grid[row][col].isRevealed) return;
    if (grid[row][col].hasFlag) return;

    grid[row][col].isRevealed = true;

    if (grid[row][col].isMine) return;

    if (grid[row][col].adjacentMines == 0) {
      for (int di = -1; di <= 1; di++) {
        for (int dj = -1; dj <= 1; dj++) {
          int ni = row + di;
          int nj = col + dj;
          if (ni < 0 || ni >= rows || nj < 0 || nj >= cols) continue;
          if (grid[ni][nj].isRevealed) continue;
          revealCell(ni, nj);
        }
      }
    }
  }

  /// Pose ou retire un drapeau sur une case cachée.
  void toggleFlag(int row, int col) {
    if (row < 0 || row >= rows || col < 0 || col >= cols) return;
    if (grid[row][col].isRevealed) return;
    grid[row][col].hasFlag = !grid[row][col].hasFlag;
  }

  //------------------------------------------------------------//
  //  Getters — état de la partie                               //
  //------------------------------------------------------------//

  /// Victoire : toutes les cases non-minées sont révélées.
  bool get isWon {
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        if (grid[r][c].isMine) continue;
        if (!grid[r][c].isRevealed) return false;
      }
    }
    return true;
  }

  /// Défaite : une mine a été révélée.
  bool get isLost {
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        if (grid[r][c].isMine && grid[r][c].isRevealed) return true;
      }
    }
    return false;
  }

  /// Nombre de mines restantes (total - drapeaux posés).
  int get remainingMines {
    int flags = 0;
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        if (grid[r][c].hasFlag) flags++;
      }
    }
    return totalMines - flags;
  }
}