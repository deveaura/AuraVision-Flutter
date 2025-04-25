import 'package:flutter/material.dart';

class CustomAppBar extends StatefulWidget {
  final bool isHomePage;
  const CustomAppBar({super.key, required this.isHomePage});

  @override
  State<CustomAppBar> createState() => _CustomAppBarState();
}

class _CustomAppBarState extends State<CustomAppBar> {
  @override
  Widget build(BuildContext context) {
    return Placeholder();
  }
}
