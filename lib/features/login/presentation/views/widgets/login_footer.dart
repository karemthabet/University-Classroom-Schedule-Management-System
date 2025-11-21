import 'package:flutter/material.dart';
import 'package:whatsapp/core/utils/constants/app_constants.dart';
import 'package:whatsapp/features/login/presentation/views/widgets/build_footer_section.dart';
import 'package:whatsapp/features/login/presentation/views/widgets/build_social_row.dart';

class LoginFooter extends StatelessWidget {
  const LoginFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 800;

    return Container(
      width: double.infinity,
      color: const Color(0xFF174F77),
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
      alignment: Alignment.center,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: Column(
          crossAxisAlignment: isWide
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.center,
          children: [
            // الأقسام الأساسية
            isWide
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      buildFooterSection(
                        title: 'MAIN LINKS',
                        links: [
                          {
                            'title': 'Home',
                            'url': 'https://o6u.edu.eg/default.aspx',
                          },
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
                      buildFooterSection(
                        title: 'FACULTIES',
                        links: [
                          {
                            'title': 'Engineering',
                            'url': AppConstants.engFacultyUrl,
                          },
                          {
                            'title': 'Medicine',
                            'url': 'https://o6u.edu.eg/Faculties.aspx?FactId=2',
                          },
                          {
                            'title': 'Pharmacy',
                            'url':
                                'https://o6u.edu.eg/Faculties.aspx?FactId=10',
                          },
                          {
                            'title': 'Dentistry',
                            'url':
                                'https://o6u.edu.eg/Faculties.aspx?FactId=11',
                          },
                          {
                            'title': 'Applied Health',
                            'url':
                                'https://o6u.edu.eg/Faculties.aspx?FactId=12',
                          },
                        ],
                      ),
                      buildFooterSection(
                        title: '',
                        links: [
                          {
                            'title': 'Languages & Translation',
                            'url':
                                'https://o6u.edu.eg/Faculties.aspx?FactId=18',
                          },
                          {
                            'title': 'Physical Therapy',
                            'url':
                                'https://o6u.edu.eg/Faculties.aspx?FactId=13',
                          },
                          {
                            'title': 'Information Technology',
                            'url':
                                'https://o6u.edu.eg/Faculties.aspx?FactId=14',
                          },
                          {
                            'title': 'Applied Arts',
                            'url':
                                'https://o6u.edu.eg/Faculties.aspx?FactId=15',
                          },
                          {
                            'title': 'Media & Mass',
                            'url':
                                'https://o6u.edu.eg/Faculties.aspx?FactId=16',
                          },
                        ],
                      ),
                      buildFooterSection(
                        title: '',
                        links: [
                          {
                            'title': 'Nursing',
                            'url':
                                'https://o6u.edu.eg/Faculties.aspx?FactId=41',
                          },
                          {
                            'title': 'Tourism',
                            'url':
                                'https://o6u.edu.eg/Faculties.aspx?FactId=21',
                          },
                          {
                            'title': 'Economics',
                            'url':
                                'https://o6u.edu.eg/Faculties.aspx?FactId=17',
                          },
                          {
                            'title': 'Education',
                            'url':
                                'https://o6u.edu.eg/Faculties.aspx?FactId=19',
                          },
                          {
                            'title': 'University Center',
                            'url':
                                'https://o6u.edu.eg/Faculties.aspx?FactId=40',
                          },
                        ],
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      buildFooterSection(
                        title: 'MAIN LINKS',
                        links: [
                          {
                            'title': 'Home',
                            'url': 'https://o6u.edu.eg/default.aspx',
                          },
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
                      const SizedBox(height: 30),
                      buildFooterSection(
                        title: 'FACULTIES',
                        links: [
                          {
                            'title': 'Engineering',
                            'url': AppConstants.engFacultyUrl,
                          },
                          {
                            'title': 'Medicine',
                            'url': 'https://o6u.edu.eg/Faculties.aspx?FactId=2',
                          },
                          {
                            'title': 'Pharmacy',
                            'url':
                                'https://o6u.edu.eg/Faculties.aspx?FactId=10',
                          },
                          {
                            'title': 'Dentistry',
                            'url':
                                'https://o6u.edu.eg/Faculties.aspx?FactId=11',
                          },
                        ],
                      ),
                    ],
                  ),

            const SizedBox(height: 50),

            // الصف الخاص بالسوشيال ميديا
            Center(child: buildSocialRow()),

            const SizedBox(height: 20),
            const Divider(color: Colors.white38, thickness: 0.5),
            const SizedBox(height: 10),
            const Center(
              child: Text(
                '© 2025 October 6 University. All rights reserved.',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
