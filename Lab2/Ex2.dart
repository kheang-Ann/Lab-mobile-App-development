import 'dart:math';

// Function using arrow syntax to return the required Map
Map<String, int> analyzeNumbers(List<int> numbers) => {
  'sum': numbers.fold(0, (prev, curr) => prev + curr),
  'min': numbers.reduce(min),
  'max': numbers.reduce(max),
};

void main() {
  List<int> myNumbers = [10, 5, 20, 15, 8];
  print(analyzeNumbers(myNumbers));
}
