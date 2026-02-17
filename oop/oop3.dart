//Constructor:

class Car {
  String brand;

  Car(this.brand);

  void display()
  {
    print("This is my brand : ${brand}");
  }
}

void main()
{
  Car c = new Car("Toyota");
  c.display();

}