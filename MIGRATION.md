# Migração para Tailwind CSS v4 (HEEx + utilitários)

Cada componente vira HEEx estilizado **só com utilitários do Tailwind** (estilo Fluxon/shadcn), com a mesma
imagem do original (`lu-*`) em claro, escuro e paleta `crepusculo`. O piloto (Icon, Button, Badge, Input, Card,
Stat + `Form.field/label/error/help_text`) está pronto e é o modelo: leia `lib/ledger_ui/components/{button,badge,card,input,stat}.ex`.
Nunca chame o kit de "LineaUI".

## Onde vive o quê (dois repositórios)

Este repositório (público) é só o pacote: `lib priv assets mix.exs package.json`, `test/`, a documentação e os scripts que geram arquivos do
próprio pacote (`scripts/tw/`, `scripts/gen_hooks_index.exs`, `scripts/gen_readme_components.exs`, `scripts/extract_icons.exs`,
`scripts/gen_table_layout.py`). Tudo que é ferramenta interna mora no repositório **privado** `devaction-labs/ledger_ui_design`:

| No `ledger_ui_design` | O que é |
|---|---|
| `canvas/`, `vitrine/`, `system/` | os dados de design (fonte da verdade do markup e da API) |
| `showcase/` | o app Phoenix da vitrine (com os exemplos `showcase/examples/<id>/NN.heex` e os testes do showcase) |
| `parity/` | a paridade de pixels original × HEEx (`parity/run.py`, `parity/cases/`) |
| `scripts/visual/` | a comparação visual canvas × vitrine |
| `scripts/publish/` | a exportação estática (vitrine e Design System) |
| `scripts/canvas_vs_vitrine.py`, `scripts/gen_migration_report.py` | comparação de marcação canvas × vitrine; gerador do `MIGRATION_REPORT.md` |

Clone os dois lado a lado:

```bash
git clone git@github.com:devaction-labs/ledger_ui.git
git clone git@github.com:devaction-labs/ledger_ui_design.git      # ao lado, na mesma pasta
```

Variáveis:

* `LEDGER_UI`: o caminho do pacote (padrão `<ledger_ui_design>/../ledger_ui`). Lida por `showcase/mix.exs`, `parity/run.py`, `scripts/publish/*`,
  `scripts/visual/*` (via o showcase) e `scripts/gen_migration_report.py`, todos no `ledger_ui_design`.
* `LEDGER_DESIGN`: o caminho dos dados de design (padrão no `ledger_ui_design`: a raiz dele; aqui, `scripts/gen_readme_components.exs` procura
  `<raiz>/../ledger_ui_design`). `LEDGER_DESIGN` sobrescreve nos dois.

O showcase, os exemplos, a paridade, a comparação visual e a publicação (receitas e comandos) estão no `README.md` e em
`MIGRATION_TOOLS.md` do `ledger_ui_design`. Os testes deste repo (`mix test`) não dependem de nada disso.

## Regras do kit (obrigatórias)

1. Só utilitários nos componentes; valores arbitrários valem (`h-[30px]`, `shadow-[…]`, `[--c:var(--lu-ink)]`, `bg-(--c-soft)`).
   Nenhuma classe CSS nova. Exceções no CSS: tokens, `@theme`, `@layer base` mínimo, `@keyframes` e a classe `.lu-enter`
   (entrada animada de item de lista com `@starting-style`; bloco "Fase SPA" de `tw_theme.py`, a única classe `lu-*` do kit).
2. Variáveis de runtime com prefixo `--lu-`, trocadas por `data-theme="light|dark"` e `data-palette="crepusculo"`.
3. `dark:` = o tema mais próximo é o escuro: `@custom-variant dark (&:where([data-theme=dark], [data-theme=dark] *):not(:where([data-theme=dark] [data-theme=light], [data-theme=dark] [data-theme=light] *):not(:where([data-theme=dark] [data-theme=light] [data-theme=dark], [data-theme=dark] [data-theme=light] [data-theme=dark] *):not(:where([data-theme=dark] [data-theme=light] [data-theme=dark] [data-theme=light], [data-theme=dark] [data-theme=light] [data-theme=dark] [data-theme=light] *)))))` (uma região `data-theme="light"` dentro de página escura volta ao claro; escuro>claro>escuro volta ao escuro, escuro>claro>escuro>claro ao claro (até quatro níveis); especificidade zero).
4. **Tema como no Flux**: nunca cor de marca nem cinza fixos, e nunca escreva `teal`. Accent: `bg-accent`, `text-accent-content`,
   `text-accent-foreground`, `bg-accent-50…900`, `bg-accent-soft` (em arbitrário: `var(--color-accent)`, `var(--lu-accent-500)`).
   Neutros pelos tokens: `bg-page|shell|tray|panel|sunken|hover|selected`, `border-line|line-strong`, `text-ink|ink-2|muted|subtle`,
   `bg-inverse text-on-inverse`, `bg-pos|neg|warn|info|lime|violet` (+ `-soft`), `shadow-xs…lg|btn`, `rounded-xs|sm|md|lg|xl|2xl` (4/6/10/14/20/28px),
   `font-sans|display|mono`. Tudo deriva de `--color-accent*` e `--color-gray-50…950` (README, "Tema próprio").
5. Cores semânticas (`color=`): `LedgerUI.Color.vars(color)` (`--c`, `--c-on`, `--c-soft`, `--c-ink`); as variantes só leem essas quatro.
6. Arredondado por padrão; pílula só com `shape="pill"`.
7. Ícones: `<.icon name="huge-…" size="sm|md|base|lg|xl">` (Hugeicons Stroke Rounded, `priv/icons.json` = `priv/hugeicons.json` da referência).
8. Movimento: manter as animações originais (`@keyframes` no CSS gerado; `animate-[nome_dur_easing_infinite]`); interação por `Phoenix.LiveView.JS` + hooks.
9. Tudo é componente utilizável; atributos dirigem o visual; formulários aceitam `field={@form[:x]}` e mostram erros do changeset via `<.field>`.
10. `attr`/`slot` com `values:` e `doc`. **Nunca dependa da ordem das classes**: escolha UM utilitário por propriedade em Elixir
    (o tamanho decide `px` e `rounded`; `shape="square"` troca `px-N` por `w-N px-0`; a cor da borda mora na variante, não na base).
    `class` serve para layout (`w-full`, `ml-auto`), não para sobrescrever o visual do componente.
11. Sem `font-size` no `html`, só no `body` (o showcase força `html{font-size:16px}` por causa do CSS antigo).
12. Todo elemento do componente leva `data-part="<nome>"` (veja "Testes do showcase" em `MIGRATION_TOOLS.md` do `ledger_ui_design`).
13. Espaço em branco dentro de contêiner flex vira item: escreva conteúdo inline "colado" (`>{@x}<span …`), como em `Button.button_content/1`.

## Ferramentas (reprodutível)

Requisitos: Elixir (mise), Chromium (`/usr/bin/chromium`), Python com `playwright pillow numpy beautifulsoup4 markdown`
em um venv **fora do repo** e o binário standalone do Tailwind v4.

```bash
python3 -m venv /home/alex/ElixirProjects/open-source/.venv-ledger
/home/alex/ElixirProjects/open-source/.venv-ledger/bin/pip install playwright pillow numpy beautifulsoup4 markdown
export MIX_DEPS_PATH=/home/alex/ElixirProjects/open-source/ledger_ui/deps           # raiz do pacote (o showcase usa o showcase/deps do ledger_ui_design)
export LEDGER_REF=/home/alex/ElixirProjects/open-source/ledger_ui_ref               # padrão: ../ledger_ui_ref ou ../../ledger_ui_ref
python=/home/alex/ElixirProjects/open-source/.venv-ledger/bin/python
$python scripts/tw/tw_theme.py                # regera assets/css/ledger_ui.css (NUNCA edite à mão)
# paridade de pixels (parity/run.py) e showcase: no ledger_ui_design, ver o README dele
```

Escolha do Tailwind: binário standalone pelo pacote hex `tailwind` (dep do showcase, no `ledger_ui_design`: `cd showcase && mix setup`), sem Node. `TAILWIND_BIN` sobrescreve.
`scripts/tw/` guarda `tw_theme.py`, `render.py`, `ref.py` e `tokens.json` (cópia de `referencia/tokens.json`); a referência
(`LEDGER_REF`) é só leitura, nunca publicada nem lida em runtime: `ref.py` monta uma cópia dos geradores `gen/c*.py` em
`/tmp/parity/_refws` (eles esperam `out/design-system/…`) sem editar a referência.

## Receita por componente

1. **Leia as regras** em `ledger_ui_ref/gen/bundle.css` (`lu-*`). Regras duplicadas: a última vence; leia TODAS as ocorrências da classe.
2. **Gerador**: `ledger_ui_ref/gen/cN.py` (`comp("Nome", …)`) mostra a marcação de cada variação; `referencia/components/<Nome>/preview.html`.
3. **API**: `ledger_ui_ref/docs/heex.py` e `ex/` (piloto). A API do piloto vence; preserve capacidades existentes da lib que não a contradizem
   (`field=`, máscaras/hooks, `use LedgerUI, only:/except:`, `data-part`, ARIA). Nome de `attr` e `slot` iguais não compilam: reaproveite o
   atributo global (`title`, ver `Card`) ou renomeie o slot (`Input`: `prefix`/`suffix` viraram texto; slots `:leading`/`:trailing`).
