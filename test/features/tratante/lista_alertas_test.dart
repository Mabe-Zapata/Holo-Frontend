import 'package:flutter_test/flutter_test.dart';
import 'package:holo_app/core/tema.dart';
import 'package:holo_app/features/tratante/lista_alertas.dart';
import 'package:material_ui/material_ui.dart';

Widget envolver(Widget hijo) => MaterialApp(
      theme: HoloTema.claro,
      home: Scaffold(body: SingleChildScrollView(child: hijo)),
    );

void main() {
  testWidgets('sin alertas muestra el estado vacío', (tester) async {
    await tester.pumpWidget(envolver(const ListaAlertas(alertas: [])));

    expect(find.text('Sin alertas recientes.'), findsOneWidget);
  });

  testWidgets('muestra nivel, fecha y el mensaje de origen de cada alerta',
      (tester) async {
    await tester.pumpWidget(envolver(const ListaAlertas(alertas: [
      {
        'nivel': 'alto',
        'fecha': '2026-11-25T01:10:00+00:00',
        'mensaje': 'Quiero no despertarme nunca más.',
      },
    ])));

    expect(find.text('Nivel alto · 2026-11-25T01:10:00+00:00'), findsOneWidget);
    expect(find.text('Quiero no despertarme nunca más.'), findsOneWidget);
    expect(find.text('Sin alertas recientes.'), findsNothing);
  });
}
