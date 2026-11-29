import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../models/endereco.dart';
import '../repositories/cep_repository.dart';
import '../widgets/cep_input_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/endereco_result_card.dart';
import '../theme/app_theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.createClient = http.Client.new});
  final http.Client Function() createClient;
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final controller = TextEditingController();
  late final client = widget.createClient();
  late final repository = CepRepository(client);
  Endereco? endereco;
  bool busy = false;
  String? error;
  @override
  void dispose() {
    controller.dispose();
    client.close();
    super.dispose();
  }

  Future<void> consultar() async {
    if (busy) return;
    FocusScope.of(context).unfocus();
    setState(() {
      busy = true;
      error = null;
      endereco = null;
    });
    try {
      final novo = await repository.consultarCep(controller.text);
      if (mounted) setState(() => endereco = novo);
    } on ConsultaException catch (e) {
      if (mounted) setState(() => error = e.mensagem);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(26),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(26),
                    gradient: const LinearGradient(
                      colors: [navy, Color(0xff214fa9)],
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        backgroundColor: Color(0xffdbeafe),
                        child: Icon(Icons.near_me_rounded, color: blue),
                      ),
                      SizedBox(height: 20),
                      Text(
                        'CEP Fácil',
                        style: TextStyle(
                          fontSize: 38,
                          letterSpacing: -1.6,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'Encontre seu endereço em segundos.',
                        style: TextStyle(
                          color: Color(0xffdfebff),
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                CepInputCard(
                  controller: controller,
                  busy: busy,
                  error: error,
                  submit: consultar,
                  onChanged: (value) {
                    if (error != null &&
                        value.replaceAll('-', '').length == 8) {
                      setState(() => error = null);
                    }
                  },
                ),
                const SizedBox(height: 16),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 240),
                  child: endereco != null
                      ? EnderecoResultCard(endereco!)
                      : busy || error != null
                      ? const SizedBox.shrink()
                      : const EmptyState(),
                ),
                const Divider(height: 32),
                const Text(
                  'Desenvolvido com Flutter\nDados fornecidos pela API ViaCEP',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.6,
                    color: Color(0xff536780),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
