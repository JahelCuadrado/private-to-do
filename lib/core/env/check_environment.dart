import 'dart:io';

void main() async {
  print('Verificando entorno Flutter...');
  final flutterVersion = await Process.run('flutter', ['--version']);
  print(flutterVersion.stdout);
  // Verifica JDK, MSVC, SDK, etc.
  // ...implementación adicional...
}
