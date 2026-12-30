import 'dart:math' as math;

import 'package:alchemy/core/view_models/home_view_model.dart';
import 'package:alchemy/ui/screens/effects.dart';
import 'package:alchemy/ui/screens/favourites.dart';
import 'package:alchemy/ui/screens/info.dart';
import 'package:alchemy/ui/screens/ingredients.dart';
import 'package:alchemy/ui/screens/potions.dart';
import 'package:alchemy/ui/screens/search.dart';
import 'package:alchemy/ui/values/responsive.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  final List<dynamic> bgs;
  HomeScreen(this.bgs);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  @override
  Widget build(BuildContext context) {
    final homeViewModel = Provider.of<HomeViewModel>(context);
    final accentTextColor = Theme.of(context).textTheme.bodyMedium!.color!;
    final screenHeight = MediaQuery.sizeOf(context).height;
    final iconSize = math.min(screenHeight * 0.04, 28.0);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          SystemNavigator.pop();
        }
      },
      child: DefaultTabController(
        initialIndex: 0,
        length: 4,
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: Theme.of(context).primaryColor,
            iconTheme: Theme.of(context).iconTheme,
            centerTitle: true,
            title: Text(
              "Skyrim: Alchenne",
              style: TextStyle(
                color: accentTextColor,
                fontSize: uiFont(context, 0.056),
              ),
            ),
            leading: IconButton(
              icon: Icon(Icons.info_outline),
              iconSize: iconSize,
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => InfoScreen(),
                ),
              ),
            ),
            actions: <Widget>[
              IconButton(
                padding: EdgeInsets.symmetric(horizontal: 15),
                icon: Icon(Icons.search),
                iconSize: iconSize,
                onPressed: () => showSearch(
                  context: context,
                  delegate: SearchScreen(widget.bgs),
                ),
              )
            ],
            bottom: TabBar(
              indicatorColor: accentTextColor,
              tabs: <Widget>[
                Tab(
                    child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 3),
                  child: Image.asset("assets/star.png"),
                )),
                Tab(child: Image.asset("assets/efeito.webp")),
                Tab(
                    child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 2),
                  child: Image.asset("assets/ingredient.png"),
                )),
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Tab(child: Image.asset("assets/potion.png")),
                )
              ],
            ),
          ),
          body: TabBarView(
            physics: homeViewModel.errorResponse == -1
                ? NeverScrollableScrollPhysics()
                : AlwaysScrollableScrollPhysics(),
            children: <Widget>[
              FavouritesTab(widget.bgs),
              EffectsTab(widget.bgs),
              IngredientsTab(widget.bgs),
              PotionTab(widget.bgs)
            ],
          ),
        ),
      ),
    );
  }
}
