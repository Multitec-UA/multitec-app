import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/ui/components/mt/mt_btn.dart';
import 'package:multitec_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:multitec_app/features/auth/domain/usecases/sign_out_usecase.dart';
import 'package:multitec_app/features/me/presentation/widgets/sign_out_flow.dart';

import '../../../../helpers/pump_mt.dart';

class _Repo implements AuthRepository {
  int signOuts = 0;

  @override
  Future<Result<Unit, Failure>> signInWithGoogle() async => const Success(unit);

  @override
  Future<Result<Unit, Failure>> signOut() async {
    signOuts++;
    return const Success(unit);
  }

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

  setUp(() => repo = _Repo());

  Future<void> open(WidgetTester tester) async {
    await tester.pumpMt(
      Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => confirmSignOut(context, SignOutUseCase(repo)),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('asks first, with a destructive confirm', (tester) async {
    await open(tester);
    expect(find.text('¿Estás seguro de que quieres cerrar sesión?'), findsOne);
    expect(repo.signOuts, 0);
    final confirm = tester.widget<MtBtn>(
      find.widgetWithText(MtBtn, 'Cerrar sesión'),
    );
    expect(confirm.kind, MtBtnKind.danger);
  });

  testWidgets('confirming signs out once and closes the dialog', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.widgetWithText(MtBtn, 'Cerrar sesión'));
    await tester.pumpAndSettle();
    expect(repo.signOuts, 1);
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('cancelling keeps the session', (tester) async {
    await open(tester);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(repo.signOuts, 0);
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('closing on the scrim keeps the session', (tester) async {
    await open(tester);
    await tester.tapAt(const Offset(8, 8));
    await tester.pumpAndSettle();
    expect(repo.signOuts, 0);
    expect(find.byType(Dialog), findsNothing);
  });
}
