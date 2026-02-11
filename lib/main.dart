import 'package:flutter/material.dart';
import 'solve.dart';

void main() {
  runApp(const PuzzleSolverApp());
}

class PuzzleSolverApp extends StatelessWidget {
  const PuzzleSolverApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '维修故障机器人源石电路',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('维修故障机器人源石电路'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 40),
            const Text(
              '选择谜题类型',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 60),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const NormalPuzzleInputScreen(),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 20),
                textStyle: const TextStyle(fontSize: 18),
              ),
              child: const Text('普通类型谜题'),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const TwoColorPuzzleInputScreen(),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 20),
                textStyle: const TextStyle(fontSize: 18),
              ),
              child: const Text('蓝绿双色型谜题'),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

// 普通类型谜题输入屏幕
class NormalPuzzleInputScreen extends StatefulWidget {
  const NormalPuzzleInputScreen({super.key});

  @override
  State<NormalPuzzleInputScreen> createState() => _NormalPuzzleInputScreenState();
}

class _NormalPuzzleInputScreenState extends State<NormalPuzzleInputScreen> {
  int _n = 3;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('普通类型谜题 - 输入网格大小'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 40),
            const Text(
              '输入网格大小 n (n*n)',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            Center(
              child: SizedBox(
                width: 100,
                child: TextField(
                  keyboardType: TextInputType.number,
                  onChanged: (value) {
                    setState(() {
                      _n = int.tryParse(value) ?? 3;
                      if (_n < 1) _n = 1;
                      if (_n > 10) _n = 10;
                    });
                  },
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'n',
                  ),
                ),
              ),
            ),
            const SizedBox(height: 60),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => NormalPuzzleEditScreen(n: _n),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(fontSize: 18),
              ),
              child: const Text('下一步'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('返回'),
            ),
          ],
        ),
      ),
    );
  }
}

// 普通类型谜题编辑屏幕
class NormalPuzzleEditScreen extends StatefulWidget {
  final int n;

  const NormalPuzzleEditScreen({super.key, required this.n});

  @override
  State<NormalPuzzleEditScreen> createState() => _NormalPuzzleEditScreenState();
}

class _NormalPuzzleEditScreenState extends State<NormalPuzzleEditScreen> {
  late List<List<bool>> _blocked;
  late List<List<bool>> _fixedNumbers;
  late List<int> _a;
  late List<int> _b;
  bool _isBlockedMode = true;

