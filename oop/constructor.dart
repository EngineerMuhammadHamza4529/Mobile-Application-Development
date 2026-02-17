// 2. Constructor
// Used to initialize objects.


class Car {
  String brand;

  Car(this.brand); // Constructor

  void display() {
    print('Brand: $brand');
  }
}

void main() {
  Car myCar = Car('Honda');
  myCar.display();
}
