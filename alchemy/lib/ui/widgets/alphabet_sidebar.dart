import 'dart:math' as math;

import 'package:alchemy/core/view_models/home_view_model.dart';
import 'package:alchemy/ui/values/responsive.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AlphabetSidebar extends StatefulWidget {
  final String tab;
  final ScrollController controller;
  final int crossAxisCount;
  final int currentPosition;

  const AlphabetSidebar({
    Key? key,
    required this.tab,
    required this.controller,
    required this.crossAxisCount,
    required this.currentPosition,
  }) : super(key: key);

  @override
  State<AlphabetSidebar> createState() => _AlphabetSidebarState();
}

class _AlphabetSidebarState extends State<AlphabetSidebar> {
  final GlobalKey _columnKey = GlobalKey();

  void _handleDrag(Offset globalPosition, HomeViewModel homeViewModel) {
    final renderBox =
        _columnKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null || renderBox.size.height <= 0) return;
    final local = renderBox.globalToLocal(globalPosition);
    final index =
        ((local.dy / renderBox.size.height) * 26).floor().clamp(0, 25);
    if (widget.currentPosition != index) {
      homeViewModel.getPosition(index, widget.tab, widget.controller,
          crossAxisCount: widget.crossAxisCount);
    }
  }

  @override
  Widget build(BuildContext context) {
    final homeViewModel = Provider.of<HomeViewModel>(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final screenHeight = MediaQuery.sizeOf(context).height;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final sidebarWidth = alphabetSidebarWidth(screenWidth);
    final letterFontSize =
        math.min(screenHeight * 0.022, 16.0) / math.max(textScale, 1.0);

    return Container(
      key: _columnKey,
      padding: EdgeInsets.symmetric(vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.black54,
      ),
      height: double.infinity,
      width: sidebarWidth,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onVerticalDragUpdate: (details) =>
            _handleDrag(details.globalPosition, homeViewModel),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(
            26,
            (index) {
              final letter = String.fromCharCode(65 + index);
              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => homeViewModel.getPosition(
                    index,
                    widget.tab,
                    widget.controller,
                    crossAxisCount: widget.crossAxisCount,
                  ),
                  onLongPress: () => homeViewModel.getPosition(
                    index,
                    widget.tab,
                    widget.controller,
                    crossAxisCount: widget.crossAxisCount,
                  ),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        homeViewModel.isLetter(letter, widget.tab)
                            ? letter
                            : "-",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: letterFontSize),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
