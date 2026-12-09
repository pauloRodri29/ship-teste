// Critérios de aceite da atualização: o que precisa estar certo para o app
// poder instalar uma versão nova, e o que fazer antes de instalar e de fechar.
// Arquivo SEU: o ship cria uma vez e não mexe mais (o "ship add criterion"
// só acrescenta esqueletos acima da marca no fim da lista).
// Guia: docs/12-criterios-de-aceite.md do kit.
import 'package:desktop_updater_flutter/desktop_updater_flutter.dart';

/// Avaliados quando há versão nova: ao achar, ao abrir o modal, a cada 10 s
/// com ele aberto e logo antes de instalar. Cada `check` devolve:
/// - `Criterion.pass()`: aceito;
/// - `Criterion.fail('motivo')`: impede instalar (aparece no modal);
/// - `Criterion.acknowledge('aviso')`: instala depois do "Estou ciente".
/// Exceção ou demora (mais que `timeout`, padrão 5 s) conta como fail.
final criteriosDeAceite = <UpdateCriterion>[
  // Exemplo: fila local vazia, com botão para enviar (auto: tenta sozinho).
  // UpdateCriterion(
  //   id: 'fila_vazia',
  //   label: 'Dados enviados ao servidor',
  //   check: () async {
  //     final n = await fila.quantidade();
  //     return n == 0 ? Criterion.pass() : Criterion.fail('$n aguardando envio');
  //   },
  //   fix: CriterionAction('Sincronizar agora', fila.enviar, auto: true),
  // ),
  //
  // Exemplo: nada em andamento.
  // UpdateCriterion(
  //   id: 'nada_rodando',
  //   label: 'Nenhuma tarefa em andamento',
  //   check: () async => tarefas.rodando
  //       ? Criterion.fail('pause ou conclua a tarefa')
  //       : Criterion.pass(),
  // ),

  // ship:novos-criterios (o "ship add criterion" insere acima desta linha)
];

/// Etapas, em ordem.
/// - beforeInstall: logo antes de abrir o instalador. Se uma falhar, nada é
///   instalado e o modal mostra o nome dela.
/// - beforeExit: com o instalador aberto, antes de fechar o app (até 10 s no
///   total; erro só vai para o log).
final etapas = UpdateSteps(
  beforeInstall: [
    // UpdateStep('Backup dos dados', () => banco.backup()),
  ],
  beforeExit: [
    // UpdateStep('Fechar banco local', () => banco.close()),
  ],
);
