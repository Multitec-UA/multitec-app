import 'package:multitec_app/features/links/data/datasources/links_remote_datasource.dart';
import 'package:multitec_app/features/links/data/dtos/link_dto.dart';
import 'package:multitec_app/features/links/domain/entities/quick_link.dart';

LinkDto _link(
  String id,
  String title,
  QuickLinkCategory category, {
  required String sub,
}) => LinkDto(
  id: id,
  title: title,
  description: sub,
  url: Uri.parse('https://example.invalid/$id'),
  category: category.name,
);

/// The demo build's links: the same ids, titles and categories as the
/// server's `server/app/data/links.json`, so the demo shows what members see.
class LinksMockDataSource implements LinksRemoteDataSource {
  LinksMockDataSource();

  static final _links = List<LinkDto>.unmodifiable([
    _link(
      'discord',
      'Discord',
      QuickLinkCategory.community,
      sub: 'Voz y canales de la comunidad',
    ),
    _link(
      'chat',
      'Google Chat',
      QuickLinkCategory.community,
      sub: 'Chat de la asociación',
    ),
    _link(
      'directory',
      'Directorio de socios',
      QuickLinkCategory.community,
      sub: 'Quién es quién en Multitec',
    ),
    _link(
      'books',
      'Biblioteca',
      QuickLinkCategory.learning,
      sub: 'Libros para leer',
    ),
    _link(
      'info',
      'Info de Multitec',
      QuickLinkCategory.learning,
      sub: 'Guías y documentación para socios',
    ),
    _link(
      'mail',
      'Correo',
      QuickLinkCategory.tools,
      sub: 'Tu cuenta @multitecua.com',
    ),
    _link(
      'drive',
      'Tu Drive',
      QuickLinkCategory.tools,
      sub: '1 TB con tu cuenta @multitecua.com',
    ),
    _link(
      'calendar',
      'Calendario',
      QuickLinkCategory.events,
      sub: 'Eventos y reuniones',
    ),
    _link(
      'web',
      'multitecua.com',
      QuickLinkCategory.events,
      sub: 'La web pública y la agenda',
    ),
    _link(
      'claude',
      'Claude',
      QuickLinkCategory.tools,
      sub: 'Tu plaza de Claude',
    ),
    _link(
      'minecraft',
      'Minecraft',
      QuickLinkCategory.tools,
      sub: 'Autoriza tu conexión al servidor',
    ),
    _link(
      'portal',
      'Portal de socios',
      QuickLinkCategory.tools,
      sub: 'El panel de socios de siempre',
    ),
    _link(
      'claude-board',
      'Claude: vista de junta',
      QuickLinkCategory.board,
      sub: 'Plazas libres y solicitudes',
    ),
    _link(
      'cms',
      'CMS de la web',
      QuickLinkCategory.board,
      sub: 'Gestor de contenidos de la web',
    ),
  ]);

  @override
  Future<List<LinkDto>> getLinks() async => _links;
}
