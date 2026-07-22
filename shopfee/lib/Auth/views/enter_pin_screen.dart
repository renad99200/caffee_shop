import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:shopfee/Auth/cubit/auth_cubit.dart';
import 'package:shopfee/Auth/widget/custom_appar.dart';
import 'package:shopfee/Auth/widget/disablebutton.dart';
import 'package:shopfee/screen_unit.dart';

class EnterPinScreen extends StatefulWidget {
  const EnterPinScreen({super.key});

  @override
  State<EnterPinScreen> createState() => _EnterPinScreenState();
}

class _EnterPinScreenState extends State<EnterPinScreen> {
  String currentPin = '';
  bool showPin = false;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is LoginSuccess) {
          Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
        }
        if (state is LoginError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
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

            appBar: CustomAppBar(title: 'Input your PIN'),

            body: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: Column(
                children: [
                  SizedBox(height: ScreenUnit.height / 25),

                  /// 🔐 ICON / IMAGE
                  Image.asset(
                    "assets/pin img.png",
                    height: 170,
                    fit: BoxFit.fill,
                  ),

                  const SizedBox(height: 24),

                  const Text(
                    "Enter 6 digit PIN for secure account access",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Color(0xff3C3C3C),
                    ),
                  ),

                  const SizedBox(height: 32),

                  /// 🔐 PIN INPUT
                  PinCodeTextField(
                    appContext: context,
                    length: 6,
                    keyboardType: TextInputType.number,
                    obscureText: !showPin,
                    obscuringCharacter: '●',
                    animationType: AnimationType.fade,

                    pinTheme: PinTheme(
                      fieldOuterPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                      ),
                      shape: PinCodeFieldShape.circle,
                      fieldHeight: 36,
                      fieldWidth: 30,
                      inactiveFillColor: const Color(0xffFEFEFE),
                      inactiveColor: const Color(0xff868686),

                      selectedFillColor: const Color(0xff3C3C3C),
                      selectedColor: const Color(0xff868686),

                      activeFillColor: const Color(0xff3C3C3C),
                      activeColor: const Color(0xff868686),
                    ),

                    enableActiveFill: true,

                    onChanged: (value) {
                      setState(() {
                        currentPin = value;
                      });
                    },
                  ),

                  const SizedBox(height: 10),

                  /// 👁 SHOW / HIDE PIN
                  GestureDetector(
                    onTap: () {
                     
                    },
                    child: RichText(
                      text: TextSpan(
                        children: [TextSpan(
                           text:
                            "Forgot PIN?",
                            style: TextStyle(
                              color: Color(0xff3C3C3C),
                              fontSize: 14,
                          ),
                        ),
                        TextSpan(
                           text:
                            " Change PIN.",
                            style: TextStyle(
                              color: Color(0xff03539E),
                              fontSize: 14,
                          ),
                        ),
                        ]
                      ),
                    ),
                  ),

                  SizedBox(height: ScreenUnit.height / 17),
                  SizedBox(
                    width: double.infinity,
                    child: Disablebutton(text: "Confirm", onPressed:  currentPin.length == 6
                          ? () {
                              context.read<AuthCubit>().loginWithPin(
                                currentPin,
                              );
                            }
                          : null, isValid: currentPin.length == 6,)
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
