import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/links/domain/entities/quick_link.dart';
import 'package:multitec_app/features/links/domain/repositories/links_repository.dart';

class DemoLinksRepository implements LinksRepository {
  DemoLinksRepository() {
    QuickLink link(
      String id,
      String title,
      QuickLinkCategory category, {
      bool favourite = false,
    }) => QuickLink(
      id: id,
      title: title,
      url: Uri.parse('https://example.invalid/$id'),
      category: category,
      favourite: favourite,
    );
    _links = [
      link('discord', 'Discord', QuickLinkCategory.community, favourite: true),
      link('telegram', 'Telegram', QuickLinkCategory.community),
      link('whatsapp', 'WhatsApp', QuickLinkCategory.community),
      link('library', 'Biblioteca', QuickLinkCategory.learning),
      link('drive', 'Carpetas de Drive', QuickLinkCategory.tools),
      link('gamejam', 'Game Jam Alicante', QuickLinkCategory.events),
      link('actas', 'Actas de la junta', QuickLinkCategory.board),
    ];
  }

  late List<QuickLink> _links;

  @override
  Future<Result<List<QuickLink>, Failure>> getLinks() async =>
      Success(List.unmodifiable(_links));

  @override
  Future<Result<QuickLink, Failure>> setFavourite(
    String linkId, {
    required bool favourite,
  }) async {
    final i = _links.indexWhere((l) => l.id == linkId);
    if (i < 0) return const Error(AppFailure(code: 'link_not_found'));
    final updated = _links[i].copyWith(favourite: favourite);
    _links = [..._links]..[i] = updated;
    return Success(updated);
  }
}
