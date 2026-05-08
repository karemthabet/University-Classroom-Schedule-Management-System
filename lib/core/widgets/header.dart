import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/Cached/get_storage.dart';
import 'package:whatsapp/core/utils/constants/app_constants.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class Header extends StatelessWidget {
  final VoidCallback? onMenuTap;
  final bool isMenuOpen;

  const Header({super.key, this.onMenuTap, this.isMenuOpen = true});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 60,
      decoration: const BoxDecoration(
        color: Color(0xFFF5F6F7),
        border: Border(bottom: BorderSide(color: Color(0xFFCECECE), width: 1)),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onMenuTap,
            icon: Icon(
              isMenuOpen ? Icons.menu_open : Icons.menu,
              color: const Color(0xFF12527F),
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)!.university6October,
                  style: GoogleFonts.cairo(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: const Color.fromARGB(255, 16, 78, 122),
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'OCTOBER 6 UNIVERSITY',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF12527F),
                    height: 1.0,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 20),
            child: Row(
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      GetStoragePrefs.read(AppConstants.userName) ??
                          AppLocalizations.of(context)!.adminUser,
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                        height: 1.0,
                        color: const Color(0xFF061023),
                      ),
                    ),
                    Text(
                      GetStoragePrefs.getRole() == 'UniversityAdmin'
                          ? AppLocalizations.of(context)!.universityAdministrator
                          : (GetStoragePrefs.read(AppConstants.facultyName) ??
                              AppLocalizations.of(context)!.facultyAdministrator),
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w400,
                        fontSize: 12,
                        height: 1.0,
                        color: const Color(0xFF061023),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 12),

                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFF12527F),
                      width: 1.5,
                    ),
                  ),
                  child: const Icon(
                    Icons.person,
                    color: Color(0xFF12527F),
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
