import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/endereco.dart';

class ConsultaException implements Exception {
  final String mensagem;
  const ConsultaException(this.mensagem);
}

class CepRepository {
  final http.Client client;
  const CepRepository(this.client);

  Future<Endereco> consultarCep(String cep) async {
    final digits = cep.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 8) {
      throw const ConsultaException('Informe os 8 dígitos do CEP.');
    }
    try {
      final resposta = await client
          .get(Uri.https('viacep.com.br', '/ws/$digits/json/'))
          .timeout(const Duration(seconds: 12));
      if (resposta.statusCode != 200) {
        throw const ConsultaException('Serviço indisponível. Tente novamente.');
      }
      final dados = jsonDecode(utf8.decode(resposta.bodyBytes));
      if (dados is! Map<String, dynamic>) throw const FormatException();
      if (dados['erro'] == true || dados['erro'] == 'true') {
        throw const ConsultaException(
          'CEP não encontrado. Confira os números.',
        );
      }
      return Endereco.fromJson(dados);
    } on TimeoutException {
      throw const ConsultaException('A consulta demorou. Tente novamente.');
    } on http.ClientException {
      throw const ConsultaException('Confira sua conexão e tente novamente.');
    } on FormatException {
      throw const ConsultaException('O serviço retornou dados inválidos.');
    }
  }
}
