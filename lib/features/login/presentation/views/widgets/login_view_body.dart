import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/Cached/get_storage.dart';
import 'package:whatsapp/core/helper/app_snack_bar.dart';
import 'package:whatsapp/core/utils/assets/app_assets.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/utils/constants/app_constants.dart';
import 'package:whatsapp/core/utils/routers/routes_name.dart';
import 'package:whatsapp/core/widgets/custom_text_form_field.dart';
import 'package:whatsapp/core/widgets/general_button.dart';
import 'package:whatsapp/core/widgets/general_loading.dart';
import 'package:whatsapp/core/widgets/password_field.dart';
import 'package:whatsapp/features/login/data/models/login_request_model.dart';
import 'package:whatsapp/features/login/presentation/cubit/login_cubit.dart';
import 'package:whatsapp/features/login/presentation/cubit/login_state.dart';
import 'package:whatsapp/features/login/presentation/views/widgets/login_footer.dart';
import 'package:whatsapp/features/login/presentation/views/widgets/login_header.dart';

class LoginViewBody extends StatefulWidget {
  const LoginViewBody({super.key});

  @override
  State<LoginViewBody> createState() => _LoginViewBodyState();
}

class _LoginViewBodyState extends State<LoginViewBody> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  AutovalidateMode autovalidateMode = AutovalidateMode.disabled;

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final FocusNode emailFocusNode = FocusNode();
  final FocusNode passwordFocusNode = FocusNode();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    emailFocusNode.dispose();
    passwordFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseTextStyle = GoogleFonts.poppins();

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        body: Stack(
          children: [
            // خلفية
            SizedBox.expand(
              child: Image.asset(AppAssets.backgroundImage, fit: BoxFit.cover),
            ),

            // طبقة شفافة
            Container(color: Colors.black.withOpacity(0.3)),

            // المحتوى
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 32,
                ),
                child: Form(
                  key: formKey,
                  autovalidateMode: autovalidateMode,
                  child: Column(
                    children: [
                      LoginHeader(onMenuTap: () {}),
                      const SizedBox(height: 50),

                      // صندوق تسجيل الدخول
                      Container(
                        width:
                            MediaQuery.of(context).size.width < 700
                                ? double.infinity
                                : 500,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 40,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.96),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: Colors.grey.shade200),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 20,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              'Welcome to October 6 University',
                              textAlign: TextAlign.center,
                              style: baseTextStyle.copyWith(
                                fontWeight: FontWeight.w800,
                                fontSize: 24,
                                color: const Color(0xFF174F77),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Login to continue',
                              style: baseTextStyle.copyWith(
                                fontWeight: FontWeight.w500,
                                fontSize: 16,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 35),
                            CustomTextFormField(
                              controller: emailController,
                              textInputAction: TextInputAction.next,
                              focusNode: emailFocusNode,
                              onFieldSubmitted:
                                  (_) => FocusScope.of(
                                    context,
                                  ).requestFocus(passwordFocusNode),
                              hintText: 'Enter your User Name',
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter your User Name';
                                } else if (value.length < 3) {
                                  return 'User Name must be at least 3 characters';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 24),
                            PasswordField(
                              controller: passwordController,
                              focusNode: passwordFocusNode,
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (_) => handleLoginRequest(),
                              hintText: 'Enter your password',
                              obscureColor: AppColors.black,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter your password';
                                } else if (value.length < 6) {
                                  return 'Password must be at least 6 characters';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 40),

                            BlocConsumer<LoginCubit, LoginStates>(
                              listener: (context, state) {
                                if (state is LoginFailure) {
                                  AppSnackBar.error(
                                    context,
                                    state.failure.errMessage,
                                  );
                                } else if (state is LoginSuccess) {
                                  AppSnackBar.success(
                                    context,
                                    'Login Successfully',
                                  ).then((_) {
                                    if (context.mounted) {
                                      final role = GetStoragePrefs.read(
                                        AppConstants.role,
                                      );
                                      if (role == 'UniversityAdmin') {
                                        Navigator.pushReplacementNamed(
                                          context,
                                          Routes.facultyadmin,
                                        );
                                      } else {
                                        Navigator.pushReplacementNamed(
                                          context,
                                          Routes.requests,
                                        );
                                      }
                                    }
                                  });
                                }
                              },
                              builder: (context, state) {
                                if (state is LoginLoading  ) {
                                  return const Center(
                                    child: GeneralLoading(
                                      color: Color(0xFF174F77),
                                    ),
                                  );
                                }
                                return GeneralButton(
                                  text: 'Login',
                                  textColor: Colors.white,
                                  backgroundColor: const Color(0xFF174F77),
                                  onPressed: handleLoginRequest,
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 60),
                      const LoginFooter(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void handleLoginRequest() {
    if (formKey.currentState!.validate()) {
      final loginRequestModel = LoginRequestModel(
        userName: emailController.text.trim(),
        password: passwordController.text.trim(),
      );
      context.read<LoginCubit>().login(loginRequest: loginRequestModel);
    } else {
      setState(() {
        autovalidateMode = AutovalidateMode.always;
      });
    }
  }
}
