import 'dart:async';

import 'package:desktop_updater_flutter/desktop_updater_flutter.dart';
import 'package:flutter/material.dart';

import 'app_update/app_update.dart';

/// App mínimo para testar o flutter-ship-kit de ponta a ponta: pipeline no
/// GitHub, instalador e atualização interna. Sem relação com outros projetos.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  unawaited(startAppUpdate());
  runApp(const ShipTesteApp());
}

class ShipTesteApp extends StatelessWidget {
  const ShipTesteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ship Teste',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      builder: appUpdateBuilder,
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Os quatro presets do ponto de acesso (UpdateAccess), para conferir
      // na tela: ícone na AppBar, item no menu lateral, faixa no topo e o
      // rodapé.
      appBar: AppBar(
        title: const Text('Ship Teste'),
        actions: const [UpdateAccess.icon(), SizedBox(width: 8)],
      ),
      drawer: Drawer(
        child: SafeArea(
          child: ListView(
            children: const [
              ListTile(title: Text('Ship Teste')),
              Divider(),
              UpdateAccess.tile(),
            ],
          ),
        ),
      ),
      body: const Column(
        children: [
          UpdateAccess.banner(),
          Expanded(
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'App de teste do flutter-ship-kit.\n\n'
                  'Acesso à atualização: ícone na barra de cima, item no '
                  'menu lateral, faixa no topo (só com versão nova) e '
                  'rodapé.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const SafeArea(
        child: Padding(
          padding: EdgeInsets.all(12),
          child: UpdateAccess(),
        ),
      ),
    );
  }
}
