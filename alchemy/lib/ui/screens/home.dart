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
  final List<dynamic>? bgs;
  HomeScreen([this.bgs]);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  static final List<List<dynamic>> _themes = [
    [
      const AssetImage("assets/bg/b1_1.webp"),
      const AssetImage("assets/bg/b1_2.webp"),
      const AssetImage("assets/bg/b1_3.webp"),
      const AssetImage("assets/bg/b1_4.webp"),
      "assets/bg/background1.webp",
      const Alignment(0.0, 0.05),
    ],
    [
      const AssetImage("assets/bg/b3_1.webp"),
      const AssetImage("assets/bg/b3_2.webp"),
      const AssetImage("assets/bg/b3_3.webp"),
      const AssetImage("assets/bg/b3_4.webp"),
      "assets/bg/background3.webp",
      const Alignment(0.0, 0.0),
    ],
    [
      const AssetImage("assets/bg/b4_1.jpg"),
      const AssetImage("assets/bg/b4_2.jpg"),
      const AssetImage("assets/bg/b4_3.jpg"),
      const AssetImage("assets/bg/b4_4.jpg"),
      "assets/bg/background4.jpg",
      const Alignment(0.0, 0.35),
    ],
    [
      const AssetImage("assets/bg/b5_1.jpg"),
      const AssetImage("assets/bg/b5_2.jpg"),
      const AssetImage("assets/bg/b5_3.jpg"),
      const AssetImage("assets/bg/b5_4.jpg"),
      "assets/bg/background5.jpg",
      const Alignment(0.0, 0.05),
    ],
    [
      const AssetImage("assets/bg/b6_1.webp"),
      const AssetImage("assets/bg/b6_2.webp"),
      const AssetImage("assets/bg/b6_3.webp"),
      const AssetImage("assets/bg/b6_4.webp"),
      "assets/bg/background6.webp",
      const Alignment(0.0, 0.1),
    ],
  ];

  late final List<dynamic> _bgs;
  Image? _headerImage;
  bool _precached = false;

  @override
  void initState() {
    super.initState();
    if (widget.bgs != null) {
      _bgs = widget.bgs!;
    } else {
      final chosen = _themes[math.Random().nextInt(_themes.length)];
      _headerImage = Image.asset(
        chosen[4] as String,
        fit: BoxFit.cover,
        alignment: chosen[5] as Alignment,
      );
      _bgs = [
        chosen[0],
        chosen[1],
        chosen[2],
        chosen[3],
        _headerImage!,
        true,
      ];
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_precached && _headerImage != null) {
      _precached = true;
      precacheImage(_headerImage!.image, context);
      precacheImage(_bgs[0] as ImageProvider, context);
      precacheImage(_bgs[1] as ImageProvider, context);
      precacheImage(_bgs[2] as ImageProvider, context);
      precacheImage(_bgs[3] as ImageProvider, context);
      precacheImage(
          const AssetImage("assets/bg/background_khajiit.jpg"), context);
      precacheImage(
          const AssetImage("assets/bg/background_fishing.jpg"), context);
      precacheImage(
          const AssetImage("assets/bg/background_oblivion.jpg"), context);
    }
  }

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
                  delegate: SearchScreen(_bgs),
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
              FavouritesTab(_bgs),
              EffectsTab(_bgs),
              IngredientsTab(_bgs),
              PotionTab(_bgs)
            ],
          ),
        ),
      ),
    );
  }
}
