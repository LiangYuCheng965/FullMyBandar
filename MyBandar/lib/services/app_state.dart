/// Global application state — tracks Firebase availability
class AppState {
  /// Whether Firebase is initialized and available
  static bool firebaseAvailable = false;

  /// Whether to use mock data (true when Firebase not configured)
  static bool get useMockData => !firebaseAvailable;
}
