import 'dart:math' as math;

import 'package:alchemy/ui/values/responsive.dart';
import 'package:alchemy/ui/widgets/alphabet_sidebar.dart';
import 'package:alchemy/ui/widgets/draggable_scrollbar.dart';
import 'package:alchemy/ui/widgets/item_efeito.dart';
import 'package:alchemy/ui/widgets/item_ingredient.dart';
import 'package:flutter/material.dart';

import 'package:alchemy/core/view_models/home_view_model.dart';
import 'package:provider/provider.dart';

class FavouritesTab extends StatefulWidget {
  final List<dynamic> bgs;

  FavouritesTab(this.bgs);

  @override
  _FavouritesTabState createState() => _FavouritesTabState();
}

class _FavouritesTabState extends State<FavouritesTab> {
  ScrollController eController = ScrollController();
  ScrollController iController = ScrollController();

  @override
  void dispose() {
    eController.dispose();
    iController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final homeViewModel = Provider.of<HomeViewModel>(context);
    final accentTextColor = Theme.of(context).textTheme.bodyMedium!.color!;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final screenHeight = MediaQuery.sizeOf(context).height;
    final sidebarWidth = alphabetSidebarWidth(screenWidth);
    final gridWidth = screenWidth - sidebarWidth;
    final crossAxisCount = responsiveGridColumns(gridWidth);
    final bubbleSize = uiScaleWidth(context) * 0.2;
    final toggleHeight = math.max(46.0, math.min(screenHeight * 0.07, 56.0));

    final activeTab =
        homeViewModel.currentFav ? "favIngrediente" : "favEfeito";
    final activeController =
        homeViewModel.currentFav ? iController : eController;
    final activePosition = homeViewModel.currentFav
        ? homeViewModel.currentPositionOnAlphabetScroll4
        : homeViewModel.currentPositionOnAlphabetScroll3;

    return Stack(
      children: <Widget>[
        Container(
          decoration: BoxDecoration(
            image: DecorationImage(
              image: widget.bgs[0],
              alignment: Alignment.center,
              fit: BoxFit.cover,
            ),
          ),
        ),
        homeViewModel.ingredientes.isEmpty
            ? Padding(
                padding: EdgeInsets.only(bottom: 40),
                child: Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(accentTextColor),
                  ),
                ),
              )
            : Row(
                children: <Widget>[
                  AlphabetSidebar(
                    tab: activeTab,
                    controller: activeController,
                    crossAxisCount: crossAxisCount,
                    currentPosition: activePosition,
                  ),
                  Expanded(
                    child: Stack(
                      alignment: Alignment.center,
                      children: <Widget>[
                        (homeViewModel.currentFav &&
                                    homeViewModel.favIngredientes.isEmpty) ||
                                (!homeViewModel.currentFav &&
                                    homeViewModel.favEfeitos.isEmpty)
                            ? Container(
                                padding: EdgeInsets.only(bottom: toggleHeight),
                                child: Text(
                                  homeViewModel.currentFav
                                      ? "No favourite ingredients. \nHold to favourite."
                                      : "No favourite effects. \nHold to favourite.",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: uiFont(context, 0.048),
                                    color: widget.bgs[5]
                                        ? accentTextColor
                                        : Theme.of(context).primaryColor,
                                  ),
                                ),
                              )
                            : Container(
                                margin: EdgeInsets.only(bottom: toggleHeight),
                                child: DraggableScrollbar.arrows(
                                  backgroundColor: accentTextColor,
                                  controller: activeController,
                                  child: GridView.count(
                                    childAspectRatio: 0.99,
                                    controller: activeController,
                                    padding: EdgeInsets.symmetric(
                                        vertical: 20, horizontal: 4),
                                    mainAxisSpacing: 20,
                                    crossAxisCount: crossAxisCount,
                                    children: List.generate(
                                        homeViewModel.currentFav
                                            ? homeViewModel
                                                .favIngredientes.length
                                            : homeViewModel.favEfeitos.length,
                                        (int index) {
                                      return homeViewModel.currentFav
                                          ? IngredientItem(
                                              index: homeViewModel
                                                  .favIngredientes[index],
                                              bgs: widget.bgs,
                                            )
                                          : EffectItem(
                                              index: homeViewModel
                                                  .favEfeitos[index],
                                              bgs: widget.bgs,
                                            );
                                    }),
                                  ),
                                ),
                              ),
                        AnimatedOpacity(
                          opacity:
                              homeViewModel.alphabetBubble == "" ? 0.0 : 1.0,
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
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: Container(
                            width: double.infinity,
                            height: toggleHeight,
                            decoration: BoxDecoration(
                              color: Theme.of(context).primaryColor,
                              border: Border.all(color: Colors.black),
                            ),
                            child: Row(
                              children: List.generate(
                                2,
                                (index) => Expanded(
                                  child: Container(
                                    height: toggleHeight,
                                    color: (homeViewModel.currentFav &&
                                                index == 1) ||
                                            (!homeViewModel.currentFav &&
                                                index == 0)
                                        ? accentTextColor
                                        : Theme.of(context).primaryColor,
                                    child: TextButton(
                                      style: TextButton.styleFrom(
                                        padding: EdgeInsets.zero,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.zero,
                                        ),
                                      ),
                                      onPressed: () {
                                        if (index == 0) {
                                          homeViewModel.updateCurrentFav(false);
                                        } else if (index == 1) {
                                          homeViewModel.updateCurrentFav(true);
                                        }
                                      },
                                      child: Text(
                                        index == 0
                                            ? "My Effects"
                                            : "My Ingredients",
                                        style: TextStyle(
                                          color: (homeViewModel.currentFav &&
                                                      index == 1) ||
                                                  (!homeViewModel.currentFav &&
                                                      index == 0)
                                              ? Theme.of(context).primaryColor
                                              : accentTextColor,
                                          fontSize: 18,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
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
