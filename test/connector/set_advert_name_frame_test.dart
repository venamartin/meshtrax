import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';

// CMD_SET_ADVERT_NAME: [cmd][name]. The radio keeps 31 bytes of its name,
// and gives them back as they are, in its adverts and channel texts too.
void main() {
  test('a name goes as it is, spaces and all', () {
    expect(buildSetAdvertNameFrame('Bob '), [
      cmdSetAdvertName,
      ...utf8.encode('Bob '),
    ]);
  });

  test('a name of 31 bytes goes whole', () {
    expect(buildSetAdvertNameFrame('a' * 31).sublist(1), utf8.encode('a' * 31));
  });

  test('a longer one is cut between characters to 31 bytes', () {
    expect(buildSetAdvertNameFrame('a' * 40).sublist(1), utf8.encode('a' * 31));
    // 'é' is 2 bytes: 15 of them make 30, and half of the 16th would make 31.
    expect(utf8.decode(buildSetAdvertNameFrame('é' * 20).sublist(1)), 'é' * 15);
    expect(
      utf8.decode(buildSetAdvertNameFrame('a${'é' * 20}').sublist(1)),
      'a${'é' * 15}',
    );
    expect(
      utf8.decode(buildSetAdvertNameFrame('${'a' * 28}🌲').sublist(1)),
      'a' * 28,
    );
  });
}
