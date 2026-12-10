/// Tiny, well-tested helpers used to demonstrate CI-gated merges.
///
/// Everything here exists so the test suite has something meaningful to
/// assert against: a feature branch that breaks a function will break a test,
/// which in turn blocks the pull request.
library;

/// Adds [a] and [b].
int add(int a, int b) => a + b;

/// Subtracts [b] from [a].
int subtract(int a, int b) => a - b;

/// Multiplies [a] by [b].
int multiply(int a, int b) => a * b;

/// Divides [a] by [b].
///
/// Throws an [ArgumentError] when [b] is zero.
double divide(int a, int b) {
  if (b == 0) {
    throw ArgumentError.value(b, 'b', 'Cannot divide by zero');
  }
  return a / b;
}
