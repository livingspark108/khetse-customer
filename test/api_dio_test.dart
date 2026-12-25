import 'package:flutter_test/flutter_test.dart';
import 'package:user/networking/api_dio.dart';

void main() {
  test('ignores an HTML comment before the JSON', () {
    const body = '<!--<h1>Website down. Server payment pending</h1>-->\n'
        '{"status":"1","message":"ok"}';
    expect(decodeApiJson(body), {'status': '1', 'message': 'ok'});
  });

  test('leaves normal JSON unchanged, including comments inside values', () {
    expect(decodeApiJson('{"html":"<!-- keep -->"}'), {'html': '<!-- keep -->'});
    expect(decodeApiJson('[1,2]'), [1, 2]);
  });

  test('still rejects a response that is not JSON', () {
    expect(() => decodeApiJson('<!-- x --><html></html>'), throwsFormatException);
  });
}
