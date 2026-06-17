@Entry
@Component
struct SudokuPage {
  @State board: number[][] = [
    [0,0,0,0,0,0,0,0,0],
    [0,0,0,0,0,0,0,0,0],
    [0,0,0,0,0,0,0,0,0],
    [0,0,0,0,0,0,0,0,0],
    [0,0,0,0,0,0,0,0,0],
    [0,0,0,0,0,0,0,0,0],
    [0,0,0,0,0,0,0,0,0],
    [0,0,0,0,0,0,0,0,0],
    [0,0,0,0,0,0,0,0,0]
  ];

  @State fixed: boolean[][] = [
    [false,false,false,false,false,false,false,false,false],
    [false,false,false,false,false,false,false,false,false],
    [false,false,false,false,false,false,false,false,false],
    [false,false,false,false,false,false,false,false,false],
    [false,false,false,false,false,false,false,false,false],
    [false,false,false,false,false,false,false,false,false],
    [false,false,false,false,false,false,false,false,false],
    [false,false,false,false,false,false,false,false,false],
    [false,false,false,false,false,false,false,false,false]
  ];

  @State solution: number[][] = [
    [0,0,0,0,0,0,0,0,0],
    [0,0,0,0,0,0,0,0,0],
    [0,0,0,0,0,0,0,0,0],
    [0,0,0,0,0,0,0,0,0],
    [0,0,0,0,0,0,0,0,0],
    [0,0,0,0,0,0,0,0,0],
    [0,0,0,0,0,0,0,0,0],
    [0,0,0,0,0,0,0,0,0],
    [0,0,0,0,0,0,0,0,0]
  ];

  @State selectedRow: number = -1;
  @State selectedCol: number = -1;
  @State status: string = "欢迎使用数独";

  aboutToAppear(): void {
    this.generatePuzzle();
  }

  isValid(board: number[][], row: number, col: number, num: number): boolean {
    for (let i: number = 0; i < 9; i++) {
      if (board[row][i] === num) {
        return false;
      }
    }
    for (let i: number = 0; i < 9; i++) {
      if (board[i][col] === num) {
        return false;
      }
    }
    const r: number = Math.floor(row / 3) * 3;
    const c: number = Math.floor(col / 3) * 3;
    for (let i: number = 0; i < 3; i++) {
      for (let j: number = 0; j < 3; j++) {
        if (board[r + i][c + j] === num) {
          return false;
        }
      }
    }
    return true;
  }

  solve(board: number[][]): boolean {
    for (let r: number = 0; r < 9; r++) {
      for (let c: number = 0; c < 9; c++) {
        if (board[r][c] === 0) {
          for (let n: number = 1; n <= 9; n++) {
            if (this.isValid(board, r, c, n)) {
              board[r][c] = n;
              if (this.solve(board)) {
                return true;
              }
              board[r][c] = 0;
            }
          }
          return false;
        }
      }
    }
    return true;
  }

  countSolutions(board: number[][]): number {
    const copy: number[][] = JSON.parse(JSON.stringify(board));
    let count: number = 0;

    const backtrack = (): boolean => {
      for (let r: number = 0; r < 9; r++) {
        for (let c: number = 0; c < 9; c++) {
          if (copy[r][c] === 0) {
            for (let n: number = 1; n <= 9; n++) {
              if (this.isValid(copy, r, c, n)) {
                copy[r][c] = n;
                if (backtrack()) {
                  count++;
                }
                copy[r][c] = 0;
                if (count > 1) {
                  return true;
                }
              }
            }
            return false;
          }
        }
      }
      count++;
      return false;
    };

    backtrack();
    return count;
  }

  shuffle(arr: number[][]): void {
    for (let i: number = arr.length - 1; i > 0; i--) {
      const j: number = Math.floor(Math.random() * (i + 1));
      const temp: number[] = arr[i];
      arr[i] = arr[j];
      arr[j] = temp;
    }
  }

