class Vehicle{
  
  void display()
  {
    print("This is Vehicle :");
  }
}

class Car extends Vehicle
{
  void display()
  {
    print("This is car : ");

    
  }
}

void main()
{
  
  Car v = Car();
  v.display();
 
}

