import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/features/services/data/dtos/services_dtos.dart';
import 'package:multitec_app/features/services/domain/entities/cloud_app.dart';

void main() {
  test('minecraft: every field, address without a date is 1970', () {
    final s = MinecraftDto.fromJson({
      'online': true,
      'players_online': 3,
      'players_max': 20,
      'version': '26.2',
      'access_until': '2027-08-20',
      'max_ips': 5,
      'addresses': [
        {'id': 'addr-0', 'label': 'Casa', 'masked_ip': '1.2.•.•'},
        'skip me',
      ],
    }).toDomain();
    expect(s.online, isTrue);
    expect(s.playersOnline, 3);
    expect(s.playersMax, 20);
    expect(s.version, '26.2');
    expect(s.accessUntil, DateTime(2027, 8, 20));
    expect(s.maxIps, 5);
    expect(s.myAllowedIps.single.label, 'Casa');
    expect(s.myAllowedIps.single.maskedIp, '1.2.•.•');
    expect(s.myAllowedIps.single.addedAt.year, 1970);
    // The server does not say; the screen assumes this connection is in.
    expect(s.currentIpAllowed, isTrue);
  });

  test('minecraft: empty answer', () {
    final s = MinecraftDto.fromJson({}).toDomain();
    expect(s.online, isFalse);
    expect(s.version, '');
    expect(s.maxIps, 10);
    expect(s.myAllowedIps, isEmpty);
  });

  test('cloud app and highlights', () {
    final a = CloudAppDto.fromJson({
      'name': 'app',
      'url': 'https://app.org',
      'status': 'running',
      'quota_used': 0.5,
    }).toDomain();
    expect(a.name, 'app');
    expect(a.url, Uri.parse('https://app.org'));
    expect(a.status, CloudAppStatus.running);
    expect(a.quotaUsed, 0.5);
    final b = CloudAppDto.fromJson({'status': 'x'}).toDomain();
    expect(b.status, CloudAppStatus.stopped);
    expect(b.quotaUsed, 0);
    final h = ServiceHighlightsDto.fromJson({
      'library_books': 1240,
      'discord_online': 42,
      'drive_new_docs': 3,
    }).toDomain();
    expect([h.libraryBooks, h.discordOnline, h.driveNewDocs], [1240, 42, 3]);
  });
}
