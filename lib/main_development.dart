import 'package:multitec_app/bootstrap.dart';
import 'package:multitec_app/features/app/presentation/app.dart';

void main() {
  bootstrap(
    (router, demo, demoScenarios) =>
        App(router: router, demo: demo, demoScenarios: demoScenarios),
  );
}
