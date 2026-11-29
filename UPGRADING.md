# Atualizando o Ledger UI

Para cada versão: o que mudou de requisito e o que o seu app pode apagar ou trocar agora. O que cada versão traz em detalhe está no [CHANGELOG](CHANGELOG.md).

Rode `mix ledger_ui.doctor` no app depois de atualizar: ele só lê e lista, com `arquivo:linha`, boa parte do que está abaixo (atributos iguais ao padrão do kit, wrappers com `{@rest}`, `:for` sem `:key`, `app.js` importando o pacote inteiro, endpoint sem `compress: true`). Código de saída `0` quando não há pendência.

## 0.17.0

**Requisitos:** os mesmos da 0.16.1.

Inclui a 0.16.2, que não foi publicada no Hex.

**Vidro do `sidebar` aurora, do `rail` e da coluna `:aside` do `shell` aurora (muda o visual no escuro).** Passa de `bg-panel/50` para os tokens novos `glass`/`glass-line` (escuro `rgba(40,38,42,.55)`, igual ao canvas). Regere o tema (`assets/css/ledger_ui.css` já vem com eles); se o app define paleta própria, defina `glass` e `glass-line` ou ele herda o padrão. `collapsed_width` agora vale no aurora (padrão 64px, padding lateral acompanha) e `--lu-sidebar-open-w` muda a largura aberta (248px).

