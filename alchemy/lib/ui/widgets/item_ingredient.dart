import 'dart:math' as math;

import 'package:alchemy/core/models/ingredientes.dart';
import 'package:alchemy/core/view_models/home_view_model.dart';
import 'package:alchemy/information/measure.dart';
import 'package:alchemy/ui/widgets/ingred_info.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class IngredientItem extends StatelessWidget {
  IngredientItem({
    required this.index,
    required this.bgs,
  });

  final int index;
  final List<dynamic> bgs;

  Widget _buildEffectCell(
    BuildContext context,
    HomeViewModel homeViewModel,
    String title,
    double iconSize,
    double fontSize,
    Color textColor,
  ) {
    return Expanded(
      child: Container(
        margin: EdgeInsets.all(1.5),
        padding: EdgeInsets.symmetric(horizontal: 3, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.24),
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: Colors.white12, width: 0.5),
        ),
        child: Row(
          children: <Widget>[
            Image.asset(
              homeViewModel.getEfeitoImage(title),
              width: iconSize,
              height: iconSize,
              fit: BoxFit.contain,
            ),
            SizedBox(width: 3),
            Expanded(
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: fontSize,
                  height: 1.08,
                  color: textColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final homeViewModel = Provider.of<HomeViewModel>(context);
    final ing = homeViewModel.ingredientes[index];
    final accentTextColor = Theme.of(context).textTheme.bodyMedium!.color!;

    return MeasureSize(
      onChange: (size) {
        homeViewModel.updateContainerHeight(size.height);
      },
      child: Container(
        child: Stack(
          children: <Widget>[
            SizedBox.expand(
              child: Card(
                shape: RoundedRectangleBorder(
                  side: BorderSide(
                      color: homeViewModel.favIngredientes.contains(index)
                          ? homeViewModel.colors[homeViewModel
                              .favIColors[homeViewModel.getColor(index)]]
                          : Colors.black38,
                      width: 2),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(80),
                    topRight: Radius.circular(80),
                  ),
                ),
                margin: EdgeInsets.symmetric(horizontal: 14),
                elevation: 30,
                color: Theme.of(context).canvasColor.withOpacity(0.78),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final cardW = constraints.maxWidth;
                    final textScale =
                        MediaQuery.textScalerOf(context).scale(1.0);
                    final titleFont =
                        (cardW * 0.072).clamp(11.5, 16.0) / textScale;
                    final statFont =
                        (cardW * 0.058).clamp(10.0, 13.0) / textScale;
                    final effectFont =
                        (cardW * 0.046).clamp(8.5, 11.2) / textScale;
                    final miniIconSize = (cardW * 0.072).clamp(11.0, 16.0);
                    final statIconSize = (cardW * 0.068).clamp(11.0, 15.0);
                    final padH = math.max(6.0, cardW * 0.04);

                    final effects = <AryEffect>[
                      ing.primaryEffect,
                      ing.secondaryEffect,
                      ing.tertiaryEffect,
                      ing.quaternaryEffect,
                    ];

                    return Padding(
                      padding: EdgeInsets.fromLTRB(padH, 6, padH, 6),
                      child: Column(
                        children: <Widget>[
                          Expanded(
                            flex: 5,
                            child: Center(
                              child: Image.asset(
                                "assets/ingredients/${ing.title.replaceAll(" ", "")}.png",
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                          SizedBox(height: 2),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 4),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                ing.title,
                                maxLines: 1,
                                style: TextStyle(
                                  fontSize: titleFont,
                                  fontWeight: FontWeight.w500,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                          SizedBox(height: 2),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              Image.asset(
                                "assets/quill.webp",
                                width: statIconSize,
                                height: statIconSize,
                              ),
                              SizedBox(width: 2),
                              Text(
                                ing.weight,
                                style: TextStyle(fontSize: statFont),
                              ),
                              SizedBox(width: 10),
                              Image.asset(
                                "assets/coin.png",
                                width: statIconSize,
                                height: statIconSize,
                              ),
                              SizedBox(width: 3),
                              Text(
                                ing.value,
                                style: TextStyle(fontSize: statFont),
                              ),
                            ],
                          ),
                          SizedBox(height: 4),
                          Expanded(
                            flex: 6,
                            child: Column(
                              children: <Widget>[
                                Expanded(
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: <Widget>[
                                      _buildEffectCell(
                                        context,
                                        homeViewModel,
                                        effects[0].title,
                                        miniIconSize,
                                        effectFont,
                                        accentTextColor,
                                      ),
                                      _buildEffectCell(
                                        context,
                                        homeViewModel,
                                        effects[1].title,
                                        miniIconSize,
                                        effectFont,
                                        accentTextColor,
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: <Widget>[
                                      _buildEffectCell(
                                        context,
                                        homeViewModel,
                                        effects[2].title,
                                        miniIconSize,
                                        effectFont,
                                        accentTextColor,
                                      ),
                                      _buildEffectCell(
                                        context,
                                        homeViewModel,
                                        effects[3].title,
                                        miniIconSize,
                                        effectFont,
                                        accentTextColor,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
            Container(
              margin: EdgeInsets.symmetric(horizontal: 14),
              child: TextButton(
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(80),
                      topRight: Radius.circular(80),
                    ),
                  ),
                ),
                child: Container(),
                onLongPress: () {
                  if (!homeViewModel.favIngredientes.contains(index)) {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        backgroundColor: Color(0xFF262b2f),
                        title: Text("Choose category"),
                        actions: [
                          Center(
                            child: Wrap(
                              alignment: WrapAlignment.start,
                              children: List.generate(
                                homeViewModel.colors.length,
                                (color) => ElevatedButton(
                                  onPressed: () {
                                    homeViewModel.updateIFavList(index, color);
                                    Navigator.of(context).pop();
                                  },
                                  style: ElevatedButton.styleFrom(
                                    shape: CircleBorder(),
                                    backgroundColor:
                                        homeViewModel.colors[color],
                                  ),
                                  child: SizedBox.shrink(),
                                ),
                              ),
                            ),
                          )
                        ],
                      ),
                    );
                  } else {
                    homeViewModel.updateIFavList(index, null);
                  }
                },
                onPressed: () {
                  homeViewModel.changeItem(homeViewModel.ingredientes[index]);
                  homeViewModel.nulifyCurrentInfo();
                  homeViewModel.fecharInfos();
                  homeViewModel.getInfoI(index);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => IngredientInfo(bgs),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
