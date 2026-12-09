# Notas de versão

Um arquivo por versão: `X.Y.Z.json` (ex.: `1.2.0.json`). Crie com
`dart run ship:ship prepare X.Y.Z` (parte de `_modelo.json`). O pipeline
recusa a tag se o arquivo faltar ou estiver inválido; confira antes com
`dart run ship:ship check-notes X.Y.Z`.

| Campo | Obrigatório | Valores | Efeito |
|---|---|---|---|
| `urgency` | sim | `normal`, `urgent`, `critical` | normal: usuário escolhe; urgent: baixa sozinho e limita adiamentos; critical: obrigatória, contagem regressiva |
| `auto_open` | não | `true`/`false` (padrão `false`) | só para `normal`: abre o modal sozinho ao achar a versão |
| `min_supported_version` | não | `"X.Y.Z"` ou `null` | quem estiver abaixo trata a versão como crítica |
| `notes` | sim | lista de textos | aparece no modal e no "Novidades" depois de atualizar |
| `warnings` | não | `[{"level": "info" \| "action_required" \| "check", "text": "..."}]` | `check` exige "Estou ciente" antes de instalar |

Dicas: escreva para o usuário final (não para o dev), frases curtas, uma
mudança por linha. Detalhes: docs/06-fazer-release.md do kit.
