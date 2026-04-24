import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:whatsapp/core/services/setup_service_locator.dart';
import 'package:whatsapp/features/create_schedule/presentation/manager/create_schedule_cubit.dart';
import 'package:whatsapp/features/create_schedule/presentation/views/widgets/create_schedule_body.dart';
import 'package:whatsapp/features/faculty_management/presentation/manager/faculty_management_cubit.dart';

class CreateScheduleView extends StatelessWidget {
  const CreateScheduleView({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => getIt<CreateScheduleCubit>()),
        BlocProvider(create: (context) => getIt<FacultyManagementCubit>()),
      ],
      child: const CreateScheduleBody(),
    );
  }
}
