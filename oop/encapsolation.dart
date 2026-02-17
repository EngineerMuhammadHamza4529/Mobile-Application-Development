class Student {
  // Private data members
  String _name = '';
  int _age = 0;

  // Setter methods
  void setName(String name) {
    _name = name;
  }

  void setAge(int age) {
    if (age > 0) {
      _age = age;
    }
  }

  // Getter methods
  String getName() {
    return _name;
  }

  int getAge() {
    return _age;
  }
}

void main() {
  var s = Student();
  s.setName('Ali');
  s.setAge(20);

  print('Name: ${s.getName()}');
  print('Age: ${s.getAge()}');
}
