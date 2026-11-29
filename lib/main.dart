import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

void main() => runApp(const CepFacil());

class CepFacil extends StatelessWidget {
  const CepFacil({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'CEP Fácil',
    debugShowCheckedModeBanner: false,
    theme: appTheme,
    home: const HomeScreen(),
  );
}
