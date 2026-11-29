/// A single-sign-on provider (OpenID Connect, SAML, OAuth …) configured on a
/// Paperless-ngx server through django-allauth.
class SsoProvider {
  const SsoProvider({required this.type, required this.id, required this.name});

  /// allauth provider type, e.g. `oidc`, `github`, `google`.
  final String type;

  /// Provider id (`dex` in `/accounts/oidc/dex/login/`).
  final String id;

  /// Label shown on the server's login page.
  final String name;

  /// Path of the provider's login endpoint relative to the server root.
  String get loginPath => '/accounts/$type/$id/login/';

  @override
  bool operator ==(Object other) => other is SsoProvider && other.type == type && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(type, id, name);

  @override
  String toString() => 'SsoProvider($type/$id "$name")';
}

/// What the server offers on its login page.
class LoginOptions {
  const LoginOptions({this.ssoProviders = const [], this.passwordLoginEnabled = true});

  final List<SsoProvider> ssoProviders;

  /// False when the server disables regular login
  /// (`PAPERLESS_DISABLE_REGULAR_LOGIN`) and only SSO works.
  final bool passwordLoginEnabled;

  bool get hasSso => ssoProviders.isNotEmpty;
}