4. **Escreva o `.ex`** em `lib/ledger_ui/components/<api>.ex` só com utilitários (mapas `@variants`/`@sizes`, um utilitário por propriedade).
5. **Casos de paridade** (no `ledger_ui_design`) com o MESMO id em `parity/cases/<lote>.py` (lado original) e `parity/cases/<lote>.exs` (módulo
   `Parity.Cases.<Lote>` com `cases/0`): cor × variante × tamanho × forma × estados. Regra do original que só existe no CSS companheiro da lib
   entra como 3º elemento do caso (`(largura, html, css_extra)`), com comentário.
6. **Rode** (no `ledger_ui_design`) `parity/run.py <filtro>` e `--theme <filtro>`. Meta 0,00% (aceito ≤ 0,1%), mesmo tamanho de caixa em
   light, dark, crepusculo e crep-dark. Divergiu: **corrija o componente, nunca o original**.
7. **Testes**: ajuste `test/ledger_ui/components/<api>_test.exs` para afirmar utilitários, não `lu-*`. `mix test`, `mix format` e
   `mix compile --warnings-as-errors` (aqui) e, no `ledger_ui_design`, o mesmo em `showcase/`.
8. **Exemplos**: ajuste (no `ledger_ui_design`) `showcase/examples/<id>/NN.heex` para a API nova (animações legadas `mo-*` viram `loop`/`animate-[…]`).
9. **Commit**: `Tailwind: lote <grupo> (<componentes>)`.


## Showcase, exemplos e comparação visual

Moveram para o `ledger_ui_design` (privado): "Testes do showcase", "Exemplos da vitrine" (receita e teste do exemplo), "Comparação visual
canvas × vitrine" e "Demos que são mock de animação" estão agora em `MIGRATION_TOOLS.md` lá, e o `README.md` de lá diz como rodar cada coisa.


## Ordem dos lotes

Ações → Formulários → Feedback → Overlays → Navegação → Dados → Métricas/gráficos → Shell/app → Templates.
Lotes em paralelo não podem repetir componente: use a tabela abaixo (uma linha = um dono).

## Arquivos compartilhados (não editar em paralelo)

`lib/ledger_ui/{components.ex,component.ex,helpers.ex,color.ex}`, `lib/ledger_ui.ex`, `mix.exs`, `assets/css/ledger_ui.css`
(gerado), `scripts/tw/*`, `components/icon.ex`, `form.ex` e, no `ledger_ui_design`, `parity/run.py`, `parity/cases.exs`, `parity/app.css`,
`showcase/assets/css/app.css`, `showcase/mix.exs`, `showcase/lib/**`, `showcase/test/support/**`.
Precisa de mudança num deles? Peça ao coordenador (ou faça em um commit próprio, rebaseando antes).

Como adicionar sem conflito:
* **Casos de paridade** (`ledger_ui_design`): um arquivo por lote (`parity/cases/<lote>.py` + `.exs`); `run.py` e `cases.exs` os descobrem sozinhos. Ids de caso
  prefixados pelo componente e sem repetição (o driver falha em ids repetidos).
* **Keyframe novo** ou token novo: vem do bundle/tokens da referência; peça regeneração do CSS (`tw_theme.py`), nunca edite à mão.
* Cor semântica nova: entrada em `LedgerUI.Color` (compartilhado).

## Panelo: shell, sidebar, rail, navbar e page_header (Fase 9)

Mudanças de visual padrão (de propósito) e o que fazer no app:

- `page_header` não tem mais padding próprio: dentro do painel de `shell layout="aurora"` (que já tem 24px) o título alinha com o conteúdo. Fora dele (layouts `sidebar`, `framed`...), passe `padded` para voltar ao `px-7 pb-[18px] pt-[26px]`; o título é 22px/600 (era 34px) e `title_size="display"` segue em 30px.
- `navbar`: o padrão (`default`) é a linha de 72px (rodada 2; era 56) sem fundo nem linha nem `sticky`. Quem quer a barra de antes (64px, linha embaixo, sticky) usa `variant="bar"`.
- `rail`: grupos sem cartão (nada de `bg-glass`, borda e blur), botões de 36px raio 9; coluna de 48px no `shell layout="aurora"` (era 64px). Quem sobrepunha `--lu-rail-w` ou `--lu-rail-collapsed-w` com 64px deve rever o valor.
- `shell layout="aurora"`: painel de raio 18 com borda `line-strong` e sem sombra, gap e margem de 10px; `:aside` é card (não mais vidro). Novo slot `:sidebar` (`sidebar format="card"`).
- `sidebar format="card"` é novo; os outros formatos não mudam.
- Rodada 2 (paridade): item ligado do rail e do `sidebar format="card"` é ink a 5%/8% (`bg-ink/5`, `bg-ink/8`), não mais `bg-selected`; anéis do shell, do banner e do `kpi_card` são `line-strong/70`; `counter` é ink a 6%; o `group_chip` usa `tone-*-solid` a 25%; o quadrado de conta da sidebar é 20px (`entity_square/1`, novo) e `filter_chips/1` é novo. Quem fixava essas classes em testes precisa atualizá-las.
- Tokens que os componentes usam e o grupo de tokens cria: `bg-selected`, `bg-sunken`, `bg-tray`, `border-line-strong`, `bg-inverse`/`text-on-inverse`, `bg-tone-{tom}-solid`, `rounded-xl` (18), `rounded-sm` (8), `rounded-xs` (6).

## Paleta `midone` e tokens novos (Fase 7A, "Direção Midone")

`data-palette="midone"` no `<html>` liga a pele do template Midone (claro e escuro) sobre os tokens do kit; é só CSS, o servidor não sabe a paleta.
Os componentes se adaptam com a variante Tailwind `midone:` (`@custom-variant midone (&:where([data-palette=midone], [data-palette=midone] *))`,
ao lado de `dark:`; combine `midone:dark:`). Fonte: `scripts/tw/tokens.json` (`color.palettes[midone]`), regerado por `python3 scripts/tw/tw_theme.py`.

**Tokens novos (existem em todas as paletas; fora da midone o valor é o equivalente neutro):**

| token | utilitários | padrão (aurora, classic, crepusculo) | midone claro / escuro |
|---|---|---|---|
| `on-shell` | `text-on-shell`, `border-on-shell/12`... | `ink` | branco 92% / `ink` |
| `bg-popover` | `bg-popover` | `bg-panel` | `#ffffff` / `#1d222c` |
| `warn-2` | `bg-warn-2`, `text-warn-2` | `warn` | `oklch(.6 .12 75)` / `oklch(.78 .12 80)` |
| `neutral`, `on-neutral` | `bg-neutral`, `text-on-neutral` | `ink`, `on-inverse` | `oklch(.48 .03 262)` + branco / `#acb7c9` + `#0f172a` (o `secondary` do Midone, o cinza-azulado do botão/badge neutro) |
| `shadow-pressed` | `shadow-pressed` | nenhuma | relevo afundado do botão em `:active` |
| `font-system` | `font-system` | `system-ui, -apple-system, BlinkMacSystemFont, Roboto, Helvetica, Arial, sans-serif` (a fonte padrão segue Inter) | igual |

**Valores da paleta (claro / escuro):**

| token | claro | escuro |
|---|---|---|
| `bg-page` | `#f8fafc` (slate-50) | `#11151b` |
| `bg-shell` | = `accent` (a moldura é o primary) | `#0c0f15` |
| `bg-panel` | `#ffffff` | `#181c24` |
| `ink` | `#334155` (slate-700) | `#e2e8f0` (slate-200) |
| `ink-2`, `subtle` | ink 85%, ink 50% | idem |
| `muted` | ink 76% (o template usa 65%: 3,7:1 no claro, não passa AA; 76% dá 4,5:1+ em page, panel, tray e selected) | ink 65% |
| `line`, `line-strong`, `focus`, `focus-ring` | ink 12%, 18%, 18%, 18% | idem |
| `bg-tray`, `bg-sunken`, `bg-nest`, `bg-hover`, `bg-selected` | ink 8%, 6%, 4%, 5%, 12% | idem |
| `accent` (= `accent-600`) | `#1e3a8a` (blue-900) | `#4874f6` |
| `accent-50..900` | mistura de `accent-600` com branco (50..500) e preto (700..900) | mistura com `bg-panel` (50..500) e branco (700..900) |
| `on-accent` | `#eff6ff` | `#eff6ff` |
| `pos` / `neg` / `warn` / `warn-2` | oklch `.54/.12/160`, `.55/.18/25`, `.58/.15/48`, `.60/.12/75` | `.68/.12/160`, `.66/.16/25`, `.70/.14/50`, `.78/.12/80` |
| `shadow-sm` (control), `shadow-md` (box), `shadow-lg` (popup) | `0 1px 2px .05`, `0 1px 2px .03 + 0 4px 12px -2px .05`, `0 4px 8px -4px .06 + 0 16px 32px -8px .16` | com aro 1px branco 4-6% e sombras mais fortes |
| `shadow-raised`, `shadow-pressed` | do template (`midone.css`) | versão escura do template |
| `radius-sm`, `radius-md`, `radius-lg` | 7px, 10px, 15px | idem |

