import 'package:multitec_app/bootstrap.dart';
import 'package:multitec_app/features/app/presentation/app.dart';

void main() {
  // To back one data source with its mock while developing, pass
  // `config: const AppConfig(mocks: {MockTarget.schedule})`; release builds
  // ignore it.
  bootstrap(() => const App());
}
