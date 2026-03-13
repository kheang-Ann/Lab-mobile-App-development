import 'dart:math';

abstract class Shape {
  double area();
  void describe();
}

class Circle extends Shape {
  double radius;

  Circle(this.radius);

  @override
  double area() => pi * pow(radius, 2);

  @override
  void describe() => print(
    'Circle with radius is: $radius and area is: ${area().toStringAsFixed(2)}',
  );
}

class Rectangle extends Shape {
  double width;
  double height;

  Rectangle(this.width, this.height);

  @override
  double area() => width * height;

  @override
  void describe() => print(
    'Rectangle with width is: $width, height is: $height and area is: ${area().toStringAsFixed(2)}',
  );
}

class Triangle extends Shape {
  double base;
  double height;

  Triangle(this.base, this.height);

  @override
  double area() => 0.5 * base * height;

  @override
  void describe() => print(
    'Triangle with base is: $base, height is: $height and area is: ${area().toStringAsFixed(2)}',
  );
}

void main() {
  Circle circle = Circle(2);
  Rectangle rectangle = Rectangle(2.5, 2);
  Triangle triangle = Triangle(3, 8);

  circle.describe();
  rectangle.describe();
  triangle.describe();
}
