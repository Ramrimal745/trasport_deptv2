import 'package:flutter/material.dart';

class CustomDateField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? error;
  final VoidCallback onTap;
  final bool isRequired; //  NEW

  const CustomDateField({
    super.key,
    required this.label,
    required this.controller,
    required this.onTap,
    this.error,
    this.isRequired = false, // default false
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
            children: [
              if (isRequired)
                const TextSpan(
                  text: ' *',
                  style: TextStyle(color: Colors.red),
                ),
            ],
          ),
        ),
        SizedBox(height: 10,),
        TextField(
          controller: controller,
          readOnly: true,
          onTap: onTap,
          decoration: InputDecoration(
            label: RichText(
              text: TextSpan(
                text: "",
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: Colors.grey[500]),
                children: [
                  if (isRequired)
                    const TextSpan(
                      text: ' ',
                      style: TextStyle(color: Colors.red,fontSize: 20),
                    ),
                ],
              ),
            ),
            errorText: error,
            suffixIcon: const Icon(Icons.calendar_month),
            border: const OutlineInputBorder(),
          ),
        ),
      ],
    );
  }
}
