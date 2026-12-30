import 'dart:math' as math;

import 'package:alchemy/core/view_models/home_view_model.dart';
import 'package:alchemy/ui/values/responsive.dart';
import 'package:alchemy/ui/values/strings.dart';
import 'package:alchemy/ui/widgets/effect_info.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:provider/provider.dart';
import 'package:html2md/html2md.dart' as html2md;
import 'package:url_launcher/url_launcher.dart';

class IngredientInfo extends StatelessWidget {
  IngredientInfo(this.bgs);

  final List<dynamic> bgs;

  Widget _buildHeaderBackground(String? source) {
    switch (source) {
      case "khajiit":
        return Image.asset(
          "assets/bg/background_khajiit.jpg",
          fit: BoxFit.cover,
          alignment: const Alignment(0.35, 0.56),
        );
      case "fishing":
        return Image.asset(
          "assets/bg/background_fishing.jpg",
          fit: BoxFit.cover,
          alignment: const Alignment(0.0, 0.45),
        );
      case "oblivion":
        return Image.asset(
          "assets/bg/background_oblivion.jpg",
          fit: BoxFit.cover,
          alignment: const Alignment(0.0, 0.35),
        );
      default:
        return bgs[4];
    }
  }

  @override
  Widget build(BuildContext context) {
    final homeViewModel = Provider.of<HomeViewModel>(context);
    final accentTextColor = Theme.of(context).textTheme.bodyMedium!.color!;
    final currentIngredient = homeViewModel.currentIngredient;
    final currentIInfo = homeViewModel.currentIInfo;
    final effects = homeViewModel.getIngredientsEffects();
    final screenWidth = MediaQuery.sizeOf(context).width;
    final screenHeight = MediaQuery.sizeOf(context).height;
    final headerHeight = math.max(190.0, math.min(screenHeight / 3, 280.0));
    final avatarSize = math.min(headerHeight * 0.6, 160.0);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).primaryColor,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: Theme.of(context).iconTheme.color,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(
          currentIngredient?.title ?? "",
          style: TextStyle(
            color: accentTextColor,
            fontSize: uiFont(context, 0.0485),
          ),
        ),
      ),
      body: currentIngredient == null || currentIInfo == null
          ? Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(accentTextColor),
              ),
            )
          : ListView(
              shrinkWrap: true,
              children: <Widget>[
                Container(
                  height: headerHeight,
                  child: Stack(
                    children: <Widget>[
                      Center(
                        child: Container(
                            width: double.infinity,
                            height: double.infinity,
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: accentTextColor,
                              ),
                            ),
                            child: _buildHeaderBackground(
                                currentIngredient.source)),
                      ),
                      Center(
                        child: Container(
                          width: avatarSize,
                          height: avatarSize,
                          decoration: BoxDecoration(
                            border: Border.all(color: accentTextColor),
                            borderRadius: BorderRadius.all(Radius.circular(80)),
                          ),
                          child: CircleAvatar(
                            backgroundColor: Colors.black.withOpacity(0.7),
                            child: Image.asset(
                              "assets/ingredients/${currentIngredient.title.replaceAll(" ", "")}.png",
                              fit: BoxFit.contain,
                              scale: 1.1,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 10),
                Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: 960),
                    child: Column(
                      children: <Widget>[
                        ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: 540),
                          child: GridView.count(
                            shrinkWrap: true,
                            crossAxisCount: 2,
                            childAspectRatio: 3,
                            physics: NeverScrollableScrollPhysics(),
                            children: List.generate(
                            effects.length,
                            (int index) => Stack(
                              children: <Widget>[
                                Card(
                                  color: Theme.of(context)
                                      .primaryColor
                                      .withOpacity(0.1),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    side: BorderSide(color: Colors.black38),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: <Widget>[
                                      Image.asset(
                                        homeViewModel.getEfeitoImage(
                                            effects[index].title),
                                      ),
                                      Expanded(
                                        child: Container(
                                          margin: EdgeInsets.only(right: 10),
                                          child: Text(
                                            effects[index].title,
                                            softWrap: true,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                                fontSize:
                                                    uiFont(context, 0.039),
                                                color: accentTextColor),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  margin: EdgeInsets.all(5),
                                  child: TextButton(
                                    style: TextButton.styleFrom(
                                      padding: EdgeInsets.zero,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    child: Container(),
                                    onPressed: () {
                                      final effectTitle = effects[index].title;
                                      homeViewModel.changeItem3(effectTitle);
                                      homeViewModel.nulifyCurrentInfo2();
                                      homeViewModel.getInfoE(effectTitle);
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
                        ),
                        ),
                        Padding(
                          padding: EdgeInsets.all(10),
                          child: ListView(
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),
                            children: <Widget>[
                              currentIInfo.background == ""
                                  ? Container()
                                  : Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: <Widget>[
                                        Padding(
                                          padding: EdgeInsets.only(top: 10),
                                          child: TextButton(
                                            onPressed: () => homeViewModel
                                                .changeMostrarBackground(),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: <Widget>[
                                                Text(
                                                  "Background",
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                    fontSize:
                                                        uiFont(context, 0.051),
                                                    color: accentTextColor,
                                                  ),
                                                ),
                                                Icon(
                                                  homeViewModel
                                                          .mostrarBackground
                                                      ? Icons
                                                          .keyboard_arrow_down
                                                      : Icons
                                                          .keyboard_arrow_left,
                                                  color: accentTextColor,
                                                )
                                              ],
                                            ),
                                          ),
                                        ),
                                        Container(
                                          child: homeViewModel.mostrarBackground
                                              ? Padding(
                                                  padding: EdgeInsets.symmetric(
                                                      vertical: 5),
                                                  child: InfoTexts(
                                                      info: currentIInfo
                                                          .background),
                                                )
                                              : Container(),
                                        ),
                                      ],
                                    ),
                              Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: TextButton(
                                  onPressed: () =>
                                      homeViewModel.changeMostrarLocations(),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: <Widget>[
                                      Text(
                                        "Locations",
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: uiFont(context, 0.051),
                                          color: accentTextColor,
                                        ),
                                      ),
                                      Icon(
                                        homeViewModel.mostrarLocations
                                            ? Icons.keyboard_arrow_down
                                            : Icons.keyboard_arrow_left,
                                        color: accentTextColor,
                                      )
                                    ],
                                  ),
                                ),
                              ),
                              currentIInfo.titleLocation == ""
                                  ? Container()
                                  : Container(
                                      child: homeViewModel.mostrarLocations
                                          ? Padding(
                                              padding: EdgeInsets.only(top: 5),
                                              child: InfoTexts(
                                                  info: currentIInfo
                                                      .titleLocation),
                                            )
                                          : Container(),
                                    ),
                              currentIInfo.locations.isEmpty
                                  ? Container()
                                  : homeViewModel.mostrarLocations
                                      ? ListView.separated(
                                          separatorBuilder: (BuildContext bc,
                                                  int index) =>
                                              SizedBox(height: 10),
                                          padding: EdgeInsets.symmetric(
                                              vertical: 10),
                                          shrinkWrap: true,
                                          itemCount:
                                              currentIInfo.locations.length,
                                          physics:
                                              NeverScrollableScrollPhysics(),
                                          itemBuilder:
                                              (BuildContext bc, int index) {
                                            return Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: <Widget>[
                                                Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: <Widget>[
                                                    Text("▫ "),
                                                    Expanded(
                                                      child: InfoTexts(
                                                          info: currentIInfo
                                                                  .locations[
                                                              index]),
                                                    ),
                                                  ],
                                                ),
                                                currentIInfo.innerLocations
                                                        .indexes.isEmpty
                                                    ? Container()
                                                    : currentIInfo
                                                            .innerLocations
                                                            .indexes
                                                            .contains(index)
                                                        ? ListView.separated(
                                                            physics:
                                                                NeverScrollableScrollPhysics(),
                                                            padding:
                                                                EdgeInsets.only(
                                                                    top: 10),
                                                            shrinkWrap: true,
                                                            separatorBuilder: (BuildContext
                                                                        bc,
                                                                    int i) =>
                                                                SizedBox(
                                                                    height: 5),
                                                            itemCount: currentIInfo
                                                                .innerLocations
                                                                .inners[homeViewModel
                                                                    .returnLi(
                                                                        index)]
                                                                .length,
                                                            itemBuilder: (BuildContext
                                                                        bc,
                                                                    int i) =>
                                                                Row(
                                                              mainAxisSize:
                                                                  MainAxisSize
                                                                      .min,
                                                              crossAxisAlignment:
                                                                  CrossAxisAlignment
                                                                      .start,
                                                              mainAxisAlignment:
                                                                  MainAxisAlignment
                                                                      .center,
                                                              children: <Widget>[
                                                                Padding(
                                                                  padding: EdgeInsets.only(
                                                                      left: math.min(
                                                                          screenWidth *
                                                                              0.1,
                                                                          40.0)),
                                                                  child: Text(
                                                                      "▫ "),
                                                                ),
                                                                Expanded(
                                                                  child:
                                                                      InfoTexts(
                                                                    info: currentIInfo
                                                                            .innerLocations
                                                                            .inners[
                                                                        homeViewModel.returnLi(index)][i],
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          )
                                                        : Container()
                                              ],
                                            );
                                          },
                                        )
                                      : Container(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class InfoTexts extends StatelessWidget {
  const InfoTexts({
    Key? key,
    required this.info,
  }) : super(key: key);

  final String info;

  @override
  Widget build(BuildContext context) {
    final homeViewModel = Provider.of<HomeViewModel>(context);
    final accentTextColor = Theme.of(context).textTheme.bodyMedium!.color!;
    final fontSize = uiFont(context, 0.044);

    return MarkdownBody(
      shrinkWrap: true,
      data: html2md.convert(info),
      onTapLink: (String text, String? href, String title) async {
        final resolved =
            homeViewModel.resolveExternalUrl(INGREDIENT_URL, href);
        if (resolved == null) return;
        final uri = Uri.tryParse(resolved);
        if (uri != null && await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        }
      },
      styleSheet: MarkdownStyleSheet(
        textAlign: WrapAlignment.spaceBetween,
        a: TextStyle(
          color: Colors.blue,
          fontSize: fontSize,
        ),
        p: TextStyle(
          color: accentTextColor,
          fontSize: fontSize,
        ),
      ),
    );
  }
}
