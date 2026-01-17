import 'package:flutter/material.dart';

class Responsive {
  static double _width = 0;
  static double _height = 0;

  static void init(BuildContext context) {
    final size = MediaQuery.of(context).size;
    _width = size.width;
    _height = size.height;
  }

  static double wp(double percentage) {
    return _width * percentage / 100;
  }

  static double hp(double percentage) {
    return _height * percentage / 100;
  }

  static double dp(double pixels) {
    // Standard scaling based on 375 width (common mobile design)
    return (pixels / 375.0) * _width;
  }

  static double get width => _width;
  static double get height => _height;
}
