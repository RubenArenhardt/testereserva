import 'package:flutter/material.dart';

class TextInput extends StatelessWidget {
  final TextEditingController controller;

  final String label;
  final String hintText;

  final bool isPassword;

  final TextInputType keyboardType;

  const TextInput({super.key, required this.controller, required this.label, required this.hintText, this.isPassword = false, this.keyboardType = TextInputType.text});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            label,
            style: TextStyle(color: Color(0xFF76777E), fontSize: 16),
          ),
        ),
        const SizedBox(height: 8.0),
        TextFormField(
          controller: controller,
          obscureText: isPassword,
          keyboardType: keyboardType,
          style: const TextStyle(color: Color(0xFF76777E)),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: const TextStyle(color: Color(0xFF76777E)),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.0),
              borderSide: const BorderSide(color: Color(0xFF76777E)),
            ),
          ),
        ),
      ],
    );
  }
}
