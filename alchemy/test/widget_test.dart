import 'package:alchemy/core/view_models/home_view_model.dart';
import 'package:alchemy/ui/screens/home.dart';
import 'package:alchemy/ui/screens/ingredients.dart';
import 'package:alchemy/ui/widgets/effect_info.dart';
import 'package:alchemy/ui/widgets/ingred_info.dart';
import 'package:alchemy/ui/widgets/search_result_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('All 185 ingredient effects resolve to valid effects and icons (including Paralyze and AE)', () {
    final vm = HomeViewModel();
    expect(vm.ingredientes.length, 185);
    expect(vm.efeitos.length, 60);

    for (final ing in vm.ingredientes) {
      final effects = [
        ing.primaryEffect.title,
        ing.secondaryEffect.title,
        ing.tertiaryEffect.title,
        ing.quaternaryEffect.title,
      ];
      for (final effTitle in effects) {
        vm.currentEffect = null;
        vm.nulifyCurrentInfo2();
        vm.changeItem3(effTitle);
        vm.getInfoE(effTitle);

        expect(vm.currentEffect, isNotNull,
            reason: 'Effect "$effTitle" on ${ing.title} failed to resolve currentEffect');
        expect(vm.currentEInfo, isNotNull,
            reason: 'Effect "$effTitle" on ${ing.title} failed to resolve currentEInfo');
        expect(vm.getEfeitoImage(effTitle), isNotEmpty);
      }
    }
  });

  test('Potion Maker computes combinations across any 2 or 3 slots', () {
    final vm = HomeViewModel();
    final briarHeart = vm.ingredientes.firstWhere((e) => e.title == 'Briar Heart');
    final canisRoot = vm.ingredientes.firstWhere((e) => e.title == 'Canis Root');

    // Slot 1 + Slot 3 (with Slot 2 empty)
    vm.updatePotionIngredients(1, briarHeart);
    vm.updatePotionIngredients(2, null);
    vm.updatePotionIngredients(3, canisRoot);
    vm.updatePossiblePotions();

    expect(
      vm.possiblePotions.any((entry) => entry[0].title == 'Paralysis' && entry[1] == '[1] [3]'),
      isTrue,
    );

    // Slot 2 + Slot 3 (with Slot 1 empty)
    vm.updatePotionIngredients(1, null);
    vm.updatePotionIngredients(2, briarHeart);
    vm.updatePotionIngredients(3, canisRoot);
    vm.updatePossiblePotions();

    expect(
      vm.possiblePotions.any((entry) => entry[0].title == 'Paralysis' && entry[1] == '[2] [3]'),
      isTrue,
    );
  });

  test('resolveExternalUrl handles anchors, relative wiki paths, and full URLs safely', () {
    final vm = HomeViewModel();
    expect(vm.resolveExternalUrl('https://elderscrolls.fandom.com', '#Gallery'), isNull);
    expect(vm.resolveExternalUrl('https://elderscrolls.fandom.com', null), isNull);
    expect(
      vm.resolveExternalUrl('https://elderscrolls.fandom.com', '/wiki/Skyrim'),
      'https://elderscrolls.fandom.com/wiki/Skyrim',
    );
    expect(
      vm.resolveExternalUrl('https://elderscrolls.fandom.com', 'https://example.com/img.png'),
      'https://example.com/img.png',
    );
  });

  testWidgets('Tapping Paralyze on Briar Heart opens Paralysis EffectInfo without locking up',
      (WidgetTester tester) async {
    final vm = HomeViewModel();
    final briarIndex = vm.ingredientes.indexWhere((e) => e.title == 'Briar Heart');
    vm.changeItem(vm.ingredientes[briarIndex]);
    vm.getInfoI(briarIndex);

    final dummyBgs = <dynamic>[
      const AssetImage('assets/bg/b4_1.jpg'),
      const AssetImage('assets/bg/b4_2.jpg'),
      const AssetImage('assets/bg/b4_3.jpg'),
      const AssetImage('assets/bg/b4_4.jpg'),
      Container(),
      true,
    ];

    await tester.pumpWidget(
      ChangeNotifierProvider<HomeViewModel>.value(
        value: vm,
        child: MaterialApp(
          theme: ThemeData(
            primaryColor: const Color(0xFF262b2f),
            textTheme: const TextTheme(
              bodyMedium: TextStyle(color: Color(0xFFfddfc0)),
            ),
          ),
          home: IngredientInfo(dummyBgs),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Briar Heart'), findsOneWidget);
    expect(find.text('Paralyze'), findsOneWidget);

    await tester.tap(find.text('Paralyze'), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.byType(EffectInfo), findsOneWidget);
    expect(find.text('Paralysis'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('Desktop 1280x800 viewport renders HomeScreen and tabs without overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final vm = HomeViewModel();
    final dummyBgs = <dynamic>[
      const AssetImage('assets/bg/b4_1.jpg'),
      const AssetImage('assets/bg/b4_2.jpg'),
      const AssetImage('assets/bg/b4_3.jpg'),
      const AssetImage('assets/bg/b4_4.jpg'),
      Container(),
      true,
    ];

    await tester.pumpWidget(
      ChangeNotifierProvider<HomeViewModel>.value(
        value: vm,
        child: MaterialApp(
          theme: ThemeData(
            primaryColor: const Color(0xFF262b2f),
            textTheme: const TextTheme(
              bodyMedium: TextStyle(color: Color(0xFFfddfc0)),
            ),
          ),
          home: HomeScreen(dummyBgs),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Skyrim: Alchenne'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('Potion Maker brews AE effects like Cure Poison and Spell Absorption', () {
    final vm = HomeViewModel();
    final ambrosia = vm.ingredientes.firstWhere((e) => e.title == 'Ambrosia');
    final bittergreen =
        vm.ingredientes.firstWhere((e) => e.title == 'Bittergreen Petals');

    vm.updatePotionIngredients(1, ambrosia);
    vm.updatePotionIngredients(2, bittergreen);
    vm.updatePotionIngredients(3, null);
    vm.updatePossiblePotions();

    expect(
      vm.possiblePotions.any(
          (entry) => entry[0].title == 'Cure Poison' && entry[1] == '[1] [2]'),
      isTrue,
    );
  });

  testWidgets('Rare Curios ingredient shows Khajiit Caravan banner',
      (WidgetTester tester) async {
    final vm = HomeViewModel();
    final alocasiaIdx =
        vm.ingredientes.indexWhere((e) => e.title == 'Alocasia Fruit');
    vm.changeItem(vm.ingredientes[alocasiaIdx]);
    vm.getInfoI(alocasiaIdx);

    final dummyBgs = <dynamic>[
      const AssetImage('assets/bg/b4_1.jpg'),
      const AssetImage('assets/bg/b4_2.jpg'),
      const AssetImage('assets/bg/b4_3.jpg'),
      const AssetImage('assets/bg/b4_4.jpg'),
      Container(),
      true,
    ];

    await tester.pumpWidget(
      ChangeNotifierProvider<HomeViewModel>.value(
        value: vm,
        child: MaterialApp(
          theme: ThemeData(
            primaryColor: const Color(0xFF262b2f),
            textTheme: const TextTheme(
              bodyMedium: TextStyle(color: Color(0xFFfddfc0)),
            ),
          ),
          home: IngredientInfo(dummyBgs),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Alocasia Fruit'), findsOneWidget);
    expect(
      find.byWidgetPredicate((w) =>
          w is Image &&
          w.image is AssetImage &&
          (w.image as AssetImage).assetName ==
              'assets/bg/background_khajiit.jpg'),
      findsOneWidget,
    );
  });

  testWidgets('IngredientsTab renders 2x2 effects inside cards on phone and desktop without overflow',
      (WidgetTester tester) async {
    final vm = HomeViewModel();
    final dummyBgs = <dynamic>[
      const AssetImage('assets/bg/b4_1.jpg'),
      const AssetImage('assets/bg/b4_2.jpg'),
      const AssetImage('assets/bg/b4_3.jpg'),
      const AssetImage('assets/bg/b4_4.jpg'),
      Container(),
      true,
    ];

    for (final size in [const Size(390, 844), const Size(1280, 800)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;

      await tester.pumpWidget(
        ChangeNotifierProvider<HomeViewModel>.value(
          value: vm,
          child: MaterialApp(
            theme: ThemeData(
              primaryColor: const Color(0xFF262b2f),
              textTheme: const TextTheme(
                bodyMedium: TextStyle(color: Color(0xFFfddfc0)),
              ),
            ),
            home: Scaffold(body: IngredientsTab(dummyBgs)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Abecean Longfin'), findsOneWidget);
      expect(find.text('Weakness to Frost'), findsWidgets);
      expect(tester.takeException(), isNull);
    }

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('SearchResultTile displays icon and 4 effects for ingredients and info for effects',
      (WidgetTester tester) async {
    final vm = HomeViewModel();
    final briar = vm.ingredientes.firstWhere((e) => e.title == 'Briar Heart');
    final paralysis = vm.efeitos.firstWhere((e) => e.title == 'Paralysis');

    for (final size in [const Size(390, 844), const Size(1280, 800)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;

      await tester.pumpWidget(
        ChangeNotifierProvider<HomeViewModel>.value(
          value: vm,
          child: MaterialApp(
            theme: ThemeData(
              primaryColor: const Color(0xFF262b2f),
              textTheme: const TextTheme(
                bodyMedium: TextStyle(color: Color(0xFFfddfc0)),
              ),
            ),
            home: Scaffold(
              body: Column(
                children: [
                  SearchResultTile(item: briar, onTap: () {}),
                  SearchResultTile(item: paralysis, onTap: () {}),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Briar Heart'), findsOneWidget);
      expect(find.text('Paralyze'), findsOneWidget);
      expect(find.text('Restore Magicka'), findsOneWidget);
      expect(find.text('Paralysis'), findsOneWidget);
      expect(find.text('${paralysis.ingredients.length} ingredients'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
