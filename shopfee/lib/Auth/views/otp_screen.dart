import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:shopfee/Auth/cubit/auth_cubit.dart';
import 'package:shopfee/Auth/views/create_pin_screen.dart';
import 'package:shopfee/Auth/widget/custom_appar.dart';
import 'package:shopfee/Auth/widget/disablebutton.dart';
import 'package:shopfee/screen_unit.dart';

class OtpScreen extends StatefulWidget {
  final String phone;

  const OtpScreen({super.key, required this.phone});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  String currentOtp = '';
  bool canResend = true;

  void resetOtp() {
    setState(() {
      currentOtp = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is OtpSuccess) {
          if (!mounted) return;

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const CreatePinScreen()),
          );
        }

        if (state is OtpError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        }
      },

      builder: (context, state) {
        final isLoading = state is OtpLoading;

        return ModalProgressHUD(
          inAsyncCall: isLoading,
          color: Colors.black,
          opacity: 0.3,
          progressIndicator: const CircularProgressIndicator(
            color: Color(0xff4E3D30),
          ),

          child: Scaffold(
            backgroundColor: const Color(0xffFEFEFE),

            appBar: CustomAppBar(title: 'Confirm OTP code'),

            body: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: ScreenUnit.height / 15),

                  Text(
                    widget.phone,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w500,
                      color: Color(0xff3C3C3C),
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    "Enter the 6-digit OTP code that has been sent from SMS \nto complete your account registration",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: Color(0xff3C3C3C)),
                  ),

                  const SizedBox(height: 32),

                  PinCodeTextField(
                    key: ValueKey(currentOtp.isEmpty), 
                    appContext: context,
                    length: 6,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    pinTheme: PinTheme(
                      shape: PinCodeFieldShape.box,
                      borderRadius: BorderRadius.circular(12),
                      fieldHeight: 70,
                      fieldWidth: 50,
                      activeFillColor: Colors.white,
                      inactiveFillColor: const Color(0xffF5F5F5),
                      selectedFillColor: Colors.white,
                      activeColor: const Color(0xff5D4037),
                      inactiveColor: const Color(0xffF0F0F0),
                      selectedColor: const Color(0xff5D4037),
                    ),
                    enableActiveFill: true,

                    onChanged: (value) {
                      setState(() {
                        currentOtp = value;
                      });
                    },

                    onCompleted: (otp) {
                      setState(() {
                        currentOtp = otp;
                      });
                    },
                  ),

                  const SizedBox(height: 16),

                  /// 🔁 RESEND OTP
                  TextButton(
                    onPressed: canResend
                        ? () async {
                            setState(() => canResend = false);

                            resetOtp();

                            context.read<AuthCubit>().loginSendOtp(
                              widget.phone,
                            );

                            await Future.delayed(const Duration(seconds: 30));

                            if (!mounted) return;

                            setState(() => canResend = true);
                          }
                        : null,
                    child: RichText(
                      text: TextSpan(
                        children: [
                          const TextSpan(
                            text: "Haven't got the confirmation code yet? ",
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          TextSpan(
                            text: canResend ? "Resend OTP" : "Wait 30s...",
                            style: const TextStyle(
                              color: Color(0xff03539E),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const Spacer(),

                  /// ✅ CONFIRM BUTTON
                  SizedBox(
                    width: double.infinity,
                    child: Disablebutton(
                      text: "Confirm",
                      isValid: currentOtp.length == 6,
                      onPressed: () {
                        context.read<AuthCubit>().verifyOtp(currentOtp);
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
