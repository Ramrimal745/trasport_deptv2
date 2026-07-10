import 'package:flutter/material.dart';

class CustomMISDateField extends StatelessWidget {
  final TextEditingController controller;
  final String? error;
  final VoidCallback onTap;

  const CustomMISDateField({
    super.key,
    required this.controller,
    required this.onTap,
    this.error,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.white),
          controller: controller,
          readOnly: true,
          onTap: onTap,
          decoration: InputDecoration(

            errorText: error,
            suffixIcon: const Icon(Icons.calendar_month,color: Colors.white,),

            enabledBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Colors.white),
              borderRadius: BorderRadius.circular(8),
            ),

            focusedBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Colors.white),
              borderRadius: BorderRadius.circular(8),
            ),

           /* errorBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Colors.white),
              borderRadius: BorderRadius.circular(8),
            ),*/

            focusedErrorBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Colors.white),
              borderRadius: BorderRadius.circular(8),
            ),



          ),
        ),
      ],
    );
  }
}
