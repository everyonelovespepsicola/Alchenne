import 'package:alchemy/core/models/efeitos.dart';
import 'package:alchemy/core/models/ingredientes.dart';
import 'package:alchemy/core/view_models/home_view_model.dart';
import 'package:alchemy/ui/widgets/effect_info.dart';
import 'package:alchemy/ui/widgets/ingred_info.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SearchScreen extends SearchDelegate {
  final List<dynamic> bgs;
  SearchScreen(this.bgs);

  @override
  ThemeData appBarTheme(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return theme.copyWith(
      appBarTheme: AppBarTheme(
        backgroundColor: theme.primaryColor,
        iconTheme: theme.iconTheme,
      ),
      primaryColor: theme.primaryColor,
      primaryIconTheme: theme.iconTheme,
      textTheme: theme.textTheme,
      textSelectionTheme: theme.textSelectionTheme,
      inputDecorationTheme: theme.inputDecorationTheme,
    );
  }

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: Icon(Icons.clear),
        onPressed: () {
          query = "";
        },
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return buildSuggestions(context);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final homeViewModel = Provider.of<HomeViewModel>(context);
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final accentTextColor = Theme.of(context).textTheme.bodyMedium!.color!;
    final upperQuery = query.toUpperCase();

    List<dynamic> results = [""];
    for (var item in homeViewModel.ingredientsEffects) {
      final upperTitle = (item.title as String).toUpperCase();
      final matchesAlias = item is Efeitos &&
          item.title == "Paralysis" &&
          ("PARALYZE".contains(upperQuery) || "PARALIZE".contains(upperQuery));
      if (upperTitle.contains(upperQuery) || matchesAlias) {
        results.add(item);
      }
    }
    return query == ""
        ? homeViewModel.recentes.isEmpty
            ? Center(
                child: Text(
                  "Search for ingredients and effects",
                  style: TextStyle(
                    fontSize:
                        MediaQuery.of(context).size.width * 0.05 / textScale,
                  ),
                ),
              )
            : Padding(
                padding: EdgeInsets.all(10),
                child: ListView.separated(
                  separatorBuilder: (BuildContext context, int index) =>
                      Divider(
                    color: Colors.black,
                    height: MediaQuery.of(context).size.height * 0.003,
                  ),
                  itemCount: homeViewModel.recentes.length + 1,
                  itemBuilder: (BuildContext context, int i) {
                    dynamic item;
                    if (i != 0) {
                      final entry = homeViewModel.recentes[i - 1];
                      if (entry[1] == 0 &&
                          entry[0] >= 0 &&
                          entry[0] < homeViewModel.ingredientes.length) {
                        item = homeViewModel.ingredientes[entry[0]];
                      } else if (entry[1] == 1 &&
                          entry[0] >= 0 &&
                          entry[0] < homeViewModel.efeitos.length) {
                        item = homeViewModel.efeitos[entry[0]];
                      }
                    }

                    if (i != 0 && item == null) {
                      return SizedBox.shrink();
                    }

                    return i == 0
                        ? Padding(
                            padding: EdgeInsets.only(bottom: 5),
                            child: Opacity(
                              opacity: 0.7,
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    height: 34,
                                    child: TextButton(
                                      style: TextButton.styleFrom(
                                        padding: EdgeInsets.zero,
                                      ),
                                      onPressed: () =>
                                          homeViewModel.clearRecentes(),
                                      child: Text(
                                        "clear all",
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontSize: MediaQuery.of(context)
                                                  .size
                                                  .width *
                                              0.05 /
                                              textScale,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Text(
                                    "recent searches",
                                    textAlign: TextAlign.end,
                                    style: TextStyle(
                                      fontSize:
                                          MediaQuery.of(context).size.width *
                                              0.05 /
                                              textScale,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : Row(
                            children: [
                              Expanded(
                                child: TextButton(
                                  child: Text(
                                    item.title,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: accentTextColor,
                                      fontSize:
                                          MediaQuery.of(context).size.width *
                                              0.05 /
                                              textScale,
                                    ),
                                  ),
                                  onPressed: () {
                                    if (item is Ingredientes) {
                                      homeViewModel.changeItem(item);
                                      homeViewModel.updateRecentes(item, true);
                                      homeViewModel.nulifyCurrentInfo();
                                      homeViewModel.fecharInfos();
                                      homeViewModel.getInfoI(item.title);
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              IngredientInfo(bgs),
                                        ),
                                      );
                                    } else if (item is Efeitos) {
                                      homeViewModel.changeItem2(item);
                                      homeViewModel.updateRecentes(item, true);
                                      homeViewModel.nulifyCurrentInfo2();
                                      homeViewModel.getInfoE(item.title);
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => EffectInfo(bgs),
                                        ),
                                      );
                                    }
                                  },
                                ),
                              ),
                              IconButton(
                                icon: Icon(Icons.clear),
                                iconSize: 22,
                                color: Colors.black,
                                onPressed: (() =>
                                    homeViewModel.updateRecentes(item, false)),
                              )
                            ],
                          );
                  },
                ),
              )
        : Padding(
            padding: EdgeInsets.all(10),
            child: ListView.separated(
              separatorBuilder: (BuildContext context, int index) => Divider(
                color: Colors.black,
                height: MediaQuery.of(context).size.height * 0.003,
              ),
              itemCount: results.length + 1,
              itemBuilder: (BuildContext context, int i) => i == 0
                  ? Padding(
                      padding: EdgeInsets.only(bottom: 5),
                      child: Opacity(
                        opacity: 0.7,
                        child: Text(
                          (results.length - 1).toString() + " results",
                          textAlign: TextAlign.end,
                          style: TextStyle(
                            fontSize: MediaQuery.of(context).size.width *
                                0.05 /
                                textScale,
                          ),
                        ),
                      ),
                    )
                  : i == results.length
                      ? Text("")
                      : TextButton(
                          child: Text(
                            results[i].title,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: accentTextColor,
                              fontSize: MediaQuery.of(context).size.width *
                                  0.05 /
                                  textScale,
                            ),
                          ),
                          onPressed: () {
                            if (results[i] is Ingredientes) {
                              homeViewModel.changeItem(results[i]);
                              homeViewModel.updateRecentes(results[i], true);
                              homeViewModel.nulifyCurrentInfo();
                              homeViewModel.fecharInfos();
                              homeViewModel.getInfoI(results[i].title);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => IngredientInfo(bgs),
                                ),
                              );
                            } else if (results[i] is Efeitos) {
                              homeViewModel.changeItem2(results[i]);
                              homeViewModel.updateRecentes(results[i], true);
                              homeViewModel.nulifyCurrentInfo2();
                              homeViewModel.getInfoE(results[i].title);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => EffectInfo(bgs),
                                ),
                              );
                            }
                          },
                        ),
            ),
          );
  }
}