**`stat_group` com um nível a mais na grade (#148).** O quadro e os atributos `data-*` ficam no `stat_group`; as colunas passam a um `div data-part="stat-grid"` dentro dele (abaixo de 30rem quebra em 2 colunas). Seletores de CSS ou de teste que miram filhos diretos do `stat_group` podem precisar de ajuste. `variant="tile"` não muda.

## 0.16.2

**Requisitos:** os mesmos da 0.16.1.

**`stat_group` elevado dentro do quadro (sem mudança de API).** O `stat_group` padrão (com `card`) dentro de `drawer`, `sheet` ou `modal` passa a `bg-raised`, `border-line-raised`, `shadow-raised` e raio de 16px, igual ao `card`. `sunken`, `tile` e a linha solta não mudam. Nada a trocar no app.

## 0.16.1

**Requisitos:** os mesmos da 0.16.0.

**Superfície aninhada com os valores do quadro (sem mudança de API).** Tokens novos `bg-nest`, `bg-raised`, `line-raised` e `shadow-raised` (regere o tema: `assets/css/ledger_ui.css` já vem com eles). O quadro de `drawer`, `sheet` e `modal` passa a `bg-nest` com `data-surface="nest"`, e `card`, `card_table` e `mini_card` dentro dele usam `bg-raised`, `border-line-raised`, `shadow-raised` e raio de 16px. Se o app sobrescreve `bg-tray`/`bg-page` para ajustar o fundo do drawer ou do modal, passe a sobrescrever `bg-nest`; se sobrescreve paletas próprias, defina também `bg-nest`, `bg-raised` e `line-raised` (sem eles o card elevado fica sem fundo).

## 0.16.0

**Requisitos:** os mesmos da 0.15.0.

**Muda o comportamento de `collapsed` + `persist` no `sidebar/1`.** Antes, com `collapsed={true}` a escolha salva do usuário era ignorada (só o `"1"` salvo valia, com o servidor expandido). Agora `collapsed` é o estado inicial de quem não tem escolha salva e, com `persist` (padrão), o que o usuário escolheu vence nos dois sentidos. Se o seu app depende de `collapsed` valer sempre, use `persist={false}` (e não use `sidebar_script/1`) ou mude o valor pelo servidor (uma mudança de `collapsed` ainda vence).

- Quem usa `<.sidebar_script />` não precisa fazer nada: ele passa a tratar o `"0"` também (`data-expanded` no `<html>`).
- `avatar` com `src` e `name`/`initials`: a `<img>` sai com `alt=""` e o nome vai em `role="img"` + `aria-label` no `<span>`; seletores de teste que buscavam o `alt` na imagem devem olhar o `aria-label` do avatar.

**Superfície aninhada (sem mudança de API).** O fundo do `drawer`, do `sheet` e do `modal` deixa de ser `bg-panel` e passa a `bg-tray` (claro) / `bg-page` (escuro), para que `card`, `panel` e campos dentro deles se destaquem. Se o app tinha cartões com `bg-tray`/`bg-sunken` só para se diferenciar do fundo do drawer, troque por `bg-panel`; se contava com o corpo do drawer/modal em `bg-panel` (por exemplo uma seção própria com `bg-panel` sem borda), ela agora sobe um nível e precisa de borda.

**Abas-pasta (sem mudança de API).** O `folder_tabs/1` muda de visual (contador redondo, anel de foco só no teclado, sem sombra nem contorno) e as cores das abas passam a ser calculadas na própria aba a partir de `--lu-bg-panel` e `--lu-ink`: a 1ª inativa `color-mix(in oklab, var(--lu-bg-panel), var(--lu-ink) 4%)` e da 2ª em diante translúcida (`ink` 5% sobre transparente, o fundo aparece). Se o app sobrescrevia `--lu-tab-1`, `--lu-tab-2` ou `--lu-tab-hov` para mudar as abas, isso não vale mais: sobrescreva `--lu-bg-panel` (num container, os tons acompanham o painel) ou `--lu-ink`. Telas que dependiam do pixel exato da aba podem mudar.

## 0.15.0

**Requisitos:** os mesmos da 0.14.0.

**Nada quebra na API.** A versão muda cores e foco para passar contraste AA:

- **`muted` e `subtle` (paleta Aurora):** `muted` fica mais escuro (texto, 4,5:1 ou mais) e `subtle` passa a ser só para o que não é texto. Se o app usa `text-subtle` em texto legível, troque por `text-muted`.
- **Foco:** os controles do kit usam um anel sólido de 2px com 2px de folga (`focus-visible:shadow-focus-control`) e os campos, borda e anel com halo (`shadow-focus-field`). Em componentes seus, use esses utilitários para ficar igual.
- **Contadores e fundos de alerta:** use `bg-neg-count text-on-neg-count` no lugar de `bg-neg text-white` (no escuro o branco sobre o rosa ficava em 2,1:1).
- **Placeholder:** usa `muted`; se você baixava a opacidade do placeholder, tire.
- **Tamanhos:** painéis de menu com 6px de padding e botão `xl` com raio 16; telas que dependiam do pixel exato podem mover 1px.

## 0.14.0

**Requisitos:** os mesmos da 0.13.0.

**Nada quebra.** A versão acrescenta o `format="aurora"` do `sidebar/1` e os gráficos de operação; os outros formatos do sidebar e o `kpi_card` sem os slots novos renderizam igual.

**Para usar o sidebar recolhível:**

- Ponha `<.sidebar_script />` no `<head>`, ao lado do `theme_script`: ele aplica o estado recolhido antes do primeiro paint, sem piscar.
- Use um só `sidebar format="aurora"` por página: o estado recolhido fica no `<html>` (`data-collapsed`) e vale para todos.
- No `<.shell layout="aurora">`, ponha o sidebar no slot `:rail`; o painel acompanha a largura.
- `active_link` não vale para esse formato (levanta, como no `rail`); use `current`.

**Para usar os gráficos de operação:**

- `<.ring_month>` precisa de navegador com `:has()` para a interação de hover (o desenho funciona sem). Passe `month` (uma `Date`) para as datas saírem localizadas ("seg, 9 nov").
- Para ligar a lista de origens ao anel, dê ao `breakdown_list` o `ring` com o id do `ring_month` e a cada linha a `series` correspondente.
- As cores de série são os tokens novos `series-1` a `series-5` (`color: "c1".."c5"` nos componentes).

**O que você pode apagar:** um rail com submenu ou um menu recolhível feitos no app; KPIs com mini gráficos e listas de variação feitos à mão (`kpi_card` com `:viz` e `:legend`, `tick_strip`, `target_sparkline`, `segment_bar`, `countdown_bar`, `breakdown_list`, `rank_list`).

## 0.13.0

**Requisitos:** os mesmos da 0.12.1 (Elixir `~> 1.20`, `phoenix_live_view` 1.2.13 ou mais novo).

**Visual novo (direção Aurora):** a paleta padrão, os raios e a pele dos componentes mudam. Para manter o visual da 0.12, ponha `data-palette="classic"` no `<html>` (as cores e sombras ficam iguais às de antes; os raios novos valem para todas as paletas). Confira as suas telas nos dois temas.

**O que você pode precisar mudar:**

- **`data-palette="ledger"`:** passa a ser a Aurora. Quem fixava `ledger` para ter o visual antigo troca por `classic`.
- **Contraste:** na Aurora, `subtle` (placeholder) e `muted` no claro ficam abaixo de 4,5:1, e o anel de foco é translúcido. Se o app precisa de AA estrito, use `classic`.
- **Fundo da aplicação:** a sidebar padrão não pinta mais fundo próprio. Ponha `bg-app` no `<body>` (ou use `<.shell layout="aurora">`, que já põe) para ver o gradiente atrás dela.
- **KpiCard:** o ícone é neutro por padrão. Para o fundo verde anterior, `icon_tone="acc"`.
- **`navbar_bell`:** o ponto é `pos` por padrão; passe `tone="neg"` se quiser o vermelho de antes.
- **Botões:** o neutro sólido é ameixa (`inverse`) e o outline neutro é o secundário. Classes de cor sobrescritas no app para imitar isso podem sair.
- **Campos:** 40px de altura no tamanho padrão (antes 36). Layouts que alinhavam campos a botões de 36px podem precisar de `size="sm"`.
- **`page_trail`:** o padrão continua sendo a barra (`variant="inline"`, igual a `"default"`). Para o botão Atalhos com menu, `variant="menu"` dentro do `:end` do `navbar`, antes do `navbar_cluster`.
- **Id padrão dos campos (#118):** `name="user[role]"` gera `id="user-role"`. Seletores, `phx-hook`s e testes que usavam o id antigo (`user[role]`, `user-role-`, `lu-pw-user-role`) precisam mudar. Pickers, `number_input`, `range`, `color_picker`, `signature_pad` e `rating` interativo sem `id` nem `name` levantam erro.
- **`keep-*` (#123):** apague os atributos `keep-*` do seu markup e o `dom: {onBeforeElUpdated: DOM.onBeforeElUpdated}` do `LiveSocket` (continua exportado, sem efeito).
- **`%JS{}` em `on_*` que só aceita nome de evento (#119):** passe o nome do evento (string); `%JS{}` levanta `ArgumentError`.
- **Diálogos com `<:header>` (#114):** o contêiner do header recebe `id="<id>-title"`; remova um id igual que você já tivesse ali.

**O que você pode apagar:**

- Rails e abas feitos no app: `<.rail>` (com prévia), `<.folder_tabs>` e `<.shell layout="aurora">` cobrem o desenho da Aurora.
- Botão de tela cheia próprio: `<.navbar_fullscreen />`.
- Ordenação de tabela com `phx-click` + `push_patch`: use `sort_patch` (#103). Marcação de item ativo do menu pelo servidor num LiveView sticky: use o hook `LedgerUI.ActiveLink` (#105).

## 0.12.1

**Requisitos novos (pisos de versão):**

- Elixir `~> 1.20` (antes `~> 1.16`).
- `phoenix_live_view` 1.2.13 ou mais novo (antes `~> 1.1`). A serialização de `%JS{}` exige a 1.2, e os ganhos de diff da 0.12 só se sustentam a partir da 1.2.13. Se o seu `mix.lock` tem uma 1.2 mais antiga, rode `mix deps.update phoenix_live_view`.

**O que você pode apagar ou mudar:**

- Em `<.table>`, `<.card_table>` e `<.data_table>`, o corpo de `<:col>`/`<:action>`/`<:expand>`/`<:detail>`/`<:edit>` que lê um assign do pai (`{@moeda}`) volta a atualizar quando esse assign muda (regressão da 0.12.0, #90). Um contorno seu que repassava o valor por dentro de cada linha só para forçar a atualização pode sair.
- Os slots `dropdown_item <:icon>`, `sidebar`/`shell <:mobile_drawer>`, `sidebar <:view>`, `calendar <:event>` e o `name` de `tabs <:panel>` também voltam a refletir assigns do pai (#91): o mesmo vale para contornos que forçavam o redesenho.
- `theme_script` escapa `</script>` nos valores de `theme` e `default` (#133): se você sanitizava esses valores só por isso, a checagem do kit não substitui a validação do que vem do usuário, mas o contorno do `</script>` pode sair.

## 0.12.0

**Requisitos:** os mesmos da 0.12.1 (a 0.12.0 declarava uma faixa mais larga que não funcionava de fato).

**O que você pode apagar ou mudar:**

- **`{assigns}` e `{@rest}` repassados a componentes do kit em wrappers seus:** apague. Dentro de um wrapper HEEx, `<.badge {@rest}>` desliga o rastreamento do LiveView e o kit reenvia tudo a cada chamada (um `card_table` de 25 linhas passa de ~1 KB para ~81 KB por clique de seleção). Delegue por função (seção "Embrulhando um componente" do README).
- **`:key` nas suas listas:** `<.table_row :for={r <- @rows} :key={r.id}>`, `row_id` em `<.table rows>`; sem eles a lista é rastreada por posição.
- **`websocket: [compress: true]`** no endpoint: se você ainda não ligou, os diffs comprimem de 30 a 70 vezes.
- **`command_palette defer_items`:** acrescente em toda paleta; as linhas deixam de ir no HTML a cada montagem (40 itens: 54 KB para 10 KB).
- **`<.tip>` dentro de `<.tip_host>`:** troque os `<.tooltip>` só de texto; cada dica custa ~108 B em vez de ~1,6 KB.
- **JS:** troque `import {Hooks, DOM} from "ledger_ui"` por `import {Hooks, DOM, lazyHook} from "ledger_ui/core"` e registre os hooks pesados (`chart`, `date_picker`, `text_editor`...) um a um ou com `lazyHook`. O import antigo continua funcionando.
- **Cromo persistente:** shell, sidebar, toaster e paleta num LiveView `sticky` (README, seção Performance). Só vale dentro de uma única `live_session`.
- **Componentes seus que derivam valores no corpo** (`assign(:cls, ...)`): chame uma função pura no template (`class={[cls(@variant), @class]}`) ou use `LedgerUI.Helpers.settle/3`; um `assign/3` solto reenvia o valor a cada chamada (`CONVENTIONS.md`, "Derived values: two forms").

## 0.11.0

**Requisitos:** `phoenix_live_view ~> 1.1` na época; veja os pisos da 0.12.1.

**O que você pode apagar ou mudar:**

- **Wrappers de campo só para traduzir erro:** apague o módulo e as entradas em `use LedgerUI, except: [...]`. Configure uma vez:

  ```elixir
  config :ledger_ui, :error_translator, {MyAppWeb.Gettext, :translate_error}
  ```

  A função recebe `{msg, opts}`, como o `translate_error/1` do Phoenix. Vale para `input`, `select`, `autocomplete`, `date_picker`, `checkbox`, `switch`, `textarea`, `number_input`, `radio_group`, `pillbox`, `segmented` e os demais com `field`.
- **`locale="pt_BR"` repetido:** apague os attrs e use `config :ledger_ui, :locale, "pt_BR"`.
- **Rótulos iguais aos do kit:** `no_results="Nenhum resultado."`, `remove_label="Remover"`, `close_label="Fechar"`, `clear_label="Limpar"` e os rótulos da paleta de comandos. O kit traduz esses textos pelo locale; passe o attr só quando o texto for diferente do do kit.
- **`<:cell class="whitespace-normal!">`:** troque por `wrap="auto"` no slot `:cell` (e em `table_cell`, `table_detail_row`, `table_empty`). `padded={false}` tira o padding da célula.
- **Paginação própria:** `shape="compact"`, `summary="%{shown} de %{total}"`, `page_sizes`, `page_size_at` e `patch` cobrem a compacta, a numerada e o seletor de tamanho de página. Os números do resumo agora usam o milhar do locale, e com `id` o form e o select do seletor ganham ids `<id>-size-form` e `<id>-page-size`: confira testes que dependiam dos ids antigos.
- **Tabela plana por seletor (`[&_th]:...`):** use `variant="flat"` e as variáveis `--tpx` e `--th-py`.
- **`color-scheme` e `body`:** o kit define `color-scheme` por modo; remova o seu. Se não quiser que o kit pinte o `body`, use `<body data-lu-base="off">`.
- **Card de KPI refeito no app:** `<:label_extra>`, `value_tone`, `footer_layout`, `spark_variant` e `arrow` cobrem as variações.
