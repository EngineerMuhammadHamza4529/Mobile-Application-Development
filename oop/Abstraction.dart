// Abstract class
abstract class Student {
  void study(); // abstract method
}

// Concrete class: School Student
class SchoolStudent extends Student {
  @override
  void study() {
    print('School student studies Math and Science.');
  }
}

// Concrete class: College Student
class CollegeStudent extends Student {
  @override
  void study() {
    print('College student studies Engineering subjects.');
  }
}

void main() {
  Student s1 = SchoolStudent();
  Student s2 = CollegeStudent();

  s1.study(); // School student studies Math and Science.
  s2.study(); // College student studies Engineering subjects.
}
