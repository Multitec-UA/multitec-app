import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/features/subscriptions/data/dtos/me_dto.dart';

void main() {
  group('/me photo', () {
    test('only the same-origin photo path is accepted', () {
      final ok = MeDto.fromJson({
        'role': 'socio',
        'photo': {'url': '/api/v1/me/photo?v=3f9a', 'has_photo': true},
      }).toDomain();
      expect(ok.photoUrl, '/api/v1/me/photo?v=3f9a');
      final evil = MeDto.fromJson({
        'role': 'socio',
        'photo': {'url': 'https://evil.example/x.jpg', 'has_photo': true},
      }).toDomain();
      expect(evil.photoUrl, isNull);
      final none = MeDto.fromJson({
        'role': 'socio',
        'photo': {'url': null, 'has_photo': false},
      }).toDomain();
      expect(none.photoUrl, isNull);
      expect(none.changePhotoUrl, 'https://myaccount.google.com/personal-info');
    });

    test('the phone uses its own Google photo', () {
      final p = MeDto.fromJson({
        'role': 'socio',
      }).toDomain(devicePhoto: 'https://lh3.googleusercontent.com/a/x');
      expect(p.photoUrl, 'https://lh3.googleusercontent.com/a/x');
    });
  });
}
