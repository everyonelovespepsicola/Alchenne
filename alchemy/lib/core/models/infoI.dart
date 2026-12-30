import 'dart:convert';

IngredienteInfo ingredienteInfoFromJson(String str) =>
    IngredienteInfo.fromJson(json.decode(str));

String ingredienteInfoToJson(IngredienteInfo data) =>
    json.encode(data.toJson());

class IngredienteInfo {
  String background;
  InnerLocations innerLocations;
  List<String> locations;
  String titleLocation;

  IngredienteInfo({
    required this.background,
    required this.innerLocations,
    required this.locations,
    required this.titleLocation,
  });

  factory IngredienteInfo.fromJson(Map<String, dynamic> json) =>
      IngredienteInfo(
        background: (json["background"] ?? "") as String,
        innerLocations: InnerLocations.fromJson(json["innerLocations"]),
        locations: List<String>.from(
            (json["locations"] as List? ?? const []).map((x) => x.toString())),
        titleLocation: (json["titleLocation"] ?? "") as String,
      );

  Map<String, dynamic> toJson() => {
        "background": background,
        "innerLocations": innerLocations.toJson(),
        "locations": List<dynamic>.from(locations.map((x) => x)),
        "titleLocation": titleLocation,
      };
}

class InnerLocations {
  List<int> indexes;
  List<List<String>> inners;

  InnerLocations({
    required this.indexes,
    required this.inners,
  });

  factory InnerLocations.fromJson(Map<String, dynamic> json) => InnerLocations(
        indexes: List<int>.from(
            (json["indexes"] as List? ?? const []).map((x) => (x as num).toInt())),
        inners: List<List<String>>.from(
            (json["inners"] as List? ?? const []).map((x) =>
                List<String>.from((x as List).map((e) => e.toString())))),
      );

  Map<String, dynamic> toJson() => {
        "indexes": List<dynamic>.from(indexes.map((x) => x)),
        "inners": List<dynamic>.from(
            inners.map((x) => List<dynamic>.from(x.map((x) => x)))),
      };
}
