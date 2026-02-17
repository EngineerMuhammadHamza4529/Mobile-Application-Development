// void main()
// {
//   print("hello world");

// }

// void main() {
//   int num1 = 10;
//   int num2 = 40;
//   int sum = num1 + num2;

//   print('$sum');
// }


// void main(){
//   String FirstName = "Muhammad";
//   String LastName = "Hamza";

//   // print(value1);
//   //   print(value2);

//   print(FirstName + " " + LastName);
// }  


//  Quick user input version:

// import 'dart:io';

// void main() {
//   print('Enter a number one : ');
//   int number1 = int.parse(stdin.readLineSync()!);
  
//   print('Enter a number two : ');
//   int number2 = int.parse(stdin.readLineSync()!);
  
//   int sum = number1 + number2;

//   print("The sum of two number is :  $sum");


// }


// void main()
// {
//   int number = 30;

//   if(number < 20)
//   {
//     print("True");
//   }
//   else
//   {
//     print("Flase");
//   }
// }



// void main()
// {
//    int number = -10;
//    if(number > 0)
//     {
//       print("the number is positive : ");
//     }
//     else if(number == 0)
//     {
//       print("The number is zero : ");
//     }
//     else
//     {
//       print("The number is nagetive");
//     }
// }


//loops:

// void main()
// {
  
// int i = 1;
// while(i <= 5)
// {
//    print("heloo");
//    i++;
// }
// }

// void main()
// {
//   int i;
//   for(i = 1; i <= 5; i++)
//   {
//     print("Count $i");
//   }
// }


// void main()
// {
//     int i = 1;
// do{
//   print("Count $i");
//   i++;
// }
// while(i <= 5);
// }


//Functions in Dart:

// void abc() {
//   print('Hello This is a function!');
// }

// void main() {
//   abc(); // Call the function
// }


// void sleep() {  
//   print("You are sleeping");
// }

// void main() {
//   sleep();
// }


// void main()
// {
//    List fruits = ["Apple" , "Grapes" , "Orange" ];
//    print(fruits.elementAt(1));
// }


void main() {
  // List of numbers
  List<int> numbers = [10, 20, 30, 40];

  // Print all elements
  // By using for loop:
  
//  for (int i = 0; i < numbers.length; i++) {
//   print(numbers[i]);
// }


 // Print all elements
  // By using for in loop:
for (int item in numbers) {
  print(item);
}


}
