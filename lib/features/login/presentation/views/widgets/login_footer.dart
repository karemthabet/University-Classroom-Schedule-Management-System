import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:google_fonts/google_fonts.dart';

class LoginFooter extends StatelessWidget {
  const LoginFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final baseTextStyle = GoogleFonts.poppins();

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
                SizedBox(
                  width: 240,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'MAIN LINKS',
                        style: baseTextStyle.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      //first
                      const SizedBox(height: 16),
                      _footerLink('Home', () async {
                        final url = Uri.parse(
                          'https://o6u.edu.eg/default.aspx',
                        );
                        if (await canLaunchUrl(url)) await launchUrl(url);
                      }),
                      _footerLink('About O6U', () async {
                        final url = Uri.parse(
                          'https://o6u.edu.eg/dpagesuni.aspx?FactId=0&id=598',
                        );
                        if (await canLaunchUrl(url)) await launchUrl(url);
                      }),
                      _footerLink('Contact Us', () async {
                        final url = Uri.parse(
                          'https://o6u.edu.eg/dpagesuni.aspx?FactId=0&id=935',
                        );
                        if (await canLaunchUrl(url)) await launchUrl(url);
                      }),
                    ],
                  ),
                ),

                const SizedBox(width: 63),

                //second
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'FACULTIES',
                        style: baseTextStyle.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _footerLink('Faculty of Engineering', () async {
                                  final url = Uri.parse(
                                    'https://o6u.edu.eg/Faculties.aspx?FactId=1',
                                  );
                                  if (await canLaunchUrl(url)) {
                                    await launchUrl(url);
                                  }
                                }),
                                _footerLink('Faculty of Medicine', () async {
                                  final url = Uri.parse(
                                    'https://o6u.edu.eg/Faculties.aspx?FactId=2',
                                  );
                                  if (await canLaunchUrl(url)) {
                                    await launchUrl(url);
                                  }
                                }),
                                _footerLink('Faculty of Pharmacy', () async {
                                  final url = Uri.parse(
                                    'https://o6u.edu.eg/Faculties.aspx?FactId=10',
                                  );
                                  if (await canLaunchUrl(url)) {
                                    await launchUrl(url);
                                  }
                                }),
                                _footerLink('Faculty of Dentistry', () async {
                                  final url = Uri.parse(
                                    'https://o6u.edu.eg/Faculties.aspx?FactId=11',
                                  );
                                  if (await canLaunchUrl(url)) {
                                    await launchUrl(url);
                                  }
                                }),
                                _footerLink(
                                  'Faculty of Applied Health',
                                  () async {
                                    final url = Uri.parse(
                                      'https://o6u.edu.eg/Faculties.aspx?FactId=12',
                                    );
                                    if (await canLaunchUrl(url)) {
                                      await launchUrl(url);
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 40),

                          //third
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _footerLink(
                                  'Faculty of Languages & Translation',
                                  () async {
                                    final url = Uri.parse(
                                      'https://o6u.edu.eg/Faculties.aspx?FactId=18',
                                    );
                                    if (await canLaunchUrl(url)) {
                                      await launchUrl(url);
                                    }
                                  },
                                ),
                                _footerLink(
                                  'Faculty of Physical Therapy',
                                  () async {
                                    final url = Uri.parse(
                                      'https://o6u.edu.eg/Faculties.aspx?FactId=13',
                                    );
                                    if (await canLaunchUrl(url)) {
                                      await launchUrl(url);
                                    }
                                  },
                                ),
                                _footerLink('Faculty of Information', () async {
                                  final url = Uri.parse(
                                    'https://o6u.edu.eg/Faculties.aspx?FactId=14',
                                  );
                                  if (await canLaunchUrl(url)) {
                                    await launchUrl(url);
                                  }
                                }),
                                _footerLink('Faculty of Applied Arts', () async {
                                  final url = Uri.parse(
                                    'https://o6u.edu.eg/Faculties.aspx?FactId=15',
                                  );
                                  if (await canLaunchUrl(url)) {
                                    await launchUrl(url);
                                  }
                                }),
                                _footerLink('Faculty of Media & Mass', () async {
                                  final url = Uri.parse(
                                    'https://o6u.edu.eg/Faculties.aspx?FactId=16',
                                  );
                                  if (await canLaunchUrl(url)) {
                                    await launchUrl(url);
                                  }
                                }),
                              ],
                            ),
                          ),
                          const SizedBox(width: 40),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _footerLink('Faculty of Nursing', () async {
                                  final url = Uri.parse(
                                    'https://o6u.edu.eg/Faculties.aspx?FactId=41',
                                  );
                                  if (await canLaunchUrl(url)) {
                                    await launchUrl(url);
                                  }
                                }),
                                _footerLink('Faculty of Tourism', () async {
                                  final url = Uri.parse(
                                    'https://o6u.edu.eg/Faculties.aspx?FactId=21',
                                  );
                                  if (await canLaunchUrl(url)) {
                                    await launchUrl(url);
                                  }
                                }),
                                _footerLink('Faculty of Economics', () async {
                                  final url = Uri.parse(
                                    'https://o6u.edu.eg/Faculties.aspx?FactId=17',
                                  );
                                  if (await canLaunchUrl(url)) {
                                    await launchUrl(url);
                                  }
                                }),
                                _footerLink('Faculty of Education', () async {
                                  final url = Uri.parse(
                                    'https://o6u.edu.eg/Faculties.aspx?FactId=19',
                                  );
                                  if (await canLaunchUrl(url)) {
                                    await launchUrl(url);
                                  }
                                }),
                                _footerLink('University', () async {
                                  final url = Uri.parse(
                                    'https://o6u.edu.eg/Faculties.aspx?FactId=40',
                                  );
                                  if (await canLaunchUrl(url)) {
                                    await launchUrl(url);
                                  }
                                }),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 50),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () async {
                        final url = Uri.parse(
                          'https://www.facebook.com/share/14Sr4AV4n7r/?mibextid=wwXIfr',
                        );
                        if (await canLaunchUrl(url)) await launchUrl(url);
                      },
                      icon: const FaIcon(
                        FontAwesomeIcons.facebook,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 16),
                    IconButton(
                      onPressed: () async {
                        final url = Uri.parse(
                          'https://o6u.edu.eg/default.aspx?id=70',
                        );
                        if (await canLaunchUrl(url)) await launchUrl(url);
                      },
                      icon: const FaIcon(
                        FontAwesomeIcons.instagram,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 16),
                    IconButton(
                      onPressed: () async {
                        final url = Uri.parse(
                          'https://x.com/o6university?s=11&t=p4BoT-i5lgbTLZCD0F3chA',
                        );
                        if (await canLaunchUrl(url)) await launchUrl(url);
                      },
                      icon: const FaIcon(
                        FontAwesomeIcons.twitter,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 16),
                    IconButton(
                      onPressed: () async {
                        final url = Uri.parse(
                          'https://www.linkedin.com/school/october-6-university/',
                        );
                        if (await canLaunchUrl(url)) await launchUrl(url);
                      },
                      icon: const FaIcon(
                        FontAwesomeIcons.linkedin,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),

                // Logo
                Row(
                  children: [
                    Image.asset('assets/images/logo.png', height: 50),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'جامعة 6 أكتوبر',
                          style: baseTextStyle.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        Text(
                          'OCTOBER 6 UNIVERSITY',
                          style: baseTextStyle.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

Widget _footerLink(String text, Future<void> Function() onTap) {
  return InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Text(
        text,
        style: const TextStyle(color: Colors.white70, fontSize: 13),
      ),
    ),
  );
}