  @override
  void initState() {
    super.initState();
    _blocked = List.generate(widget.n, (_) => List.filled(widget.n, false));
    _fixedNumbers = List.generate(widget.n, (_) => List.filled(widget.n, false));
    _a = List.filled(widget.n, 0);
    _b = List.filled(widget.n, 0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('普通类型谜题 - 编辑网格'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Mode toggle
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _isBlockedMode = true;
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isBlockedMode ? Colors.blue : Colors.grey,
                  ),
                  child: const Text('标记阻塞 (*)'),
                ),
                const SizedBox(width: 20),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _isBlockedMode = false;
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: !_isBlockedMode ? Colors.green : Colors.grey,
                  ),
                  child: const Text('标记固定数字'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              _isBlockedMode ? '点击标记阻塞单元格 (*)' : '点击标记固定数字单元格 (绿色带锁)',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  double cellSize = (constraints.maxWidth - (widget.n + 1) * 4) / (widget.n + 1);
                  if (cellSize > 50) cellSize = 50;
                  if (cellSize < 25) cellSize = 25;
                  
                  return SingleChildScrollView(
                    child: Column(
                      children: [
                        // Header row with b array inputs
                        Row(
                          children: [
                            // Empty cell for top-left corner
                            Container(
                              width: cellSize,
                              height: cellSize,
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey),
                                color: Colors.grey[100],
                              ),
                            ),
                            // b array inputs
                            ...List.generate(widget.n, (col) {
                              return Container(
                                width: cellSize,
                                height: cellSize,
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey),
                                  color: Colors.grey[100],
                                ),
                                child: Center(
                                  child: TextField(
                                    keyboardType: TextInputType.number,
                                    onChanged: (value) {
                                      setState(() {
                                        _b[col] = int.tryParse(value) ?? 0;
                                      });
                                    },
                                    decoration: const InputDecoration(
                                      border: OutlineInputBorder(),
                                      contentPadding: EdgeInsets.all(2),
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                        // Grid rows with a array inputs on the left
                        ...List.generate(widget.n, (row) {
                          return Row(
                            children: [
                              // a array input
                              Container(
                                width: cellSize,
                                height: cellSize,
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey),
                                  color: Colors.grey[100],
                                ),
                                child: Center(
                                  child: TextField(
                                    keyboardType: TextInputType.number,
                                    onChanged: (value) {
                                      setState(() {
                                        _a[row] = int.tryParse(value) ?? 0;
                                      });
                                    },
                                    decoration: const InputDecoration(
                                      border: OutlineInputBorder(),
                                      contentPadding: EdgeInsets.all(2),
                                    ),
                                  ),
                                ),
                              ),
                              // Grid cells
                              ...List.generate(widget.n, (col) {
                                bool isBlocked = _blocked[row][col];
                                bool isFixed = _fixedNumbers[row][col];

                                return GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      if (_isBlockedMode) {
                                        if (!isFixed) {
                                          _blocked[row][col] = !_blocked[row][col];
                                        }
                                      } else {
                                        if (!isBlocked) {
                                          _fixedNumbers[row][col] = !_fixedNumbers[row][col];
                                        }
                                      }
                                    });
                                  },
                                  child: Container(
                                    width: cellSize,
                                    height: cellSize,
                                    decoration: BoxDecoration(
                                      border: Border.all(color: Colors.grey),
                                      color: isBlocked 
                                          ? Colors.grey 
                                          : isFixed 
                                            ? Colors.green[200] 
                                            : Colors.white,
                                    ),
                                    child: Center(
                                      child: isBlocked
                                        ? Text('*', style: TextStyle(fontSize: cellSize * 0.6, fontWeight: FontWeight.bold))
                                        : isFixed
                                          ? const Icon(Icons.lock, color: Colors.black, size: 16)
                                          : null,
                                    ),
                                  ),
                                );
                              }),
                            ],
                          );
                        }),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => NormalPuzzleBarEditScreen(
                      n: widget.n,
                      blocked: _blocked,
                      fixedNumbers: _fixedNumbers,
                      a: _a,
                      b: _b,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
                textStyle: const TextStyle(fontSize: 18),
              ),
              child: const Text('下一步'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('返回'),
            ),
          ],
        ),
      ),
    );
  }
}

// 普通类型谜题条形编辑屏幕
class NormalPuzzleBarEditScreen extends StatefulWidget {
  final int n;
  final List<List<bool>> blocked;
  final List<List<bool>> fixedNumbers;
  final List<int> a;
  final List<int> b;

  const NormalPuzzleBarEditScreen({super.key, required this.n, required this.blocked, required this.fixedNumbers, required this.a, required this.b});

  @override
  State<NormalPuzzleBarEditScreen> createState() => _NormalPuzzleBarEditScreenState();
}

class _NormalPuzzleBarEditScreenState extends State<NormalPuzzleBarEditScreen> {
  int _m = 1;
  int _currentBar = 0;
  late List<List<List<bool>>> _barGrids;
  late List<Color> _barColors;
  late List<List<List<int>>> _bars;

  @override
  void initState() {
    super.initState();
    _barColors = [
      Colors.red,
      Colors.blue,
      Colors.green,
      Colors.yellow,
      Colors.purple,
      Colors.orange,
      Colors.teal,
      Colors.pink,
      Colors.lime,
      Colors.indigo,
    ];
    _barGrids = List.generate(10, (_) => List.generate(widget.n, (_) => List.filled(widget.n, false)));
    _bars = List.generate(10, (_) => []);
  }

