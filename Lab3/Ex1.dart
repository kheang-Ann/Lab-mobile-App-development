Map<String, int> classifyScores(List<int> scores) {
  Map<String, int> gradeCounts = {
    'A': 0,
    'B': 0,
    'C': 0,
    'D': 0,
    'F': 0
  };

  for (var score in scores) {
    String grade = switch (score) {
      >= 90 && <= 100 => 'A',
      >= 80 && < 90 => 'B',
      >= 70 && < 80 => 'C',
      >= 60 && < 70 => 'D',
      _ =>  'F',
    };
    gradeCounts[grade] = (gradeCounts[grade] ?? 0) + 1;
  }
 
  return gradeCounts;
}

void main() {
  List<int> testscore = [95, 85, 76, 65, 54, 89, 92, 73, 68, 59, 90];
  var result = classifyScores(testscore);
  print('Grade distribution: $result');
}
