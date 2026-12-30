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

  @override
  Widget build(BuildContext context) {
    final homeViewModel = Provider.of<HomeViewModel>(context);
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);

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
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Expanded(
                        flex: 3,
                        child: CircleAvatar(
                          radius: 40,
                          child: Image.asset(
                            "assets/ingredients/${homeViewModel.ingredientes[index].title.replaceAll(" ", "")}.png",
                            fit: BoxFit.contain,
                          ),
                          backgroundColor: Colors.transparent,
                        ),
                      ),
                      SizedBox(height: 5),
                      Expanded(
                        flex: 1,
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 5),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: <Widget>[
                              Row(
                                children: <Widget>[
                                  Image.asset("assets/quill.webp"),
                                  SizedBox(width: 2),
                                  Text(
                                    homeViewModel.ingredientes[index].weight,
                                    style: TextStyle(
                                      fontSize:
                                          MediaQuery.of(context).size.width *
                                              0.045 /
                                              textScale,
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                children: <Widget>[
                                  Image.asset(
                                    "assets/coin.png",
                                    scale: 10,
                                  ),
                                  SizedBox(width: 5),
                                  Text(
                                    homeViewModel.ingredientes[index].value,
                                    style: TextStyle(
                                      fontSize:
                                          MediaQuery.of(context).size.width *
                                              0.045 /
                                              textScale,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 5),
                      Expanded(
                        flex: 2,
                        child: Center(
                          child: Text(
                            homeViewModel.ingredientes[index].title,
                            style: TextStyle(
                              fontSize: MediaQuery.of(context).size.width *
                                  0.044 /
                                  textScale,
                            ),
                            textAlign: TextAlign.center,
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
