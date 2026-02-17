// 1. Class and Object
// A class is a blueprint for creating objects.


// Example 1:
class Car {
  String brand = 'Toyota';

  void start() {
    print('$brand is starting...');
  }
}

void main() {
  Car myCar = Car(); // Creating an object
  myCar.start();
}


// Example 2:

// Class define karna
class Student {
  // Fields (properties)
  String name = '';
  int age = 0;

  // Method (function)
  void displayInfo() {
    print('Name: $name');
    print('Age: $age');
  }
}

// main function — yahan object banate hain
void main2() {
  // Object create karna
  Student s1 = Student();
  s1.name = 'Ali';
  s1.age = 20;

  // Method call
  s1.displayInfo();
}
