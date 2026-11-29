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
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                ),
              ),
            ],
          ),
          for (final (icone, label, valor) in [
            (Icons.markunread_mailbox_outlined, 'CEP', endereco.cep),
            (Icons.signpost_outlined, 'Rua', endereco.logradouro),
            (Icons.holiday_village_outlined, 'Bairro', endereco.bairro),
            (Icons.location_city, 'Cidade', endereco.localidade),
            (Icons.map_outlined, 'Estado', endereco.uf),
          ])
            ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              leading: Icon(icone),
              title: Text(label),
              subtitle: Text(
                valor.isEmpty ? 'Não informado' : valor,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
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
