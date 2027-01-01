import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../view_models/albums/write_text_view_model.dart';
import '../view_models/auth/session_notifier.dart';
import 'albums/album_form_view.dart';
import 'albums/album_members_view.dart';
import 'albums/album_view.dart';
import 'albums/choose_cover_view.dart';
import 'albums/invitation_view.dart';
import 'albums/invite_view.dart';
import 'albums/photo_view.dart';
import 'albums/upload_photos_view.dart';
import 'albums/write_text_route.dart';
import 'albums/write_text_view.dart';
import 'auth/change_password_view.dart';
import 'auth/check_email_view.dart';
import 'auth/forgot_password_view.dart';
import 'auth/login_view.dart';
import 'auth/profile_view.dart';
import 'auth/register_access_view.dart';
import 'auth/register_view.dart';
import 'auth/reset_password_view.dart';
import 'auth/splash_view.dart';
import 'auth/underage_view.dart';
import 'auth/verify_email_view.dart';
import 'home_view.dart';
import 'legal/privacy_policy_view.dart';
import 'memories/album_memories_view.dart';
import 'memories/generate_memory_view.dart';
import 'memories/memory_view.dart';
import 'not_found_view.dart';
import 'users/admin_accounts_view.dart';
import 'users/edit_profile_view.dart';

/// Rutas de la app (design.md §4). En inglés; las que abre el correo las fija
/// el backend (D65, D73).
abstract final class AppRoutes {
  static const splash = '/';
  static const login = '/login';
  static const register = '/register';
  static const registerAccess = '/register/access';
  static const registerUnderage = '/register/underage';
  static const checkEmail = '/check-email';
  static const verifyEmail = '/verify-email';
  static const forgotPassword = '/forgot-password';
  static const resetPassword = '/reset-password';
  static const privacy = '/privacy';
  static const invitation = '/invitations';
  static const home = '/home';
  static const profile = '/profile';
  static const changePassword = '/profile/password';
  static const editProfile = '/profile/edit';
  static const adminAccounts = '/profile/admin';
  static const newAlbum = '/albums/new';

  static String album(String id) => '/albums/$id';

  /// Los recuerdos del álbum, en su página (M1c).
  static String albumMemories(String id) => '/albums/$id/memories';
  static String editAlbum(String id) => '/albums/$id/edit';
  static String albumMembers(String id) => '/albums/$id/members';
  static String inviteToAlbum(String id) => '/albums/$id/members/invite';
  static String uploadPhotos(String id) => '/albums/$id/photos/new';
  static String albumPhoto(String id, String photoId) =>
      '/albums/$id/photos/$photoId';
  static String chooseCover(String id) => '/albums/$id/cover';
  static String newText(String id) => '/albums/$id/texts/new';
  static String editText(String id, String textId) =>
      '/albums/$id/texts/$textId/edit';
  static String photoText(String id, String photoId) =>
      '/albums/$id/photos/$photoId/text';
  static String newMemory(String id) => '/albums/$id/memories/new';
  static String memory(String id, String memoryId) =>
      '/albums/$id/memories/$memoryId';
}

/// Rutas que se ven sin sesión. Con sesión llevan a Inicio, salvo las de
/// [_linkPaths].
const _authPaths = {
  AppRoutes.login,
  AppRoutes.register,
  AppRoutes.registerAccess,
  AppRoutes.registerUnderage,
  AppRoutes.checkEmail,
  AppRoutes.verifyEmail,
  AppRoutes.forgotPassword,
  AppRoutes.resetPassword,
  AppRoutes.invitation,
};

/// Las abre el enlace de un correo: se ven con o sin sesión, para que el
/// enlace nunca se pierda (D80). Verificar no toca la sesión abierta, aunque
/// el enlace sea de otra cuenta; la contraseña nueva primero la cierra.
const _linkPaths = {
  AppRoutes.verifyEmail,
  AppRoutes.resetPassword,
  AppRoutes.invitation,
};

/// Se ven igual con o sin sesión y no redirigen nunca (HU-01 de
/// privacy-policy).
const _publicPaths = {AppRoutes.privacy};

