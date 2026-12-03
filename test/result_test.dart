import 'package:flutter_test/flutter_test.dart';
import 'package:maxx/core/result/result.dart';
import 'package:maxx/core/storage/secret_store.dart';

void main() {
  test('Result keeps the value and the failure apart', () {
    const ok = Ok<int>(7);
    const err = Err<int>(Failure('nope'));
    expect(ok.value, 7);
    expect(err.failure.message, 'nope');
  });

  test('memory secret store round-trips a token without printing it', () async {
    final store = MemorySecretStore();
    await store.write('session', 'not-a-real-token');
    expect(await store.read('session'), 'not-a-real-token');
    await store.delete('session');
    expect(await store.read('session'), isNull);
  });
}