  void _updateBarPoints() {
    List<List<int>> points = [];
    bool firstPoint = true;
    int x0 = 0, y0 = 0;

    for (int i = 0; i < widget.n; i++) {
      for (int j = 0; j < widget.n; j++) {
        if (_barGrids[_currentBar][i][j]) {
          if (firstPoint) {
            x0 = i;
            y0 = j;
            points.add([0, 0]);
            firstPoint = false;
          } else {
            points.add([i - x0, j - y0]);
          }
        }
      }
    }

    _bars[_currentBar] = points;
  }

  int _calculateMaxSize(List<List<int>> points) {
    if (points.isEmpty) return 1;
    
    int minX = 0, maxX = 0;
    int minY = 0, maxY = 0;
    
    for (var point in points) {
      int x = point[0];
      int y = point[1];
      if (x < minX) minX = x;
      if (x > maxX) maxX = x;
      if (y < minY) minY = y;
      if (y > maxY) maxY = y;
    }
    
    int width = maxX - minX + 1;
    int height = maxY - minY + 1;
    return width > height ? width : height;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('普通类型谜题 - 编辑条形'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                const Text('条形数量: '),
                SizedBox(
                  width: 80,
                  child: TextField(
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      setState(() {
                        _m = int.tryParse(value) ?? 1;
                        if (_m < 1) _m = 1;
                        if (_m > 10) _m = 10;
                        _currentBar = 0;
                      });
                    },
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: 'm',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            Row(
              children: [
                const Text('当前条形: '),
                DropdownButton<int>(
                  value: _currentBar,
                  items: List.generate(_m, (index) => DropdownMenuItem(
                    value: index,
                    child: Text('条形 ${index + 1}'),
                  )),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _currentBar = value;
                      });
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),

            Text(
              '点击选择条形 ${_currentBar + 1} 的点',
              style: TextStyle(color: _barColors[_currentBar]),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  double cellSize = (constraints.maxWidth - (widget.n - 1) * 4) / widget.n;
                  if (cellSize > 60) cellSize = 60;
                  if (cellSize < 30) cellSize = 30;

                  return GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: widget.n,
                      mainAxisSpacing: 4,
                      crossAxisSpacing: 4,
                      childAspectRatio: 1,
                    ),
                    itemCount: widget.n * widget.n,
                    itemBuilder: (context, index) {
                      int row = index ~/ widget.n;
                      int col = index % widget.n;
                      bool isSelected = _barGrids[_currentBar][row][col];

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _barGrids[_currentBar][row][col] = !_barGrids[_currentBar][row][col];
                            _updateBarPoints();
                          });
                        },
                        child: Container(
                          width: cellSize,
                          height: cellSize,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            color: isSelected 
                              ? _barColors[_currentBar].withOpacity(0.7)
                              : Colors.white,
                          ),
                          child: Center(
                            child: isSelected
                              ? Text('${_currentBar + 1}', style: TextStyle(fontSize: cellSize * 0.5, fontWeight: FontWeight.bold, color: Colors.black))
                              : null,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                List<List<List<int>>> barsData = [];
                for (int i = 0; i < _m; i++) {
                  barsData.add(_bars[i]);
                }

                // Convert blocked grid to map
                List<List<String>> map = List.generate(widget.n, (row) {
                  return List.generate(widget.n, (col) {
                    if (widget.blocked[row][col]) {
                      return '*';
                    } else if (widget.fixedNumbers[row][col]) {
                      return 'F'; // Mark fixed number cells
                    } else {
                      return '.';
                    }
                  });
                });

                // Solve the puzzle
                NormalPuzzleSolver solver = NormalPuzzleSolver(
                  n: widget.n,
                  m: _m,
                  map: map,
                  a: widget.a,
                  b: widget.b,
                  bars: barsData,
                );
                List<List<String>> solution = solver.solve();
                
                if (solution.isNotEmpty) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => NormalPuzzleResultScreen(
                        result: solution,
                        barColors: _barColors.sublist(0, _m),
                      ),
                    ),
                  );
                } else {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('无解'),
                      content: const Text('未找到该谜题的解。'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('确定'),
                        ),
                      ],
                    ),
                  );
                }
              },
              child: const Text('求解'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('返回'),
            ),
          ],
        ),
      ),
    );
  }
}

