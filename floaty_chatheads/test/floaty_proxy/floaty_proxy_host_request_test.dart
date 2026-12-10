import 'package:floaty_chatheads/advanced.dart';
import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/messenger_delivery.dart';
import '../helpers/proxy_stream_messenger.dart';
import '../helpers/reset_floaty.dart';

Map<String, Object?> _request(String id, String service, String method) => {
  '__floaty__': '_floaty_proxy',
  '_floaty_proxy': {
    'id': id,
    'type': 'request',
    'service': service,
    'method': method,
    'params': {'a': 3, 'b': 4},
  },
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<Object?> sent;

  setUp(() {
    resetFloaty();
    FloatyOverlay.dispose();
    sent = installProxyStreamMessenger();
  });

  tearDown(removeProxyStreamMessenger);

  group('FloatyProxyHost', () {
    test('responds to a request with the handler result', () async {
      final host = FloatyProxyHost()
        ..register('math', (method, params) async {
          if (method != 'add') return null;
          return {'sum': (params['a'] as int) + (params['b'] as int)};
        });
      addTearDown(host.dispose);

      await deliverMessengerMessage(_request('req-1', 'math', 'add'));

      expect(sent, [
        {
          '__floaty__': '_floaty_proxy',
          '_floaty_proxy': {
            'id': 'req-1',
            'type': 'response',
            'result': {'sum': 7},
            'error': null,
          },
        },
      ]);
    });

    test('returns error for unknown service', () async {
      final host = FloatyProxyHost();
      addTearDown(host.dispose);

      await deliverMessengerMessage(_request('req-2', 'nonexistent', 'run'));

      final reply = (sent.single! as Map)['_floaty_proxy'] as Map;
      expect(reply['id'], 'req-2');
      expect(reply['error'], 'Unknown service: nonexistent');
    });
  });
}
