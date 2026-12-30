import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/router/guards.dart';
import 'package:mobile/core/router/route_names.dart';

void main() {
  testWidgets(
      'AuthGuard redirects according to auth status, onboarding, and role',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    final context = tester.element(find.byType(SizedBox));

    // Initial state -> stays on splash
    const initial = AuthState(status: AuthStatus.initial);
    expect(AuthGuard.redirect(context, RouteNames.customerHome, initial),
        RouteNames.splash);
    expect(AuthGuard.redirect(context, RouteNames.splash, initial), isNull);

    // Unauthenticated -> forced to email sign in
    const unauth = AuthState(status: AuthStatus.unauthenticated);
    expect(AuthGuard.redirect(context, RouteNames.customerHome, unauth),
        RouteNames.authLogin);
    expect(AuthGuard.redirect(context, RouteNames.authLogin, unauth), isNull);
    expect(AuthGuard.redirect(context, RouteNames.authPhone, unauth), isNull);

    // Authenticated but needs onboarding -> forced to /auth/register
    const onboarding = AuthState(
      status: AuthStatus.authenticated,
      role: 'customer',
      userId: 1,
      name: '',
      phone: '03001111111',
      needsOnboarding: true,
    );
    expect(AuthGuard.redirect(context, RouteNames.customerHome, onboarding),
        RouteNames.authRegister);
    expect(AuthGuard.redirect(context, RouteNames.authRegister, onboarding),
        isNull);

    // Authenticated customer -> blocks /worker/* and /auth/*
    const customer = AuthState(
      status: AuthStatus.authenticated,
      role: 'customer',
      userId: 1,
      name: 'Ali',
      phone: '03001111111',
      needsOnboarding: false,
    );
    expect(AuthGuard.redirect(context, RouteNames.authPhone, customer),
        RouteNames.customerHome);
    expect(AuthGuard.redirect(context, RouteNames.workerFeed, customer),
        RouteNames.customerHome);
    expect(
        AuthGuard.redirect(context, RouteNames.customerHome, customer), isNull);
    expect(AuthGuard.redirect(context, '/workers/2', customer), isNull);

    // Authenticated worker -> blocks /customer/* and /auth/*
    const worker = AuthState(
      status: AuthStatus.authenticated,
      role: 'worker',
      userId: 2,
      name: 'Tariq',
      phone: '03003333333',
      needsOnboarding: false,
    );
    expect(AuthGuard.redirect(context, RouteNames.authPhone, worker),
        RouteNames.workerFeed);
    expect(AuthGuard.redirect(context, RouteNames.customerHome, worker),
        RouteNames.workerFeed);
    expect(AuthGuard.redirect(context, RouteNames.workerFeed, worker), isNull);
  });
}
