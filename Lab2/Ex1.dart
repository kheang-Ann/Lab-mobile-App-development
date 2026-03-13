class Student {
  String name;
  double? gpa;
  int year;

  Student(this.name, this.gpa, this.year);

  Student.unknown() : name = 'unknown', year = 1;

  String status() {
    return 'GPA: ${gpa ?? 'NOt Available'}';
  }
}

void main() {
  Student stu1 = Student('Ann', 1.0, 6);
  Student stu2 = Student("Chhun", null, 3);
  Student stu3 = Student.unknown();

  print('${stu1.name} - ${stu1.status()} - ${stu1.year}');
  print('${stu2.name} - ${stu2.status()} - ${stu2.year}');
  print('${stu3.name} - ${stu3.status()} - ${stu3.year}');}
