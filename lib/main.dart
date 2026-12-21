import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'src/app.dart';

void main() {
  runApp(
    ProviderScope(
      // Riverpod 3 retries failed providers automatically; disable it so
      // errors show immediately with our own Retry button.
      retry: (retryCount, error) => null,
      child: const App(),
    ),
  );
}