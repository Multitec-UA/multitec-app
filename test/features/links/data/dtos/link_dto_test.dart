import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/features/links/data/dtos/link_dto.dart';
import 'package:multitec_app/features/links/domain/entities/quick_link.dart';

void main() {
  test('toDomain reads every field; not a favourite', () {
    final l = LinkDto.fromJson({
      'id': 'discord',
      'title': 'Discord',
      'url': 'https://discord.gg/x',
      'description': 'Voz',
      'category': 'community',
    }).toDomain();
    expect(l.id, 'discord');
    expect(l.title, 'Discord');
    expect(l.url, Uri.parse('https://discord.gg/x'));
    expect(l.description, 'Voz');
    expect(l.category, QuickLinkCategory.community);
    expect(l.favourite, isFalse);
  });

  test('an unknown category is a tool', () {
    final l = LinkDto.fromJson({
      'id': 'x',
      'title': 'X',
      'url': 'https://x.org',
      'category': 'nueva',
    }).toDomain();
    expect(l.category, QuickLinkCategory.tools);
  });
}
