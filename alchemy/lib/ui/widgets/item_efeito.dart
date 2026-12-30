import 'package:alchemy/core/view_models/home_view_model.dart';
import 'package:alchemy/information/measure.dart';
import 'package:alchemy/ui/widgets/effect_info.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class EffectItem extends StatelessWidget {
  EffectItem({
    required this.index,
    required this.bgs,
  });

  final int index;
  final List<dynamic> bgs;

  @override
  Widget build(BuildContext context) {
    final homeViewModel = Provider.of<HomeViewModel>(context);
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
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
                      color: homeViewModel.favEfeitos.contains(index)
                          ? accentTextColor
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
                child: Padding(
                  padding:
                      const EdgeInsets.only(left: 10, right: 10, bottom: 10),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Expanded(
                        flex: 4,
                        child: Image.asset(
                          homeViewModel.efeitos[index].icon,
                          scale: 9,
                        ),
                      ),
                      Text(
                        homeViewModel.efeitos[index].title,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: MediaQuery.of(context).size.width *
                              0.042 /
                              textScale,
                        ),
                      ),
                      SizedBox(
                        height: 5,
                      ),
                      Expanded(
                        flex: 2,
                        child: Center(
                          child: Text(
                            homeViewModel.efeitos[index].description,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: MediaQuery.of(context).size.width *
                                  0.03 /
                                  textScale,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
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
                onLongPress: () => homeViewModel.updateEFavList(index),
                onPressed: () {
                  homeViewModel.changeItem2(homeViewModel.efeitos[index]);
                  homeViewModel.nulifyCurrentInfo2();
                  homeViewModel.getInfoE(index);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => EffectInfo(bgs),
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
