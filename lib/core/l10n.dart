import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';
import 'errors/app_exception.dart';

export '../l10n/generated/app_localizations.dart';

/// App strings plus Material/Cupertino/widgets strings for every supported
/// locale (from the `material_ui` package, which replaced the framework's
/// built-in Material library).
final List<LocalizationsDelegate<dynamic>> appLocalizationsDelegates = [
  AppLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
];

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// User-facing, localised explanation of an error.
String errorMessage(AppLocalizations l, Object error) {
  final e = AppException.from(error);
  return switch (e.kind) {
    AppErrorKind.network => l.errorNetwork,
    AppErrorKind.timeout => l.errorTimeout,
    AppErrorKind.unauthorized => l.errorUnauthorized,
    AppErrorKind.forbidden => l.errorForbidden,
    AppErrorKind.notFound => l.errorNotFound,
    AppErrorKind.validation =>
      e.message?.isNotEmpty ?? false ? l.errorValidation(e.message!) : l.errorValidationGeneric,
    AppErrorKind.unsupportedServer =>
      e.message?.isNotEmpty ?? false ? l.errorUnsupportedServer(e.message!) : l.errorUnsupportedServerGeneric,
    AppErrorKind.certificate => l.errorCertificate,
    AppErrorKind.clientCertificate =>
      e.message?.isNotEmpty ?? false ? l.errorClientCertificateDetails(e.message!) : l.errorClientCertificate,
    AppErrorKind.caCertificate => l.errorCaCertificate,
    AppErrorKind.server => l.errorServer(e.statusCode?.toString() ?? '?'),
    AppErrorKind.local => l.errorLocal,
    AppErrorKind.cancelled => l.errorCancelled,
    AppErrorKind.unknown => l.errorUnknown,
  };
}
