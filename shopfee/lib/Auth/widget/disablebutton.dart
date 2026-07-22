import 'package:flutter/material.dart';

class Disablebutton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isValid;

  const Disablebutton({
    super.key,
    required this.text,
    required this.onPressed,
    required this.isValid,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: isValid ? onPressed : null,

      style: ButtonStyle(
        minimumSize: MaterialStateProperty.all(const Size(double.infinity, 50)),

        backgroundColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.disabled)) {
            return const Color(0xffCACACA); // disabled
          }
          return const Color(0xff5D4037); // enabled
        }),
      ),

      child: Text(text, style: const TextStyle(color: Colors.white)),
    );
  }
}
