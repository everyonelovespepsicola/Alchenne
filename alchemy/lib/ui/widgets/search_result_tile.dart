import 'package:alchemy/core/models/efeitos.dart';
import 'package:alchemy/core/models/ingredientes.dart';
import 'package:alchemy/core/view_models/home_view_model.dart';
import 'package:alchemy/ui/values/responsive.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SearchResultTile extends StatelessWidget {
  final dynamic item;
  final VoidCallback onTap;
  final Widget? trailing;

  const SearchResultTile({
    Key? key,
    required this.item,
    required this.onTap,
    this.trailing,
  }) : super(key: key);

  Widget _buildMiniEffect(
    HomeViewModel vm,
    String title,
    double fontSize,
    Color textColor,
  ) {
    return Expanded(
      child: Padding(
        padding: EdgeInsets.only(right: 6, top: 2),
        child: Row(
          children: <Widget>[
            Image.asset(
              vm.getEfeitoImage(title),
              width: 14,
              height: 14,
              fit: BoxFit.contain,
            ),
            SizedBox(width: 4),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: fontSize,
                  color: textColor.withOpacity(0.88),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final homeViewModel = Provider.of<HomeViewModel>(context, listen: false);
    final accentTextColor = Theme.of(context).textTheme.bodyMedium!.color!;
    final titleFont = uiFont(context, 0.044);
    final subFont = uiFont(context, 0.031);

    if (item is Ingredientes) {
      final ing = item as Ingredientes;
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Image.asset(
                "assets/ingredients/${ing.title.replaceAll(" ", "")}.png",
                width: 42,
                height: 42,
                fit: BoxFit.contain,
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            ing.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: accentTextColor,
                              fontSize: titleFont,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        Image.asset("assets/quill.webp", width: 13, height: 13),
                        SizedBox(width: 2),
                        Text(
                          ing.weight,
                          style: TextStyle(
                            color: accentTextColor.withOpacity(0.8),
                            fontSize: subFont,
                          ),
                        ),
                        SizedBox(width: 8),
                        Image.asset("assets/coin.png", width: 13, height: 13),
                        SizedBox(width: 3),
                        Text(
                          ing.value,
                          style: TextStyle(
                            color: accentTextColor.withOpacity(0.8),
                            fontSize: subFont,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 3),
                    Row(
                      children: <Widget>[
                        _buildMiniEffect(
                          homeViewModel,
                          ing.primaryEffect.title,
                          subFont,
                          accentTextColor,
                        ),
                        _buildMiniEffect(
                          homeViewModel,
                          ing.secondaryEffect.title,
                          subFont,
                          accentTextColor,
                        ),
                      ],
                    ),
                    Row(
                      children: <Widget>[
                        _buildMiniEffect(
                          homeViewModel,
                          ing.tertiaryEffect.title,
                          subFont,
                          accentTextColor,
                        ),
                        _buildMiniEffect(
                          homeViewModel,
                          ing.quaternaryEffect.title,
                          subFont,
                          accentTextColor,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
        ),
      );
    }

    final eff = item as Efeitos;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Image.asset(
              eff.icon,
              width: 38,
              height: 38,
              fit: BoxFit.contain,
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          eff.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: accentTextColor,
                            fontSize: titleFont,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Text(
                        "${eff.ingredients.length} ingredients",
                        style: TextStyle(
                          color: accentTextColor.withOpacity(0.7),
                          fontSize: subFont,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 3),
                  Text(
                    eff.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: accentTextColor.withOpacity(0.85),
                      fontSize: subFont,
                    ),
                  ),
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}
