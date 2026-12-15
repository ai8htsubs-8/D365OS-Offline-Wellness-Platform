import 'package:flutter/material.dart';

final class PlatformRoutePage extends StatelessWidget {
  const PlatformRoutePage({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(child: Text(title)),
    );
  }
}
