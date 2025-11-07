import 'package:flutter/material.dart';

import 'package:whatsapp/features/requests/presentation/views/widgets/requests_view_body.dart';

class RequestsView extends StatelessWidget {
  const RequestsView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: RequestsViewBody());
  }
}
