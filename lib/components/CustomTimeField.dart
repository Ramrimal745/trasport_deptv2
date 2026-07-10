import 'package:flutter/material.dart';
import 'package:flutter/material.dart';

class CustomTimeField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? error;
  final VoidCallback onTap;
  final bool isRequired; // 👈 NEW

  const CustomTimeField({
    super.key,
    required this.label,
    required this.controller,
    required this.onTap,
    this.error,
    this.isRequired = false, // default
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
          readOnly: true, // user cannot type
          onTap: onTap,   // open time picker
          decoration: InputDecoration(
            // ⭐ Label with optional *
            hintText:label , // ⭐ HINT TEXT
            hintStyle: const TextStyle(
              color: Colors.grey,
              fontSize: 14,
            ),

            errorText: error,
            suffixIcon: const Icon(Icons.access_time),
            border: const OutlineInputBorder(),
          ),
        ),
      ],
    );
  }
}

class CustomDurationField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? error;
  final VoidCallback onTap;
  final bool isRequired; // 👈 NEW

  const CustomDurationField({
    super.key,
    required this.label,
    required this.controller,
    required this.onTap,
    this.error,
    this.isRequired = false, // default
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
            hintText:label,
            hintStyle: const TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
            errorText: error,
            suffixIcon: const Icon(Icons.timer),
            border: const OutlineInputBorder(),
          ),
        ),
      ],
    );
  }
}