import 'package:cep_facil/main.dart';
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
}
