import 'dart:convert';

import 'package:alchemy/core/models/efeitos.dart';
import 'package:alchemy/core/models/infoE.dart';
import 'package:alchemy/core/models/infoI.dart';
import 'package:alchemy/core/models/ingredientes.dart';
import 'package:alchemy/core/view_models/base_view_model.dart';
import 'package:alchemy/information/all_info_json.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeViewModel extends BaseViewModel {
  List<Ingredientes> ingredientes = [];
  List<Efeitos> efeitos = [];
  List<dynamic> ingredientsEffects = [];

  List<IngredienteInfo> iInfos = [];
  List<EfeitoInfo> eInfos = [];

  List<Ingredientes?> potionIngredients = [null, null, null];
  List<List<dynamic>> possiblePotions = [];

  Ingredientes? currentIngredient;
  Efeitos? currentEffect;
  IngredienteInfo? currentIInfo;
  EfeitoInfo? currentEInfo;

  int errorResponse = 0;

  int currentPositionOnAlphabetScroll = -1;
  int currentPositionOnAlphabetScroll2 = -1;
  int currentPositionOnAlphabetScroll3 = -1;
  int currentPositionOnAlphabetScroll4 = -1;
  String alphabetBubble = "";

  bool mostrarBackground = false;
  bool mostrarLocations = false;

  GlobalKey sizeC = GlobalKey();
  GlobalKey sizeC2 = GlobalKey();
  GlobalKey sizeC3 = GlobalKey();
  GlobalKey sizeC4 = GlobalKey();

  double? heightOfItem;
  bool aux = false;

  List<int> favIngredientes = [];
  List<int> favIColors = [];
  List<Color> colors = [
    Colors.red,
    Colors.orange,
    Colors.yellow,
    Colors.green,
    Colors.blue,
    Colors.blue[900]!,
    Colors.purple,
    Color(0xFFfddfc0),
  ];
  List<int> favEfeitos = [];
  bool currentFav = true;

  List<List<int>> recentes = [];

  HomeViewModel() {
    mostrarBackground = false;
    mostrarLocations = false;
    getIngredients();
    getEffects();
    getFavs();
    getRecentes();

    potionIngredients = [null, null, null];
  }

  /// Maps ingredient effect aliases (e.g. "Paralyze") to the canonical effect title ("Paralysis").
  String resolveEffectTitle(String title) {
    if (title == "Paralyze") {
      return "Paralysis";
    }
    return title;
  }

  void getIngredients() {
    ingredientes = ingredientesFromJson(jsonEncode(AllInfo().ingredientes));
    for (var item in ingredientes) {
      ingredientsEffects.add(item);
    }
    ingredientsEffects.sort((a, b) => a.title.compareTo(b.title));
    iInfos = [];
    for (var item in AllInfo().ingredientesInfo) {
      iInfos.add(ingredienteInfoFromJson(json.encode(item)));
    }
    notifyListeners();
  }

  void getEffects() {
    efeitos = efeitosFromJson(jsonEncode(AllInfo().efeitos));
    eInfos = [];
    for (var item in AllInfo().efeitosInfo) {
      eInfos.add(efeitoInfoFromJson(json.encode(item)));
    }
    for (var item in efeitos) {
      ingredientsEffects.add(item);
    }
    ingredientsEffects.sort((a, b) => a.title.compareTo(b.title));
    notifyListeners();
  }

  void nulifyCurrentInfo() {
    currentIInfo = null;
    notifyListeners();
  }

  void nulifyCurrentInfo2() {
    currentEInfo = null;
    notifyListeners();
  }

  void getInfoI(dynamic index) {
    if (index is int) {
      if (index >= 0 && index < iInfos.length) {
        currentIInfo = iInfos[index];
      }
    } else {
      for (var i = 0; i < ingredientes.length; i++) {
        if (ingredientes[i].title == index) {
          currentIInfo = iInfos[i];
          break;
        }
      }
    }
    notifyListeners();
  }

  void getInfoE(dynamic index) {
    if (index is int) {
      if (index >= 0 && index < eInfos.length) {
        currentEInfo = eInfos[index];
      }
    } else if (index is String) {
      final resolved = resolveEffectTitle(index);
      for (var i = 0; i < efeitos.length; i++) {
        if (efeitos[i].title == resolved) {
          currentEInfo = eInfos[i];
          break;
        }
      }
    }
    notifyListeners();
  }

  void refresh() {
    errorResponse = 0;
    ingredientsEffects.clear();
    getIngredients();
    getEffects();
    notifyListeners();
  }

  void changeItem(Ingredientes item) {
    currentIngredient = item;
    notifyListeners();
  }

  void changeItem2(Efeitos item) {
    currentEffect = item;
    notifyListeners();
  }

  void changeItem3(String title) {
    final resolved = resolveEffectTitle(title);
    for (var item in efeitos) {
      if (item.title == resolved) {
        currentEffect = item;
        notifyListeners();
        return;
      }
    }
  }

  void changeItem4(String title) {
    for (var item in ingredientes) {
      if (item.title == title) {
        currentIngredient = item;
        notifyListeners();
        return;
      }
    }
  }

  void updatePosition(int i) {
    currentPositionOnAlphabetScroll = i;
    notifyListeners();
  }

  void updatePosition2(int i) {
    currentPositionOnAlphabetScroll2 = i;
    notifyListeners();
  }

  void updatePosition3(int i) {
    currentPositionOnAlphabetScroll3 = i;
    notifyListeners();
  }

  void updatePosition4(int i) {
    currentPositionOnAlphabetScroll4 = i;
    notifyListeners();
  }

  void changeBubble(String b) {
    alphabetBubble = b;
    notifyListeners();
  }

  int returnLi(int index) {
    final info = currentIInfo;
    if (info == null) return 0;
    for (var i = 0; i < info.innerLocations.indexes.length; i++) {
      if (info.innerLocations.indexes[i] == index) {
        return i;
      }
    }
    return 0;
  }

  void changeMostrarBackground() {
    mostrarBackground = !mostrarBackground;
    notifyListeners();
  }

  void changeMostrarLocations() {
    mostrarLocations = !mostrarLocations;
    notifyListeners();
  }

  void fecharInfos() {
    mostrarLocations = false;
    mostrarBackground = false;
    notifyListeners();
  }

  void updatePotionIngredients(int slot, Ingredientes? ingredient) {
    potionIngredients[slot - 1] = ingredient;
    notifyListeners();
  }

  void updateContainerHeight(double height) {
    if (height > 0 && heightOfItem != height) {
      heightOfItem = height;
      notifyListeners();
    }
  }

  void updateCurrentFav(bool aux) {
    currentFav = aux;
    notifyListeners();
  }

  void updateIFavList(int index, int? color) {
    if (favIngredientes.contains(index)) {
      for (var i = favIngredientes.length - 1; i >= 0; i--) {
        if (favIngredientes[i] == index) {
          if (i < favIColors.length) {
            favIColors.removeAt(i);
          }
          favIngredientes.removeAt(i);
        }
      }
    } else if (color != null) {
      favIngredientes.add(index);
      favIngredientes.sort();
      for (var i = 0; i < favIngredientes.length; i++) {
        if (favIngredientes[i] == index) {
          favIColors.insert(i, color);
          break;
        }
      }
    }
    saveFavs(true);
    notifyListeners();
  }

  void updateEFavList(int index) {
    if (favEfeitos.contains(index)) {
      favEfeitos.remove(index);
    } else {
      favEfeitos.add(index);
      favEfeitos.sort();
    }
    saveFavs(false);
    notifyListeners();
  }

  int getColor(int index) {
    for (var i = 0; i < favIngredientes.length; i++) {
      if (favIngredientes[i] == index && i < favIColors.length) {
        return i;
      }
    }
    return 0;
  }

  void updatePossiblePotions() {
    possiblePotions = [];
    for (var item in efeitos) {
      final matchedSlots = <int>[];
      for (var slotIndex = 0; slotIndex < potionIngredients.length; slotIndex++) {
        final ing = potionIngredients[slotIndex];
        if (ing != null && item.ingredients.contains(ing.title)) {
          matchedSlots.add(slotIndex + 1);
        }
      }
      if (matchedSlots.length >= 2) {
        possiblePotions.add([item, matchedSlots.map((s) => "[$s]").join(" ")]);
      }
    }
    notifyListeners();
  }

  /// Resolves a Markdown link href into an external URL, or null for anchor-only/invalid links.
  String? resolveExternalUrl(String baseUrl, String? href) {
    if (href == null) return null;
    final trimmed = href.trim();
    if (trimmed.isEmpty || trimmed.startsWith('#')) return null;
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    if (trimmed.startsWith('/')) {
      return '$baseUrl$trimmed';
    }
    return '$baseUrl/$trimmed';
  }

  String getEfeitoImage(String nomeEfeito) {
    final resolved = resolveEffectTitle(nomeEfeito);
    for (var item in efeitos) {
      if (item.title == resolved) {
        return item.icon;
      }
    }
    return efeitos.isNotEmpty ? efeitos.first.icon : "";
  }

  List<AryEffect> getIngredientsEffects() {
    final ing = currentIngredient;
    if (ing == null) return [];
    return [
      ing.primaryEffect,
      ing.secondaryEffect,
      ing.tertiaryEffect,
      ing.quaternaryEffect,
    ];
  }

  bool isLetter(String letter, String tab) {
    if (tab == "ingrediente") {
      return ingredientes.any((item) => item.title.startsWith(letter));
    } else if (tab == "efeito") {
      return efeitos.any((item) => item.title.startsWith(letter));
    } else if (tab == "favEfeito") {
      return favEfeitos.any(
          (idx) => idx >= 0 && idx < efeitos.length && efeitos[idx].title.startsWith(letter));
    } else if (tab == "favIngrediente") {
      return favIngredientes.any((idx) =>
          idx >= 0 && idx < ingredientes.length && ingredientes[idx].title.startsWith(letter));
    }
    return false;
  }

  void getPosition(int index, String tab, ScrollController c,
      {int crossAxisCount = 2}) {
    if (!c.hasClients) return;
    final itemHeight = heightOfItem;
    if (itemHeight == null) return;
    final cols = crossAxisCount < 1 ? 1 : crossAxisCount;

    final letter = String.fromCharCode(65 + index);
    void jumpClamped(int listIndex, void Function(int) updater) {
      final rawOffset = (listIndex ~/ cols).toDouble() * (itemHeight + 20);
      final clamped = rawOffset.clamp(0.0, c.position.maxScrollExtent);
      c.jumpTo(clamped);
      updater(index);
      changeBubble(letter);
    }

    if (tab == "ingrediente") {
      if (letter == "Y") {
        c.jumpTo(c.position.maxScrollExtent);
        updatePosition(index);
        changeBubble(letter);
      } else {
        for (var i = 0; i < ingredientes.length; i++) {
          if (ingredientes[i].title.startsWith(letter)) {
            jumpClamped(i, updatePosition);
            break;
          }
        }
      }
    } else if (tab == "efeito") {
      for (var i = 0; i < efeitos.length; i++) {
        if (efeitos[i].title.startsWith(letter)) {
          jumpClamped(i, updatePosition2);
          break;
        }
      }
    } else if (tab == "favEfeito") {
      for (var i = 0; i < favEfeitos.length; i++) {
        final effIdx = favEfeitos[i];
        if (effIdx >= 0 &&
            effIdx < efeitos.length &&
            efeitos[effIdx].title.startsWith(letter)) {
          jumpClamped(i, updatePosition3);
          break;
        }
      }
    } else if (tab == "favIngrediente") {
      for (var i = 0; i < favIngredientes.length; i++) {
        final ingIdx = favIngredientes[i];
        if (ingIdx >= 0 &&
            ingIdx < ingredientes.length &&
            ingredientes[ingIdx].title.startsWith(letter)) {
          jumpClamped(i, updatePosition4);
          break;
        }
      }
    }
  }

  Future<void> saveFavs(bool choice) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (choice) {
      List<String> favI = [];
      List<String> favIC = [];
      for (var i = 0; i < favIngredientes.length; i++) {
        favI.add(favIngredientes[i].toString());
        favIC.add((i < favIColors.length ? favIColors[i] : 0).toString());
      }
      await prefs.setStringList('favI', favI);
      await prefs.setStringList('favIC', favIC);
    } else {
      List<String> favE = [];
      for (var item in favEfeitos) {
        favE.add(item.toString());
      }
      await prefs.setStringList('favE', favE);
    }
  }

  Future<void> getFavs() async {
    favIngredientes = [];
    favIColors = [];
    favEfeitos = [];
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> favI = prefs.getStringList('favI') ?? [];
    List<String> favIC = prefs.getStringList('favIC') ?? [];
    List<String> favE = prefs.getStringList('favE') ?? [];

    for (var i = 0; i < favI.length; i++) {
      final parsedIdx = int.tryParse(favI[i]);
      if (parsedIdx != null && parsedIdx >= 0 && parsedIdx < ingredientes.length) {
        favIngredientes.add(parsedIdx);
        final parsedColor = i < favIC.length ? int.tryParse(favIC[i]) : null;
        favIColors.add((parsedColor != null && parsedColor >= 0 && parsedColor < colors.length)
            ? parsedColor
            : 0);
      }
    }
    for (var item in favE) {
      final parsedIdx = int.tryParse(item);
      if (parsedIdx != null && parsedIdx >= 0 && parsedIdx < efeitos.length) {
        favEfeitos.add(parsedIdx);
      }
    }

    notifyListeners();
  }

  void updateRecentes(dynamic item, bool type) {
    if (item is Ingredientes) {
      for (var i = 0; i < ingredientes.length; i++) {
        if (ingredientes[i] == item) {
          recentes.removeWhere((element) => element[0] == i && element[1] == 0);
          if (type) {
            if (recentes.length == 10) {
              recentes.removeLast();
            }
            recentes.insert(0, [i, 0]);
          }
          saveRecentes();
          break;
        }
      }
    } else if (item is Efeitos) {
      for (var i = 0; i < efeitos.length; i++) {
        if (efeitos[i] == item) {
          recentes.removeWhere((element) => element[0] == i && element[1] == 1);
          if (type) {
            if (recentes.length == 10) {
              recentes.removeLast();
            }
            recentes.insert(0, [i, 1]);
          }
          saveRecentes();
          break;
        }
      }
    }

    notifyListeners();
  }

  void clearRecentes() {
    recentes = [];
    saveRecentes();
    notifyListeners();
  }

  Future<void> saveRecentes() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> rec = [];
    for (var i = 0; i < recentes.length; i++) {
      rec.add(recentes[i].toString());
    }
    await prefs.setStringList('recentes', rec);
  }

  Future<void> getRecentes() async {
    recentes = [];
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> rec = prefs.getStringList('recentes') ?? [];
    for (var i = 0; i < rec.length; i++) {
      try {
        final decoded = jsonDecode(rec[i]);
        if (decoded is List && decoded.length >= 2) {
          final idx = (decoded[0] as num).toInt();
          final kind = (decoded[1] as num).toInt();
          final valid = (kind == 0 && idx >= 0 && idx < ingredientes.length) ||
              (kind == 1 && idx >= 0 && idx < efeitos.length);
          if (valid) {
            recentes.add([idx, kind]);
          }
        }
      } catch (_) {}
    }
    notifyListeners();
  }
}