  generatePuzzle(): void {
    const fullBoard: number[][] = [
      [0,0,0,0,0,0,0,0,0],
      [0,0,0,0,0,0,0,0,0],
      [0,0,0,0,0,0,0,0,0],
      [0,0,0,0,0,0,0,0,0],
      [0,0,0,0,0,0,0,0,0],
      [0,0,0,0,0,0,0,0,0],
      [0,0,0,0,0,0,0,0,0],
      [0,0,0,0,0,0,0,0,0],
      [0,0,0,0,0,0,0,0,0]
    ];
    this.solve(fullBoard);

    for (let i: number = 0; i < 9; i++) {
      for (let j: number = 0; j < 9; j++) {
        this.solution[i][j] = fullBoard[i][j];
      }
    }

    const puzzle: number[][] = JSON.parse(JSON.stringify(fullBoard));
    const positions: number[][] = [];
    for (let i: number = 0; i < 81; i++) {
      const row: number = Math.floor(i / 9);
      const col: number = i % 9;
      const temp: number[] = [row, col];
      positions.push(temp);
    }
    this.shuffle(positions);

    const targetKeep: number = 17;
    let currentNum: number = 81;

    for (let idx: number = 0; idx < positions.length; idx++) {
      if (currentNum <= targetKeep) {
        break;
      }
      const pos: number[] = positions[idx];
      const r: number = pos[0];
      const c: number = pos[1];

      const backup: number = puzzle[r][c];
      puzzle[r][c] = 0;

      if (this.countSolutions(puzzle) !== 1) {
        puzzle[r][c] = backup;
      } else {
        currentNum--;
      }
    }

    while (currentNum > targetKeep) {
      const randIdx: number = Math.floor(Math.random() * 81);
      const r: number = Math.floor(randIdx / 9);
      const c: number = randIdx % 9;
      if (puzzle[r][c] !== 0) {
        puzzle[r][c] = 0;
        currentNum--;
      }
    }

    for (let i: number = 0; i < 9; i++) {
      for (let j: number = 0; j < 9; j++) {
        this.board[i][j] = puzzle[i][j];
        this.fixed[i][j] = puzzle[i][j] !== 0;
      }
    }

    this.selectedRow = -1;
    this.selectedCol = -1;
    this.status = "生成完成 | 固定数字：17 个（唯一解）";
  }

  input(num: number): void {
    if (this.selectedRow < 0 || this.selectedCol < 0) {
      return;
    }
    if (this.fixed[this.selectedRow][this.selectedCol]) {
      return;
    }
    this.board[this.selectedRow][this.selectedCol] = num;
    this.board = JSON.parse(JSON.stringify(this.board));
  }

  checkAnswer(): void {
    let correct: boolean = true;
    for (let r: number = 0; r < 9; r++) {
      for (let c: number = 0; c < 9; c++) {
        if (this.fixed[r][c]) {
          continue;
        }
        if (this.board[r][c] !== this.solution[r][c]) {
          correct = false;
          break;
        }
      }
      if (!correct) {
        break;
      }
    }
    this.status = correct ? "✅ 答案正确！" : "❌ 存在错误或未完成";
  }

  clearUserInput(): void {
    for (let r: number = 0; r < 9; r++) {
      for (let c: number = 0; c < 9; c++) {
        if (!this.fixed[r][c]) {
          this.board[r][c] = 0;
        }
      }
    }
    this.board = JSON.parse(JSON.stringify(this.board));
    this.status = "已清空填写内容";
  }

  getTextColor(r: number, c: number): Color {
    if (this.fixed[r][c]) {
      return Color.Blue;
    }
    const val: number = this.board[r][c];
    if (val === 0) {
      return Color.Black;
    }
    if (val === this.solution[r][c]) {
      return Color.Black;
    } else {
      return Color.Red;
    }
  }

  bgColor(r: number, c: number): string {
    if (r === this.selectedRow && c === this.selectedCol) {
      return "#d7e3fc";
    }
    return "#ffffff";
  }

  build() {
    Scroll() {
      Column({ space: 10 }) {
        Text("数独游戏")
          .fontSize(26)
          .fontWeight(FontWeight.Bold);

        Text(this.status)
          .fontSize(14)
          .fontColor(Color.Grey);

        Grid() {
          ForEach([0,1,2,3,4,5,6,7,8], (r: number) => {
            ForEach([0,1,2,3,4,5,6,7,8], (c: number) => {
              GridItem() {
                Text(this.board[r][c] === 0 ? "" : this.board[r][c].toString())
                  .fontSize(20)
                  .fontWeight(FontWeight.Bold)
                  .textAlign(TextAlign.Center)
                  .fontColor(this.getTextColor(r, c));
              }
              .width(38)
              .height(38)
              .backgroundColor(this.bgColor(r, c))
              .border({ width: 1, color: "#ccc" })
              .onClick(() => {
                this.selectedRow = r;
                this.selectedCol = c;
              });
            });
          });
        }
        .columnsTemplate("1fr 1fr 1fr 1fr 1fr 1fr 1fr 1fr 1fr")
        .border({ width: 2, color: "#333" })
        .columnsGap(0)
        .rowsGap(0);

        Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.Center }) {
          ForEach([1,2,3,4,5,6,7,8,9], (n: number) => {
            Button(n.toString())
              .width(42)
              .height(42)
              .margin(2)
              .onClick(() => this.input(n));
          });
          Button("删除")
            .width(90)
            .height(42)
            .backgroundColor(Color.Orange)
            .onClick(() => this.input(0));
        }

        Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.Center }) {
          Button("重新生成").onClick(() => this.generatePuzzle());
          Button("检查答案").onClick(() => this.checkAnswer());
          Button("清空填写").onClick(() => this.clearUserInput());
        }
      }
      .width("100%")
      .padding(10);
    }
    .width("100%");
  }
}