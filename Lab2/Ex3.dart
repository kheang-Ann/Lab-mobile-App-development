// Async function simulating a network delay 
Future<List<int>> fetchGrades() async {
  await Future.delayed(Duration(seconds: 2));
  return [85, 92, 78, 95, 88];
}

void main() async {
  print('Fetching grades...');
  
  // Wrapped in try/catch block 
  try {
    List<int> grades = await fetchGrades();
    
    // Calculate the average grade
    double average = grades.fold(0, (sum, grade) => sum + grade) / grades.length;
    
    print('Grades received: $grades');
    print('Average grade: $average');
  } catch (e) {
    print('An error occurred: $e');
  }
}