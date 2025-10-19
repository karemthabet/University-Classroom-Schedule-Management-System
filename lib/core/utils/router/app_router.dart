import 'package:go_router/go_router.dart';
import 'package:whatsapp/core/general_404_page/general_404_page.dart';
import 'package:whatsapp/core/utils/router/routes_name.dart';

class AppRouter {
  static final router = GoRouter(
    initialLocation: RoutesName.login,
    errorBuilder: (context, state) => const General404Page(),
    routes: [
      
     
      
     
    ],
  );
}
