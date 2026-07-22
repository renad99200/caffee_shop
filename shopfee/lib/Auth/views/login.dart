import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:shopfee/Auth/cubit/auth_cubit.dart';
import 'package:shopfee/Auth/views/enter_pin_screen.dart';
import 'package:shopfee/screen_unit.dart';
import 'package:shopfee/Auth/views/register.dart';
import 'package:shopfee/Auth/widget/disablebutton.dart';
import 'package:shopfee/Auth/widget/phone_text_controller.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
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
    phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is LoginOtpSent) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => EnterPinScreen()),
          );
        }

        if (state is LoginError) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      builder: (context, state) {
        final isLoading = state is LoginLoading;

        return ModalProgressHUD(
          inAsyncCall: isLoading,
          color: Colors.black,
          opacity: 0.3,
          progressIndicator: const CircularProgressIndicator(
            color: Color(0xff4E3D30),
          ),

          child: Scaffold(
            backgroundColor: const Color(0xffFEFEFE),
            body: Padding(
              padding: const EdgeInsets.only(left: 25, right: 25, bottom: 58),
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: ScreenUnit.height / 4),

                    Center(child: Image.asset("assets/logo 2.png")),

                    SizedBox(height: ScreenUnit.height / 15),

                    PhoneTextController(
                      controller: phoneController,
                      onChanged: (_) => checkValid(),
                    ),

                    const SizedBox(height: 24),

                    Center(
                      child: Disablebutton(
                        text: "Login",
                        isValid: isValid,
                        onPressed: () {
                          if (formKey.currentState!.validate()) {
                            final phone = "+20${phoneController.text}";

                            context.read<AuthCubit>().loginSendOtp(phone);
                          }
                        },
                      ),
                    ),

                    const Spacer(),

                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => Register()),
                        );
                      },
                      child: const Center(
                        child: Text("Don’t have an account? Register"),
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
