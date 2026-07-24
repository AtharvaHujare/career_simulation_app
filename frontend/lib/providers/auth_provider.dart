import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

final apiServiceProvider = Provider<ApiService>((ref) => ApiService());
final storageServiceProvider = Provider<StorageService>((ref) => StorageService());

class AuthState {
  final bool isLoading;
  final bool isAuthenticated;
  final Map<String, dynamic>? profile;
  final String? error;

  AuthState({this.isLoading = false, this.isAuthenticated = false, this.profile, this.error});

  AuthState copyWith({bool? isLoading, bool? isAuthenticated, Map<String, dynamic>? profile, String? error}) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      profile: profile ?? this.profile,
      error: error ?? this.error,
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  late ApiService _api;
  late StorageService _storage;

  @override
  AuthState build() {
    _api = ref.watch(apiServiceProvider);
    _storage = ref.watch(storageServiceProvider);
    
    // We can't do async operations directly in build that don't return Future for a standard Notifier.
    // Instead we return the initial state, and call checkAuth asynchronously.
    Future.microtask(() => checkAuth());
    return AuthState();
  }

  Future<void> checkAuth() async {
    final token = _storage.getToken();
    if (token != null) {
      try {
        final profile = await _api.getProfile();
        state = state.copyWith(isAuthenticated: true, profile: profile);
      } catch (_) {
        await _storage.clearAuth();
        state = state.copyWith(isAuthenticated: false);
      }
    }
  }

  Future<void> login(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _api.login(email, password);
      final profile = await _api.getProfile();
      state = state.copyWith(isLoading: false, isAuthenticated: true, profile: profile);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  Future<void> register(String name, String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _api.register(name, email, password);
      final profile = await _api.getProfile();
      state = state.copyWith(isLoading: false, isAuthenticated: true, profile: profile);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  Future<void> updateProfile(Map<String, dynamic> data) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final updatedProfile = await _api.updateProfile(data);
      state = state.copyWith(isLoading: false, profile: updatedProfile);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> logout() async {
    await _storage.clearAuth();
    state = AuthState();
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(() {
  return AuthNotifier();
});
