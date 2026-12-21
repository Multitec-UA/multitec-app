import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/ui/components/mt/mt_btn.dart';
import 'package:multitec_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:multitec_app/features/auth/domain/usecases/sign_in_with_google_usecase.dart';
import 'package:multitec_app/features/auth/presentation/cubits/sign_in_cubit.dart';
import 'package:multitec_app/features/auth/presentation/screens/sign_in_screen.dart';

import '../../../../helpers/pump_mt.dart';

class _Repo implements AuthRepository {
  _Repo(this.result);
  Result<Unit, Failure> result;
  int calls = 0;

  @override
  Future<Result<Unit, Failure>> signInWithGoogle() async {
    calls++;
    return result;
  }

  @override
  Future<Result<Unit, Failure>> signOut() async => const Success(unit);

  @override
  bool get isSignedIn => false;

  @override
  Stream<bool> signedInChanges() => const Stream.empty();

  @override
  Stream<String?> idTokenChanges() => const Stream.empty();

  @override
  Future<Result<String?, Failure>> idToken({bool forceRefresh = false}) async =>
      const Success(null);
}

void main() {
  late _Repo repo;

  setUp(() => repo = _Repo(const Success(unit)));

  // The sign-in route provides the cubit above the screen.
  Widget screen() => BlocProvider(
    create: (_) => SignInCubit(SignInWithGoogleUseCase(repo)),
    child: const SignInScreen(),
  );

  testWidgets('Spanish first: one Google button and the domain rule', (
    tester,
  ) async {
    await tester.pumpMt(screen());
    expect(find.text('Entra en Multitec'), findsOneWidget);
    expect(find.text('Continuar con Google'), findsOneWidget);
    expect(find.textContaining('@multitecua.com'), findsOneWidget);
    expect(find.byKey(const Key('sign-in-error')), findsNothing);
  });

  testWidgets('English when the phone is in English', (tester) async {
    await tester.pumpMt(screen(), locale: const Locale('en'));
    expect(find.text('Continue with Google'), findsOneWidget);
  });

  testWidgets('an account outside the domain is explained in place', (
    tester,
  ) async {
    repo.result = const Error(AppFailure(code: 'domain-not-allowed'));
    await tester.pumpMt(screen());
    await tester.tap(find.byKey(const Key('sign-in-google')));
    await tester.pumpAndSettle();
    expect(repo.calls, 1);
    expect(find.byKey(const Key('sign-in-error')), findsOneWidget);
    expect(find.textContaining('no es de Multitec'), findsOneWidget);
  });

  testWidgets('no network says so', (tester) async {
    repo.result = const Error(NetworkFailure(code: 'network_error'));
    await tester.pumpMt(screen());
    await tester.tap(find.byKey(const Key('sign-in-google')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Sin conexión'), findsOneWidget);
  });

  testWidgets('closing the Google sheet is not an error', (tester) async {
    repo.result = const Error(GenericFailure(code: 'sign_in_cancelled'));
    await tester.pumpMt(screen());
    await tester.tap(find.byKey(const Key('sign-in-google')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('sign-in-error')), findsNothing);
  });

  testWidgets('the help link explains the account and closes', (tester) async {
    await tester.pumpMt(screen());
    await tester.ensureVisible(find.text('¿Necesitas ayuda?'));
    await tester.tap(find.text('¿Necesitas ayuda?'));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
    expect(find.textContaining('direccion@multitecua.com'), findsOneWidget);
    expect(repo.calls, 0);

    await tester.tap(find.widgetWithText(MtBtn, 'Entendido'));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('dark theme renders', (tester) async {
    await tester.pumpMt(screen(), brightness: Brightness.dark);
    expect(find.text('Continuar con Google'), findsOneWidget);
  });
}
