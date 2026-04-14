import 'dart:io';

import 'package:aim_server/aim_server.dart';
import 'package:aim_server_multipart/aim_server_multipart.dart';
import 'package:aim_server_static/aim_server_static.dart';
import 'package:el_dart/el_dart.dart';
import 'package:el_storage/el_storage.dart';

final appVersionStorage = ElStorage.createStorage('app_version');

Aim createApp() {
  ElStorage.init(storageDir: 'db');
  final app = Aim();
  app.use(serveStatic('public'));
  app
      .get('/', (c) async {
        return c.json(ok(data: 'xx'));
      })
      .get('/version', (c) async {
        return c.json(ok(data: appVersionStorage.getItem('version')));
      })
      .post('/upload', (c) async {
        final form = await c.req.multipart(allowedMimeTypes: ['/*']);
        final file = form.file('apk');

        if (file != null) {
          final filename = 'app.apk';
          appVersionStorage.setItem('version', ElTypeUtil.safeInt(appVersionStorage.getItem('version'), 0) + 1);
          await File('public/uploads/$filename').writeAsBytes(file.bytes);
          return c.json(ok(data: {'uploaded': filename}));
        }

        return c.json({'error': 'No file uploaded'}, statusCode: 400);
      });

  app.onError((error, c) async {
    print('Error: $error');
    return c.json({'error': error.toString()}, statusCode: 500);
  });

  return app;
}

Map<String, dynamic> ok({String? message, dynamic data}) {
  return {'code': 200, 'message': message ?? 'success', 'data': data};
}
