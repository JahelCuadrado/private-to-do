import 'package:logging/logging.dart';

final Logger logger = Logger('PrivToDoApp');

void setupGlobalErrorHandler() {
  Logger.root.level = Level.ALL;
  Logger.root.onRecord.listen((record) {
    // Aquí puedes enviar los logs a un servicio externo o guardarlos localmente
    print('[${record.level.name}] ${record.time}: ${record.message}');
  });
}