// 普通类型谜题结果屏幕
class NormalPuzzleResultScreen extends StatelessWidget {
  final List<List<String>> result;
  final List<Color>? barColors;

  const NormalPuzzleResultScreen({super.key, required this.result, this.barColors});

  Color _getBarColor(String value) {
    if (barColors == null || value == '.' || value == '*' || value == 'F') return Colors.white;
    int? parsedValue = int.tryParse(value);
    if (parsedValue == null) return Colors.white;
    int barIndex = parsedValue - 1;
    if (barIndex >= 0 && barIndex < barColors!.length) {
      return barColors![barIndex].withOpacity(0.7);
    }
    return Colors.white;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('普通类型谜题 - 解决方案'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              '找到解决方案:',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  double cellSize = (constraints.maxWidth - (result.length - 1) * 4) / result.length;
                  if (cellSize > 60) cellSize = 60;
                  if (cellSize < 30) cellSize = 30;
                  
                  return GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: result.length,
                      mainAxisSpacing: 4,
                      crossAxisSpacing: 4,
                      childAspectRatio: 1,
                    ),
                    itemCount: result.length * result.length,
                    itemBuilder: (context, index) {
                      int row = index ~/ result.length;
                      int col = index % result.length;
                      String value = result[row][col];
                      return Container(
                        width: cellSize,
                        height: cellSize,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          color: value == 'F' ? Colors.green[200] : _getBarColor(value),
                        ),
                        child: Center(
                          child: value == 'F'
                            ? const Icon(Icons.lock, color: Colors.black)
                            : Text(
                                value,
                                style: TextStyle(
                                  fontSize: cellSize * 0.6,
                                  fontWeight: FontWeight.bold,
                                  color: value == '.' || value == '*' ? Colors.black : Colors.black,
                                ),
                              ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('返回'),
            ),
          ],
        ),
      ),
    );
  }
}

// 蓝绿双色型谜题输入屏幕
class TwoColorPuzzleInputScreen extends StatefulWidget {
  const TwoColorPuzzleInputScreen({super.key});

  @override
  State<TwoColorPuzzleInputScreen> createState() => _TwoColorPuzzleInputScreenState();
}

class _TwoColorPuzzleInputScreenState extends State<TwoColorPuzzleInputScreen> {
  int _n = 3;
  int _m = 3;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('蓝绿双色型谜题 - 输入网格大小'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 40),
            const Text(
              '输入网格大小 (n*m)',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 100,
                  child: TextField(
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      setState(() {
                        _n = int.tryParse(value) ?? 3;
                        if (_n < 1) _n = 1;
                        if (_n > 10) _n = 10;
                      });
                    },
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: 'n (行)',
                    ),
                  ),
                ),
                const SizedBox(width: 40),
                SizedBox(
                  width: 100,
                  child: TextField(
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      setState(() {
                        _m = int.tryParse(value) ?? 3;
                        if (_m < 1) _m = 1;
                        if (_m > 10) _m = 10;
                      });
                    },
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: 'm (列)',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 60),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TwoColorPuzzleEditScreen(n: _n, m: _m),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(fontSize: 18),
              ),
              child: const Text('下一步'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('返回'),
            ),
          ],
        ),
      ),
    );
  }
}

// 蓝绿双色型谜题编辑屏幕
class TwoColorPuzzleEditScreen extends StatefulWidget {
  final int n;
  final int m;

  const TwoColorPuzzleEditScreen({super.key, required this.n, required this.m});

  @override
  State<TwoColorPuzzleEditScreen> createState() => _TwoColorPuzzleEditScreenState();
}

class _TwoColorPuzzleEditScreenState extends State<TwoColorPuzzleEditScreen> {
  late List<List<bool>> _blocked;
  late List<List<bool>> _fixedNumbers;
  late List<int> _a1; // 绿色条形的行约束
  late List<int> _a2; // 蓝色条形的行约束
  late List<int> _b1; // 绿色条形的列约束
  late List<int> _b2; // 蓝色条形的列约束
  bool _isBlockedMode = true;

