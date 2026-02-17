// void main() {
//   print('Hello, World!');
// }



// Accept user input and display it

// import 'dart:io';

// void main() {
//   print('Enter your name:');
//   String? name = stdin.readLineSync();
  
//   print('Hello, $name!');
// }


// Variables and Data Types in Dart

// void main() {
//   String name = 'Alice';
//   int age = 25;
//   double height = 5.6;
//   bool isStudent = true;

//   print('Name: $name');
//   print('Age: $age');
//   print('Height: $height');
//   print('Is Student: $isStudent');
// }


//  var and dynamic:

// var name = 'John';     // Dart knows it's a String
// dynamic anything = 10; // Can be any type and change later
// anything = 'Now a string';


//  Conditional Statements in Dart (if, else if, else)

// void main() {
//   int number = 10;

//   if (number > 0) {
//     print('The number is positive');
//   } else if (number == 0) {
//     print('The number is zero');
//   } else {
//     print('The number is negative');
//   }
// }


//  Quick user input version:

// import 'dart:io';

// void main() {
//   print('Enter a number:');
//   int number = int.parse(stdin.readLineSync()!);

//   if (number % 2 == 0) {
//     print('$number is even');
//   } else {
//     print('$number is odd');
//   }
// }



//For Loops:

// void main() {
//   for (int i = 1; i <= 5; i++) {
//     print('Count: $i');
//   }
// }

//While Loop:

// void main() {
//   int i = 1;
//   while (i <= 5) {
//     print('While Count: $i');
//     i++;
//   }
// }


//Do While Loops:

// void main() {
//   int i = 1;
//   do {
//     print('Do-While Count: $i');
//     i++;
//   } while (i <= 5);
// }


//Functions in Dart:

// void greet() {
//   print('Hello from a function!');
// }

// void main() {
//   greet(); // Call the function
// }


// Function with parameters:

// void greetUser(String name) {
//   print('Hello, $name!');
// }

// void main() {
//   greetUser('Alice');
// }



//Function that returns a value:

// int add(int a, int b) {
//   return a + b;
// }

// void main() {
//   int sum = add(5, 3);
//   print('Sum is $sum');
// }


//Arrow syntax for simple functions:

// int multiply(int a, int b) => a * b;


//Collections in Dart: Lists, Maps, and Sets:
//1. List — Ordered collection (like arrays):

// void main() {
//   List<String> fruits = ['Apple', 'Banana', 'Orange'];

//   // Access
//   print(fruits[0]); // Apple

//   // Add
//   fruits.add('Mango');

//   // Loop
//   for (var fruit in fruits) {
//     print(fruit);
//   }
// }


//2. Map — Key-value pairs (like dictionaries):
// void main() {
//   Map<String, int> scores = {
//     'Alice': 90,
//     'Bob': 85,
//     'Charlie': 88,
//   };

//   // Access
//   print(scores['Bob']); // 85

//   // Add/update
//   scores['David'] = 92;

//   // Loop
//   scores.forEach((key, value) {
//     print('$key scored $value');
//   });
// }


//3. Set — Collection of unique items (no duplicates)

// void main() {
//   Set<int> numbers = {1, 2, 3, 3, 4};
//   print(numbers); // {1, 2, 3, 4}
  
//   numbers.add(5);
//   print(numbers);
// }
