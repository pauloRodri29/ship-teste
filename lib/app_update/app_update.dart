// Integração da atualização interna (flutter-ship-kit).
// Gerado: substituído a cada "ship add updater". Não edite: o que é seu
// fica em ajustes.dart, criterios.dart e update_ui.dart.
// Guia: https://github.com/pauloRodri29/flutter-ship-kit/blob/765e1aa8a14298d766de7a150768c508883fb46d/docs/05-integrar-no-app.md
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
/// "Novidades" por cima de qualquer tela. Aparência (modo default):
/// update_ui.dart. Textos: ajustes.dart.
Widget appUpdateBuilder(BuildContext context, Widget? child) => UpdateOverlay(
      controller: appUpdate,
      texts: appUpdateTexts(context),
      style: appUpdateStyle(context),
      child: child ?? const SizedBox.shrink(),
    );
