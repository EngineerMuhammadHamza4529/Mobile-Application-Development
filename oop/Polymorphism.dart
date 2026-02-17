// 5. Polymorphism
// Same method behaves differently based on object type.

class Animal {
  void makeSound() {
    print('Animal sound');
  }
}

class Cat extends Animal {
  @override
  void makeSound() {
    print('Meow');
  }
}

void main() {
  Animal a = Cat();
  a.makeSound(); // Meow
}