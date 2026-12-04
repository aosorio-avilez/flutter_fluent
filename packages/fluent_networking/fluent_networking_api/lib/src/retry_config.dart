import 'package:equatable/equatable.dart';

/// Configuration for retrying a failed networking request.
class RetryConfig extends Equatable {
  /// Creates a [RetryConfig].
  const new({
    this.maxRetries = 3,
    this.retryInterval = const Duration(seconds: 2),
    this.exponentialBackoff = false,
    this.maxRetryInterval,
    this.useJitter = false,
    this.respectRetryAfter = true,
  });

  /// The maximum number of retry attempts. Defaults to `3`.
  final int maxRetries;

  /// Base interval between retry attempts. Defaults to `2` seconds.
  final Duration retryInterval;

  /// When `true`, doubles the delay on each attempt
  /// (`retryInterval * 2^(n-1)`).
  final bool exponentialBackoff;

  /// Optional upper bound for backoff delays.
  final Duration? maxRetryInterval;

  /// When `true`, adds randomized jitter to backoff delays to avoid thundering
  /// herds.
  final bool useJitter;

  /// When `true`, honors HTTP `429` `Retry-After` headers when present.
  final bool respectRetryAfter;

  @override
  List<Object?> get props => [
    maxRetries,
    retryInterval,
    exponentialBackoff,
    maxRetryInterval,
    useJitter,
    respectRetryAfter,
  ];
}
