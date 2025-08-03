import 'package:flutter/material.dart';

class TicTacToeGame extends StatefulWidget {
  const TicTacToeGame({Key? key}) : super(key: key);

  @override
  State<TicTacToeGame> createState() => _TicTacToeGameState();
}

class _TicTacToeGameState extends State<TicTacToeGame>
    with TickerProviderStateMixin {
  List<String> board = List.filled(9, '');
  String currentPlayer = 'X';
  String gameStatus = '';
  List<int> winningCells = [];
  late AnimationController _pulseController;
  late AnimationController _scaleController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    _scaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _scaleController,
      curve: Curves.elasticOut,
    ));
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  void makeMove(int index) {
    if (board[index] == '' && gameStatus == '') {
      setState(() {
        board[index] = currentPlayer;
      });

      _scaleController.forward().then((_) {
        _scaleController.reset();
      });

      checkWinner();

      if (gameStatus == '') {
        setState(() {
          currentPlayer = currentPlayer == 'X' ? 'O' : 'X';
        });
      }
    }
  }

  void checkWinner() {
    List<List<int>> winPatterns = [
      [0, 1, 2], [3, 4, 5], [6, 7, 8], // Rows
      [0, 3, 6], [1, 4, 7], [2, 5, 8], // Columns
      [0, 4, 8], [2, 4, 6], // Diagonals
    ];

    for (List<int> pattern in winPatterns) {
      String a = board[pattern[0]];
      String b = board[pattern[1]];
      String c = board[pattern[2]];

      if (a != '' && a == b && b == c) {
        setState(() {
          gameStatus = '$a Wins!';
          winningCells = pattern;
        });
        _pulseController.repeat(reverse: true);
        return;
      }
    }

    if (!board.contains('')) {
      setState(() {
        gameStatus = "It's a Draw!";
      });
    }
  }

  void resetGame() {
    setState(() {
      board = List.filled(9, '');
      currentPlayer = 'X';
      gameStatus = '';
      winningCells = [];
    });
    _pulseController.stop();
    _pulseController.reset();
  }

  Color getCellColor(int index) {
    if (winningCells.contains(index)) {
      return const Color(0xff72AD43);
    }
    return const Color(0xffF8A720);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Game Status
              Container(
                height: 80,
                child: Column(
                  children: [
                    if (gameStatus.isEmpty)
                      Text(
                        'Current Player',
                        style: TextStyle(
                          fontSize: 22,
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    const SizedBox(height: 2),
                    AnimatedBuilder(
                      animation: _pulseAnimation,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: gameStatus.isNotEmpty
                              ? _pulseAnimation.value
                              : 1.0,
                          child: Text(
                            gameStatus.isEmpty ? currentPlayer : gameStatus,
                            style: TextStyle(
                              fontSize: gameStatus.isEmpty ? 32 : 28,
                              fontWeight: FontWeight.bold,
                              color: gameStatus.isEmpty
                                  ? (currentPlayer == 'X'
                                      ? Colors.blue
                                      : Colors.red)
                                  : (gameStatus.contains('X')
                                      ? const Color(0xffED6325) //xwins
                                      : gameStatus.contains('O')
                                          ? const Color(0xff2E563B) //0 win
                                          : const Color(0xff642714)), //draw
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // Game Board
              AspectRatio(
                aspectRatio: 1.0,
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xffFDE2CF),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14.0),
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 18,
                        mainAxisSpacing: 18,
                      ),
                      itemCount: 9,
                      itemBuilder: (context, index) {
                        return GestureDetector(
                          onTap: () => makeMove(index),
                          child: AnimatedBuilder(
                            animation: _scaleAnimation,
                            builder: (context, child) {
                              return Container(
                                decoration: BoxDecoration(
                                  color: getCellColor(index),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Center(
                                  child: Transform.scale(
                                    scale: board[index].isNotEmpty
                                        ? 1.0
                                        : _scaleAnimation.value,
                                    child: Text(
                                      board[index],
                                      style: TextStyle(
                                        fontSize: 40,
                                        fontWeight: FontWeight.bold,
                                        color: board[index] == 'X'
                                            ? Color(0xffF4FEFF)
                                            : Color(0xffF4FEFF),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 40),

              // Restart Button
              ElevatedButton(
                onPressed: resetGame,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xffED6325),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 15,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                  elevation: 5,
                ),
                child: const Text(
                  'Restart Game',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
