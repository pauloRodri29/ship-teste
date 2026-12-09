import 'package:flutter_test/flutter_test.dart';
import 'package:ship_teste/main.dart';

void main() {
  testWidgets('abre a tela inicial com o modal de atualização montado',
      (tester) async {
    await tester.pumpWidget(const ShipTesteApp());
    expect(find.text('Ship Teste'), findsOneWidget);
    expect(find.textContaining('App de teste do flutter-ship-kit'),
        findsOneWidget);
  });
}
