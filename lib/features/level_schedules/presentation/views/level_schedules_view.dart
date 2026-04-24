import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:whatsapp/core/services/setup_service_locator.dart';
import 'package:whatsapp/features/faculty_management/presentation/manager/faculty_management_cubit.dart';
import 'package:whatsapp/features/level_schedules/presentation/manager/level_schedules_cubit.dart';
import 'widgets/level_schedules_body.dart';

class LevelSchedulesView extends StatelessWidget {
  const LevelSchedulesView({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => getIt<LevelSchedulesCubit>()),
        BlocProvider.value(value: getIt<FacultyManagementCubit>()),
      ],
      child: const Scaffold(
        body: LevelSchedulesBody(),
      ),
    );
  }
}
