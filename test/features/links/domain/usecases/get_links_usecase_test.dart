import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/links/domain/entities/quick_link.dart';
import 'package:multitec_app/features/links/domain/repositories/links_repository.dart';
import 'package:multitec_app/features/links/domain/usecases/get_links_usecase.dart';

class _Repo extends Mock implements LinksRepository {}

void main() {
  late _Repo repo;
  const failure = NetworkFailure();
  final discord = QuickLink(
    id: 'l1',
    title: 'Discord',
    url: Uri.parse('https://discord.gg/x'),
    category: QuickLinkCategory.community,
  );
  final minutes = QuickLink(
    id: 'l2',
    title: 'Actas',
    url: Uri.parse('https://drive.google.com/x'),
    category: QuickLinkCategory.board,
  );

  setUp(() => repo = _Repo());

  test('returns every link without a category', () async {
    when(repo.getLinks).thenAnswer((_) async => Success([discord, minutes]));
    final r = await GetLinksUseCase(repo)();
    expect(r.tryGetSuccess(), [discord, minutes]);
  });

  test('keeps only the links of the category asked for', () async {
    when(repo.getLinks).thenAnswer((_) async => Success([discord, minutes]));
    final r = await GetLinksUseCase(repo)(category: QuickLinkCategory.board);
    expect(r.tryGetSuccess(), [minutes]);
  });

  test('passes a failure through', () async {
    when(repo.getLinks).thenAnswer((_) async => const Error(failure));
    final r = await GetLinksUseCase(repo)(category: QuickLinkCategory.board);
    expect(r.tryGetError(), failure);
  });
}