  @override
  void initState() {
    super.initState();
    _blocked = List.generate(widget.n, (_) => List.filled(widget.m, false));
    _fixedNumbers = List.generate(widget.n, (_) => List.filled(widget.m, false));
    _a1 = List.filled(widget.n, 0);
    _a2 = List.filled(widget.n, 0);
    _b1 = List.filled(widget.m, 0);
    _b2 = List.filled(widget.m, 0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('蓝绿双色型谜题 - 编辑网格'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Mode toggle
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _isBlockedMode = true;
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isBlockedMode ? Colors.blue : Colors.grey,
                  ),
                  child: const Text('标记阻塞 (*)'),
                ),
                const SizedBox(width: 20),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _isBlockedMode = false;
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: !_isBlockedMode ? Colors.green : Colors.grey,
                  ),
                  child: const Text('标记固定数字'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              _isBlockedMode ? '点击标记阻塞单元格 (*)' : '点击标记固定数字单元格 (绿色带锁)',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // Calculate cell size based on screen width and grid size
                  // Ensure it's responsive for mobile devices
                  double availableWidth = constraints.maxWidth;
                  // Account for the a1/a2 inputs (2 cells) and grid cells (m cells)
                  int totalColumns = 2 + widget.m;
                  double cellSize = (availableWidth - (totalColumns) * 4) / totalColumns;
                  
                  // Set reasonable limits for cell size
                  if (cellSize > 45) cellSize = 45;  // Max size for larger screens
                  if (cellSize < 20) cellSize = 20;  // Min size for smaller screens
                  
                  return SingleChildScrollView(
                    child: Column(
                      children: [
                        // Header row with b1 and b2 array inputs
                        Column(
                          children: [
                            // b1 array inputs (green) - with empty cells for a1/a2 alignment
                            Row(
                              children: [
                                // Empty cells to align with a1/a2 inputs
                                Container(
                                  width: cellSize * 2,
                                  height: cellSize,
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.grey),
                                    color: Colors.grey[100],
                                  ),
                                ),
                                // b1 array inputs
                                ...List.generate(widget.m, (col) {
                                  return Container(
                                    width: cellSize,
                                    height: cellSize,
                                    decoration: BoxDecoration(
                                      border: Border.all(color: Colors.grey),
                                      color: Colors.green[100],
                                    ),
                                    child: Center(
                                      child: TextField(
                                        keyboardType: TextInputType.number,
                                        onChanged: (value) {
                                          setState(() {
                                            _b1[col] = int.tryParse(value) ?? 0;
                                          });
                                        },
                                        decoration: const InputDecoration(
                                          border: OutlineInputBorder(),
                                          contentPadding: EdgeInsets.all(2),
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            ),
                            // b2 array inputs (blue) - with empty cells for a1/a2 alignment
                            Row(
                              children: [
                                // Empty cells to align with a1/a2 inputs
                                Container(
                                  width: cellSize * 2,
                                  height: cellSize,
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.grey),
                                    color: Colors.grey[100],
                                  ),
                                ),
                                // b2 array inputs
                                ...List.generate(widget.m, (col) {
                                  return Container(
                                    width: cellSize,
                                    height: cellSize,
                                    decoration: BoxDecoration(
                                      border: Border.all(color: Colors.grey),
                                      color: Colors.blue[100],
                                    ),
                                    child: Center(
                                      child: TextField(
                                        keyboardType: TextInputType.number,
                                        onChanged: (value) {
                                          setState(() {
                                            _b2[col] = int.tryParse(value) ?? 0;
                                          });
                                        },
                                        decoration: const InputDecoration(
                                          border: OutlineInputBorder(),
                                          contentPadding: EdgeInsets.all(2),
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ],
                        ),
                        // Grid rows with a1 and a2 array inputs on the left
                        ...List.generate(widget.n, (row) {
                          return Row(
                            children: [
                              // a1 and a2 array inputs (horizontal row)
                              Row(
                                children: [
                                  // a1 array input (green)
                                  Container(
                                    width: cellSize,
                                    height: cellSize,
                                    decoration: BoxDecoration(
                                      border: Border.all(color: Colors.grey),
                                      color: Colors.green[100],
                                    ),
                                    child: Center(
                                      child: TextField(
                                        keyboardType: TextInputType.number,
                                        onChanged: (value) {
                                          setState(() {
                                            _a1[row] = int.tryParse(value) ?? 0;
                                          });
                                        },
                                        decoration: const InputDecoration(
                                          border: OutlineInputBorder(),
                                          contentPadding: EdgeInsets.all(2),
                                        ),
                                      ),
                                    ),
                                  ),
                                  // a2 array input (blue)
                                  Container(
                                    width: cellSize,
                                    height: cellSize,
                                    decoration: BoxDecoration(
                                      border: Border.all(color: Colors.grey),
                                      color: Colors.blue[100],
                                    ),
                                    child: Center(
                                      child: TextField(
                                        keyboardType: TextInputType.number,
                                        onChanged: (value) {
                                          setState(() {
                                            _a2[row] = int.tryParse(value) ?? 0;
                                          });
                                        },
                                        decoration: const InputDecoration(
                                          border: OutlineInputBorder(),
                                          contentPadding: EdgeInsets.all(2),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              // Grid cells
                              Row(
                                children: [
                                  ...List.generate(widget.m, (col) {
                                    bool isBlocked = _blocked[row][col];
                                    bool isFixed = _fixedNumbers[row][col];

                                    return GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          if (_isBlockedMode) {
                                            if (!isFixed) {
                                              _blocked[row][col] = !_blocked[row][col];
                                            }
                                          } else {
                                            if (!isBlocked) {
                                              _fixedNumbers[row][col] = !_fixedNumbers[row][col];
                                            }
                                          }
                                        });
                                      },
                                      child: Container(
                                        width: cellSize,
                                        height: cellSize,
                                        decoration: BoxDecoration(
                                          border: Border.all(color: Colors.grey),
                                          color: isBlocked 
                                              ? Colors.grey 
                                              : isFixed 
                                                ? Colors.green[200] 
                                                : Colors.white,
                                        ),
                                        child: Center(
                                          child: isBlocked
                                            ? Text('*', style: TextStyle(fontSize: cellSize * 0.6, fontWeight: FontWeight.bold))
                                            : isFixed
                                              ? const Icon(Icons.lock, color: Colors.black, size: 16)
                                              : null,
                                        ),
                                      ),
                                    );
                                  }),
                                ],
                              ),
                            ],
                          );
                        }),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TwoColorPuzzleBarEditScreen(
                      n: widget.n,
                      m: widget.m,
                      blocked: _blocked,
                      fixedNumbers: _fixedNumbers,
                      a1: _a1,
                      a2: _a2,
                      b1: _b1,
                      b2: _b2,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
                textStyle: const TextStyle(fontSize: 18),
              ),
              child: const Text('下一步'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('返回'),
            ),
          ],
        ),
      ),
    );
  }
}

// 蓝绿双色型谜题条形编辑屏幕
class TwoColorPuzzleBarEditScreen extends StatefulWidget {
  final int n;
  final int m;
  final List<List<bool>> blocked;
  final List<List<bool>> fixedNumbers;
  final List<int> a1;
  final List<int> a2;
  final List<int> b1;
  final List<int> b2;

  const TwoColorPuzzleBarEditScreen({super.key, required this.n, required this.m, required this.blocked, required this.fixedNumbers, required this.a1, required this.a2, required this.b1, required this.b2});

  @override
  State<TwoColorPuzzleBarEditScreen> createState() => _TwoColorPuzzleBarEditScreenState();
}

class _TwoColorPuzzleBarEditScreenState extends State<TwoColorPuzzleBarEditScreen> {
  int _mGreen = 1;
  int _mBlue = 1;
  int _currentBar = 0;
  bool _isGreenBar = true;
  late List<List<List<bool>>> _greenBarGrids;
  late List<List<List<bool>>> _blueBarGrids;
  late List<List<List<int>>> _greenBars;
  late List<List<List<int>>> _blueBars;

  @override
  void initState() {
    super.initState();
    _greenBarGrids = List.generate(10, (_) => List.generate(widget.n, (_) => List.filled(widget.m, false)));
    _blueBarGrids = List.generate(10, (_) => List.generate(widget.n, (_) => List.filled(widget.m, false)));
    _greenBars = List.generate(10, (_) => []);
    _blueBars = List.generate(10, (_) => []);
  }

  void _updateBarPoints() {
    List<List<int>> points = [];
    bool firstPoint = true;
    int x0 = 0, y0 = 0;

    List<List<List<bool>>> currentBarGrids = _isGreenBar ? _greenBarGrids : _blueBarGrids;

    for (int i = 0; i < widget.n; i++) {
      for (int j = 0; j < widget.m; j++) {
        if (currentBarGrids[_currentBar][i][j]) {
          if (firstPoint) {
            x0 = i;
            y0 = j;
            points.add([0, 0]);
            firstPoint = false;
          } else {
            points.add([i - x0, j - y0]);
          }
        }
      }
    }

    if (_isGreenBar) {
      _greenBars[_currentBar] = points;
    } else {
      _blueBars[_currentBar] = points;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('蓝绿双色型谜题 - 编辑条形'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Bar type selection
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _isGreenBar = true;
                      _currentBar = 0;
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isGreenBar ? Colors.green : Colors.grey,
                  ),
                  child: const Text('绿色条形'),
                ),
                const SizedBox(width: 20),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _isGreenBar = false;
                      _currentBar = 0;
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: !_isGreenBar ? Colors.blue : Colors.grey,
                  ),
                  child: const Text('蓝色条形'),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Bar count and current bar
            Row(
              children: [
                Text('${_isGreenBar ? '绿色' : '蓝色'}条形数量: '),
                SizedBox(
                  width: 80,
                  child: TextField(
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      setState(() {
                        if (_isGreenBar) {
                          _mGreen = int.tryParse(value) ?? 1;
                        } else {
                          _mBlue = int.tryParse(value) ?? 1;
                        }
                        _currentBar = 0;
                      });
                    },
                    decoration: InputDecoration(
                      border: const OutlineInputBorder(),
                      labelText: 'm',
                      hintText: '${_isGreenBar ? _mGreen : _mBlue}',
                    ),
                  ),
                ),
                const SizedBox(width: 40),
                Text('当前条形: '),
                DropdownButton<int>(
                  value: _currentBar,
                  items: List.generate(_isGreenBar ? _mGreen : _mBlue, (index) => DropdownMenuItem(
                    value: index,
                    child: Text('${_isGreenBar ? '绿' : '蓝'}${index + 1}'),
                  )),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _currentBar = value;
                      });
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),

            Text(
              '点击选择${_isGreenBar ? '绿色' : '蓝色'}条形 ${_currentBar + 1} 的点',
              style: TextStyle(color: _isGreenBar ? Colors.green : Colors.blue),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  double cellSize = (constraints.maxWidth - (widget.m - 1) * 4) / widget.m;
                  if (cellSize > 60) cellSize = 60;
                  if (cellSize < 30) cellSize = 30;

                  return GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: widget.m,
                      mainAxisSpacing: 4,
                      crossAxisSpacing: 4,
                      childAspectRatio: 1,
                    ),
                    itemCount: widget.n * widget.m,
                    itemBuilder: (context, index) {
                      int row = index ~/ widget.m;
                      int col = index % widget.m;
                      bool isSelected = _isGreenBar 
                          ? _greenBarGrids[_currentBar][row][col] 
                          : _blueBarGrids[_currentBar][row][col];

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            if (_isGreenBar) {
                              _greenBarGrids[_currentBar][row][col] = !_greenBarGrids[_currentBar][row][col];
                            } else {
                              _blueBarGrids[_currentBar][row][col] = !_blueBarGrids[_currentBar][row][col];
                            }
                            _updateBarPoints();
                          });
                        },
                        child: Container(
                          width: cellSize,
                          height: cellSize,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            color: isSelected 
                              ? (_isGreenBar ? Colors.green : Colors.blue).withOpacity(0.7)
                              : Colors.white,
                          ),
                          child: Center(
                            child: isSelected
                              ? Text('${_isGreenBar ? '绿' : '蓝'}${_currentBar + 1}', 
                                  style: TextStyle(fontSize: cellSize * 0.4, fontWeight: FontWeight.bold, color: Colors.black))
                              : null,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                // 准备绿色和蓝色条形数据
                List<List<List<int>>> greenBarsData = [];
                for (int i = 0; i < _mGreen; i++) {
                  greenBarsData.add(_greenBars[i]);
                }

                List<List<List<int>>> blueBarsData = [];
                for (int i = 0; i < _mBlue; i++) {
                  blueBarsData.add(_blueBars[i]);
                }

                // Convert blocked grid to map
                List<List<String>> map = List.generate(widget.n, (row) {
                  return List.generate(widget.m, (col) {
                    if (widget.blocked[row][col]) {
                      return '*';
                    } else if (widget.fixedNumbers[row][col]) {
                      return 'F'; // Mark fixed number cells
                    } else {
                      return '.';
                    }
                  });
                });

                // Solve the puzzle
                TwoColorPuzzleSolver solver = TwoColorPuzzleSolver(
                  n: widget.n,
                  m: widget.m,
                  map: map,
                  a1: widget.a1,
                  a2: widget.a2,
                  b1: widget.b1,
                  b2: widget.b2,
                  greenBars: greenBarsData,
                  blueBars: blueBarsData,
                );
                List<List<String>> solution = solver.solve();
                
                if (solution.isNotEmpty) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => TwoColorPuzzleResultScreen(
                        result: solution,
                      ),
                    ),
                  );
                } else {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('无解'),
                      content: const Text('未找到该谜题的解。'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('确定'),
                        ),
                      ],
                    ),
                  );
                }
              },
              child: const Text('求解'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('返回'),
            ),
          ],
        ),
      ),
    );
  }
}

