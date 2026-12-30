import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Scales UI typography/spacing relative to screen width, capped at 430px
/// so desktop and web viewports keep crisp, readable proportions and browser zoom works.
double uiScaleWidth(BuildContext context) =>
    math.min(MediaQuery.sizeOf(context).width, 430.0);

double uiFont(BuildContext context, double factor) {
  final textScale = MediaQuery.textScalerOf(context).scale(1.0);
  return uiScaleWidth(context) * factor / textScale;
}

double alphabetSidebarWidth(double screenWidth) =>
    math.max(22.0, math.min(screenWidth * 0.045, 34.0));

int responsiveGridColumns(double gridWidth, {double targetTileWidth = 210.0}) =>
    (gridWidth / targetTileWidth).floor().clamp(2, 7);