Os raios saem do `@theme` como `var(--lu-radius-*)` (o valor mora no `:root`: 6, 8, 12, 16, 20, 24px) para a paleta poder trocá-los; fora da midone nada muda.
`chart-1..5` e `series-1..5` seguem a ordem do Midone (accent, pending, success, warning, danger); `chart-ghost` = `neutral`.

**`data-accent`** (`midnight`, `sky`, `cyan`, `indigo`, `graphite`; vale só sob `data-palette="midone"`, no mesmo elemento do tema) troca o `accent` (e, no claro, a moldura e a escala) pelos
valores do `[data-theme=...]` de `midone.css`; `graphite` também inverte o `on-accent`.

**Atenção (deliberado, a pedido do canvas):**
* `shadow-raised` já existia (card elevado dentro de drawer/sheet/modal, `in-data-[surface=nest]:shadow-raised`). Sob a midone ele vira o relevo do botão preenchido; um card em `data-surface="nest"` herda esse relevo.
* `focus-ring` e `focus` são ink 18% (o `ring` do template), translúcidos: a razão do anel sobre o painel é ~1,4:1 no claro, abaixo dos 3:1 que as demais paletas garantem.
* Contrastes de texto branco sobre as cores cheias no claro: pos 4,77, neg 5,32, warn 4,54, warn-2 4,03 (abaixo de 4,5; vale como texto grande) e neutral 6,54. No escuro `on-accent` `#eff6ff` sobre `#4874f6` dá 3,78 (o template usa assim);
  `accent-ink` no escuro é clareado em 20% (mistura com branco) para o texto de marca passar de 4,5:1 sobre page, panel e popover.

## Menu sobre `bg-shell` na paleta midone (`on-shell`)

Tudo que fica sobre `bg-shell` (rail e submenu do `shell layout="floating"`, rail do `sidebar format="rail"`, `sidebar format="midone"`) usa `on-shell` sob `midone:`: repouso `on-shell/80`, hover e ativo `bg-on-shell/10` com `on-shell` (100%), ornamentos (seta) `on-shell/60`, divisores `on-shell/12`. Contrastes calculados (WCAG 2.x, `on-shell` já com seu alfa .92 no claro):

