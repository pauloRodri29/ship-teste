// ship:ui=default
// Aparência da atualização: modal, rodapé e "Novidades".
// Arquivo SEU: o ship cria uma vez e não mexe mais (nem com --force). A 1ª
// linha diz o modo; o "ship doctor" avisa se ela difere de updater.ui.
//
// Três níveis (docs/13-interface-personalizada.md do kit):
//   default    — tokens: cores, textos, medidas e ícones (UpdateStyle);
//   components — troca peças (botão, linha, moldura...) por widgets seus;
//   custom     — desenha modal, rodapé e "Novidades" do zero.
// A lógica (quando abrir, qual botão, habilitado ou não) é sempre do kit:
// aqui você só cuida do visual.
//
// Mudar de nível: updater.ui no ship.yaml e "ship add updater" (grava um
// exemplo ao lado, sem tocar neste arquivo).
import 'package:desktop_updater_flutter/desktop_updater_flutter.dart';
import 'package:flutter/material.dart';

/// Tokens da interface. Tudo comentado = visual padrão, que segue o Theme
/// do app. O [context] é o do MaterialApp.builder: dá para ler o seu tema,
/// ex.: `final t = Theme.of(context).extension<MeuTema>()!;`.
/// (Tire o `const` se usar um valor que não é constante.)
UpdateStyle appUpdateStyle(BuildContext context) {
  return const UpdateStyle(
    // --- cores ---
    // accent: Color(0xFF1565C0),     // destaque (null = colorScheme.primary)
    // onAccent: Colors.white,        // texto/ícone sobre o destaque
    // success: Color(0xFF2E7D32),
    // warning: Color(0xFFEF6C00),
    // danger: Color(0xFFC62828),
    // surface: Colors.white,         // fundo do modal
    // border: Color(0xFFE0E0E0),     // borda do modal e do botão secundário
    // panel: Color(0xFFF5F5F5),      // fundo do "Antes de atualizar"
    // muted: Color(0xFF757575),      // texto secundário
    // barrier: Color(0x99000000),    // fundo escuro atrás do modal
    //
    // --- textos (null = textTheme do app) ---
    // titleStyle: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
    // subtitleStyle: TextStyle(fontSize: 14),
    // sectionStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
    // bodyStyle: TextStyle(fontSize: 14),
    // captionStyle: TextStyle(fontSize: 12, color: Color(0xFF757575)),
    // versionValueStyle: TextStyle(fontSize: 16),
    // countdownStyle: TextStyle(fontSize: 14, color: Color(0xFFEF6C00)),
    // buttonTextStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
    // footerVersionStyle: TextStyle(fontSize: 12),
    // footerButtonStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
    // footerLinkStyle: TextStyle(fontSize: 12),
    //
    // --- medidas ---
    // radius: 16,
    // maxWidth: 640,
    // maxHeight: 720,
    // padding: EdgeInsets.all(32),
    // gap: 20,                       // entre os blocos do modal
    // buttonHeight: 48,
    // footerButtonRadius: 24,
    //
    // --- ícones e animação ---
    // icons: UpdateIcons(refresh: Icons.sync, footerUpdate: Icons.upgrade),
    // pulseDuration: Duration(milliseconds: 750),
    // pulseScale: 0.06,
  );
}
