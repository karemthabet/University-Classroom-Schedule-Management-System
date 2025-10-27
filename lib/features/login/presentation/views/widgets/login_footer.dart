import 'package:flutter/material.dart';
import 'package:whatsapp/core/utils/constants/app_constants.dart';
import 'package:whatsapp/features/login/presentation/views/widgets/build_footer_section.dart';
import 'package:whatsapp/features/login/presentation/views/widgets/build_social_row.dart';

class LoginFooter extends StatelessWidget {
  const LoginFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: const Color.fromARGB(255, 23, 79, 119),
      alignment: Alignment.center,
      child: Container(
        width: 1200,
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                buildFooterSection(
                  title: 'MAIN LINKS',
                  links: [
                    {'title': 'Home', 'url': 'https://o6u.edu.eg/default.aspx'},
                    {
                      'title': 'About O6U',
                      'url':
                          'https://o6u.edu.eg/dpagesuni.aspx?FactId=0&id=598',
                    },
                    {
                      'title': 'Contact Us',
                      'url':
                          'https://o6u.edu.eg/dpagesuni.aspx?FactId=0&id=935',
                    },
                  ],
                ),

                const SizedBox(width: 63),
                buildFooterSection(
                  title: 'FACULTIES',
                  links: [
                    {
                      'title': 'Faculty of Engineering',
                      'url': AppConstants.engFacultyUrl,
                    },
                    {
                      'title': 'Faculty of Medicine',
                      'url': 'https://o6u.edu.eg/Faculties.aspx?FactId=2',
                    },
                    {
                      'title': 'Faculty of Pharmacy',
                      'url': 'https://o6u.edu.eg/Faculties.aspx?FactId=10',
                    },
                    {
                      'title': 'Faculty of Dentistry',
                      'url': 'https://o6u.edu.eg/Faculties.aspx?FactId=11',
                    },
                    {
                      'title': 'Faculty of Applied Health',
                      'url': 'https://o6u.edu.eg/Faculties.aspx?FactId=12',
                    },
                  ],
                ),
                const SizedBox(width: 40),
                buildFooterSection(
                  title: '',
                  links: [
                    {
                      'title': 'Faculty of Languages & Translation',
                      'url': 'https://o6u.edu.eg/Faculties.aspx?FactId=18',
                    },
                    {
                      'title': 'Faculty of Physical Therapy',
                      'url': 'https://o6u.edu.eg/Faculties.aspx?FactId=13',
                    },
                    {
                      'title': 'Faculty of Information',
                      'url': 'https://o6u.edu.eg/Faculties.aspx?FactId=14',
                    },
                    {
                      'title': 'Faculty of Applied Arts',
                      'url': 'https://o6u.edu.eg/Faculties.aspx?FactId=15',
                    },
                    {
                      'title': 'Faculty of Media & Mass',
                      'url': 'https://o6u.edu.eg/Faculties.aspx?FactId=16',
                    },
                  ],
                ),
                const SizedBox(width: 40),
                buildFooterSection(
                  title: '',
                  links: [
                    {
                      'title': 'Faculty of Nursing',
                      'url': 'https://o6u.edu.eg/Faculties.aspx?FactId=41',
                    },
                    {
                      'title': 'Faculty of Tourism',
                      'url': 'https://o6u.edu.eg/Faculties.aspx?FactId=21',
                    },
                    {
                      'title': 'Faculty of Economics',
                      'url': 'https://o6u.edu.eg/Faculties.aspx?FactId=17',
                    },
                    {
                      'title': 'Faculty of Education',
                      'url': 'https://o6u.edu.eg/Faculties.aspx?FactId=19',
                    },
                    {
                      'title': 'University',
                      'url': 'https://o6u.edu.eg/Faculties.aspx?FactId=40',
                    },
                  ],
                ),
              ],
            ),
            const SizedBox(height: 50),
            buildSocialRow(),
          ],
        ),
      ),
    );
  }
}
