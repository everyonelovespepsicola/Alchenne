import 'dart:math' as math;

import 'package:alchemy/core/view_models/home_view_model.dart';
import 'package:alchemy/ui/values/responsive.dart';
import 'package:alchemy/ui/values/strings.dart';
import 'package:alchemy/ui/widgets/ingred_info.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:provider/provider.dart';
import 'package:html2md/html2md.dart' as html2md;
import 'package:url_launcher/url_launcher.dart';

class EffectInfo extends StatelessWidget {
  EffectInfo(this.bgs);

  final List<dynamic> bgs;

  @override
  Widget build(BuildContext context) {
    final homeViewModel = Provider.of<HomeViewModel>(context);
    final accentTextColor = Theme.of(context).textTheme.bodyMedium!.color!;
    final currentEffect = homeViewModel.currentEffect;
    final currentEInfo = homeViewModel.currentEInfo;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final screenHeight = MediaQuery.sizeOf(context).height;
    final headerHeight = math.max(190.0, math.min(screenHeight / 3, 280.0));
    final avatarSize = math.min(headerHeight * 0.6, 160.0);
    final contentWidth = math.min(screenWidth, 960.0);
    final gridColumns = (contentWidth / 230).floor().clamp(2, 4);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).primaryColor,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: Theme.of(context).iconTheme.color,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          currentEffect?.title ?? "",
          style: TextStyle(
            color: accentTextColor,
            fontSize: uiFont(context, 0.0485),
          ),
        ),
      ),
      body: currentEffect == null || currentEInfo == null
          ? Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(accentTextColor),
              ),
            )
          : ListView(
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
                              border: Border.all(color: accentTextColor),
                            ),
                            child: bgs[4]),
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
                              currentEffect.icon,
                              fit: BoxFit.contain,
                              scale: 1.1,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 8,
                        left: 16,
                        right: 16,
                        child: Center(
                          child: Container(
                            color: Colors.black.withOpacity(0.5),
                            padding: EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            child: Text(
                              "\"" + currentEffect.description + "\"",
                              style: TextStyle(
                                fontSize: uiFont(context, 0.034),
                                color: Colors.white,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: 960),
                    child: Padding(
                      padding: EdgeInsets.all(10),
                      child: ListView(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: MarkdownBody(
                                  shrinkWrap: true,
                                  data: "School: " +
                                      html2md.convert(currentEInfo.school),
                                  onTapLink: (String text, String? href,
                                      String title) async {
                                    final resolved =
                                        homeViewModel.resolveExternalUrl(
                                            EFEITO_URL, href);
                                    if (resolved == null) return;
                                    final uri = Uri.tryParse(resolved);
                                    if (uri != null &&
                                        await canLaunchUrl(uri)) {
                                      await launchUrl(uri,
                                          mode: LaunchMode.externalApplication);
                                    }
                                  },
                                  styleSheet: MarkdownStyleSheet(
                                    textAlign: WrapAlignment.center,
                                    a: TextStyle(
                                      color: Colors.blue,
                                      fontSize: uiFont(context, 0.0485),
                                    ),
                                    p: TextStyle(
                                      color: accentTextColor,
                                      fontSize: uiFont(context, 0.0485),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 3),
                          Align(
                            alignment: Alignment.center,
                            child: Text(
                              "Type: " + currentEInfo.type,
                              style: TextStyle(
                                fontSize: uiFont(context, 0.0485),
                              ),
                            ),
                          ),
                          SizedBox(height: 3),
                          GridView.count(
                            padding: EdgeInsets.symmetric(vertical: 10),
                            shrinkWrap: true,
                            crossAxisCount: gridColumns,
                            childAspectRatio: 3,
                            physics: NeverScrollableScrollPhysics(),
                            children: List.generate(
                              currentEffect.ingredients.length,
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
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: <Widget>[
                                        Padding(
                                          padding: EdgeInsets.all(5),
                                          child: Image.asset(
                                              "assets/ingredients/${currentEffect.ingredients[index].replaceAll(" ", "")}.png"),
                                        ),
                                        Expanded(
                                          child: Container(
                                            margin: EdgeInsets.only(right: 10),
                                            child: Text(
                                              currentEffect.ingredients[index],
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
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                      ),
                                      child: Container(),
                                      onPressed: () {
                                        final ingTitle =
                                            currentEffect.ingredients[index];
                                        homeViewModel.changeItem4(ingTitle);
                                        homeViewModel.nulifyCurrentInfo();
                                        homeViewModel.fecharInfos();
                                        homeViewModel.getInfoI(ingTitle);
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                IngredientInfo(bgs),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