// 蓝绿双色型谜题结果屏幕
class TwoColorPuzzleResultScreen extends StatelessWidget {
  final List<List<String>> result;

  const TwoColorPuzzleResultScreen({super.key, required this.result});

  Color _getBarColor(String value) {
    if (value == '.' || value == '*' || value == 'F') return Colors.white;
    if (value.startsWith('G')) return Colors.green.withOpacity(0.7);
    if (value.startsWith('B')) return Colors.blue.withOpacity(0.7);
    return Colors.white;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('蓝绿双色型谜题 - 解决方案'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              '找到解决方案:',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  double cellSize = (constraints.maxWidth - (result[0].length - 1) * 4) / result[0].length;
                  if (cellSize > 60) cellSize = 60;
                  if (cellSize < 30) cellSize = 30;
                  
                  return GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: result[0].length,
                      mainAxisSpacing: 4,
                      crossAxisSpacing: 4,
                      childAspectRatio: 1,
                    ),
                    itemCount: result.length * result[0].length,
                    itemBuilder: (context, index) {
                      int row = index ~/ result[0].length;
                      int col = index % result[0].length;
                      String value = result[row][col];
                      return Container(
                        width: cellSize,
                        height: cellSize,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          color: value == 'F' ? Colors.green[200] : _getBarColor(value),
                        ),
                        child: Center(
                          child: value == 'F'
                            ? const Icon(Icons.lock, color: Colors.black)
                            : Text(
                                value,
                                style: TextStyle(
                                  fontSize: cellSize * 0.5,
                                  fontWeight: FontWeight.bold,
                                  color: value == '.' || value == '*' ? Colors.black : Colors.black,
                                ),
                              ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('返回'),
            ),
          ],
        ),
      ),
    );
  }
}
