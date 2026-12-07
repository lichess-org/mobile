import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/user/user.dart';

void main() {
  group('accountInitials', () {
    test('are those of the first two words of the real name', () {
      expect(accountInitials(username: 'kupggs', realName: 'Ian Martin'), 'IM');
      expect(accountInitials(username: 'kupggs', realName: 'jean paul sartre'), 'JP');
      expect(accountInitials(username: 'kupggs', realName: '  Ian   Martin '), 'IM');
      expect(accountInitials(username: 'kupggs', realName: '😀 Bob'), '😀B');
    });

    test('are the first letter of the username without a real name', () {
      expect(accountInitials(username: 'kupggs'), 'K');
      expect(accountInitials(username: 'kupggs', realName: ''), 'K');
      expect(accountInitials(username: 'kupggs', realName: '   '), 'K');
    });
  });
}
