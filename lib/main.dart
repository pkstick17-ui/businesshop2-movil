import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'datos/repositorio.dart';
import 'servicios/sesion.dart';
import 'tema/tema.dart';
import 'vistas/view_principal.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // En el celular la app siempre se ve en vertical, como en las capturas.
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  // La fuente Poppins usa la licencia SIL OFL: la registramos para que
  // aparezca en la lista de licencias de la app.
  LicenseRegistry.addLicense(() async* {
    final String licencia = await rootBundle.loadString('assets/fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(['Poppins (PoppinsLocal)'], licencia);
  });

  // 1) Base de datos SQLite: se crea la primera vez y se cargan los datos.
  try {
    await Repositorio.iniciar();
  } catch (error) {
    // Si algo falla al abrir la BD, la app sigue funcionando con los datos
    // iniciales en memoria.
    debugPrint('No se pudo abrir la base de datos: $error');
    Repositorio.usarSemillasEnMemoria();
  }

  // 2) Sesión guardada de forma cifrada (flutter_secure_storage).
  await Sesion.cargar();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // Widget raíz de la aplicación.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BusinessSHOP',
      debugShowCheckedModeBanner: false,
      theme: temaBusinessShop(),
      home: const ViewPrincipal(),
    );
  }
}
