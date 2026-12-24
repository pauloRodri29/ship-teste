// Integração da atualização interna (flutter-ship-kit).
// Gerado: substituído a cada "ship add updater". Não edite: o que é seu
// fica em ajustes.dart, criterios.dart e update_ui.dart.
// Guia: https://github.com/pauloRodri29/flutter-ship-kit/blob/480a887108d5ba20b1ebf0d0f2e9247b88e9732a/docs/05-integrar-no-app.md
import 'package:desktop_updater_flutter/desktop_updater_flutter.dart';
import 'package:flutter/material.dart';

import 'ajustes.dart';
import 'criterios.dart';
import 'update_ui.dart';

/// Valores do ship.yaml (não mude o id depois da 1ª release).
const kUpdateAppId = 'com.teste.shipteste';
const kUpdateDataFolder = 'com.teste.shipteste';
const kUpdateKeysAsset = 'assets/update/public_keys.json';

/// O controlador único da atualização (um `ChangeNotifier`). Critérios de
/// aceite e etapas: criterios.dart. Aparelho e armazenamento:
/// ajustes.dart.
final appUpdate = UpdateController(
  criteria: criteriosDeAceite,
  steps: etapas,
  device: appUpdateDevice,
  storage: appUpdateStorage(),
);

/// Chame no `main()` SEM await (não atrasa a abertura do app):
/// `unawaited(startAppUpdate());`
Future<void> startAppUpdate() async {
  await appUpdate.start(await UpdateSettings.load(
    appId: kUpdateAppId,
    dataFolder: kUpdateDataFolder,
    keysAsset: kUpdateKeysAsset,
  ));
}

/// No MaterialApp: `builder: appUpdateBuilder`. Mostra o modal e o
/// "Novidades" por cima de qualquer tela.
Widget appUpdateBuilder(BuildContext context, Widget? child) =>
    appUpdateOverlay(context, appUpdate, child);

/// A interface da atualização deste app para um controlador. Aparência
/// (modo default): update_ui.dart. Textos: ajustes.dart.
Widget appUpdateOverlay(
        BuildContext context, UpdateController controller, Widget? child) =>
    UpdateOverlay(
      controller: controller,
      texts: appUpdateTexts(context),
      style: appUpdateStyle(context),
      child: child ?? const SizedBox.shrink(),
    );

/// Só para desenvolvimento: o modal, o "Novidades" e o ponto de acesso em
/// cada estado, com a aparência deste app e dados de exemplo (com hot
/// reload, sem publicar nada). Abra de um botão só em debug:
/// `if (kDebugMode) Navigator.of(context).push(MaterialPageRoute(builder:
/// (_) => appUpdatePreview()));`
/// Guia: https://github.com/pauloRodri29/flutter-ship-kit/blob/480a887108d5ba20b1ebf0d0f2e9247b88e9732a/docs/13-interface-personalizada.md
Widget appUpdatePreview() => UpdatePreviewPage(
      overlay: appUpdateOverlay,
      criteria: appUpdate.criteria,
      steps: appUpdate.steps,
      version: appUpdate.installedVersion,
      build: appUpdate.installedBuild,
    );
