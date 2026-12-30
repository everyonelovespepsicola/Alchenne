import 'package:alchemy/core/view_models/home_view_model.dart';
import 'package:alchemy/ui/values/responsive.dart';
import 'package:alchemy/ui/widgets/search_result_tile.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PotionSearchScreen extends SearchDelegate {
  int slot = 0;
  PotionSearchScreen({required this.slot});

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
    final accentTextColor = Theme.of(context).textTheme.bodyMedium!.color!;
    final headerFont = uiFont(context, 0.044);

    List<dynamic> results = [""];
    for (var item in homeViewModel.ingredientes) {
      if (item.title.toUpperCase().contains(query.toUpperCase())) {
        results.add(item);
      }
    }
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 860),
        child: Padding(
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
                        onTap: () {
                          homeViewModel.updatePotionIngredients(
                              slot, results[i]);
                          homeViewModel.updatePossiblePotions();
                          close(context, null);
                        },
                      ),
          ),
        ),
      ),
    );
  }
}
