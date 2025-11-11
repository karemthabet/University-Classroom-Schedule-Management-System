import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:whatsapp/core/services/setup_service_locator.dart';
import 'package:whatsapp/features/login/presentation/cubit/login_cubit.dart';

import 'package:whatsapp/features/login/presentation/views/widgets/login_view_body.dart';

class LoginView extends StatelessWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<LoginCubit>(),
      child: const Scaffold(body: LoginViewBody()),
    );
  }
}
