import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/network/session_events.dart';
import '../../data/models/auth_session.dart';
import '../../data/repositories/repository_providers.dart';
import '../../features/auth/auth_controller.dart';
import '../../features/auth/login_page.dart';
import '../../features/auth/register_page.dart';
import '../../features/contacts/add_friend_page.dart';
import '../../features/contacts/contacts_page.dart';
import '../../features/contacts/friend_requests_page.dart';
import '../../features/groups/create_group_page.dart';
import '../../features/groups/groups_page.dart';
import '../../features/home/conversation_list_page.dart';
import '../../features/home/widget_gallery_page.dart';
import '../../features/profile/edit_profile_page.dart';
import '../../features/profile/profile_page.dart';
import '../../features/settings/settings_page.dart';
import '../../features/splash/splash_page.dart';
import 'main_shell.dart';
import 'route_placeholders.dart';

class _AuthRefreshNotifier extends ChangeNotifier {
  void notify() => notifyListeners();
}

/// 全局路由表与登录守卫：未登录访问内页一律回登录页。
final Provider<GoRouter> routerProvider = Provider<GoRouter>((Ref ref) {
  final _AuthRefreshNotifier refresh = _AuthRefreshNotifier();
  ref.listen(authControllerProvider, (
    AsyncValue<AuthSession?>? previous,
    AsyncValue<AuthSession?> next,
  ) {
    refresh.notify();
  });

  // 任意请求返回 401 AUTH_INVALID：ApiClient 已清 Token，这里同步清登录态。
  final SessionEvents sessionEvents = ref.watch(sessionEventsProvider);
  final StreamSubscription<void> unauthorizedSubscription = sessionEvents
      .onUnauthorized
      .listen((_) {
        ref.read(authControllerProvider.notifier).expireSession();
      });

  final GoRouter router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (BuildContext context, GoRouterState state) {
      final AsyncValue<AuthSession?> auth = ref.read(authControllerProvider);
      final String location = state.matchedLocation;
      final bool atSplash = location == '/splash';
      final bool atAuth = location == '/login' || location == '/register';

      if (auth.isLoading) {
        return null;
      }
      final bool loggedIn = auth.value != null;
      if (!loggedIn) {
        return atAuth ? null : '/login';
      }
      return atAuth || atSplash ? '/home' : null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: '/splash',
        builder: (BuildContext context, GoRouterState state) =>
            const SplashPage(),
      ),
      GoRoute(
        path: '/login',
        builder: (BuildContext context, GoRouterState state) =>
            const LoginPage(),
      ),
      GoRoute(
        path: '/register',
        builder: (BuildContext context, GoRouterState state) =>
            const RegisterPage(),
      ),
      GoRoute(
        path: '/groups',
        builder: (BuildContext context, GoRouterState state) =>
            const GroupsPage(),
      ),
      GoRoute(
        path: '/groups/create',
        builder: (BuildContext context, GoRouterState state) =>
            const CreateGroupPage(),
      ),
      GoRoute(
        path: '/contacts/add',
        builder: (BuildContext context, GoRouterState state) =>
            const AddFriendPage(),
      ),
      GoRoute(
        path: '/contacts/requests',
        builder: (BuildContext context, GoRouterState state) =>
            const FriendRequestsPage(),
      ),
      GoRoute(
        path: '/chat/:convId',
        builder: (BuildContext context, GoRouterState state) =>
            ChatPlaceholderPage(
              conversationId: state.pathParameters['convId'] ?? '',
            ),
      ),
      GoRoute(
        path: '/search',
        builder: (BuildContext context, GoRouterState state) =>
            const SearchPlaceholderPage(),
      ),
      GoRoute(
        path: '/profile/edit',
        builder: (BuildContext context, GoRouterState state) =>
            const EditProfilePage(),
      ),
      GoRoute(
        path: '/settings',
        builder: (BuildContext context, GoRouterState state) =>
            const SettingsPage(),
      ),
      GoRoute(
        path: '/gallery',
        builder: (BuildContext context, GoRouterState state) =>
            const WidgetGalleryPage(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (
          BuildContext context,
          GoRouterState state,
          StatefulNavigationShell navigationShell,
        ) => MainShell(navigationShell: navigationShell),
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/home',
                builder: (BuildContext context, GoRouterState state) =>
                    const ConversationListPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/contacts',
                builder: (BuildContext context, GoRouterState state) =>
                    const ContactsPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/profile',
                builder: (BuildContext context, GoRouterState state) =>
                    const ProfilePage(),
              ),
            ],
          ),
        ],
      ),
    ],
  );

  ref.onDispose(() {
    unauthorizedSubscription.cancel();
    refresh.dispose();
    router.dispose();
  });
  return router;
});
