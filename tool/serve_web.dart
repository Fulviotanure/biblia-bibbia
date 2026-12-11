import 'dart:io';

const int _port = 8088;

const Map<String, String> _mimeTypes = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'application/javascript; charset=utf-8',
  '.mjs': 'application/javascript; charset=utf-8',
  '.wasm': 'application/wasm',
  '.json': 'application/json; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.png': 'image/png',
  '.svg': 'image/svg+xml',
  '.ico': 'image/x-icon',
  '.ttf': 'font/ttf',
  '.otf': 'font/otf',
  '.apk': 'application/vnd.android.package-archive',
};

String _contentType(String path) {
  final lower = path.toLowerCase();
  for (final entry in _mimeTypes.entries) {
    if (lower.endsWith(entry.key)) return entry.value;
  }
  return 'application/octet-stream';
}

Future<void> main() async {
  final webRoot = Directory('build/web');
  if (!await webRoot.exists()) {
    stderr.writeln('Error: build/web directory not found.');
    exit(1);
  }
  final rootResolved = webRoot.resolveSymbolicLinksSync();
  final server = await HttpServer.bind(InternetAddress.anyIPv4, _port);
  stdout.writeln('Parola preview server listening at http://localhost:$_port');

  final interfaces = await NetworkInterface.list(
    type: InternetAddressType.IPv4,
    includeLinkLocal: false,
  );
  for (final iface in interfaces) {
    for (final addr in iface.addresses) {
      if (!addr.isLoopback) {
        stdout.writeln('LAN URL (${iface.name}): http://${addr.address}:$_port');
      }
    }
  }

  await for (final request in server) {
    try {
      var relPath = Uri.decodeComponent(request.uri.path);
      if (relPath == '/' || relPath.isEmpty) {
        relPath = '/index.html';
      }
      final safeRel = relPath.startsWith('/') ? relPath.substring(1) : relPath;
      var file = File('${webRoot.path}/$safeRel');
      if (!await file.exists()) {
        file = File('${webRoot.path}/index.html');
      }

      final resolved = file.resolveSymbolicLinksSync();
      if (!resolved.startsWith(rootResolved)) {
        request.response.statusCode = HttpStatus.forbidden;
        await request.response.close();
        continue;
      }

      request.response.headers.set(
        HttpHeaders.contentTypeHeader,
        _contentType(file.path),
      );
      request.response.headers.set(
        HttpHeaders.cacheControlHeader,
        'no-cache',
      );
      await request.response.addStream(file.openRead());
      await request.response.close();
    } catch (e) {
      request.response.statusCode = HttpStatus.internalServerError;
      await request.response.close();
    }
  }
}
