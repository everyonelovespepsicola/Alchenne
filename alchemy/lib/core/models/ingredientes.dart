import 'dart:convert';

List<Ingredientes> ingredientesFromJson(String str) => List<Ingredientes>.from(
    json.decode(str).map((x) => Ingredientes.fromJson(x)));

String ingredientesToJson(List<Ingredientes> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class Ingredientes {
  AryEffect primaryEffect;
  AryEffect quaternaryEffect;
  AryEffect secondaryEffect;
  String? source;
  AryEffect tertiaryEffect;
  String title;
  String url;
  String value;
  String weight;

  Ingredientes({
    required this.primaryEffect,
    required this.quaternaryEffect,
    required this.secondaryEffect,
    this.source,
    required this.tertiaryEffect,
    required this.title,
    required this.url,
    required this.value,
    required this.weight,
  });

  factory Ingredientes.fromJson(Map<String, dynamic> json) => Ingredientes(
        primaryEffect: AryEffect.fromJson(json["primaryEffect"]),
        quaternaryEffect: AryEffect.fromJson(json["quaternaryEffect"]),
        secondaryEffect: AryEffect.fromJson(json["secondaryEffect"]),
        source: json["source"] as String?,
        tertiaryEffect: AryEffect.fromJson(json["tertiaryEffect"]),
        title: (json["title"] ?? "") as String,
        url: (json["url"] ?? "") as String,
        value: (json["value"] ?? "") as String,
        weight: (json["weight"] ?? "") as String,
      );

  Map<String, dynamic> toJson() => {
        "primaryEffect": primaryEffect.toJson(),
        "quaternaryEffect": quaternaryEffect.toJson(),
        "secondaryEffect": secondaryEffect.toJson(),
        if (source != null) "source": source,
        "tertiaryEffect": tertiaryEffect.toJson(),
        "title": title,
        "url": url,
        "value": value,
        "weight": weight,
      };
}

class AryEffect {
  String title;
  String url;

  AryEffect({
    required this.title,
    required this.url,
  });

  factory AryEffect.fromJson(Map<String, dynamic> json) => AryEffect(
        title: (json["title"] ?? "") as String,
        url: (json["url"] ?? "") as String,
      );

  Map<String, dynamic> toJson() => {
        "title": title,
        "url": url,
      };
}
