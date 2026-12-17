/// A discriminated union representing the outcome of an operation.
///
/// Use [FxResult.success] to wrap a successful value and [FxResult.failure]
/// to wrap an error. Pattern-match with [fold] or check [isSuccess]/[isFailure].
///
/// ```dart
/// final result = await ShareService.instance.shareText('hello');
/// result.fold(
///   onSuccess: (_) => print('shared'),
///   onFailure: (err, msg) => print('failed: $msg'),
/// );
/// ```
sealed class FxResult<T> {
  const FxResult();

  /// Creates a successful result wrapping [value].
  /// For void operations use `FxResult.success(null)` with `FxResult<void>`.
  const factory FxResult.success(T value) = FxSuccess<T>;

  /// Creates a failure result with an [error] and an optional [message].
  const factory FxResult.failure(Object error, [String? message]) = FxFailure<T>;

  /// Returns `true` if this is a [FxSuccess].
  bool get isSuccess => this is FxSuccess<T>;

  /// Returns `true` if this is a [FxFailure].
  bool get isFailure => this is FxFailure<T>;

  /// Returns the success value, or `null` if this is a failure.
  T? get valueOrNull => switch (this) {
        FxSuccess(:final value) => value,
        FxFailure() => null,
      };

  /// Returns the error, or `null` if this is a success.
  Object? get errorOrNull => switch (this) {
        FxSuccess() => null,
        FxFailure(:final error) => error,
      };

  /// Returns the error message, or `null` if this is a success.
  String? get messageOrNull => switch (this) {
        FxSuccess() => null,
        FxFailure(:final message) => message,
      };

  /// Returns [valueOrNull] if successful, otherwise [defaultValue].
  T getOrDefault(T defaultValue) => switch (this) {
        FxSuccess(:final value) => value,
        FxFailure() => defaultValue,
      };

  /// Calls [onSuccess] with the value on success, [onFailure] with the error
  /// on failure, and returns the result.
  R fold<R>({
    required R Function(T value) onSuccess,
    required R Function(Object error, String? message) onFailure,
  }) =>
      switch (this) {
        FxSuccess(:final value) => onSuccess(value),
        FxFailure(:final error, :final message) => onFailure(error, message),
      };
}

/// The success variant of [FxResult].
final class FxSuccess<T> extends FxResult<T> {
  const FxSuccess(this.value);
  final T value;

  @override
  String toString() => 'FxSuccess($value)';
}

/// The failure variant of [FxResult].
final class FxFailure<T> extends FxResult<T> {
  const FxFailure(this.error, [this.message]);
  final Object error;
  final String? message;

  @override
  String toString() => 'FxFailure($error${message != null ? ', $message' : ''})';
}
