import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:shopfee/Auth/cubit/auth_cubit.dart';
import 'package:shopfee/Auth/widget/custom_appar.dart';
import 'package:shopfee/Auth/widget/disablebutton.dart';
import 'package:shopfee/screen_unit.dart';

class CreatePinScreen extends StatefulWidget {
  const CreatePinScreen({super.key});

  @override
  State<CreatePinScreen> createState() => _CreatePinScreenState();
}

class _CreatePinScreenState extends State<CreatePinScreen> {
  String currentPin = '';
  bool showPin = false;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is PinCreated) {
          Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
        }

        if (state is PinError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        }
      },

      builder: (context, state) {
        final isLoading = state is PinLoading;

        return ModalProgressHUD(
          inAsyncCall: isLoading,
          color: Colors.black,
          opacity: 0.3,
          progressIndicator: const CircularProgressIndicator(
            color: Color(0xff4E3D30),
          ),

          child: Scaffold(
            backgroundColor: const Color(0xffFEFEFE),

            appBar: CustomAppBar(title: 'Create a PIN'),

            body: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: Column(
                children: [
                  SizedBox(height: ScreenUnit.height / 25),

                  Image.asset(
                    "assets/pin img.png",
                    height: 170,
                    fit: BoxFit.fill,
                  ),

                  const SizedBox(height: 24),

                  const Text(
                    "Finally, Your final step...",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xff4E3D30),
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    "Enter 6 numbers to keep your account safe",
                    style: TextStyle(color: Color(0xff777777), fontSize: 13),
                  ),

                  const SizedBox(height: 32),

                  /// ✅ PIN INPUT (مقرب)
                  PinCodeTextField(
                    appContext: context,
                    length: 6,
                    keyboardType: TextInputType.number,
                    obscureText: !showPin,
                    obscuringCharacter: '●',
                    animationType: AnimationType.fade,
                    textStyle: TextStyle(
                      color: showPin ? Colors.white : const Color(0xff3C3C3C),
                      fontSize: 18,
                    ),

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

                  const SizedBox(height: 8),

                  /// 👁 show/hide
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        showPin = !showPin;
                      });
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Icon(
                          showPin ? Icons.visibility : Icons.visibility_off,
                          size: 16,
                          color: const Color(0xff777777),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          showPin ? "Hide PIN" : "Show PIN",
                          style: const TextStyle(
                            color: Color(0xff777777),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),

                  /// ✅ BUTTON
                  SizedBox(
                    width: double.infinity,
                    child: Disablebutton(
                      text: "Confirm",
                      isValid: currentPin.length == 6,
                      onPressed: () {
                        context.read<AuthCubit>().createPin(currentPin);
                      },
                    ),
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