bool _isAuthPath(String path) => _authPaths.contains(path);

bool _isPublicPath(String path) => _publicPaths.contains(path);

bool _isLinkPath(String path) => _linkPaths.contains(path);

/// A dónde llevar a la persona según su sesión, o null para dejarla donde
/// está. Sin sesión solo ve las rutas de auth; con sesión, esas llevan a
/// Inicio. Mientras se comprueba, espera en la carga y se recuerda el destino.
String? redirectFor(SessionStatus status, Uri location) {
  final path = location.path;

  if (status == SessionStatus.checking) {
    if (path == AppRoutes.splash) return null;
    // Solo la ruta y la consulta: en Android, el enlace del correo que abre la
    // app en frío llega completo (http://localhost:3000/verify-email?...), y
    // _sameSiteLocation descarta todo lo que traiga otro sitio (D65).
    final from = Uri(
      path: path,
      query: location.hasQuery ? location.query : null,
    );
    return Uri(
      path: AppRoutes.splash,
      queryParameters: {'from': from.toString()},
    ).toString();
  }

  if (path == AppRoutes.splash) {
    final from = _sameSiteLocation(location.queryParameters['from']);
    if (from != null && _isPublicPath(from.path)) return from.toString();
    return switch (status) {
      SessionStatus.signedIn
          when from != null &&
              (!_isAuthPath(from.path) || _isLinkPath(from.path)) =>
        from.toString(),
      SessionStatus.signedOut when from != null && _isAuthPath(from.path) =>
        from.toString(),
      SessionStatus.signedIn => AppRoutes.home,
      _ => AppRoutes.login,
    };
  }

  if (_isPublicPath(path)) return null;
  final isAuth = _isAuthPath(path);
  if (status == SessionStatus.signedIn && isAuth && !_isLinkPath(path)) {
    return _returnAfterLogin(location) ?? AppRoutes.home;
  }
  if (status == SessionStatus.signedOut && !isAuth) return AppRoutes.login;
  return null;
}

/// Al entrar desde `/login?from=…` se vuelve a donde se iba (una
/// invitación, design.md §10.4). Solo una ruta de esta app que no sea de
/// auth, salvo las que abre un correo.
String? _returnAfterLogin(Uri location) {
  if (location.path != AppRoutes.login) return null;
  final from = _sameSiteLocation(location.queryParameters['from']);
  if (from == null || (_isAuthPath(from.path) && !_isLinkPath(from.path))) {
    return null;
  }
  return from.toString();
}

/// La ruta de login que vuelve a [location] después de entrar.
String loginReturningTo(Uri location) => Uri(
  path: AppRoutes.login,
  queryParameters: {'from': location.toString()},
).toString();

/// Solo rutas de esta app: un `from` con otro sitio no se sigue, y uno que
/// vuelve a la carga tampoco (encadenarlos agotaría las redirecciones).
Uri? _sameSiteLocation(String? from) {
  final uri = from == null ? null : Uri.tryParse(from);
  if (uri == null || uri.hasScheme || uri.hasAuthority) return null;
  if (!uri.path.startsWith('/') || uri.path == AppRoutes.splash) return null;
  return uri;
}

