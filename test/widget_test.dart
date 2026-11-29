import 'dart:async';
import 'dart:convert';

import 'package:cep_facil/main.dart';
import 'package:cep_facil/screens/home_screen.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'Tela estreita aceita colagem, aplica máscara e valida campo vazio',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 640);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const CepFacil());
      await tester.tap(find.text('Consultar CEP'));
      await tester.pumpAndSettle();
      expect(find.text('Informe os 8 dígitos do CEP.'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '01001000');
      await tester.pumpAndSettle();
      expect(find.text('Informe os 8 dígitos do CEP.'), findsNothing);
      expect(find.text('01001-000'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('Segunda consulta limpa o endereço e libera o botão após falha', (
    tester,
  ) async {
    final pending = Completer<http.Response>();
    final paths = <String>[];
    final client = MockClient((request) async {
      paths.add(request.url.path);
      if (paths.length == 1) {
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'cep': '01001-000',
              'logradouro': 'Praça da Sé',
              'bairro': 'Sé',
              'localidade': 'São Paulo',
              'uf': 'SP',
            }),
          ),
          200,
        );
      }
      return pending.future;
    });
    await tester.pumpWidget(
      MaterialApp(home: HomeScreen(createClient: () => client)),
    );
    final input = find.byType(TextField);
    final submit = find.text('Consultar CEP');
    await tester.enterText(input, '01001000');
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('Praça da Sé'), findsOneWidget);
    await tester.enterText(input, '99999999');
    await tester.tap(submit);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Praça da Sé'), findsNothing);
    final button = find.ancestor(
      of: find.text('Consultando…'),
      matching: find.bySubtype<FilledButton>(),
    );
    expect(tester.widget<FilledButton>(button).onPressed, isNull);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    pending.complete(http.Response('{"erro":true}', 200));
    await tester.pumpAndSettle();
    expect(
      find.text('CEP não encontrado. Confira os números.'),
      findsOneWidget,
    );
    expect(find.text('Praça da Sé'), findsNothing);
    expect(
      tester
          .widget<FilledButton>(
            find.ancestor(of: submit, matching: find.bySubtype<FilledButton>()),
          )
          .onPressed,
      isNotNull,
    );
    expect(paths, ['/ws/01001000/json/', '/ws/99999999/json/']);
  });
}
