import 'dart:math' as math;

import 'package:alchemy/core/view_models/home_view_model.dart';
import 'package:alchemy/ui/screens/potionSearch.dart';
import 'package:alchemy/ui/values/responsive.dart';
import 'package:alchemy/ui/widgets/effect_info.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PotionTab extends StatelessWidget {
  final List<dynamic> bgs;
  PotionTab(this.bgs);

  @override
  Widget build(BuildContext context) {
    final homeViewModel = Provider.of<HomeViewModel>(context);
    final cursorColor = Theme.of(context).textSelectionTheme.cursorColor ??
        Theme.of(context).textTheme.bodyMedium!.color!;
    final screenHeight = MediaQuery.sizeOf(context).height;
    final flaskHeight = math.max(130.0, math.min(screenHeight * 0.28, 220.0));
    final verticalPad = math.min(screenHeight * 0.028, 24.0);

    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: bgs[3],
          alignment: Alignment.center,
          fit: BoxFit.cover,
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 640),
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: verticalPad,
              horizontal: 12,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final contentWidth = constraints.maxWidth;
                final slotSize =
                    math.min(contentWidth * 0.25, 130.0).toDouble();

                return Stack(
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: <Widget>[
                        ILine(
                          type: "2",
                          slotSize: slotSize,
                          topOffset: flaskHeight * 0.54,
                        ),
                        ILine(
                          type: "3",
                          slotSize: slotSize,
                          topOffset: flaskHeight * 0.54,
                        ),
                        ILine(
                          type: "4",
                          slotSize: slotSize,
                          topOffset: flaskHeight * 0.54,
                        ),
                      ],
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Container(
                          height: flaskHeight,
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color:
                                Theme.of(context).primaryColor.withOpacity(0.9),
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(color: Colors.black),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Expanded(
                                flex: 5,
                                child: Image.asset("assets/flask.png"),
                              ),
                              Expanded(
                                flex: 1,
                                child: Text(
                                  "Potion Maker",
                                  style: TextStyle(
                                    fontSize: uiFont(context, 0.044),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: <Widget>[
                            ILine(type: "1", slotSize: slotSize, topOffset: 0),
                            ILine(type: "1", slotSize: slotSize, topOffset: 0),
                            ILine(type: "1", slotSize: slotSize, topOffset: 0),
                          ],
                        ),
                        Stack(
                          children: <Widget>[
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: <Widget>[
                                homeViewModel.potionIngredients[0] == null
                                    ? IngredientSquare(
                                        slot: 1, size: slotSize)
                                    : ChosenIngredientSquare(
                                        slot: 1, size: slotSize),
                                homeViewModel.potionIngredients[1] == null
                                    ? IngredientSquare(
                                        slot: 2, size: slotSize)
                                    : ChosenIngredientSquare(
                                        slot: 2, size: slotSize),
                                homeViewModel.potionIngredients[2] == null
                                    ? IngredientSquare(
                                        slot: 3, size: slotSize)
                                    : ChosenIngredientSquare(
                                        slot: 3, size: slotSize),
                              ],
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: <Widget>[
                                ButtonSquare(slot: 1, size: slotSize),
                                ButtonSquare(slot: 2, size: slotSize),
                                ButtonSquare(slot: 3, size: slotSize),
                              ],
                            ),
                          ],
                        ),
                        Expanded(
                          child: Container(
                            width: double.infinity,
                            margin: EdgeInsets.only(top: 15),
                            padding: EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Theme.of(context)
                                  .primaryColor
                                  .withOpacity(0.9),
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(color: Colors.black),
                            ),
                            child: Column(
                              children: <Widget>[
                                Container(
                                  padding: EdgeInsets.symmetric(vertical: 3),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(15),
                                    color: Colors.black.withOpacity(0.3),
                                  ),
                                  child: Text(
                                    "Results (${homeViewModel.possiblePotions.length})",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: uiFont(context, 0.044),
                                    ),
                                  ),
                                ),
                                SizedBox(height: 5),
                                homeViewModel.possiblePotions.isEmpty
                                    ? Container()
                                    : Expanded(
                                        child: ListView.separated(
                                          shrinkWrap: true,
                                          separatorBuilder: (BuildContext
                                                      context,
                                                  int index) =>
                                              Divider(
                                            color: Colors.black,
                                            height: 1,
                                          ),
                                          itemCount: homeViewModel
                                              .possiblePotions.length,
                                          itemBuilder:
                                              (BuildContext context, int i) =>
                                                  SizedBox(
                                            height: math.max(
                                                44.0,
                                                math.min(
                                                    screenHeight * 0.055,
                                                    52.0)),
                                            child: TextButton(
                                              style: TextButton.styleFrom(
                                                padding: EdgeInsets.zero,
                                              ),
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: <Widget>[
                                                  Flexible(
                                                    child: Text(
                                                      homeViewModel
                                                          .possiblePotions[i][0]
                                                          .title,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: TextStyle(
                                                        color: cursorColor,
                                                        fontSize: uiFont(
                                                            context, 0.045),
                                                      ),
                                                    ),
                                                  ),
                                                  Text(
                                                    " " +
                                                        homeViewModel
                                                            .possiblePotions[i]
                                                                [1],
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: uiFont(
                                                          context, 0.03),
                                                    ),
                                                  )
                                                ],
                                              ),
                                              onPressed: () {
                                                homeViewModel.changeItem2(
                                                    homeViewModel
                                                        .possiblePotions[i][0]);
                                                homeViewModel
                                                    .nulifyCurrentInfo2();
                                                homeViewModel.getInfoE(
                                                    homeViewModel
                                                        .possiblePotions[i][0]
                                                        .title);

                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (context) =>
                                                        EffectInfo(bgs),
                                                  ),
                                                );
                                              },
                                            ),
                                          ),
                                        ),
                                      ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class ChosenIngredientSquare extends StatelessWidget {
  final int slot;
  final double size;
  ChosenIngredientSquare({required this.slot, required this.size});

  @override
  Widget build(BuildContext context) {
    final homeViewModel = Provider.of<HomeViewModel>(context);
    final ing = homeViewModel.potionIngredients[slot - 1]!;

    return Container(
      alignment: Alignment.center,
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor.withOpacity(0.9),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.black),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: <Widget>[
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Image.asset(
                "assets/ingredients/${ing.title.replaceAll(" ", "")}.png",
              ),
            ),
          ),
          SizedBox(height: 3),
          Expanded(
            flex: 3,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 4),
              child: Align(
                alignment: Alignment.center,
                child: Text(
                  ing.title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: uiFont(context, 0.0312),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ButtonSquare extends StatelessWidget {
  final int slot;
  final double size;
  ButtonSquare({required this.slot, required this.size});

  @override
  Widget build(BuildContext context) {
    final homeViewModel = Provider.of<HomeViewModel>(context);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.topRight,
        children: <Widget>[
          Positioned.fill(
            child: TextButton(
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: SizedBox.expand(),
              onPressed: () => showSearch(
                context: context,
                delegate: PotionSearchScreen(slot: slot),
              ),
            ),
          ),
          if (homeViewModel.potionIngredients[slot - 1] != null)
            Padding(
              padding: const EdgeInsets.only(top: 3, right: 4),
              child: GestureDetector(
                onTap: () {
                  homeViewModel.updatePotionIngredients(slot, null);
                  homeViewModel.updatePossiblePotions();
                },
                child: Icon(
                  Icons.close,
                  size: math.min(size * 0.24, 24.0),
                ),
              ),
            )
        ],
      ),
    );
  }
}

class IngredientSquare extends StatelessWidget {
  final int slot;
  final double size;
  IngredientSquare({required this.slot, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      width: size,
      height: size,
      padding: EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor.withOpacity(0.9),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.black),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Text(
            "Choose Ingredient",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: uiFont(context, 0.042),
            ),
          ),
          SizedBox(height: 5),
          Text(
            slot == 1 || slot == 2 ? "*required" : "*optional",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: uiFont(context, 0.03),
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class ILine extends StatelessWidget {
  final String type;
  final double slotSize;
  final double topOffset;
  ILine({required this.type, required this.slotSize, required this.topOffset});

  @override
  Widget build(BuildContext context) {
    final iconColor = Theme.of(context).iconTheme.color!;
    return type == "1"
        ? Container(
            height: 20,
            width: 2,
            color: iconColor,
          )
        : Container(
            margin: EdgeInsets.only(top: topOffset),
            width: slotSize,
            height: slotSize,
            color: Colors.transparent,
            child: Row(
              children: <Widget>[
                Container(
                  decoration: BoxDecoration(
                    border: Border(
                      right: BorderSide(
                        color: type == "3" ? Colors.transparent : iconColor,
                        width: 1,
                      ),
                      top: BorderSide(
                        color: type == "3" || type == "2"
                            ? Colors.transparent
                            : iconColor,
                        width: 2,
                      ),
                    ),
                  ),
                  width: slotSize / 2,
                  height: slotSize,
                ),
                Container(
                  decoration: BoxDecoration(
                    border: Border(
                      left: BorderSide(
                        color: type == "3" ? Colors.transparent : iconColor,
                        width: 1,
                      ),
                      top: BorderSide(
                        color: type == "3" || type == "4"
                            ? Colors.transparent
                            : iconColor,
                        width: 2,
                      ),
                    ),
                  ),
                  width: slotSize / 2,
                  height: slotSize,
                ),
              ],
            ),
          );
  }
}
