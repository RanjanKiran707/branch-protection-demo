import 'package:branch_protection_demo/branch_protection_demo.dart';
import 'package:test/test.dart';

void main() {
  group('add', () {
    test('adds positive numbers', () {
      expect(add(2, 3), 5);
    });

    test('adds negative numbers', () {
      expect(add(-2, -3), -5);
    });
  });

  group('subtract', () {
    test('subtracts smaller from larger', () {
      expect(subtract(9, 4), 5);
    });

    test('can return a negative result', () {
      expect(subtract(4, 9), -5);
    });
  });

  group('multiply', () {
    test('multiplies positive numbers', () {
      expect(multiply(6, 7), 42);
    });

    test('multiplying by zero is zero', () {
      expect(multiply(123, 0), 0);
    });
  });

  group('divide', () {
    test('divides evenly', () {
      expect(divide(9, 3), 3.0);
    });

    test('returns a fractional result', () {
      expect(divide(5, 2), 2.5);
    });

    test('throws on division by zero', () {
      expect(() => divide(1, 0), throwsArgumentError);
    });
  });
}
