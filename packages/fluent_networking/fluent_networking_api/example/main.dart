import 'package:fluent_networking_api/fluent_networking_api.dart';

void main() {
  const ResponseResult<int> ok = Success<int>(42);
  const ResponseResult<int> err = Failure<int>(
    HttpError(code: 404, message: 'Not found', type: HttpErrorType.badResponse),
  );

  final mapped = ok.map((value) => 'Answer: $value');
  final output = mapped.when(
    success: (data) => data,
    failure: (error) => '${error.type.name}: ${error.message}',
  );

  // Console output for standalone example script.
  // ignore: avoid_print
  print(output); // Answer: 42
  // Console output for standalone example script.
  // ignore: avoid_print
  print(err.errorOrNull?.type); // HttpErrorType.badResponse
}
