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
    _links = [
      link(
        'discord',
        'Discord',
        QuickLinkCategory.community,
        sub: '42 socios conectados',
        favourite: true,
      ),
      link(
        'telegram',
        'Telegram',
        QuickLinkCategory.community,
        sub: 'Canal de avisos',
      ),
      link(
        'whatsapp',
        'WhatsApp',
        QuickLinkCategory.community,
        sub: 'Comunidad de socios',
      ),
      link(
        'library',
        'Biblioteca',
        QuickLinkCategory.learning,
        sub: 'Libros y apuntes',
      ),
      link(
        'flutter-docs',
        'Documentación de Flutter',
        QuickLinkCategory.learning,
        sub: 'docs.flutter.dev',
      ),
      link(
        'mail',
        'Correo de Multitec',
        QuickLinkCategory.tools,
        sub: 'Google Workspace',
        favourite: true,
      ),
      link(
        'rooms',
        'Reserva de espacios EPS',
        QuickLinkCategory.tools,
        sub: 'Pide sala para un evento',
      ),
      link(
        'drive',
        'Carpetas de Drive',
        QuickLinkCategory.tools,
        sub: 'Documentos de la asociación',
      ),
      link(
        'printer',
        'Cola de impresión 3D',
        QuickLinkCategory.tools,
        sub: 'Multicasa',
      ),
      link(
        'rockets',
        'Cohetes',
        QuickLinkCategory.events,
        sub: 'cohetes.multitecua.com',
      ),
      link(
        'gamejam',
        'Game Jam Alicante',
        QuickLinkCategory.events,
        sub: 'Inscripción y bases',
      ),
      link(
        'devfest',
        'DevFest Alicante',
        QuickLinkCategory.events,
        sub: 'Charlas y talleres',
      ),
      link(
        'infohub',
        'Info hub',
        QuickLinkCategory.community,
        sub: 'Anuncios, documentos y guías',
      ),
      link(
        'actas',
        'Actas de la junta',
        QuickLinkCategory.board,
        sub: 'Solo la junta',
      ),
      link(
        'estatutos',
        'Estatutos',
        QuickLinkCategory.board,
        sub: 'Solo la junta',
      ),
      link(
        'asesoria',
        'Asesoría',
        QuickLinkCategory.board,
        sub: 'Cuentas y facturas',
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
