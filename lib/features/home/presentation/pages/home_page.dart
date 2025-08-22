import 'package:coinkeeper/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('CoinKeeper', style: AppTextStyles.appBarTitle(context)),
      ),
      body: Center(
        child: Text(
          'Welcome to CoinKeeper',
          style: AppTextStyles.body(context),
        ),
      ),
    );
  }
}
