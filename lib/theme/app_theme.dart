import 'package:flutter/material.dart';

const navy = Color(0xff142b4a);
const blue = Color(0xff2563eb);
final appTheme = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: blue,
    primary: blue,
    surface: Colors.white,
  ),
  scaffoldBackgroundColor: const Color(0xfff5f8ff),
  textTheme: ThemeData.light().textTheme.apply(
    bodyColor: navy,
    displayColor: navy,
  ),
  cardTheme: CardThemeData(
    color: Colors.white,
    elevation: 1,
    shadowColor: const Color(0x18213c60),
    margin: EdgeInsets.zero,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
  ),
);
