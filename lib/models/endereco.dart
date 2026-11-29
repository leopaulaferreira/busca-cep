class Endereco {
  final String cep, logradouro, bairro, localidade, uf;
  const Endereco({
    required this.cep,
    required this.logradouro,
    required this.bairro,
    required this.localidade,
    required this.uf,
  });

  factory Endereco.fromJson(Map<String, dynamic> json) {
    String campo(String nome, {bool opcional = false}) {
      final valor = json[nome];
      if (valor is String && (opcional || valor.trim().isNotEmpty)) {
        return valor.trim();
      }
      throw const FormatException();
    }

    final cep = campo('cep');
    if (!RegExp(r'^\d{5}-?\d{3}$').hasMatch(cep)) throw const FormatException();
    return Endereco(
      cep: cep,
      logradouro: campo('logradouro', opcional: true),
      bairro: campo('bairro', opcional: true),
      localidade: campo('localidade'),
      uf: campo('uf'),
    );
  }
  String get completo => [
    logradouro,
    bairro,
    '$localidade - $uf',
    'CEP $cep',
  ].where((s) => s.isNotEmpty).join(', ');
}