final routerProvider = Provider<GoRouter>((ref) {
  // go_router vuelve a evaluar la redirección cuando esto cambia.
  final session = ValueNotifier(ref.read(sessionProvider));
  ref.listen(sessionProvider, (_, next) => session.value = next);

  final router = GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: session,
    redirect: (context, state) => redirectFor(session.value, state.uri),
    errorBuilder: (context, state) => const NotFoundView(),
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashView(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginView(),
      ),
      // Antes que /register: es otra pantalla, no una subruta. Al llegar aquí
      // se descarta el registro entero ("No guardamos los datos").
      GoRoute(
        path: AppRoutes.registerUnderage,
        builder: (context, state) => const UnderageView(),
      ),
      // El paso 2 es subruta del 1: atrás vuelve al paso 1 con lo escrito.
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterView(),
        routes: [
          GoRoute(
            path: 'access',
            builder: (context, state) => const RegisterAccessView(),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.checkEmail,
        builder: (context, state) => CheckEmailView(
          email: state.extra is String ? state.extra as String : null,
        ),
      ),
      GoRoute(
        path: AppRoutes.verifyEmail,
        builder: (context, state) =>
            VerifyEmailView(token: state.uri.queryParameters['token']),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordView(),
      ),
      GoRoute(
        path: AppRoutes.resetPassword,
        builder: (context, state) =>
            ResetPasswordView(token: state.uri.queryParameters['token']),
      ),
      GoRoute(
        path: AppRoutes.invitation,
        builder: (context, state) =>
            InvitationView(token: state.uri.queryParameters['token']),
      ),
      GoRoute(
        path: AppRoutes.privacy,
        builder: (context, state) => const PrivacyPolicyView(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeView(),
      ),
      // "new" antes que ":id", para no leerse como el id de un álbum.
      GoRoute(
        path: AppRoutes.newAlbum,
        builder: (context, state) => const AlbumFormView(),
      ),
      GoRoute(
        path: '/albums/:id',
        builder: (context, state) =>
            AlbumView(albumId: state.pathParameters['id']!),
        routes: [
          GoRoute(
            path: 'edit',
            builder: (context, state) =>
                AlbumFormView(albumId: state.pathParameters['id']),
          ),
          GoRoute(
            path: 'members',
            builder: (context, state) =>
                AlbumMembersView(albumId: state.pathParameters['id']!),
            routes: [
              GoRoute(
                path: 'invite',
                builder: (context, state) =>
                    InviteView(albumId: state.pathParameters['id']!),
              ),
            ],
          ),
          // "new" antes que ":photoId", para no leerse como el id de una foto.
          GoRoute(
            path: 'photos/new',
            builder: (context, state) =>
                UploadPhotosView(albumId: state.pathParameters['id']!),
          ),
          // Debajo de la página de recuerdos: atrás desde un recuerdo vuelve
          // a ella (M1c).
          GoRoute(
            path: 'memories',
            builder: (context, state) =>
                AlbumMemoriesView(albumId: state.pathParameters['id']!),
            routes: [
              // "new" antes que ":memoryId", como en las fotos.
              GoRoute(
                path: 'new',
                builder: (context, state) =>
                    GenerateMemoryView(albumId: state.pathParameters['id']!),
              ),
              GoRoute(
                path: ':memoryId',
                builder: (context, state) => MemoryView(
                  albumId: state.pathParameters['id']!,
                  memoryId: state.pathParameters['memoryId']!,
                ),
              ),
            ],
          ),
          GoRoute(
            path: 'cover',
            builder: (context, state) =>
                ChooseCoverView(albumId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: 'texts/new',
            builder: (context, state) => WriteTextView(
              target: NewStandaloneText(state.pathParameters['id']!),
            ),
          ),
          GoRoute(
            path: 'texts/:textId/edit',
            builder: (context, state) => EditTextRoute(
              albumId: state.pathParameters['id']!,
              textId: state.pathParameters['textId']!,
            ),
          ),
          GoRoute(
            path: 'photos/:photoId',
            builder: (context, state) => PhotoView(
              albumId: state.pathParameters['id']!,
              photoId: state.pathParameters['photoId']!,
            ),
            routes: [
              GoRoute(
                path: 'text',
                builder: (context, state) => PhotoTextRoute(
                  albumId: state.pathParameters['id']!,
                  photoId: state.pathParameters['photoId']!,
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.profile,
        builder: (context, state) => const ProfileView(),
        routes: [
          GoRoute(
            path: 'password',
            builder: (context, state) => const ChangePasswordView(),
          ),
          GoRoute(
            path: 'edit',
            builder: (context, state) => const EditProfileView(),
          ),
          GoRoute(
            path: 'admin',
            builder: (context, state) => const AdminAccountsView(),
          ),
        ],
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    session.dispose();
  });
  return router;
});
