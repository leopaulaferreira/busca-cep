import 'dart:convert';

import 'package:cep_facil/models/endereco.dart';
import 'package:cep_facil/repositories/cep_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  const json = {
    'cep': '01001-000',
    'logradouro': 'Praça da Sé',
    'bairro': 'Sé',
    'localidade': 'São Paulo',
    'uf': 'SP',
  };
  test('Converte os cinco campos preservando acentos', () {
    expect(
      Endereco.fromJson(json).completo,
      'Praça da Sé, Sé, São Paulo - SP, CEP 01001-000',
    );
  });
  test('Consulta normaliza CEP e usa GET', () async {
    final repo = CepRepository(
      MockClient((r) async {
        expect(r.method, 'GET');
        expect(r.url.toString(), 'https://viacep.com.br/ws/01001000/json/');
        return http.Response.bytes(utf8.encode(jsonEncode(json)), 200);
      }),
    );
    expect((await repo.consultarCep('01001-000')).logradouro, 'Praça da Sé');
  });
  for (final cep in ['', '123', '123456789']) {
    test('Rejeita entrada "$cep" antes do GET', () async {
      await expectLater(
        CepRepository(MockClient((_) async => fail('GET inesperado')))
            .consultarCep(cep),
        throwsA(isA<ConsultaException>()),
      );
    });
  }
  for (final (body, status, msg) in [
    ('{"erro":true}', 200, 'CEP não encontrado'),
    ('{"erro":"true"}', 200, 'CEP não encontrado'),
    ('', 503, 'Serviço indisponível'),
    ('<html>', 200, 'dados inválidos'),
    ('{}', 200, 'dados inválidos'),
  ]) {
    test('Trata resposta $status $body', () async {
      final repo = CepRepository(
        MockClient((_) async => http.Response(body, status)),
      );
      await expectLater(
        repo.consultarCep('99999999'),
        throwsA(
          isA<ConsultaException>().having(
            (e) => e.mensagem,
            'mensagem',
            contains(msg),
          ),
        ),
      );
    });
  }
}
