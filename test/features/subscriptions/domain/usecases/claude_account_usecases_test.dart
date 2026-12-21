import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';
import 'package:multitec_app/features/subscriptions/domain/repositories/subscriptions_repository.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/add_claude_account_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/cancel_claude_account_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/open_claude_account_portal_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/resume_claude_account_usecase.dart';

class _Repo extends Mock implements SubscriptionsRepository {}

void main() {
  late _Repo repo;
  final page = Uri.parse('https://billing.stripe.com/p/session/x');
  const failure = NetworkFailure();

  setUp(() => repo = _Repo());

  group('AddClaudeAccountUseCase', () {
    test('asks the repository for the checkout of that tier', () async {
      when(
        () => repo.addClaudeAccount(ClaudeTier.premium),
      ).thenAnswer((_) async => Success(page));
      final r = await AddClaudeAccountUseCase(repo)(ClaudeTier.premium);
      expect(r.tryGetSuccess(), page);
      verify(() => repo.addClaudeAccount(ClaudeTier.premium)).called(1);
    });

    test('passes a failure through', () async {
      when(
        () => repo.addClaudeAccount(ClaudeTier.standard),
      ).thenAnswer((_) async => const Error(failure));
      final r = await AddClaudeAccountUseCase(repo)(ClaudeTier.standard);
      expect(r.tryGetError(), failure);
    });
  });

  group('CancelClaudeAccountUseCase', () {
    test('cancels only the given account', () async {
      when(
        () => repo.cancelClaudeAccount('sub_A1'),
      ).thenAnswer((_) async => const Success(null));
      final r = await CancelClaudeAccountUseCase(repo)('sub_A1');
      expect(r.isSuccess(), isTrue);
      expect(r.tryGetSuccess(), isNull);
      verify(() => repo.cancelClaudeAccount('sub_A1')).called(1);
    });

    test('hands back the Stripe page when it must finish there', () async {
      when(
        () => repo.cancelClaudeAccount('sub_A1'),
      ).thenAnswer((_) async => Success(page));
      final r = await CancelClaudeAccountUseCase(repo)('sub_A1');
      expect(r.tryGetSuccess(), page);
    });
  });

  group('ResumeClaudeAccountUseCase', () {
    test('resumes only the given account', () async {
      when(
        () => repo.resumeClaudeAccount('sub_A1'),
      ).thenAnswer((_) async => const Success(null));
      final r = await ResumeClaudeAccountUseCase(repo)('sub_A1');
      expect(r.isSuccess(), isTrue);
      verify(() => repo.resumeClaudeAccount('sub_A1')).called(1);
    });

    test('passes a failure through', () async {
      when(
        () => repo.resumeClaudeAccount('sub_A1'),
      ).thenAnswer((_) async => const Error(failure));
      final r = await ResumeClaudeAccountUseCase(repo)('sub_A1');
      expect(r.tryGetError(), failure);
    });
  });

  group('OpenClaudeAccountPortalUseCase', () {
    test('asks for the portal of that account', () async {
      when(
        () => repo.claudeAccountPortal('sub_A1'),
      ).thenAnswer((_) async => Success(page));
      final r = await OpenClaudeAccountPortalUseCase(repo)('sub_A1');
      expect(r.tryGetSuccess(), page);
      verify(() => repo.claudeAccountPortal('sub_A1')).called(1);
    });

    test('passes a failure through', () async {
      when(
        () => repo.claudeAccountPortal('sub_A1'),
      ).thenAnswer((_) async => const Error(failure));
      final r = await OpenClaudeAccountPortalUseCase(repo)('sub_A1');
      expect(r.tryGetError(), failure);
    });
  });
}
