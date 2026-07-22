import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PhoneTextController extends StatefulWidget {
  final TextEditingController controller;
  final Function(String)? onChanged;

  const PhoneTextController({
    super.key,
    required this.controller,
    this.onChanged,
  });

  @override
  State<PhoneTextController> createState() => _PhoneTextControllerState();
}

class _PhoneTextControllerState extends State<PhoneTextController> {
  FocusNode phoneFocus = FocusNode();

  @override
  void dispose() {
    phoneFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "No. Handphone",
          style: TextStyle(
            fontSize: 12,
            color: Color(0xff3C3C3C),
            fontWeight: FontWeight.w500,
          ),
        ),

        const SizedBox(height: 4),

        TextFormField(
          keyboardType: TextInputType.phone,
          controller: widget.controller,
          focusNode: phoneFocus,

          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(10), // بعد +20
          ],

          decoration: InputDecoration(
            prefixText: "+20 ",
            prefixStyle: const TextStyle(
              color: Color(0xff3C3C3C),
              fontWeight: FontWeight.w500,
            ),

            hintText: phoneFocus.hasFocus ? "" : "1XXXXXXXXX",

            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
            ),

            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Color(0xffD0D0D0)),
            ),

            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(
                color: Color(0xff5D4037),
                width: 1.5,
              ),
            ),
          ),

          onChanged: (value) {
            widget.onChanged?.call("+20$value");
            setState(() {});
          },

          validator: (value) {
            if (value == null || value.isEmpty) {
              return "Phone number is required";
            } else if (value.length != 10) {
              return "Invalid number";
            }
            return null;
          },
        ),
      ],
    );
  }
}