import 'package:flutter/material.dart';
import 'package:whatsapp/core/utils/constants/app_constants.dart';
import 'package:whatsapp/features/login/presentation/views/widgets/build_footer_section.dart';
import 'package:whatsapp/features/login/presentation/views/widgets/build_social_row.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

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
                        title: AppLocalizations.of(context)!.mainLinks,
                        links: [
                          {
                            'title': AppLocalizations.of(context)!.home,
                            'url': 'https://o6u.edu.eg/default.aspx',
                          },
                          {
                            'title': AppLocalizations.of(context)!.aboutO6u,
                            'url':
                                'https://o6u.edu.eg/dpagesuni.aspx?FactId=0&id=598',
                          },
                          {
                            'title': AppLocalizations.of(context)!.contactUs,
                            'url':
                                'https://o6u.edu.eg/dpagesuni.aspx?FactId=0&id=935',
                          },
                        ],
                      ),
                      buildFooterSection(
                        title: AppLocalizations.of(context)!.faculties,
                        links: [
                          {
                            'title': AppLocalizations.of(context)!.engineering,
                            'url': AppConstants.engFacultyUrl,
                          },
                          {
                            'title': AppLocalizations.of(context)!.medicine,
                            'url': 'https://o6u.edu.eg/Faculties.aspx?FactId=2',
                          },
                          {
                            'title': AppLocalizations.of(context)!.pharmacy,
                            'url':
                                'https://o6u.edu.eg/Faculties.aspx?FactId=10',
                          },
                          {
                            'title': AppLocalizations.of(context)!.dentistry,
                            'url':
                                'https://o6u.edu.eg/Faculties.aspx?FactId=11',
                          },
                          {
                            'title': AppLocalizations.of(
                              context,
                            )!.appliedHealth,
                            'url':
                                'https://o6u.edu.eg/Faculties.aspx?FactId=12',
                          },
                        ],
                      ),
                      buildFooterSection(
                        title: '',
                        links: [
                          {
                            'title': AppLocalizations.of(
                              context,
                            )!.languagesTranslation,
                            'url':
                                'https://o6u.edu.eg/Faculties.aspx?FactId=18',
                          },
                          {
                            'title': AppLocalizations.of(
                              context,
                            )!.physicalTherapy,
                            'url':
                                'https://o6u.edu.eg/Faculties.aspx?FactId=13',
                          },
                          {
                            'title': AppLocalizations.of(
                              context,
                            )!.informationTechnology,
                            'url':
                                'https://o6u.edu.eg/Faculties.aspx?FactId=14',
                          },
                          {
                            'title': AppLocalizations.of(context)!.appliedArts,
                            'url':
                                'https://o6u.edu.eg/Faculties.aspx?FactId=15',
                          },
                          {
                            'title': AppLocalizations.of(context)!.mediaMass,
                            'url':
                                'https://o6u.edu.eg/Faculties.aspx?FactId=16',
                          },
                        ],
                      ),
                      buildFooterSection(
                        title: '',
                        links: [
                          {
                            'title': AppLocalizations.of(context)!.nursing,
                            'url':
                                'https://o6u.edu.eg/Faculties.aspx?FactId=41',
                          },
                          {
                            'title': AppLocalizations.of(context)!.tourism,
                            'url':
                                'https://o6u.edu.eg/Faculties.aspx?FactId=21',
                          },
                          {
                            'title': AppLocalizations.of(context)!.economics,
                            'url':
                                'https://o6u.edu.eg/Faculties.aspx?FactId=17',
                          },
                          {
                            'title': AppLocalizations.of(context)!.education,
                            'url':
                                'https://o6u.edu.eg/Faculties.aspx?FactId=19',
                          },
                          {
                            'title': AppLocalizations.of(
                              context,
                            )!.universityCenter,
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
                        title: AppLocalizations.of(context)!.mainLinks,
                        links: [
                          {
                            'title': AppLocalizations.of(context)!.home,
                            'url': 'https://o6u.edu.eg/default.aspx',
                          },
                          {
                            'title': AppLocalizations.of(context)!.aboutO6u,
                            'url':
                                'https://o6u.edu.eg/dpagesuni.aspx?FactId=0&id=598',
                          },
                          {
                            'title': AppLocalizations.of(context)!.contactUs,
                            'url':
                                'https://o6u.edu.eg/dpagesuni.aspx?FactId=0&id=935',
                          },
                        ],
                      ),
                      const SizedBox(height: 30),
                      buildFooterSection(
                        title: AppLocalizations.of(context)!.faculties,
                        links: [
                          {
                            'title': AppLocalizations.of(context)!.engineering,
                            'url': AppConstants.engFacultyUrl,
                          },
                          {
                            'title': AppLocalizations.of(context)!.medicine,
                            'url': 'https://o6u.edu.eg/Faculties.aspx?FactId=2',
                          },
                          {
                            'title': AppLocalizations.of(context)!.pharmacy,
                            'url':
                                'https://o6u.edu.eg/Faculties.aspx?FactId=10',
                          },
                          {
                            'title': AppLocalizations.of(context)!.dentistry,
                            'url':
                                'https://o6u.edu.eg/Faculties.aspx?FactId=11',
                          },
                        ],
                      ),
                    ],
                  ),

            const SizedBox(height: 50),

            // الصف الخاص بالسوشيال ميديا
            Center(child: buildSocialRow(context)),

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
