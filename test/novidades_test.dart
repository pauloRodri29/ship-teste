import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ship_teste/main.dart';
import 'package:ship_teste/novidades.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('carrega todas as notas, da mais nova para a mais antiga', () async {
    final versoes =
        (await carregarNotas(rootBundle)).map((n) => n.versao).toList();
    final arquivos = Directory('release-notes')
        .listSync()
        .where((f) => RegExp(r'\d+\.\d+\.\d+\.json$').hasMatch(f.path));
    expect(versoes, hasLength(arquivos.length));
    expect(versoes.indexOf('0.0.10'), lessThan(versoes.indexOf('0.0.9')));
    expect(versoes.last, '0.0.1');
  });

  testWidgets('menu abre o histórico de novidades', (tester) async {
    await tester.pumpWidget(const ShipTesteApp());
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Novidades'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    // A leitura dos assets é assíncrona de verdade.
    for (var i = 0; i < 50 && find.byType(Card).evaluate().isEmpty; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump();
    }
    expect(find.textContaining('Versão 0.0.'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
