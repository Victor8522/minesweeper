class Cell {
  bool isMine;
  bool isRevealed;
  bool hasFlag;
  int adjacentMines;

  Cell({
    required this.isMine,
    this.isRevealed = false,
    this.hasFlag = false,
    this.adjacentMines = 0,
});

}

void main() {
  Cell c = Cell(isMine: true);
  print(c);
}