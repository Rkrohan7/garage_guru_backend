import 'package:flutter/foundation.dart';

/// Base class for all ViewModels in the application.
/// Provides common functionality for state management.
abstract class BaseViewModel extends ChangeNotifier {
  bool _isLoading = false;
  bool _isDisposed = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasError => _error != null;

  /// Sets the loading state and notifies listeners
  void setLoading(bool value) {
    if (_isDisposed) return;
    _isLoading = value;
    notifyListeners();
  }

  /// Sets an error message and notifies listeners
  void setError(String? message) {
    if (_isDisposed) return;
    _error = message;
    notifyListeners();
  }

  /// Clears the error and notifies listeners
  void clearError() {
    if (_isDisposed) return;
    _error = null;
    notifyListeners();
  }

  /// Safe notify listeners that checks if disposed
  @override
  void notifyListeners() {
    if (!_isDisposed) {
      super.notifyListeners();
    }
  }

  /// Called when the view is initialized
  Future<void> init() async {}

  /// Called when the view is refreshed
  Future<void> refresh() async {}

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  /// Execute an async operation with loading state management
  Future<T?> runBusyFuture<T>(Future<T> Function() operation) async {
    try {
      setLoading(true);
      clearError();
      final result = await operation();
      return result;
    } catch (e) {
      setError(e.toString());
      return null;
    } finally {
      setLoading(false);
    }
  }
}
