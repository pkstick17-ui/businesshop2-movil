// Pruebas básicas de BusinessSHOP.
// Si tu proyecto no se llama "businesshop", cambia "package:businesshop/..."
// por el nombre de tu proyecto (el que aparece en "name:" de pubspec.yaml).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:businesshop/datos/repositorio.dart';
import 'package:businesshop/estado/app_estado.dart';
import 'package:businesshop/main.dart';

void main() {
  // En las pruebas no hay SQLite: se usan los datos iniciales en memoria.
  // El municipio es global; lo reiniciamos antes de cada prueba.
  setUp(() {
    Repositorio.usarSemillasEnMemoria();
    AppEstado.municipio.value = null;
  });

  testWidgets('Al iniciar pide elegir municipio', (tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('Seleccionar municipio'), findsOneWidget);
    expect(find.text('¿Dónde estás?'), findsOneWidget);
  });

  testWidgets('Perfil muestra las opciones para entrar', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    expect(find.text('Mi perfil'), findsOneWidget);
    expect(find.text('Continuar con Google'), findsOneWidget);
  });

  testWidgets('Emergencias pide municipio si no hay uno', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Emergencias'));
    await tester.pumpAndSettle();
    expect(find.text('Selecciona tu municipio'), findsOneWidget);
  });

  testWidgets('Buscar y elegir un municipio muestra el inicio', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.enterText(find.byType(TextField), 'ocos');
    await tester.pump();
    await tester.tap(find.text('Ocosingo'));
    await tester.pumpAndSettle();
    expect(find.text('¿Qué buscas hoy en Ocosingo?'), findsOneWidget);
  });

  testWidgets('Iniciar sesión valida el número de 10 dígitos', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Continuar con celular'));
    // Deja que la lista termine de desplazarse antes de tocar el botón.
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuar con celular'));
    await tester.pumpAndSettle();

    // Número incompleto: muestra el error y no pide código.
    await tester.enterText(find.byType(TextField), '919123');
    await tester.tap(find.text('Enviar código'));
    await tester.pump();
    expect(find.text('Escribe tu número de 10 dígitos.'), findsOneWidget);

    // Letras: el campo solo acepta dígitos.
    await tester.enterText(find.byType(TextField), '91a9b1234567');
    expect(find.text('9191234567'), findsOneWidget);
    await tester.tap(find.text('Enviar código'));
    await tester.pump();
    expect(find.text('Modo demostración'), findsOneWidget);
  });
}
