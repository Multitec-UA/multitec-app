import 'package:multitec_app/bootstrap.dart';
import 'package:multitec_app/features/app/presentation/app.dart';

/// The web build at app.multitecua.com, behind Google IAP. Build with
/// `flutter build web --release -t lib/main_web.dart --dart-define=MT_WEB_IAP=true`
/// (the root Dockerfile does): same-origin `/api`, no Firebase, no sign-in
/// screen, sign out through IAP.
void main() {
  bootstrap(() => const App());
}
