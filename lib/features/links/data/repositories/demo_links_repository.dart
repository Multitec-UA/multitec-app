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
      String? sub,
      bool favourite = false,
    }) => QuickLink(
      id: id,
      title: title,
      description: sub,
      url: Uri.parse('https://example.invalid/$id'),
      category: category,
      favourite: favourite,
    );
    // The same ids, titles and categories as the server's
    // `server/app/data/links.json`, so the demo shows what members see.
    _links = [
      link(
        'discord',
        'Discord',
        QuickLinkCategory.community,
        sub: 'Voz y canales de la comunidad',
      ),
      link(
        'chat',
        'Google Chat',
        QuickLinkCategory.community,
        sub: 'Chat de la asociación',
      ),
      link(
        'directory',
        'Directorio de socios',
        QuickLinkCategory.community,
        sub: 'Quién es quién en Multitec',
      ),
      link(
        'books',
        'Biblioteca',
        QuickLinkCategory.learning,
        sub: 'Libros para leer',
      ),
      link(
        'info',
        'Info de Multitec',
        QuickLinkCategory.learning,
        sub: 'Guías y documentación para socios',
      ),
      link(
        'mail',
        'Correo',
        QuickLinkCategory.tools,
        sub: 'Tu cuenta @multitecua.com',
      ),
      link(
        'drive',
        'Drive de Multitec',
        QuickLinkCategory.tools,
        sub: 'Documentación de la asociación',
      ),
      link(
        'calendar',
        'Calendario',
        QuickLinkCategory.events,
        sub: 'Eventos y reuniones',
      ),
      link(
        'web',
        'multitecua.com',
        QuickLinkCategory.events,
        sub: 'La web pública y la agenda',
      ),
      link(
        'claude',
        'Claude',
        QuickLinkCategory.tools,
        sub: 'Tu plaza de Claude',
      ),
      link(
        'minecraft',
        'Minecraft',
        QuickLinkCategory.tools,
        sub: 'Autoriza tu conexión al servidor',
      ),
      link(
        'portal',
        'Portal de socios',
        QuickLinkCategory.tools,
        sub: 'El panel de socios de siempre',
      ),
      link(
        'claude-board',
        'Claude: vista de junta',
        QuickLinkCategory.board,
        sub: 'Plazas libres y solicitudes',
      ),
      link(
        'cms',
        'CMS de la web',
        QuickLinkCategory.board,
        sub: 'Gestor de contenidos de la web',
      ),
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
