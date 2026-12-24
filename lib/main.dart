import 'dart:async';

import 'package:desktop_updater_flutter/desktop_updater_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'app_update/app_update.dart';
import 'novidades.dart';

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
      // na tela: ícone na AppBar, item no fim do menu lateral, faixa no topo
      // e o rodapé.
      appBar: AppBar(
        title: const Text('Ship Teste'),
        actions: const [UpdateAccess.icon(), SizedBox(width: 8)],
      ),
      drawer: const _MenuLateral(),
      body: const Column(
        children: [
          UpdateAccess.banner(),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(24),
                child: Text(
                  'App de teste do flutter-ship-kit.\n\n'
                  'Acesso à atualização: ícone na barra de cima, item no '
                  'fim do menu lateral, faixa no topo (só com versão nova) '
                  'e rodapé à direita.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
          // No body, e não no rodapé: assim sobe junto com o teclado.
          _CampoMensagem(),
        ],
      ),
      bottomNavigationBar: const SafeArea(
        child: Padding(
          padding: EdgeInsets.all(12),
          // Row, e não Align: o Align ocuparia a altura da tela inteira.
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [UpdateAccess()],
          ),
        ),
      ),
    );
  }
}

class _MenuLateral extends StatelessWidget {
  const _MenuLateral();

  void _abrir(BuildContext context, Widget pagina) {
    final navigator = Navigator.of(context);
    navigator.pop();
    navigator.push(MaterialPageRoute<void>(builder: (_) => pagina));
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                children: [
                  const ListTile(title: Text('Ship Teste')),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.home_outlined),
                    title: const Text('Home'),
                    selected: true,
                    onTap: () => Navigator.pop(context),
                  ),
                  ListTile(
                    leading: const Icon(Icons.new_releases_outlined),
                    title: const Text('Novidades'),
                    onTap: () => _abrir(context, const NovidadesPage()),
                  ),
                  ListTile(
                    leading: const Icon(Icons.info_outline),
                    title: const Text('Sobre'),
                    onTap: () => _abrir(context, const SobrePage()),
                  ),
                  // Só em debug: todos os estados da atualização com a
                  // aparência do app (flutter-ship-kit, doc 13 §7).
                  if (kDebugMode)
                    ListTile(
                      leading: const Icon(Icons.preview_outlined),
                      title: const Text('Pré-visualizar a atualização'),
                      onTap: () => _abrir(context, appUpdatePreview()),
                    ),
                ],
              ),
            ),
            const Divider(height: 1),
            const UpdateAccess.tile(),
          ],
        ),
      ),
    );
  }
}

/// Só visual: o texto não é enviado e o microfone não grava.
class _CampoMensagem extends StatelessWidget {
  const _CampoMensagem();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: TextField(
          decoration: InputDecoration(
            hintText: 'Digite uma mensagem...',
            filled: true,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(32),
              borderSide: BorderSide.none,
            ),
            suffixIcon: Padding(
              padding: const EdgeInsets.only(right: 8),
              child: IconButton(
                tooltip: 'Microfone',
                icon: const Icon(Icons.mic_none),
                onPressed: () => ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    const SnackBar(content: Text('Apenas demonstração')),
                  ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SobrePage extends StatelessWidget {
  const SobrePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sobre')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Text('Ship Teste',
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 12),
              const Text(
                'App para testar as atualizações do flutter-ship-kit.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              UpdateAccess(
                builder: (context, view, {bool showVersion = true}) =>
                    Text(view.versionText),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
