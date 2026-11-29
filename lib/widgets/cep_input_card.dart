import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CepMask extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 8) return oldValue;
    final masked = digits.length <= 5
        ? digits
        : '${digits.substring(0, 5)}-${digits.substring(5)}';
    final before = newValue.text
        .substring(
          0,
          newValue.selection.extentOffset.clamp(0, newValue.text.length),
        )
        .replaceAll(RegExp(r'\D'), '')
        .length;
    return TextEditingValue(
      text: masked,
      selection: TextSelection.collapsed(offset: before + (before > 5 ? 1 : 0)),
    );
  }
}

class CepInputCard extends StatelessWidget {
  final TextEditingController controller;
  final bool busy;
  final String? error;
  final VoidCallback submit;
  final ValueChanged<String> onChanged;
  const CepInputCard({
    super.key,
    required this.controller,
    required this.busy,
    required this.error,
    required this.submit,
    required this.onChanged,
  });
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Digite o CEP',
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: controller,
            onChanged: onChanged,
            enabled: !busy,
            inputFormatters: [CepMask()],
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => submit(),
            decoration: InputDecoration(
              hintText: '00000-000',
              errorText: error,
              errorMaxLines: 3,
              prefixIcon: const Icon(Icons.place_outlined),
              filled: true,
              fillColor: const Color(0xfff5f8ff),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: busy ? null : submit,
            icon: busy
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.search),
            label: Text(busy ? 'Consultando…' : 'Consultar CEP'),
          ),
        ],
      ),
    ),
  );
}
