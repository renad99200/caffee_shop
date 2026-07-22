import 'package:flutter/material.dart';

class NameTextController extends StatefulWidget {
  final TextEditingController controller;

  const NameTextController({
    super.key,
    required this.controller, required void Function(dynamic _) onChanged,
  });

  @override
  State<NameTextController> createState() => _NameTextControllerState();
}

class _NameTextControllerState extends State<NameTextController> {
  FocusNode nameFocus = FocusNode();

  @override
  void dispose() {
    nameFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Name",
          style: TextStyle(
            fontSize: 12,
            color: Color(0xff3C3C3C),
            fontWeight: FontWeight.w500,
          ),
        ),

        SizedBox(height: 4),

        TextFormField(
          controller: widget.controller,
          focusNode: nameFocus,

          decoration: InputDecoration(
            hintText:
                nameFocus.hasFocus ? "" : "Input your name",

            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
            ),

            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Color(0xffD0D0D0)),
            ),

            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color: Color(0xff5D4037),
                width: 1.5,
              ),
            ),
          ),

          onChanged: (_) {
            setState(() {});
          },

          validator: (value) {
            if (value == null || value.isEmpty) {
              return "Name is required";
            }
            return null;
          },
        ),
      ],
    );
  }
}