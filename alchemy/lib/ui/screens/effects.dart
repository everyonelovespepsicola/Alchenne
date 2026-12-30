import 'package:alchemy/ui/values/responsive.dart';
import 'package:alchemy/ui/widgets/alphabet_sidebar.dart';
import 'package:alchemy/ui/widgets/draggable_scrollbar.dart';
import 'package:alchemy/ui/widgets/item_efeito.dart';
import 'package:flutter/material.dart';

import 'package:alchemy/core/view_models/home_view_model.dart';
import 'package:provider/provider.dart';

class EffectsTab extends StatefulWidget {
  final List<dynamic> bgs;
  EffectsTab(this.bgs);

  @override
  _EffectsTabState createState() => _EffectsTabState();
}

class _EffectsTabState extends State<EffectsTab> {
  ScrollController controller = ScrollController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final homeViewModel = Provider.of<HomeViewModel>(context);
    final accentTextColor = Theme.of(context).textTheme.bodyMedium!.color!;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final sidebarWidth = alphabetSidebarWidth(screenWidth);
    final gridWidth = screenWidth - sidebarWidth;
    final crossAxisCount = responsiveGridColumns(gridWidth);
    final bubbleSize = uiScaleWidth(context) * 0.2;

    return Stack(
      children: <Widget>[
        Container(
          decoration: BoxDecoration(
            image: DecorationImage(
              image: widget.bgs[1],
              alignment: Alignment.center,
              fit: BoxFit.cover,
            ),
          ),
        ),
        Row(
          children: <Widget>[
            AlphabetSidebar(
              tab: "efeito",
              controller: controller,
              crossAxisCount: crossAxisCount,
              currentPosition: homeViewModel.currentPositionOnAlphabetScroll2,
            ),
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  DraggableScrollbar.arrows(
                    backgroundColor: accentTextColor,
                    controller: controller,
                    child: GridView.count(
                      childAspectRatio: 0.99,
                      controller: controller,
                      padding:
                          EdgeInsets.symmetric(vertical: 20, horizontal: 4),
                      mainAxisSpacing: 20,
                      crossAxisCount: crossAxisCount,
                      children: List.generate(homeViewModel.efeitos.length,
                          (int index) {
                        return EffectItem(
                          index: index,
                          bgs: widget.bgs,
                        );
                      }),
                    ),
                  ),
                  AnimatedOpacity(
                    opacity: homeViewModel.alphabetBubble == "" ? 0.0 : 1.0,
                    duration: Duration(seconds: 1),
                    onEnd: () {
                      if (homeViewModel.alphabetBubble != "") {
                        homeViewModel.changeBubble("");
                      }
                    },
                    child: Container(
                      width: bubbleSize,
                      height: bubbleSize,
                      child: Card(
                        elevation: 1.5,
                        color: Colors.black38,
                        child: Center(
                            child: Text(
                          homeViewModel.alphabetBubble,
                          style: TextStyle(fontSize: 40),
                        )),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
