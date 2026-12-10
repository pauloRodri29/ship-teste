# Histórico de versões do app

Versão atual do app: **0.0.4+5** de **09/12/2026**

Cada build gerada de `ship_teste` com `ship build` ganha uma entrada aqui:
por que saiu, o que mudou e por que os números que não subiram ficaram como
estavam. A versão fica em `version:` do pubspec.yaml.

## Como versionar

Formato `MAJOR.MINOR.PATCH+BUILD`. Suba só um entre MAJOR, MINOR e PATCH, o
de maior impacto; o BUILD sobe em toda build gerada. O tamanho da mudança não
importa: subir o PATCH diz que é outra entrega, e é por ele que se sabe o que
está instalado num aparelho.

| Sobe | Quando | Zera |
|---|---|---|
| MAJOR | Muda o jeito de usar ou quebra compatibilidade (dados locais, servidor) | MINOR e PATCH |
| MINOR | Função nova, compatível com o que existe | PATCH |
| PATCH | Toda entrega sem função nova: correção, cor, borda, texto, ajuste visual | — |
| BUILD | Toda build gerada. Só ele subindo = build de teste, não entregue a usuário. Nunca zera nem repete | — |

## Versões

### 0.0.4+5 — 09/12/2026

**Motivo:** Primeira entrega Android

**Alterações:**
- App de teste no Android

**Números mantidos:**
- MAJOR 0: mantido; nada incompatível, atualiza por cima sem perder dados.
- MINOR 0: mantido; sem função nova.

**Build:** apk, a partir de 0.0.3+4 (patch).

### 0.0.3+4 — 09/12/2026

**Motivo:** Build de teste

**Alterações:**
- Teste de instalação

**Números mantidos:**
- MAJOR 0, MINOR 0 e PATCH 3: mantidos; build de teste, o número que o usuário vê não muda (o BUILD sobe sempre).

**Build:** apk, a partir de 0.0.3+3 (build).
