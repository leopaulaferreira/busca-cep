import 'package:flutter/material.dart';

import 'map_art.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({super.key});
  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 24),
    child: Column(
      children: [
        MapArt(82),
        SizedBox(height: 16),
        Text(
          'Seu próximo endereço está a poucos segundos de distância.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
        ),
        SizedBox(height: 8),
        Text(
          'Digite um CEP para descobrir o endereço completo.',
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}
