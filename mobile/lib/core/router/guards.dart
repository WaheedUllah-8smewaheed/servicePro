import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/router/route_names.dart';

enum AuthStatus { initial, unauthenticated, authenticated }

class AuthState {
  const AuthState({
    this.status = AuthStatus.initial,
    this.role,
    this.userId,
    this.name,
    this.phone,
    this.needsOnboarding = false,
  });

  final AuthStatus status;
  final String? role; // 'customer' or 'worker'
  final int? userId;
  final String? name;
  final String? phone;
  final bool needsOnboarding;

  bool get isAuthenticated => status == AuthStatus.authenticated;
  bool get isCustomer => role == 'customer';
  bool get isWorker => role == 'worker';

  AuthState copyWith({
    AuthStatus? status,
    String? role,
    int? userId,
    String? name,
    String? phone,
    bool? needsOnboarding,
  }) {
    return AuthState(
      status: status ?? this.status,
      role: role ?? this.role,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      needsOnboarding: needsOnboarding ?? this.needsOnboarding,
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() => const AuthState();

  void setAuthenticated({
    required String role,
    required int userId,
    required String name,
    required String phone,
    bool needsOnboarding = false,
  }) {
    state = state.copyWith(
      status: AuthStatus.authenticated,
      role: role,
      userId: userId,
      name: name,
      phone: phone,
      needsOnboarding: needsOnboarding,
    );
  }

  void setUnauthenticated() {
    state = const AuthState(status: AuthStatus.unauthenticated);
  }
}

final authStateProvider =
    NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);

class AuthGuard {
  static String? redirect(
    BuildContext context,
    String location,
    AuthState authState,
  ) {
    final isAuthRoute = location.startsWith('/auth');
    final isDemoRoute = location == RouteNames.demo;

    if (isDemoRoute) {
      return null; // Always allow demo page access
    }

    if (authState.status == AuthStatus.initial) {
      return location == RouteNames.splash ? null : RouteNames.splash;
    }

    if (!authState.isAuthenticated) {
      return isAuthRoute ? null : RouteNames.authPhone;
    }

    // Authenticated but profile setup incomplete
    if (authState.needsOnboarding) {
      return location == RouteNames.authRegister
          ? null
          : RouteNames.authRegister;
    }

    // Authenticated & onboarded
    if (isAuthRoute || location == RouteNames.splash) {
      return authState.isWorker
          ? RouteNames.workerFeed
          : RouteNames.customerHome;
    }

    // Role safety guards
    final isWorkerOnlyRoute =
        location == '/worker' || location.startsWith('/worker/');
    final isCustomerOnlyRoute =
        location == '/customer' || location.startsWith('/customer/');

    if (authState.isCustomer && isWorkerOnlyRoute) {
      return RouteNames.customerHome;
    }
    if (authState.isWorker && isCustomerOnlyRoute) {
      return RouteNames.workerFeed;
    }

    return null;
  }
}
