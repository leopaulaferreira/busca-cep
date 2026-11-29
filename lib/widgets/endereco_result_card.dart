import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/endereco.dart';

class EnderecoResultCard extends StatelessWidget {
  final Endereco endereco;
  const EnderecoResultCard(this.endereco, {super.key});
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.check_circle, color: Color(0xff178357)),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Endereço encontrado',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: Color(0xff176746),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            endereco.logradouro.isEmpty
                ? endereco.localidade
                : endereco.logradouro,
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            [
              if (endereco.bairro.isNotEmpty) endereco.bairro,
              if (endereco.logradouro.isNotEmpty)
                '${endereco.localidade} – ${endereco.uf}'
              else
                endereco.uf,
            ].join(' · '),
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 8),
          Text('CEP ${endereco.cep}'),
          const Divider(height: 28),
          OutlinedButton.icon(
            onPressed: () async {
              String feedback;
              try {
                await Clipboard.setData(ClipboardData(text: endereco.completo));
                feedback = 'Endereço copiado.';
              } on PlatformException {
                feedback = 'Não foi possível copiar.';
              }
              if (context.mounted) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(feedback)));
              }
            },
            icon: const Icon(Icons.copy),
            label: const Text('Copiar endereço completo'),
          ),
        ],
      ),
    ),
  );
}