| Fundo `bg-shell` | `on-shell` 100% | `/80` (texto de repouso) | `/80` sobre hover (10%) | 100% sobre hover | `/60` (seta, ícone) |
|---|---|---|---|---|---|
| claro, acento padrão (#1c398e) | 9,03 | 6,39 | 5,22 | 7,18 | 4,29 |
| claro, `sky` | 6,64 | 4,84 | 4,09 | 5,43 | 3,44 |
| claro, `cyan` | 6,38 | 4,70 | 3,97 | 5,20 | 3,33 |
| claro, `indigo` | 9,96 | 6,95 | 5,66 | 7,84 | 4,60 |
| claro, `midnight` | 12,63 | 8,58 | 6,91 | 9,82 | 5,48 |
| claro, `graphite` | 15,14 | 9,95 | 8,23 | 11,89 | 6,13 |
| escuro (#0c0f15, `on-shell` = `ink`) | 15,56 | 10,13 | 8,49 | 12,49 | 6,05 |

Texto em repouso (`/80`) passa de 4,5:1 em todos os acentos; no hover e no ativo o texto sobe para 100% (por isso `/80` sobre hover não é usado). Ícones e setas passam de 3:1. `/70` foi descartado: 4,42:1 sobre hover no acento padrão. Os divisores `on-shell/12` (cerca de 1,3:1) são decorativos, como `line` nos outros temas.

## Fundos no tema escuro (G13 "Fundos no escuro")

Só o bloco `[data-theme="dark"]` muda (`assets/css/ledger_ui.css`, gerado por `python3 scripts/tw/tw_theme.py` a partir de `scripts/tw/tokens.json`). Antes: `bg-shell` e `bg-page` ambos `#121113`.

| token | antes | agora |
|---|---|---|
| `bg-shell` | `#121113` | `#0d0c0e` |
| `bg-page` | `#121113` | `#171619` |
| `bg-tray` | `#1a191c` | `#1c1b1f` |
| `bg-panel` | `#1d1c1f` | `#201f23` |
| `bg-sunken` | `#232226` | `#272629` |
| `bg-hover` | `#28272b` | `#2c2b2f` |
| `bg-selected` | `#2e2d32` | `#323135` |
| `line` | `#2b2a2e` | `#302f34` |
| `line-strong` | `#3a383e` | `#403e44` |
| `on-inverse` | `#1d1c1f` | `#201f23` |
| `tip` / `tip-glass` | `#2a282d` / `rgba(58,55,62,.88)` | `#2d2b31` / `rgba(62,59,67,.88)` |
| base de `bg-app` | `#121113` | `#0d0c0e` |
| `bg-nest` (kit) | `#141316` | `#19181b` (page + 2, abaixo do tray) |
| `bg-raised` (kit) | `#212024` | `#242327` (panel + 4 por canal, abaixo do sunken) |
| `line-raised` (kit) | `#2f2d33` | `#34323a` (line + 4, 3, 5 por canal, como antes) |

Mantidos: `glass`, `glass-line`, `tab-1`, `tab-2`, `tab-hov` (o `folder_tabs` troca por `color-mix` em outra fase). A paleta `classic` (escuro) usa os mesmos degraus em L por `oklch(from var(--color-gray-*) L c h)`: shell .155, page .205, tray .228, panel .245, sunken .27, hover .29, selected .32, line .31, line-strong .36, on-inverse .245; kit: nest .215, raised .258, line-raised .324.

Efeito esperado: telas sem shell (login, erro, landing) ficam `#171619` em vez de `#121113`, e a paridade visual acusa a diferença em todos os boards escuros.

Contraste WCAG (escuro padrão; AA texto 4,5:1, não texto 3:1):

| texto | page `#171619` | panel `#201f23` | antes (page / panel) |
|---|---|---|---|
| `muted` `#928c96` | 5,50 | 5,00 | 5,75 / 5,18 |
| `subtle` `#746f79` | 3,68 | 3,35 | 3,85 / 3,47 |
| `ink-2` `#cdc8d1` | 10,97 | 9,97 | 11,46 / 10,32 |

`muted` passa AA e `subtle` passa 3:1 sobre page e panel. Sobre `bg-sunken`: muted 4,60 / subtle 3,08; sobre `bg-hover`: muted 4,29 (abaixo de 4,5) / subtle 2,87 (abaixo de 3). No `classic` escuro: muted 7,08 / 6,48 e subtle 4,91 / 4,49 (page / panel; o `subtle` do classic subiu de L .6334 para .67 porque o teste #117 exige 4,5:1 também sobre o sunken, que ficou mais claro). Abas inativas do `folder_tabs` (tokens não alterados): `tab-1` `#1a191c`, `tab-2` `#161517` e `tab-hov` `#232226` ficam a 1,07, 1,11 e 1,04 do panel (leitura pela borda, não pelo fundo); muted sobre elas 5,35 / 5,56 / 4,83, subtle 3,58 / 3,72 / 3,23, ink-2 >= 9,6.

## Controles na "Direção Panelo" (Fase 9, grupo B)

Os padrões visuais dos controles mudaram para o board "Direção Panelo" (página 20 do canvas). O que muda no HTML padrão:

- **Tons:** `LedgerUI.Tones` e os utilitários `bg-tone-{t}-bg`, `border-tone-{t}-bd`, `text-tone-{t}-fg`, `bg-tone-{t}-solid` (criados pelo grupo A no tema). `tag`, `badge` e `avatar` aceitam `tone`; sem os tokens o tom não aparece.
- **Alturas e raios** (escala `rounded-xs` 6 · `sm` 8 · `md` 10 · `lg` 14): button 28/32/36/40, input e select 32/36/40 (`sm` raio 9, `lg` raio 12), segmented 28, tabs 40. Quem fixava `h-10`/`h-11` num input (`md`/`lg` antigos) agora tem `h-9`/`h-10`.
- **Foco e erro dos campos:** halo de 3px `--lu-focus` (erro `--lu-neg-soft`) em vez de `shadow-focus-field` e do halo `neg` de 4px.
- **Avatar:** padrão pastel pelo nome; quem queria o rosto preto passa `color="neutral"`. `size` `sm`/`md`/`lg` = 22/28/32.
- **Tag:** o padrão é `variant="soft"`; o preto era `variant="solid"` (pedir explicitamente).

## Select · painel (Fase 8)

O painel do `select` e a lista de opções que `autocomplete`, `pillbox`, `tags_input`, `filter_menu`, `phone_input` e `listbox` dividem (`Options.panel_class/2`, `item_class/0`, `option_class/0`) seguem o board "Select · painel". O que muda no visual padrão, sem mudar nenhum attr:

| O quê | Antes | Agora |
|---|---|---|
| Padding do painel | `p-1.5` (6px) | `p-[5px]` |
| Raio do painel | `rounded-lg` | `rounded-md` (a pele midone mantém `rounded-lg`) |
| Fundo / sombra do painel | `bg-panel`, `shadow-popover` | `bg-panel` + `shadow-md` no claro; `bg-popover` + `shadow-lg` no escuro (midone: `bg-popover` + `shadow-popover`, como antes) |
| Altura do painel do `select` | sem limite no CSS (o hook limitava a 320px) | `max-h-[282px]` (8 linhas) e rolagem; o hook limita ao espaço livre − 14 e nunca define `height` |
| Raio do item | `rounded-md` (12px) | `rounded-sm` (8px) |
| Item selecionado | só negrito | `bg-hover`, negrito e check |
| Hover do item | `bg-hover` cheio | `bg-hover` a 60% (não no selecionado nem no desabilitado) |
| Item com foco de teclado (`data-hl`) | `bg-hover` | `bg-hover` + anel interno de 2px (`data-active` faz o mesmo) |
| Item desabilitado | opacidade 45% | opacidade 50%, sem hover |
| `count` | texto `text-xs` | também `font-mono` |
| Rótulo de grupo (`select`, `listbox`) | `text-[11.5px] font-medium` | caixa alta, 10,5px, mono |
| Largura mínima do painel | `min-w-[220px]` | igual; o hook agora também fixa a largura em max(campo, 220) |
| Distância do campo | 6px | 6px |

Quem fixou classes do painel em testes (`p-1.5`, `rounded-lg`, `rounded-md` nas linhas) precisa trocá-las pelas novas. `option_class/0` passou de 22 para 26 utilitários. O attr `search` do `select` agora é `:any` (`"auto"`, `"control"`, `"panel"`, `"none"`, `:auto`, `true`, `false`); o padrão continua sendo a string `"auto"` (busca no campo no `select` simples, no painel no `multiple`). O HTML do `select` ganha `data-lu-empty-q` (texto da linha vazia com busca) quando o app não passa `no_results`.

## Panelo vira o padrão (Fase 9)

**Todos os boards mudam.** Sem `data-palette` (e em `:root`) o kit passa a ser a paleta `panelo` do board "Direção Panelo" (página 20): neutro quase preto, um acento azul, superfícies chapadas com borda de 1px, raios 6/8/10/14/18, tons pastel, Inter e Geist Mono. O padrão anterior (Aurora) ganhou o nome **`ledger`** e continua inteiro; `classic`, `crepusculo` e `midone` não mudaram (nem os raios, nem a escala de cinza, nem a sombra).

**Como voltar ao visual anterior:** `<html data-palette="ledger">` (ou `classic`, `crepusculo`, `midone`). Com `<.theme_script theme="ledger" />` (ou `config :ledger_ui, :theme, "ledger"`) o app inteiro volta sem tocar nos componentes; o `theme_picker` lista `panelo` primeiro.

| Token (`--lu-*`) | Antes (Aurora, hoje `ledger`) claro / escuro | Panelo (padrão) claro / escuro |
|---|---|---|
| `bg-shell` · `bg-app` | `#f4f1f5` · gradiente radial / `#0d0c0e` · gradiente | `#f1f2f3` · chapado / `#101113` · chapado |
| `bg-panel` · `bg-page` | `#ffffff` / `#201f23` · `#171619` | `#ffffff` / `#161718` |
| `bg-tray` | `#f6f4f7` / `#1c1b1f` | `#f5f5f5` / `#1d1e20` |
| `bg-selected` · `bg-hover` | `#ece8ee` · `#f3f1f4` / `#323135` · `#2c2b2f` | `#f0f0f1` · `#f4f4f5` / `#262729` · `#1f2022` |
| `line` · `line-strong` | `#ece9ee` · `#e1dde4` / `#302f34` · `#403e44` | `#ececec` · `#e5e5e5` / `#27282a` · `#313234` |
| `ink` · `ink-2` · `muted` · `subtle` | `#2a2530` · `#4a4450` · `#716c76` · `#88848c` / `#f2eff4` · `#cdc8d1` · `#928c96` · `#746f79` | `#0a0a0a` · `#3b3b3b` · `#737373` · `#a3a3a3` / `#fafafa` · `#d4d4d4` · `#a1a1a1` · `#6f6f70` |
| `accent-500` (= `--color-accent`) | `#20b383` (o 600, `#0b8a63`, era a entrada) / `#2fd6a0` | `#4062e0` / `#7498ff` (a entrada é o 500) |
| `focus-ring` · `focus` | `#716c76` · `rgba(59,52,64,.16)` | `accent-500` · `rgba(64,98,224,.18)` / `rgba(116,152,255,.22)` |
| `pos` · `neg` · `warn` · `info` | `#0b8a63` · `#b8204e` · `#8a6500` · `#3b6fd8` | `#1d7d3e` · `#c4001a` · `#986600` · `#006eaf` / `#62d286` · `#ff6568` · `#f3b94c` · `#71c1f7` |
| `chart-1..5` | menta, ink, amarelo, rosa, lavanda | `#3b5bd4` `#00a1a3` `#7e30ab` `#c88600` `#d7314b` / `#6c90ff` `#4fcdce` `#b270df` `#f9b64f` `#fa6773` (`series-1..5` iguais) |
| `tip` · `tip-glass` · `glass` | `#141215` · `rgba(...,.82)` · `rgba(255,255,255,.5)` | `#0a0a0a` / `#262729` · `tip` · `bg-panel` (sem vidro; os tokens continuam) |
| `shadow-popover` | `0 1px 2px …,0 12px 32px …` | `0 0 0 1px rgba(0,0,0,.04),0 8px 24px rgba(0,0,0,.10)`; só ele e `shadow-xs` (`0 1px 2px rgba(0,0,0,.05)`, nenhum no escuro); `shadow-sm`, `shadow-btn`, `shadow-raised` e `shadow-pressed` ficam em `0 0 #0000` |
| `radius-xs` · `sm` · `md` · `lg` · `xl` | 6 · 8 · 12 · 16 · 20 | 6 · 8 · 10 · 14 · 18 (`2xl` 24 igual) |
| fontes | Inter · Geist Mono | iguais |

**Tons novos (globais, valem em qualquer paleta):** `--lu-tone-{blue,green,yellow,orange,violet,cyan,red,gray}-{bg,bd,fg,solid}`, expostos como `bg-tone-{t}-bg`, `border-tone-{t}-bd`, `text-tone-{t}-fg`, `bg-tone-{t}-solid` e `text-tone-{t}-solid`. No claro vêm da tabela "Tons" do board; no escuro `bg` é o `solid` a 14% e `bd` a 28% (`color-mix(in oklab, …, transparent)`) e `fg` é a versão clara do tom. A escala `accent-50…900` do Panelo vai de `#e5eeff` (`accent-soft`) a `#183c81` (claro) e de `#1a2238` a `#e1e9ff` (escuro) (hex do board, v2); no escuro `tone-*-bg`/`bd` são `color-mix(in oklab, bg-panel, solid 14%/28%)`.

**Se o seu app fixou algo:** quem sobrescreve `--color-accent` no padrão agora troca o degrau **500** (não o 600); quem fixou `rounded-md` (12px) ou `rounded-lg` (16px) em teste vê 10px e 14px; quem comparava `--lu-bg-app` com o gradiente vê `var(--lu-bg-shell)`. Para manter tudo como estava, use `data-palette="ledger"`.

**Decisão do dono (contraste do `subtle`):** `subtle` é `#a3a3a3` claro e `#6f6f70` escuro, exatamente como no board. No claro isso dá 2,4:1 a 2,5:1 (a regra do kit é 3:1) e foi aceito de propósito: `subtle` só é dica de ícone, contador e placeholder, nunca texto de leitura; o teste de contraste registra a exceção. `muted` segue `#737373` (4,74:1 sobre o painel, 4,35:1 sobre `bg-tray`). **`highlight`** no Panelo aponta para `accent` (`highlight-ink` para `on-accent`); `ledger`, `classic`, `crepusculo` e `midone` mantêm o amarelo `#f7d53f`.
## Listas e conteúdo Panelo (Fase 9)

Componentes novos: `counter`, `status_dot`, `section_header`, `data_list`/`list_row`, `group_chip`, `day_label`, `banner`, `composer`, `activity_feed`/`activity_item`, `split_view`, `note_card`, `note_document`. Usam só os tokens do contrato da Fase 9 (`bg-tone-{t}-bg|solid`, `text-tone-{t}-fg`, `bg-sunken`, `bg-tray`, `bg-selected`, `border-line`, `border-line-strong`, `rounded-sm|md|lg`); sem token novo.

Kanban: o padrão visual mudou. Coluna sem borda (`bg-tray rounded-lg p-2.5`), cartão sem sombra com `border-line-strong` e raio 12 por padrão. Quem queria o cartão de 8px passa `radius="md"`; quem dependia da sombra ou da borda `line` da coluna acrescenta `class`.

## Interações a preservar nos lotes seguintes

Drawer/modal abrir e fechar; toasts; upload abrindo o seletor de arquivos e arrastar-e-soltar; treeview expandir/recolher com
marcação em cascata; flow com nós arrastáveis e "+" em cada card abrindo uma ramificação (Condição → Sim/Não); calendário; OTP; slider;
rating; olho da senha (`password-toggle`). Botão `loading` do showcase (`ledger_ui_design`) é alternado por JS legado (`.loading`): ao migrar os exemplos, use `loading={…}`.

## Notas do piloto

* `Card`: padrão `variant="tray"` (API do piloto). Superfícies antigas (`default`, `bordered`, `solid`, `gradient`…) seguem como variantes;
  `flat` é o painel sem bandeja. `body`/`divider`/`highlight` ficam reservados (sem estilo no design). Título: `title="…"` ou slot `<:title>`.
* `Input`: `class` vai para a caixa, `wrapper_class` para o campo; `prefix`/`suffix` são texto; `Form.field` é o quadro de rótulo/ajuda/erros
  de todo controle de formulário.
* `Badge`/`Button` aceitam `color="current"`/`"light"`/`"lime"` por `LedgerUI.Color` (a lib já os aceitava).
* Sem consenso do design: ícone dentro de `lu-bd` (o original não tem regra; adotado 13px como `lu-badge`).

## Base compartilhada (tokens, @property, utilitários novos)

Tudo vem de `scripts/tw/tw_theme.py` (nunca edite `assets/css/ledger_ui.css`):

* **Prefixo `--lu-`**: só os tokens de design (nomes do `tokens.json`, chaves das paletas, fontes) e as animadas `--lu-sp`/`--lu-stp`.
  Variáveis locais de componente (`--c`, `--c-on`, `--th`, `--tw`, `--t1`, `--n`, `--to`, `--o1`…) NÃO são renomeadas nos `@keyframes` copiados
  do bundle (antes viravam `--lu-c`, `--lu-lu-n`…), então o componente deve defini-las com o nome do bundle. Os `@keyframes` que as leem:
  `lu-cbbox`/`lu-rdbox`/`lu-swtrack*` (`--c`), `lu-swthumb*` (`--th`, `--tw`), `lu-aura-glow` (`--t1`), `lu-pct` (`--n`), `lu-numloop`/`lu-cntloop`/`mo-count`
  (`--lu-n`; `mo-count` lê `--to`). `lu-chipon` lê os tokens (`--lu-accent-600` etc.), não `--c`, como no original.
* **`@property`** (registradas, para interpolar nos `@keyframes`): `--lu-sp` e `--lu-stp` (`<percentage>`: slider/anel/progresso e status toast),
  `--lu-n` (`<integer>`: contadores), `--lu-p` (`<percentage>`), `--n`. O `--lu-a` do bundle (ângulo do aura) fica sem registro: o range usa
  `--lu-a` como porcentagem (início do par) e o aura gira por `transform`. Defina-as inline (`style="--lu-sp:40%"`) e anime com `animate-[lu-slloop_5s_…]`.
* **Gráficos**: `--lu-chart-2` e `--lu-chart-5` derivam de `--color-accent` (L e croma do Ledger, matiz do accent) e recoloram com o tema; as
  paletas continuam com os valores próprios. `chart-1` já era `accent-500`; `chart-3`/`chart-4` são âmbar/rosa fixos.
* **Hero**: `--lu-hero-sky1|sky2|sun|m1a|m1b|m2a|m2b|m3a|m3b|line` existem no tema (claro, escuro e crepúsculo), sem host `.lu-hero`.
  `Illustration.summit/1` (e `hero_card`/`auth_split`) pintam com `var(--lu-hero-*)`; dê tamanho com `class="size-full"`. Estrelas: `g[data-part=summit-stars]`.
  Os nomes curtos `sun`, `sun-c`, `st`, `m1…m3`, `ln` ficam nas formas como ganchos para animar (`[&_.m3]:animate-[lu-hero-drift_14s_…]`).
* **Estrelas do rating**: `--lu-star` (#e3a008) → `text-star`, `bg-star`, `fill-star`.
* **Aura**: `--lu-ai-1`/`--lu-ai-2` (tom `ai`: #0d8f91/#8a5cd6 claro, #2bbfbd/#a98bf0 escuro; a marca do assistente, não segue o accent) e
  `--lu-aura-2` (#8a5cd6, 2ª cor de `dual` nos demais tons). Não há token equivalente no `tokens.json` (`violet` e `assistant-*` têm outros valores).
* **`<.button canvas appearance="default|primary|ghost">`** (com `size="sm|md|lg"`, `icon`, `disabled`): o botão compacto do canvas. Hooks que criam o
  botão em JS pegam as classes com `Button.canvas_classes("sm", "ghost")`. `datetime_picker`, `signature_pad` e `text_editor` usam isso e `<.kbd>`:
  não copie classes de botão.
* **Modal `placement`**: `center` (padrão, pixels intactos), `top` e `bottom` (colado à borda com a margem de 12px dos drawers); vale também em `layout="page"`.
* **Form.field** renderiza `inner_block`, `below` e `aside` no lugar (slots nunca passam como atributo: perdem o change tracking); há um teste LiveView
  (`form_live_test.exs`). `Icon.svg_class(size)` devolve as classes do `<svg>` do ícone para hooks.
* **Vitrine** (`ledger_ui_design`): `showcase/priv/static/assets/showcase.css` está na camada `showcase` (abaixo de `utilities`), então `a{color:inherit}` não vence `text-ink`.
  A ordem das camadas (`theme, base, showcase, components, utilities`) está em `showcase/assets/css/app.css` e no topo do `showcase.css`.

### Notas do CSS gerado (o legado já saiu)

* `--lu-tab-1`, `--lu-tab-2` e `--lu-tab-hov` (tema padrão) são `color-mix(in oklab, …)` sobre `--lu-bg-panel` e `--lu-ink`, não mais hex fixos (claro 4% / 5% translúcido / 1,5%; escuro 4,5% / 4% translúcido / 8%). Quem usava `bg-tab-1` com a cor antiga vê o tom do painel mais o `ink`.

* O CSS gerado (`tw_theme.py`, `properties()`) NÃO registra `--lu-a` (o ângulo do aura do legado colidia com o preenchimento do `range`, que usa `--lu-rlo`).
* `color-mix(…, transparent)` dentro de `@keyframes` é reescrito pelo Tailwind/lightningcss com um `@supports` ANINHADO no keyframe (inválido: o anel
  de `mo-glow` ficava sólido). `tw_theme.py` (`no_color_mix`) escreve esses casos como cor relativa `oklab(from X l a b / N%)`. Sobra só `lu-pxbd`
  (mistura de duas cores opacas): o Tailwind a reduz à 1ª cor.
* O preflight põe `small{font-size:80%}`; o canvas usa o do navegador (`smaller`). A camada `base` do CSS gerado repõe `small{font-size:smaller}`.

## Desvios aceitos

Casos que ficam fora do limite do runner por motivo conhecido (o runner não tem mecanismo de exceção; esta lista é o registro).

- `theme-picker-grid` falha em `--theme` (4,18%): a grade mostra as amostras fixas do tema "Ledger" (dado do seletor, `bg`/`accent`/`ink` de cada
  tema), não cor do componente. O resto do componente usa tokens.
- `theme_toggle` (casos `theme-switch-matrix`, `header-full`): mostra o sol no escuro (`dark:`), como a doc da lib original promete
  ("a moon in light mode, a sun in dark"). O original nunca mostrava o sol: o hook só trocava o atributo `data-icon` do `<svg>`, não o desenho
  (bug do original). Os casos aplicam ao lado ORIGINAL o `d` do sol no escuro para comparar o layout.
- Casos de `shell_b`: o lado ORIGINAL recebe CSS extra (3º elemento do caso, ver `parity/cases/shell_b.py` no `ledger_ui_design`) onde o legado só renderiza "errado" fora do uso
  real: links do menu fora de uma `.lu-lnav` (azul/sublinhado do UA), `<button>` sem reset de padding (UA 1px 6px) avatar `t1` teal fixo
  na paleta crepúsculo escura e o sol do `theme_toggle` (acima).

## Tabela de componentes

Lote = quem migra. "API" é o módulo de função da lib (`PARIDADE.md`); vários componentes da referência podem ser do mesmo módulo
(migre-os juntos). Templates (`showcase/lib/**/templates` no `ledger_ui_design`) formam o último lote, sem componente de referência.

| Lote | Componente da referência | API (`PARIDADE.md`) | Módulo da lib | Estado |
|---|---|---|---|---|
| 1 Ações | Palette | `palette` | `LedgerUI.Components.Palette` (`lib/ledger_ui/components/palette.ex`) |  |
| 1 Ações | ActionButton | `action_button` | `LedgerUI.Components.Dropdown` (`lib/ledger_ui/components/dropdown.ex`) |  |
| 1 Ações | Button | `button` | `LedgerUI.Components.Button` (`lib/ledger_ui/components/button.ex`) | piloto ✓ |
| 1 Ações | IconButton | `button` | `LedgerUI.Components.Button` (`lib/ledger_ui/components/button.ex`) | piloto ✓ |
| 1 Ações | Clipboard | `clipboard` | `LedgerUI.Components.Clipboard` (`lib/ledger_ui/components/clipboard.ex`) |  |
| 1 Ações | Divider | `divider` | `LedgerUI.Components.Divider` (`lib/ledger_ui/components/divider.ex`) |  |
| 1 Ações | Fab | `fab` | `LedgerUI.Components.Fab` (`lib/ledger_ui/components/fab.ex`) |  |
| 1 Ações | FabDial | `fab` | `LedgerUI.Components.Fab` (`lib/ledger_ui/components/fab.ex`) |  |
| 1 Ações | Icon | `icon` | `LedgerUI.Components.Icon` (`lib/ledger_ui/components/icon.ex`) | piloto ✓ |
| 1 Ações | Illustration | `illustration` | `LedgerUI.Components.Illustration` (`lib/ledger_ui/components/illustration.ex`) |  |
| 1 Ações | Kbd | `typography` | `LedgerUI.Components.Typography` (`lib/ledger_ui/components/typography.ex`) |  |
| 1 Ações | Typography | `typography` | `LedgerUI.Components.Typography` (`lib/ledger_ui/components/typography.ex`) |  |
| 2 Formulários | Autocomplete | `autocomplete` | `LedgerUI.Components.Autocomplete` (`lib/ledger_ui/components/autocomplete.ex`) |  |
| 2 Formulários | Calendar | `calendar` | `LedgerUI.Components.Calendar` (`lib/ledger_ui/components/calendar.ex`) |  |
| 2 Formulários | Checkbox | `checkbox` | `LedgerUI.Components.Checkbox` (`lib/ledger_ui/components/checkbox.ex`) |  |
| 2 Formulários | Chip | `chip` | `LedgerUI.Components.Chip` (`lib/ledger_ui/components/chip.ex`) |  |
| 2 Formulários | ColorPicker | `color_picker` | `LedgerUI.Components.ColorPicker` (`lib/ledger_ui/components/color_picker.ex`) |  |
| 2 Formulários | DatePicker | `date_picker` | `LedgerUI.Components.DatePicker` (`lib/ledger_ui/components/date_picker.ex`) |  |
| 2 Formulários | DateTimePicker | `datetime_picker` | `LedgerUI.Components.DatetimePicker` (`lib/ledger_ui/components/datetime_picker.ex`) |  |
| 2 Formulários | FilterMenu | `filter_menu` | `LedgerUI.Components.FilterMenu` (`lib/ledger_ui/components/filter_menu.ex`) |  |
| 2 Formulários | Field | `form` | `LedgerUI.Components.Form` (`lib/ledger_ui/components/form.ex`) | piloto ✓ |
| 2 Formulários | FormSection | `form_section` | `LedgerUI.Components.FormSection` (`lib/ledger_ui/components/form_section.ex`) |  |
| 2 Formulários | ImageInput | `image_input` | `LedgerUI.Components.ImageInput` (`lib/ledger_ui/components/image_input.ex`) |  |
| 2 Formulários | Input | `input` | `LedgerUI.Components.Input` (`lib/ledger_ui/components/input.ex`) | piloto ✓ |
| 2 Formulários | InputGroup | `input_group` | `LedgerUI.Components.InputGroup` (`lib/ledger_ui/components/input_group.ex`) |  |
| 2 Formulários | NumberStepper | `number_input` | `LedgerUI.Components.NumberInput` (`lib/ledger_ui/components/number_input.ex`) |  |
| 2 Formulários | OtpInput | `otp_input` | `LedgerUI.Components.OtpInput` (`lib/ledger_ui/components/otp_input.ex`) |  |
| 2 Formulários | PasswordInput | `password_input` | `LedgerUI.Components.PasswordInput` (`lib/ledger_ui/components/password_input.ex`) |  |
| 2 Formulários | PhoneInput | `phone_input` | `LedgerUI.Components.PhoneInput` (`lib/ledger_ui/components/phone_input.ex`) |  |
| 2 Formulários | PillSelect | `pill_select` | `LedgerUI.Components.PillSelect` (`lib/ledger_ui/components/pill_select.ex`) |  |
| 2 Formulários | Pillbox | `pillbox` | `LedgerUI.Components.Pillbox` (`lib/ledger_ui/components/pillbox.ex`) |  |
| 2 Formulários | RadioChoice | `radio` | `LedgerUI.Components.Radio` (`lib/ledger_ui/components/radio.ex`) |  |
| 2 Formulários | RangeSlider | `range` | `LedgerUI.Components.Range` (`lib/ledger_ui/components/range.ex`) |  |
| 2 Formulários | Rating | `rating` | `LedgerUI.Components.Rating` (`lib/ledger_ui/components/rating.ex`) |  |
| 2 Formulários | Segmented | `segmented` | `LedgerUI.Components.Segmented` (`lib/ledger_ui/components/segmented.ex`) |  |
| 2 Formulários | Select | `select` | `LedgerUI.Components.Select` (`lib/ledger_ui/components/select.ex`) |  |
| 2 Formulários | SignaturePad | `signature_pad` | `LedgerUI.Components.SignaturePad` (`lib/ledger_ui/components/signature_pad.ex`) |  |
| 2 Formulários | Switch | `switch` | `LedgerUI.Components.Switch` (`lib/ledger_ui/components/switch.ex`) |  |
| 2 Formulários | TagsInput | `tags_input` | `LedgerUI.Components.TagsInput` (`lib/ledger_ui/components/tags_input.ex`) |  |
| 2 Formulários | CommentEditor | `text_editor` | `LedgerUI.Components.TextEditor` (`lib/ledger_ui/components/text_editor.ex`) |  |
| 2 Formulários | RichTextEditor | `text_editor` | `LedgerUI.Components.TextEditor` (`lib/ledger_ui/components/text_editor.ex`) |  |
| 2 Formulários | Textarea | `textarea` | `LedgerUI.Components.Textarea` (`lib/ledger_ui/components/textarea.ex`) |  |
| 2 Formulários | TimePicker | `time_picker` | `LedgerUI.Components.TimePicker` (`lib/ledger_ui/components/time_picker.ex`) |  |
| 2 Formulários | Upload | `upload` | `LedgerUI.Components.Upload` (`lib/ledger_ui/components/upload.ex`) |  |
| 3 Feedback | Alert | `alert` | `LedgerUI.Components.Alert` (`lib/ledger_ui/components/alert.ex`) |  |
| 3 Feedback | Aura | `aura` | `LedgerUI.Components.Aura` (`lib/ledger_ui/components/aura.ex`) |  |
| 3 Feedback | ConnectionBanner | `connection_banner` | `LedgerUI.Components.ConnectionBanner` (`lib/ledger_ui/components/connection_banner.ex`) |  |
| 3 Feedback | EmptyStateCard | `empty_state` | `LedgerUI.Components.EmptyState` (`lib/ledger_ui/components/empty_state.ex`) |  |
| 3 Feedback | InlineEmpty | `empty_state` | `LedgerUI.Components.EmptyState` (`lib/ledger_ui/components/empty_state.ex`) |  |
| 3 Feedback | ErrorPage | `error_page` | `LedgerUI.Components.ErrorPage` (`lib/ledger_ui/components/error_page.ex`) |  |
| 3 Feedback | ProgressBar | `progress` | `LedgerUI.Components.Progress` (`lib/ledger_ui/components/progress.ex`) |  |
| 3 Feedback | Skeleton | `skeleton` | `LedgerUI.Components.Skeleton` (`lib/ledger_ui/components/skeleton.ex`) |  |
| 3 Feedback | Spinner | `spinner` | `LedgerUI.Components.Spinner` (`lib/ledger_ui/components/spinner.ex`) |  |
| 3 Feedback | StatusToast | `toast` | `LedgerUI.Components.Toast` (`lib/ledger_ui/components/toast.ex`) |  |
| 3 Feedback | ToastCard | `toast` | `LedgerUI.Components.Toast` (`lib/ledger_ui/components/toast.ex`) |  |
| 3 Feedback | Toaster | `toast` | `LedgerUI.Components.Toast` (`lib/ledger_ui/components/toast.ex`) |  |
| 4 Overlays | Accordion | `accordion` | `LedgerUI.Components.Accordion` (`lib/ledger_ui/components/accordion.ex`) |  |
| 4 Overlays | Collapse | `collapse` | `LedgerUI.Components.Collapse` (`lib/ledger_ui/components/collapse.ex`) |  |
| 4 Overlays | CommandPaletteDialog | `command_palette` | `LedgerUI.Components.CommandPalette` (`lib/ledger_ui/components/command_palette.ex`) |  |
| 4 Overlays | Drawer | `drawer` | `LedgerUI.Components.Drawer` (`lib/ledger_ui/components/drawer.ex`) |  |
| 4 Overlays | Sheet | `drawer` | `LedgerUI.Components.Drawer` (`lib/ledger_ui/components/drawer.ex`) |  |
| 4 Overlays | Modal | `modal` | `LedgerUI.Components.Modal` (`lib/ledger_ui/components/modal.ex`) |  |
| 4 Overlays | NotificationCenter | `notification_center` | `LedgerUI.Components.NotificationCenter` (`lib/ledger_ui/components/notification_center.ex`) |  |
| 4 Overlays | Popover | `popover` | `LedgerUI.Components.Popover` (`lib/ledger_ui/components/popover.ex`) |  |
| 4 Overlays | Tooltip | `tooltip` | `LedgerUI.Components.Tooltip` (`lib/ledger_ui/components/tooltip.ex`) |  |
| 5 Navegação | ActionMenu | `dropdown` | `LedgerUI.Components.Dropdown` (`lib/ledger_ui/components/dropdown.ex`) |  |
| 5 Navegação | Breadcrumb | `breadcrumb` | `LedgerUI.Components.Breadcrumb` (`lib/ledger_ui/components/breadcrumb.ex`) |  |
| 5 Navegação | ContextMenu | `context_menu` | `LedgerUI.Components.ContextMenu` (`lib/ledger_ui/components/context_menu.ex`) |  |
| 5 Navegação | Dropdown | `dropdown` | `LedgerUI.Components.Dropdown` (`lib/ledger_ui/components/dropdown.ex`) |  |
| 5 Navegação | Menu | `menu_list` | `LedgerUI.Components.MenuList` (`lib/ledger_ui/components/menu_list.ex`) |  |
| 5 Navegação | MenuList | `menu_list` | `LedgerUI.Components.MenuList` (`lib/ledger_ui/components/menu_list.ex`) |  |
| 5 Navegação | Pagination | `pagination` | `LedgerUI.Components.Pagination` (`lib/ledger_ui/components/pagination.ex`) |  |
| 5 Navegação | Scrollspy | `scrollspy` | `LedgerUI.Components.Scrollspy` (`lib/ledger_ui/components/scrollspy.ex`) |  |
| 5 Navegação | Stepper | `steps` | `LedgerUI.Components.Steps` (`lib/ledger_ui/components/steps.ex`) |  |
| 5 Navegação | Tabs | `tabs` | `LedgerUI.Components.Tabs` (`lib/ledger_ui/components/tabs.ex`) |  |
| 5 Navegação | ViewSwitcher | `view_switcher` | `LedgerUI.Components.ViewSwitcher` (`lib/ledger_ui/components/view_switcher.ex`) |  |
| 6 Dados | Avatar | `avatar` | `LedgerUI.Components.Avatar` (`lib/ledger_ui/components/avatar.ex`) |  |
| 6 Dados | AvatarGroup | `avatar` | `LedgerUI.Components.Avatar` (`lib/ledger_ui/components/avatar.ex`) |  |
| 6 Dados | AvatarVariants | `avatar` | `LedgerUI.Components.Avatar` (`lib/ledger_ui/components/avatar.ex`) |  |
| 6 Dados | Badge | `badge` | `LedgerUI.Components.Badge` (`lib/ledger_ui/components/badge.ex`) | piloto ✓ |
| 6 Dados | BulkBar | `bulk_bar` | `LedgerUI.Components.BulkBar` (`lib/ledger_ui/components/bulk_bar.ex`) |  |
| 6 Dados | SelectionBar | `bulk_bar` | `LedgerUI.Components.BulkBar` (`lib/ledger_ui/components/bulk_bar.ex`) |  |
| 6 Dados | DueCalendar | `calendar` | `LedgerUI.Components.Calendar` (`lib/ledger_ui/components/calendar.ex`) |  |
| 6 Dados | Card | `card` | `LedgerUI.Components.Card` (`lib/ledger_ui/components/card.ex`) | piloto ✓ |
| 6 Dados | CardTable | `card_table` | `LedgerUI.Components.CardTable` (`lib/ledger_ui/components/card_table.ex`) |  |
| 6 Dados | Carousel | `carousel` | `LedgerUI.Components.Carousel` (`lib/ledger_ui/components/carousel.ex`) |  |
| 6 Dados | CashTimer | `cash_timer` | `LedgerUI.Components.CashTimer` (`lib/ledger_ui/components/cash_timer.ex`) |  |
| 6 Dados | Cover | `cover` | `LedgerUI.Components.Cover` (`lib/ledger_ui/components/cover.ex`) |  |
| 6 Dados | CoverCard | `cover` | `LedgerUI.Components.Cover` (`lib/ledger_ui/components/cover.ex`) |  |
| 6 Dados | DataTable | `data_table` | `LedgerUI.Components.DataTable` (`lib/ledger_ui/components/data_table.ex`) |  |
| 6 Dados | TableToolbar | `data_table` | `LedgerUI.Components.DataTable` (`lib/ledger_ui/components/data_table.ex`) |  |
| 6 Dados | DescriptionList | `description_list` | `LedgerUI.Components.DescriptionList` (`lib/ledger_ui/components/description_list.ex`) |  |
| 6 Dados | Flow | `flow` | `LedgerUI.Components.Flow` (`lib/ledger_ui/components/flow.ex`) |  |
| 6 Dados | HeroCard | `hero_card` | `LedgerUI.Components.HeroCard` (`lib/ledger_ui/components/hero_card.ex`) |  |
| 6 Dados | Kanban | `kanban` | `LedgerUI.Components.Kanban` (`lib/ledger_ui/components/kanban.ex`) |  |
| 6 Dados | Mask | `mask` | `LedgerUI.Components.Mask` (`lib/ledger_ui/components/mask.ex`) |  |
| 6 Dados | MiniCard | `mini_card` | `LedgerUI.Components.MiniCard` (`lib/ledger_ui/components/mini_card.ex`) |  |
| 6 Dados | PixelCard | `pixel_card` | `LedgerUI.Components.PixelCard` (`lib/ledger_ui/components/pixel_card.ex`) |  |
| 6 Dados | StepGroup | `step_group` | `LedgerUI.Components.StepGroup` (`lib/ledger_ui/components/step_group.ex`) |  |
| 6 Dados | Table | `table` | `LedgerUI.Components.Table` (`lib/ledger_ui/components/table.ex`) |  |
| 6 Dados | Tag | `tag` | `LedgerUI.Components.Tag` (`lib/ledger_ui/components/tag.ex`) |  |
| 6 Dados | Timeline | `timeline` | `LedgerUI.Components.Timeline` (`lib/ledger_ui/components/timeline.ex`) |  |
| 6 Dados | Timer | `timer` | `LedgerUI.Components.Timer` (`lib/ledger_ui/components/timer.ex`) |  |
| 6 Dados | Treeview | `treeview` | `LedgerUI.Components.Treeview` (`lib/ledger_ui/components/treeview.ex`) |  |
| 7 Métricas/gráficos | BarChart | `chart` | `LedgerUI.Components.Chart` (`lib/ledger_ui/components/chart.ex`) |  |
| 7 Métricas/gráficos | CohortHeatmap | `chart` | `LedgerUI.Components.Chart` (`lib/ledger_ui/components/chart.ex`) |  |
| 7 Métricas/gráficos | DonutChart | `chart` | `LedgerUI.Components.Chart` (`lib/ledger_ui/components/chart.ex`) |  |
| 7 Métricas/gráficos | LineChart | `chart` | `LedgerUI.Components.Chart` (`lib/ledger_ui/components/chart.ex`) |  |
| 7 Métricas/gráficos | WaterfallChart | `chart` | `LedgerUI.Components.Chart` (`lib/ledger_ui/components/chart.ex`) |  |
| 7 Métricas/gráficos | KpiCard | `kpi_card` | `LedgerUI.Components.KpiCard` (`lib/ledger_ui/components/kpi_card.ex`) |  |
| 7 Métricas/gráficos | Sparkline | `sparkline` | `LedgerUI.Components.Sparkline` (`lib/ledger_ui/components/sparkline.ex`) |  |
| 7 Métricas/gráficos | Stat | `stat` | `LedgerUI.Components.Stat` (`lib/ledger_ui/components/stat.ex`) | piloto ✓ |
| 8 Shell/app | AiChat | `ai` | `LedgerUI.Components.Ai` (`lib/ledger_ui/components/ai.ex`) |  |
| 8 Shell/app | AiComposer | `ai` | `LedgerUI.Components.Ai` (`lib/ledger_ui/components/ai.ex`) |  |
| 8 Shell/app | AiInsights | `ai` | `LedgerUI.Components.Ai` (`lib/ledger_ui/components/ai.ex`) |  |
| 8 Shell/app | AiMessage | `ai` | `LedgerUI.Components.Ai` (`lib/ledger_ui/components/ai.ex`) |  |
| 8 Shell/app | AiPromo | `ai` | `LedgerUI.Components.Ai` (`lib/ledger_ui/components/ai.ex`) |  |
| 8 Shell/app | AiProposal | `ai` | `LedgerUI.Components.Ai` (`lib/ledger_ui/components/ai.ex`) |  |
| 8 Shell/app | AiToolTrace | `ai` | `LedgerUI.Components.Ai` (`lib/ledger_ui/components/ai.ex`) |  |
| 8 Shell/app | ConversationList | `ai` | `LedgerUI.Components.Ai` (`lib/ledger_ui/components/ai.ex`) |  |
| 8 Shell/app | PromptSuggestions | `ai` | `LedgerUI.Components.Ai` (`lib/ledger_ui/components/ai.ex`) |  |
| 8 Shell/app | IconRail | `shell` | `LedgerUI.Components.Shell` (`lib/ledger_ui/components/shell.ex`) |  |
| 8 Shell/app | PageHeader | `shell` | `LedgerUI.Components.Shell` (`lib/ledger_ui/components/shell.ex`) |  |
| 8 Shell/app | ShellFloating | `shell` | `LedgerUI.Components.Shell` (`lib/ledger_ui/components/shell.ex`) |  |
| 8 Shell/app | SubNav | `shell` | `LedgerUI.Components.Shell` (`lib/ledger_ui/components/shell.ex`) |  |
| 8 Shell/app | AuthSplit | `auth_split` | `LedgerUI.Components.AuthSplit` (`lib/ledger_ui/components/auth_split.ex`) |  |
| 8 Shell/app | CodeBlock | `code_block` | `LedgerUI.Components.CodeBlock` (`lib/ledger_ui/components/code_block.ex`) |  |
| 8 Shell/app | Container | `container` | `LedgerUI.Components.Container` (`lib/ledger_ui/components/container.ex`) |  |
| 8 Shell/app | EmailLayout | `email` | `LedgerUI.Components.Email` (`lib/ledger_ui/components/email.ex`) |  |
| 8 Shell/app | GlowText | `glow_text` | `LedgerUI.Components.GlowText` (`lib/ledger_ui/components/glow_text.ex`) |  |
| 8 Shell/app | LandingNav | `landing_nav` | `LedgerUI.Components.LandingNav` (`lib/ledger_ui/components/landing_nav.ex`) |  |
| 8 Shell/app | Logo | `logo` | `LedgerUI.Components.Logo` (`lib/ledger_ui/components/logo.ex`) |  |
| 8 Shell/app | Navbar | `navbar` | `LedgerUI.Components.Navbar` (`lib/ledger_ui/components/navbar.ex`) |  |
| 8 Shell/app | ScrollArea | `scroll_area` | `LedgerUI.Components.ScrollArea` (`lib/ledger_ui/components/scroll_area.ex`) |  |
| 8 Shell/app | Shell | `shell` | `LedgerUI.Components.Shell` (`lib/ledger_ui/components/shell.ex`) |  |
| 8 Shell/app | Sidebar | `sidebar` | `LedgerUI.Components.Sidebar` (`lib/ledger_ui/components/sidebar.ex`) |  |
| 8 Shell/app | Sticky | `sticky` | `LedgerUI.Components.Sticky` (`lib/ledger_ui/components/sticky.ex`) |  |
| 8 Shell/app | ThemePicker | `theme_picker` | `LedgerUI.Components.ThemePicker` (`lib/ledger_ui/components/theme_picker.ex`) |  |
| 8 Shell/app | ThemeSwitch | `theme_switch` | `LedgerUI.Components.ThemeSwitch` (`lib/ledger_ui/components/theme_switch.ex`) |  |
| 8 Shell/app | Tool | `tool` | `LedgerUI.Components.Tool` (`lib/ledger_ui/components/tool.ex`) |  |
| 8 Shell/app | Trace | `trace` | `LedgerUI.Components.Trace` (`lib/ledger_ui/components/trace.ex`) |  |

## Panelo: dados e gráficos

A fase Panelo muda o visual padrão destes componentes (veja o board "Direção Panelo"). Quem quer o visual anterior passa o attr abaixo:

| Componente | Novo padrão | Visual anterior |
|---|---|---|
| `kpi_card` | `size="panelo"` (raio 14, padding 16, borda `line-strong`, sem sombra, ícone solto, valor 26/32) | `size="default"` (ou `canvas`) |
| `progress` | barra de 6px, trilha `bg-sunken`, preenchimento `accent-500` | `size="md"` (8px) e `color="neutral"` (trilha tingida) |
| `progress_stack` | 6px, raio 3, vão de 2px, sem trilha; tons sólidos com `tone` | (sem attr: o formato mudou) |
| `table` | `variant="plain"` (cabeçalho com divisória `line-strong`, sem cartão em volta) | `variant={nil}` |
| `line_chart` | `area: true` chapado a 12%, grade pontilhada, eixos 12px, linha 2px; série `dash_style: "ghost"` com ponto final vazio; SVG focável (setas percorrem os pontos) | `area: %{opacity: .18}` (sem gradiente); o ponto vazio e o foco não têm volta |

Tokens usados (criados pelo grupo do tema): `border-line-strong`, `bg-sunken`, `bg-accent-500`, `bg-tone-<t>-solid`, `text-tone-<t>-solid`, `chart-ghost`, `chart-grid`.

## Calendário e agenda na "Direção Panelo" (Fase 9, rodada 2)

`calendar view="week"|"day"` muda de propósito para a grade do board "Bloco Calendário": 64px por hora (era 48), coluna de horas de 52px (era 56) com o rótulo `8h` (pt_BR) ou `8:00` (en) no lugar de `08:00`, evento como cartão de raio 7 com o fundo do tom (`tone`), horário `8:30 – 9:30`, hoje em `neg`, linha "Dia todo" só com evento sem horário, título "Dez 2026 / S51" e abas Dia · Semana · Mês. Quem fixava `grid-template-columns:56px ...` ou `h-12` em teste ou CSS deve usar `52px` e `h-16`. O evento sem `:tone` continua valendo pelo `:color` (azul por padrão). Novos: `variant="booking"` e `now` no `calendar/1`, e os componentes `waitlist/1`, `todo_list/1`, `next_up/1` e `live_badge/1`.

## Panelo: o site vale (Fase 9, prova de paridade)

Onde o pedido e o site do Panelo divergiam, o kit passou a seguir o site (as exceções declaradas ficam: chip de estágio com raio 9 e a escala de 13 a 14px).

| o quê | antes | agora |
|---|---|---|
| `bg-page` (o main) | claro `#ffffff`, escuro `#161718` | claro `#f9fafb`, escuro `#101113`; os cards dentro dele seguem em `bg-panel` (`#fff` / `#161718`) |
| `bg-shell` / `bg-app` (a janela) | escuro `#101113` | escuro `#151618` (claro igual, `#f1f2f3`); a partir da 0.42.8 volta a `#101113`, e a página do `shell` (menos no `midone`) usa `bg-panel` no escuro |
| anel dos cards | `border-line-strong/70` | `ring-line-card/70` ou `border-line-card/70`, com o token novo `line-card` (claro `#e5e5e5`, escuro `rgba(255,255,255,.08)`): a 70% compõe `#1d1e20` sobre o main, `#222325` sobre a janela e `#232425` no comando |
| `shell layout="aurora"` com `:sidebar` | rail de 48 + card de 240, três colunas, cada um com seu card | um card só (`data-part="shell-nav"`, raio 18, anel, `shadow-xs`) com o rail de 52 (`border-e`, ink 2,5%) e o painel de 220 (272 no total); a página é a segunda coluna. Sem `:sidebar` nada muda |
| main (`shell-panel`) | raio 18, `bg-panel` | raio 14 (`rounded-lg`), `bg-page`; o aside da direita e o card da barra seguem em 18 |
| item do `sidebar format="card"` | peso 500 | 400; o ativo e os itens de conta (`color`) ficam em 500 |
| cabeçalho do `sidebar format="card"` | 48px sem divisória | 52px com `border-b` (como o painel do site) |
| `sparkline variant="bars"` | 28px, barras de 4px, vão 2, `line-strong` | 32px, barras de 2,5px, vão 3, raio 2, `ink` a 15% (a última em `ink`) |
| `group_chip` | texto `tone-*-fg`, ícone de 15px | texto `ink`, ícone de 18px |
| `navbar_bell dot` (padrão do tom) | `pos` (verde) | `neg` (vermelho); `tone="pos"` continua valendo |

Quem usava `bg-page` para "o fundo do card" ou `border-line-strong/70` para o anel do card precisa trocar por `bg-panel` e `line-card/70`; as outras paletas (`ledger`, `crepusculo`, `classic`, `midone`) definem os seus `bg-page`/`bg-shell`/`line` e não mudam.

## 0.36.0: table plain por padrão (0.40.1: `--tbl-edge`)

A 0.36.0 mudou o padrão de `table/1` para `variant="plain"` (Panelo) e zerou o `padding-left` da primeira coluna (cabeçalho e corpo). Quem usava a tabela solta (fora de card) e quer o recuo antigo (`--tpx`, 14px) deve passar `variant={nil}` (a tabela sem variante) ou `bleed`. Desde a 0.40.1 a primeira coluna lê `--tbl-edge` (padrão 0px): o corpo sem padding de `card`/`card_body` define `--tbl-edge: var(--card-p, 16px)` e a tabela plain alinha com o card; para outro recuo defina `[--tbl-edge:Npx]` na tabela ou num ancestral.
