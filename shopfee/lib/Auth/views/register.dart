import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:shopfee/Auth/cubit/auth_cubit.dart';
import 'package:shopfee/Auth/views/login.dart';
import 'package:shopfee/Auth/views/otp_screen.dart';
import 'package:shopfee/Auth/widget/disablebutton.dart';
import 'package:shopfee/Auth/widget/name_text_controller.dart';
import 'package:shopfee/Auth/widget/phone_text_controller.dart';
import 'package:shopfee/screen_unit.dart';

class Register extends StatefulWidget {
  const Register({super.key});

  @override
  State<Register> createState() => _RegisterState();
}

class _RegisterState extends State<Register> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  bool isValid = false;

  void checkValid() {
    setState(() {
      isValid = formKey.currentState?.validate() ?? false;
    });
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  // 🔥 OTP Dialog
  void showOtpDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset("assets/cuate.png", height: 120),

              const SizedBox(height: 10),

              const Text(
                "Send OTP code",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 8),

              Text(
                "We will send the OTP code via SMS. Make sure the number +20${phoneController.text} is active",
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xff555555)),
              ),

              const SizedBox(height: 20),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0XFF5D4037)),
                      ),
                      onPressed: () => Navigator.pop(dialogContext),
                      child: const Text(
                        "Cancel",
                        style: TextStyle(color: Color(0xff3C3C3C)),
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(dialogContext);

                        context.read<AuthCubit>().register(
                          name: nameController.text.trim(),
                          phone: "+20${phoneController.text.trim()}",
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xff5D4037),
                        foregroundColor: Colors.white,
                      ),
                      child: const Text("Confirm"),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        // ✅ لما OTP يتبعت
        if (state is RegisterOtpSent) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  OtpScreen(phone: "+20${phoneController.text.trim()}"),
            ),
          );
        }

        // ❌ Error
        if (state is RegisterError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        }
      },

      builder: (context, state) {
        return ModalProgressHUD(
          inAsyncCall: state is RegisterLoading,
          opacity: 0.3,

          child: Scaffold(
            backgroundColor: const Color(0xffFEFEFE),

            body: Padding(
              padding:
                  const EdgeInsets.only(left: 25, right: 25, bottom: 58),

              child: Form(
                key: formKey,

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: ScreenUnit.height / 4),

                    Center(child: Image.asset("assets/logo 2.png")),

                    SizedBox(height: ScreenUnit.height / 15),

                    NameTextController(
                      controller: nameController,
                      onChanged: (_) => checkValid(),
                    ),

                    const SizedBox(height: 8),

                    PhoneTextController(
                      controller: phoneController,
                      onChanged: (_) => checkValid(),
                    ),

                    const SizedBox(height: 24),

                    Center(
                      child: Disablebutton(
                        text: "Register",
                        isValid: isValid,
                        onPressed: () {
                          if (formKey.currentState!.validate()) {
                            showOtpDialog();
                          }
                        },
                      ),
                    ),

                    const Spacer(),

                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const Login()),
                        );
                      },
                      child: const Center(
                        child: Text(
                          "Have an account? Login",
                          style: TextStyle(
                            color: Color(0xff555555),
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}