class student{
  int id = 101;
  String FirstName = "Azan";
  String LastName = "Ahmed";
  int Age = 20;
  String email = "abc@gmail.com";
  String password = "123456";
  String gender = "Male";

}

void main(){
  student std = new student();
  std.id =105;
  std.FirstName = "Waqar";
  std.LastName;
  std.Age;
  std.email;
  std.password;
  std.gender;

  print("id is : ${std.id}");
  print(std.FirstName);
  print(std.LastName);
  print(std.Age);
  print(std.email);
  print(std.password);
  print(std.gender);
}