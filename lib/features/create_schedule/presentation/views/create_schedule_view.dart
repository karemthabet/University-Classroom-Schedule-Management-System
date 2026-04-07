import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:whatsapp/features/create_schedule/presentation/manager/create_schedule_cubit.dart';
import 'package:whatsapp/features/create_schedule/presentation/views/widgets/create_schedule_body.dart';

class CreateScheduleView extends StatelessWidget {
  const CreateScheduleView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CreateScheduleCubit(),
      child: const CreateScheduleBody(),
    );
  }
}
