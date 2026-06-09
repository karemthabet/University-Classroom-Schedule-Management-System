import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:whatsapp/core/utils/assets/app_assets.dart';

class DeveloperInfo {
  final String name;
  final String nameAr;
  final String role;
  final String roleAr;
  final String bio;
  final String bioAr;
  final String linkedinUrl;
  final String imagePath;
  final Color themeColor;

  DeveloperInfo({
    required this.name,
    required this.nameAr,
    required this.role,
    required this.roleAr,
    required this.bio,
    required this.bioAr,
    required this.linkedinUrl,
    required this.imagePath,
    required this.themeColor,
  });
}

class DevelopersView extends StatelessWidget {
  const DevelopersView({super.key});

  @override
  Widget build(BuildContext context) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final screenWidth = MediaQuery.of(context).size.width;

    final List<DeveloperInfo> developers = [
      DeveloperInfo(
        name: 'Kareem Thabet',
        nameAr: 'كريم ثابت',
        role: 'Software Engineer | Flutter Developer',
        roleAr: 'مهندس برمجيات | مطور فلاتر',
        bio:
            'Flutter lead developer responsible for cross-platform app architecture, state management, and building high-performance interactive interfaces.',
        bioAr:
            'مهندس واجهات ومطور فلاتر مسؤول عن هيكلة التطبيق، إدارة الحالة، وبناء واجهات مستخدم تفاعلية عالية الأداء.',
        linkedinUrl: 'https://www.linkedin.com/in/kareem-thabet/',
        imagePath: 'assets/images/kareem.jpeg',
        themeColor: const Color(0xFF0EA5E9), // Cyan/Blue
      ),
      DeveloperInfo(
        name: 'Tarek Elsabagh',
        nameAr: 'طارق الصباغ',
        role: 'Backend Developer',
        roleAr: 'مطور خادم وبنية تحتية',
        bio:
            'Core backend engineer designing REST APIs, database architecture, security optimization, and system integration.',
        bioAr:
            'مطور خادم مسؤول عن بناء الواجهات البرمجية REST APIs، حماية الخوادم وتصميم قواعد البيانات بكفاءة عالية.',
        linkedinUrl: 'https://www.linkedin.com/in/tarekmmdoh',
        imagePath: 'assets/images/tareq.jpeg',
        themeColor: const Color(0xFF8B5CF6), // Purple
      ),
      DeveloperInfo(
        name: 'Farah Mohamed Gharieb',
        nameAr: 'فرح محمد غريب',
        role: 'Flutter Developer',
        roleAr: 'مطورة تطبيقات فلاتر',
        bio:
            'Flutter developer focused on implementing responsive layouts, smooth interactive widgets, and seamless feature integration.',
        bioAr:
            'مطورة فلاتر متخصصة في بناء وتطوير العناصر التفاعلية والواجهات المتجاوبة والربط البرمجي للميزات المختلفة.',
        linkedinUrl: 'https://www.linkedin.com/in/farah-gharieb-141628281/',
        imagePath: 'assets/images/farah.jpeg',
        themeColor: const Color(0xFF06B6D4), // Light Teal
      ),
      DeveloperInfo(
        name: 'Seham Elmaghraby',
        nameAr: 'سهام المغربى ',
        role: 'Backend Engineer',
        roleAr: 'مهندسة برمجيات خلفية',
        bio:
            'Backend developer specializing in business logic implementation, database management, and system flow testing.',
        bioAr:
            'مهندسة برمجيات خلفية متخصصة في كتابة منطق النظام البرمجي، وإدارة قواعد البيانات واختبار تكامل النظم.',
        linkedinUrl: 'https://www.linkedin.com/in/seham-elmaghraby/',
        imagePath: 'assets/images/seham.jpeg',
        themeColor: const Color(0xFF0D9488), // Teal
      ),
      DeveloperInfo(
        name: 'Ziad Ahmed Lasheen',
        nameAr: 'زياد أحمد لاشين',
        role: 'Generative AI Engineer',
        roleAr: 'مهندس ذكاء اصطناعي توليدي',
        bio:
            'AI specialist developing generative models, advanced scheduling optimization algorithms, and smart hall assistants.',
        bioAr:
            'أخصائي ذكاء اصطناعي مسؤول عن تطوير نماذج الذكاء الاصطناعي التوليدي وخوارزميات جدولة وحجز القاعات الذكية.',
        linkedinUrl: 'https://www.linkedin.com/in/ziad-lasheen-b1ba44274',
        imagePath: 'assets/images/ziad.jpeg',
        themeColor: const Color(0xFF10B981), // Emerald
      ),
      DeveloperInfo(
        name: 'Menna Allah Ahmed Hassan',
        nameAr: 'منة الله أحمد حسن',
        role: 'User Interface Designer',
        roleAr: 'مصممة واجهات المستخدم',
        bio:
            'UI/UX Designer creating intuitive, aesthetic, and user-centered design systems, layouts, and interactive screen flows.',
        bioAr:
            'مصممة واجهات وتجربة المستخدم، مسؤولة عن ابتكار وتصميم النظم البصرية وتدفق الشاشات لضمان سهولة الاستخدام.',
        linkedinUrl: 'https://www.linkedin.com/in/menna-ahmed-5189a5356/',
        imagePath: 'assets/images/menna.jpeg',
        themeColor: const Color(0xFFEC4899), // Pink
      ),
      DeveloperInfo(
        name: 'Saleh Mohammed',
        nameAr: 'صالح محمد',
        role: 'Data scientist | ML engineer',
        roleAr: 'عالم بيانات | مهندس تعلم آلي',
        bio:
            'Data scientist and Machine Learning engineer designing data models, analytics systems, and predictive algorithms.',
        bioAr:
            'عالم بيانات ومهندس تعلم آلي متخصص في تصميم نماذج البيانات، الأنظمة التحليلية، وخوارزميات التنبؤ الذكية.',
        linkedinUrl: 'https://www.linkedin.com/in/saleh-mohammed-32b086244/',
        imagePath: 'assets/images/saleh.jpeg',
        themeColor: const Color(0xFFF59E0B), // Amber/Orange
      ),
      DeveloperInfo(
        name: 'Mariam Mohamed',
        nameAr: 'مريم محمد',
        role: 'Software Engineer',
        roleAr: 'مهندسة برمجيات',
        bio:
            'Software engineer responsible for ensuring system reliability, code quality, testing automation, and user interface consistency.',
        bioAr:
            'مهندسة برمجيات مسؤولة عن ضمان استقرار النظام، جودة الأكواد، أتمتة الاختبارات، ومطابقة التصاميم البرمجية.',
        linkedinUrl: 'https://www.linkedin.com/in/mariam-s-5a8b17293/',
        imagePath: 'assets/images/mariam.png',
        themeColor: const Color(0xFFF43F5E), // Rose
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF070B13),
      body: Stack(
        children: [
          // Background Image
          SizedBox.expand(
            child: Image.asset(AppAssets.backgroundImage, fit: BoxFit.cover),
          ),
          // Dark Overlay
          Container(color: const Color(0xFF070B13).withOpacity(0.82)),
          // Glowing Ambient Auroras
          Positioned(
            top: -150,
            right: -100,
            child: Container(
              width: 500,
              height: 500,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF1E3A8A).withOpacity(0.4),
              ),
            ),
          ),
          Positioned(
            bottom: -150,
            left: -100,
            child: Container(
              width: 500,
              height: 500,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF7C3AED).withOpacity(0.25),
              ),
            ),
          ),
          // Dynamic Tech Dot Grid Overlay
          Positioned.fill(child: CustomPaint(painter: DotGridPainter())),
          // Blur Effect
          Positioned.fill(
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 25.0, sigmaY: 25.0),
              child: const SizedBox.shrink(),
            ),
          ),
          // Main Scroll View
          SafeArea(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                // Top Header Row
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24.0,
                      vertical: 20.0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Back to Login Button with Hover/Scale Effect
                        const _HeaderBackButton(),
                        // O6U Brand Logo
                        Row(
                          children: [
                            Image.asset('assets/images/logo.png', height: 48),
                            const SizedBox(width: 12),
                            if (screenWidth > 600)
                              Text(
                                isAr ? 'جامعة 6 أكتوبر' : 'O6U University',
                                style: GoogleFonts.cairo(
                                  color: Colors.white.withOpacity(0.9),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  letterSpacing: 0.5,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                // Heading Info with Gradient Title
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24.0,
                      vertical: 25.0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E3A8A).withOpacity(0.4),
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: const Color(0xFF3B82F6).withOpacity(0.35),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Color(0xFF3B82F6),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Color(0xFF3B82F6),
                                      blurRadius: 8,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                isAr
                                    ? 'فريق عمل النظام المبدع'
                                    : 'CREATIVE DEVELOPMENT TEAM',
                                style: GoogleFonts.poppins(
                                  color: const Color(0xFF93C5FD),
                                  fontWeight: FontWeight.w800,
                                  fontSize: 11,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        // Gradient text for main title
                        ShaderMask(
                          shaderCallback:
                              (bounds) => const LinearGradient(
                                colors: [
                                  Color(0xFF818CF8), // Indigo
                                  Color(0xFF38BDF8), // Light Blue
                                  Color(0xFF34D399), // Emerald
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ).createShader(bounds),
                          child: Text(
                            isAr
                                ? 'فريق الإبداع والتطوير'
                                : 'Creative & Development Team',
                            style: GoogleFonts.cairo(
                              color: Colors.white,
                              fontSize: screenWidth > 600 ? 38 : 28,
                              fontWeight: FontWeight.w900,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24.0),
                          child: Text(
                            isAr
                                ? 'النخبة الهندسية والتصميمية المسؤولة عن بناء وتأمين النظام الذكي لإدارة وحجز القاعات والمدرجات بجامعة 6 أكتوبر.'
                                : 'The engineering & design team responsible for building, optimizing, and securing the Smart Hall & Lecture Theatre Management System at October 6 University.',
                            style: GoogleFonts.cairo(
                              color: Colors.white.withOpacity(0.65),
                              fontSize: 14.5,
                              fontWeight: FontWeight.w600,
                              height: 1.6,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 24),
                        // Decorative glowing line separator
                        Container(
                          width: 80,
                          height: 3,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            gradient: const LinearGradient(
                              colors: [Color(0xFF818CF8), Color(0xFF34D399)],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF818CF8).withOpacity(0.5),
                                blurRadius: 10,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Wrap Developers Grid to prevent scroll/aspect ratio layout crashes on web/mobile
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24.0,
                      vertical: 20.0,
                    ),
                    child: Center(
                      child: Wrap(
                        spacing: 28,
                        runSpacing: 32,
                        alignment: WrapAlignment.center,
                        children:
                            developers.map((developer) {
                              return _DeveloperCard(
                                developer: developer,
                                isAr: isAr,
                              );
                            }).toList(),
                      ),
                    ),
                  ),
                ),
                // Footer Branding
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 48.0),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 50,
                            height: 2,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.white.withOpacity(0.01),
                                  Colors.white.withOpacity(0.15),
                                  Colors.white.withOpacity(0.01),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            isAr
                                ? 'صُنع بكل حب وكفاءة لجامعة 6 أكتوبر ❤️ ٢٠٢٦'
                                : 'Built with passion & precision for O6U ❤️ 2026',
                            style: GoogleFonts.cairo(
                              color: Colors.white.withOpacity(0.35),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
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

class DotGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = Colors.white.withOpacity(0.015)
          ..strokeWidth = 1.0;
    const spacing = 32.0;
    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 0.8, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _HeaderBackButton extends StatefulWidget {
  const _HeaderBackButton();

  @override
  State<_HeaderBackButton> createState() => _HeaderBackButtonState();
}

class _HeaderBackButtonState extends State<_HeaderBackButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedScale(
        scale: _isHovered ? 1.05 : 1.0,
        duration: const Duration(milliseconds: 150),
        child: InkWell(
          onTap: () => Navigator.pop(context),
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            decoration: BoxDecoration(
              color:
                  _isHovered
                      ? Colors.white.withOpacity(0.09)
                      : Colors.white.withOpacity(0.04),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color:
                    _isHovered
                        ? Colors.white.withOpacity(0.2)
                        : Colors.white.withOpacity(0.08),
                width: 1,
              ),
              boxShadow: [
                if (_isHovered)
                  BoxShadow(
                    color: Colors.white.withOpacity(0.05),
                    blurRadius: 12,
                    spreadRadius: 1,
                  ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isAr
                      ? Icons.arrow_forward_ios_rounded
                      : Icons.arrow_back_ios_new_rounded,
                  color: Colors.white.withOpacity(0.9),
                  size: 13,
                ),
                const SizedBox(width: 8),
                Text(
                  isAr ? 'العودة للرئيسية' : 'Back to Login',
                  style: GoogleFonts.cairo(
                    color: Colors.white.withOpacity(0.9),
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DeveloperCard extends StatefulWidget {
  final DeveloperInfo developer;
  final bool isAr;

  const _DeveloperCard({required this.developer, required this.isAr});

  @override
  State<_DeveloperCard> createState() => _DeveloperCardState();
}

class _DeveloperCardState extends State<_DeveloperCard> {
  bool _isHovered = false;

  Future<void> _launchUrl(String urlString) async {
    final Uri uri = Uri.parse(urlString);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      debugPrint('[DEV_LINK] Could not launch $urlString: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final dev = widget.developer;
    final isAr = widget.isAr;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        transform:
            Matrix4.identity()
              ..translate(0.0, _isHovered ? -10.0 : 0.0)
              ..scale(_isHovered ? 1.025 : 1.0),
        width: 300,
        height: 460,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white.withOpacity(_isHovered ? 0.08 : 0.04),
              Colors.white.withOpacity(_isHovered ? 0.02 : 0.01),
            ],
          ),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color:
                _isHovered
                    ? dev.themeColor.withOpacity(0.65)
                    : Colors.white.withOpacity(0.08),
            width: _isHovered ? 1.8 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color:
                  _isHovered
                      ? dev.themeColor.withOpacity(0.25)
                      : Colors.black.withOpacity(0.3),
              blurRadius: _isHovered ? 26 : 14,
              spreadRadius: _isHovered ? 2 : 0,
              offset: Offset(0, _isHovered ? 12 : 6),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            // Top Accent Neon Line
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                height: 5,
                decoration: BoxDecoration(
                  color: dev.themeColor,
                  boxShadow: [
                    if (_isHovered)
                      BoxShadow(
                        color: dev.themeColor,
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                  ],
                ),
              ),
            ),
            // Background Light Radial Glow Behind Photo (always on, brighter on hover)
            Positioned(
              top: 15,
              left: 65,
              right: 65,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: dev.themeColor.withOpacity(
                        _isHovered ? 0.22 : 0.08,
                      ),
                      blurRadius: 35,
                      spreadRadius: 8,
                    ),
                  ],
                ),
              ),
            ),
            // Card Content
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 22.0,
                vertical: 24.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 8),
                  // Double-Ring Glowing Profile Image Frame
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: 124,
                    height: 124,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color:
                            _isHovered
                                ? dev.themeColor
                                : Colors.white.withOpacity(0.15),
                        width: _isHovered ? 3.0 : 2.0,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: dev.themeColor.withOpacity(
                            _isHovered ? 0.35 : 0.1,
                          ),
                          blurRadius: 16,
                          spreadRadius: _isHovered ? 4 : 1,
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(4.5), // Elegant inner margin
                    child: Container(
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFF0F172A),
                      ),
                      child: ClipOval(
                        child:
                            dev.imagePath.trim().isEmpty
                                ? Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        dev.themeColor.withOpacity(0.4),
                                        Colors.black,
                                      ],
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      dev.name.trim().isNotEmpty
                                          ? dev.name
                                              .trim()
                                              .split(' ')
                                              .map((e) => e[0])
                                              .take(2)
                                              .join()
                                              .toUpperCase()
                                          : 'DEV',
                                      style: GoogleFonts.poppins(
                                        color: Colors.white.withOpacity(0.9),
                                        fontSize: 26,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                )
                                : Image.asset(
                                  dev.imagePath,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            dev.themeColor.withOpacity(0.4),
                                            Colors.black,
                                          ],
                                        ),
                                      ),
                                      child: Center(
                                        child: Text(
                                          dev.name.trim().isNotEmpty
                                              ? dev.name
                                                  .trim()
                                                  .split(' ')
                                                  .map((e) => e[0])
                                                  .take(2)
                                                  .join()
                                                  .toUpperCase()
                                              : 'DEV',
                                          style: GoogleFonts.poppins(
                                            color: Colors.white.withOpacity(
                                              0.9,
                                            ),
                                            fontSize: 26,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Developer Name
                  Text(
                    isAr ? dev.nameAr : dev.name,
                    style: GoogleFonts.cairo(
                      color: Colors.white,
                      fontSize: 16.5,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.2,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  // Role Badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: dev.themeColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: dev.themeColor.withOpacity(0.3),
                        width: 0.8,
                      ),
                    ),
                    child: Text(
                      isAr ? dev.roleAr : dev.role,
                      style: GoogleFonts.cairo(
                        color: dev.themeColor,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w100,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Description Bio
                  Expanded(
                    child: Text(
                      isAr ? dev.bioAr : dev.bio,
                      style: GoogleFonts.cairo(
                        color: Colors.white.withOpacity(0.65),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Interactive LinkedIn Button
                  InkWell(
                    onTap: () => _launchUrl(dev.linkedinUrl),
                    borderRadius: BorderRadius.circular(16),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      decoration: BoxDecoration(
                        color:
                            _isHovered
                                ? dev.themeColor
                                : Colors.white.withOpacity(0.04),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color:
                              _isHovered
                                  ? Colors.transparent
                                  : Colors.white.withOpacity(0.08),
                          width: 1,
                        ),
                        boxShadow: [
                          if (_isHovered)
                            BoxShadow(
                              color: dev.themeColor.withOpacity(0.25),
                              blurRadius: 10,
                              spreadRadius: 1,
                            ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          FaIcon(
                            FontAwesomeIcons.linkedin,
                            color: Colors.white.withOpacity(
                              _isHovered ? 1.0 : 0.7,
                            ),
                            size: 15,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            isAr ? 'الملف الشخصي' : 'LinkedIn Profile',
                            style: GoogleFonts.cairo(
                              color: Colors.white.withOpacity(
                                _isHovered ? 1.0 : 0.8,
                              ),
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
