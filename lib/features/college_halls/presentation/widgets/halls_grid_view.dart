import 'package:flutter/material.dart';
import 'package:whatsapp/features/college_halls/presentation/widgets/custom_hall_details_card.dart';

class HallsGridView extends StatelessWidget {
  const HallsGridView({super.key});

  @override
  Widget build(BuildContext context) {
    final halls = [
      {
        'number': 'A101',
        'capacity': '50',
        'type': 'Lecture',
        'faculty': 'Engineering',
        'location': 'Building 2, Floor 1',
      },
      {
        'number': 'B202',
        'capacity': '30',
        'type': 'Lab',
        'faculty': 'Computer Science',
        'location': 'Building 3, Floor 2',
      },
      {
        'number': 'C303',
        'capacity': '80',
        'type': 'Seminar',
        'faculty': 'Medicine',
        'location': 'Building 1, Floor 3',
      },
      {
        'number': 'D404',
        'capacity': '40',
        'type': 'Lecture',
        'faculty': 'Law',
        'location': 'Building 5, Floor 4',
      },
      {
        'number': 'E505',
        'capacity': '60',
        'type': 'Lab',
        'faculty': 'Science',
        'location': 'Building 4, Floor 5',
      },
    ];

    return GridView.builder(
      itemCount: halls.length,
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.2,
      ),
      itemBuilder: (context, index) {
        final hall = halls[index];
        return CustomHallDetailsCard(
          hallNumber: hall['number']!,
          capacity: hall['capacity']!,
          type: hall['type']!,
          faculty: hall['faculty']!,
          location: hall['location']!,
        );
      },
    );
  }
}
