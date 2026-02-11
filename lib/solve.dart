// 普通类型谜题求解算法
class NormalPuzzleSolver {
  late int n;
  late int m;
  late List<List<String>> map;
  late List<int> a;
  late List<int> b;
  late List<List<List<int>>> bars;
  late List<List<String>> solution;
  bool found = false;

  NormalPuzzleSolver({
    required this.n,
    required this.m,
    required this.map,
    required this.a,
    required this.b,
    required this.bars,
  });

  void roll_90(int x0, int y0, List<int> point) {
    int x = point[0];
    int y = point[1];
    int new_x = -(y - y0) + x0;
    int new_y = (x - x0) + y0;
    point[0] = new_x;
    point[1] = new_y;
  }

  int get_sum_a(int row) {
    int res = 0;
    for (int i = 0; i < n; i++) {
      String cell = map[row][i];
      if ((cell.codeUnitAt(0) >= '1'.codeUnitAt(0) && cell.codeUnitAt(0) <= '9'.codeUnitAt(0)) || cell == 'F') {
        res++;
      }
    }
    return res;
  }

  int get_sum_b(int col) {
    int res = 0;
    for (int i = 0; i < n; i++) {
      String cell = map[i][col];
      if ((cell.codeUnitAt(0) >= '1'.codeUnitAt(0) && cell.codeUnitAt(0) <= '9'.codeUnitAt(0)) || cell == 'F') {
        res++;
      }
    }
    return res;
  }

  bool check_ans() {
    for (int i = 0; i < n; i++) {
      if (get_sum_a(i) != a[i]) {
        return false;
      }
    }
    for (int i = 0; i < n; i++) {
      if (get_sum_b(i) != b[i]) {
        return false;
      }
    }
    return true;
  }

  void dfs(int x, int y, int cur) {
    if (found) return;
    
    if (cur > m) {
      if (check_ans()) {
        // Copy solution
        solution = List.generate(n, (row) => List.from(map[row]));
        found = true;
      }
      return;
    }

    if (x >= n) {
      return;
    }

    if (y >= n) {
      dfs(x + 1, 0, cur);
      return;
    }

    if (map[x][y] != '.') {
      dfs(x, y + 1, cur);
      return;
    }

    // Try to place current bar at (x, y)
    List<List<int>> bar = [];
    for (var point in bars[cur - 1]) {
      bar.add([point[0], point[1]]);
    }

    for (int rot = 0; rot < 4; rot++) {
      // Create rotated bar
      List<List<int>> rotated_bar = [];
      for (var point in bar) {
        rotated_bar.add([point[0], point[1]]);
      }

      // Rotate rot times
      for (int r = 0; r < rot; r++) {
        int x0 = rotated_bar[0][0];
        int y0 = rotated_bar[0][1];
        for (int j = 1; j < rotated_bar.length; j++) {
          roll_90(x0, y0, rotated_bar[j]);
        }
      }

      // Check if all points can be placed
      bool can_place = true;
      for (var point in rotated_bar) {
        int nx = x + point[0];
        int ny = y + point[1];
        
        if (nx < 0 || nx >= n || ny < 0 || ny >= n) {
          can_place = false;
          break;
        }
        if (map[nx][ny] != '.') {
          can_place = false;
          break;
        }
        if (get_sum_a(nx) + 1 > a[nx]) {
          can_place = false;
          break;
        }
        if (get_sum_b(ny) + 1 > b[ny]) {
          can_place = false;
          break;
        }
      }

      if (can_place) {
        // Place bar
        List<List<String>> original_map = [];
        for (var row in map) {
          original_map.add(List.from(row));
        }

        for (var point in rotated_bar) {
          int nx = x + point[0];
          int ny = y + point[1];
          map[nx][ny] = cur.toString();
        }

        // Recursively place next bar
        dfs(0, 0, cur + 1);

        if (found) return;

        // Backtrack
        map = original_map;
      }
    }

    // Try not placing current bar at (x, y)
    dfs(x, y + 1, cur);
  }

  List<List<String>> solve() {
    found = false;
    solution = [];
    dfs(0, 0, 1);
    return solution;
  }
}

// 蓝绿双色型谜题求解算法
class TwoColorPuzzleSolver {
  late int n;
  late int m;
  late List<List<String>> map;
  late List<int> a1; // 绿色条形的行约束
  late List<int> a2; // 蓝色条形的行约束
  late List<int> b1; // 绿色条形的列约束
  late List<int> b2; // 蓝色条形的列约束
  late List<List<List<int>>> greenBars;
  late List<List<List<int>>> blueBars;
  late List<List<String>> solution;
  bool found = false;
  
  TwoColorPuzzleSolver({
    required this.n,
    required this.m,
    required this.map,
    required this.a1,
    required this.a2,
    required this.b1,
    required this.b2,
    required this.greenBars,
    required this.blueBars,
  });

  void roll_90(int x0, int y0, List<int> point) {
    int x = point[0];
    int y = point[1];
    int new_x = -(y - y0) + x0;
    int new_y = (x - x0) + y0;
    point[0] = new_x;
    point[1] = new_y;
  }

  int get_sum_a1(int row) {
    int res = 0;
    for (int i = 0; i < m; i++) {
      String cell = map[row][i];
      if (cell.startsWith('G') || cell == 'F') {
        res++;
      }
    }
    return res;
  }

