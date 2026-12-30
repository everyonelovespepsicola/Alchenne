import 'dart:convert';

List<Efeitos> efeitosFromJson(String str) =>
    List<Efeitos>.from(json.decode(str).map((x) => Efeitos.fromJson(x)));

String efeitosToJson(List<Efeitos> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class Efeitos {
  String description;
  String icon;
  List<String> ingredients;
  String title;
  String url;

  Efeitos({
    required this.description,
    required this.icon,
    required this.ingredients,
    required this.title,
    required this.url,
  });

  factory Efeitos.fromJson(Map<String, dynamic> json) => Efeitos(
        description: (json["description"] ?? "") as String,
        icon: (json["icon"] ?? "") as String,
        ingredients: List<String>.from(
            (json["ingredients"] as List? ?? const []).map((x) => x.toString())),
        title: (json["title"] ?? "") as String,
        url: (json["url"] ?? "") as String,
      );

  Map<String, dynamic> toJson() => {
        "description": description,
        "icon": icon,
        "ingredients": List<dynamic>.from(ingredients.map((x) => x)),
        "title": title,
        "url": url,
      };
}
