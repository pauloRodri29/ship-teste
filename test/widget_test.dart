import 'package:desktop_updater_flutter/desktop_updater_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ship_teste/main.dart';

void main() {
  Future<void> abrir(WidgetTester tester,
      {Size tela = const Size(1280, 800)}) async {
    tester.view.physicalSize = tela;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ShipTesteApp());
  }

  testWidgets('abre a tela inicial com o modal de atualização montado',
      (tester) async {
    await abrir(tester);
    expect(find.text('Ship Teste'), findsOneWidget);
    expect(find.textContaining('App de teste do flutter-ship-kit'),
        findsOneWidget);
  });

  testWidgets('rodapé fica à direita e com altura normal', (tester) async {
    await abrir(tester);
    final rodape = tester.getRect(find.descendant(
        of: find.byType(SafeArea), matching: find.textContaining('Versão')));
    expect(rodape.right, closeTo(1280 - 12, 1));
    expect(rodape.top, greaterThan(700));
    expect(tester.getRect(find.byType(TextField)).bottom,
        lessThan(rodape.top));
  });

  testWidgets('microfone só mostra o aviso de demonstração', (tester) async {
    await abrir(tester);
    await tester.tap(find.byTooltip('Microfone'));
    await tester.pump();
    expect(find.text('Apenas demonstração'), findsOneWidget);
  });

  testWidgets('campo sobe com o teclado sem estourar a tela', (tester) async {
    await abrir(tester, tela: const Size(800, 480));
    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(tester.getRect(find.byType(TextField)).bottom,
        lessThanOrEqualTo(480 - 260));
  });

  testWidgets('menu: Home, Sobre e atualização no fim', (tester) async {
    await abrir(tester);
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    final atualizacao = find.descendant(
        of: find.byType(Drawer), matching: find.byType(UpdateAccess));
    expect(tester.getRect(atualizacao).bottom, closeTo(800, 1));

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.byType(Drawer), findsNothing);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sobre'));
    await tester.pumpAndSettle();
    expect(find.byType(SobrePage), findsOneWidget);
    expect(find.textContaining('Versão'), findsOneWidget);
  });
}