  int get_sum_a2(int row) {
    int res = 0;
    for (int i = 0; i < m; i++) {
      String cell = map[row][i];
      if (cell.startsWith('B') || cell == 'F') {
        res++;
      }
    }
    return res;
  }

  int get_sum_b1(int col) {
    int res = 0;
    for (int i = 0; i < n; i++) {
      String cell = map[i][col];
      if (cell.startsWith('G') || cell == 'F') {
        res++;
      }
    }
    return res;
  }

  int get_sum_b2(int col) {
    int res = 0;
    for (int i = 0; i < n; i++) {
      String cell = map[i][col];
      if (cell.startsWith('B') || cell == 'F') {
        res++;
      }
    }
    return res;
  }

  bool check_ans() {
    for (int i = 0; i < n; i++) {
      if (get_sum_a1(i) != a1[i]) {
        return false;
      }
      if (get_sum_a2(i) != a2[i]) {
        return false;
      }
    }
    for (int i = 0; i < m; i++) {
      if (get_sum_b1(i) != b1[i]) {
        return false;
      }
      if (get_sum_b2(i) != b2[i]) {
        return false;
      }
    }
    return true;
  }

  void dfs(int x, int y, int curGreen, int curBlue) {
    if (found) return;
    
    if (curGreen > greenBars.length && curBlue > blueBars.length) {
      if (check_ans()) {
        // Copy solution
        solution = List.generate(n, (row) => List.from(map[row]));
        found = true;
      }
      return;
    }

    if (x >= n) {
      return;
    }

    if (y >= m) {
      dfs(x + 1, 0, curGreen, curBlue);
      return;
    }

    if (map[x][y] != '.') {
      dfs(x, y + 1, curGreen, curBlue);
      return;
    }

    // Try to place green bar if available
    if (curGreen <= greenBars.length) {
      List<List<int>> bar = [];
      for (var point in greenBars[curGreen - 1]) {
        bar.add([point[0], point[1]]);
      }

      for (int rot = 0; rot < 4; rot++) {
        // Create rotated bar
        List<List<int>> rotated_bar = [];
        for (var point in bar) {
          rotated_bar.add([point[0], point[1]]);
        }

        // Rotate rot times
        for (int r = 0; r < rot; r++) {
          int x0 = rotated_bar[0][0];
          int y0 = rotated_bar[0][1];
          for (int j = 1; j < rotated_bar.length; j++) {
            roll_90(x0, y0, rotated_bar[j]);
          }
        }

        // Check if all points can be placed
        bool can_place = true;
        for (var point in rotated_bar) {
          int nx = x + point[0];
          int ny = y + point[1];
          
          if (nx < 0 || nx >= n || ny < 0 || ny >= m) {
            can_place = false;
            break;
          }
          if (map[nx][ny] != '.') {
            can_place = false;
            break;
          }
          if (get_sum_a1(nx) + 1 > a1[nx]) {
            can_place = false;
            break;
          }
          if (get_sum_b1(ny) + 1 > b1[ny]) {
            can_place = false;
            break;
          }
        }

        if (can_place) {
          // Place bar
          List<List<String>> original_map = [];
          for (var row in map) {
            original_map.add(List.from(row));
          }

          for (var point in rotated_bar) {
            int nx = x + point[0];
            int ny = y + point[1];
            map[nx][ny] = 'G$curGreen';
          }

          // Recursively place next bar
          dfs(0, 0, curGreen + 1, curBlue);

          if (found) return;

          // Backtrack
          map = original_map;
        }
      }
    }

    // Try to place blue bar if available
    if (curBlue <= blueBars.length) {
      List<List<int>> bar = [];
      for (var point in blueBars[curBlue - 1]) {
        bar.add([point[0], point[1]]);
      }

      for (int rot = 0; rot < 4; rot++) {
        // Create rotated bar
        List<List<int>> rotated_bar = [];
        for (var point in bar) {
          rotated_bar.add([point[0], point[1]]);
        }

        // Rotate rot times
        for (int r = 0; r < rot; r++) {
          int x0 = rotated_bar[0][0];
          int y0 = rotated_bar[0][1];
          for (int j = 1; j < rotated_bar.length; j++) {
            roll_90(x0, y0, rotated_bar[j]);
          }
        }

        // Check if all points can be placed
        bool can_place = true;
        for (var point in rotated_bar) {
          int nx = x + point[0];
          int ny = y + point[1];
          
          if (nx < 0 || nx >= n || ny < 0 || ny >= m) {
            can_place = false;
            break;
          }
          if (map[nx][ny] != '.') {
            can_place = false;
            break;
          }
          if (get_sum_a2(nx) + 1 > a2[nx]) {
            can_place = false;
            break;
          }
          if (get_sum_b2(ny) + 1 > b2[ny]) {
            can_place = false;
            break;
          }
        }

        if (can_place) {
          // Place bar
          List<List<String>> original_map = [];
          for (var row in map) {
            original_map.add(List.from(row));
          }

          for (var point in rotated_bar) {
            int nx = x + point[0];
            int ny = y + point[1];
            map[nx][ny] = 'B$curBlue';
          }

          // Recursively place next bar
          dfs(0, 0, curGreen, curBlue + 1);

          if (found) return;

          // Backtrack
          map = original_map;
        }
      }
    }

    // Try not placing any bar at (x, y)
    dfs(x, y + 1, curGreen, curBlue);
  }

  List<List<String>> solve() {
    found = false;
    solution = [];
    dfs(0, 0, 1, 1);
    return solution;
  }
}
