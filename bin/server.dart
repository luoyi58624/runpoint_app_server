import 'dart:io';
import 'package:runpoint_app_server/app.dart';

void main() async {
  final app = createApp();

  final server = await app.serve(host: InternetAddress.anyIPv4, port: 8087);

  print('🚀 Server started: http://localhost:${server.port}');
}
