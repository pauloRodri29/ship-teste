// Ajustes da atualização deste projeto: textos, aparelho e armazenamento.
// Arquivo SEU: o ship cria uma vez e não mexe mais. O app_update.dart
// (gerado) lê tudo daqui.
// Guia: docs/05-integrar-no-app.md do kit.
import 'package:desktop_updater_flutter/desktop_updater_flutter.dart';
import 'package:flutter/widgets.dart';

/// Textos do modal e do rodapé. Troque por `UpdateTexts.en(...)`, ajuste
/// com `.copyWith(...)` ou monte pela tradução do app, lida do [context]
/// (docs/05, "Textos"). Fora do modal: `appUpdateTexts(context).xxx`.
UpdateTexts appUpdateTexts(BuildContext context) =>
    UpdateTexts.pt(appName: 'Ship Teste');

/// Bateria, carregador e conexão limitada (docs/12, "Do aparelho").
/// Padrão: não informa (só confere o espaço em disco). Exemplo:
///   UpdateDeviceInfo(
///     batteryPercent: () async => ...,
///     charging: () async => ...,
///   )
/// `final`, e não `const`: assim aceita funções.
final UpdateDeviceInfo appUpdateDevice = UpdateDeviceInfo();

/// Onde guardar o estado da atualização (adiamentos e notas do
/// "Novidades"). null = padrão do kit (state.json na pasta do kit). Para usar
/// o banco do app, devolva uma implementação de `UpdateStorage`.
UpdateStorage? appUpdateStorage() => null;
