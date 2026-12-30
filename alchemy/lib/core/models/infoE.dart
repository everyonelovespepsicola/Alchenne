import 'dart:convert';

EfeitoInfo efeitoInfoFromJson(String str) =>
    EfeitoInfo.fromJson(json.decode(str));

String efeitoInfoToJson(EfeitoInfo data) => json.encode(data.toJson());

class EfeitoInfo {
  String school;
  String type;
  double schoolsize;

  EfeitoInfo({
    required this.school,
    required this.type,
    required this.schoolsize,
  });

  factory EfeitoInfo.fromJson(Map<String, dynamic> json) => EfeitoInfo(
        school: (json["School"] ?? "") as String,
        type: (json["Type"] ?? "") as String,
        schoolsize: ((json["Schoolsize"] ?? 0) as num).toDouble(),
      );

  Map<String, dynamic> toJson() => {
        "School": school,
        "Type": type,
        "Schoolsize": schoolsize,
      };
}
