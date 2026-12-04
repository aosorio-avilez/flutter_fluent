import 'package:equatable/equatable.dart';

/// Categorizes the cause of an [HttpError].
enum HttpErrorType {
  /// Server responded with a non-2xx HTTP status code.
  badResponse,

  /// Timed out while establishing a connection.
  connectionTimeout,

  /// Timed out while sending request data.
  sendTimeout,

  /// Timed out while receiving response data.
  receiveTimeout,

  /// Underlying socket or network connectivity failure.
  connectionError,

  /// Request was cancelled via a `CancelToken`.
  cancel,

  /// TLS/SSL certificate validation failed.
  badCertificate,

  /// Any other unexpected error.
  unknown,
}

/// A sealed class representing the result of an operation
/// that can either succeed or fail.
sealed class ResponseResult<T> extends Equatable {
  /// Creates a [ResponseResult].
  const new();

  @override
  List<Object?> get props => [runtimeType];
}

/// Represents a successful result of an operation.
class Success<T> extends ResponseResult<T> {
  /// Creates a [Success] with the given [data].
  const new(this.data);

  /// The data returned by the successful operation.
  final T data;

  @override
  List<Object?> get props => [runtimeType, data];
}

/// Represents a failed result of an operation.
class Failure<T> extends ResponseResult<T> {
  /// Creates a [Failure] with the given [error].
  const new(this.error);

  /// The error information describing the failure.
  final HttpError error;

  @override
  List<Object?> get props => [runtimeType, error];
}

/// Represents an HTTP-related error that occurred during an operation.
class HttpError extends Equatable {
  /// Creates an [HttpError] with a required [message]
  /// and optional [code], [data], and [type].
  const new({
    required this.message,
    this.code,
    this.data,
    this.type = HttpErrorType.unknown,
  });

  /// An optional HTTP status code or a custom error code.
  final int? code;

  /// A descriptive message explaining the error.
  final String message;

  /// Optional additional data related to the error.
  final dynamic data;

  /// Categorized error type.
  final HttpErrorType type;

  @override
  List<Object?> get props => [code, message, data, type];
}

/// Functional helpers on [ResponseResult].
extension ResponseResultX<T> on ResponseResult<T> {
  /// Returns `true` if this result is a [Success].
  bool get isSuccess => this is Success<T>;

  /// Returns `true` if this result is a [Failure].
  bool get isFailure => this is Failure<T>;

  /// Returns the [Success.data] if successful, otherwise `null`.
  T? get dataOrNull => switch (this) {
    Success<T>(:final data) => data,
    Failure<T>() => null,
  };

  /// Returns the [Failure.error] if failed, otherwise `null`.
  HttpError? get errorOrNull => switch (this) {
    Success<T>() => null,
    Failure<T>(:final error) => error,
  };

  /// Pattern-matches on [Success] and [Failure] using named callbacks.
  R when<R>({
    required R Function(T data) success,
    required R Function(HttpError error) failure,
  }) => switch (this) {
    Success<T>(:final data) => success(data),
    Failure<T>(:final error) => failure(error),
  };

  /// Folds this result into a value of type [R].
  R fold<R>(
    R Function(HttpError error) onFailure,
    R Function(T data) onSuccess,
  ) => switch (this) {
    Success<T>(:final data) => onSuccess(data),
    Failure<T>(:final error) => onFailure(error),
  };

  /// Transforms [Success.data] with [transform] while preserving [Failure].
  ResponseResult<R> map<R>(R Function(T data) transform) => switch (this) {
    Success<T>(:final data) => Success<R>(transform(data)),
    Failure<T>(:final error) => Failure<R>(error),
  };
}
