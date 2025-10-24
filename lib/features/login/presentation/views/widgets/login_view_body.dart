import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:university_hall_system/core/utils/routers/routes.dart';
import 'package:university_hall_system/features/login/presentation/views/widgets/login_footer.dart';
import 'package:university_hall_system/features/login/presentation/views/widgets/login_header.dart';


class LoginViewBody extends StatefulWidget {
  const LoginViewBody({super.key});

  @override
  State<LoginViewBody> createState() => _LoginViewBodyState();
}

class _LoginViewBodyState extends State<LoginViewBody> {
  bool _obscurePassword = true;

  @override
  Widget build(BuildContext context) {
    final baseTextStyle = GoogleFonts.poppins();

    return Scaffold(
      body: Stack(
        children: [
          SizedBox.expand(
            child: Image.asset(
              'assets/images/background.jpg',
              fit: BoxFit.cover,
            ),
          ),

          Container(color: Colors.black.withOpacity(0.25)),

          SingleChildScrollView(
            child: Column(
              children: [
                 LoginHeader(
                  onMenuTap: () {}
                ),
                const SizedBox(height: 60),
                Center(
                  child: Container(
                    width: 558,
                    height: 460,
                    padding: const EdgeInsets.fromLTRB(8, 24, 8, 24),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F6F7),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFCECECE)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(height: 8),
                        Text(
                          'Welcome to October 6 University\nLogin to continue',
                          textAlign: TextAlign.center,
                          style: baseTextStyle.copyWith(
                            fontWeight: FontWeight.w800,
                            fontSize: 20,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 35),
                        SizedBox(
                          width: 384,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              TextField(
                                decoration: InputDecoration(
                                  labelText: 'User Name',
                                  hintText: 'Enter your user name',
                                  labelStyle: baseTextStyle,
                                  hintStyle: baseTextStyle,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 24),
                              TextField(
                                obscureText: _obscurePassword,
                                decoration: InputDecoration(
                                  labelText: 'Password',
                                  hintText: 'Enter your password',
                                  labelStyle: baseTextStyle,
                                  hintStyle: baseTextStyle,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_off
                                          : Icons.visibility,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _obscurePassword = !_obscurePassword;
                                      });
                                    },
                                  ),
                                ),
                              ),
                              const SizedBox(height: 32),

                              SizedBox(
                                height: 56,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF12527F),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  onPressed: () {
                                    Navigator.pushNamed(context, Routes.home);
                                  },
                                  child: Text(
                                    'Login',
                                    style: baseTextStyle.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 50),
                const LoginFooter(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
