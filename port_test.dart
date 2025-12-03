import 'dart:io';

void main() async {
  try {
    final server = await HttpServer.bind('127.0.0.1', 0);
    print('✅ Port open: ${server.port}');
    await server.close();
  } catch (e) {
    print('❌ $e');
  }
}

