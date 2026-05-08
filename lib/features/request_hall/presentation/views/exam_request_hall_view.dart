import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:whatsapp/core/services/setup_service_locator.dart';
import 'package:whatsapp/features/faculty_management/presentation/manager/faculty_management_cubit.dart';
import 'package:whatsapp/features/request_hall/presentation/views/widgets/exam_request_hall_body.dart';

class ExamRequestHallView extends StatelessWidget {
  const ExamRequestHallView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<FacultyManagementCubit>()..fetchLevels()..fetchInstructors()..fetchDepartments(),
      child: const ExamRequestHallBody(),
    );
  }
}
