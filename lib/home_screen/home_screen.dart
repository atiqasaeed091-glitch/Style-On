
import 'package:flutter/material.dart';
import 'package:myapp/home_screen/widgets/home_screen_app_bar.dart';
import 'package:myapp/home_screen/widgets/home_screen_body.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.white,
      appBar: HomeScreenAppBar(),
      body: HomeScreenBody(),
    );
  }
}
