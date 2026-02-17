// 4. Inheritance
// One class inherits from another.


class Animal {
  void sound() {
    print('Animal makes a sound');
  }
}

class Dog extends Animal {
  void bark() {
    print('Dog barks');
  }
}

void main() {
  Dog d = Dog();
  d.sound(); // inherited
  d.bark();  // own method
}
