import 'dart:async';
import 'dart:math';

import 'package:alchemy/ui/screens/home.dart';
import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late Image logo;
  late Image loading;
  late Image background;
  late AssetImage bg1;
  late AssetImage bg2;
  late AssetImage bg3;
  late AssetImage bg4;

  late List<dynamic> currentBackground;
  bool bgColor = true;
  Timer? _navTimer;

  List<List<dynamic>> backgrounds = [
    [
      AssetImage("assets/bg/b1_1.webp"),
      AssetImage("assets/bg/b1_2.webp"),
      AssetImage("assets/bg/b1_3.webp"),
      AssetImage("assets/bg/b1_4.webp"),
      "assets/bg/background1.webp",
      const Alignment(0.0, 0.08),
    ],
    [
      AssetImage("assets/bg/b3_1.webp"),
      AssetImage("assets/bg/b3_2.webp"),
      AssetImage("assets/bg/b3_3.webp"),
      AssetImage("assets/bg/b3_4.webp"),
      "assets/bg/background3.webp",
      const Alignment(0.0, 0.05),
    ],
    [
      AssetImage("assets/bg/b4_1.jpg"),
      AssetImage("assets/bg/b4_2.jpg"),
      AssetImage("assets/bg/b4_3.jpg"),
      AssetImage("assets/bg/b4_4.jpg"),
      "assets/bg/background4.jpg",
      const Alignment(0.0, 0.18),
    ],
    [
      AssetImage("assets/bg/b5_1.jpg"),
      AssetImage("assets/bg/b5_2.jpg"),
      AssetImage("assets/bg/b5_3.jpg"),
      AssetImage("assets/bg/b5_4.jpg"),
      "assets/bg/background5.jpg",
      const Alignment(0.0, 0.15),
    ],
    [
      AssetImage("assets/bg/b6_1.webp"),
      AssetImage("assets/bg/b6_2.webp"),
      AssetImage("assets/bg/b6_3.webp"),
      AssetImage("assets/bg/b6_4.webp"),
      "assets/bg/background6.webp",
      const Alignment(0.0, -0.05),
    ]
  ];

  void chooseBackground() {
    var chosen = Random();
    int c = 1 + chosen.nextInt(5);
    currentBackground = backgrounds[c - 1];
    bgColor = true;
  }

  @override
  void initState() {
    super.initState();
    logo = Image.asset("assets/logo.png");
    loading = Image.asset("assets/loading.gif", scale: 10);

    chooseBackground();
    background = Image.asset(
      currentBackground[4],
      fit: BoxFit.cover,
      alignment: currentBackground[5] as Alignment,
    );
    bg1 = currentBackground[0];
    bg2 = currentBackground[1];
    bg3 = currentBackground[2];
    bg4 = currentBackground[3];

    _navTimer = Timer(
      Duration(seconds: 4),
      () {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) {
              return HomeScreen([bg1, bg2, bg3, bg4, background, bgColor]);
            },
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheImage(logo.image, context);
    precacheImage(loading.image, context);
    precacheImage(background.image, context);
    precacheImage(bg1, context);
    precacheImage(bg2, context);
    precacheImage(bg3, context);
    precacheImage(bg4, context);
    precacheImage(
        const AssetImage("assets/bg/background_khajiit.jpg"), context);
    precacheImage(
        const AssetImage("assets/bg/background_fishing.jpg"), context);
    precacheImage(
        const AssetImage("assets/bg/background_oblivion.jpg"), context);
  }

  @override
  Widget build(BuildContext context) {
    List<String> frases = [
      "Brewing Potions",
      "\"Browse to your heart's content\"",
      "\"Can I help with some herbal needs?\"",
      "Looking for Toldfir's missing alembic",
      "\"I offer remedies for ailments both common and rare\"",
      "Alchenne is here for all your discreet needs...",
      "\"Need some sort of toxin for a special occasion?\"",
      "\"Alchemy is simple. Unless, of course, you are simple\""
    ];

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            color: Theme.of(context).primaryColor,
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: Container(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: Theme.of(context).textTheme.bodyMedium!.color!,
                            width: 4,
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Theme.of(context).primaryColor,
                              width: 2,
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: CircleAvatar(
                            backgroundColor: Colors.white,
                            radius: 55,
                            child: logo,
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(top: 10),
                      ),
                      Text(
                        "Alchenne",
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                flex: 1,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    loading,
                    Padding(
                      padding: EdgeInsets.only(top: 20),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 30),
                      child: Text(
                        frases[Random().nextInt(8)],
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
