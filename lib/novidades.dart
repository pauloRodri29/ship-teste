import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_update/app_update.dart';

/// Notas de uma versão, lidas de `release-notes/X.Y.Z.json`.
class NotasDaVersao {
  final String versao;
  final String urgencia;
  final List<String> notas;
  final List<String> avisos;

  const NotasDaVersao({
    required this.versao,
    required this.urgencia,
    required this.notas,
    required this.avisos,
  });
}

final _arquivoDeVersao = RegExp(r'^release-notes/(\d+)\.(\d+)\.(\d+)\.json$');

/// Todas as notas que vieram no app, da versão mais nova para a mais antiga.
/// A pasta inteira é asset: versão nova entra sem mexer aqui. Funciona sem
/// internet.
Future<List<NotasDaVersao>> carregarNotas(AssetBundle bundle) async {
  final manifesto = await AssetManifest.loadFromAssetBundle(bundle);
  final arquivos = [
    for (final caminho in manifesto.listAssets())
      if (_arquivoDeVersao.firstMatch(caminho) case final m?)
        (
          caminho: caminho,
          numeros: [for (var i = 1; i <= 3; i++) int.parse(m[i]!)],
        ),
  ]..sort((a, b) {
      // Por número, e não por texto: 0.0.10 é mais nova que 0.0.9.
      for (var i = 0; i < 3; i++) {
        final c = b.numeros[i].compareTo(a.numeros[i]);
        if (c != 0) return c;
      }
      return 0;
    });

  return Future.wait(arquivos.map((a) async {
    final json =
        jsonDecode(await bundle.loadString(a.caminho)) as Map<String, dynamic>;
    return NotasDaVersao(
      versao: a.numeros.join('.'),
      urgencia: json['urgency'] as String? ?? 'normal',
      notas: (json['notes'] as List? ?? const []).cast<String>(),
      avisos: [
        for (final aviso in json['warnings'] as List? ?? const [])
          (aviso as Map)['text'] as String,
      ],
    );
  }));
}

/// Histórico de notas de versão, para consultar a qualquer momento. O
/// "Novidades" que abre sozinho depois de atualizar continua sendo do kit.
class NovidadesPage extends StatefulWidget {
  const NovidadesPage({super.key});

  @override
  State<NovidadesPage> createState() => _NovidadesPageState();
}

class _NovidadesPageState extends State<NovidadesPage> {
  late final Future<List<NotasDaVersao>> _notas = carregarNotas(rootBundle);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Novidades')),
      body: FutureBuilder(
        future: _notas,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
                child: Text('Não foi possível carregar as notas.'));
          }
          final notas = snapshot.data;
          if (notas == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListenableBuilder(
            listenable: appUpdate,
            builder: (context, _) => ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: notas.length,
              itemBuilder: (context, i) => Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 900),
                  child: _CartaoDaVersao(
                    notas[i],
                    instalada: notas[i].versao == appUpdate.installedVersion,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CartaoDaVersao extends StatelessWidget {
  final NotasDaVersao item;
  final bool instalada;
  const _CartaoDaVersao(this.item, {required this.instalada});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    final urgencia = switch (item.urgencia) {
      'urgent' => 'Urgente',
      'critical' => 'Crítica',
      _ => null,
    };

    Widget linha(IconData icone, double tamanho, String texto) => Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 28,
                height: 20,
                child: Icon(icone, size: tamanho, color: cores.primary),
              ),
              Expanded(child: Text(texto)),
            ],
          ),
        );

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('Versão ${item.versao}',
                    style: tema.textTheme.titleMedium),
                if (instalada)
                  _Etiqueta('Instalada', cores.primary, cores.onPrimary),
                if (urgencia != null)
                  _Etiqueta(
                      urgencia, cores.errorContainer, cores.onErrorContainer),
              ],
            ),
            for (final nota in item.notas) linha(Icons.circle, 6, nota),
            for (final aviso in item.avisos)
              linha(Icons.warning_amber, 18, aviso),
          ],
        ),
      ),
    );
  }
}

class _Etiqueta extends StatelessWidget {
  final String texto;
  final Color fundo;
  final Color frente;
  const _Etiqueta(this.texto, this.fundo, this.frente);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: fundo,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(texto,
          style: Theme.of(context)
              .textTheme
              .labelSmall
              ?.copyWith(color: frente)),
    );
  }
}
