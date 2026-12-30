import 'package:alchemy/core/models/efeitos.dart';
import 'package:alchemy/core/models/ingredientes.dart';
import 'package:alchemy/core/view_models/home_view_model.dart';
import 'package:alchemy/ui/values/responsive.dart';
import 'package:alchemy/ui/widgets/effect_info.dart';
import 'package:alchemy/ui/widgets/ingred_info.dart';
import 'package:alchemy/ui/widgets/search_result_tile.dart';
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

  void _openItem(BuildContext context, HomeViewModel vm, dynamic item) {
    if (item is Ingredientes) {
      vm.changeItem(item);
      vm.updateRecentes(item, true);
      vm.nulifyCurrentInfo();
      vm.fecharInfos();
      vm.getInfoI(item.title);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => IngredientInfo(bgs),
        ),
      );
    } else if (item is Efeitos) {
      vm.changeItem2(item);
      vm.updateRecentes(item, true);
      vm.nulifyCurrentInfo2();
      vm.getInfoE(item.title);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => EffectInfo(bgs),
        ),
      );
    }
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final homeViewModel = Provider.of<HomeViewModel>(context);
    final accentTextColor = Theme.of(context).textTheme.bodyMedium!.color!;
    final upperQuery = query.toUpperCase();
    final headerFont = uiFont(context, 0.044);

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

    Widget centered(Widget child) => Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 860),
            child: child,
          ),
        );

    return query == ""
        ? homeViewModel.recentes.isEmpty
            ? Center(
                child: Text(
                  "Search for ingredients and effects",
                  style: TextStyle(fontSize: uiFont(context, 0.05)),
                ),
              )
            : centered(
                Padding(
                  padding: EdgeInsets.all(10),
                  child: ListView.separated(
                    separatorBuilder: (BuildContext context, int index) =>
                        Divider(
                      color: Colors.white12,
                      height: 1,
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
                                          color:
                                              accentTextColor.withOpacity(0.75),
                                          fontSize: headerFont,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Text(
                                    "recent searches",
                                    textAlign: TextAlign.end,
                                    style: TextStyle(
                                      color: accentTextColor.withOpacity(0.75),
                                      fontSize: headerFont,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : SearchResultTile(
                              item: item,
                              onTap: () =>
                                  _openItem(context, homeViewModel, item),
                              trailing: IconButton(
                                icon: Icon(Icons.clear),
                                iconSize: 20,
                                color: accentTextColor.withOpacity(0.7),
                                onPressed: () =>
                                    homeViewModel.updateRecentes(item, false),
                              ),
                            );
                    },
                  ),
                ),
              )
        : centered(
            Padding(
              padding: EdgeInsets.all(10),
              child: ListView.separated(
                separatorBuilder: (BuildContext context, int index) => Divider(
                  color: Colors.white12,
                  height: 1,
                ),
                itemCount: results.length + 1,
                itemBuilder: (BuildContext context, int i) => i == 0
                    ? Padding(
                        padding: EdgeInsets.only(bottom: 5),
                        child: Text(
                          "${results.length - 1} results",
                          textAlign: TextAlign.end,
                          style: TextStyle(
                            color: accentTextColor.withOpacity(0.75),
                            fontSize: headerFont,
                          ),
                        ),
                      )
                    : i == results.length
                        ? SizedBox(height: 12)
                        : SearchResultTile(
                            item: results[i],
                            onTap: () =>
                                _openItem(context, homeViewModel, results[i]),
                          ),
              ),
            ),
          );
  }
}
