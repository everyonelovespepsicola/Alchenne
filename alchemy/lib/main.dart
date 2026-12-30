import 'dart:math' as math;

import 'package:alchemy/core/view_models/home_view_model.dart';
import 'package:alchemy/information/all_info_json.dart';
import 'package:alchemy/ui/screens/splash.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);
    }
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<HomeViewModel>(
          create: (context) => HomeViewModel(),
        ),
        ChangeNotifierProvider<AllInfo>(
          create: (context) => AllInfo(),
        ),
      ],
      child: MaterialApp(
        title: 'Alchemy Lab',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primaryColor: Color(0xFF262b2f),
          canvasColor: Color(0xFF262b2f),
          iconTheme: IconThemeData(color: Color(0xFFfddfc0)),
          textTheme: TextTheme(
            bodyMedium: TextStyle(
              color: Color(0xFFfddfc0),
              fontSize: 20,
            ),
            titleLarge: TextStyle(color: Color(0xFFfddfc0)),
          ),
          inputDecorationTheme: InputDecorationTheme(
            hintStyle: TextStyle(color: Colors.grey[700]),
          ),
          textSelectionTheme: TextSelectionThemeData(
            cursorColor: Color(0xFFfddfc0),
          ),
          colorScheme: ColorScheme.dark(
            primary: Color(0xFF262b2f),
            secondary: Color(0xFF262b2f),
          ),
          tooltipTheme: TooltipThemeData(
            textStyle: TextStyle(
              color: Color(0xFFfddfc0),
            ),
          ),
        ),
        builder: (context, child) {
          if (child == null) return SizedBox.shrink();
          return LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth <= 480) {
                return child;
              }
              final frameWidth = math.min(constraints.maxWidth, 430.0);
              final frameHeight = math.min(constraints.maxHeight, 900.0);
              final mq = MediaQuery.of(context);
              return Container(
                color: Color(0xFF16191c),
                alignment: Alignment.center,
                child: Container(
                  width: frameWidth,
                  height: frameHeight,
                  decoration: BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black54,
                        blurRadius: 24,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: ClipRect(
                    child: MediaQuery(
                      data: mq.copyWith(
                        size: Size(frameWidth, frameHeight),
                      ),
                      child: child,
                    ),
                  ),
                ),
              );
            },
          );
        },
        home: SplashScreen(),
      ),
    );
  }
}

class MyBehavior extends ScrollBehavior {
  @override
  Widget buildOverscrollIndicator(
      BuildContext context, Widget child, ScrollableDetails details) {
    return child;
  }
}
