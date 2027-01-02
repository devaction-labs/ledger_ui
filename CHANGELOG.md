# Changelog

## 0.50.0 — 2027-01-02

### Novidades

- **`drawer` e `sheet` · `<:subheader>` (#392):** uma área fixa entre o cabeçalho e o corpo (abas de um cadastro, um filtro). Não rola, tem o recuo lateral do corpo do layout e aceita `class`; com ela o drawer vira sheet, também o `bottom` e o `layout="page"`. Com `header_rule`, a linha passa a ficar embaixo da área fixa (abas `line` ali usam `divider={false}`); sem `header_rule`, sem linha.
- **`drawer`, `sheet` e `sheet_header` · `description_short` (#392):** a descrição para telas abaixo de 640px. Com `description` e `description_short`, o `<p data-part="drawer-description">` tem dois `<span>` (`sm:hidden` e `max-sm:hidden`). Sem ele, o HTML é o de antes.
- **`tabs` · `covers` (#393):** uma aba que representa outra que o app esconde por CSS (`covers="b"` ou uma lista de nomes, `data-lu-covers`, também em abas `patch`/`navigate`/`href`). Quando a aba escolhida está escondida (`display: none`) e uma visível a cobre, a que cobre aparece marcada (`data-state="on"`, `aria-selected` ou `aria-current="page"`, `tabindex="0"`); a escolha continua sendo a escondida, e voltando a tela baixa ela é marcada de novo. Os painéis do grupo aparecem juntos e as setas, Home e End pulam abas escondidas. O hook reavalia ao redimensionar a janela ou a lista. Sem `covers`, nada muda.
- **`date_picker`, `time_picker` e `datetime_picker` · `label_hint` e `hint_align` (#395):** a dica ao lado do rótulo ("opcional"), igual à do `input`: à direita (`end`, padrão) ou logo depois do rótulo (`inline`).
- **`select`, `autocomplete` e `pillbox` · asterisco de `required` (#394):** com `label` e `required`, o rótulo ganha o `*` vermelho, como o `input`. No `select` customizado o `required` deixa de sair solto na `<div>` e o `role="combobox"` ganha `aria-required="true"`; o nativo, o `autocomplete` e o `pillbox` mantêm o `required` onde já saía. Sem `label`, sem asterisco.

### Correções

- **`tabs` e `segmented` · contagem longa (#398):** a pílula de `count` tem respiro lateral com números como "210.788" e continua redonda com um dígito.
- **`drawer` e `sheet` · `placement="bottom"`:** o corpo mais alto que o painel agora rola, com o cabeçalho e o rodapé parados; antes o conteúdo passava do painel.
- **`card` · `<:actions>` com `switch` ou `segmented` (#391):** no card composto (com `body`), as margens de `card-actions` supunham a altura de um botão: um `switch` ou um `segmented` passava da margem direita e ficava acima da linha do título. Agora a área tem a altura da linha do título, centralizada, e o recuo para fora (`margin-inline`) só vale quando o controle da ponta é um botão do kit. Em `size="canvas"` também. O cabeçalho com botão não muda.

## 0.49.0 — 2027-01-01

### Novidades

- **`card` · `body="inset_panel"` e `body="flush_panel"`:** o corpo num painel próprio. `inset_panel` deixa uma folga fina até a borda do card, com canto concêntrico; `flush_panel` leva o painel até as laterais. Em `soft`, `muted` e `filled` o painel fica elevado; em `default` e `flat`, afundado; em `outline`, com uma tinta leve. Com o slot `<:bleed>`, a imagem é o painel: mesma folga e canto próprio. `inset` e `flush` não mudam.
- **`drawer` e `sheet` · `initial_focus`:** escolhe onde o foco começa ao abrir: `"title"`, `"close"`, `"panel"` ou um seletor de dentro do painel (`"#observacao"`) (#385).
- **`empty_state` · `text_width`:** largura do texto, `sm` (320px), `md` (480px), `lg` (640px) ou `full`. Sem ele, nada muda (#386).

### Correções

- **`drawer` e `sheet` · foco inicial seguro:** ao abrir, o foco não cai mais num botão, como uma ação do cabeçalho, em que um Enter executaria a ação. Vai para o elemento com `autofocus`, senão para o primeiro campo, senão para o painel. Em `layout="page"`, vai direto para o painel. Um drawer simples (um menu) continua começando no primeiro link (#385).
- **`drawer` e `sheet` · ação do cabeçalho em tela estreita:** o texto do botão não passa mais por cima do ×; o título quebra em linhas.
- **`autocomplete` · erro:** o campo com `errors` agora tem `aria-invalid="true"`, como os outros.
- **`drawer`, `sheet` e `modal` · entrada suave:** um painel que o servidor coloca já aberto na tela (`:if={@pedido} open`) surgia de uma vez, só o fechamento tinha animação. Agora ele entra animado. No carregamento da página, continua já no lugar. O drawer também desliza de forma mais gradual: antes fazia dois terços do caminho nos primeiros 65ms.
- **`filter_chip` · `autocomplete` e `date_picker`:** seguem a regra dos outros controles: sem moldura própria, com 30px de altura, alinhados ao rótulo e sem passar da largura do chip (#383).

## 0.48.1 — 2027-01-01

### Correções

- **`split_card` · cartão estreito:** com menos de uns 320px de largura, o nome da faixa sumia e o percentual passava da borda. Agora o valor e o percentual descem para uma segunda linha.
- **`count_card` · cartão estreito:** o botão desce para baixo do título, em vez de espremê-lo e quebrar as palavras no meio.

## 0.48.0 — 2027-01-01

### Novidades

- **`top_card`, `count_card`, `split_card` e `total_chart` (novos):** os cartões do topo de um quadro, no visual do canvas de design. `top_card` é a moldura (título, etiqueta, valor grande, selo de status, legenda e um espaço à direita do cabeçalho); os outros três a usam. `count_card` mostra uma contagem e as linhas que a formam, cada uma com um botão, e um texto com um "ok" quando não há nada. `split_card` divide um valor em faixas numa barra lisa: cada faixa é um botão que escolhe a faixa (as outras esmaecem), com o percentual em uma casa decimal no formato do idioma. `total_chart` mostra o valor e as colunas de cada período; o valor da coluna aparece ao passar o mouse ou focar. Os quatro aceitam `size` (`lg`, o padrão, ou `md`, o compacto do canvas), `heading`, `loading` (esqueleto com `aria-busy`) e funcionam com número ou `Decimal` (#377).
- **`drawer` · `footer_align="actions"` e `sheet_footer` · `align="actions"`:** o rodapé de uma decisão. Os botões ficam todos com 40px de altura e canto de 10px, sempre em uma linha (encolhem, com reticências se o texto estiver num `<span>`), e o botão com `data-role="danger"` vai para a esquerda, escrito como texto. Vale também em `layout="page"`. O padrão não muda (#377).

## 0.47.0 — 2027-01-01

### Novidades

- **`autocomplete` · `option_wrap`:** o nome longo de cada opção quebra em mais linhas, como em `select` e `pillbox`. O padrão continua em uma linha (#367).
- **Cores `mark-pos`, `mark-warn` e `mark-neg`:** a cor de status das marcas dos mini gráficos (barras, traços, pontos), com os utilitários `bg-`, `stroke-` e `fill-`.

### Correções

- **`segment_bar`, `tick_strip`, `countdown_bar`, `target_sparkline` e legenda do `kpi_card` · cores de status:** `pos`, `warn` e `neg` usavam as cores de série dos gráficos. Fora da paleta `ledger`, não eram cores de status: na padrão saíam azul, roxo e âmbar. Agora são verde, âmbar e vermelho em todas as paletas; a `ledger` não muda. Quem usava o tom pela cor antiga deve passar `c1`, `c3` ou `c4`.
- **`autocomplete` · nome longo:** uma opção maior que a lista quebrava dentro de uma linha de 34px e cobria a seguinte. Agora termina em reticências, como em `select`.
- **`map_tracker` · `vehicle:` sem `kind`:** um marcador com `vehicle:`, `route` e `progress` mas sem `kind: "vehicle"` virava uma parada sem posição e derrubava o mapa. Agora `vehicle:` basta; com outro `kind` e sem `at`, o erro aparece no servidor.

## 0.46.0 — 2027-01-01

### Novidades

- **`map_tracker` · pinos:** `kind: "pin"` é o pino em gota, com `icon` e `tone`; o card do selecionado abre acima dele.
- **`map_tracker` · mapa de ruas:** `basemap="streets"` usa o OpenStreetMap (prédios, nomes de rua, zoom até 19), escurecido por filtro no tema escuro. O padrão segue o cinza da Esri. O servidor do OpenStreetMap não dá garantia de serviço: em produto com tráfego, aponte `tiles` para um provedor contratado.
- **`map_tracker` · áreas:** `areas` desenha círculos por raio em metros, `solid` ou `dashed`, e o mapa os enquadra.
- **`map_tracker` · lista ligada ao mapa:** `focus_zoom` voa até o marcador que passa a `selected`, `on_close` põe o botão de fechar no card (Esc também fecha, no mapa ou na lista) e `fit_map/2` enquadra tudo de novo. `scroll_zoom={false}` deixa a roda do mouse para a página.
- **`map_places` e `map_legend` (novos):** a lista de locais que divide o `selected` com o mapa, e a legenda dos pinos e das áreas.
- **`icon` · `store` e `warehouse`:** dois ícones novos do Hugeicons.

### Correções

- **`map_tracker` · card com `:if`:** um `<:popover :if={@selected}>`, como na documentação, não aparecia quando o mapa abria sem seleção. Agora aparece.
- **`map_tracker` · um ponto só:** sem `zoom`, um mapa com um único ponto abria no zoom máximo do provedor. Agora abre no 16.

## 0.45.0 — 2027-01-01

Sem os atributos novos nada muda: as peças abaixo são todas opcionais.

### Novidades

- **Gradiente da marca (`--lu-fill-brand`, `--lu-on-fill-brand`):** do tom escuro do kit até o `accent`, no claro e no escuro. A luminosidade da ponta colorida é limitada, então o texto passa de 4,5:1 com qualquer `accent`. Trocar o `--color-accent` recolore tudo; para outro gradiente, redefina `--lu-fill-brand-from` e `--lu-fill-brand-to` (ou o token inteiro) em `:root, [data-theme], [data-palette]` no CSS do app. Utilitários `bg-fill-brand`, `bg-fill-brand-y`, `text-on-fill-brand` e `ring-fill-brand`. Entra em `button variant="brand"`, `segmented selected_style="brand"` (o deslize continua) e `sidebar active_style="brand"` (#358).
- **`progress`, `progress_stack` e `segment_bar` · hachura, marcador e trilha:** `pattern="hatched"` põe listras paradas sobre qualquer cor, `marker` desenha o traço claro na ponta e `track="framed"` dá borda e respiro à trilha. A cor nova é a `brand`, o gradiente (#359).
- **`bar_chart` · colunas em cápsula:** `shape="capsule"`, `pattern="hatched"`, `marker`, `highlight_tone`, `rest_tone`, `highlight_wide` e `reference={%{value: 34, label: "Média"}}`, a linha tracejada na escala das colunas (uma ou várias). Tons novos: `brand` e `ghost` (#360).
- **`line_chart` · eixo à direita, mês em destaque e linha em gradiente:** `axis_side="end"`, `x_focus="box"` (a caixa em volta do rótulo do ponto; um dia sem rótulo marca o mês dele) e `stroke: "brand"` na série (#361).
- **`sidebar` · grupos em cartões:** `group_style="card"` nos formatos `sections`, `tree`, `nested` e `aurora`, com a linha vertical e a marca ao lado do item ativo. O slot `:brand_card` é o cartão da marca no topo (nome, etiqueta e um valor), `badge_tone` (`pos`, `warn`, `neg`, `neutral`) faz etiqueta do contador ou do texto do `badge`, e `item_size="lg"` são itens de 40px. Recolher, teclado, `persist_groups`, `active_link` e o menu do celular seguem iguais (#362).
- **`button` · ícone em círculo:** `trailing_style="circle"` e `leading_style="circle"`, com `circle_tone` (`auto`, `brand`, `white`) e `justify="between"`, em todas as variantes (#363).
- **`kpi_strip` · variação em etiqueta:** `delta_position="label"` leva a variação para a linha do nome, `delta_style="pill"` a desenha como etiqueta (com seta só quando o item tem `:trend`), `delta_tone` ganha `warn` e `neutral`, e `surface="sunken"` é a faixa que fica dentro de um cartão (#364).

### Correções

- **`line_chart` · rótulos vazios no eixo X:** uma lista como `["jul", "", "", "ago"]` perdia rótulos em telas estreitas, porque os vazios também ocupavam espaço. Agora só os que têm texto contam.
- **`bar_chart` · curva do `overlay`:** ela ficava espremida à esquerda, com a largura igual à altura do gráfico, e podia passar da borda no celular. Agora vai do meio da primeira coluna ao meio da última.

## 0.44.0 — 2026-12-31

### Novidades

- **`vehicle` (novo):** o veículo desenhado pelo tipo (`semi`, `truck`, `van`, `pickup`, `car`, `motorcycle`, `bus`), de perfil ou visto de cima (`view="top"`), com a carroceria na cor do `tone`. SVG no servidor, sem imagem e sem hook.
- **`vehicle_load` (novo):** a carreta ou o caminhão com as baias de carga dentro do baú. A grade sai dos dados (`bays`, `cols`); cada baia é `filled`, `available` ou `blocked` e, com `on_select`, um botão.
- **`vehicle_card` (novo):** o card de um veículo em viagem, com status, trajeto, desenho e progresso.
- **`map_tracker` · o veículo no sentido da via:** um marcador com `vehicle` é o próprio veículo visto de cima, virado para onde a via vai. Com `route` ele fica sobre a rota e, quando a posição muda (`at` do GPS ou `progress`), anda por ela em vez de pular; a mais de 50 m da rota aparece onde o GPS diz. `heading` define a direção à mão.
- **`map_tracker` · roteirização:** paradas numeradas (`number`, `state`), depósito (`kind: "depot"`), rotas e paradas nas cores `chart-1` a `chart-5`, e `travelled: true`, que esmaece o trecho que falta. Sem os atributos novos nada muda.

### Correções

- **`map_tracker` · primeira carga:** os marcadores ficavam sem nome para leitores de tela e a rota sólida não era desenhada aos poucos ao abrir o mapa, porque o elemento ainda não existia. Agora os dois funcionam.
- **`map_tracker` · `target={@myself}`:** o clique num marcador dentro de um LiveComponent não chegava ao componente. Agora chega.
- **`map_tracker` · atribuição no escuro:** a faixa com o crédito do mapa ficava branca no tema escuro, porque o CSS do Leaflet vencia o do kit. Agora segue o tema.

## 0.43.2 — 2026-12-31

### Correções

- **`flow` · linha atrás do cartão arrastado:** ao arrastar um cartão por cima da linha que liga outros dois, ela agora se ajusta durante o arraste, e não só ao soltar. O mesmo vale quando o cartão sai do caminho: a linha volta inteira na hora.

## 0.43.1 — 2026-12-31

### Correções

- **`flow` · linha solta embaixo do nó:** o servidor reserva 200px por nó, e um cartão mais baixo deixava um vão entre ele e a conexão, porque o hook desenhava só os últimos 72px. Agora a linha sai do cartão e faz a curva no mesmo lugar de antes. Quando outro cartão está no caminho (conexão que pula linhas), continua só o trecho final. Rótulos e `variant="compact"` não mudam.

## 0.43.0 — 2026-12-28

### Novidades

- **Espanhol embutido (`"es"`):** todo texto padrão dos componentes também existe em espanhol neutro (Espanha e América Latina). `locale="es"` funciona sem configurar nada, e `"es-MX"`, `"es_AR"`, `"es-419"`... valem como `"es"`. Milhar com `.` e decimal com `,` (`1.234,56`), datas `dd/mm/aaaa`, meses e dias em minúscula. Não passou por revisão de uma pessoa nativa.
- **Qualquer idioma pelo Gettext do app:** `config :ledger_ui, :gettext, MyAppWeb.Gettext` faz o kit seguir `Gettext.get_locale/1` e ler o domínio `ledger_ui` do backend (`msgctxt` = chave do texto, `msgid` = o inglês). `mix ledger_ui.gettext` grava `priv/gettext/ledger_ui.pot`; `mix gettext.merge priv/gettext --locale fr` cria o `.po`. O `.po` também troca palavras de `en`, `pt_BR` e `es`. `msgstr` vazio cai no texto do kit; um `.po` parcial que deixa o decimal e o milhar com o mesmo caractere usa o par do idioma embutido, para o número nunca ser lido errado. Sem a config nada muda (o `gettext` é dependência opcional). Detalhes e cuidados em "Idioma / Locale" do README e em `LedgerUI.I18n`.
- **Separadores e formatos de data são entradas de idioma:** `format.decimal_sep`, `format.thousands_sep`, `date.display_format`, `datetime.display_format`, `datetime.h24` e `ring_month.date` deixam de ser `if pt_BR` espalhados (`number_input`, `pagination`, `calendar`, `chart`, `ring_month`, `datetime_picker`, `ai`, `email`). A saída de `en` e `pt_BR` é a mesma de antes.
- **Primeira carga mais leve em `table` e `card_table`:** uma tabela sem seleção, edição, painel, expansão, `row_groups`, layout de cartão, `row_peek`, `:action`, estilo de coluna (`width`, `style`) nem `copy` desenha cada linha direto (`<tr>` + um `<td class>` por coluna), sem o componente de células aninhado. O HTML é o mesmo; o primeiro render de 500 linhas simples passa de 284.311 B para 176.710 B no JSON do diff. Quem usa qualquer um desses recursos continua com a linha completa.
- **`card_table` e `kpi_card` com `:back` · patch menor:** nova `meta`, `toolbar`, `foot` ou `description` de um `card_table` mandam só o próprio texto (de ~845 B para ~50 B), porque cada valor derivado agora acompanha só os atributos de que depende. No `kpi_card` com `:back`, um novo valor sai de 2.092 B para 158 B: o verso (título, fonte, dica, classes) não é reenviado. Isso vale com o atributo `locale`; sem ele o título e a dica do verso, que seguem o idioma do processo, vão junto a cada patch (cerca de 60 B a mais), para nunca ficarem no idioma antigo.

### Correções

- **`datetime_picker` · `time_24hr={false}` explícito vale em `pt_BR` e `es`:** antes o idioma vencia e a lista de horários seguia em 24 h mesmo com `time_24hr={false}`. Agora, com `time_format="auto"` (o padrão), o `false` explícito dá 12 h em qualquer idioma, e sem o atributo o idioma continua decidindo. `time_format="12"` ou `"24"` continua valendo mais que `time_24hr`.
- **`number_input` · só um separador informado:** com `decimal_separator=","` em `en`, por exemplo, o milhar também era vírgula, e o campo lia `1,234,5` errado. O separador que não foi informado agora é sempre diferente do informado.
- **`datetime_picker` com `split` ou `mode="range"` · a data não mostra mais a hora:** com o formato `d/m/Y H:i` (`pt_BR`, `es`), que não tem vírgula, o campo de data e a linha de cada dia do período passavam a mostrar `05/03/2026 14:30` depois de uma escolha. Agora mostram só a data, qualquer que seja o formato.
- **Hooks `count_up`, `filter_menu` e `clock` com outros idiomas:** `count_up` agrupa o milhar sempre (`useGrouping: "always"`), como o servidor, porque o `Intl` de `es` não separa números de 4 dígitos, e escreve os separadores do servidor (`data-dec`, `data-thou`) quando um `.po` os mudou; `filter_menu` escreve a data pelo `date.display_format` traduzido (`data-lu-date-format`) ou, sem ele, pelo `Intl` do idioma quando não é `pt_BR`, e não transforma mais anos abaixo de 100 em 19xx; `clock` troca `_` por `-` na tag do idioma.
- **`card_table` · trocar `size` em tempo de execução deixava o cabeçalho da tabela velho:** de `md` para `canvas` (ou o contrário), e também ao mudar `head`, o cabeçalho de dentro do cartão não era refeito, porque `size` e `head` estavam na lista do que "só vale para o cartão". Agora chegam à tabela. O mesmo teste cobre `title`, `top`, `actions` e `foot` no `variant="flat"`: esses já estavam certos.

## 0.42.10 — 2026-12-27

### Correções

- **shell `midone` · moldura no escuro com `data-theme="dark"` no próprio shell:** quando o tema escuro vinha no próprio `<.shell>` (sem `data-palette`), a moldura ficava `#101113` em vez de `#151618`. Agora fica `#151618`. Com o tema num elemento acima, nada muda. Nos dois casos o app ainda pode trocar `--lu-bg-shell` na moldura por `style`.
- **`dark:` com quatro temas alternados:** em escuro>claro>escuro>claro a variante ainda valia como escura, enquanto o `segmented` (hook) já decidia pelo claro. Agora vale o tema mais próximo até quatro níveis.

## 0.42.9 — 2026-12-27

### Novidades

- **impersonation_banner · `variant="tab"`:** o aviso de que um admin está vendo o app como outra pessoa vira uma aba que sai do painel da página, com um contorno âmbar único em volta dos dois, no lugar da faixa colorida. Mostra o avatar (`avatar`, ou as iniciais de `name`), "Vendo como **Nome**" e o botão de voltar. A partir de `xl` a aba sobe sobre a linha do `:topbar`; abaixo disso é uma linha no topo do painel, dentro do mesmo contorno. Fora de um painel é um cartão. Nome comprido é truncado. O padrão continua `variant="strip"`, com o HTML de antes.
- **shell e shell_main · slot `:panel_tab`:** o lugar da aba. No `aurora` (e no `shell_main`) ela não ocupa altura quando há `:topbar`; sem ele, e no `floating`, a página abre 36px. Com `:tabs` ou `:tabs_end`, e nos outros layouts, vira um cartão. No `shell_main`, o `<main>` fica sem `contain` enquanto o slot é usado. Num painel próprio do app, use `data-panel-tab="dock"` com `relative`, borda de 1px e sem `overflow-hidden`. Sem o slot, o HTML não muda.

### Correções

- **`dark:` respeita o tema mais próximo:** a variante `dark` casava também dentro de uma região `data-theme="light"` aninhada em página escura (os slots `:panel` e `:quote` do `auth_split`): os tokens voltavam ao claro, mas as classes `dark:` seguiam ativas (item ativo do menu em `bg-selected`, escolhido do `segmented` em `bg-ink/8`). Agora vale o tema mais próximo (claro dentro de escuro é claro; escuro>claro>escuro é escuro), com especificidade zero. A superfície que desliza do `segmented` (hook) decide pelo `data-theme` mais próximo também.
- **shell `midone` · a moldura no escuro sem paleta volta a `#151618`:** na 0.42.8 o `bg-shell` escuro passou a `#101113`, igual à página, e a moldura do `midone` se confundia com ela (o changelog dizia que o `midone` não mudava). No escuro e sem `data-palette` (na moldura ou acima), a moldura redefine `--lu-bg-shell` com o valor da 0.42.7, e a aba do menu acompanha. Os outros layouts e as paletas não mudam.
- **`assets/css/ledger_ui.css` de novo igual ao gerado:** estava fora de sincronia desde a 0.42.8 (milésimos de oklch).

## 0.42.8 — 2026-12-27

### Correções

- **shell · a página volta a ficar acima do fundo no escuro:** o painel da página, o `:status` e o `:aside` usam `bg-panel` no tema escuro (`#161718`; era `bg-page`, `#101113`), e o `bg-shell` escuro da paleta padrão passa de `#151618` para `#101113`. Antes a página era mais escura que o menu em volta. O `bg-shell` (e o `bg-app`, que o segue) é o mesmo token em todos os layouts, então o painel da página do `aurora` (e do `shell_main`) também usa `bg-panel` no escuro, assim como a página e a barra de cima fixa dos layouts com menu lateral ou horizontal (`sidebar`, `rail`, `sideblock`, `minimal`, `horizontal`). Com `surface="page"` o fundo continua igual à página. Dentro dessas páginas o `sticky` acompanha a cor. O `midone` não muda. No claro nada muda.
- **Item ativo do menu e `segmented` no escuro:** o item ativo do `sidebar_nav_link` (e dos outros links de menu que usam o mesmo desenho) usa `bg-selected` (`#262729`), e a opção escolhida do `segmented` (e do `radio_group variant="segmented"`) usa `ink` a 8%, mais claro que a trilha `tray` ou `sunken`. Antes os dois usavam `bg-panel`, que sumiria sobre a página nova e já era mais escuro que a trilha do `segmented`. A superfície que desliza acompanha. No claro nada muda.

## 0.42.7 — 2026-12-27

### Correções

- **Painéis que abriam de uma vez:** `date_picker`, `datetime_picker`, `time_picker`, `autocomplete`, `tags_input`, `phone_input`, `filter_menu`, `context_menu`, o menu do usuário do `navbar`, a lista do `+N` do `avatar_group` e os submenus do `dropdown` entram com o mesmo movimento do painel do `select` (120ms, opacidade e escala de 98%, a partir do lado do controle; submenus só com opacidade). Fechar continua imediato e um patch com o painel aberto não repete a entrada.
- **Hover dos controles soltos:** botões de ícone, abas, links e fechar que trocavam de cor de uma vez (`modal`, `drawer`, `alert`, `navbar`, `page_trail`, `breadcrumb`, `text_editor`, `number_input`, `card_table`, `toast`, `notification_center`, `sidebar`, entre outros) usam a transição de 150ms do `button`. Linhas de menu, lista e tabela continuam imediatas.
- **Área de clique de 24px:** `checkbox`, checkbox de `table`, `todo_list`, `chip`, `tag`, `badge`, filtros do `data_table`, limpar de `select` e `autocomplete`, `task_table`, ações do `page_trail` e da `sidebar`, `switch` e o fechar do `alert` aceitam o clique um pouco fora do desenho, que não muda. Na `table` com `grip`, o checkbox fica com a área antiga, para não disputar o ponteiro com a alça.
- **accordion e treeview · abertura:** o conteúdo aberto por um clique entra com um fade curto (180ms, 4px); fechar continua imediato. O chevron do `accordion` e do `collapse` não gira mais sozinho quando a página monta com o item aberto, e o da `treeview` não dá uma volta a mais quando o servidor responde com o ramo aberto.
- **page_trail · foco nos menus:** as linhas dos menus recebiam foco pelo teclado sem nenhum sinal visível; agora mostram o fundo de hover e o anel de foco do kit.
- **Curvas do kit:** as transições de `switch`, `theme_switch`, `progress`, `fab` e `fab_dial`, `toast`, do verso do `kpi_card`, das respostas de `ai` e do cartão solto no `sortable` usam a curva padrão (`cubic-bezier(.2,.8,.2,1)`), e o ponto final do `line_chart` entra sem passar do tamanho. As demonstrações em loop ficam como na prancha. O toast sai em 200ms (eram 250ms).
- **tabs e theme_switch · a seleção desliza:** como no `segmented`, a superfície da opção escolhida (o preenchimento de `boxed`, `pill`, `segmented` e `nav`, a linha de `line` e `classic`, e as variantes `segmented` e `icons` do `theme_switch`) sai de onde estava e desliza até a nova em 220ms. Um clique no meio parte da posição atual, um patch não interrompe o movimento, as abas que são links deslizam quando o patch chega, e com `prefers-reduced-motion` a troca é imediata. Em repouso nada muda no HTML. O movimento agora mora em `lib/slide.js`, usado também pelo `segmented`.
- **carousel · movimento:** um patch do LiveView que alcançava o carrossel (por exemplo, a resposta ao `on_change`) apagava a posição da faixa e ela deslizava de novo desde o primeiro slide; agora a posição fica com o cliente e o movimento em curso continua. Um carrossel que começa em outro slide (`index`) já nasce nele, e os efeitos empilhados não mostram mais os outros slides sumindo ao montar. Ao mudar de largura, o slide volta ao lugar. A faixa e os efeitos usam a curva do kit (`cubic-bezier(.2,.8,.2,1)`, 450ms), a barra de progresso acompanha a faixa, e bullets e miniaturas trocam de estado com transição. Os bullets ganham 24px de altura de toque, sem mudar o desenho, e o anel de foco do kit.
- **pixel_card · primeira aparição:** a matriz de pixels surgia de uma vez no primeiro hover ou foco e só depois passava a aparecer aos poucos; agora aparece aos poucos desde a primeira vez. A seta anima só `translate` e `opacity` (era `transition-all`), com a curva do kit.
- **flow · movimento e foco:** com `prefers-reduced-motion`, a etapa nova e a conexão continuavam animando (são animações do hook, que a regra global do CSS não alcança); agora aparecem prontas. A etapa nova assenta sem passar do ponto (220ms, `cubic-bezier(.2,.8,.2,1)`), a conexão se desenha em 320ms (eram 500ms), e os caminhos de uma condição entram 80ms depois dela, com os rótulos em seguida. O menu "Adicionar etapa" abre a partir do lado do `+` (140ms), o zoom desliza até a nova escala (180ms, e um clique no meio parte da escala que está na tela) e o anel do cartão selecionado entra em 150ms. Os `+` do cartão aparecem ao receber foco pelo teclado (antes o foco caía num botão invisível). Sem attr novo; o quadro em repouso é idêntico.
- **segmented (e `radio_group variant="segmented"`) · a seleção desliza e os vizinhos ficam parados:** o fundo da opção escolhida sai de onde estava e desliza até a nova (220ms, `cubic-bezier(.2,.8,.2,1)`), como na prancha do canvas, em vez de sumir numa e aparecer na outra. Um clique no meio do caminho parte da posição atual, um patch do LiveView não interrompe o movimento, um `value` novo do servidor também desliza e com `prefers-reduced-motion` a troca é imediata. Em repouso não há elemento a mais. A opção escolhida ganha `tracking-[-.0073em]`, que compensa o que o Inter alarga de 400 para 500: escolher uma opção empurrava as outras em até 1,05px, agora em 0,3px no pior caso medido. Sem attr novo; o visual em repouso muda menos de 1,5px na largura.

## 0.42.6 — 2026-12-26

### Novidades

- **kpi_card · verso (`:back`) e `kpi_back_item/1`:** slot opcional com a leitura do número (título, até dois blocos `kpi_back_item` com rótulo e texto de 2 linhas, e um rodapé com `source` e `updated_at`). Com ele o card fica dentro de um `div data-part="kpi-flip"` focável e vira (`rotateY`, 500 ms) ao passar o mouse, ao receber foco pelo teclado e num toque em tela sem mouse (`pointer: coarse`); `Esc` volta e sair do foco desfaz. Tudo com comandos JS (`data-flipped`, `data-front`), sem ida ao servidor. O verso usa uma paleta escura fixa, igual nos dois temas, e tem a mesma altura da frente (`contain: size`); `aria-describedby` aponta para ele, então leitores de tela leem sem virar. Com `prefers-reduced-motion` troca o giro por esmaecer. O `id` e o `class` do card vão para o invólucro. Sem `:back` o HTML não muda. Textos novos: `kpi_card.back_title` e `kpi_card.back_hint`. Limitações: não combine com `on_click` (o toque aciona o clique e não vira o card) nem com `footer_action` ou `on_open` (a frente se esconde ao passar o mouse, junto com esses controles); dê um `id` único a cada card quando dois podem ter o mesmo `label` e `value`. Com `enter`, o movimento de entrada vai para o invólucro, e o sparkline segue `<id>-spark`.

## 0.42.5 — 2026-12-25

### Novidades

- **js · `LedgerUI.JS.insert_at_cursor/1,2` (#309):** comando de cliente, sem servidor e sem attr novo nos campos, que insere um texto na posição do cursor de um `textarea` ou `input` de texto (`phx-click={LedgerUI.JS.insert_at_cursor(to: "#msg", text: "{{cliente.nome}}")}`), útil para clicar numa variável num editor de modelos. É um `JS.dispatch("lu:insert")` tratado por `priv/static/ledger_ui/insert.js` (carregado pelo bundle do kit). O texto substitui a seleção, o cursor fica depois dele, o foco volta ao campo e sai um único `input` (para o `phx-change` e os hooks `Textarea`/`InputMask`). Tipos sem seleção (`email`, `number`) recebem o texto no fim; um campo que nunca foi focado também (o navegador informa cursor 0), enquanto um campo já focado respeita a posição, inclusive 0. `disabled` (inclusive por `<fieldset disabled>`) e `readonly` são ignorados, um `number` ignora o texto que não resultaria em número e `maxlength` não limita. Não entra no `use LedgerUI`: chame pelo nome completo.

### Correções

- **ai_proposal · `wrap="auto"` (#300):** o `td` passa de `[overflow-wrap:anywhere]` para `[overflow-wrap:break-word]`. O `anywhere` entra no cálculo da largura mínima da coluna, então, com um texto longo em "Proposto", a coluna vizinha encolhia demais e partia palavras curtas ("sem produto" virava "sem / produt / o"). Com `break-word` a largura mínima é a da palavra mais longa: palavras curtas ficam inteiras e a tabela não estoura. Uma palavra única mais larga que a coluna (uma URL longa) não é mais partida para caber: a coluna cresce até ela e o contêiner da tabela (`data-part="ai-proposal-table"`, `overflow-auto`) rola na horizontal, sem vazar do cartão. Sem `wrap="auto"` o HTML não muda.
- **filter_chip · chevron do `filter_menu` (#301):** o gatilho do `filter_menu` dentro do `filter_chip` mostrava um quadrado cheio de 16px no lugar do chevron. A classe da máscara (`after:[mask:url(...)]`) estava escrita com aspas duplas escapadas (`\"`) no código-fonte e o Tailwind v4, que lê o `.ex`, não a extraía: a regra não saía no CSS e o `mask-image` ficava `none`. A URL do SVG agora não tem aspas (todo percent-encoded, `%27` no lugar de `'`), a classe é extraída e o chevron volta a aparecer. O HTML muda só nessa classe; o ícone inicial escondido e a contagem a partir de 2 continuam iguais.
- **select · `native` em linha de stream (#302):** reenviar uma linha de stream com `<.select native>` fazia o select voltar para a primeira opção, embora o HTML do servidor trouxesse `selected` na certa. Cada `<option>` passava pelo componente privado `native_option`, que tem uma só tag raiz e por isso vira raiz no diff (`"r":1`): o cliente dá um `data-phx-id` novo a cada uma quando a linha é renderizada de novo, e o morphdom trocava as opções em vez de casar as existentes. `<option>` e `<optgroup>` agora são tags simples no template do `<select>` (as linhas dos grupos vêm pré-calculadas), com `:for`/`:key` para continuar reenviando só as opções alteradas. O HTML final não muda (salvo espaço em branco), nem a ordem de opções soltas e grupos misturados. Um grupo dentro de outro, que o HTML não aceita em `<optgroup>`, sai como o grupo seguinte.
- **icon · `more-h` e `more-v` (#308):** os três pontos eram traços de comprimento zero (`M11.9959 12H12.0049`) com `stroke` 1.75 num viewBox de 24, cerca de 1px por ponto em 16px, e o ⋯ do gatilho do `dropdown`, do `task_table` e de qualquer botão sumia. Agora são três círculos de raio 1 com `fill="currentColor"` (como o `more-horizontal` do Hugeicons), em `priv/icons.json` e no `ledger.js`; o preenchimento evita o furo no centro em tamanhos grandes. Vale para todo componente que usa os ícones. Os outros ícones com pontos não mudam.

### Documentação

- **table · `limit:` com stream (#303):** o moduledoc de `table`, `card_table` e `data_table`, o `doc:` de `row_groups`, o README e o guia `liveview-eficiente` dizem que não se deve usar `limit:` (nem `at:` positivo) no stream de uma tabela com `row_groups` (stream com `:expand`, ou com `details` e painel ou colunas `priority`): o cliente do LiveView aplica o `limit` a todos os filhos do contêiner, e `<thead>`, `<tfoot>` e o `<tbody>` vazio contam como itens, então o cabeçalho e o estado vazio somem ou sobram menos linhas. Sem `row_groups`, a linha `:empty` também conta no `limit`. A alternativa é `at: 0` ou `at: -1` e `stream_delete/3` (ou `stream_delete_by_dom_id/3`) para as linhas antigas. Sem mudança de código.

## 0.42.4 — 2026-12-22

### Novidades

- **select e pillbox · `option_wrap`:** com `option_wrap`, o rótulo longo de cada opção da lista quebra em mais linhas e a linha cresce (no mínimo 34px) em vez de terminar em reticências, o que distingue nomes que começam iguais num campo estreito. O padrão (`false`) mantém uma linha com reticências e o HTML não muda. As classes ficam no painel (`data-part="select-panel"`), não em cada linha, e valem também para as linhas que o hook cria no cliente. Sem efeito no `native`. Não é o `truncate`, que trata do valor escolhido no campo.

### Correções

- **select e pillbox · posição da lista:** com `panel_min_width` (ou um `min-w` em `panel_class`) a lista é mais larga que o campo, mas o hook calculava o `left` com a largura do campo (mínimo de 220px) e, perto da borda direita, a lista saía da janela. O `left` agora usa a largura real do painel (`offsetWidth`), com 8px de margem. O `min-width` de `panel_min_width` passa a `min(<valor>, calc(100vw - 16px))`, então a lista também não passa da janela em telas estreitas; sem o attr, o HTML não muda. O attr ganhou `doc:` em `select` e `pillbox`.

## 0.42.3 — 2026-12-22

### Novidades

- **ai_proposal · `wrap` (#290):** com `layout="table"`, `wrap="auto"` quebra o texto das células (`th` e `td`, nas linhas `from`/`to` e no conteúdo do `<:change>`) em vez de rolar a tabela na horizontal; as células trocam `whitespace-nowrap` por `whitespace-normal` (no `td` também `[overflow-wrap:anywhere]`, que quebra até palavra longa sem espaços). `never` (padrão) mantém uma linha e o HTML não muda. O attr substitui os seletores `[&_td]:break-words [&_td]:whitespace-normal! [&_th]:whitespace-normal!` na `class`, que o `mix ledger_ui.doctor` apontava como `flat_table`.

### Correções

- **date_time_picker · dentro de drawer ou modal (#291):** o clique no campo ou no `[data-trigger]` abre e fecha o painel mesmo quando um ancestral da raiz do hook tem `role="dialog"` (um `<.drawer>`, um modal). O hook ignorava o clique com `!closest("[role=dialog]")`, que sobe além da raiz e achava o diálogo do ancestral, então o painel nunca abria por clique; agora ignora só o clique dentro do próprio painel (`!this.pop().contains(t)`). `date_picker` e `time_picker` não tinham o problema.

## 0.42.2 — 2026-12-21

### Correções

- **toaster · a pilha:** o toast mais novo passa a ser o primeiro filho do stack (o hook faz `prepend`) e fica na frente, inteiro, junto da borda; antes ficava no fim, encolhido e por cima do mais antigo, e com 4 ou mais sumiam justamente os novos. As lâminas de trás não usam mais opacidade (85% e 60%): só aparece uma borda de 10px, sobre fundo sólido (o painel misturado a 6% e 12% de `ink`), com o conteúdo coberto até a pilha abrir. Aberta sob o ponteiro, o mais novo fica junto da borda. A borda é de 10px qualquer que seja a altura do card (só título, com descrição, toast de status): o hook mede cada card (`--lu-h`, `offsetHeight`) e a sobreposição das lâminas é `10px - altura`, não mais um valor fixo. Com `stack={false}` nada disso se aplica.

### Novidades

- **status toast · resultado na bola:** ao terminar, o toast de status não troca a água por um ponto: a mesma bola de 18px fica cheia na cor do resultado (`pos`, `warn`, `neg`), também no `status_toast/1` do servidor. O look `board` mantém o ponto. Classes novas no hook: `ball_ok`, `ball_warn`, `ball_err`.
- **toast · várias mensagens no mesmo toast:** atualizar pelo mesmo `id` troca o texto no lugar, sem mudar a posição na pilha, e a mensagem nova sobe onde estava a anterior (220ms; sem animação com `prefers-reduced-motion`). No toast de status, `steps`/`step` aparecem como `2/4` enquanto trabalha e, sem `value`, a água sobe com a etapa.
- **toast · `group: true`:** o mesmo `id` enviado de novo com `group` conta mais um evento no toast aberto (contador `status-toast-count`, até `99+`) e mostra a última mensagem, em vez de empilhar outro toast.

## 0.42.1 — 2026-12-21

### Correções

- **select / pillbox · rótulos longos na lista:** o rótulo de cada opção fica num `<span data-part="listbox-option-label">` com `min-w-0 flex-1 truncate`. O nome completo aparece no hover só quando o texto está cortado (o hook põe o `title` ao passar o mouse, `scrollWidth > clientWidth`; nada de `title` por linha no HTML), então um rótulo longo ("CENTRO MEDICO SANTA BARBARA LTDA - ME") termina em "…" numa linha só, em vez de quebrar e passar por cima das linhas de baixo (a linha tem 34px fixos). O ícone de check e a contagem à direita não encolhem (`shrink-0`), e o hook lê o rótulo desse span. As opções com `description` e com o slot `:option` não mudam.

## 0.42.0 — 2026-12-20

### Novidades

- **bar_chart · `inner_labels`, `peak_tag`, `overlay` (Fase 11):** `inner_labels` é uma lista com um texto por barra (`nil` = sem rótulo), escrito dentro da barra, centrado na vertical, numa etiqueta 12/600: `bg-panel` com `ink` na barra de destaque, `hatched` ou com tom, e `bg-inverse` com `on-inverse` na barra neutra. A etiqueta só aparece com barra de 28px ou mais (o servidor conhece a altura quando `height` está em `px`, padrão 140px; em outra unidade a etiqueta sempre aparece). `peak_tag` é o texto da etiqueta sobre a barra de destaque (24px, raio 8, `accent` a 18% sobre `panel`, `accent-ink` 12,5/600). `overlay` é uma lista de valores (um por barra, na mesma escala) que desenha uma curva suave (cubic) por cima das barras, em `ink` a 45%, 1,6px, passando pelo meio de cada barra; com `loop` é redesenhada em ciclo (`mo-draw`), sem `loop` entra uma vez como as linhas do `line_chart`; sem animação com `prefers-reduced-motion`. Sem os attrs novos o HTML não muda.
- **bar_list · `label_position="inside"` (Fase 11):** `above` (padrão) continua igual. Em `inside`, a trilha tem 38px e raio 10, a barra é `accent` a 22% sobre `panel`, e o rótulo (13,5/500) e o valor (600, tabular) ficam dentro, nas pontas. A barra cresce da esquerda (`scale-x`, 0,08s de defasagem entre as linhas; sem animação com `motion-reduce`).
- **kpi_card · `:footer_action` (Fase 11):** slot com um controle (`<.select size="xs">`, um botão pequeno) na última linha do card, à direita, sob um divisor `border-line` (`mt-auto`: fica embaixo qualquer que seja a altura). Sem o slot o HTML não muda.
- **card · progress em `variant="solid"` (Fase 11):** um `<.progress>` dentro do card cheio (`color="primary"`) passa a ter a trilha em `on-accent` a 18% e a barra em `on-accent` (o `--c-on` do card, guardado em `--solid-on`). Antes a barra, em accent, sumia sobre o fundo accent. Os outros variants e o `progress/1` fora do card não mudam.
- **data_list · `active` e `:aside` (Fase 11):** `list_row` aceita `active`, a linha selecionada invertida (`bg-inverse`, `text-on-inverse`, textos apagados a 65%, `shadow-md`, `rounded-xl`) com `aria-current="true"`; o slot `:aside` leva o contador (`<b>`, `on-inverse` a 16% na linha ativa) e o rótulo (`<small>`) no fim da linha ("37 pedidos"). Sem eles o HTML não muda.
- **calendar_heat/1 (Fase 11, B1):** componente novo, o mês em grade de 7 colunas ("Frequência de pedidos", prancha 21.2). Cada dia é uma célula de 50px (raio 10, borda `line`) com o número no canto superior direito (600) e a contagem embaixo (`muted`), com avatar de 16px opcional (`avatar: %{name:, src:}`). Os dias com contagem são divididos em `levels` (1 a 5, padrão 3) por quantil e ganham `accent` a 7 / 15 / 26% sobre `panel`; hoje é inverso, o pico (`peak`: `Date`, `:auto` ou `nil`) é `accent` sólido com `on-accent`, e os dias dos meses vizinhos ficam a 40% com borda tracejada. `week_start` (`"mon"` padrão ou `"sun"`), `legend` ("menos → mais"), `unit_label` (o substantivo do `aria-label`, "17 de novembro: 12 pedidos") e `on_select` (evento com `%{"date" => iso}`; com ele as células são botões com `tabindex` móvel e o hook `LedgerUI.Calendar` navega com as setas, Home, End e Enter). `role="grid"` com linhas e `gridcell`, nomes de dias e meses em pt-BR e en. Sem hook novo.
- **map_tracker · novo componente (Fase 11, B2):** `<.map_tracker>` desenha um mapa com rotas, marcadores e o card do item selecionado, para acompanhar veículos, entregas e paradas. Atributos: `id` (obrigatório), `center`, `zoom`, `routes`, `markers`, `selected`, `height` (560), `on_select`, `target`, `tiles`; slots `:overlay` (cabeçalho sobre o mapa), `:popover` (card ancorado ao marcador selecionado, no visual do `popover`) e `:list` (lista sobreposta embaixo, normalmente um `data_list`). O hook `LedgerUI.MapTracker` carrega o Leaflet 1.9.4 de forma preguiçosa (usa `window.L` se o app já o carregou; senão `unpkg.com` com versão fixa e hash SRI, uma vez por página), com tiles gratuitos e sem chave (CARTO `light_all`/`dark_all`, trocados com `data-theme`, atribuição de OpenStreetMap e CARTO sempre visível; `tiles` troca o provedor). Sem JS fica o placeholder `bg-sunken` com a lista visível. Marcadores: `vehicle` (quadrado de 40, raio 11, `accent`, borda `panel` de 3px, ícone `truck`), `stop` (círculo `panel` com aro `accent` de 3px) e `place`. Rotas: sólida `accent` de 4px com pontas arredondadas, desenhada ao montar (`stroke-dashoffset`, sem animação com `prefers-reduced-motion`), e tracejada `accent` a 55% (6 6). Dois `<.button icon size="sm">` de zoom no canto superior esquerdo (o controle do Leaflet fica desligado). Clique no marcador (ou Enter) envia `on_select` com `%{"id" => id}`. Um patch (outro `selected`, novos `markers`/`routes`) atualiza o mesmo mapa, sem recriá-lo, e só `center`/`zoom` alterados movem a vista; sem `center`/`zoom` o mapa enquadra rotas e marcadores. Textos em `en` e `pt_BR` (`map_tracker.*`).
- **map_tracker · rotas no formato das APIs de roteirização:** o kit não chama API nenhuma (sem chave, só UI); cada rota aceita a geometria como a API devolve, com exatamente uma das chaves `points` (`[{lat, lng}]`), `polyline` (Encoded Polyline, `precision: 5` para Google, GraphHopper e OSRM padrão, `6` para Mapbox `polyline6`, Valhalla e OSRM `geometries=polyline6`) ou `geojson` (`LineString` ou `MultiLineString`, em ordem lng,lat). Nenhuma ou mais de uma levanta `ArgumentError`. A decodificação é no servidor, em Elixir puro (`LedgerUI.Components.MapTracker.decode_polyline/2`, testada contra o vetor de referência do Google e em ida e volta nas duas precisões) e o hook recebe sempre pontos normalizados. `label`, `eta` e `distance` por rota só viajam como dados. O moduledoc traz exemplos com Google Routes (`encodedPolyline`) e Mapbox/OSRM (`polyline6`).

### Correções (Fase 11, achados do showcase)

- **map_tracker · tiles padrão da Esri:** a CARTO passou a responder os tiles gratuitos sem chave com uma imagem de marca d'água "API KEY REQUIRED" (etag `wm-*`), então o padrão agora é o "World Light Gray Base" e o "World Dark Gray Base" da Esri (`server.arcgisonline.com/.../Canvas/World_{Light,Dark}_Gray_Base/MapServer/tile/{z}/{y}/{x}`, sem chave, JPEG, rótulos discretos já na própria base, zoom máximo 16, `subdomains: ""`), trocados pelo `data-theme`, com a atribuição "Tiles © Esri — Esri, HERE, Garmin, FAO, NOAA, USGS" sempre visível. Não usamos a camada de rótulos (Reference) separada: a base cinza já traz os nomes. `tiles` continua trocando o provedor e o que faltar mantém o valor da Esri.
- **select · `size="xs"`:** 28px de altura, raio 8, e a raiz é `w-fit` (largura do conteúdo, sem os 260px) para ficar à direita de uma linha flex, como no `:footer_action` do `kpi_card`, sem contêiner. Antes `size="xs"` dava `MatchError` no `FieldBox`. Os outros tamanhos não mudam.
- **kpi_card · `:footer_action` é a última linha:** passa a vir depois da linha do delta (`kpi-footer`), como o select do rodapé do board. Sem o slot o HTML não muda.
- **data_list · `:aside` não encolhe:** o fim da linha é um `flex flex-none`, então o `:title` (que trunca) cede o espaço e o texto não passa por baixo do contador, na linha ativa e na normal.

### Correções

- **bar_chart:** as barras fora do destaque saíam em `bg-chart-5` (vermelho na paleta atual); agora são `bg-line-strong`, como a documentação já dizia.

## 0.41.1 — 2026-12-20

### Correções

- **pagination:** a janela de páginas perdia a vizinha da página atual perto das pontas (#273): com `boundaries=1` e `siblings=1`, a página 4 de 130 dava `1 2 3 [4] … 130`, sem a 5 (e, espelhado, a antepenúltima perdia a vizinha da esquerda). O ramo do começo agora vai até `max(slots - b - 1, page + s)` e o do fim começa em `min(total - (slots - b - 1) + 1, page - s)`: página 4 → `1 2 3 4 5 … 130`, 5 → `1 … 4 5 6 … 130`, 127 → `1 … 126 127 128 129 130`. Também: `boundaries=0` não gera mais faixa decrescente (`4 3` no fim da lista) e uma reticência que esconderia uma única página passa a mostrar o número. Teste de propriedade exaustivo (boundaries 0..2, siblings 0..2, total 1..40 e 130).

## 0.41.0 — 2026-12-20

- **pagination · `shape="outline"` (Grupo 11):** novo shape do paginador sem caixas, da prancha "Pagination · outline". Os números ficam soltos (repouso `ink-2`, hover `bg-hover` + `ink`, foco com anel `accent-500` de 3px a 30% e borda `accent-500`); só a página atual tem contorno de 1px (`ink` a 38%), peso 600 e raio 8. As setas são soltas, sem caixa, em `muted` e apagadas a 45% (`aria-disabled`, sem clique) no começo e no fim; ficam sempre nos lados das páginas. Tamanhos `sm` 28 / `md` 32 (padrão) / `lg` 36, com raio 7 / 8 / 10, fonte 13 / 14 / 15 e espaçamento 2 / 4 / 6. As reticências `···` viram, no hover ou no foco, um salto de 5 páginas (link ou botão para a página -5 ou +5, limitado às pontas; sem `patch`/`navigate`/`href`/`on_change` ficam só texto). `total_entries` escreve à esquerda, em `muted`, o total com o número em `ink` ("Total de **50** itens", chave `pagination.total`); com `summary_label`, a forma "**1–10** de 128 clientes" (`pagination.summary_outline`); um `summary` aceita `**negrito**`. O select de itens por página (`page_sizes`) tem 32 de altura, raio 8 e fica depois das páginas. `arrow_text` e `arrow_frame` não têm efeito nele. `loop` (com `page={0}`) faz até 5 números entre as pontas assumirem o visual de página atual um de cada vez (`@keyframes lu-pgo-on`, ciclo de 7,5s, 1,5s por página, `steps(1)`; nunca a página atual; sem animação com `prefers-reduced-motion`). A keyframe vem de `scripts/tw/tw_theme.py` e o CSS gerado foi regenerado. Os outros shapes não mudam.

## 0.40.1 — 2026-12-19

### Correções

- **table:** table plain dentro de card sem padding volta a alinhar com o card (`--tbl-edge`). Desde a 0.36.0 o `plain` zerava o `padding-left` da primeira coluna e, em `card body_padded={false}`, a tabela encostava na borda. Agora a primeira coluna lê `var(--tbl-edge, 0px)` e a última `var(--tbl-edge, var(--tpx))` (as duas pontas ficam iguais ao padding do card); o corpo sem padding do `card`/`card_body` define `--tbl-edge: var(--card-p, 16px)` e o `bleed` também. Fora de card ou em corpo com padding nada muda. A célula de seleção (checkbox) na primeira coluna passa a ter o recuo do card em vez de ficar colada.

## 0.40.0 — 2026-12-19

- **auth_split · `variant="panel"` e `<.scene name="secure">` (Fase 10):** o `auth_split` ganha a variante `panel`, o card dividido da prancha 16.1 (segunda linha): página `bg-app` com o conteúdo centralizado; faixa `:top` e linha `:page_footer` FORA do card (1040 de largura; marca à esquerda e link de troca à direita; rodapé centralizado); card de 1040 (`max-width: 100%`) em duas colunas `480px | 1fr`, `p-2`, `bg-panel`, borda 1px `line-strong` a 70%, raio 18, `shadow-md`, sem brilho. A arte fica à ESQUERDA, dentro do card (raio 14, `bg-sunken`, `min-h-[560px]`, fundo de pontos de 14px com máscara radial, palco de 400x300 deslocado 8px, `:art_title` h2 22/600, `:art_text` 14 `muted`, `:art_chip` flutuante com `top/left/right/bottom`); o formulário fica à direita (`px-16 py-11`, conteúdo de até 380 centralizado na vertical, `h1` 24/600). Abaixo de 1024px a arte some e o card vira uma coluna; a faixa e o rodapé ficam. `:art` substitui a cena; `src`, `:quote`, `:brand`, `:aside` e `:panel` não valem em `panel`. `card` e `full` não mudam (HTML idêntico, teste de snapshot em `test/fixtures/auth_split_before_panel.html`). Novos slots: `:art_title`, `:art_text`, `:art_chip` e `:lead` (acima do título, na coluna do form: o link "Voltar" ou o ícone de 44px). A página usa `bg-app` (que emite `background:`, então o degradê da paleta ledger aparece) e o chip tem raio de 12px em qualquer paleta. O `password_input` aceita `size="compact"` (38px, como o `input`).
- **illustration · `scene name="secure"`:** cena original de 400x300 (cartão de extrato com saldo mascarado e 3 linhas, escudo em degradê `accent` com cadeado, selo `pos` com check, órbita tracejada a -12° com 2 pontos em `animateMotion` de 6s, bloco "2 etapas" com 6 pontos), só `color-mix` de tokens `--lu-*` (sem hex). O `scene/1` passa a aceitar um viewBox por cena (as outras seguem `0 0 300 500`); o `id` vira o prefixo dos ids do `clipPath` e dos gradientes (`<id>-cc`, `-sc`, `-sh`), únicos por instância. Ciclo de 7s em loop (varredura, cadeado que fecha, selo, dígitos com 0,12s de defasagem, chip), com os `@keyframes lu-scene-secure-{scan,lock,seal,dig,chip}` no CSS gerado (fonte: `ledger_ui_ref/gen/bundle.css`, regenerado com `scripts/tw/tw_theme.py`). Com `prefers-reduced-motion` tudo para no estado final (cadeado fechado, sem a faixa de varredura); os pontos da órbita (SMIL, que o CSS não para) ficam ocultos.

## 0.39.1 — 2026-12-19

- **toast · `status_toast look="board"` (#259):** o `board` tem a superfície do adendo (`bg-panel`, borda 1px `line-strong`, raio 12, `shadow-popover`, 400 de largura), no servidor e no hook, só por tokens. O raio de 15px e a borda translúcida medidos no showcase não vinham do kit: o exemplo medido ("Deploy de nexus_pro concluído", com ação "Ver") é o pill padrão da vitrine antiga (`lu-stoast`), não o `board`. Novo: `state="warn"` no `board` desenha o ponto `warn` (`bg-warn` com halo de 4px `warn-soft`), em vez de cair no `ok`.
- **toast · negrito na descrição (#260):** a `description` aceita `**negrito**` como o título: o hook usa `rich()` no card e no `board`, e o `toast_card`/`status_toast look="board"` do servidor desenham `<b>` (ink, 600); o resto continua escapado.
- **toast · barra de 3px só nos tons (#261):** o `toast_card` e o card do hook só desenham a barra vertical de 3px (`--c`) nos tons (info, success, warning, error, primary...); o tom `neutral` (cujo `--c` é o ink, preto no claro e branco no escuro) fica sem barra e com `ps-3.5` (14px) em vez de `ps-[27px]`. O hook ganha as classes `card_bar` e `card_flat`; `card` não traz mais a barra nem o padding.
- **status_toast · tamanho único 400 × 56:** o `status_toast/1` (e o pill que o toaster desenha no navegador) passa a ter um só tamanho em todo o sistema: 400px de largura (`--lu-toast-w`, antes 380) e 56px de altura fixa (`h-14`, antes `min-h-11`). O texto se adapta à caixa (14px, entrelinha 19px, 2 linhas e depois cortado com o "Ver mais"), nunca a caixa ao texto; só o "Ver mais" aberto (`data-expanded`) deixa a altura crescer (`data-[expanded]:h-auto`). O `toast_card` e o `look="board"` acompanham a largura nova. A exceção de tela estreita passa a valer abaixo de 432px (`max-[432px]:max-w-full` e `@media (max-width: 432px)`). Cores e tokens não mudam (claro e escuro). Mudança visual: quem fixava 380px ao redor de um toast deve usar `var(--lu-toast-w)`. Prevalece sobre o adendo consolidado dos toasts (0.39.0: 380 de largura e `min-h-11`): vale 400 x 56 em todos os toasts; a fonte é `scripts/tw/tokens.json` e `scripts/tw/tw_theme.py` (o CSS gerado é só regenerado), com a exceção de tela estreita abaixo de 432px.

## 0.39.0 — 2026-12-19

- **toasts · adendo consolidado (Fase 9, substitui os adendos A, B, C e D):** o desenho vem da prancha 10.2 · Feedback · toasts. Revoga o anel cônico do adendo A (0.37.0): o `status_toast/1` em execução volta a ser **água**.
  - **Lead de 18px (`status_toast`, e o pill do hook):** `run` é o `<span data-part="status-toast-lead">` (18x18, `relative`, `rounded-full`) com o `<i data-part="status-toast-liquid">` dentro. O aro é o `::after` do lead (`inset-0`, `shadow-[inset_0_0_0_1.5px_var(--stc)]`, `z-1`, nunca sombra do lead); a água é recortada por `clip-path: circle(5.5px at 50% 50%)` (vão uniforme de 2px, nunca `inset-[3px]`). Variáveis: `--stc` = `accent-500`, `--stw` = `accent-500` a 55% sobre `bg-panel`, vazio = `accent-500` a 8%, `--lu-stp` = nível. Sem `percent` o nível sobe sozinho (`lu-st-fill`, 6s; com `prefers-reduced-motion` só param as ondas); com `percent` o nível é o valor (transição de 500ms) e "64%" aparece depois da mensagem (`font-mono` 12, `muted`, `tabular-nums`). `queue` é um círculo de 18px com borda tracejada de 1,5px (`subtle`), sem água e sem animação; `ok`, `err` e `warn` são pontos de 8px com halo de 4px (`warn` é novo em `state`/`status`).
  - **Tempo até fechar = água esvaziando no botão fechar (sem barra):** um toast com timer (`duration` > 0 e não persistente) desenha no botão fechar o aro (`::after`) e a água (`::before`, `lu-drain` na duração do toast e `lu-wave` de 1,6s): nível = tempo restante, cheio ao aparecer e vazio ao fechar. O hover (e o foco, e o "Ver mais" aberto) segura a água e o relógio juntos (`--lu-ps` = `animation-play-state`, que o hook escreve); ao soltar, ela segue de onde parou. Sem timer (erro persistente, processo rodando, `persist_errors`, `duration: 0`, `timer: false`) o X é normal, sem água. O relógio do hook deixou de ser uma linha no rodapé e é uma animação sem efeito visível no próprio toast.
  - **Fechar:** 24px, `rounded-full`, ícone x de 14px (`size-3.5`) em `muted`. **Superfície:** `status_toast` passa a `py-2.5 pr-2.5 pl-3` (antes 8 8 8 12); a descrição do `toast_card` é `ink` a 85% (antes `muted`).
  - **Quebra: `bar: true` e `ring: "spin"` saem.** Saem a opção `bar: true` do `send_toast`/`update_toast` (a linha no lugar do preenchimento; o cartão com `progress` sempre preenche), as classes `bar`/`bar_fill` do hook e a parte `toast-bar`; saem também a opção `ring` e o `variant` (`fill`/`spin`) do `status_toast/1`, que só serviam ao anel cônico (`variant` não é mais um atributo; passá-lo cai no `rest`). `st_spin` sai das classes do hook; entram `st`, `st_liquid`, `close_timer` e `close_icon`.
  - **CSS gerado:** entram `@property --lu-lvl` e os `@keyframes lu-drain` e `lu-wave` (este é o do fundo da água do botão fechar). O `lu-wave` antigo, que o `skeleton` (`animate="wave"`) usava, passa a se chamar `lu-sk-wave` (mesmo movimento). Fonte: `ledger_ui_ref/gen/bundle.css`, regenerado com `scripts/tw/tw_theme.py`.

## 0.38.0 — 2026-12-19

- **alert `variant="canvas"` tingido no tom (#242):** o `<.alert>` padrão (`variant="canvas"`) com `color` de tom (`primary`, `secondary`, `info`, `success`, `warning`, `error`) deixa de ser sempre o painel branco e passa a seguir a prancha Panelo: fundo `bg-(--c-soft)`, borda a 28% do tom (30% em `primary` e `warning`), ícone no tom, título em `ink` e descrição/corpo em `ink-2`. `color="neutral"` (padrão) continua igual (`border-line bg-panel`); `color="dark"` fica invertido (`bg-(--c) text-(--c-on)`, contraste 18:1 no claro e 16:1 no escuro, sem cor fixa). Mudança visual: quem usava `color="success"` etc. com o canvas e queria o painel branco deve usar `color="neutral"`. A skin midone não muda.
- **input, select e date_picker `size="sm"` · Panelo:** o campo pequeno segue a prancha: 32px de altura (`h-8`), padding horizontal de 10px (`px-2.5`), raio 8 (`rounded-[9px]` -> `rounded-[8px]`) e o ícone à esquerda em 16px (`size-4`) na cor `muted` (antes `size-[18px]` em `ink`). Vale para `input`, `select` (nativo e listbox), `date_picker` e para os campos que usam a mesma tabela (`FieldBox`: tags, telefone). `md`, `compact`, `lg`, `canvas` e a pele midone não mudam. Quem sobrescrevia o `sm` por CSS pode remover o override. (#240)
- **table `width="minmax(Npx,Xfr)"` no modo `<table>`:** a fração deixa de ser descartada. A coluna vira um `grow` proporcional (`round(X * 10)`: `1.4fr` e `1fr` dividem 14:10), com mínimo de `Npx` e linha truncada com reticências; `max-content` segue como estava. `grow`, `min` e `wrap` explícitos na coluna ganham do que vem do `width`. O `width` sem fração não muda. (#238)
- **sidebar `upgrade_card` `variant="assistant"`:** o layout da prancha do cartão do assistente. O ícone (`icon`) fica centralizado numa caixa pequena (`rounded-sm`, `bg-sunken`, ícone `ink-2`), o título e o estado ficam centralizados e, dentro do cartão tracejado, uma linha de rodapé sob um filete (`border-line`) traz o agente (slot `:meta`) à esquerda e a hora (`time`, novo attr, ex.: "agora") à direita. O botão (`action_color`, `action_disabled`, `action_title`, `on_action` como antes) sai do cartão: fica logo abaixo dele, na largura toda, com um ícone (`action_icon`, novo attr, padrão `arrow-up-right`). Sem `variant` (padrão `default`) o HTML é o mesmo de antes. Só tokens, claro e escuro. (#232)
- **filter_chip: sem ícone antes do valor e contador a partir de 2 valores:** dentro do `filter_chip` o gatilho do `filter_menu` lê "Todos ⌄": o ícone antes do valor (o funil, ou um `icon`) fica oculto e um único chevron é desenhado depois do valor (e do contador); o contador do gatilho só aparece com 2 ou mais valores escolhidos ("Análise, Autorizado  2"). O exemplo do moduledoc sem `icon="chevron-down"` e sem `show_count={false}`. `filter_menu` ganha `icon={false}` (sem ícone antes do valor) e `show_count="multi"` (contador só a partir de 2 valores, no servidor e no hook, que atualiza `data-lu-n`); `true`/`false` e o ícone padrão seguem iguais. (#239)
- **segmented `""` como valor selecionado:** `value=""` marca o segmento de valor `""` (o "Todos" de um filtro) com `aria-pressed`/`aria-selected` verdadeiro, com `options` e com slots `<:option>`, e o input escondido de `name`/`field` leva `value=""`. A causa era `Options.values/1`, que descarta `""` (certo para multisseleção); o segmented agora toma a string como está. `nil` continua sem escolher nada. (#241)

## 0.37.0 — 2026-12-19

- **toasts · Panelo (Fase 9, adendo A):** o `status_toast/1` (e o pill que o toaster desenha no navegador) e o `toast_card` com `tone="dark"` / `invert` / `color: "dark"` deixam de ser escuros e seguem o Panelo: superfície clara com borda (`bg-panel`, `border-line-strong`, raio 12, largura 380 por `--lu-toast-w`, padding 8 8 8 12, gap 10, `shadow-popover`, 13,5px), texto `ink` a 85% e nomes (`<b>`) em `ink` 600, no claro e no escuro só por tokens. Fica revogado o "compacto e escuro nos dois temas". `tone="dark"` e `invert` continuam aceitos (compatibilidade), mas não escurecem mais o toast; não há variante `contrast`. Saem do CSS dos toasts `#141514`, `#fff`, `rgba(255,255,255,*)`, `#4fc0ab`, `#4cc985`, `#f0788b`, `text-white` e `bg-tip`. O botão de ação é o `mono` `xs` do kit (28px, `bg-inverse text-on-inverse`; a variante ghost é texto `muted`), o fechar e o "Ver mais" são `muted`, e os pontos `ok`/`err`/`warn` têm 8px com halo de 4px em `pos-soft`/`neg-soft`/`warn-soft`.
- **Largura fixa dos toasts (fase 9, adendo B):** `toast` (o que o toaster desenha), `toast_card` e `status_toast` (looks `default` e `board`) têm sempre 380px (`--lu-toast-w`), em qualquer posição do toaster e em qualquer contêiner: a largura não segue o texto (saem `w-max`, `max-w-[440px]` e o `inline-flex`) nem o contêiner (saem o `w-full`; entra `flex-none`, então um pai flex estreito também não encolhe o toast). A única exceção é `max-[400px]:max-w-full`, em telas menores que 400px. Com aura, o anel envolve os 380px mais 2x a espessura (`w-[calc(var(--lu-toast-w)+2*var(--w))]`), no servidor e no toaster. Título em 1 linha com reticências e descrição cortada em 2 linhas; quando corta, o "Ver mais" é o `button` ghost `xs` em `muted` (`h-7 px-2.5 rounded-sm`, 13px), no card e no status_toast (saem as classes `more_light`, `more_dark` e `more_status` do JSON do toaster). Abrir ou fechar muda só a altura (transição de 160ms, sem animação com `prefers-reduced-motion`) e o toaster reposiciona as pilhas.
- **status_toast `variant`:** o anel de quem está rodando passa a ser cônico de 16px (`accent-500` sobre `line-strong`, máscara radial, o mesmo do anel do `image_input`) e as ondas do anel antigo saem. `variant="fill"` (padrão) enche com `percent` (sem ele, enche sozinho em loop); `variant="spin"` gira um arco (`percent`, ou 25%). No toaster o mesmo vem na opção `ring: "spin"` do toast (`send_toast`, `show_toast`, `put_toast`). A fila é o anel tracejado de 1,5px em `subtle`, sem preenchimento. O orçamento do `status_toast action link` em `perf/link_test` sobe de 450 para 800 B (a classe do botão `mono` `xs` é maior que a do botão antigo).

## 0.36.3 — 2026-12-18

- **pagination `arrow_icon` e `arrow_frame`:** `arrow_icon="arrow"` desenha as setas como ← → (ícones `arrow-left`/`arrow-right`) em vez de ‹ › (padrão `"chevron"`), e `arrow_frame={false}` tira a caixa (a borda) das setas do paginador `canvas`/`rounded`/`pill`, mantendo o tamanho, a área de clique e o foco (padrão `true`). Valem juntos e com `arrow_text` e `arrows_at="sides"`; `arrow_frame` não muda o `classic` (já sem caixa) nem o `compact`. Sem os attrs o HTML é o mesmo. (#234)
- **chart `thousands_br` com milhões:** `format_thousands_br/1` e o formatador `thousands_br` do hook `LedgerUI.Chart` escrevem `mi` acima de 1 milhão (`40000000` -> `40 mi`, `2600000` -> `2,6 mi`); entre 1 mil e 1 milhão continua `mil` e abaixo o número como está. É a variante sem prefixo do `brl_compact` (que leva `R$`); servidor e cliente dão o mesmo texto e a tabela de formatos da doc foi atualizada. `brl_thousands` segue contando só em milhares. (#236)

## 0.36.2 — 2026-12-18

- **page_trail `show_zero`:** com `variant="menu"`, `show_zero={true}` desenha o contador do botão com `0` (na mesma caixa e nas mesmas classes do contador normal) quando nada está fixado. O padrão (`false`) não muda: sem fixadas o contador some. (#229)
- **pagination `arrow_text`:** `arrow_text={true}` escreve "Anterior" e "Próxima" ao lado das setas no próprio markup (`<span data-part="pagination-arrow-text">`), com as setas nos lados das páginas (como `arrows_at="sides"`); vale para `canvas`, `rounded`, `pill` e `classic`, não para `compact`. `prev_label`/`next_label` passam a ser esse texto (chaves novas `pagination.arrow_prev` e `pagination.arrow_next`, en e pt_BR) e o nome acessível é o texto visível: a seta não leva `aria-label`. Sem o attr o HTML é o mesmo. O resumo à esquerda ("1–9 de 1.284 empenhos") já existia no `shape="rounded"` com `total_entries`, `page_size` e `summary_label`: sem attr novo, só documentado. (#231)
- **filter_chip (novo):** o chip de filtro das listas do Panelo, com o rótulo dentro: caixa de 32px, raio 8 (`rounded-sm`), rótulo de 13px em `muted` à esquerda e, depois, o controle (`<.input>`, `<.select>`, seletor de data ou `<.filter_menu>`) sem moldura dupla: o chip desenha a única borda, o fundo (`bg-panel`) e o anel de foco (`focus-within`; `border-neg` com um controle `aria-invalid`), e tira altura, borda, fundo, sombra, padding horizontal e raio do controle por seletores Tailwind em `data-part` (`input`, `select-control`, `select` nativo e o gatilho do `filter_menu`, `data-lu-trigger`), com `!` para vencer tamanho, variante e estado do controle. Com `filter_menu` dentro o chip é `flex-none` (por `has-[...]`, vence um `flex-1` em `class`) e esconde o contador do gatilho; passe também `show_count={false}` ao `filter_menu` (0.36.1). `for` liga o rótulo ao `id` do controle (`<label for>`). Não é o `filter_chips/1` (plural, a linha de chips que ligam e desligam): o `data-part` da raiz é `filter-field`. Só tokens, claro e escuro. (#230)
- **sidebar `upgrade_card` como cartão do assistente:** em vez de um componente paralelo, o `upgrade_card/1` (o cartão tracejado do rodapé do sidebar, o mesmo do `plan`) ganhou attrs e um slot: `icon` (padrão `sparkles`), `action_color` (`accent`, padrão, ou `mono`: o botão escuro/inverso do Panelo), `action_disabled`, `action_title` (o "Em breve") e `action_block` (botão na largura toda), e o slot `:meta` (a linha opcional, como o agente, em 12px `muted`). O texto do corpo é o estado ("Nenhuma sugestão nova hoje"). Sem os attrs novos o HTML é o mesmo. Só tokens, claro e escuro. (#232)

## 0.36.1 — 2026-12-18

- **filter_menu `show_count`:** com `show_count={false}` o gatilho não desenha o contador de valores aplicados, nem quando há filtro aplicado (para o chip de filtro com rótulo próprio). O padrão (`true`) não muda e os contadores de cada grupo no painel continuam. O hook passa a procurar só o contador do gatilho (`[data-part=filter-count][data-lu-count]`), sem confundir com o `data-lu-count` das opções. (#228)

## 0.36.0 — 2026-12-18

- **Panelo · o site vale (rodada 4):** onde o pedido e o site do Panelo divergiam, o kit segue o site (detalhes e tabela no MIGRATION.md): main com raio 14 e fundo `bg-page` (`#f9fafb` no claro, `#101113` no escuro), janela escura `#151618`, token novo `line-card` para o anel dos cards (`border-border/70` do site: a 70% compõe `#1d1e20` / `#222325` / `#232425` no escuro); o `shell layout="aurora"` com `:sidebar` desenha um card só de 272px (rail de 52 + painel de 220); item inativo do sidebar com peso 400 (ativo e contas 500) e cabeçalho de 52px com divisória; `sparkline variant="bars"` com barras de 2,5px, vão 3 e 32px; `group_chip` com texto `ink` e ícone de 18px; `navbar_bell dot` passa a ser `neg` por padrão. Testes ajustados: `shell_aurora_test`, `shell_main_test`, `sparkline_test`, `group_chip_test`, `navbar_test`, `panelo_tokens_test` (tokens novos) e os que fixavam `line-strong/70`.

- **Panelo · integração da rodada 3 e prova de paridade:**
  - **command_palette `variant="trigger"`:** attr `icon` (padrão `search`); o `sidebar format="card"` passa `command` (o ⌘ do canvas) e `search: %{icon:}` troca.
  - **sidebar:** o item com `click` e sem destino (`navigate`/`patch`/`href`) vira `<button type="button">` em vez de `<a href="#">`; o `meta` do subitem é `muted/70`; o quadrado de conta (`entity_square` com `tone`) força o ícone branco e 11px mesmo dentro do item.
  - **Medidas da prova:** `kpi_card` e `banner` usam anel (`ring-1`) em vez de borda, então medem 126px e 48px; `kpi_card` com `leading-[1.5]` no rótulo e no rodapé; `avatar` `size="sm"` passa de 22 para 20px (raio 5); `progress_stack`/`stacked_bar` com segmentos de raio 3 e o segmento `neutral` em `ink` a 20%; `status_dot` `todo`/`review` desenham o anel de 1,5px com sombra interna (uma borda de 1,5px vira 1px no navegador); botão de ícone da barra (`tbtn`) com ícone de 16px e ponto a 8px; o chip do `banner` com ícone de 14px.
  - **tag `dot_tone`:** o ponto na cor de um tom com a tag neutra (a tag de categoria das listas do Panelo); `tone` continua colorindo a tag inteira.
  - **navbar_crumbs:** o chevron escondido fora do `midone` aparecia ao lado da barra (`inline` do ícone vencia o `hidden`); agora é `hidden! midone:inline!`.
  - **Testes ajustados:** `banner_test` e `kpi_card_test` (ring no lugar de border), `panelo_controls_test` (avatar sm 20px), `status_dot_test` (sombra interna), `progress_test` (`bg-ink/20`, `rounded-[3px]`) e `sidebar_card_test` (button).

- **Acerto final · controles e tabelas (rodada 3):**
  - **command_palette `variant="field"`:** só o campo, plano, 40px, 100% da largura, raio 12 e borda `line-strong` (o `.inp.lg` das telas Tarefas Lista e Contatos), com o ícone `sparkles` e um `<input name="query">` de verdade: `on_search` manda um `phx-keyup` com o texto em `"value"` (`debounce` ms, `target`), `query` preenche o campo e o resto (`phx-change` num formulário seu, `name`) vai ao input. Sem cartão, lista nem teclas. O `filter` (cartão de 360px) segue igual.
  - **table `icon` na coluna e `grip`:** `<:col icon="building">` desenha o ícone de tipo antes do rótulo do cabeçalho (`data-part="table-head-label"`, `text-subtle`), também com `sort_key`/`sort_patch`; `grip` + `grip_label` desenham a alça de arrasto (seis pontos, `data-part="table-grip"` `data-lu-grip`) ao lado do checkbox, visível ao passar o mouse e na linha selecionada. `data_table` passa a usar os dois (saem o label `{:safe, ...}` do cabeçalho e o `::before` do label do checkbox); `data_table_reorder.js` (só o comentário) já achava a alça por `[data-lu-grip]`. Teste que fixava o HTML antigo: `data_table_test` (`data-part="data-table-type"` virou `table-head-label`; `before:cursor-grab` virou `cursor-grab` no elemento da alça) e o de `tools`, que dependia da ordem dos atributos.
  - **ícone `flag`** (Hugeicons Stroke Rounded `flag-02`, MIT; 143 ícones no dicionário): a bandeira de prioridade da `task_table` deixa o `bookmark`.
  - **panel_card por teclado:** a alça é focável (`role="button"`, `tabindex="0"`, anel de foco, `aria-keyshortcuts`); com ela focada, ↑/↓ movem o cartão um lugar na coluna e ←/→ para a coluna vizinha do mesmo `group` (mesmo evento `{id, from, to, index}` do arrasto), a região `aria-live` da `panel_column` diz a posição ("Movido para a posição 2 de 3", i18n `panel_card.moved`, attr `moved_label`) e o foco volta à alça. `LedgerUI.Sortable` ganha o teclado para qualquer lista com `data-handle` (a alça precisa ser focável); o arrasto de mouse e toque não mudou. O rótulo da alça agora cita as setas.
  - **record_page:** o texto branco do ícone do evento (`text-white`) fica: o tema não tem token de texto sobre tom sólido (os sólidos dos tons são os mesmos no claro e no escuro e o canvas usa `#fff` nos dois). O chip de objeto `outline` já tem a borda `line-strong` (`Tones.outline("gray")`) e o avatar padrão já é o de raio 25%: os exemplos do privado deixam de pedir `shape="rounded"`.
- **Panelo · gráficos (acerto final):**
  - **line_chart fluido:** sem `width` (agora o padrão) o gráfico ocupa a largura do contêiner desde o primeiro paint: o SVG usa `preserveAspectRatio="none"` com a altura de `height`, traços com `vector-effect: non-scaling-stroke` e os textos e o ponto final só aparecem depois que o hook mede o contêiner (`data-lu-fluid`), então não há pulo. Com `width` fixo nada muda. O hook esconde o rótulo do eixo X que encostaria no seguinte (largura medida do texto, do último para o primeiro, o último sempre fica); o servidor faz o mesmo com uma estimativa. Attrs novos `title` (título do gráfico na linha do cabeçalho) e `legend_position` (`end`, padrão; `start` cola a legenda ao título); `legend: :never` agora também esconde a legenda quando há cabeçalho.
  - **bar_chart empilhado:** `series` (`[%{name, values, tone}]`, a primeira série embaixo) desenha colunas empilhadas; só a coluna do `highlight` usa os tons, as outras ficam em `line-strong` (`highlight: nil` pinta todas). `legend` desenha a legenda das séries; `today` contorna a coluna de hoje; os tons `soft` (acento a 55%), `hatched` (listras para o que está em aberto) e os oito tons de cor (`blue`...`gray`) valem em `tones` e em `series`.
  - **profile_card `align="center"`:** a ficha centrada do bloco "Minha semana" (card com 16px de padding e 40px no topo, avatar de 32px, nome 17/600, subtítulo 13px); slots novos `:badge` (tag depois do subtítulo) e `:corner` (canto superior direito); `:actions` vira uma linha de botões sob o texto e o bloco interno é uma área livre de largura total (mini cards, progresso). Sem o attr nada muda.
  - **bar_chart:** `shape="soft"` (raio 4 no topo, 0 na base), `gap` (`1` a `4`, passos do Tailwind; padrão `2.5`) e `labels_under` (cada rótulo numa coluna da mesma grade das barras, centrado sob a barra, em vez de `justify-between`). Os padrões não mudam.
- **Rodada 3 · sidebars sem componentes paralelos:** o `resource_panel/1` deixa de desenhar peças próprias e vira um invólucro de `sidebar format="card"` (item de 30px, subitem de 28px, rótulo de seção com `···` e `+`, quadrado de conta `entity_square/1`, card tracejado); o `workspace_switcher/1` é a marca do card (`variant="card"`: logo 22px, nome 14,5px, `chevron-down`, sem padding); o `upgrade_card/1` passa a morar no `sidebar` e divide o card tracejado com o `plan`. O `resource_rail/1` (novo desta fase, nunca lançado) foi removido: o rail de 44px em card é `rail variant="card"`.
  - **sidebar `format="card"`:** `keep_open: true` em um grupo ou item (não fecha quando outro grupo tem o item ativo; abre por padrão); `actions` no item (`+` ao lado do chevron, fora do `<a>`); `click` no item (`phx-click`); `brand: %{collapse: %{click:, label:}}` desenha o botão de recolher (ghost 32px, ícone `sidebar`) ao lado da marca; `brand: %{click:}` faz a marca ser o botão do `workspace_switcher`; `:separator` é um hairline de borda a borda; o `:brand_mark` continua trocando a marca. O ícone `command` (⌘) do botão de comando do canvas depende de um attr `icon` no `command_palette variant="trigger"` (fora deste grupo).
  - **rail:** o separador hairline entre grupos aparecia com 0px de largura nos rails `compact` e `card` (`items-center`); agora tem `w-6 self-center`. `variant="card"` novo: 44px, `bg-panel`, borda `line-strong`, raio 14, botões de 32px com ícone de 16px.
  - **shell:** o botão ligado do `main_sidebar`/`icon_rail` (`rail_btn_classes(:on)`, `@on_rail`, rail flutuante) é ink a 8% no Panelo e segue `bg-selected` nas paletas `ledger`, `classic`, `crepusculo` e `midone`.
- **Integração da rodada 2:** o botão de comando do `sidebar format="card"` passa a ser o `command_palette variant="trigger"` (32px, raio 9, ink 3%, anel `line-strong/70`; o `data-part="sidebar-card-command"` fica no contêiner); o exemplo do `record_page` usa o avatar padrão (raio 25%) em vez de `shape="rounded"`; o `aria-controls` do item pai recolhível da sidebar (árvore) lista os ids dos filhos, que antes apontavam para um id inexistente.
- **Fase 9, rodada 2 · paridade de shell, página e listas (item 2 do spec v2):** as medidas passam a ser as da tabela "Paridade de componentes" (alfa de `ink`/`line-strong` como utilitário de token, sem hex solto).
  - **shell (aurora):** o main e o `:aside` têm anel `line-strong/70` (era `line-strong`) e padding 28 24 (`px-6 py-7` em `md`, `px-4 py-5` abaixo); janela `bg-app`, margem e gap de 10, raio 18 já estavam certos.
  - **rail:** o item ligado é ink a 8% (`bg-ink/8`; era `bg-selected`), em `rail/1` (os botões do `main_sidebar`/`icon_rail` legados seguem em `bg-selected`); o logo do `:top` documentado como 22px raio 7 num botão de 36px.
  - **sidebar `format="card"`:** anel `line-strong/70`; comando 32px raio 9 ink 3% anel `line-strong/70` 13,5px `muted/80`; item ink a 75% (era `ink-2`), ligado ink a 5% (era `bg-selected`), subitem ink a 60%; contagem 11,5px `muted/70`; card de plano tracejado (`border-dashed`, nome em `ink` 500); o rótulo de seção é `muted/80`; o quadrado de conta passa a ser o novo `entity_square/1` (20px raio 5; era 18px).
  - **navbar:** a linha `default`/`canvas`/`clear` tem 72px (era 56), `px-[18px]` também no `clear`; o breadcrumb é 13px (era 13,5); o botão de ícone (`navbar_bell`, `tbtn`) tem borda `line-strong/70`.
  - **page_header:** o subtítulo é ink a 70% (era `ink-2`); o título 22/28/600 −0,025em já estava certo.
  - **banner:** 48px, anel `line-strong/70`, padding 8; chip Novo 24px raio 8 11,5/500 `tone-violet-bg`/`tone-violet-fg` (era acento); exemplo 24px raio 8 ink a 5%.
  - **kpi_card (panelo):** anel `line-strong/70`, ícone do rótulo ink a 60%, delta em `tone-green-fg`/`tone-red-fg` (era `pos`/`neg`).
  - **counter:** fundo ink a 6% (era `bg-sunken`). **section_header:** a ação é de 32px, px 8, raio 8, seta de 14px, hover `bg-hover`. **list_row/data_list:** divisória `line-strong/60`, valor 14/400 (era 600), data 12,5px. **day_label:** 12,5px (era 13). **group_chip:** `ps 8 pe 14` e fundo `tone-*-solid` a 25% (era `tone-*-bg`). **activity_feed:** texto 12,5px; a citação é `bg-tray/60` com anel interno `line-strong/50` (sem borda). **composer:** raio 12 (era 18). `status_dot` e `stacked_bar` já estavam nas medidas.
  - **Novos:** `entity_square/1` (quadrado de 20px raio 5: neutro ink 5,5% com texto 10/600 ink 70%, ou com `tone` sólido e ícone branco) e `filter_chips/1` (linha de chips de 26px raio 8 com `:chip` `icon`/`active`/`label`/`on_click`/`value`; ligado `bg-tray` sem borda; chave i18n `filter_chips.label`).
  - Divergências canvas x spec: o board diz "revisão ink 70%" para o `status_dot`, o spec diz anel `accent` com miolo; vale o spec (já era assim). O `page_trail` não tem medida na tabela e não mudou.
- **Panelo · tabelas (blocos "Tabela de registros" e "Tarefas agrupadas", rodada 2):**
  - **data_table (tabela de registros):** attrs novos, todos desligados por padrão (sem eles o HTML é o de antes). `views` (`[%{id, label, icon}]`) + `view` + `on_view` + `on_view_add`: views salvas como abas `tabs variant="underline"`, com o "+" no fim; `tools` (`filter`, `order`, `export`) + `on_tool`: botões de texto à direita da linha das views, que também recebe a busca. Slot `:header` acima de tudo. `:col icon`: ícone do tipo no cabeçalho. `dividers`: divisórias verticais em `line`, linhas de 40px, 12px de padding. `reorder` + `on_reorder`: alça de arrasto (6 pontos, o `::before` da caixa de seleção, aparece no hover e na linha selecionada) e o hook novo `LedgerUI.DataTableReorder` (`priv/static/ledger_ui/hooks/data_table_reorder.js`; o drop envia `%{"id", "before", "index"}`, o servidor renderiza a nova ordem). `presence` + `data_table_presence/1`: contorno de 2px na cor da pessoa com a etiqueta do nome. `pager="compact"`: resumo `2 selecionados · 16 de 128 registros` e `Anterior 1 / 8 Próximo`. Textos novos em `LedgerUI.I18n` (`data_table.*`).
  - **task_table (novo, `variant="overview"`):** um painel por projeto (quadrado de tom, nome, ícone de visibilidade, contador, slots `:filters` e `:actions`), grupos `# RÓTULO` na cor do tom com ocultar/ordenar/mais, linhas de 38px em card fino (estado, prioridade, título, subtarefas, rótulo, data, ponto do responsável) e paginação por grupo (`on_page` com `%{"group", "page"}`). A bandeira de prioridade usa o ícone `bookmark` até o dicionário ter uma bandeira.
- **Panelo · calendário e agenda (Fase 9, rodada 2):** `calendar/1` (já tinha mês, semana e dia) ganha a grade e a barra do board "Bloco Calendário" e o `variant="booking"`; quatro componentes novos.
  - **calendar `view="day"|"week"`:** grade de 64px por hora (era 48), coluna de horas de 52px (`8h` em pt_BR, `8:00` em en; antes `08:00`), divisórias `line`, cabeçalho de 40px em caixa alta com o dia de hoje em `neg` e novo attr `now` (`"14:12"` ou `Time`: ponto e linha `neg` na coluna de hoje). O evento com horário é um cartão de raio 7 posicionado pelo minuto (`top = 2px + min × 64/60`, `height = duração × 64/60 − 4px`, 30 min sem `:end`) com o fundo do tom: novo `:tone` no mapa do evento (`blue green yellow orange violet cyan red gray`; só com `:color` vale o tom mais próximo, azul por padrão). O horário passa de `08:30–09:30` a `8:30 – 9:30`. A linha "Dia todo" só aparece com evento sem horário.
  - **calendar (barra):** título "Dez 2026" na semana (antes "14 Dez – 20 Dez 2026") e "/ S51" (semana ISO) na semana e no dia, abas na ordem Dia · Semana · Mês (antes Mês · Semana · Dia) com item de 28px raio 8 sobre `bg-tray`, botão "Hoje" (`data-part="calendar-today"`, envia `on_navigate` com a data de `today`).
  - **calendar `variant="booking"`:** agenda de agendamentos (semana ou dia): cabeçalho do dia com número, dia da semana e a contagem ("4 agend."; i18n `calendar_bookings`), o número de hoje num círculo `accent-500`, horas `8:00` e o evento com borda esquerda de 3px na cor sólida do tom (confirmado verde, falta amarelo, cancelado vermelho, outro staff roxo); o `:title` leva o horário e o nome, o `:subtitle` o serviço. Novos textos `calendar_hour` e `calendar_bookings` em `en` e `pt_BR`.
  - **waitlist/1 (novo):** painel lateral da agenda: título, slots `:action` e `:toolbar`, abas sublinhadas com contagem (a ativa em preto, as outras em `bg-sunken`), cards de raio 12 com avatar, contato, janela, detalhe e o botão Reservar (`on_tab`, `on_book`, slot `:item_actions`).
  - **todo_list/1 (novo):** grupos coloridos e recolhíveis (`<details>`, sem ida ao servidor), checkbox de 16px raio 4 (feito em `accent-500`, texto riscado) e a linha "+ A fazer" (`on_toggle`, `on_add`).
  - **next_up/1 (novo):** card "A seguir" (raio 14, p 16) com linhas de ícone de 32px, título 500, data em muted e `tag/1` de prazo; `:href`/`:navigate` fazem a linha virar link.
  - **live_badge/1 (novo):** tag de 24px com o ponto de 6px que pulsa (`motion-safe:animate-pulse`), `red` por padrão e os oito tons; texto "Ao vivo"/"Live".
  - Testes que fixavam o HTML antigo atualizados: `calendar_test` (largura da primeira coluna 56 → 52px, rótulo da hora `08:00` → `8:00`, horário `10:00–11:00` → `10 – 11`).
- **Fichas (blocos "Ficha da empresa" e "Ficha do contato" da página 21):** componentes novos, mais quatro módulos.
  - **record_page/1** (`LedgerUI.Components.RecordPage`): `variant="company"` (padrão) é o cabeçalho (logo de 40px, nome 20/600, linha de apoio e os chips de contexto em `:chips`), a linha `:tabs` (`tabs variant="underline"` com contagens), a timeline no bloco e, em 300px à direita com divisória, o painel `:details` ("Detalhes do registro"). `variant="contact"` é o cabeçalho em card (`:avatar`, nome 22/600, cargo, barra `:actions`) e três colunas 300px · fluida · 300px (`:left`, bloco, `:right`). Peças: `record_timeline/1`, `record_group/1` (período: tag soft no tom + linha + chevron), `record_event/1` (ícone em caixa de 22px no tom sólido do tipo, `:people`, frase com nomes em 500, hora e `:card`), `record_card/1`, `record_toggle/1` ("Mostrar 3 atividades futuras"), `record_label/1`, `record_fields/1` + `record_field/1` (grade de 110px) e `record_activity/1` (linha da lista de atividades do contato, ícone em caixa de 34px no tom). Textos novos: `record_page.details`.
  - **panel_card/1, panel_column/1, panel_field/1** (`LedgerUI.Components.PanelCard`): card de raio 14 com título 15/600, `handle` (alça `grip`) e `:actions`; o rótulo/valor é `panel_field` (rótulo 12,5 muted em cima). A coluna `panel_column` é uma lista do hook `LedgerUI.Sortable` que já existia (a alça é o `data-handle`; `group` troca cards entre colunas, `event`/`target` recebem `%{"id", "from", "to", "index"}`, `local` move no navegador): nenhum JS novo. Texto novo: `panel_card.reorder`.
  - **profile_card/1** (`LedgerUI.Components.ProfileCard`): marca (caixa de 36px em `accent-500` com ícone, ou avatar), nome 13,5/500 e linha de apoio; `bordered`, `:actions`. **ai_card/1** (`LedgerUI.Components.AiCard`): card com a caixa `violet` de `sparkles`, título 14/500, `:meta`, texto e `:actions`. Texto novo: `ai_card.title`. Os dois seguem a referência do pedido de forma mínima; só `profile_card` aparece nos blocos (a empresa da ficha do contato).
  - Nada de fixture antiga mudou. Divergência anotada: o `tag` do kit ainda mede 22px com raio 6 (o board pede 24px, raio 8); as fichas usam o `tag` como está.
- **Panelo vira a paleta padrão (Fase 9, tokens):** sem `data-palette` (e em `:root`) valem os tokens do board "Direção Panelo": neutro quase preto, um acento azul (`accent-500` `#4062e0` claro / `#7498ff` escuro, também `focus-ring`), superfícies chapadas com borda de 1px, `bg-app` sem `radial-gradient` (`bg-shell`), `glass`/`glass-line`/`tip-glass` apontando para superfícies chapadas, `tip` preto, sombra só em `shadow-popover` e `shadow-xs`. **Muda o visual de todos os boards**; tudo o que já usa os tokens muda junto. `--color-accent` (entrada do tema) passa a ser o degrau 500 (antes o 600) no padrão; as demais paletas seguem com o 600.
  - Paletas: nova `panelo` (o padrão, selecionável também por `data-palette="panelo"`); o padrão anterior (Aurora) ganha o nome `ledger` com todos os seus valores; `classic`, `crepusculo` e `midone` continuam exatamente como eram (inclusive a escala `--color-gray-*` e os raios). `theme_picker/1` lista `panelo` primeiro. Como voltar ao visual anterior: `<html data-palette="ledger">`. Ver "Panelo vira o padrão (Fase 9)" no `MIGRATION.md`.
  - Tons novos, globais (valem em todas as paletas): `--lu-tone-{blue,green,yellow,orange,violet,cyan,red,gray}-{bg,bd,fg,solid}` e os utilitários `bg-tone-*-bg`, `border-tone-*-bd`, `text-tone-*-fg`, `bg-tone-*-solid`, `text-tone-*-solid`. No escuro, `bg` é o `solid` a 14% e `bd` a 28% (`color-mix` em oklab); `fg` é claro.
  - Raios do padrão: `--lu-radius-xs` 6, `sm` 8, `md` 10, `lg` 14, `xl` 18 (`2xl` 24 não muda). As outras paletas mantêm 6/8/12/16/20 (`midone` 6/7/10/15/20).
  - Contraste (decisão do dono, v2): `subtle` do Panelo é `#a3a3a3` claro e `#6f6f70` escuro, exatamente como no board (antes `#8a8a8a` claro). Claro não chega a 3:1 (2,4:1 a 2,5:1); `muted` `#737373` segue 4,74:1 sobre o painel e a página e 4,35:1 sobre `bg-tray` e `bg-shell`.
  - Tokens v2: escala `accent-50…900` com os hex do board (claro `#e5eeff … #183c81`, escuro `#1a2238 … #e1e9ff`), `violet` `#4711bb` / `#d4c7ff` e `violet-soft` `#f5eeff` / `#241d36`; no escuro os tons `bg`/`bd` passam a `color-mix(in oklab, bg-panel, solid 14%/28%)` (sobre o painel, não sobre transparente); `highlight`/`highlight-ink` apontam para `accent`/`on-accent` no Panelo (o amarelo segue em `ledger`, `classic`, `crepusculo` e `midone`). Os utilitários de cor aceitam o modificador de opacidade (`bg-ink/5`, `text-ink/75`, `border-line-strong/70`, `ring-line-strong/70`: `color-mix(in oklab, var(--lu-ink) 5%, transparent)`).
  - Gerador: `scripts/tw/tw_theme.py` (`ACC_STEP = 500`; limiar de croma dos neutros 0,0002 para reproduzir o hex exato) e `tokens.json` (paleta `panelo` sem overrides; `ledger`, `classic`, `crepusculo` e `midone` com os valores anteriores). Testes: `test/ledger_ui/panelo_tokens_test.exs` (novo); `theme_css_test.exs` e `theme_picker_test.exs` ajustados (os testes da Aurora passam a medir `data-palette="ledger"`).
- **Fase 9 · Panelo, controles (board "Direção Panelo"):** o visual padrão dos controles passa a ser o do board; os attrs antigos seguem valendo. Medidas dos controles: raios 6 (badge) · 8 · 10 · 12 e sem sombra em superfície.
  - **button:** alturas `xs` 28 · `sm` 32 · `md` 36 · `lg` 40; raio 8 em `xs`/`sm` e 10 em `md`/`lg` (o board desenha o `lg` com raio 10); texto 13/500 (`lg` 14); ícone de 15px. `variant="outline"` é `border-line-strong` + `bg-panel` sem sombra em qualquer cor; `ghost` neutro em `ink-2` e, como ícone, em `text-muted`; `link` neutro em `text-muted` com `px-2`. `color="mono"` (preto/branco) segue a mesma aparência de `neutral` (a ação principal); `color="accent"` e `"danger"` são os nomes do board para `primary` e `error`. Novos attrs: `kbd` (atalho dentro do botão, `<kbd data-part="button-kbd">`) e `dot` (o `pip` com o nome do board: ponto `neg` de 6px com anel de 2px na cor do fundo).
  - **badge / tag:** `tone` com os 8 tons (`blue green yellow orange violet cyan red gray`, via `bg-tone-*-bg`/`border-tone-*-bd`/`text-tone-*-fg`), com `variant` `soft` (padrão), `outline` ou `solid`; raio 6 (`rounded-xs`), 22px, 12/500. `tag` ganha `dot` (ponto de 6px em `bg-tone-*-solid`) e passa a ter `variant="soft"` como padrão (era `solid`). O ponto do badge passa de 7px a 6px. Os `color` antigos continuam (novo módulo `LedgerUI.Tones` com as classes dos tons e o mapa dos nomes antigos `pos`/`neg`/`warn`/`info`).
  - **avatar / avatar_group:** sem `color` nem `tone` o avatar é o pastel do board (iniciais 600, tom escolhido pelo nome); novo `tone`. Tamanhos `sm` 22 · `md` 28 (padrão) · `lg` 32 (antes 30/36/44; o `xs` 24 e os números em px seguem). O grupo sobrepõe 5px com anel de 2px (`overlap="5"`, padrão), aceita `people` + `max` (os primeiros e o `+N` em violet; com `id` o `+N` abre a lista dos demais) e o `+N` do `more` também é violet.
  - **input / textarea / select / number_input:** `md` 36px raio 10 (era 40), `sm` 32px raio 9, `lg` 40px raio 12 (era 44), `canvas` 36px raio 10; foco = borda `focus-ring` + halo de 3px (`--lu-focus`), erro = borda `neg` + halo de 3px `neg-soft` (era 4px `neg`). Painel do select com raio 12 e gatilho `sm` de 32px para filtros.
  - **checkbox / radio / switch:** checkbox 16px raio 4 (o `md`); radio marcado é anel de 1,5px com miolo de 8px; switch `md` 32×18 (`sm` 28×16) com a bolinha de 14px a 2px da borda; borda do desmarcado em `subtle`.
  - **segmented:** item de 28px raio 8 com texto 13px; o ligado é `bg-panel` + `shadow-xs` (sem o fio de 1px).
  - **tabs:** `variant="underline"` (o `line`, 40px, sublinhado de 2px em `ink`), 18px entre abas (era 22), ícone de 15px e o slot `:trailing` no fim da linha (data, ações).
  - Fixtures/testes que fixavam o HTML antigo foram atualizados (alturas, raios, halos, tamanhos do avatar e do switch, `kpi_card_before_ops.html`, o checkbox literal do `table_checkbox`).
- **Panelo · sobreposições e página (padrão visual novo):** menu, tooltip, command, diálogo, toast e empty state passam ao visual do board "Direção Panelo".
  - **dropdown / context_menu / menu_panel:** painel `min-w-[200px]`, raio 12, padding 4, borda `line-strong`, `shadow-popover`; item de 32px (`h-8`) com raio 8 e texto 13,5px em `ink` (ícone em `muted`); atalho (`kbd`/`pop-end`) em texto `text-subtle` 11,5px, sem caixa; rótulo de grupo em caixa alta 11px `muted`; divisória com `-mx-1 my-[3px]`. `item_classes/1`, `pop_classes/1` e os demais ajudantes seguem a mesma assinatura (a pele `midone:` não mudou).
  - **tooltip:** raio 8 (`rounded-sm`), 26px de altura (`py-[5px]`, 12,5px/500), fundo `bg-tip` sem blur.
  - **command_palette:** novo `variant="palette"` (padrão; `canvas` é o nome antigo e rende igual): 560px, raio 14, campo de 48px com divisória, grupos 11px caixa alta, item de 32px com o ativo em `bg-hover`, `Esc` em caixa `bg-tray` e `↵` em `text-subtle`. Novo `variant="filter"`: campo de 40px com o ícone de IA (`sparkles`), cartão de 360px com raio 12 ("Buscar ou filtrar contatos…").
  - **modal / drawer:** cartão branco (`surface="panel"` agora é o padrão; `nest` segue disponível) com borda `line-strong` e `shadow-popover`; título 16/600, descrição 13,5px; `size="sm"` passa de 440px para 460px (também o mínimo de `size="auto"`); o rodapé do modal fica sem faixa (`footer_tone="body"` é o padrão, `tray` mantém a faixa com a linha de cima). O drawer `edge` continua sem raio.
  - **toast_card / status_toast / `look: "board"`:** branco (`bg-panel`) com borda `line-strong`, raio 12 e `shadow-popover`; o `toast_card` ganha a barra de tom de 3px à esquerda (`before:`, cor do `kind`); a pílula do `status_toast` usa `ink` misturado sobre `bg-panel` no lugar do branco sobre `tip` e o ponto de estado em `bg-pos|warn|neg`. `tone="dark"` do `toast_card` segue opt-in. Largura 380 (`--lu-toast-w`) e `clamp` 2 + "Ver mais" já existiam.
  - **empty_state (`canvas`, padrão):** borda tracejada `line-strong` com raio 14, padding 28, ícone em caixa de 40px raio 12 `bg-tray`, título 14/500, texto 13px `muted` (máx. 320px); a ação é o botão `outline` `sm` que se passa no slot.
  - Testes que fixavam o HTML antigo foram atualizados (`modal`, `drawer`, `dropdown`, `tooltip`, `toast`, `empty_state`, `board_gaps*`, `canvas_gaps`, `vitrine_api`, `parity_aurora_fixes`, orçamentos de bytes em `perf/link` e `perf/content_w1`).
- **Panelo (dados e gráficos): o visual padrão muda de propósito.** Veja "Panelo: dados e gráficos" no `MIGRATION.md`.
  - **kpi_card:** novo `size="panelo"`, que passa a ser o padrão (raio 14, padding 16, gap 12, borda `line-strong`, sem sombra; rótulo 13px `muted` com ícone solto de 16px, sem círculo; valor 26/32 600 tabular). `delta` em `pos`/`neg` 12,5/500 e o novo attr `note` (`vs. mês passado`, vence `compare`). `spark` vira as barras de 4px e o novo slot `:ring` recebe o `progress_ring size="xs"`. `size="default"` e `size="canvas"` mantêm o visual anterior (o `variant="badge"` e o `frame="tray"` também).
  - **sparkline:** `variant="bars"`: barras de 4px em `line-strong`, a última em `ink` (sem SVG).
  - **progress:** o padrão é a barra de 6px com trilha `bg-sunken` e preenchimento `accent-500` (`color` nil); `size="md"` volta aos 8px, `color` traz a trilha tingida de antes.
  - **progress_stack / stacked_bar:** a barra empilhada é de 6px, raio 3, vão de 2px e sem trilha; o slot `:segment` ganha `tone` (`blue`..`gray` ou `neutral`, tons sólidos). `stacked_bar/1` é o mesmo componente com o nome do board. Novo `progress_row/1` (nome, barra, nota e valor: `Lead · 248 negócios · R$ 694.400`).
  - **progress_ring:** `size="xs"` (28px) e `segments` (`[%{value: 40, tone: "blue"}]`): anel SVG com um arco por segmento.
  - **table:** novo `variant="plain"`, que passa a ser o padrão do `table/1`: cabeçalho 12,5/500 `muted` sobre divisória `line-strong`, células 13,5 com divisória `line`, sem zebra, sem bordas verticais e sem cartão em volta. `variant={nil}` é a tabela de antes.
  - **line_chart (gráfico de área):** `area: true` é um preenchimento chapado a 12% (antes, gradiente); `dash_style: "ghost"` é a série passada tracejada `5 5` a 1,5px em `chart-ghost`; grade pontilhada (`3 4`), eixos de 12px `muted` e linha de 2px.
- **shell / sidebar / rail / navbar / page_header na direção Panelo (página 20 do canvas):**
  - `shell layout="aurora"`: rail de 48px + coluna de sidebar em card de 240px + main em card de raio 18 (borda `line-strong`, sem sombra), gap e margem de 10px sobre o `bg-app`. Novo slot `:sidebar` no aurora (um `sidebar format="card"`, a partir de `md`; abaixo de `md` a barra do rail é a navegação); sem o slot o grid é o de antes (`rail | main | aside`), só com as medidas novas. O `:aside` passa de vidro a card (`bg-panel`, `line-strong`, raio 18) e, com `:sidebar`, vai para a coluna seguinte (`md:col-start-3 lg:col-start-4`). `shell sticky` ainda não desenha o `:sidebar`. `--lu-rail-w` do rail compacto: 48px (era 64px), também o recolhido do `expanded` (`--lu-rail-collapsed-w`, 48px).
  - `rail`: botões de 36px raio 9 (ícone 18px `ink-2`; ligado `bg-selected` + `ink`), grupos planos (sem cartão, borda, vidro nem blur), 4px entre os botões, logo do slot `:top` com 10px abaixo; ponto de `alert` de 6px sem anel. A barra inferior abaixo de `md` passa de vidro a `bg-panel` com borda `line-strong`. A prévia (popover na top layer, 80ms, 220px) segue igual, mas com fundo `bg-tip` (sem blur). `rail_user_menu`: gatilho de 36px raio 9.
  - `sidebar format="card"` (novo): card de raio 18, item de 30px raio 8 (13,5/500 `ink-2`, ligado `bg-selected`), subitem de 28px recuado 34px em `muted` (com `meta` pontilhado à direita), rótulo de seção 11px caixa alta `.06em` com `actions` (`···` e `+`) à direita, item de conta com quadrado de 18px na cor do tom (`color: "blue"|"green"|...`), contador à direita em 12,5px `muted`, botão de comando (`search`) e rodapé com o plano (`plan: %{name:, text:, value:}`, "Plano Pro · 62% do limite" sobre barra de 4px). Nunca recolhe (sem atalho nem estado salvo). Novo texto i18n `sidebar.command`.
  - `navbar`: a variante padrão (`default`/`canvas`) vira a linha de 56px sem fundo, sem linha e sem `sticky` (18px nas laterais, gap 12); a barra anterior (64px, linha embaixo, sticky) é a nova variante `bar`. `navbar_crumbs variant="plain"`: 13,5px, separador `/` em `subtle` (era `line-strong`). `navbar_bell`/`navbar_icon` (e o botão do `page_header`): 36px (32px no `sm`), raio 10 (8 no `sm`), borda `line-strong`, ponto de 6px a 7px da borda.
  - `page_header`: título 22/600 `-0,025em`, subtítulo 15px `ink-2` (entrelinha 24), novo `count` ao lado do título (22px regular `muted`), `:actions` alinhadas ao centro. O cabeçalho deixa de ter padding próprio (o painel do aurora já tem os 24px): novo attr `padded` (padrão `false`) devolve o `px-7 pb-[18px] pt-[26px]` de antes (`density` só vale com `padded`). Ver `MIGRATION.md`.
  - Testes que fixavam o HTML antigo atualizados (`rail_test`, `shell_aurora_test`, `shell_main_test`, `shell_parts_test`, `navbar_test`, `sidebar_aurora_test`); os snapshots `rail_*_0_28.html` viram `rail_*_panelo.html`.
- **Direção Panelo, listas e conteúdo (componentes novos):** `counter/1` (caixa 24px, raio 8, `bg-sunken`), `status_dot/1` (`todo`, `progress`, `review`, `done`, 16px, com `aria-label` traduzido), `section_header/1` (título 14/500, contador, `:meta` com números em `text-ink`, ação com seta à direita), `data_list/1` e `list_row/1` (linhas de 40px com divisória `line`, slots `:status`, `:identity`, `:title`, `:tags`, `:numbers`, `:owner` sempre nessa ordem), `group_chip/1` (32px, raio 9, ícone 15px, tom, contador e ação), `day_label/1` ("Hoje", "Amanhã" ou uma data), `banner/1` (chip "Novo", texto, exemplo, ação e fechar; não é `connection_banner` nem `impersonation_banner`), `composer/1` (campo de 44px com avatar; não é o `ai_composer`), `activity_feed/1` e `activity_item/1` (avatar, texto com nomes em 500, citação e tags), `split_view/1` (lista de 420px, divisória, detalhe com barra de contexto), `note_card/1` e `note_document/1` (título 28px, metadados em grade de 120px, checklist). Textos novos em `en` e `pt_BR`.
- **kanban (padrão Panelo):** a coluna passa a ser uma bandeja `bg-tray` de raio 14 e padding 10, sem borda; o cartão tem borda `line-strong`, raio 12 por padrão (`radius="lg"`; `md` agora é 8px com `rounded-sm`) e **sem sombra** (antes `shadow-xs`; `risk` continua com o anel). `kanban_card/1` ganha `title`, `description` (2 linhas) e os slots `:badges`, `:menu`, `:meta`, `:subtasks`, `:avatars` e `:counts`; `inner_block` deixa de ser obrigatório. `kanban_column/1` ganha `tone` (quadrado de 10px antes do nome) e o cabeçalho passa a 14px/500 com contador em peso 400. Um cartão que só usa o `inner_block` mantém o mesmo conteúdo.
- **Panelo · paridade de controles e sobreposições (rodada 2, spec "Medidas de paridade"):** ajustes finos sobre a rodada 1, conferidos contra o board "Paridade de componentes". Onde o board e o pedido divergem vale o pedido.
  - **tag / badge:** 24px, px 6, gap 6, raio 8 (`rounded-sm`), 12,5px/400 (era 22px, raio 6, 12/500); a neutra é `bg-ink/[5.5%]` com texto `text-ink/85`; com `tone` é `tone-bg`/`tone-fg` sem borda; `variant="outline"` tem borda `line-strong`; `solid` é o `inverse`. O badge canvas (`canvas`) mantém 500. `LedgerUI.Tones.soft/1` perde a borda de tom e `outline/1` passa a `border-line-strong`.
  - **avatar / avatar_group:** o padrão é o quadrado arredondado (`shape="rounded"`, raio 25%: 7px a 28px) em vez do redondo; iniciais 9px/600 com −0,02em; anel de 2px de grupo na cor de `bg-shell` (igual a `bg-app` no Panelo); `+N` 28×28 raio 7 em `tone-violet` 11/600. `shape="circle"` segue por API.
  - **button:** `xs` com 13px (era 12,5); `kbd` 18×18 raio 5 com fundo `on-inverse` a 15% (era 14%); o botão só de ícone `outline` ganha borda `line-strong`/70; `appearance="topbar"` passa a 36×36 raio 10 com borda `line-strong`/70 e o ponto `neg` de 6px a 7px da borda, com anel `bg-panel`.
  - **input:** `placeholder:text-muted` explícito. **segmented:** itens em 400 e o ligado em 500.
  - **command_palette:** novo `variant="trigger"` (e attr `kbd`): só o botão de comando da sidebar (32px, raio 9, `ink` 3%, anel `line-strong`/70, 13,5px `muted`/80, atalho 12px `subtle`); texto novo `cmd.trigger` em `en`/`pt_br`.
  - **table (`plain`):** divisória das células em `line-strong` a 60% (era `line`); a linha selecionada é `accent-50` (era 70% sobre o painel).
  - Já batiam e só foram conferidos: select `sm` 32/raio 9, checkbox raio 4, switch 32×18, tabs underline, dropdown/menu (200px, raio 12, p 4, item 32/raio 8), tooltip (raio 8, 26px, 12,5/500), command palette (560, raio 14, campo 48) e filter (40, raio 12), modal/drawer (raio 14, p 20), toasts (380, barra 3px, clamp 2 + Ver mais) e empty_state (tracejado raio 14, caixa 40 raio 12).
- **Fase 9 · Panelo, configurações, cadastro e sidebars (blocos Aparência, Cadastro e Sidebars):**
  - **Novos:** `settings_form/1` (card com linhas de 300px × controle, divisórias `line` e rodapé Cancelar · Salvar), `brand_swatches/1` (bolinhas de 26px com anel de seleção + campo de hex personalizado), `theme_cards/1` (cartas de 190px com miniatura, check azul e borda `accent-500`; `theme="light|dark"` desenha a miniatura no modo), `workspace_switcher/1` (logo preto, nome, updown e avatar), `resource_panel/1` + `upgrade_card/1` (o rail de 44px em card do board é `rail variant="card"`, sem componente à parte; o nome `icon_rail/1` já é o alias de `main_sidebar/1` no `shell`) (card de itens de 30px, filhos, rótulo de seção com busca e `+`, árvore de espaços e card de upgrade tracejado). Textos em `LedgerUI.I18n` nos dois idiomas.
  - **stepper:** novo `variant="list"`: linhas de 38px (raio 9) para painel escuro, a atual em `bg-on-inverse`, as feitas com check.
  - **auth_split:** novo slot `:panel` (painel preto chapado à esquerda, igual nos dois temas e sem gradiente; o formulário fica centralizado, título 20px). **Muda o visual padrão:** o cartão perde a sombra verde (anel `line-strong/70`) e a legenda da foto troca o gradiente por um véu `bg-inverse/65`.
- **Panelo · gráficos novos (bloco "Gráficos" da página 21):** `pixel_chart/1` (mosaico de células quadradas com duas ou três séries empilhadas em `ink`, rótulos mono e tooltip por grupo de colunas, só HTML), `contribution_chart/1` (o ano em semanas de 7 linhas, escala `tone` a 25/50/75/100% sobre `line`, resumo em `stats`, "Menos/Mais" traduzido) e `pie_chart/1` (SVG com fatias de canto arredondado e vão de 4px, escala monocromática do `ink`, legenda que levanta a fatia no hover por CSS). Os três entram em `@modules`.
  - **heatmap:** novo `variant="grid"` (hora × dia): células de 18px raio 4 com `accent-500` misturado em `line` (`rows` de 0 a 100 ou `nil`), `row_labels`, `col_labels` e `forecast_from` (previsão em `chart-ghost`). O `variant="dots"` é o padrão e não muda; `levels` deixa de ser obrigatório.
  - **line_chart:** a série `dash_style: "ghost"` ganha o ponto final vazio (3,5px, `fill-panel`, `stroke-chart-ghost`; antes não tinha ponto final) e a atual mantém o ponto cheio; o SVG recebe foco (`tabindex="0"`, anel só pelo teclado) e as setas, `Home`/`End` e `Escape` percorrem os pontos (o hook `LedgerUI.LineChart` ganhou `keydown`/`focus`/`blur`); o tooltip é uma região `aria-live="polite"`. O teste "the ghost series has no end point" virou "ends in a hollow point". Testes: `pixel_chart_test`, `contribution_chart_test`, `pie_chart_test`, `chart_test`, `test/js/line_chart_keys_test.mjs`.

## 0.35.2 — 2026-12-17

- **rail / sidebar (aurora e midone): a prévia dos itens do rail fica na top layer:** o cartão de prévia (`rail/1` e `sidebar` com menu recolhido) nascia dentro da coluna do menu e o `<main>`, depois no DOM e com `contain: layout paint` e sombra, o cobria. Agora o cartão leva `popover="manual"` e o hook `rail_preview.js` o abre com `showPopover()` (reaproveita `lib/toplayer.js`, como `float`, `tip`, `select` e `dropdown`), acima de qualquer contexto de empilhamento e de `overflow`. O tooltip `tip` do rail do `shell layout="floating"` já usava a top layer (`tip.js`) e não mudou.
  - Posição: `left` = borda direita do trilho + 8px, `top` alinhado ao item e preso ao viewport (inverte para a esquerda do trilho quando não cabe à direita).
  - Abre após 80ms (`preview_delay` passa de 150 para 80; `data-lu-delay` do menu idem) com o mouse parado no item (cada movimento reinicia a contagem) ou com o foco; nunca em toque (`pointerType === "touch"`). Fecha ao sair do item, ao clicar, com Esc e ao sair do foco.
  - Cartão com 220px de largura (era 236px) e fundo `bg-tip-glass` com blur, sem regras de tema. HTML sem prévia inalterado, exceto `data-lu-delay="80"` no hook.

## 0.35.1 — 2026-12-17

- **select:** o `tone` das opções agora aceita os nomes do kit e os usuais, como atom ou string, sem diferenciar maiúsculas: `neg` (`danger`, `error`, `negative`, `err`), `pos` (`success`, `positive`, `ok`), `warn` (`warning`, `pending`), `accent` (`info`, `primary`, `brand`, `acc`) e `neutral` (`muted`, `gray`, `default`), além de `#hex`; antes um nome fora de `neutral|pos|warn|neg|accent` (ex. `:danger`, `:error`) não desenhava ponto nenhum. A normalização reaproveita `LedgerUI.Helpers.tone_short/1`. Novo `Select.Options.tone_name/1`; um nome desconhecido continua sem ponto.

- **select:** o valor escolhido no controle (select simples) mostra o ponto de tom da opção (`data-part="select-value-dot"`, mesmas classes e `style` do ponto da lista) e o rótulo em `text-ink`; só o placeholder real (sem valor) é `text-muted`. Com a busca embutida no campo, o rótulo escolhido aparece em ink (`data-sel` no `<input>`) e não mais na cor apagada de placeholder; o hook `select.js` desenha/atualiza o ponto ao escolher uma opção, sem round-trip. Sem `tone` não há ponto; a única mudança no HTML é `text-ink` no valor e as classes `text-ink placeholder:text-muted data-sel:placeholder:text-ink` no `<input>` de busca do campo.

- **Midone: o menu sobre `bg-shell` usa `on-shell`:** com `data-palette="midone"` no tema claro `bg-shell` é o azul do acento, mas os menus que ficam sobre ele seguiam com `ink`/`muted`/`ink-2` e sumiam. Só classes `midone:` novas (sem a paleta o visual não muda; as classes extras aparecem no HTML):
  - `shell layout="floating"`: o rail (ícones em `on-shell/80`; hover e ativo `bg-on-shell/10` com `on-shell`; logo `bg-on-shell/15`) e a coluna do submenu (título, linhas de `sidebar_nav_link`/`sidebar_nav_group`/`sub_nav` em repouso, hover e ativo, contador, títulos de grupo, seta, divisor `on-shell/12`, linha da coluna e os botões do slot `:header_action`). O `<main>` segue em `ink`.
  - `sidebar format="rail"` (Aurora): botões, botão de recolher e logo do rail em `on-shell`; o painel ao lado (`bg-panel`) não muda. `format="midone"` já usava `on-shell` (conferido).
  - Contraste (WCAG) de `on-shell` sobre `bg-shell`, nos dois temas: ver a seção "Menu sobre bg-shell" do `MIGRATION.md`.

## 0.35.0 — 2026-12-17

- **bulk_bar:** os estilos do campo da pílula (`@pill_field`, `@inline_field` e a cor por variante) deixam de pegar as opções de um `select` no slot `:field`: o seletor passa a `button:not([role=menuitem]):not([role=option])`, então as opções mantêm o próprio fundo, cor e destaque de teclado (#220).

- **`shell layout="floating"`: lacunas da adoção (#213):**
  - `main_sidebar`: cada `<:item>` aceita `id` (no link) e `tip` (tooltip à direita com o nome do módulo, o modo leve `tip/1`; com algum `tip` o próprio `<nav>` do rail vira o `tip_host/1`, sem configuração no app). Sem eles o HTML é o de antes.
  - `shell`: slots `:status` (rodapé sticky do `<main>`) e `:overlay` (fora do fluxo, `contents`, posicionado pelo app); attrs `collapsed` (recolhe a coluna do submenu com transição de largura de 200ms, `data-collapsed` na raiz, que o app também liga/desliga com `JS.toggle_attribute`), `mobile` (`rail` | `none`) e `height` (`content` | `screen`). A coluna do submenu ganha as classes de transição (`transition-[width,visibility]`, `motion-reduce:transition-none`); é a única mudança no HTML padrão.
  - `sidebar_panel`: `title` opcional (sem título e sem ação não há cabeçalho) e slot `:header_action` (o cabeçalho vira uma linha com a ação no fim).
  - `sidebar_nav` já era importado por `use LedgerUI`; teste de regressão adicionado.
  - `collapsed` no floating: recolhe a coluna do submenu com transição de largura (200 ms, `motion-reduce` sem transição); a raiz ganha `data-collapsed`, e o app pode alternar no cliente com `JS.toggle_attribute({"data-collapsed", ""}, to: "#id")`.
  - `mobile` (`rail` | `none`): `none` esconde o rail abaixo de `md`, para apps com gaveta própria.
  - `height` (`content` | `screen`): `screen` usa `h-dvh` com rolagem interna no `<main>` e no submenu.

- **Select · painel (Fase 8, board "Select · painel")**: o painel do `select` (e a lista compartilhada com `autocomplete`, `pillbox`, `tags_input`, `filter_menu`, `phone_input`, `listbox`) ganha a forma do board.
  - Painel: `p-[5px]`, `rounded-md`, `bg-panel` no claro e `bg-popover` no escuro, `shadow-md` (claro) / `shadow-lg` (escuro; o anel de 1px do escuro já vem no token), `max-h-[282px]` com rolagem (8 linhas) só no `select`, nunca `h-` nem `min-h-`. A entrada dura 120ms (opacidade e `scale` .98 → 1, `starting:`), com a origem na borda do campo (`data-side`) e sem transição sob `prefers-reduced-motion`.
  - Item: 34px, `px-2.5`, `gap-2.5`, raio `rounded-sm` (8px); selecionado = `bg-hover` + check; `data-hl` e `data-active` = `bg-hover` + anel interno de 2px (`shadow-focus-inset`); hover = `bg-hover` a 60%; desabilitado a 50% e sem hover. O `count` sai em mono.
  - `tone` da opção (`:neutral | :pos | :warn | :neg | :accent` ou `"#hex"`) desenha um ponto de 8px antes do rótulo; o hex só vai em `style` (cor do dado, validada). Os `t1`..`t5` (avatar do `pillbox`) não desenham ponto.
  - `groups`: o rótulo do grupo é caixa alta, 10,5px, mono, `muted` (`Options.group_head_class/0`).
  - `search`: aceita também `:auto` (busca no topo do painel, com foco ao abrir, só com mais de 8 opções), `true` (sempre no painel) e `false` (sem busca). O padrão `"auto"` (string) não muda.
  - Vazio: com texto digitado a linha diz o que se procurou ("Nenhum status com “xyz”" / "No status matching “xyz”", o nome vem do `label`); novo attr `no_match` e chaves `select.no_match` e `select.no_match_any` em `en` e `pt_br`. Um `no_results` do app continua valendo.
  - Hook `select.js`: `position()` nunca define `height`; `max-height` = min(282, espaço livre − 14); `data-side="top|bottom"`; largura = max(campo, 220); ao abrir rola até o `[aria-selected=true]`.
  - O que muda no visual de quem já usa: ver "Select · painel (Fase 8)" no `MIGRATION.md`.

## 0.34.0 — 2026-12-17

- **CI do PR da pele midone:** `status_toast` sem título: o id do "Ver mais" passa a usar o ponto de chamada do slot (fingerprint), não os valores que ele captura (o id deixava de acompanhar o rastreamento de mudanças e a página ficava velha). `badge` soft sob midone não leva mais a camada `::before` (só os botões interativos pintam). A caixa literal do `table_checkbox` ganha as classes `midone:` da caixa dinâmica (as duas formas voltam a ser iguais). README: exemplos de `command_pill`, `donut_list`, `donut_alert`, `kpi_strip` e `kpi_tabs`. Orçamentos de bytes dos testes de performance ajustados para a pele (comentados nos próprios testes).

- **Auditoria visual da pele midone (Fase 7V):** `chart` (hook): o campo `this.js` colidia com o método `js()` do ViewHook e quebrava `dropJs` (nenhum `<.chart>` desenhava); renomeado para `_cjs`. O SVG do `chart` passa a resolver os nomes de tom (`primary`, `secondary`, `success`, `pending`, `warning`, `danger`) em `colors` e `series[].color`; sob `data-palette="midone"` barras e fatias são a cor a 40% com borda de 1px (rosca com 70% de recorte). `badge`: `midone:relative` (o `::before` não vaza mais). `card`: o título da moldura `tray` sob midone é texto normal de 14px em `ink`. `sidebar format="midone"`: `caret: "down" | "right"` num item sem filhos desenha o chevron. `donut_list`: sob midone o anel são fatias pastel (40% + borda) separadas (`data-part="donut-slice"`). `kpi_tabs`: campo opcional `:hint` por aba. `kpi_strip`: attr `frame` (padrão `true`) e, sob midone, sem moldura própria dentro de um corpo de card; bloco mais compacto. `navbar_crumbs variant="plain"`: sob midone o separador é um chevron. Medidas do template sob midone: `input`/selects com altura 32/36/40px (`sm`/`md`/`lg`) e texto `xs`/`base`, `textarea` com `min-h` 48/64px, `checkbox`/`radio` de 16px com espaçamento de 12px, `tabs boxed` com gatilho de 28px, cabeçalho do `dropdown_header` sem negrito, título do `alert` em peso médio, cor do corpo da `table` em `ink`; `modal` e `drawer` com o botão de fechar redondo sobre o canto. Tokens: `accent` e `ink` do claro em oklch (blue-900 e slate-700 do Tailwind v4, como o canvas). `navbar_crumbs` ganha o chevron em ambas as variantes sob midone. O HTML sem a paleta continua o mesmo, salvo os elementos extras escondidos (`hidden midone:block`, `midone:hidden`).

- **toast_card e status_toast:** o id do botão "Ver mais" sem `id` agora considera também o título e o tipo (toast_card) ou a mensagem do slot (status_toast). Dois toasts sem título na mesma página deixam de gerar ids duplicados (defeito da 0.33.0).

- **Pele midone em card, tabelas, paginação, breadcrumb, abas, segmented e accordion (Fase 7C2):**
  - `card`: sob `data-palette="midone"` o card normal é a caixa do Midone (`rounded-lg` 15px + `shadow-md`) e nunca o relevo de botão (`shadow-raised`): `card`, `card_table`, `mini_card` e `stat` ganham `midone:shadow-md` / `midone:rounded-lg` (inclusive dentro de `data-surface="nest"`); o card composto (`body`) usa `--card-r` = `var(--radius-lg)` nos tamanhos `md` e `lg`. Novo attr `raised={1|2}` (camadas de sombra por baixo, como o `raised` do Box do Midone; o card padrão deixa de recortar `overflow-hidden` para as camadas aparecerem) e novo slot `<:panel>` (card com tinta leve `bg-tray` e o conteúdo num painel branco de raio `calc(var(--radius-lg) - 0.25rem)`). Sem eles o HTML é o de antes, mais as classes `midone:`.
  - `table`: `variant="inset"` (linhas e preenchimento de hover 1rem mais curtos que o painel, o INSET_ROWS do Midone) e `variant="boxed"` (cada linha um card, 10px entre elas); sob midone a tabela segue o `table.html` (`px` 1rem, cabeçalho de 44px, raio de caixa). `data_table` ganha `row_variant` (`inset` / `boxed`; o `variant` dele já é `advanced`/`grid`).
  - `navbar_crumbs`: attr `max` (mantém o primeiro e os últimos `max - 2`; o trecho do meio vira um "…" que abre um `dropdown`), mais `id` e `more_label`. Sem `max` nada muda.
  - `segmented` e `tabs` (`boxed`): trilha com borda, sem preenchimento, `p-[3px]`, e a opção ativa branca com o raio de item (`rounded-sm`). `pagination` (raio de item) e `accordion` (raio de caixa, cabeçalho mais alto, sublinhado no hover): só pele.
- **Pele midone nos formulários (Fase 7C3)**: sob `data-palette="midone"` (variante `midone:`; o HTML padrão não muda, só ganha classes `midone:`) `input`, `textarea`, `select` (nativo e custom, `FieldBox`), `autocomplete`, `tags_input` e `phone_input` ficam com a borda `line-strong`, o raio de controle (10px também nos tamanhos `lg`/`canvas`), `shadow-xs` em repouso e o anel de foco de 3px (ink 18%; no erro, `neg` a 20%). `field`/`label`/`help_text`/`error`: vão de 8px, legenda e ajuda em `text-sm`, legenda em `neg` quando há erro. Popups do `select`/`autocomplete`/`date_picker` em `bg-popover` com itens `rounded-sm` (7px). `checkbox`: borda 1px `line-strong`, anel e sombra do template; `radio_group`: anel de 1px com ponto de meia caixa na cor; `switch` (sólido): trilho redondo `bg-tray` com anel de 1px, polegar `panel` inset 2px (cor sobre o accent quando ligado), medidas 36x18 / 40x20 / 48x24 (`sm`/`md`/`lg`); `range`: polegar `panel` com anel de 2px no accent sobre trilho `bg-tray` de 6px; `date_picker` e `calendar mini`: dia selecionado em accent, itens `rounded-sm`, sem o ponto do dia atual no `date_picker`.

- **Blocos de dashboard (Fase 7D)**: `kpi_strip/1` (faixa de KPIs com divisórias, ícone, valor grande e delta com seta), `kpi_tabs/1` (cada KPI é uma aba, `active` + `on_change` ou `patch`, o corpo troca a série do gráfico) e `donut_list/1` (anel SVG do servidor com o total no centro, lista com valor e %, slot `footer` e `donut_alert/1`). Só tokens do kit (funcionam em qualquer paleta); sob `data-palette="midone"` ficam como o template (ícone sem círculo, moldura um passo menor que o box, pontos com preenchimento 40% e borda 90%).
- **`chart/1` com Chart.js opcional**: `engine="chartjs"` desenha `line`, `area`, `bar`, `donut` e `pie` com Chart.js quando o app fornece `window.Chart` (o kit não empacota); sem ele, ou com `engine="svg"` (o padrão), segue o SVG de antes, sem mudar o HTML. Cores por série dos tokens `series-1..5` (sob midone: accent, warn, pos, warn-2, neg) ou pelas tonalidades `primary`/`secondary`/`success`/`pending`/`warning`/`danger`. Attr novo `legend` (legenda em HTML pelo servidor). Hook `LedgerUI.Chart` e testes JS.
- **`shell layout="midone"` e `sidebar format="midone"` (Fase 7S, "Direção Midone")**: a moldura do template Midone. `<.shell layout="midone" menu="side|top">`: o menu sobre `bg-shell` (texto `on-shell`) e a página num painel `bg-page` de cantos 1.5rem (1.75rem de `md`, como no canvas, e não só o superior esquerdo) com `shadow-lg` (no escuro, anel de 1px `line` em vez da sombra); o que rola é o conteúdo dentro do painel (altura própria: `full` = viewport, senão 640px ou `min_height`). A barra da página (`:topbar`) é sticky: uma linha por baixo e, ao rolar, vira um card com blur; o hook novo `LedgerUI.ScrollBar` só escreve `data-scrolled` no elemento quando o container que rola passa de 0 (`data-lu-scroll` escolhe o container; sem ele, o ancestral que rola ou a janela). `menu="top"` põe a marca, as entradas de `nav` em linha (grupo ou item com `children` abre um menu; a entrada atual é a aba que se curva para o painel) e o `:topbar` à direita. Sem o slot `:sidebar` o shell monta o `sidebar` midone a partir de `nav`. Os outros layouts não mudam.
- **`<.sidebar format="midone">`**: grupos com título em caixa alta, item ativo na aba curva do `.side-menu-tab` (`--tab-radius: 2em`, `::before` com máscara radial, cópia a 20% um degrau abaixo, contorno SVG no escuro), contador em pílula `on-shell/12`, submenu em bloco `on-shell/10`, a conta no pé (`user`, com `menu`) e a marca (`brand`). Recolhe a 64px (`collapsible`, `persist`, `peek`, Ctrl/Cmd + `shortcut`, `persist_groups`) com a mesma mecânica do `aurora`: o hook `LedgerUI.Sidebar` trata `midone` como `aurora` e o HTML usa os mesmos `data-lu-au-*`. A aba é feita só com utilitários arbitrários do Tailwind (`before:[mask:...]`, sem CSS novo). O contorno SVG do escuro tem medidas fixas (item de 44px, texto de 14px); o Midone o mede com script.
- **Paleta `midone` (Fase 7A, "Direção Midone")**: `data-palette="midone"` no `<html>` liga a pele do template Midone, claro e escuro (accent = primary `#1e3a8a` / `#4874f6`, moldura em primary no claro e `#0c0f15` no escuro, página slate, painéis `#ffffff` / `#181c24`, `ink` slate-700 / slate-200, `line`/`muted`/`bg-tray`/`bg-hover` derivados do `ink` em oklab, status em oklch `pos`/`neg`/`warn`/`warn-2`, sombras control/box/popup em `shadow-sm`/`md`/`lg`, raios 7/10/15px em `radius-sm`/`md`/`lg`). `muted` no claro é ink 76% (o template usa 65%, que dá 3,7:1 e não passa AA). Não muda nada para quem não usa a paleta.
- **Tokens novos em todas as paletas** (fora da midone valem o equivalente neutro): `on-shell` (`text-on-shell`; = `ink`), `bg-popover` (= `bg-panel`), `warn-2` (= `warn`), `neutral` / `on-neutral` (o `secondary` do Midone; = `ink` / `on-inverse`), `shadow-pressed` (nenhuma) e `font-system` (`font-system`, a pilha de fontes do sistema; a padrão segue Inter). `shadow-raised` já existia (card elevado em drawer/modal) e na midone vira o relevo do botão preenchido.
- **`data-accent`** (`midnight`, `sky`, `cyan`, `indigo`, `graphite`) sob `data-palette="midone"`: troca o accent, a moldura (claro) e a escala `accent-50..900`.
- **Variante Tailwind `midone:`** (`&:where([data-palette=midone], [data-palette=midone] *)`), ao lado de `dark:` (combine `midone:dark:`).
- **Os raios do `@theme` leem `var(--lu-radius-*)`** (o valor mora no `:root`, os mesmos de antes) para a paleta poder trocá-los: `rounded-sm/md/lg` não mudam fora da midone. Detalhes, tabela de valores e contrastes no `MIGRATION.md`.

- **Pele midone em button, badge, alert, divider, avatar, progress, scroll_area e carousel (Fase 7C1)**: com `data-palette="midone"` os componentes ficam como os de `src/midone/` (classes `midone:`/`midone:dark:`); sem a paleta o HTML só ganha classes inertes e o visual não muda. `button`: os 7 cores x 4 looks do template (`primary`/`neutral`/`success`/`error`/`warning`/`warn-2`/`ghost` x `solid` com relevo e `active:shadow-pressed`, `outline`, `soft` = flat, `ghost` = text), tamanhos sm/md/lg/xl, raio de controle. Cores novas só no botão, no badge e no alert: `warn-2` (o `warning` do Midone, amarelo) e `ghost` (painel com texto `ink`); `LedgerUI.Color` não muda. `badge` e `alert` ganham `variant="ghost"` (o look text) e leem os mesmos looks (um módulo interno); `alert` vira a caixa do template (`canvas` = a caixa ghost, descrição a 80%, fechar flutuante). `avatar` com `color="none"` (ou neutro `soft`) vira o quadrado tray com anel fino (a face preta padrão não muda); `progress` tem trilho tray e barra 40% com borda 90% (a cor padrão `neutral` usa o accent) e o anel tem trilho tray e furo mais largo; `scroll_area` ganha a barra fina de 26% do ink; `carousel` ganha setas redondas de 36px, slides com raio de caixa e indicadores que esticam; `divider` vertical estica no flex. `spinner` e `skeleton` não têm equivalente no template e ficam como estão. **Tokens novos** `on-pos`, `on-neg`, `on-warn`, `on-warn-2` (texto sobre a cor cheia: branco no claro e `#0e100f` no escuro em todas as paletas; na midone os foregrounds do template, escuros no escuro): `text-on-pos` etc.
- **Pele midone nas sobreposições (Fase 7C4)**: sob `data-palette="midone"` ficam como o template (`bg-popover`, `rounded-lg` = 15px, itens `rounded-sm`, `shadow-lg` = popup, overlay com `backdrop-blur-xs`), só com classes `midone:`; sem a paleta o visual é o de antes.
  - `tooltip`: bolha neutra vira `bg-popover` com borda (a seta herda borda e fundo) e `px-3 py-1.5`; vale também no modo leve (`tip`).
  - `popover`: cartão em `bg-popover`, `p-4`, título 16px medium. A seta já existia (`arrow`, ligada por padrão).
  - `dropdown` / `context_menu`: caixa e itens do Midone (`h-8`, `rounded-sm`, ícone `muted`), atalho (`shortcut`/`kbd`) como texto à direita, separador e `dropdown_header` com a linha do template. `dropdown_checkbox` ganha `indicator="box"` (caixinha à esquerda que enche com o accent; o padrão `check` segue igual); itens-checkbox já mantinham o menu aberto.
  - `modal`, `drawer`: cartão em `bg-popover`, título 16/18px medium, rodapé sem faixa e com `px-6 pb-7`, overlay `bg-overlay` com blur.
  - `command_palette`: cartão `w-2xl`, linha de busca de 56px, `esc` em caixinha, filtros em pílulas (`rounded-full`, selecionado `accent/8`), grupos separados por linha tracejada com rótulo `text-xs`, itens `rounded-sm`. Novo `command_pill/1` (`for="id"`): a pílula de busca redonda com a lupa e `⌘K` que abre a paleta.
  - `toast_card` (e os toasts criados pelo navegador, que usam as mesmas classes): `bg-popover`, `rounded-lg` e a barra de 3px à esquerda na cor do `kind` (pseudo-elemento `midone:before`, sem elemento novo). `status_toast` mantém a pílula escura, só com `rounded-lg` e `shadow-lg`. Largura `--lu-toast-w`, clamp e "Ver mais" intactos.
  - Chave i18n nova `cmd.search` (en/pt-BR).

## 0.33.0 — 2026-12-17

- **`navbar_lang/1` com a medida do canvas (G11PageTrail):** o grupo PT/EN passa a `rounded-sm` (8px) sobre `bg-tray`, padding 2px e vão de 1px; cada item tem 26px de altura e `min-w` de 30px, `px-1.5`, raio 6, mono 11.5px semibold (antes 24px, 12.5px médio, fundo `sunken`, raio 12). Dentro do `navbar_cluster`: margem lateral de 2px, itens de 22px / 26px no `size="sm"` e redondos no `shape="pill"`. O HTML muda só nas classes.

- **Tons das abas-pasta relativos ao painel (`--lu-tab-1`, `--lu-tab-2`, `--lu-tab-hov`):** deixam de ser hex fixos e viram `color-mix(in oklab, …)` como no board "Refino das abas-pasta v2": `tab-1` = painel + `ink` 4% (escuro 4,5%), `tab-hov` = painel + `ink` 1,5% (escuro 8%), `tab-2` = `ink` 5% sobre transparente (escuro 4%). O `folder_tabs` já desenhava esses tons; o token agora diz o mesmo. As paletas `classic` e `crepusculo` não mudam. Contraste AA (`muted`, `subtle`, `focus-ring`, `neg-count`), série 5, `ring_month`, tooltip/toast no escuro, contador das abas, botão outline e o preenchimento 1px do `folder_tabs` já estavam no código.

- **CONVENTIONS.md: a tabela "Estado de UI no cliente, dados no servidor" marca a aba-pasta por rota como pronta** (`folder_tabs` `persist` + `LedgerUI.Persist`). Auditoria do board "Comportamento do shell": os itens 1 a 8 já estavam no kit, sem mudança de código.

- **Tema escuro: nova escada de fundos (prancha G13 "Fundos no escuro")**. Só o escuro muda; o claro, o Aurora claro e a paleta Crepúsculo não mudam de desenho. `bg-shell` `#0d0c0e` (era `#121113`), `bg-page` `#171619` (era `#121113`, antes iguais), `bg-tray` `#1c1b1f`, `bg-panel` `#201f23`, `bg-sunken` `#272629`, `bg-hover` `#2c2b2f`, `bg-selected` `#323135`, `line` `#302f34`, `line-strong` `#403e44`, `on-inverse` `#201f23`, `tip` `#2d2b31`, `tip-glass` `rgba(62,59,67,.88)`; a base do gradiente `bg-app` passa a `#0d0c0e`. Os tokens do kit sem par no canvas acompanham a escada: `bg-nest` `#19181b`, `bg-raised` `#242327` (um degrau acima do panel) e `line-raised` `#34323a`. A paleta `classic` (escuro) segue os mesmos degraus em L (shell .155, page .205, tray .228, panel .245, sunken .27, hover .29, line .31, line-strong .36). Telas sem shell (login, erro) ficam `#171619` em vez de `#121113`. Detalhes e contrastes no `MIGRATION.md`.

- **`sidebar` `format="aurora"` e `shell` com as medidas da prancha "Sidebar recolhível":** aberto 248px (era 256px; a coluna do `shell` vai de 272px a 264px com a margem de 16px) e recolhido 64px (era 76px; o padding lateral dos cartões de 56px passa de 10px a 4px, `(64 - 56) / 2`). Muda o padrão de propósito: o atalho (Ctrl/Cmd + `b`), o botão no topo, a transição de 200ms e os rótulos que somem na primeira metade seguem como estavam. `--lu-sidebar-open-w`, `--lu-rail-collapsed` e `collapsed_width` continuam mandando: quem quer 256px/76px passa `style="--lu-sidebar-open-w: 256px"` e `collapsed_width={76}`.

- **`sidebar` `format="aurora"` com `persist={false}` não escreve no `<html>`:** o estado recolhido fica só no `<aside>` do menu (o hook não grava nem remove `data-collapsed`/`data-expanded` do `<html>`), então vários menus aurora podem dividir a página sem se afetar. O atalho Ctrl/Cmd + tecla alterna o menu com o foco, ou o primeiro quando nenhum tem. Com `persist` (padrão) nada muda: o `<html>` segue sendo o dono, por causa do `sidebar_script/1`.
- Documentação: o showcase ganha dois exemplos do rail recolhido e do subnav por hover (no repositório de design).

- **Raios das sobreposições: `modal`, `drawer` (flutuante, folha e `layout="page"`) e o cartão do `dialog`/`alert_dialog` passam de `rounded-2xl` (24px) para `rounded-lg` (16px, o mesmo do card)**. Muda o padrão de propósito, a pedido do canvas (prancha 12). Não quebra os opt-ins: `radius="lg"` (18px) e `radius="xl"` (20px) do `modal` e `radius="lg"` do `drawer` seguem iguais; o `edge` do drawer continua com raio 0. Popover, dropdown e menu não mudam.

- **Raios dos toasts: `toast_card`, `status_toast` (e o `look="board"`), o `toaster` contido e o aura do cartão passam de `rounded-[14px]`/`rounded-xl` para `rounded-md` (12px)**. A aura do cartão acompanha (`--r:13px`, o raio do cartão mais o anel de 1px). Muda o padrão de propósito.

- **Toasts com largura fixa, altura mínima e "Ver mais"** (prancha 10, "Toasts · largura fixa e Ver mais"). Muda o padrão de propósito:
  - Token `--lu-toast-w` (380px; abaixo de 420px de viewport vira `calc(100vw - 32px)`) e o utilitário `w-toast`. `status_toast` troca `w-auto max-w-[440px]` por `w-(--lu-toast-w) max-w-full min-h-11 box-border` (a pílula deixa de ter a largura do texto); o `toast_card` usa `w-(--lu-toast-w)` e ganha `min-h-14`; o título tem `truncate` (1 linha). O `toaster` desenha os toasts do navegador com as mesmas classes.
  - Attr `clamp` (inteiro de 1 a 6 ou `false`; padrão `2`) em `toast_card` e `status_toast`: a descrição (`data-part="toast-description"` / `status-toast-msg`) ganha `data-clamp="N"` e `line-clamp-N`, e o texto inteiro fica sempre no DOM. Com `clamp`, um botão `data-part="toast-more"` ("Ver mais" / "Ver menos", `more_label` e `less_label`, i18n `toast.more`/`toast.less`) fica abaixo da descrição no cartão e ao lado da mensagem na pílula. `clamp={false}` volta ao texto sem corte.
  - Hook novo `LedgerUI.ToastMore` (eager): esconde o botão quando o texto cabe (`scrollHeight <= clientHeight`, no mount e em `updated`), alterna `data-expanded` no cartão, troca o rótulo e `aria-expanded`, e anima só a altura (180ms, `cubic-bezier(.2,.8,.2,1)`; sem animação em `prefers-reduced-motion`). O cartão aberto leva `data-lu-paused`: o `toaster` pausa os temporizadores e retoma ao fechar (ou ao dispensar o toast). Os toasts que o próprio `toaster` desenha têm o mesmo corte (`clamp` no payload) e usam `more_label`/`less_label` do `toaster`.
  - O slot `:action` do `toast_card` (agora dentro de `data-part="toast-actions"`) fica oculto enquanto o texto está de fato cortado e o cartão fechado; aparece ao abrir. Sem corte (texto curto ou `clamp={false}`), nada muda.
  - Sem `id`, o botão usa um id derivado da descrição (a pílula, do título): dê um `id` quando dois toasts tiverem a mesma mensagem.

## 0.32.0 — 2026-12-17

- **`card/1` e `card_table/1`: `size="canvas"` com a métrica do canvas Aurora** (#196). Opt-in: raio 20px, sem sombra, uma única superfície `bg-panel` (sem o painel mais claro do escuro), cabeçalho `min-h-[52px]` centralizado com `py-3 px-4` e borda inferior, título 14px peso 500 com `tracking-[-.005em]`, meta e descrição 12,5px, ações do cabeçalho com margem de -4px e rodapé `py-2.5 px-4` a 12,5px com borda superior. No `card` vale para o card composto (`body`); o `card_table` ganha os attrs `size` (`md` | `canvas`) e `shape`. `shape="plain"` dá o raio do canvas sem Aurora (14px). Sem `size="canvas"` o HTML não muda.

- **`table/1`, `data_table/1` e `card_table/1`: `head="canvas"` e `num` na `<:col>`** (#197). `head="canvas"` é o cabeçalho do canvas: 11px, caixa alta, `.06em`, peso 500, `text-subtle`, `py` de 10px e fundo transparente (um `sticky_header` mantém o `bg-panel`); o `head="compact"` não mudou. O `card_table` e o `data_table` ganham o attr `head`; no `card_table` com `size="canvas"` o padrão é `canvas`. A `<:col>` ganha `num`: `num={true}` alinha cabeçalho e células à direita com `tabular-nums` na fonte sans (mesmo com `--tff` mono), cor `ink-2`; `num="strong"` usa ink e peso 500. Sem `head="canvas"` nem `num` o HTML não muda.

- **Campos e tile de ícone com a métrica do canvas** (#205). Tudo opt-in, `md` segue 40px e o rótulo 13px `ink`. `size="canvas"` em `input/1` e `select/1` (e em `FieldBox`, a caixa que o select, as tags e o telefone compartilham): 36px, raio 9, borda `line-strong` (a caixa já não tem sombra em repouso; o anel de foco continua, por acessibilidade); com `size="canvas"` o rótulo vira o do canvas. Rótulo: `label_size="canvas"` em `field/1`, `input/1` e `size="canvas"` em `label/1` (12.5px, peso 500, `ink-2`, o `.lu-label` do Refino). `icon/1`: `box_radius="10"` (raio 10; com `box_size="32"` e `box_icon="18"` é o `.lu-ic` do canvas). Não há "densidade" global para campos no kit, então o canvas entrou como mais um valor de `size`.

- **`form_section/1` com título-rótulo (`title_style="label"`) e `field/1` com `hint_align="inline"`** (#204). Opt-in, o padrão não muda. `title_style="label"` é o `np-fsec` do canvas: título em 13px, caixa alta, `.07em`, muted e peso 500; seção com gap 12, `py-4`, `border-b border-line` (o `divider={false}` o tira) e a primeira da lista com `pt-1`. `hint_align="inline"` no `field/1` e no `input/1` põe o `label_hint` ("obrigatório") em muted logo depois do rótulo e do `*`, em vez de empurrá-lo à direita com `ml-auto` (o padrão `end`).

- **`drawer/1` e `modal/1`: cabeçalho com filete, rodapé "Cancelar à esquerda", avatar e raio 20** (#199). Tudo opt-in, o HTML padrão não muda. `drawer`: `header_rule` (`border-b border-line` e `pb-3.5` sob o cabeçalho, como o drawer `flush` das pranchas). `drawer` e `modal`: `footer_align="between"` (o primeiro filho do rodapé à esquerda, os demais à direita), `footer_tone="body"` (rodapé sem a faixa `bg-tray`, `tray` é o padrão) e `avatar="AS"` (iniciais num quadrado de 40px com raio 10 antes do título, alternativa ao `icon`, que vence se vierem os dois). `modal`: `radius="xl"` (raio 20px, o `--radius-xl` do canvas). `sheet_header/1` ganhou `header_rule` e `avatar`; `sheet_footer/1`, `align` e `tone`. Não valem para `layout="page"`.

- **`toaster/1` ancorado na área de conteúdo: `anchor`, `offset_x`, `offset_top`** (#206). `anchor` é o seletor CSS da área de conteúdo (`"[data-part=shell-main]"`): a pílula fica centrada nela, a `24px` do fundo, e o cartão a `84px` do topo e `24px` da direita da área, refeitos no resize (hook `LedgerUI.Toaster`, atributos `data-lu-anchor`, `data-lu-offset-x`, `data-lu-offset-top`). `offset_x` e `offset_top` mudam essas distâncias (sem `anchor` valem a partir da viewport). Com qualquer um deles, um `[data-part=bulk-bar]` visível sobe as pilhas de baixo para `92px`, acima da barra. Sem os attrs novos nada muda.

- **`kpi_card size="canvas"` e `stat_group variant="canvas"`: a métrica `lu-kpi` do canvas** (#201). Opt-in: `kpi_card size="canvas"` usa o corpo `16px 18px 14px` com `min-h-[118px]`, rótulo 12.5px/500 `muted`, número 32/38 (`-.03em`), `prefix`/`unit` 16/20 e rodapé sem filete (`0 18px 14px`, 12.5px). O slot `:foot` é o rodapé inteiro (delta, legenda, badges) e `spark` desenha o sparkline no canto. `on_click` + `pressed` tornam o cartão clicável (um `<button>` nativo sobre o cartão, com Enter e Espaço sem hook, `aria-pressed`; ativo: borda `accent` a 55% e anel de 3px; foco com `shadow-focus-control`). `stat_group variant="canvas"` faz uma grade (`cols`, gap 14) de itens-cartão e `highlight_first` pinta o primeiro em `bg-highlight`/`text-highlight-ink`. O sparkline "some com o assistente aberto" não tem seletor no kit: o app esconde com `[data-spark]`. Sem os attrs novos o HTML não muda.

- **`button canvas`: medidas do `ledger.css` e `shape="aurora"`** (#198). Os tamanhos do modo `canvas` (e de tudo que usa `Button.canvas_classes/4`: `bulk_bar`, `carousel`, `datetime_picker`, `ai`, `auth_split`) passam a bater com `.lu-btn`: `sm` 30px, texto 13px, gap 6, raio 8; `md` 36px, raio 12; `lg` 44px, texto 15px, raio 12 (antes `sm` 32px/raio 10 e `lg` 40px/raio 14). Valor novo `shape="aurora"` (só no `canvas`): raio 12 em todos os tamanhos, como o `.np-aurora .lu-btn` do Refino; sem ele o `sm` fica com raio 8. `Button.canvas_classes/4` ganhou o 4º argumento `aurora?` (padrão `false`). Os tamanhos do botão não-canvas não mudam.

- **`tabs`: `count_shape="badge"` para o contador do `lu-tab .lu-badge`** (#200). Valor novo de `count_shape`: o contador neutro da aba vira o badge do canvas (18px de altura, `px-1.5`, 11px, raio 6 `rounded-xs`, `bg-sunken`), em qualquer `variant`. É opt-in porque o círculo de 20px em `bg-line-strong` é o padrão do `line` e mudá-lo alteraria o HTML de quem não pede nada; `pill` (padrão) e `rounded` seguem iguais. O contador com `count_tone` continua sendo o `<.badge>`.

- **`pagination shape="rounded"` com o raio 8 e o resumo curto do canvas** (#202). Páginas e setas do `rounded` passam a `rounded-[8px]` (`.lu-pg2 > span` e `.rounded > .ar`; antes `rounded-md`, 12px); o gap 4, a fonte mono 13px, o mínimo de 32px e o ativo em painel com anel `line-strong` e peso 600 já eram assim. Com `total_entries` e sem `summary`, o `rounded` mostra o resumo curto "1–8 de 120 pedidos" (chave i18n nova `pagination.summary_short`, en e pt_BR) e o attr novo `summary_label` é o rótulo depois do total (o template também aceita `%{label}`). Sem `page_sizes` não há seletor por página. `rounded` já era opt-in; os outros shapes e o `compact` não mudam.

- **`alert`: `size="sm"` (faixa de uma linha) e `shape="canvas"` (raio 14)** (#203). `size="sm"` é a faixa soft das gavetas: texto 12.5px, `py-2 px-3`, raio 12, ícone opcional (slot `:icon`) centralizado; o layout `banner` o ignora e com `shape="pill"` só o padding muda. `shape="canvas"` dá o raio 14 do `.lu-alert` do canvas. Os dois são opt-in: o padrão segue `rounded-lg` (16px) `px-3.5 py-3`, porque o `variant="canvas"` já é o padrão do alerta e não há um modo canvas separado onde pôr o raio.

- **`shell/1` com `layout="floating"`: rail, submenu e painel flutuante** (#207). O arranjo do Nexus Pro (np.css l.420-466): o rail de ícones (`:rail`, obrigatório, o `main_sidebar/1` de 64px), o submenu de 236px com `border-left` (`:submenu`, um `sub_nav/1` ou `sidebar_panel/1`), a página como um painel flutuante (`bg-page`, borda, raio 18, `shadow-sm`, moldura de 8px acima, abaixo e à direita) e a coluna `:aside` (440px a partir de `lg`). Abaixo de `md` o rail vira uma linha no topo e o submenu fica sob ela. É um valor novo de `layout`: os outros layouts não mudam.

## 0.31.0 — 2026-12-17

- **Painéis flutuantes sempre por cima do conteúdo** (#192). `popover/1`, `tooltip/1`, `notification_center/1` e as dicas de `tip/1` abriam atrás dos cartões que vinham depois no DOM quando o gatilho ficava num ancestral com contexto de empilhamento (a barra do shell, por exemplo): o painel era `position: absolute` dentro do gatilho. Agora o painel leva `popover="manual"`, o hook `LedgerUI.Float` (e o `LedgerUI.Tip`) o abre com `showPopover()` e o fecha com `hidePopover()`, e ele vai para a camada de topo do navegador, posicionado por coordenadas da viewport (`position: fixed`, calculadas do retângulo do gatilho e refeitas em scroll e resize). O elemento continua no mesmo lugar do DOM, então o patch do LiveView não muda, e o app não precisa de `z-index`. Flip para os fallbacks, seta e `follow_cursor` seguem iguais; sem a Popover API o comportamento anterior (posição por CSS) é mantido. `Support.float_class/0` ganhou as classes que anulam o estilo padrão de `[popover]` (margem, padding, borda, overflow, fundo, cor). Helper novo `priv/static/ledger_ui/lib/toplayer.js`.

- **`folder_tabs/1` com `max={:auto}`: a última aba cabe inteira na lista** (#187). A lista de abas tem a largura das abas menos a margem negativa da última (que não tem aba seguinte para se sobrepor), então a borda inclinada da última aba (38px no `sm`, 46px no `md`) passava do fim da lista e o `overflow-x-clip` a cortava: sumia a borda da direita e, com as abas encolhidas, o corte pegava o rótulo ou o contador. A lista ganha `pr-[38px]` (`sm`) / `pr-[46px]` (`md`), o espaço dessa borda, dentro do recorte; vale com qualquer número de abas visíveis (`hidden`, `+N`). O hook não muda. Sem `:auto` o HTML não muda.

- **`card_table_columns/1` (menu "Colunas") e `columns_state` no `card_table/1`: liga/desliga, ordem e prioridade do corte** (#189). O menu é um botão com um popover com a lista numerada das colunas (`columns`: mapas `%{id, label, fixed?, visible?}` na ordem atual): cada uma tem um switch e uma alça `⋮⋮` para arrastar (ou Alt+↑/↓ no teclado); a `fixed?` não tem switch nem alça e diz "fixa". O cabeçalho "Cabem N de M nesta largura (1440 px)" e o divisor "Não cabem nesta largura · vão para o tooltip e o drawer" são calculados no navegador (hook `LedgerUI.CardTableColumns`) pela largura do contêiner da tabela `for` e pelos `breakpoints`, seguem o redimensionamento e não vão ao servidor. Um switch ou um movimento manda `on_change` com `%{"order" => ids, "hidden" => ids}` e atualiza a lista na hora; "Restaurar padrão" é `on_reset` e a nota diz "Salvo para você, nesta tela" (o app guarda a escolha). O `card_table` aceita esse estado em `columns_state` (`%{order: ids, hidden: ids}`): reordena as `<:col id="...">`, omite as escondidas e tira a prioridade de corte da posição (a última que está ligada sai primeiro, até o número de `breakpoints`; o `priority` fixo da coluna é ignorado); `fixed` (ou sem `id`) mantém o lugar e nunca sai. Sem `columns_state`, mas com `id` em alguma `<:col>`, vale o estado padrão (ordem do template, nada escondido) e a prioridade também vem da posição (o `priority` explícito de uma col com `id` é ignorado), para a tabela cortar o que o menu diz que não cabe; sem `id` em nenhuma col o HTML não muda. Textos em en e pt_BR (`card_table_columns.*`).

- **`card_table/1`: `peek` (tooltip da linha que segue o cursor), `row_panel` e `on_row_click`** (#188). `peek` (`true` ou `"cursor"`) mostra, ao passar o mouse numa linha (ou focá-la), um tooltip que segue o cursor com as colunas que SAÍRAM por `priority` na largura atual (rótulo e o mesmo conteúdo da célula) e depois o slot opcional `<:peek_extra :let={row}>` (o slot não se chama `peek` porque o nome é o do attr). Só leitura (`role="tooltip"`, `aria-describedby` na linha), sem atraso, sem piscar entre linhas, Esc fecha. Um único elemento e o hook `LedgerUI.CardTable` servem a tabela inteira: o conteúdo das colunas que podem sair vai uma vez por linha num bloco oculto da primeira célula e o hook mostra as cujas células estão com `display: none` (as container queries decidem, sem ir ao servidor). `row_panel={false}` desliga o painel embaixo da linha (padrão `true`, nada muda). `on_row_click` (nome de evento com o id da linha em `phx-value-id` e `phx-target`, `%JS{}` ou `fn row -> evento | JS end`) faz o clique, e Enter/Espaço na linha focada (`tabindex="0"`), disparar o evento. `Table.table/1` ganhou `row_peek`, `row_activate`, `row_click_event` e o slot `:peek_extra` (o `peek` antigo segue "não implementado"). Sem esses attrs o HTML não muda.

- **Skills do Claude Code para quem trabalha neste repositório**: `.claude/skills/ledger-ui/` (instalação, regras e como criar um componente) e uma skill `ledger-ui-<componente>` por componente (como funciona, instala, usa e implementa: fonte, testes, hooks, i18n). São geradas por `mix run scripts/gen_skills.exs`, que também mantém a tabela de skills do README; `test/ledger_ui/skills_gen_test.exs` falha, com esse comando, quando uma skill falta, está velha ou sobra. `AGENTS.md` novo na raiz para agentes. O pacote não muda: só a função interna que monta a referência das skills passou a ser pública (`@doc false`).

## 0.30.2 — 2026-12-14

- **`folder_tabs/1` com `max={:auto}`: sem cunhas escuras entre as abas encolhidas** (#185). O contorno da aba passa a ser desenhado em três peças: o canto arredondado da esquerda e a borda inclinada da direita mantêm o tamanho e só o miolo reto estica. Assim o recorte em px que cada aba faz na anterior continua exato em qualquer largura (a borda inclinada fica sempre a 46px/38px da borda esquerda da aba seguinte). A largura mínima sobe de 140px para 160px no `sm` e de 190px para 210px no `md`, para o rótulo manter cerca de 8 caracteres visíveis. Sem `:auto` o HTML não muda; com `:auto` e largura cheia o desenho é o mesmo.

## 0.30.1 — 2026-12-14

- **`table/1` (e `card_table/1`): `breakpoints` aceita contêineres largos** (#179). A lista de larguras vai até 1920px: entram 1360, 1440, 1540, 1600, 1680, 1760 e 1920 (antes parava em 1280 e uma largura maior levantava `ArgumentError`). Uma tabela com colunas de prioridade que somam ~1500px pode usar `breakpoints={[1540, ...]}`. Gerado por `scripts/gen_table_layout.py`; o HTML das larguras existentes não muda.

## 0.30.0 — 2026-12-14

Desempenho dos diffs de formulário (#96) e da central de notificações (#99): o erro de um campo passa a ser pintado pelo `aria-invalid` do próprio elemento, e o que não mudou deixa de ser reenviado a cada tecla.

### Paridade com o canvas (2ª rodada, #76)

- **Sombras `none` do tema viram `0 0 #0000`.** No escuro, `--lu-shadow-xs` era `none`: `shadow-xs ring-1` compõe `ring, none`, a lista inteira fica inválida e o anel some. O item ativo do menu (`sidebar_nav_link`, `rail`, `navbar_links`), o segmento ativo do `view_switcher` e todo `shadow-xs` com anel ganham o anel `line` no escuro. `--lu-shadow-btn` também passa a `0 0 #0000` nos dois temas (o aspecto sozinho é o mesmo). `python scripts/tw/tw_theme.py` regera `ledger_ui.css`.
- **`button` `canvas appearance="accent"` agora é o amarelo `highlight`** (o canvas desenha `.lu-btn.accent` com `--highlight`: `G02` e `G15`); antes era a menta. Quem quer a menta usa o botão sem `canvas` com `color="primary"`.
- **Raios do canvas:** `radio_group`/`checkbox_group` `tile` 12px (era 16), `chip` 8px (era 12); `otp_input` `sm` 8px e `lg` 12px (era 12 e 14); `image_input` `wide` 14px (era 16); `pill_select` 10px (era 8, o `.lu-chip` fora do pillbox).
- **`view_switcher`:** trilha `bg-tray`, segmentos de 9px e contador em círculo de 20px `bg-line-strong`, como o `segmented`.
- **`tabs` `variant="classic"`:** contador com `px-1.5` e raio 10px (`.lu-tab .lu-badge`).
- **Ícone `maximize`:** passa a ser o `full-screen` do Hugeicons (cantos), no lugar do gesto de mão (`maximize-01`); usado no ajuste do `flow`.

### Mudança de HTML

- **O visual do erro vem de variantes `aria-invalid`, não de uma troca de classes.** O `input` (e o `password_input`, que o usa), o `textarea`, o `phone_input` e o `select` nativo pintam a caixa por `has-aria-invalid:` (o controle de dentro já levava `aria-invalid="true"`); o `select` com lista (caixa com `role="combobox"`) por `aria-invalid:`; o `otp_input` por `group-aria-invalid/otp:` (a linha ganha `group/otp`). A lista de classes da caixa não lê mais os erros: ficam sempre as variantes estáticas (`has-aria-invalid:border-neg`, `has-aria-invalid:focus-within:border-neg`, `has-aria-invalid:not-focus-within:hover:border-neg` e o halo `has-aria-invalid:focus-within:shadow-[0_0_0_4px_var(--lu-neg)]`; a variante `plain` só tem a borda) e `border-neg` / `text-neg` deixam de entrar por `state`. O visual com erro é o mesmo; a classe com erro vem depois no CSS e com especificidade igual ou maior que a do hover e do foco. `state="error"` no `input`, `textarea` e `otp_input` continua pintando, porque o controle também leva `aria-invalid`. Sem erro, só mudam as classes (as variantes são estáticas). `FieldBox.classes/6` ganhou a opção `invalid: :self | :within`; `tags_input`, `autocomplete` e os pickers seguem com a classe por `state`. Conferir no navegador: borda e halo vermelhos com foco e com hover.
- **`checkbox` e `switch`: `aria-invalid="true"` no controle quando há `errors`** (antes nada era marcado). Sem erros, o HTML é igual.

### Desempenho (servidor)

- **`rating`:** por tecla (nota nova) 640 → 255 B. Cada estrela é uma tupla `{indice, nome, id, marcada, estado}` no `:for`, comparada por valor: as estrelas que não mudaram não mandam `name`, `phx-value-id` nem `data-state`. Meta de 600 B cumprida.
- **`select`:** por tecla (valor novo) 1 452 → 904 B. A classe da caixa (318 B) não depende mais dos erros e os ids (`aria-controls`, `id` do painel e da lista) passam por um `:for` de uma entrada. Erro que aparece: 1 344 → 915 B.
- **`datetime_picker`:** por tecla 2 289 → 504 B. O `aria-checked` dos 48 horários vem de uma tupla `{texto, escolhido?}`: só os dois que mudam são reenviados. Erro que aparece: 3 059 → 1 083 B.
- **Erro que aparece (formulário com rótulo):** `input` 873 → 682 B, `otp_input` 2 860 → 668 B, `textarea` 878 → 687 B, `phone_input` 860 → 669 B, `password_input` 1 446 → 1 255 B. Volta (erro que some): `input` 420 → 110 B, `otp_input` 2 492 → 96 B, `select` 837 → 289 B.
- **Piso, sem mudar o HTML:** `checkbox` (3 087 B) e `switch` (2 516 B) com erro novo, porque o `Form.field` passa de "nu" (só o controle) para o bloco com a mensagem, e o controle volta inteiro; `tags_input` 1 212 B ao acrescentar uma tag (a tag nova leva a classe de 349 B, o botão de remover e os templates do ícone); `password_input` por tecla 678 B (o `{@rest}` do `input/1` de dentro desliga o rastreio).
- **`notification_center` (#99), canvas, inserir no topo com lista (20 itens): 1 161 B, meta de 900 B não cumprida.** São ~600 B de estáticos da linha nova (uma entrada com chave nova leva os templates; mover a classe do valor para o template pesa o mesmo) e ~170 B com a nova posição de cada uma das 20 linhas que ficam. O HTML da linha é o do canvas. Com `items={@streams...}` o mesmo patch custa 874 B.

`folder_tabs/1` acompanha a largura do contêiner.

- **`folder_tabs/1`: `max={:auto}`** (#178). As abas encolhem juntas até uma largura mínima (`sm`: 140px, `md`: 190px; o contorno estica e o rótulo ganha reticências) e, se ainda não cabem, as últimas vão para o menu `+N`, mantendo a regra da aba ativa sempre visível (ela ocupa o lugar da última visível). O servidor renderiza todas as abas e uma entrada (oculta) do menu por aba; o hook novo `LedgerUI.FolderTabsFit` (ResizeObserver na barra, uma execução por frame, sem animação) mede e alterna `hidden`, então acompanha o contêiner também quando ele muda (uma sidebar abrindo). A lista de abas recorta o que não cabe (`overflow-x-clip`) e a raiz ganha `min-w-0`: a faixa não gera rolagem horizontal no pai, nem antes do hook rodar. Opt-in: sem `:auto` (`max` nulo ou inteiro) o HTML é o mesmo de antes. O hook está nas entradas `ledger_ui`, `core` e `lazy-hooks` (eager). `LedgerUI.Tabs` passou a ignorar abas com `hidden` nas setas e em Home/End.

Fechamento do #164: o shell cobre o que faltava para o app apagar o próprio chrome.

- **`shell/1` e `shell_main/1`: slot `:banner`**, uma faixa acima do `:topbar`, na coluna da página (todos os layouts). Sem o slot o HTML é o mesmo de antes.
- **`impersonation_banner/1`** (`LedgerUI.Components.Navbar`): a faixa de aviso do admin vendo o app como outro usuário (`name`, `label`, `exit_label`, saída por `href` + `method` ou por `on_exit`; textos em en e pt_BR). Vai no slot `:banner`.
- **`ai_insights_button/1`** (`LedgerUI.Components.Ai`): a pílula de sugestões da IA para a top bar (sparkles, rótulo e contagem opcional; `on_click`, `target`). Vai no `:end` do `navbar/1` ou no `:tabs_end` da aurora.
- Já entregues na 0.29.0 e conferidos contra a prancha: `aside_mode="push"` com `aside_width` (`--lu-aside-w`, 440px por padrão, ou o que o app passar, sobreposto abaixo de `lg`), `float_shadow` `xs` e raio 24 no `full float`, a dica `⌘K` do `navbar_search` (`kbd`) e o ponto/contador do `navbar_bell`.

## 0.29.1 — 2026-12-12

O item ativo do rail rola para a vista quando a navegação tem mais itens do que cabem.

- **`rail/1`: o item ativo fica visível no grupo de navegação rolável.** O hook `LedgerUI.RailPreview` rola só o grupo (`[data-group="nav"]`, nunca a página) até o item com `aria-current="page"` ao montar e quando o item ativo muda (patch ou atualização de `aria-current` no cliente), com margem de 8px, sem animação, uma leitura de layout e no máximo uma escrita. Não faz nada se o grupo não rola, se o item já está visível ou se o ativo é o mesmo.

## 0.29.0 — 2026-12-12

Rail e shell aurora: navegação em blocos e com rolagem, itens extras no menu da conta, painel sem padding e ferramentas na linha das abas.

- **`shell layout="aurora"` e `shell_main/1`: `panel_padded={false}`** tira o padding do painel (`p-4 md:p-6`), para telas que desenham o próprio (cabeçalho de página com padding, tabela de borda a borda). `main_class="p-0 md:p-0"` não resolvia: o `md:p-6` do painel vem depois no CSS gerado. Raio, borda e sombra ficam; o painel não recorta (use `main_class="overflow-hidden"` se o conteúdo precisar seguir os cantos). Com o shell `sticky`, o attr vai em cada `shell_main/1`. Padrão `true`: HTML igual ao da 0.28.0. (#173)
- **`shell layout="aurora"` e `shell_main/1`: slot `:tabs_end`**, ferramentas na mesma linha do `:tabs` (trilha, busca, sino, tema). A partir de `md` as abas ficam à esquerda com o que sobra (`min-w-0`, rolando na horizontal se não couberem) e as ferramentas encostam à direita sem encolher (`shrink-0`). Abaixo de `md` as ferramentas sobem para uma linha própria acima das abas, alinhadas à direita e com quebra de linha; as abas continuam coladas no painel. Sem `:tabs`, é uma linha à direita acima do painel. Sem o slot, HTML igual ao da 0.28.0. (#174)
- **`rail/1`: attr `group` no slot `:item`** (#171). Itens vizinhos com o mesmo valor formam um bloco; onde o valor muda entra um divisor (`data-part="rail-divider"`, `aria-hidden`): um fio horizontal no rail, vertical na barra de baixo. Os blocos ficam dentro do mesmo grupo de navegação. Sem `group` em nenhum item nada é renderizado a mais.
- **`rail_user_menu/1`: slots `:item` e `:footer`** (#172). `:item` (`label`, `icon`, `navigate` / `patch` / `href`, `method`) acrescenta entradas antes de "Sair", com o mesmo markup das embutidas (`data-part="rail-user-item"`); `:footer` é uma linha discreta no fim do menu (`data-part="rail-user-footer"`), por exemplo a versão. Sem os slots o HTML é o mesmo de antes.
- **`rail/1` com muitos itens** (#175). O grupo de navegação rola quando os itens não cabem e `:top` e `:bottom` ficam inteiros e visíveis: na vertical no rail (o `:bottom` não é mais cortado) e na horizontal na barra de baixo, abaixo de `md` (os ícones não saem mais da tela; o `:bottom` fica no fim da barra). Sem barra de rolagem visível e sem rolagem suave. Mudança de HTML: só classes (`rail`, `rail-stack`, `rail-group` e `rail-item`); abaixo de `md` o grupo de navegação deixa de ser `display: contents` e os itens se distribuem com `mx-auto`, então com poucos itens o conteúdo do `:bottom` fica encostado no fim da barra em vez de entrar na distribuição.

## 0.28.0 — 2026-12-11

Desempenho: diffs do LiveView bem menores (campos de formulário, select, tabela, tooltip, pickers) e hooks que não trabalham fora de hora. O HTML dos componentes continua o mesmo, exceto nos pickers (ver Mudanças).

### Desempenho (servidor)

- **Campos de formulário** (`input`, `switch`, `otp_input`, `password_input`, `phone_input`, `textarea`, `number_input`): num `phx-change`, um campo que não mudou manda 2–14 B (antes 418–2620 B). HTML idêntico.
- **`select`:** o `id` das opções não é mais reenviado a cada evento do formulário (200 opções: ~4,3 KB → 2 B); classes por `{size, shape}` calculadas em compile time (também `tags_input`, `pill_select` e o chip do `field_box`).
- **`tip_host`:** o JSON de classes é de compile time (patch de 3,5 KB → < 60 B). `tooltip_tip` com `settle`.
- **Tabela:** `table_cell` (450 B → < 60 B), `table_row`, `table_head`, `table_empty`, `table_expand_toggle`, `table_detail_row`, `table_skeleton` e, no `data_table`, `pager`, `table_search` e `table_toolbar` sem valores derivados reenviados.
- **`button`:** a classe do spinner automático é literal (estática).
- **`dynamic_tag` → tag literal** em `Form.field`, `prose`, `glow_text`, `card_heading`, `skeleton`, `hero_card` e título do `modal`.
- **`settle`** em `theme_picker` (5,2 KB → 37 B), `calendar`, `color_picker`, `checkbox_group`, `radio`, `navbar_search` e `sidebar`.
- **`cx/1`:** atalho para string já normalizada (3–8× mais rápido).

### Desempenho (cliente)

- **`select`:** fechado, um patch atualiza só trigger, chips e `<select>` oculto; lista, filtro e rodapé são refeitos ao abrir. Sem `scrollIntoView` com o painel fechado.
- **`chart` / `line_chart`:** redesenho no resize em `requestAnimationFrame` e só se a largura mudou; o tooltip não é refeito no mesmo ponto.
- **`dropdown`:** `updated()` com caminho rápido quando fechado.
- **`flow` e `sortable`:** arraste coalescido por frame, leituras antes das escritas.
- **`sidebar`, `scrollspy`, `textarea`, `count_up`, `table_select`, `phone_input`, `enter`:** menos varreduras do DOM por patch; `enter` usa um único `IntersectionObserver`.
- **Listeners em `document`/`window`** só enquanto o componente está aberto: `filter_menu`, pickers, `avatar_more`, `fab_dial`, `card_table`, `phone_input`, `tip`.

### Novidades

- **Entrada `ledger_ui/lazy-hooks`** (`priv/static/ledger_ui_lazy.esm.js`): os mesmos hooks e chaves de `ledger_ui`, 24 carregados na hora e 50 sob demanda (`lazyHook`). Com esbuild `splitting: true` + `format: "esm"` o chunk inicial cai de ~107 KB para ~32 KB gzip. Um `push_event` que chegar antes do chunk de um hook lazy se perde (ver README). `ledger_ui` e `ledger_ui/core` não mudam.

### Mudanças

- **Pickers** (`date_picker`, `datetime_picker`, `time_picker`): as classes saíram de `data-lu-config` para o atributo novo `data-lu-cls`. O JS novo lê os dois formatos; o HTML novo exige o JS desta versão.
- **`Form.field`:** `as` fora de `label`/`div` (os valores declarados) agora levanta `FunctionClauseError`.
- Atributos extras passados a componentes que usavam `dynamic_tag` podem sair em outra ordem no HTML (mesmo efeito).
- **Módulos JS novos em `lib/`:** `place.js`, `text.js`, `motion.js`. Quem copia um hook isolado para fora do pacote precisa levá-los.
- **`dismiss()` de `lib/picker.js`:** o cleanup devolvido ganhou `.sync()`, para ser chamado ao abrir e fechar.

## 0.27.0 — 2026-12-10

Fase Movimento: os cards e gráficos de operação ganham a animação de entrada (escalonada, uma vez só) e o número que conta até o valor. Tudo é opt-in: sem `enter` o HTML não muda, e sem JS ou com `prefers-reduced-motion` o card aparece pronto no primeiro paint.

### Novidades

- **Tokens de tempo:** `--lu-enter-stagger` (40ms), `--lu-enter-dur` (260ms), `--lu-enter-ease` (`cubic-bezier(.2,.8,.2,1)`) e `--lu-enter-cap` (12) em `:root`. O atraso de um card é `min(--i, cap) * stagger`; os grupos somam 0, 80 e 160ms (cabeçalho, número/lista, gráfico/rodapé) e os gráficos mais 200ms.
- **Hook `LedgerUI.Enter`** (`priv/static/ledger_ui/hooks/enter.js`, no `ledger_ui.esm.js` e no `ledger_ui_core.esm.js`): quando o card cruza 10% da viewport liga `is-ready`, dispara o evento `lu:enter` e, ao fim das transições, marca `data-animated` (sticky). Cada card anima uma vez por sessão e rota (`sessionStorage`): patch, reconexão e volta pelo histórico não repetem. Com `prefers-reduced-motion` ou sem `IntersectionObserver` vai direto ao estado final.
- **Hook `LedgerUI.CountUp`** (`priv/static/ledger_ui/hooks/count_up.js`): conta de `data-from` (ou 0) ao valor em 700ms a partir de 120ms, quando o card entra (fora de um card, ao montar), com a mesma formatação do servidor (`Intl.NumberFormat`, `pt-BR` ou `en`). Quando `data-value` muda num patch, conta do valor anterior ao novo em 400ms.
- **`count_up/1`** (novo componente, 124 módulos): `id` obrigatório, `value`, `decimals`, `from`, `prefix`, `suffix`, `locale`. O HTML já traz o texto final (`<span data-part="count-up" ...>`), então sem JS, crawler e movimento reduzido o número está certo.
- **`kpi_card`, `breakdown_list` e `ring_month`:** attr `enter` (inteiro, a posição do card no grupo; exige `id`, senão `ArgumentError`) põe `data-lu-enter`, `style="--i: N"` e `phx-hook="LedgerUI.Enter"` na raiz (no `ring_month` interativo o `phx-hook` continua `LedgerUI.RingMonth`, que roda a entrada também; com `progress_only` é `LedgerUI.Enter`). Sem `enter` o HTML é byte a byte o de antes; nenhum invólucro novo.
- **`kpi_card`:** slot `:figure` no lugar do número (`<:figure><.count_up id="k1-n" value={96.3} decimals={1} suffix="%" /></:figure>`; o nome `:value` colidiria com o attr). `prefix`, `unit`, `suffix` e `:status` ficam em volta.
- **`ring_month`:** `<:center count={n} decimals prefix suffix>` faz o número do centro contar (um `count_up` de id `<id>-count`, com o texto final no HTML).
- **Desenho dos gráficos na entrada:** os traços do `tick_strip` acendem em sequência (`--n`), as barras do `segment_bar`, do `countdown_bar` e do medidor do `kpi_card` crescem da esquerda, a linha do `target_sparkline` e o anel externo do `ring_month` se desenham (`pathLength="1"`) e os raios do anel abrem do centro (`--d`).
- **Selo depois da contagem:** num `kpi_card` com `count_up`, o `:status` aparece (160ms) só depois que o número termina de contar (`lu-after-count`).
- **`lu-changed`:** dado atualizado (o `count_up` muda num patch) acende no card um contorno de 1,2s, verde se subiu e vermelho se caiu (`data-lu-changed="pos|neg"`); as barras deslizam até a nova largura.
- **`prefers-reduced-motion` e sem JS:** o "esconder antes" só existe em `@media (scripting: enabled) and (prefers-reduced-motion: no-preference)` e antes de `data-animated`; sem movimento a contagem não roda e o estado final aparece na hora.
- **Exceção documentada às classes `lu-*`** (CONVENTIONS.md): além de `.lu-enter`, as classes de estado `is-ready`, `lu-after-count` e `lu-changed`, ligadas pelos hooks.

### Mudanças

- **`data-part` das barras:** `segment` (`segment_bar`) e `countdown-fill` (`countdown_bar`) viraram `bar-fill`, o gancho comum da animação de entrada. Quem seleciona esses `data-part` em CSS ou testes precisa trocar.

## 0.26.1 — 2026-12-08

Correção: os popovers do menu aurora voltam a receber cliques com o menu aberto.

### Correções

- **`sidebar` (`format="aurora"`):** o `<aside>` ganha `z-[var(--ledger-z-sidebar,30)]`. O `backdrop-blur` do cartão cria um stacking context e prendia o `z-50` dos popovers (usuário, time) e submenus à camada do menu, então o conteúdo da página pintava por cima e o clique não chegava (ex.: "Sair" com o menu aberto). A camada 30 fica abaixo de overlay (50) e modal/toast (60) (issue #167).

## 0.26.0 — 2026-12-08

O `shell` ganha o painel lateral que empurra a página e a API de respiro e sombra da página flutuante (issue #164). O `flow` e o `flow_inspector` ganham as medidas das pranchas do editor de fluxos do DevAction Hub. Inclui tudo da 0.25.0 (que não foi publicada no Hex).

### Novidades

- **`shell`:** `aside_mode="push"` (valores `overlay` e `push`, padrão `overlay`, HTML idêntico ao atual): o slot `:aside` vira uma coluna à direita a partir de `lg` e a página estreita; abaixo de `lg` o slot é renderizado como no `overlay`. Com o slot vazio nada é reservado. Funciona junto com `full float` (o cartão segue cartão e o painel fica ao lado, dentro do respiro). A largura é `aside_width` (padrão `440px`, o assistente da prancha Aurora), exposta como `--lu-aside-w` na raiz a partir de `lg` (o `bulk_bar` com `offset="auto"` a lê). A largura transiciona com `motion-safe` e respeita `motion-reduce`.
- **`shell`:** `float_gap="xl"` (20px, `py-5 pr-5`) e o attr `float_shadow` (`xs`, `sm`, `none`). Ambos têm padrão `"auto"` (validado em compilação, `float_gap` aceita `auto sm md lg xl` e `float_shadow` `auto xs sm none`): `auto` resolve `xl`/`xs` no `full float` e `sm`/`shadow-sm` no `float` sozinho e no `framed`.
- **`flow_inspector`:** `body_scroll` (padrão `false`: o corpo segue `overflow-hidden`; `true` o faz rolar com `overflow-auto` e `min-h-0`, para campos longos) e `tabs_pad` (`none`, `sm`, `md`; padrão `none`: o slot `:tabs` sai sem invólucro; `sm` põe 16px e `md` 20px de padding nos lados da lista de abas, como as pranchas do editor de fluxos).
- **`flow` (`variant="compact"`):** `add_style="dashed"` (padrão `solid`) desenha o `+` de `on_add` como nas pranchas: botão redondo tracejado de 32px, 40px abaixo de cada folha, ligado ao cartão por uma linha de 1px (`data-part="flow-add"` e `flow-add-line`; o palco ganha 56px de altura para o botão). `node_top` (padrão `nil` = 40px, 24px no compacto) é o espaço acima da primeira linha, e `node_width` (já existia) o tamanho do cartão: a prancha de fluxo vazio usa `node_width={260} node_top={64}`. `Flow.layout/3` aceita `top:`.

### Conferido, sem mudança

- **`empty_state`:** `variant="tile"` já é a caixa com borda das pranchas (56px, raio 18, `border-line bg-panel shadow-xs`, ícone de 24px), igual ao SistemasVazio; ganhou teste.
- **`status_toast` / toaster:** `look="board"` já tem `description` (segunda linha apagada, `text-white/70`) e a ação como link em negrito (`action`/`actions` ou o slot `:action`), igual ao toast do ClientesImportados, no HEEx e no que o hook desenha; ganhou teste.
- **`input`:** `icon_tone="muted"` já é o ícone de 16px (`size-4 text-muted`) da busca das pranchas (o padrão `ink` é de 18px); ganhou teste.

### Mudanças

- **`shell` com `full float`: o padrão mudou para as medidas da prancha Aurora.** Sem `float_gap` e `float_shadow`, o respiro passa de `sm` (8px) para `xl` (20px) e a sombra do cartão de `shadow-sm` para `shadow-xs` (`0 1px 2px`). Quem quer o visual anterior passa `float_gap="sm"` e `float_shadow="sm"`; `float_gap="lg"` mantém os 16px da 0.24.0. `float` sem `full` e `layout="framed"` não mudam (`sm` e `shadow-sm`).

## 0.25.0 — 2026-12-08

O menu lateral ganha o ponto de destaque no lugar do número da contagem (Inbox do DevAction Hub).

### Novidades

- **`sidebar` / `shell`:** a chave `count_style: "dot"` num item de `nav` (e no `<:item>`) desenha a contagem como o ponto de destaque de 7px (`ml-auto size-[7px] rounded-full bg-accent-500`) no fim do item, com o número em texto `sr-only`. Sem a chave o HTML não muda; o menu recolhido (`collapsed_style="rail"`) segue igual.

## 0.24.0 — 2026-12-08

O `shell` com `full float` agora é de borda a borda no celular por padrão (na 0.23.2 ficava como cartão), e ganha `float_gap="lg"` e suporte ao `aurora`.

### Novidades

- **`shell`:** `float_gap="lg"` (16px, `py-4 pr-4`, o respiro da prancha Aurora); `full float` é a página flutuante em tela inteira: cartão `overflow-clip rounded-2xl border border-line shadow-sm` no desktop e, abaixo de `md`, de borda a borda (raiz `max-md:p-0`, página sem raio, borda nem sombra). Nunca há respiro à esquerda (é do menu), então o menu recolhido não deixa espaço ali.
- **`shell layout="aurora"`:** aceita `full float`: abaixo de `md` tira a moldura (raiz sem padding, painel sem raio, borda e sombra; o rail segue como barra inferior). O `:aside` já é uma coluna da grade a partir de `lg`, então o painel do assistente estreita a página sem seletor do app (documentado e testado).
- O HTML padrão (sem `full float` nem `float_gap="lg"`) não muda.

## 0.23.2 — 2026-12-08

Corrige o `shell` com `full` e `float`.

### Correções

- **`shell`:** `full float` agora desenha a página flutuante como cartão (`rounded-2xl border border-line shadow-sm`), com os cantos recortados (`overflow-clip`, que não quebra o cabeçalho fixo nem a rolagem da página) e o respiro de `float_gap` na raiz; antes saía uma página quadrada até as bordas da janela, sem sombra. `full` sem `float` e `float` sem `full` não mudam. No celular a página continua sendo o cartão (como o `float` sem `full`); quem a quer de borda a borda usa `main_class` e `class` com variantes `max-md:` (ex.: `max-md:rounded-none max-md:border-0 max-md:shadow-none`), que vencem por virem depois no CSS.

## 0.23.1 — 2026-12-08

Corrige o HTML padrão do alert e do drawer; 0.23.0 não foi publicada no Hex.

### Correções

- **`alert`:** o corpo padrão (`body_tag="div"`) volta a sair com a ordem de atributos de antes.
- **`drawer`:** o título padrão (`title_tag="h3"`) volta a sair como `<h3>` literal, com o mesmo HTML e o rastreio de mudanças (a classe não é reenviada).
- Teste de contagem de módulos: 123 (componente `Prose`).

## 0.23.0 — 2026-12-08

Editor de automações compacto, correção das abas e lacunas de Sistemas, Financeiro, Horas, Admin, Releases e Blog do app DevAction Hub: attrs novos, todos com padrão que mantém o HTML atual.

### Novidades

- **`flow`:** `variant="compact"` (editor das automações: cartões de 228px com linha de tipo, título, duas linhas de texto e métricas; linhas apertadas; conexões em curva com rótulo em pílula; sem moldura), `zoom` (controle no canto inferior esquerdo, com `zoom_out_label`, `zoom_in_label` e `fit_label`), slots `:stage` e `:overlay`, `status_label` e `tone` nos nós, `node_width` com padrão 300 (228 no compacto). Novo `flow_inspector/1` (coluna de 400px com cabeçalho, abas, campos e rodapé).
- **`tabs` (correção):** abas de link e abas `soon` misturadas não mostram mais duas selecionadas; a aba de link com `active` é a única.
- **`status_toast` / toaster:** `look="board"` (pílula escura do design), `icon` e `description`; ação como link.
- **`modal`:** `icon_style="tile"` (caixa de 40px, raio 12, ícone de 18px), `surface` (`nest`, `panel`, `tray`), `radius="lg"` (18px), `close_size="lg"` e tom `violet`.
- **`drawer`:** `title_tag`, `surface` (`nest`, `panel`), `close_size`, `icon`, `icon_tone` e `icon_style`.
- **`icon`:** `box_radius` (`full`, `md`, `lg`), `box_icon` (`16`, `18`) e tom `violet`.
- **`switch`:** `size="slim"` (36x20, bolinha redonda) e `knob="panel"` (bolinha do tema, certa no escuro).
- **`segmented`:** `radius="tight"` (7px), `surface="sunken"`, `nowrap` e `pad="roomy"`.
- **`chip`:** `size="xs"` (22px) e `icon_size="15"`.
- **`select`:** o slot `:option` também desenha o valor escolhido; `truncate={false}` (o texto quebra e a caixa cresce).
- **`datetime_picker`:** o slot `:trigger` recebe o texto formatado (o placeholder enquanto vazio).
- **`empty_state`:** `variant="tile"` (bloco quieto com caixa de 56px).
- **`stepper`:** `variant="inline"` (marcadores de 24px com conectores de 40px).
- **`alert`:** `title_tag` e `body_tag`. **`radio_group` / `choice`:** `label_weight="medium"` nos cartões.
- **`prose`:** novo componente de tipografia para texto renderizado (h1-h4, p, listas, blockquote, code, pre, table, hr, a, img), `size` `base` ou `lg`.

### Já existia

Chip com contagem de 12px, `badge size="xs"`, `drawer radius="lg"`, o espaçamento do cabeçalho e rodapé do modal, a descrição com marcação do modal (`:desc`) e o spinner automático do `button`.

## 0.22.0 — 2026-12-07

Colunas de kanban com limite de altura e carga infinita, mais lacunas das telas Financeiro e Inbox do app DevAction Hub: attrs novos, todos com padrão que mantém o HTML atual.

### Novidades

- **`kanban`:** `height="fill"` (o quadro ocupa a altura do contêiner: `h-full min-h-0`, uma linha `minmax(0,1fr)`, colunas limitadas a 100%).
- **`kanban_column`:** `scroll` (a coluna rola os cartões, com barra fina; cabeçalho, meta e progresso ficam fixos; altura máxima `--lu-kanban-max-h`, padrão `calc(100dvh - 14rem)`, ou o quadro inteiro com `height="fill"`; o espaço de soltar e a rolagem automática do hook seguem funcionando). `more`, `on_more`, `more_target`, `loading`, `more_label`, `loading_label` e `locale`: sentinela no fim da lista com `phx-viewport-bottom` e botão "Carregar mais" (clique e teclado), que não é item do `Sortable`.
- **`input`:** `size="compact"` (38px, texto de 13px).
- **`tabs`:** `density="compact"` (abas `line`, `text` e `classic` de 36px, 13px, 16px entre abas), `count_style="plain"` (contagem em texto) e `count_shape="rounded"` (contagem neutra com cantos de 8px).
- **`button`:** `variant="tint"` (contorno suave: borda de 30%, fundo de 40%, semibold) e `weight="semibold"` (também no `link`).
- **`dropdown_item`:** `size="lg"` (40px, cantos de 12px). **`dropdown_label`:** `case="normal"` (12,5px semibold, sem caixa alta).
- **`modal`:** `backdrop_blur="none"` (sem desfoque no `layout="page"`), `title_tag` (elemento do título) e o slot `:desc` (descrição com marcação, p. ex. mono).

### Já existia

`select size="compact"` (38px, nativo e personalizado), `input icon_tone="muted"`, `input size="sm"` (36px), `description_list density="relaxed"`, `timeline layout="inline"`, `drawer radius="lg"` e o spinner automático do `button`.

## 0.21.0 — 2026-12-07

Variantes visuais do canvas do app DevAction Hub: attrs novos, todos com padrão que mantém o HTML atual (nenhum muda o que já é desenhado).

### Novidades

- **`hero_card`:** `size="sm"` (cartão compacto: raio 20, sem altura mínima, título de 24px, texto em até 60%), `layout="split"` (imagem em 46%, texto em 62%, descrição até 50ch e título até 26ch), `icon_tone="accent"` (ícone do eyebrow no acento) e o slot `:dots` (linha de pontos, 8px abaixo das ações).
- **`chip`:** `density="roomy"` (12px nas laterais e a contagem em 13px a 70% de opacidade em todo estado).
- **`select`:** `size="compact"` (38px), nativo e personalizado; também em `FieldBox`. **`textarea`:** `size="compact"` (altura mínima de 60px).
- **`description_list`:** `density="relaxed"` (rótulo de 12,5px, valor sem negrito, 4px entre rótulo e valor, 16px entre linhas).
- **`timeline`:** `marker="ring"` (ponto de 9px com anel da cor do painel); `timeline_item` e `items` ganham `layout="inline"` (hora mono de 12px ao lado do título, descrição de 13px; `item_layout` na linha do tempo para os itens dados).
- **`navbar_crumbs`:** `link_padding="flush"` (migalha com link sem respiro lateral) e `radius="compact"` (pílula de 7px). **`navbar_search`:** `size="tall"` (38px) e `icon_tone="muted"`. **`navbar_icon`, `navbar_bell` e `theme_toggle`:** `radius="lg"` (12px); `theme_toggle icon="moon"` (a lua sempre, sem o sol no escuro).
- **`navbar_user`:** `menu_width="lg"` (280px). **`navbar_menu_head`:** `gap="lg"` (12px). **`navbar_menu_item`:** `size="lg"` (36px).
- **`input`:** `icon_tone="muted"` (ícone de 16px em `text-muted`) e `focus_ring="accent"` (halo de 3px `--lu-focus` e borda no acento; o teste do foco antigo abre essa exceção). **`password_input`:** `icon` (nome do ícone, `nil` não desenha nenhum), `icon_tone` e `focus_ring`.
- **`otp_input`:** `size="fill"` (as caixas dividem a largura: 56px de altura, raio 12, fonte display de 24px).
- **`error_page`:** `footer_leading="relaxed"` (rodapé do `split` com linha de 20px).
- **`command_palette`:** `variant="spotlight"` (cartão de 640px com raio 20, abertura a 110px do topo, linha de busca folgada com texto de 17px e tecla `esc`, linhas de 60px com o ícone num bloco de 30px e o `sub` embaixo, títulos de grupo em mono 11px, sem rodapé; também com `defer_items`).
- **`shell`:** `surface="page"` (fundo `bg-page` em vez de `bg-shell`), `phone="topbar"` (abaixo de `md`: coluna, sem o menu embutido) e `brand_radius="lg"` (marca de 14px). **`sidebar`:** `brand_radius="lg"`. **`tab_bar`:** `active_style="ink"` (aba atual em `ink` e semibold) e `size="lg"` (barra do celular: `pb-5`, painel translúcido com blur).
- **`drawer` e `sheet`:** `radius="lg"` (cantos de 18px no painel flutuante, na folha e no layout `page`). **`segmented`:** `count_style="plain"` (contagem em texto). **`theme_switch`:** `labels` (largura total, com o texto Claro / Escuro / Sistema em cada opção).

## 0.20.0 — 2026-12-07

Lacunas do app DevAction Hub: attrs novos, todos com padrão que mantém o HTML atual (nenhum muda o que já é desenhado).

### Novidades

- **`shell`:** `fill="parent"` (com `full`, preenche a coluna do pai em vez da tela, para uma faixa acima do shell), `float_gap` (`sm` 8px, padrão, ou `md` 12px) para o respiro do modo `float`; `main_border` (`start`, padrão, ou `full`) para a borda completa da coluna da página; `item_size` (`sm` 36px ou `md` 38px) e `active_style` (`raised` ou `flat`) repassados ao menu embutido.
- **`sidebar`:** `item_size` e `active_style="flat"` (o item ativo em `bg-selected`, sem sombra nem anel). Novo `sidebar_collapse/1`: botão com rótulo que recolhe o menu (`data-lu-sb-toggle`; o rótulo some recolhido).
- **`alert`:** `layout="banner"`, faixa de largura total (sem raio, só `border-b`).
- **`error_page`:** `art="start"` (código gigante à esquerda), `card_layout="flow"` (card com conteúdo real: no fluxo e sem `aria-hidden`), slot `:card_below`, `:status` com `id`, `class` e `data` (`data-*`), `status_style="badge"` (pílula suave no tom do `status`: `ok`, `warning`, `down`) e `footer_separator` (`dot`, `slash`, `pipe`). Novo `layout="split"`: coluna de texto com a legenda `código · rótulo`, o código sólido grande sobre o título e o `:card` e o `:card_below` numa coluna de 420px à direita; cabeçalho e rodapé (mono, sem dois-pontos no ID) como nos boards 404/500.
- **`landing_nav`:** `links_style="pill"` e `"tray"` (trilho `bg-tray` com borda, itens de 9px e o ativo com anel), `glass`, `radius`, `dot` por link, `landing_login variant="outline"` e `landing_cta icon_box` (ambos com `opacity-100`, para não herdar o `opacity-80` dos links da barra).
- **`sidebar` e `shell`:** `collapsed_style="rail"` (menu recolhido fino: 68px, marca sem caixa, itens de 40px, cada contagem vira um ponto no canto do item e cada título de grupo uma linha curta; o padrão `default` não muda). **`sidebar_collapse`:** `size="sm"` (32px, texto de 12,5px, ícone de 16px). **`landing_nav`:** `radius="card"` (18px) e o `landing_cta icon_box` em semibold.
- **`card` e `kpi_card`:** `frame="tray"` (moldura `bg-tray` com o painel interno, título em versalete e ações à direita; o `kpi_card` só com `tone="default"`).
- **`page_header`:** `eyebrow` e `eyebrow_dot` (legenda mono com ponto de estado) e `title_size="display"` (30px). **`tabs`:** `divider={false}` tira a linha sob a lista (variantes `line` e `classic`).
- **`table`:** `head="compact"` (cabeçalho de 11px em maiúsculas, 8px de respiro).
- **`radio_group`, `radio_choice` e `radio`:** `cols` (grade de 1 a 6 colunas).
- **`kanban_column`:** `drop_label` e `drop_tone` vestem o espaço tracejado de soltar (`data-lu-drop-label` e `data-lu-drop-tone`, lidos por `hooks/sortable.js`). **`kanban_card`:** `radius="lg"` (12px).
- **`modal`:** `placement="bottom-right"` (card no canto, margem de 12px), também em `layout="page"`.

## 0.19.0 — 2026-12-04

Fase SPA: o shell Aurora passa a se comportar como uma SPA (cromo que não remonta, transição entre páginas, navegação otimista, prefetch, estado de interface no navegador, reconexão silenciosa, teclado e recolher sem relayout). Ver `guides/shell-live.md`, seções 6 e 7.

### Mudanças de comportamento

- **`<.connection_banner>`: a reconexão silenciosa vira o padrão. Muda o HTML padrão.** Sem `variant`, o componente desenha a faixa discreta (`variant="banner"`), que só aparece com `html[data-lu-offline]`: o `ledger_ui/base.js` espera 3 s depois da queda antes de mostrar "Reconectando…" e, na volta, mostra "Conectado" por 1,5 s. Não precisa de `<.toaster>`, mas precisa do `base.js` (vem com `import {Hooks, DOM} from "ledger_ui"`) e de estar dentro da LiveView. O toast imediato de antes continua em `variant="toast"` (com `title`, `description` e `color`): quem quer o comportamento antigo passa esse attr. `position` sem valor agora é a base da janela (faixa fixa); `"inline"` a deixa onde foi escrita.
- **`shell layout="aurora"`: a grade mudou.** A coluna do menu é a variável `--lu-rail-w` (64px com rail `compact`, 232px com `expanded`, `--lu-rail-collapsed-w` recolhido) e a troca é animada em `grid-template-columns` (200 ms; nada com movimento reduzido). Quem sobrescrevia `grid-template-columns` do shell aurora deve conferir.

### Novidades

- **Shell persistente:** `shell layout="aurora"` ganha `sticky` (o cromo num LiveView sticky) e há o novo `shell_main/1`, a página sem o cromo, com `focus_on_patch` (foco no título depois de navegar), `scroll_memory` (rolagem lembrada por rota) e `contain` (ligado por padrão: `contain: layout paint` no `<main>`). Hooks novos: `LedgerUI.ScrollMemory` e `LedgerUI.FocusOnPatch`.
- **Transição de página (View Transitions):** opt-in com `<html data-lu-transitions>`. O painel `[data-part=shell-main]` é `lu-main` (o antigo esmaece, o novo sobe 8px) e a aba ativa das `folder_tabs` é `lu-tab` (desliza). Com `dom: DOM` no `LiveSocket` a transição abre quando a resposta chega. Tema: `::view-transition-*`, keyframes `lu-in`/`lu-out`.
- **Navegação otimista (`LedgerUI.ActiveLink`):** o item do menu é marcado no `pointerdown` (o ativo passa a ter `data-state="on"`); uma navegação com mais de 150 ms ganha uma linha de 2px no topo do `shell-main` (`[data-part=shell-progress]`); a marca volta em erro, em `lu:revert` ou depois de 8 s.
- **`lu:revert`:** contrato para desfazer um estado otimista: `push_event(socket, "lu:revert", %{id: id})` dispara o evento no elemento (ou no `window`, sem `id`) e roda o comando do `data-lu-revert`.
- **`rail`: `prefetch`.** Depois de 80 ms de hover ou foco num item com destino o hook manda `"lu:prefetch"`; desligado com `saveData`. O contrato do `handle_event` está no guia.
- **`folder_tabs`: `persist` e `view_transition`.** `persist` guarda a aba escolhida em `sessionStorage`, por rota e `id`; `view_transition={false}` tira o `view-transition-name: lu-tab` da aba ativa (o nome tem de ser único na página). `hooks/persist.js` exporta `load`/`save`.
- **`sidebar`: `hotkey` nos itens.** `hotkey: "g c"` (em `nav`, `children` ou `<:item>`) abre o item pelo teclado; sai como `data-lu-hotkey` no link, em todos os formatos. No aurora, `Home`/`End` vão ao primeiro e ao último item.
- **`hotkey/1`: sequências.** `keys` aceita sequências (`"g c"`) além de combinações; `hooks/hotkey.js` exporta `parseSequences`, `tracker` e `linkHotkeys`.
- **`page_trail`: `nav`.** Com `variant="menu"` e o `nav` do `sidebar/1`, a página cujo item tem `hotkey` mostra as teclas no menu.
- **Tema: `.lu-enter`.** Entrada animada de itens de lista e de stream com `@starting-style` (a única classe `lu-*` do kit); respeita `prefers-reduced-motion`.

### Melhorias

- **`rail` `variant="expanded"` recolhe sem hook:** com `data-collapsed` num ancestral vai a 64px; rótulo e contagem ganham `data-part="rail-label"`/`"rail-meta"` e somem com `opacity` + `clip-path` (continuam no DOM, então os nomes acessíveis ficam).
- **`sidebar` `format="aurora"`:** os rótulos somem com `opacity` + `clip-path` ao recolher, sem animar largura.
- **CONVENTIONS:** nova seção "Estado de UI no cliente, dados no servidor".

### Correções

- **Tema:** o `view-transition-name: lu-tab` vem só da classe que o `folder_tabs` põe na aba ativa; não há regra global que anule o `view_transition={false}`.

## 0.18.2 — 2026-12-04

### Novidades

- **`<.pillbox>` (#162):** desenha a `description` das opções em segunda linha (`text-xs text-muted`) e aceita o slot `<:option>`; o `hint` da opção segue como selo à direita.
- **`<.pillbox>` (#162):** `search={false}` (ou `"none"`) tira o campo de busca do painel; o padrão continua `"panel"`.

### Correções

- **`<.modal>` (#160):** no layout padrão, o corpo rola (`min-h-0 flex-1 overflow-y-auto`) e cabeçalho e rodapé ficam fixos quando o conteúdo passa da altura.
- **`sidebar format="aurora"` (#161):** o cartão de navegação usa barra de rolagem fina na cor do tema e não mostra barra no trilho recolhido, mantendo a rolagem.

## 0.18.1 — 2026-12-03

### Correções

- **Toast (#122):** a pílula de status que some em menos de 7 s ganha botão de fechar, para ser dispensada pelo teclado (`close: false` desliga; o fim automático de uma pílula de progresso não ganha o botão).
- **Toast (#122):** a barra de passos desenhada pelo hook ganha `role="progressbar"` com nome e valores.
- **`time_picker` (#122):** ao abrir, a lista rola até o horário atual ou o mais próximo da grade, o mesmo que recebe o Tab.

### Documentação

- **`table`/`data_table` (#122):** `scroll_label` documentado (região focável por teclado, exigida pelo axe `scrollable-region-focusable`), com exemplo.

## 0.18.0 — 2026-12-03

### Novidades

- **`chart/1` (#158):** `plotOptions.bar.columnWidth` (percentual) e `plotOptions.bar.maxColumnWidth` (teto em px, `false` sem teto) são respeitados em barras empilhadas e agrupadas; `area: true` / `type: "area"` por série. `bar_chart/1`: `tones` (`warn`, `muted`, `pos`, `neg`, `accent`; ou `tone:` no item) e `value_labels`. `line_chart/1`: `bands` (`%{from, to, tone}`).
- **`ai_proposal` (#155):** novos attrs `edit_disabled`/`approve_disabled`/`reject_disabled` e `edit_title`/`approve_title`/`reject_title` nas ações do rodapé.
- **`ai_proposal` (#156):** em pt_BR mostra "Recusar" em vez de "Rejeitar"; novos attrs `reject_label`, `approve_label` e `edit_label`.

### Melhorias

- **`sidebar` `format="aurora"` segue a prancha (#142):** recolhido com 76px (padding 16px 10px, cartões com raio 18px, 40px entre marca e navegação); aberto com 256px, margem esquerda de 16px e um único cartão de vidro com raio 20px, itens com raio 12px; `collapsed_width` passa a valer no aurora. **Muda o visual:** o recuo de ícones, títulos e filhos do aurora mudou.
- **`sidebar` aurora (#151):** itens de grupos `footer: true` vão para o cartão do usuário, acima do avatar.

### Correções

- **`shell` com `format="aurora"`:** `--lu-sidebar-w` passa a 272px aberto (256px + 16px de margem, segue `--lu-sidebar-open-w`) e 76px recolhido (segue `--lu-rail-collapsed`), então o `bulk_bar offset="auto"` centraliza certo na área principal.
- **`card_table` (#154):** o painel de detalhes mede o espaço dentro da bandeja e abre para cima quando não cabe embaixo, em vez de ser cortado pelo overflow.
- **`prompt_suggestions` (#157):** perdia o texto no navegador (`phx-value-value` virava vazio pelo `el.value` do `<button>`); o botão agora leva o atributo `value` nativo.
- **`select multiple` com `placeholder`: zerar a seleção não falha mais (#159):** desmarcar a última opção (clicar nela de novo, no X do chip ou em limpar) lançava `NotFoundError` em `renderControl()`, porque o nó de referência do `insertBefore` era o campo de busca do painel (fora do controle). O `<select>` oculto não era sincronizado, o `input` não saía e o hook ficava dessincronizado. Agora o placeholder volta ao controle com a seleção vazia, como o servidor o desenha, com a busca no controle, no painel ou sem busca.

## 0.17.2 — 2026-11-29

### Melhorias

- **`sidebar`: acordeão nos grupos e itens com `children`:** abrir um grupo colapsável (clique ou teclado) fecha os outros grupos abertos do menu, e abrir um item com `children` fecha os demais itens com `children` abertos do menu inteiro, mesmo em seções diferentes (nunca os ancestrais/descendentes). Fechar não abre nada. Vale para `sections`, `tree`, `nested` e `aurora` expandido; no `aurora` recolhido (submenus flutuantes) nada muda. Com `persist_groups`, os irmãos fechados são salvos como fechados, e ao restaurar um estado antigo com mais de um irmão aberto (sem grupo/pai ativo) só um grupo e um item com `children` ficam abertos por menu (o último escolhido, senão o primeiro da página). Os fechamentos são "grudados" como as demais escolhas, então um patch do LiveView não os reabre. O HTML do servidor não muda.

## 0.17.1 — 2026-11-29

### Correções

- **`sidebar`: só o grupo ativo fica aberto:** quando um grupo contém o item ativo (`current` / `active`), todos os outros grupos colapsáveis começam fechados, mesmo com `open: true`, e o ativo começa aberto; o mesmo vale para itens com `children` (só o ramo ativo). Sem grupo ativo nada muda (`open` / padrão). No cliente, `restoreGroups()` não reabre um grupo/pai não ativo guardado em `persist_groups` quando há um ativo, e ao trocar de rota o grupo que passou a ser ativo abre e os demais fecham (o estado "grudado" do grupo antigo é descartado); abrir outro grupo no clique continua livre. Vale para `sections`, `tree`, `nested`, `rail` e `aurora`.

## 0.17.0 — 2026-11-29

Inclui a 0.16.2 (`stat_group` elevado dentro de `drawer`/`modal`), que foi marcada (tag) mas não publicada no Hex; a 0.17.0 a substitui.

### Sidebar aurora: medidas e vidro da prancha (#142)

- **Vidro do canvas (muda o visual)**: tokens novos `glass` e `glass-line` (`bg-glass`, `border-glass-line`): claro `rgba(255,255,255,.5)` / `.85`, escuro `rgba(40,38,42,.55)` / `.07` (antes `bg-panel/50`, `rgba(29,28,31,.5)` no escuro). Valem para os cartões do `sidebar` aurora, do `rail` e da coluna `:aside` do `shell` aurora. Regere o tema.
- **`collapsed_width` vale no aurora**: largura recolhida (padrão 64px) e padding lateral `(largura - 54px) / 2` (5px a 64, 11px a 76); os cartões ficam com 54px e os ícones centrados. A largura aberta (padrão 248px) lê `--lu-sidebar-open-w`; o corpo do `peek` fica 16px mais largo que ela.
- Sem mudança: raio do item (já 12px, igual ao canvas). Cartão único aberto, margem de 16px e deslocamento de 40px no recolhido não existem no canvas G13 e ficam no app.

### Correções

- **`stat_group`/`stat_item` em contêiner estreito (#148):** valores grandes (`R$ 3.120`) não invadem mais a coluna vizinha. O grupo é um contêiner (`@container/sg`) e, abaixo de 30rem (480px), quebra em 2 colunas (`stat-grid` interno, com a divisória ajustada); o item é um contêiner (`@container/si`) e a fonte do valor (32px) desce para 26, 21 e 17px conforme a coluna estreita. Em contêineres largos o visual é idêntico. O quadro e os atributos `data-*` ficam no `stat_group`; as colunas passam a um `div data-part="stat-grid"` dentro dele (`variant="tile"` não muda).

## 0.16.2 — 2026-11-29

### Superfície aninhada: `stat_group`

- **`stat_group` (variante `default`, com `card`)** dentro de um `data-surface="nest"` (`drawer`, `sheet`, `modal`) passa a `bg-raised`, `border-line-raised`, `shadow-raised` e raio de 16px (`in-data-[surface=nest]:`), como `card` e `mini_card`. Só o contêiner pinta: os `stat_item` não têm superfície própria, então não há pintura dupla. O ponto do `sparkline` usa o contorno `raised` ali dentro. `variant="sunken"`, `variant="tile"` e a linha solta (`card={false}`) não mudam. Os componentes são `stat_group`/`stat_item` (não há `stat_strip`/`stat`).

## 0.16.1 — 2026-11-29

Segue o #140 (0.16.0) com os valores exatos do quadro "Empenhos e Pedidos".

### Superfície aninhada (valores do quadro)

- **Tokens novos** (em todas as paletas e nos dois temas): `bg-nest` (corpo rebaixado de `drawer`, `sheet` e `modal`), `bg-raised` (card elevado dentro deles), `line-raised` (borda do card elevado) e `shadow-raised` (`0 1px 2px rgba(20,15,30,.05)`). Ledger/Aurora: `bg-nest` `#f6f4f7` / `#141316`, `bg-raised` `#ffffff` / `#212024`, `line-raised` `#ece9ee` (igual a `line`) / `#2f2d33`. Crepúsculo: `bg-nest` `#f1f1f8` / `#0a0e28`, `bg-raised` `#ffffff` / `#181d4a`, `line-raised` `rgba(40,50,110,.12)` / `rgba(170,180,230,.19)`. Classic: no claro `bg-nest` = `bg-tray` e `bg-raised` = `bg-panel`; no escuro derivados da escala `gray` (`gray-950` L 0.1876, `gray-900` L 0.249, `gray-800` L 0.2983). Utilitários: `bg-nest`, `bg-raised`, `border-line-raised`, `shadow-raised`.
- **`drawer`, `sheet` e `modal`:** o quadro (e o corpo, que herda) usa `bg-nest` (antes `bg-tray dark:bg-page`) e leva `data-surface="nest"` (também no `layout="page"`). Rodapé inalterado: `bg-tray` no padrão e `bg-panel` no `layout="page"`, uma faixa que acompanha o corpo.
- **Regra:** `card` (bandeja, superfícies `default`/`page` e o composto com `body`, incluindo `card_body`/`card_header`), `card_table` e `mini_card` dentro de um `data-surface="nest"` (variante `in-data-[surface=nest]:`) passam a `bg-raised`, `border-line-raised`, `shadow-raised` e raio de 16px (`rounded-2xl`; no `card` composto só nos tamanhos `md` e `lg`). Um card dentro de outro card dentro do quadro também casa com a regra. Campos (`input`, `field_box`) seguem em `bg-panel`: direto no corpo sobem sobre o `bg-nest`, e dentro de um card ficam um pouco mais escuros que ele, como um campo rebaixado.

## 0.16.0 — 2026-11-29

### Correções

- **`sidebar`: a escolha de recolher/expandir persiste nos dois sentidos.** `collapsed` passa a ser só o estado inicial de um navegador sem escolha salva; com `persist` (padrão), o valor salvo em `localStorage["ledger-rail"]` (`"1"` ou `"0"`) vence, também para expandir um menu que o servidor renderiza recolhido (`collapsed={true}`). Antes só o `"1"` valia, e só com o servidor expandido. Um patch que não muda `data-lu-collapsed` nunca reverte a escolha; se o servidor muda o valor, ele continua vencendo.
- **`sidebar_script/1`:** também grava `data-expanded` no `<html>` quando o salvo é `"0"`, e o visual recolhido do `format="aurora"` cede a ele (`not-in-data-[expanded]`), então o primeiro paint segue a escolha nos dois sentidos, sem piscar. O hook remove `data-expanded` ao montar. Sem escolha salva o HTML é o mesmo de antes.
- **`avatar` com `src` e nome/iniciais:** as iniciais (ou o slot) ficam sob a imagem e a `<img>` passa a `alt=""`, com o nome acessível no `<span role="img" aria-label>`. Uma imagem que falha (URL quebrada) não pinta nada e as iniciais aparecem, em vez do texto alternativo. Sem nome, iniciais ou slot o HTML não muda. Uma imagem PNG com transparência deixa as iniciais aparecerem por baixo.

### Superfície aninhada

- **`drawer`, `sheet` e `modal`:** o quadro (e o corpo, que herda) passa de `bg-panel` para `bg-tray dark:bg-page` (também no `layout="page"`). Um `card`, `panel`, `card_table` ou campo dentro deles (que seguem em `bg-panel`) agora sobe um nível, como na página sobre o `bg-app`, em vez de ficar da mesma cor do contêiner e só separado pela borda (#140). Rodapé padrão (`bg-tray`) e cabeçalho acompanham o corpo; o rodapé do `layout="page"` segue `bg-panel`.

### Abas-pasta (v2)

- **`<.folder_tabs>`:** abas-pasta do canvas "Refino das abas-pasta (v2)". Os tons são calculados na própria aba, relativos ao painel: a 1ª inativa é `color-mix(in oklab, var(--lu-bg-panel), var(--lu-ink) 4%)` (4,5% no escuro), levemente mais clara que as demais, o hover 1,5% (8% no escuro) e da 2ª inativa em diante o tom é translúcido, `color-mix(in oklab, var(--lu-ink) 5%, transparent)` (4% no escuro), então o fundo aparece por trás. Cada aba da 2ª inativa em diante é recortada (`clip-path`) pela curva da aba anterior para a de trás não aparecer.
- **Curva e preenchimento:** a curva é a original do kit; o preenchimento da aba ativa e da 1ª inativa (opacas) desce 1px abaixo da base para cobrir a emenda com o painel em zoom do navegador. As translúcidas terminam na base, para não deixar uma linha sobre o painel.
- **Foco e acabamento:** sem sombra e sem contorno. Cada aba tem um segundo `<path>` aberto (topo e curva, sem a base) que só leva o anel de foco (`focus-ring`, 2px), visível apenas em `focus-visible`. Contador redondo de 20px. Tamanhos, sobreposição e API iguais; a aba a partir da 4ª usa o tom 3.
- **Tokens:** `tab-1`, `tab-2` e `tab-hov` continuam definidos, mas o `folder_tabs` não os usa mais.

## 0.15.0 — 2026-11-29

### Contraste AA e foco

- **Tokens (paleta Aurora):** `muted` passa a `#716c76` (claro) e `#928c96` (escuro), texto com 4,5:1+; `subtle` passa a `#88848c` / `#746f79`, só para o que não é texto (3:1+). Novos `focus-ring` (anel sólido de foco, 3:1+ contra `panel` e `bg-app`), `neg-count` e `on-neg-count` (contador do sino e de alertas; o número sobre o rosa do escuro passa de 2,1:1 para 8,5:1). `classic` e `crepusculo` não mudam `muted`/`subtle`; ganham `focus-ring` (o accent opaco que já usavam), `neg-count` (o `neg` delas) e `on-neg-count`.
- **Foco:** um mecanismo só. Controles (botões, itens de menu, abas, chips, rail, sidebar, calendário, seletores...) usam `focus-visible:shadow-focus-control` (anel `focus-ring` de 2px com 2px de folga na cor do painel, sem halo, como no canvas); campos, `focus-within:border-focus-ring focus-within:shadow-focus-field` (borda e anel de 1px `focus-ring` + halo de 4px); itens cortados por overflow, `shadow-focus-inset`. Switch, range, rating e segmented usam `outline-focus-ring`. A base do tema ganha `:focus-visible { outline: 2px solid var(--lu-focus-ring); outline-offset: 2px }` para links e elementos soltos; `forced-colors` segue valendo.
- **`subtle` só para o que não é texto:** o texto legível que usava `text-subtle` passou a `text-muted` (rótulos de ajuda do `form`, `select` e `autocomplete`, afixos do `kpi_card`, `stat`, `timeline`, `step_group`, datas fora do mês do `calendar` e `date_picker`, `text color="subtle"`); `subtle` fica em ícones, traços e sparklines.
- **Contadores:** contador do sino (`navbar_bell`), do `notification_center`, do rail/sidebar, do `fab`, do `command_palette` e do `tag`, a contagem do `badge` (`error`) e o `step_group` falho usam `bg-neg-count text-on-neg-count`.
- **Placeholder:** usa `muted` (a opacidade de 85% dos campos saiu, para não baixar o contraste).
- **`ring_month`:** geometria do board novo (raios de r 78, 52 de comprimento máximo), folga real de 3px entre os segmentos de um raio (as pontas das cápsulas recuam 5,5, não 4,5); segmento curto demais para virar cápsula (menos de 12 unidades) se junta ao maior do dia, sem pontos soltos; o círculo de ritmo não dá mais a volta quando o ritmo passa de 100% num mês fechado (fica no fim da trilha).

### Paridade visual

- A paridade passou a medir contra a camada Aurora do canvas (marcação legada mais a folha Aurora dos boards) e caiu de 672 para 493 células fora do limite. Correções que ela achou no kit: painéis de `dropdown`, `select` e `time_picker` com 6px de padding (eram 5px); botão `xl` com raio 16 (a escala nova tinha levado a 20); swatches do `color_picker` md r8 e lg r10; botões de ícone da página de erro e da central de notificações com 32px.

## 0.14.0 — 2026-11-28

### Gráficos de operação

- **Paleta de séries:** tokens `--lu-series-1..5` (menta, violeta, amarelo, rosa, azul; par claro e escuro, valores do board de operação; o azul é do kit) e os utilitários `bg-`, `text-`, `fill-` e `stroke-series-N`. As paletas `classic` e `crepusculo` os derivam das próprias cores de gráfico (`chart-1`, `violet`, `chart-3`, `chart-4`, `info`).
- **`<.ring_month>`:** o mês em anel, desenhado no servidor: um raio por dia empilhado por série (até 5), dias futuros em cinza com o valor do mês passado, anel externo com a parte de cada série, círculo do ritmo e selo no centro ("Abaixo do ritmo", "No ritmo", "Meta batida"). O centro é o tooltip: passar o mouse ou focar num raio mostra o dia (total, série líder, variação contra o mesmo dia do mês passado; "Ainda contando" hoje, "Previsto" nos dias futuros) e numa série do anel acende só ela. É CSS puro (`:has()`); o hook `LedgerUI.RingMonth` cuida do teclado (setas, Esc) e da ligação com a lista de origens (`breakdown_list ring={id}`). `progress_only` mostra só o progresso. `role="img"` com resumo e tabela oculta com os valores por dia.
- **`kpi_card`:** novos attrs `subtitle` (linha muda sob o rótulo) e `suffix` (texto pequeno após o valor, `de 29`) e slots `:viz` (mini gráfico), `:legend` (pontos com texto no rodapé; `tone`, `label`, `shape`), `:status` (ao lado do valor) e `:detail` (linha entre valor e gráfico). Sem eles o HTML é idêntico ao anterior.
- **Mini gráficos para os KPIs:** `tick_strip` (um traço por item, cor pelo status), `target_sparkline` (linha com meta tracejada, rótulo e pontos fora da meta em `warn`), `segment_bar` (barra dividida por segmentos com tom) e `countdown_bar` (fração restante). SVG/HTML no servidor, `role="img"` com `aria-label` traduzido.
- **Listas:** `breakdown_list` (ícone, rótulo, % e detalhe, valor, variação com seta, linha de total; `ring` liga as linhas a um `ring_month`) e `rank_list` (thumb, nome, valor · unidades, variação, cabeçalho com ação e rodapé).

### Direção Aurora

- **Sidebar recolhível (`<.sidebar format="aurora">`):** a navegação Aurora com dois estados, aberta (248px: marca com subtítulo, busca com atalho, grupos que abrem e fecham pelo título, contadores, filhos recuados com linha guia que o filho ativo pinta, usuário no rodapé) e recolhida (rail de 64px com os ícones na mesma coluna, prévia no hover, submenu flutuante para quem tem filhos). Lê os mesmos dados de `nav` dos outros formatos, com as chaves novas `preview: %{title:, description:, image:}` e `alert`, e os attrs `search`, `peek` e `peek_delay`; os formatos existentes renderizam igual. O botão, Ctrl/Cmd + B e `rail_toggle/1` trocam o estado sem ida ao servidor (o `LedgerUI.Sidebar` ganhou submenu, `peek` e setas; o `LedgerUI.RailPreview` aceita `data-lu-when="collapsed"`), a escolha e a de cada grupo (`persist_groups`) ficam no navegador, e `<.sidebar_script />` no `<head>` aplica `data-collapsed` no `<html>` antes do primeiro paint, sem piscar. Cabe no slot `:rail` de `<.shell layout="aurora">` e o painel acompanha a largura.

## 0.13.0 — 2026-11-28

### Direção Aurora

Nova pele padrão do kit (referência: página 18 do canvas e boards de shell, rail, abas-pasta e Atalhos). A pele anterior continua disponível com `data-palette="classic"`.

#### Mudanças que pedem atenção ao atualizar

- **Paleta padrão:** neutros tingidos de ameixa, accent menta, ação principal em ameixa (`inverse`), amarelo de destaque. Quem quer o visual anterior põe `data-palette="classic"` no `<html>`: as 113 variáveis de cor e sombra resolvem para os mesmos valores de antes (conferido no Chromium, claro e escuro).
- **Raios:** a escala passa a 6/8/12/16/20/24 (`rounded-xs` a `rounded-2xl`) em todas as paletas, inclusive `classic` e `crepusculo`.
- **Contraste da paleta Aurora:** `subtle` (placeholder) fica entre 2,0 e 3,3:1, `muted` no claro entre 3,2 e 3,6:1, branco sobre a menta 2,7:1 (`accent-500`) e 4,35:1 (`accent-600`). O anel de foco é translúcido; o indicador de foco dos campos é a borda `ink-2`. Quem precisa de AA estrito usa `classic`.
- **Campos:** altura 40px (sm 36, lg 44), raio 12 (lg 14); foco com borda `ink-2` e anel de 4px.
- **Botão neutro sólido** vira `inverse` (ameixa); o outline neutro é o secundário (panel com borda `line-strong`).
- **KpiCard:** o ícone passa a ser neutro (círculo com anel, sem fundo) por padrão; para o fundo verde anterior, `icon_tone="acc"`.
- **`navbar_bell`:** o ponto passa a ser `pos` por padrão (o contador continua `neg`).
- **Tooltip e toast** usam o token novo `tip` no lugar de `ink`/`navy`.
- **Sidebar padrão** (inclusive `floating`) fica sem fundo próprio, para deixar ver o `bg-app` da página.

#### Tokens

- Novos: `highlight`, `highlight-ink`, `tip`, `tip-glass` (vidro da prévia do rail), `bg-app` (gradiente de fundo da aplicação), `tab-1`, `tab-2`, `tab-hov`; utilitários `bg-app`, `bg-highlight`, `text-highlight-ink`, `bg-tip`, `bg-tip-glass`, `fill-tab-*`.
- Paleta nova `classic` (a anterior). O gerador do tema reproduz os hex da especificação sem desvio (antes a média de croma por degrau errava até 4 níveis).

#### Componentes novos

- **`rail/1`:** navegação flutuante em três grupos de vidro (`variant` compact/expanded, `shape` rounded/pill), item com alerta, contador e desabilitado, prévia por item (`preview_title`, `preview_description` e o corpo do item como miniatura) aberta após 150 ms pelo hook `LedgerUI.RailPreview`, com `aria-describedby`; no celular vira barra inferior.
- **`rail_user_menu/1`:** avatar com o menu da conta (perfil, configurações, tema e sair).
- **`folder_tabs/1`:** abas em formato de pasta (md e sm), com contador, ícone, excesso em `+N`, troca por `on_change` ou `patch`, ARIA e teclado.
- **`navbar_fullscreen/1`:** botão de tela cheia da cápsula com `aria-pressed`.
- **`shell/1` com `layout="aurora"`:** grade rail, painel e aside sobre `bg-app`, com os slots `:rail`, `:tabs` (as `folder_tabs` fundidas ao painel, que vira o `tabpanel`) e `:aside` (coluna de vidro de 440px), e os attrs `tabs_id`, `tab` e `aside_label`. Os demais layouts renderizam exatamente como antes (1 768 chamadas comparadas).

#### Componentes alterados

- **Button:** `color="highlight"`; raios 10/12/14 por tamanho; sem sombra.
- **Card, KPI, tabelas, mini_card, stat:** raio 18; rótulos sem caixa alta. **KpiCard** com `tone` (`default`, `highlight`, `dark`, `positive`), valor 32px/500 e botão de seta redondo.
- **IconFrame:** círculo de 36px com anel `line-strong`; os tons mantêm o fundo suave.
- **Chips dentro de campos** acompanham o formato do campo (r8, r9 no lg, redondo no pill). Tag r8, Chip r10, Checkbox r5.
- **Segmented e Tabs `boxed`:** trilha `tray`, item r9, contador redondo de 20px.
- **Dropdown, menu e paleta de comandos:** item r10. Tooltip r10, toast r14, modal e drawer r24.
- **Navegação lateral:** item ativo em `panel` com anel e `shadow-xs`.
- **`navbar_cluster`:** cápsula r12, filhos r8, busca em `tray`, ícones de 18px; corrigido o desalinhamento dos ícones causado por um pseudo-elemento vazio; o contador do sino fica no canto superior direito, fora do ícone.
- **`page_trail`:** `variant="menu"` (botão Atalhos com contador, menu de 330px, fixar e desafixar a página, limite com aviso) e `variant="inline"` (o padrão atual); atalhos Mod+1 a 6 no hook (`hotkeys={false}` desliga).

### Auditoria da 0.12.0

Resultado da auditoria ponta a ponta da 0.12.0 (índice em #132). Tamanhos de diff são o JSON do LiveView sem compressão; tempos no navegador são do Chromium.

#### Mudanças que pedem atenção ao atualizar

- **Id padrão dos campos (#118):** uma regra única (`id`, depois `field.id`, depois o `name` sem colchetes). `name="user[role]"` passa a gerar `id="user-role"` (antes `user[role]`, `user-role-` ou `lu-pw-user-role`, conforme o componente). `date_picker`, `datetime_picker`, `time_picker`, `number_input`, `range`, `color_picker`, `signature_pad` e `rating` interativo sem `id` nem `name` levantam `ArgumentError` em vez de repetir um id fixo.
- **`keep-*` (#123):** os atributos `keep-*` saíram do HTML dos componentes e deixaram de ter efeito, inclusive em markup da própria aplicação. O estado do cliente sobrevive ao patch pelos comandos do LiveView 1.2 (`ignoreAttributes` e comandos sticky). O passo `dom: {onBeforeElUpdated}` da instalação deixou de ser necessário: `DOM.onBeforeElUpdated` segue exportado, sem fazer nada, e o evento interno `lu:sync` foi removido.
- **`%JS{}` em `on_*` que só aceita nome de evento (#119):** levanta `ArgumentError` (antes o evento saía com o JSON como nome). Vale para chart, persist, calendar, flow, filter_menu, page_trail, command_palette, placement_stage, theme_picker, `on_search`, `on_load_more`, `on_collapse` e outros.
- **Diálogos com `<:header>` (#114):** `modal`, `drawer` e `sheet` põem `id="<id>-title"` no contêiner do header. Se o seu header já tinha um elemento com esse id, remova-o.
- **Attrs de slot obrigatórios (#119):** `bar_list <:item>` (`label`, `value`, `amount`), `progress_stack <:segment>` (`value`) e `flow <:node>` (`id`) viram aviso de compilação em vez de `KeyError`.
- **HTML que mudou sem mudar o visual:** `role="option"` e ids nas opções de `select`, `pillbox` e `tags_input`; classe da opção de `autocomplete`, `tags_input` e dos dias e horários dos pickers no contêiner; `switch` com `role` no checkbox (ou `<button>` sem `name`); pager padrão da `data_table` com `<button>`; `tree/1` sem chevron nem `aria-expanded` nas folhas; ordem dos atributos em `heading`, `text` e nos componentes de link; `name` dos pickers em `data-lu-name`.
- **Cores (#116, #117):** anel de foco opaco (`--lu-focus` passa de 1,4:1 para 4,5:1 ou mais) e `--lu-subtle`, placeholder e tons da paleta crepúsculo clara a 4,5:1 ou mais. Com a Aurora como padrão, isso vale para as paletas `classic` e `crepusculo`.

#### Desempenho

- **Tabela:** troca de página com seleção 278 KB para 113 KB com 100 linhas (#93); linha com raiz única, uma célula alterada em 500 linhas de 27 ms para 8 ms no cliente (#127); `select_sync="client"` pinta a seleção de uma tabela em stream no navegador, sem `stream_insert` (marcar uma linha: 9,9 KB para cerca de 200 B) (#100); `on_viewport_top` e `on_viewport_bottom` para scroll infinito com a página ou o wrapper rolando, inclusive com `row_groups` (#101).
- **`cx/1` sem regex (#94):** sidebar de 10 itens 429 para 213 µs, 100 ícones 902 para 345 µs, 100 avatares 4,9 para 2,1 ms. `phone_input` ordena os países uma vez por locale; `Select.Options.normalize/1` duas a três vezes mais rápido.
- **Tag estática em vez de `<.dynamic_tag>` e `<.link>` (#97):** quando só o corpo muda, `heading` e `text` 152 para 23 B, `<.button navigate>` 796 para 42 B, `rail_link` 773 para 17 B, `tabs` 831 para 87 B, e o mesmo em mais de 30 componentes de link.
- **`settle` onde faltava (#95):** tooltip 1 424 para 470 B, `command_palette` (`placeholder`, 10 itens) 6 347 para 48 B, `line_chart` 3 659 para 41 B, `status_toast` 1 791 para 35 B, range 507 para 127 B, rating 2 302 para 251 B.
- **Campos por tecla (#96):** rating 2 365 para 670 B, `date_picker` 3 488 para 1 189 B, `datetime_picker` 9 414 para 3 033 B. `input` (654 B), `otp_input` e `password_input` não mudaram: ver "Em aberto".
- **HTML do primeiro render (#98):** `autocomplete` com 100 opções 58 para 30,5 KB, `tags_input` 51 para 23 KB, `datetime_picker` 36 para 23 KB, `date_picker` 14,7 para 11,7 KB.
- **`notification_center` (#99):** linha por componente com `:key`; com 20 itens, inserir no topo 5,9 para 1,3 KB e marcar como lida 5 164 para 205 B. `items` aceita stream.
- **`pixel_card` (#130):** a matriz de 560 células nasce no primeiro hover ou foco e só anima com o cartão ativo.
- **Hooks (#123, #131):** `DOM.onBeforeElUpdated` deixa de custar 10% a 13% de cada patch; `select`, `autocomplete`, `tags_input`, `range`, `color_picker` e `signature_pad` não deixam listener em `document` ou `window` em repouso.

#### Novidades

- **`LedgerUI.Wrap.call/3` (#102):** embrulha um componente do kit preservando o rastreamento de mudanças (wrapper de badge 389 para 24 B; de `card_table` com 25 linhas 15 KB para 455 B). Configs `:color_aliases` e `:defaults`, lidas em compilação. `dropdown_item` com `icon_name` e `two_line="auto"`, `avatar` com `size` em pixels, `empty_state` com slot `:actions`.
- **`LedgerUI.Remote` (#106):** `attach/3` e o attr `remote` em `select`, `autocomplete` e `pillbox`: busca no servidor, "carregar mais" e rótulos dos selecionados sem `handle_event` na tela.
- **Hook `LedgerUI.ActiveLink` (#105):** o cliente marca o item ativo do menu pelo caminho (`active_link` no contêiner, `match` ou `match_path` nos itens). Menu num LiveView sticky não é reenviado na troca de rota.
- **`sort_patch` (#103)** em `table`, `card_table` e `data_table`: a ordenação vai para a URL.
- **`portal` (#110)** opt-in em `modal`, `drawer` e `command_palette`.
- **`mix ledger_ui.doctor` (#104):** aponta, com arquivo e linha, o que o app pode apagar ou trocar (rótulos redundantes, `:for` sem `:key`, wrapper com `{@rest}`, import do bundle inteiro, endpoint sem `compress`).
- **`config :ledger_ui, debug_annotations: false` (#108)** tira o kit das anotações de debug do HEEx em dev.
- **`tone` com nomes longos (#119):** `success`, `error`, `warning` e `accent` valem como alias dos curtos.

#### Acessibilidade

- `select`, `pillbox` e `tags_input` com `listbox`/`option` e `aria-activedescendant` (#112); rótulo ligado ao controle em `number_input`, `time_picker`, `autocomplete`, `color_picker`, `rating`, `signature_pad`, `tags_input` e pickers (#113); `switch`, pager da `data_table` e nome dos diálogos (#114); `tree/1` e teclado completo do treeview (#115).
- Foco visível em `forced-colors`, estado de `switch`, `segmented` e `checkbox` em alto contraste, e `prefers-reduced-motion` no tema (#116).
- Toast pausa em foco e a barra de passos tem nome; Tab num dropdown aberto fecha o menu; alvos de toque de 24 px (#122). Anel de foco dos campos com erro com contraste de 5,0:1 ou mais (#116).

#### Correções

- Popover, tooltip, collapse e `fab_dial` não fecham quando o componente re-renderiza; `aria-expanded` de autocomplete e pickers em dia; rolagem do `time_picker` e foco da busca do select preservados (#128).
- `otp_input`, `number_input`, `range`, `rating` e `color_picker` mantêm o valor escolhido no cliente quando o servidor não mudou o valor (#129).
- Modal e drawer abertos por `LedgerUI.open(socket, id)` não fecham no patch seguinte, e um modal fechado com Esc não reabre (#123).
- `data_table` com `page_size={0}` (#122); `context_menu` com todos os itens desabilitados; `<form phx-change>` sem `id` em `conversation_list` e `auth_page` (#108).
- `data-lu-config` com chaves em ordem fixa, igual em qualquer VM (#109).

#### Documentação e testes

- Guias novos no HexDocs: "LiveView eficiente" (26 regras com fontes) e "Cromo persistente: um ShellLive sticky" (#111, #105); `UPGRADING.md` (#104); README com Requisitos, "Embrulhando um componente" e exemplos completos (#120); CONVENTIONS com as duas formas de valor derivado (#107).
- A skill gerada traz as regras de desempenho (#103).
- Testes JS de 204 para mais de 470, com jsdom como dependência de desenvolvimento e falha no CI quando falta (#121); teste estrutural de acessibilidade em todo componente; guarda de slots; canário para as APIs internas do LiveView e job semanal contra o `main` do LiveView (#107).
- `assets/css/ledger_ui.css` segue 100% gerado, com teste que acusa divergência.

#### Em aberto

- `input`, `otp_input` e `password_input` ainda reenviam a classe a cada tecla (654, 2 879 e 1 842 B). A saída é marcar o erro por `aria-invalid:` em vez de trocar a classe, o que muda o HTML e pede conferência visual (#96).
- `radio_group` tile e `checkbox_group` reenviam a classe dos itens (#95).
- Linha com `:expand` ou painel sobre lista, fora de `row_groups`, não tem raiz única: numa lista longa use `row_groups={true}` (500 linhas, uma célula alterada: 60 ms e 2,2 MB contra 13 ms e 49 KB por patch no cliente) (#127).
- O axe `target-size` ainda acusa o checkbox do treeview: a área clicável é de 24 px, a caixa visual é de 18 (#122).
- Não verificado em Safari, Firefox nem com leitor de tela.

## 0.12.1 — 2026-11-28

### Correções

- **Regressão da 0.12.0 na tabela (#90):** em `<.table rows>`, `<.card_table>` e `<.data_table>`, o corpo de `<:col>`, `<:action>`, `<:expand>`, `<:detail>` e `<:edit>` que lê um assign do pai sem passar pela linha (`{@moeda}`, `:if={@pode_editar}`) ficava com o valor antigo quando esse assign mudava. Colunas que só usam dados da linha não eram afetadas. Os tamanhos de diff da 0.12.0 continuam os mesmos.
- **Slots que ficavam velhos (#91):** `dropdown_item <:icon>`, `sidebar`/`shell <:mobile_drawer>`, `sidebar <:view>`, `calendar <:event>` e o `name` de `tabs <:panel>` não refletiam a mudança de um assign do pai. Um teste novo percorre todo slot declarado de todo componente e falha quando o patch aplicado difere do render novo.
- **`theme_switch` (#124):** o listener de `matchMedia` não era removido em `destroyed` e segurava a página anterior na memória a cada navegação.
- **`treeview` (#125):** `TypeError` em `updated()` com itens sem `id`, que interrompia o `updated` dos hooks seguintes no mesmo patch.
- **`sidebar` (#126):** no celular, o botão de menu sumia depois do primeiro patch do servidor; o hook o recria e mantém `aria-expanded` em dia.
- **`timer` e toasts com `%JS{}` (#92):** `<.timer on_finish={JS.push(...)}>` e `send_toast(..., action: %{js: ...})` passam a serializar o comando pela API pública do LiveView, por um helper único.

### Segurança

- **`theme_script` (#133):** os valores de `theme` e `default` entravam no `<script>` sem escapar `</script>`. Só era explorável quando a aplicação passava ali um valor que não controla (paleta de tenant, parâmetro de URL). O HTML dos valores normais é idêntico. Um teste novo passa texto com marcação por todo attr de texto de todo componente.

### Requisitos

- Elixir `~> 1.20` e `phoenix_live_view` 1.2.13 ou mais novo (#92). A faixa anterior (`~> 1.16`, `~> 1.1`) não funcionava: `calendar` usa `Date.shift/2` (1.17), a serialização de `%JS{}` exige a 1.2, e os ganhos de diff da 0.12 só se sustentam a partir da 1.2.13. O piso de Elixir passa a ser o 1.20, que é a versão em que o kit é desenvolvido e testado.
- CI com matriz (piso e teto de Elixir e LiveView) e os testes JS com jsdom.

## 0.12.0 — 2026-11-27

### Desempenho

Diffs de atualização sem as classes e os ícones que não mudaram (#85). Medido com `Phoenix.LiveView.Diff.render` (aridade 4), sem compressão; o HTML renderizado é o mesmo byte a byte (2 562 chamadas comparadas antes e depois no primeiro lote, em `button`, `badge`, `input`, `select`, `autocomplete`, `modal` e nos componentes que tinham `{assigns}`; mais 5 665 no segundo lote, nos campos de formulário).

- **`LedgerUI.Helpers.settle/3`:** um valor derivado no corpo do componente (`assign(:cls, ...)`) era chave nova a cada chamada, então o LiveView reenviava a string de classes sempre que o componente era chamado de novo (por exemplo, quando só o slot mudava). `settle(assigns, changed0, cls: [:variant, :size, ...])` tira o derivado de `__changed__` quando nenhuma das fontes mudou. Primeiro lote: `button` (e `insight_button`), `badge`, `count`, `delta`, `input`, `Form.field` e as linhas de ajuda/erro, `select` (nativo e lista), `listbox`, `autocomplete`, `modal`.
- **Campos de formulário (segundo lote):** `settle/3` em `checkbox`, `switch`, `textarea`, `radio_group` (e `radio`), `segmented`, `number_input`, `pillbox`, `tags_input`, `phone_input`, `otp_input`, `password_input`, `date_picker` e `date_time_picker` (só `id`, `state` e o que não lê locale nem a data de hoje), e nas funções que preenchem `id`/`name`/`value`/`errors` a partir de `field` (`Form.lu_assign_field/1`, `Select.Options.resolve/3` e `resolve_field/1`). Texto, rótulo ou digitação não reenviam mais as classes da caixa, do controle e dos botões. Os textos que dependem do locale do processo (`config`/`text` do `number_input`, contador do `textarea`, lista de países do `phone_input`) só entram no `settle` quando o `locale` é passado como attr.
- **Sem `{assigns}` repassado:** as 27 chamadas `<.parte {assigns} />` (a busca por `{assigns}` achava 29: 2 eram comentários) a componentes privados (`button`, `insight_button`, `input`, `checkbox_group`, `color_picker`, `donut_chart`, `kpi_card`, `data_table`, `number_input`, `rating`, `range`, `toast_card`) passam só os assigns que usam. Repassar todos desligava o rastreamento: o SVG do ícone voltava junto com o texto do botão.
- **`:key` nas listas de opções** de `select` e `autocomplete` (chave repetida não quebra: a segunda ocorrência ganha o número). No `autocomplete` a classe de cada opção é literal no template (igual a `Options.item_class/0`, com teste), então não vai mais uma vez por opção.

| Cenário | Antes | Depois |
|---|---:|---:|
| Botão com ícone, troca do texto | 2 180 B | 45 B |
| Badge, troca do texto | 333 B | 27 B |
| Modal, troca do texto do corpo | 1 567 B | 38 B |
| Autocomplete, servidor devolve 20 opções | 10 164 B | 4 110 B |
| Formulário de 8 campos, 1 tecla | 1 008 B | 746 B |
| Formulário de 8 campos, 1 erro de validação | 13 269 B | 6 467 B |
| Formulário de 7 campos (checkbox, switch, textarea, radio_group, number_input, date_picker, tags_input), 1 tecla no textarea | 925 B | 645 B |
| Formulário de 7 campos, 1 erro de validação | 13 353 B | 8 134 B |

Nos campos ligados a `field={@form[:x]}` as classes que dependem do estado de erro continuam indo quando `field` muda (o LiveView não informa se os erros mudaram).

- **`toaster` sem reenviar `data-lu-cls` (#87):** o JSON de ~20 KB das classes do hook era recodificado a cada render e ia no mesmo atributo-mapa dos demais `data-lu-*`, então cada flash novo reenviava tudo. Agora é codificado uma vez em tempo de compilação, vai como atributo à parte (só no primeiro render) e `toaster` e `toast_card` usam `settle/3` nos assigns derivados. Flash novo no toaster: 20 422 B -> 154 B; render do toaster: 0,53 -> 0,10 ms; `toast_card` com título novo: 1 232 B -> 34 B. HTML igual byte a byte (405 casos), exceto a posição de um atributo extra passado por `rest`, que agora vem depois de `data-lu-cls`.
- **`<.table rows={lista}>` só reenvia as linhas que mudaram (#86):** o `<%= for row <- @rows %>` guardava `item`, `key`, `sel` e `rid` em variáveis locais, o que desligava o rastreamento por item: mudar 1 linha de 100 reenviava quase a tabela inteira. Cada linha agora é um componente privado (`trow/1`) seguido por `:key` (o `row_id`; sem `row_id`, ou com `row_id` repetido na lista, segue por posição, como antes). O que vale para todas as linhas (classes, colunas, slots, funções da tabela) vai num `ctx` que o `settle` da tabela (#70) tira do diff quando só as linhas ou a seleção mudam, e o que é da linha (`item`, `sel`, `editing`...) são as variáveis do `:for`, comparadas uma a uma: marcar uma linha reenvia só essa linha. `table_checkbox/1` também usa `settle/3`. Streams seguem como antes (`phx-update="stream"` e `row_groups` intactos); `card_table` herda o ganho. Tabela de 100 linhas (colunas, badge, link e seleção), diff sem compressão: 1 linha alterada 228 797 B -> 452 B, inserção no topo 232 490 B -> 4 562 B, ordem invertida 228 797 B -> 929 B, 1 linha removida 226 526 B -> 700 B, selecionar 1 linha 228 790 B -> 93 B; render+diff de 1 linha alterada 6,4 -> 0,2 ms. Com um botão de ícone por linha, a linha alterada reenvia as classes e o SVG do botão (2 714 B). `card_table`: 308 999 B -> 739 B; `data_table` (repassa as colunas num mapa, o que desliga o rastreamento da tabela): 224 536 B -> 42 050 B. O HTML é o mesmo (532 chamadas comparadas antes e depois, todas as formas da linha, com e sem stream), a menos de espaços em branco entre as tags e da ordem dos atributos; a suíte de paridade visual das tabelas dá as mesmas 176 imagens.
- **`data_table` mantém o rastreamento da tabela (#89):** o corpo repassava as colunas e os demais slots ao `Table.table` num mapa (`{%{col: ..., action: ...}}`), o que entrega `__changed__: nil` à tabela: mudar 1 linha reenviava a tabela inteira, e o `settle` da tabela (#70) e a lista de linhas com `:key` (#86) não valiam. Agora o corpo chama `Table.table/1` como função com o `__changed__` do próprio `data_table` (mesmo padrão do `card_table`), e o `data_table` usa `settle/3` no que deriva (total, páginas, intervalo do resumo, rodapé, barra, busca, forma do pager e classes). A API não muda. Tabela de 100 linhas, diff sem compressão: 1 linha alterada 55 724 B -> 1 135 B, inserção no topo 59 943 B -> 5 289 B, selecionar 1 linha 55 879 B -> 465 B, busca (10 linhas) 11 322 B -> 766 B; render+diff de 1 linha alterada 6,5 -> 0,3 ms. Ordenar e mudar a densidade: veja abaixo. O HTML é o mesmo byte a byte (186 chamadas comparadas antes e depois, em todas as formas do `data_table`).

- **Ordenar e mudar a densidade da tabela:** o `settle` da tabela só poupava o contexto das linhas quando mudavam as linhas ou a seleção; `sort_by`, `sort_dir` ou `compact` reenviavam todas as linhas. Agora cada derivado tem a sua lista de assigns que não o afetam, e o contexto das linhas não carrega a classe da tabela. Tabela de 100 linhas: ordenar 46 217 B -> 1 414 B, densidade 45 304 B -> 2 079 B (a classe da `<table>`); `data_table` ordenar 47 061 B -> 1 973 B, densidade 45 673 B -> 2 448 B; `card_table` ordenar 97 144 B -> 1 473 B. HTML igual (790 chamadas).
- **Ícones como template (#85):** os ícones embutidos no pacote são gerados em tempo de compilação com o SVG como parte estática do template; só a classe e os atributos extras são dinâmicos. O SVG vai uma vez por página, não por ocorrência, e um re-render do pai não reenvia nenhum traço. 100 ícones iguais numa lista: 44 066 B -> 4 971 B; 100 linhas com ícone e texto: 97 773 B -> 7 449 B. Ícones vendorizados seguem como antes. HTML igual byte a byte (1 924 chamadas, todos os ícones).
- **`settle/3` no resto do kit (#85):** navegação e opções (`sidebar`, `navbar`, `tabs`, `breadcrumb`, `pagination`, `dropdown`, `menu_list`, `context_menu`, `filter_menu`, `treeview`, `steps`, `time_picker`, `date_picker`...), conteúdo (`card`, `kpi_card`, `stat`, `alert`, `drawer`, `accordion`, `avatar`, `chip`, `tag`, `progress`, `popover`, `empty_state`, `calendar`, gráficos, `shell`, `upload`, `timeline`...) e as chamadas que ainda passavam `assigns` inteiro a uma função do template (`chip`, `tag`, `upload`, `shell`, `menu_list`, `treeview`, `theme_switch`, `description_list`). Exemplos: `select` com 1000 opções, trocar o valor 59 774 B -> 944 B; `sidebar` colapsar ~860 B -> 69 B, trocar a rota envia só os dois itens que mudam; `kpi_card` trocar o delta 1 931 B -> 80 B; `card` trocar o texto 1 689 B -> 88 B; `drawer` trocar o corpo 1 481 B -> 57 B; `date_picker` com `locale` e `today` 4 040 B -> 219 B. HTML igual byte a byte (mais de 2 000 chamadas comparadas). Os textos que dependem do locale do processo ou da data de hoje só entram no `settle` quando `locale` (e `today`, nos pickers) é passado como attr.

### Novidades

- **`command_palette defer_items` (opt-in):** com a paleta fechada, as linhas não vão no HTML; um JSON compacto com os itens, as classes uma vez e um `<template>` por ícone distinto, e o hook monta as linhas ao abrir (abrir continua instantâneo, filtro local, teclado e destaque iguais). 40 itens: 54 303 B -> 9 869 B. Com o slot `item_icon`, `inline` ou `bare` o attr é ignorado.
- **Tooltip leve: `<.tip>` dentro de `<.tip_host>` (opt-in):** o gatilho ganha só `data-lu-tip`; um único hook (`LedgerUI.Tip`) no host cria a dica ao passar o mouse ou focar, com o mesmo visual do `<.tooltip>`, `aria-describedby` enquanto aberta e Esc para fechar. Cada dica custa ~108 B em vez de ~1,6 KB, e 100 dicas são 1 hook em vez de 100. Só texto; dicas com conteúdo rico, clique ou `follow_cursor` seguem no `<.tooltip>`.
- **JS em partes:** `import {Hooks, DOM} from "ledger_ui"` não muda. Novos `ledger_ui/core` (49 hooks comuns + `DOM`, 50 KB gzip contra 91 KB do pacote inteiro), `ledger_ui/hooks/<nome>` (cada hook sozinho) e `lazyHook(() => import(...))`, que carrega o hook quando o elemento aparece (com `splitting: true` no esbuild). O README lista os hooks fora do core.

### Correções

- **Seta do tooltip na borda errada:** a seta do `<.tooltip>` ficava na borda oposta à do gatilho (num tooltip `top`, em cima do balão). Agora fica na borda voltada para o gatilho.
- **Corpo de slot em lista não atualizava:** trocar só o texto do corpo de uma aba (`tabs`), de uma ação do `bulk_bar`, de um grupo do `filter_menu` ou de um item de `checkbox_group`/`radio_group` não chegava ao navegador (o slot ia ao subcomponente dentro de um mapa e o LiveView o dava por inalterado). Novo `LedgerUI.Helpers.render_slot_full/2` desenha esses corpos inteiros; o HTML não muda.
- **`divider` com `label` novo não atualizava o rótulo** numa atualização em que só o `label` mudava.
- **Hooks de `select`, `autocomplete` e `tags_input`:** `document.getAnimations` passou a ser opcional (não existe em navegadores antigos nem no jsdom).
- **Erros de `field` desatualizados em `number_input`, `date_picker` e `date_time_picker`:** `DatePicker.field_assigns/1` preenchia `id`, `name`, `value` e `errors` com `Map.put/3`, que não marca a chave em `__changed__`; se numa atualização só `field` mudava e passava a ter erro, o `errors` não era reenviado e a página ficava com o estado antigo. Agora usa `assign/3` com `settle/3` (mesmo padrão de `Form.lu_assign_field/1`). Vale também para `time_picker`, `range`, `rating`, `signature_pad` e `color_picker`, que usam a mesma função. O HTML da primeira renderização não muda.
- **`data-lu-close-label` e `data-lu-loading-label` do `toaster` nunca eram renderizados:** `put_if/4` só casava com `true`, mas recebia o resultado de `I18n.non_default/2` (texto ou `nil`). Com `close_label`/`loading_label` customizados, ou `locale` diferente do inglês, o hook mostrava sempre "Close"/"Loading". O HTML só muda nesses casos; com os textos padrão fica igual.

### Documentação

- **Seção "Performance" no README e no moduledoc de `table` (#88):** `websocket: [compress: true]` no endpoint (diffs comprimem de 30 a 70 vezes), `row_id` na tabela declarativa, `:key` no `:for` de `table_row` e streams com `limit:` para listas longas. Também: como importar só o `core` e hooks avulsos, e cromo persistente (shell, sidebar, toaster e paleta num LiveView `sticky`).

## 0.11.0 — 2026-11-27

### Tema

- **`color-scheme` por modo:** `light` em `:root` e `[data-theme="light"]`, `dark` em `[data-theme="dark"]` (um `light` aninhado em `dark` volta a `light`). Barra de rolagem, `<select>` nativo, `<input type="date">` e autofill acompanham o modo sem CSS do app.
- **Regra de `body` opcional:** a camada `base` continua pintando o `body`, mas com `<body data-lu-base="off">` ele não recebe nenhuma das propriedades. A mesma regra vale para `[data-ui="ledger"]` (tipo, cor, fundo e `font-feature-settings`). Os seletores usam `:where()` (especificidade zero).

### Formulários

- **Tradutor de erros configurável:** `config :ledger_ui, :error_translator, {Módulo, :função}` faz os campos mostrarem o erro do changeset traduzido (a função recebe `{msg, opts}`, como o `translate_error/1` do Phoenix). Vale para todo componente com `field` (`input`, `select`, `autocomplete`, `date_picker`, `date_time_picker`, `checkbox`, `switch`, `textarea`, `number_input`, `radio_group`, `pillbox`, `segmented`...). Sem a config a saída é a mesma de antes, e as strings passadas à mão em `errors={[...]}` não passam pelo tradutor. Dispensa os wrappers de campo no app.
- **`date_picker`/`date_time_picker` com `start_field`/`end_field`:** passam a mostrar os erros dos dois campos (antes eram descartados).

### Tabela

- **`wrap` na célula da API composta:** o `:cell` de `table_row` e de `table_foot`, `table_cell`, `table_detail_row` e `table_empty` aceitam `wrap` (`"never"` padrão, `"auto"`, `"truncate"`), o mesmo vocabulário do `:col`. `wrap="auto"` não renderiza `whitespace-nowrap`, então não precisa mais de `whitespace-normal!`.
- **`padded` na célula:** `padded={false}` no `:cell` de `table_row` e de `table_foot` e em `table_cell` tira o padding horizontal e o vertical (linha de detalhe de ponta a ponta).
- **Sem os attrs novos o HTML é o mesmo de antes.** O padrão do `table_empty` e do `table_detail_row` continua `"never"`; `wrap="auto"` é opt-in.

### `kpi_card` e `sparkline`

Pontos de extensão para o app deixar de redesenhar o card de KPI; exceto pelo `flex-wrap` do rodapé padrão, sem os attrs novos o HTML é o mesmo.

- **`<:label_extra>`:** conteúdo no fim da linha do rótulo (`ml-auto`).
- **`value_tone`** (`nil | "warning" | "error"`): pinta só o número; prefixo e unidade continuam `subtle`.
- **`footer_layout`** (`"row"` padrão | `"stack"`): `stack` põe o rodapé em coluna, alinhado à esquerda. O `row` agora quebra linha (`flex-wrap`), o que muda o HTML do rodapé padrão.
- **`spark_variant`** (`"backdrop"` padrão | `"corner"`): `corner` é a sparkline de 96×30 no canto de baixo à direita, sem o ponto final.
- **`arrow`** (padrão `true`): `false` tira a seta ao lado do número.
- **`sparkline`:** `dot={false}` não desenha o ponto final e `variant="corner"` é a forma de canto.

### Pagination

- **`shape="compact"`:** seta anterior, `<página> / <total>` em mono e seta seguinte (`‹ 1 / 8.775 ›`), sem números de página. Com uma página, as duas setas ficam desabilitadas (`aria-disabled`) e aparece `1 / 1`; `aria-current="page"` fica no texto da página.
- **Milhar pelo locale:** os números do resumo e da forma compacta usam `.` em `pt_BR` e `,` em `en` (`105.299` / `105,299`). Antes saía `105299`.
- **Resumo traduzido:** chave `pagination.summary` nos dois locales. Sem `summary`, em `pt_BR`: "Mostrando 1–15 de 128". O prefixo do app (`1 selecionado ·`) vai no template do `summary`.
- **`page_size_at`:** `"end"` (padrão, depois das páginas), `"summary"` (ao lado do resumo) ou `"before"` (antes das páginas).
- **Ids do seletor:** com `id`, o form do seletor é `"<id>-size-form"` e o select `"<id>-page-size"`.
- **HTML padrão:** sem os attrs novos muda só o milhar nos números a partir de 1.000 e, com `id`, os ids do form e do select.

### Descrição

- **`description_list divider`:** `"all"` (padrão, o HTML de sempre), `"between"` (o último item de cada coluna fica sem traço e sem `padding-bottom`) ou `"none"` (sem traços), no `layout="inline"`.
  - **Respiro simétrico:** com `"between"` ou `"none"` cada item leva `py-2.5`, a primeira linha sem `pt`, a última sem `pb` e a raiz `gap-y-0`; o app não precisa mais de `divide-y` nem de seletores filhos sobre a estrutura interna.
  - **Colunas:** o último item de cada coluna é calculado no servidor a partir do número de itens e de `cols`.

### Correções

Três regressões visuais em relação à referência original da suíte de paridade (#76):

- **`checkbox`/`radio` desabilitados:** a caixa nativa deixa de ter `opacity-50`; o desabilitado é só `bg-sunken` + `border-line` (o texto continua `text-muted`), como no original. `choice` `card`/`chip`/`tile` não mudam.
- **`hero_card`:** o eyebrow volta a ser mono, 11,5px, `uppercase` e com `tracking-[.09em]` (era sans 12,5px sem caixa-alta).
- **`tool variant="panel"`:** o ícone volta a ser o quadrado de 32px com ícone de 16px (era `icon boxed` de 40px); o painel perde até 8px de altura. `tool_approval` e o `icon boxed` não mudam.
- **`alert` com `title`/`description` (#84):** o inner block passa a ser renderizado dentro da coluna de texto, abaixo do título e da descrição e na largura toda, com o mesmo tom quieto da descrição nas variantes tingidas (antes virava uma coluna ao lado e espremia o título, uma palavra por linha). Texto longo, lista e botões vão para baixo do título. Sem `title`/`description`, ou com os dois e sem inner block, o HTML é o mesmo de antes; as ações continuam no `:action`, à direita.

- **`autocomplete`, `select` (inclusive `multiple`/busca) e `tags_input` dentro de `modal`, `drawer` e `sheet`** (#83): o painel abria deslocado e criava rolagem horizontal, porque `position: fixed` sob um ancestral com `transform` conta a partir do ancestral, não da viewport. Os hooks agora põem o painel no top layer (`popover="manual"` definido pelo hook, `showPopover()`/`hidePopover()`), como o `dropdown`; o cálculo de `left`/`top`/`maxHeight`/largura é o mesmo e o HTML do servidor não muda. Fora de overlay o comportamento é o mesmo. O `context_menu` já usava o top layer.

## 0.10.0 — 2026-11-26

### Novos componentes

- **`page_trail`** (`LedgerUI.Components.PageTrail`, `LedgerUI.PageTrail`): as abas de tela da navbar, com as fixadas primeiro e as recentes depois.
  - **URL completa:** cada aba guarda a última URL completa da tela, então os filtros que estão na URL voltam pelo `handle_params` da própria tela (uma fixada também abre no último estado).
  - **Estado e scroll:** `put_state/2` guarda um snapshot opcional por tela (devolvido pelo callback `page_trail_restore/2`) e a posição do scroll é salva e restaurada por tela.
  - **Trilha no navegador, validada no servidor:** a trilha vive em `localStorage` e o `on_mount {LedgerUI.PageTrail, :default}` valida cada item contra o router (caminho relativo que case com uma rota, rótulo e listas com limite).
  - **Preferências do usuário:** `on_change` entrega a trilha ao app e `put_trail/2` a semeia das preferências (a cópia do navegador passa a ser ignorada); `sanitize/2` valida o que vem de fora.
  - **Parâmetro de conexão:** `params: () => ({lu_trail: localStorage.getItem("lu:trail")})` no `LiveSocket` evita o piscar na navegação entre LiveViews.
  - **Botão de fixar:** o botão de fixar/desafixar de cada item reserva o seu espaço (sem deslocar os itens ao passar o mouse) e aparece no hover, no foco e em telas de toque.
- **`navbar_cluster`:** agrupa os itens da direita da navbar (busca, idioma, tela cheia, tema, sino, usuário) num único bloco, com `shape` (arredondado ou `pill`) e `size` (`sm`).

### Navbar

- **`navbar_search icon_only`:** só o ícone de busca, como botão da barra (o `placeholder` vira o `aria-label`); é a forma compacta do `navbar_cluster`.
- **`lu:fullscreen`:** o JS do kit passa a ouvir o evento `lu:fullscreen` (`JS.dispatch("lu:fullscreen")` num `phx-click`) e alterna a tela cheia do navegador.

## 0.9.0 — 2026-11-23

### Visual (refino)

O visual padrão do kit mudou. Não há atributo para voltar ao antigo; as opções que já existiam continuam aceitas.

- **Tokens:**
  - **Claro:** shell `#fafaf9`, tray `#f6f6f4`, line `#ebebe8`, line-strong `#dcdcd7`, muted `#5e615c`.
  - **Marca:** accent `#0b8572` (500 `#0fa08a`), accent-ink `#0a7a69` (`--color-accent-content` passa a ser uma entrada própria do tema) e accent-soft `#e8f8f4`.
  - **Escuro:** equivalentes com bordas um pouco mais suaves e muted `#a3a9a6`.
  - **Anel de foco:** 3px na cor nova do accent.
- **Raios:** md 8px, lg 12px, xl 16px, 2xl 24px (antes 10, 14, 20 e 28).
- **Sombras:**
  - `shadow-xs` virou uma linha fina (hairline).
  - Novo `shadow-popover` (`0 0 1px #0006, 0 8px 24px #00000014`, com equivalente escuro), usado em popover, dropdown, menus, `command_palette`, `notification_center`, `select`, `date_picker` e `color_picker`.
- **Card:**
  - **Superfície:** uma só, sem bandeja em volta: `rounded-lg`, borda line, `shadow-xs`. O cabeçalho tem linha embaixo e o corpo não tem borda.
  - **Tabela no corpo:** encosta no card, com corpo `p-0` e cantos cortados pelo card.
  - **Outros componentes:** `card_table`, `data_table`, `kpi_card`, `stat`, `mini_card` e `hero_card` seguem a mesma superfície.
  - **Variantes:** as que dependiam da bandeja (`tray`, `inset`, `flush`) passam a ter esse visual.
- **Títulos sem caixa-alta:**
  - Títulos de card, rótulos de KPI e `th` de tabela perderam a caixa-alta e o espaçamento largo.
  - O `th` tem 12.5px e é muted.
  - O valor de KPI tem 32px em todas as variantes, e a sparkline tem opacidade .55.
- **Ícones:**
  - Traço 1.75 e cor ink: os ícones de interface deixaram de ser cinza (muted ou subtle).
  - `<.icon boxed>` (moldura de ícone): 40×40, raio 8, fundo panel, borda line, ícone de 20px.
- **Controles:**
  - **Tamanho:** `button`, `input`, `select` e os demais campos têm sm 32, md 36 e lg 40 (antes 38 e 44), raio 8 e nenhuma sombra.
  - **Checkbox:** raio 4px, preenchido com o accent quando marcado. A cor padrão passou de `neutral` para `primary`.
  - **Anel de foco:** checkbox, radio, switch e range também ganharam o anel de 3px.
- **Chips de campo concêntricos:**
  - Em `tags_input`, `select multiple`/`pillbox` e `pill_select`, o chip acompanha o formato do campo.
  - Campo arredondado → chip `rounded-[5px]` (7px no `lg`); campo `shape="pill"` → chip `rounded-full`.
  - `tags_input`, `pillbox`, `pill_select`, `chip` e `tabs` ganharam o atributo `shape`.
- **Pílula só como opção:** o padrão é arredondado e `shape="pill"` vira pílula. Mudaram a paginação (setas), `chip`, `tabs` (variante `pill`) e `tag`.

## 0.8.5 — 2026-11-23

### Novidades

- **Seleção otimista** no `card_table`/`table` com `<.bulk_bar for="id-da-tabela">` (#73).
  - **No clique, sem esperar o servidor:** o checkbox, a linha (`aria-selected` e o destaque), o checkbox "todos" (marcado ou indeterminado) e a contagem da `bulk_bar` mudam na hora.
  - **O servidor continua sendo a verdade:** `on_select`/`on_select_all` saem com os mesmos payloads, e o patch dele prevalece (ids fora da página, seleção recusada). Se ele confirma o que já está na tela, nada pisca.
  - **Atributos novos:** a tabela publica o evento DOM `lu:selection` (`{id, count, delta, ids}`). Com seleção, cada `<tr>` ganha `aria-selected`.
  - **Com `for`:** a `bulk_bar` fica sempre no DOM, escondida quando a contagem é 0. Sem `for`, nada muda.
- **Cache de buscas** no `autocomplete` e no `select`/`pillbox` com `on_search` (#75).
  - **Texto já buscado:** as opções aparecem na hora, sem "Buscando…", e a busca ainda vai ao servidor para atualizar a lista.
  - **Texto que estende o anterior** ("barb" → "barbara"): o navegador filtra o que já está na tela enquanto a resposta não chega.
  - **Tamanho:** guarda as últimas 20 respostas por campo.
  - **Opt-out:** `cache={false}`.
- **Carregando automático** (#74).
  - **Onde:** `<.button>` com `phx-click` ou `type="submit"`, os itens de `<.dropdown>` com `phx-click` e as ações da `<.bulk_bar>`.
  - **Como:** usa as classes `phx-click-loading`/`phx-submit-loading` do LiveView, com spinner no estilo do kit, sem clique e sem mudar a largura. Não precisa de `phx-disable-with`.
  - **Opt-out:** `auto_loading={false}`.
- **Esqueletos** (#74): `<.card loading loading_rows={3}>` troca o corpo por linhas de esqueleto. `<.skeleton variant="table" rows={5} cols={4}>` serve para listas, com `<.async_result>`.

### Correções

- **Hooks** (#74): a espera termina sempre pela resposta do servidor (callback do push, e só a resposta mais recente vale), nunca só por um patch do DOM.
  - **`autocomplete`:** um patch de uma resposta antiga não encerra mais o "Buscando…" de uma busca nova.
  - **`select`:** o "carregar mais" não fica mais travado quando o servidor responde `{:noreply, socket}` sem mudar nada.
  - **Demais hooks:** foram revisados e não tinham estado de espera.

## 0.8.4 — 2026-11-23

### Correções

- `autocomplete` com `on_search` (#72): o "Buscando…" agora some quando o servidor responde à busca, mesmo que a resposta traga as mesmas opções (buscar o cliente já escolhido, "barb" e depois "barbara") ou que a busca falhe. Só a resposta da busca mais recente encerra o carregamento. O `pillbox` não tinha esse estado e não mudou.

### Desempenho

- `card_table` (#70): marcar ou desmarcar linhas reenvia só o checkbox "todos" do cabeçalho, o selo/tira de seleção e as linhas reinseridas pelo app. Cabeçalho, toolbar, classes e estrutura da tabela e do card não vão mais no diff. Numa tabela de 25 linhas o patch de um clique caiu de 8,3 KB para 5,4 KB na medição do kit. O `<.table>` direto ganha o mesmo ganho quando só `selected`/`all_selected`/`rows` mudam. Sem mudança de API.

### Novidades

- Ícone `pin-off` (#71): `<.icon name="huge-pin-off" />` (alfinete cortado, Hugeicons Stroke Rounded), para "desafixar". O dicionário embutido passa a 142 ícones.

## 0.8.3 — 2026-11-23

### Correções

- `pillbox` (e `select multiple`) (#69): com tags selecionadas, a seta fica sempre na ponta direita do campo; antes ia para logo depois da última tag. Com o botão de limpar, ele e a seta ficam juntos na ponta. Sem tags, nada muda.

### Novidades

- `<.button variant="link">` e `<.button canvas appearance="link">` (#69): texto em accent (ou na cor de `color`), sem fundo, borda nem sombra, sublinhado no hover e anel de foco mantido. Funciona em `xs`, `sm` e `md`.

### Observação

- O "+N" do `pillbox` já trazia no `title` os nomes das tags escondidas e um `aria-label` ("4 ocultos"), atualizados pelo hook a cada recálculo. A 0.8.3 ganhou um exemplo e um teste disso.

## 0.8.2 — 2026-11-23

### Correções

- `line_chart` (#68): a faixa de incerteza não sai mais do gráfico. O eixo Y passa a considerar o `band.lower` e o `band.upper` de cada série (ignorando `nil`). Um `min`/`max` explícito continua valendo.
- `chart type="bar"` (#67):
  - **Margem do eixo Y:** acompanha o maior rótulo formatado (mínimo de 46px, ou 70px na horizontal), e rótulos como "R$ 14,3 mi" deixam de sair cortados. A nova opção `yaxis: %{width: px}` fixa a margem.
  - **Legenda:** ganha espaço próprio no topo e não fica mais por cima do primeiro rótulo do eixo nem da primeira linha de grade. Gráficos que já tinham legenda ficam 12px mais baixos.
  - **Série real na legenda:** com `legend.projection`, `legend.error` ou `legend: %{show: "always"}`, a série real aparece primeiro, com o nome dela, mesmo quando há uma só. Depois vêm a projeção e a faixa.

## 0.8.1 — 2026-11-23

### Correções

- `bulk_bar` em pílula (`inverse`, `soft`, `solid`) (#66): o botão dentro do `:field` (por exemplo o toggle "Mover para" de um `dropdown`) sumia no tema escuro e só aparecia no hover. Agora ele sai ghost (sem borda, fundo ou sombra) na cor do texto da pílula, com o hover translúcido, nos dois temas. Um menu aberto (`role=menuitem`) mantém as cores do painel.

### Novidades

- `bulk_bar offset="auto"` (#65): centraliza a pílula flutuante na área principal do `shell` só com CSS, em `left: calc(50% + (var(--lu-sidebar-w) - var(--lu-aside-w)) / 2)`. Fora de um shell, fica no centro da tela. `offset` inteiro (px) funciona como antes.
- `shell` (#65) expõe `--lu-sidebar-w`, a largura atual do menu lateral, que acompanha o recolhimento feito pelo hook e o `data-collapsed` da sidebar.
  - **Padrões, aberto/fechado:** `sidebar` e `framed` 248px/60px; `sideblock` 260px/0; `minimal` 60px; `horizontal` 0.
  - **Larguras próprias do app:** `--lu-sidebar-open-w`, `--lu-sidebar-closed-w` e `--lu-sidebar-collapsed-w`.
  - **Painel lateral fixo (ex.: Assistente):** o app informa a largura em `--lu-aside-w` no shell, por exemplo `style="--lu-aside-w:360px"`. O `:aside` do kit é sobreposto e não desloca o conteúdo, por isso o kit não define essa variável.
- `line_chart` (#64):
  - **Legenda:** `legend` aceita `:auto` (padrão: como antes), `:always` (mostra a legenda mesmo com uma série) e `:never`. Também aceita as strings equivalentes; `true` equivale a `:auto` e `false` a `:never`.
  - **Nota:** `legend_note` é um texto livre em muted depois dos itens ("Sem projeção · histórico de 7 meses") e já faz a legenda aparecer no modo `:auto`.

## 0.8.0 — 2026-11-23

Pranchas "Relatórios pelo Assistente" e np-bulkf do Nexus Pro (#53 a #63). Tudo é opt-in: sem os atributos novos o HTML é o de antes, com as exceções listadas em "Mudanças de comportamento".

### Novidades

- `line_chart` (#55, #63):
  - **Faixa de incerteza:** `band: %{lower: [..], upper: [..]}` na série (`nil` fora da faixa). Fica atrás das linhas, com `band_opacity` (`.13`), `band_label` (padrão "Faixa de incerteza"), item na legenda e linha "lo – hi" no tooltip (`kind: "band"` ou `"band:<cor>"`).
  - **Linha "hoje":** `split: %{at: i, before:, after:}`, tracejada entre os pontos `i` e `i + 1`, com "realizado" e "projeção" de cada lado.
  - **Área na cor da série:** `area: %{opacity: n}` (padrão `.16`); `area: true` continua com o gradiente do acento.
  - **Projeção tracejada como na prancha:** `dash_style: "report"` com `dashed: true` (2px, `5 5`, traço da legenda e ponto do hover na cor da série).
  - **Cabeçalho:** `head_size="md"` (24/30) e slot `:sub_content` (texto rico depois do `sub`).
  - **Eixo Y:** a margem esquerda acompanha o maior rótulo (mínimo 46px); `axis_width` fixa um valor.
- Formatador compacto pt-BR (#63): `brl_compact` (servidor e `chart.js`) e `LedgerUI.Components.Chart.format_brl_compact/1` escrevem "R$ 850 mil", "R$ 2,6 mi", "R$ 10,4 mi" e "R$ 1,2 bi".
- `chart type="bar"` com projeção (#56):
  - **Barras projetadas:** `plotOptions.bar.projectedFrom` (índice ou categoria) deixa translúcidas e com contorno tracejado as barras simples ou empilhadas a partir dali. Ajustes: `projectedFillOpacity` (`.28`), `projectedStrokeDashArray` (`"3 2"`) e `projectedStrokeWidth` (`1.2`).
  - **Bigodes:** `series[].error: %{lower:, upper:}` desenha o intervalo nas barras projetadas.
  - **Linha "hoje":** `annotations.xaxis[]` com `split: true | %{before:, after:}` (rótulos dos dois lados) ou `line: true`.
  - **Legenda:** `legend: %{projection: true | "texto", error: true | "texto"}`.
- `donut_chart` (#57):
  - **Layout:** `layout="side"` (anel à esquerda, lista à direita, quebra quando falta largura).
  - **Anel:** `size` (180) e `thickness` (14).
  - **Percentual:** `percent_precision` (1; `0` dá "52%"), com vírgula em pt_BR.
  - **Centro:** `center_upcase` e `center_size="sm"` (19/24).
  - **Linhas da lista:** `rows_style` `"default" | "canvas"`; o padrão é `canvas` quando `layout="side"`.
- `ai_tool_trace` (#58):
  - **Resumo:** `summary_text` substitui "Usou N ferramentas".
  - **Chevron:** `chevron` põe uma seta no fim do resumo, que gira ao abrir.
  - **Nome em sans:** `name_style="sans"` (nome `ink` 500 em sans, `ms` em mono).
- `prompt_suggestions variant="pill"` (#59):
  - **Ícone:** `item[:icon]` aparece antes do texto, em accent-ink.
  - **Link:** `item[:href]`, `item[:navigate]` ou `item[:patch]` vira um `<.link>`.
  - **Valor:** `item[:value]` é o que vai no evento (padrão: o texto).
- `tag canvas` (#60):
  - **Tamanho:** `size="sm"` (24px, 12,5px).
  - **Rótulo e valor:** `label` (muted) e `value` (`ink` 500).
  - **Tracejada:** `dashed` e `tone="acc"`.
  - **Slot:** o bloco deixa de ser obrigatório.
- `segmented` (#61):
  - **Só ícones:** `icons` dá botões quadrados com o ícone centrado.
  - **Opções:** ganham `title` (vira `title` e `aria-label`) e `icon_only`.
  - **Abas:** com `role="tablist"` os botões viram `role="tab"` com `aria-selected`; o hook também alterna o atributo.
- `stat_group variant="tile"` (#62): blocos afundados numa grade de `cols` (1 a 4, padrão 2), com rótulo em caixa alta, número de 22px e nota. `stat_item tone="accent"` pinta o número.
- `bulk_bar` flutuante (#53):
  - **Look da prancha np-bulkf:** `canvas` com `variant="inverse"`, `"soft"` ou `"solid"` traz o checkbox indeterminado (desmarca a seleção), os separadores do `inline`, "Selecionar todos" em teal-300, ações `danger`/`neg` em texto negativo e nada quebra linha.
  - **Posição:** `offset={136}` (ou a variável CSS `--lu-bulk-offset`) desloca a pílula pelo menu lateral ou pelo painel do Assistente.
- `card` composto (#54):
  - **Paddings da prancha:** `body="inset" size="md"` usa cabeçalho 8/8/10/12, ações com margem −5/−5/−2 e rodapé 9/10/5/12 em 13px.
  - **Flat:** `variant="flat"` é só o painel, sem moldura.
  - **Meta:** slot `:meta` mostra uma informação no título (13px, muted).

### Mudanças de comportamento

- `ai_tool_trace`:
  - **Tempo:** sai com vírgula em pt_BR ("1,8s"; o padrão do componente é pt_BR).
  - **Borda do resumo:** só aparece aberto.
  - **Linha com erro:** pinta só o ícone de negativo.
  - **Linha `running`:** mostra um spinner e "—".
- `line_chart`: a margem do eixo Y cresce quando os rótulos passam de 46px; antes eles vazavam do card.
- `card` composto: `variant="flat"` antes caía em `default`. O cabeçalho e o rodapé de `body="inset" size="md"` ficaram com os paddings da prancha.
- `bulk_bar`: o X das pílulas ganhou `title`.
- `tag canvas`: não quebra mais linha.

## 0.7.0 — 2026-11-22

### Novidades

- Internacionalização (inglês e português do Brasil): todo texto padrão dos componentes (rótulos, `aria-label`, `title`, placeholders, textos para leitores de tela, estados vazios, paginação, meses e dias da semana, toasts, upload, paleta de comandos, IA...) vem de `LedgerUI.I18n`, a única fonte de traduções (`t/3`, `tp/3`, `texts/3`, `labels/2`, `list/2`). O locale vale na ordem: attr `locale` do componente, locale do processo (`LedgerUI.put_locale/1`; em LiveView, `on_mount {LedgerUI.I18n, :default}` lê `"locale"` da sessão e `{LedgerUI.I18n, {:locale, "pt_BR"}}` fixa um), `config :ledger_ui, locale:` e `"en"`. Nada muda sem configuração: o HTML padrão dos componentes em inglês é idêntico ao de antes (verificado com `scripts/i18n_snapshot.exs`, 775 renderizações). Um texto passado pelo chamador (`close_label="Fechar"`) sempre vence. Os componentes que já tinham `locale` (`calendar`, `due_calendar`, `date_picker`, `datetime_picker`, `time_picker`, `color_picker`, `signature_pad`, `clipboard`, `dropdown_footer`, `filter_menu`, `tool`...) passam a ter `nil` como padrão (antes `"en"`), e os outros ganham o attr. Os hooks de JS não escrevem texto próprio: `range` (min/máx dos polegares) e `chart` (nome do SVG e do total) recebem os textos do servidor. Os componentes cujo texto padrão já era português (`notification_center`, `rating`, `tag`, `tabs`, `card_table`, `cash_timer`, `table_toolbar`, `textarea`, `number_input`, `phone_input`, gráficos e `ai.ex`) continuam em português enquanto nenhum locale for configurado; a lista está no README ("Idioma / Locale"). Os atributos de texto cujo padrão era uma string passam a ter `nil` como padrão e caem no texto do locale.
- `card` composto (opt-in, atributo `body`): `seamless`, `divided`, `separated`, `inset` (corpo como painel interno com raio concêntrico: raio do card menos o gap) e `flush`. Sem `body` o HTML é idêntico ao de antes. `variant` aceita `default` (painel + borda + sombra suave; no escuro, painel mais claro com realce interno), `muted`, `soft`, `filled` (tintas translúcidas de `ink`, que se adaptam ao fundo em claro e escuro) e `outline`. `size` (`xs`/`sm`/`md`/`lg`) ajusta padding, raio, gap e tipografia por variáveis (`--card-p`, `--card-py`, `--card-r`, `--card-gap`). Slots novos: `:description` e `:bleed` (conteúdo, como uma imagem, de ponta a ponta do corpo até os cantos arredondados); `:actions` ganha `placement="start"` e as ações "penduram" no padding do cabeçalho (alinhadas à primeira linha do título, sem aumentar o cabeçalho, com a mesma distância do topo e da lateral). `card_header` e `card_footer` aceitam `padded={false}` para virar subseções dentro de um corpo.
- `table` implementa `bleed`: sem caixa própria (sem borda, raio ou fundo) e com a primeira e a última célula de cada linha com o padding `--card-p` do card, para as linhas irem de ponta a ponta com o conteúdo alinhado ao padding do card. Em um `card_table` as linhas já ocupam o corpo, então não há `bleed` nele.
- Dimensionamento de colunas em `table`, `data_table` e `card_table` (opt-in, no `:col`): `grow={n}` faz a coluna ficar com a sobra de largura (peso: `grow={2}` leva o dobro de `grow={1}`) e as demais ficam no tamanho do conteúdo; `wrap` escolhe `auto` (uma linha enquanto couber, quebra quando a tabela estreita; é o padrão de uma coluna com `grow`), `never` (uma linha, a tabela rola) ou `truncate` (uma linha com reticências, sem alargar a tabela); `min` (`"12rem"`) fixa a largura mínima. `width` continua mandando: com ele, `grow`, `wrap` e `min` são ignorados. No layout de cards (`card_below`) a coluna volta a `w-auto` e sem largura mínima. Sem esses atributos o HTML é idêntico ao de antes (o `role="title"` não cresce sozinho). Exemplo: `<:col label="Cliente" grow={1}>` no lugar de `width="minmax(...)"`/`whitespace-normal`, que deixavam as outras colunas inchadas.

## 0.6.1 — 2026-11-22

### Correções

- `filter_menu` sem grupos (`groups={[]}` e sem slot `:group`) não abre mais um painel vazio: mostra um estado vazio ("Nenhum filtro disponível" em `pt_BR`, "No filters available" em `en`; texto próprio em `empty_label`) e esconde o rodapé Limpar/Aplicar. Com grupos o HTML não muda. Os textos seguem o attr `locale` (`"en"` por padrão; não há config global `config :ledger_ui, locale:`, então páginas pt-BR passam `locale="pt_BR"`), agora documentado no moduledoc. Corrige também o botão Aplicar, que sempre voltava para "Apply" depois que o hook atualizava o texto (lia `applyLabel` em vez de `luApplyLabel`) e ignorava o `locale`.
- `bulk_bar variant="inline"` igual à prancha do Nexus Pro (#52): checkbox indeterminado, contagem em 13,5px `ink`, "Selecionar todos os N", separador, campos e ações (todas ghost sm, sem borda; `danger` vira ghost com texto negativo), separador e um X para limpar (`clear_label` como `aria-label` e `title`, só com `on_clear`), padding `6px 6px 6px 12px`, sem quebra de linha. O slot `:action` aceita `variant="ghost"` e `"neg"` em todos os looks; o `:field` do inline sai ghost (os botões dentro dele perdem borda, fundo e sombra). Os outros looks não mudam.

## 0.6.0 — 2026-11-22

Versão com quebras: remove as APIs deprecadas e junta `app_shell` e `shell` em um só quadro. Só o app Nexus Pro usa o
kit; a tabela abaixo é a migração completa.

### Quebras (migração)

| Antes | Depois |
|---|---|
| `<.icon_button icon="x" label="L" variant="primary" size="sm" />` (visual do canvas) | `<.button canvas appearance="primary" size="sm" icon="x" aria-label="L" part="icon-button" />` (`variant` do `icon_button` vira `appearance`; `part="icon-button"` só se você depende do `data-part`) |
| `<.icon_button icon="bell" label="L" variant="topbar" dot />` | `<.button canvas appearance="topbar" icon="bell" aria-label="L" pip part="icon-button" />` (`dot` vira `pip`) |
| `<.icon_button icon label color="error" variant="outline" size="xs" shape="square" />` (variantes do kit: com `color`, `shape`, `size` `xs`/`xl` ou `variant` `solid glow outline bordered flat glass dim`) | `<.button icon="x" color="error" variant="outline" size="xs" shape="square" aria-label="L" />` (`shape="square"` é o padrão do `icon_button` nesse modo) |
| `<.selection_bar count={n}>` | `<.bulk_bar count={n} floating={false}>` (mesmos attrs e slot `:action`; o `id` do `bulk_bar` é obrigatório, a `selection_bar` usava `"selection-bar"`) |
| `<.action_menu id label placement ...>` | `<.dropdown id label placement="bottom-end" trigger_style="ghost" row_mark part="action-menu" ...>` (slots `:title`, `:trigger`, `:overlay`, attrs `demo`, `highlight`, `menu_style`, `anchor_class` iguais) |
| `<.action_menu_item icon="i" hint="h" kbd="k" danger disabled>` | `<.dropdown_item kbd="k" description="h" two_line danger disabled><:icon><.icon name="i" /></:icon>...</.dropdown_item>` (`icon` vira o slot `:icon`; `hint` vira `description` + `two_line`; `two_line` só se havia `hint`) |
| `<.action_menu_separator />` | `<.dropdown_separator />` |
| hook `LedgerUI.ActionMenu` (`hooks/action_menu.js`) | `LedgerUI.Dropdown` (a marcação da linha vem de `row_mark`); remova `LedgerUI.ActionMenu` do mapa de hooks do app |
| `LedgerUI.Components.ActionMenu` | `LedgerUI.Components.Dropdown` (`action_button/1` mudou para lá, sem mudança de API) |
| `<.app_shell ...>` | `<.shell ...>` (tabela abaixo) |
| `<.shell_floating ...>` | `<.shell float ...>` |
| `<.shell sidebar="rail" nav=...>` (formato do menu de dados) | `<.shell format="rail" nav=...>` (o slot `:sidebar` ficou com o nome `sidebar`) |
| `LedgerUI.Components.AppShell` (módulo) | `LedgerUI.Components.Shell`; todos os blocos (`rail_link/1`, `rail_module/1`, `rail_heading/1`, `main_sidebar/1`, `sidebar_nav_*`, `header/1`, `framed_sidebar/1`, `tab_bar/1`, `sideblock/1`, `*_classes`...) têm os mesmos nomes e attrs |
| `AppShell.page_header/1` (chamada qualificada) | `Shell.page_header/1` (`LedgerUI.Components.Shell.page_header/1`; `<.page_header>` continua via `use LedgerUI`) |
| hook `LedgerUI.AppShell` (`hooks/app_shell.js`) | `LedgerUI.Shell` (`hooks/shell.js`): mesmo comportamento (`sidebar_open`, `on_toggle`, `target`, `persist`, `[data-sidebar-toggle]`, `preloader`); atualize o mapa de hooks |

`app_shell` para `shell`, attr por attr e slot por slot:

| `app_shell` | `shell` |
|---|---|
| `id` (padrão `"app-shell"`) | `id` (padrão `"shell"`; passe `id="app-shell"` se usa `LedgerUI.toggle(..., "app-shell")`) |
| (sem `full`: sem moldura, `min-height: 100vh`) | `full` (sem borda, raio e sombra, `100vh`); **sem `full` o `shell` desenha a moldura arredondada de 520px**: para o comportamento antigo escreva `<.shell full>` |
| `layout` `sidebar\|minimal\|sideblock\|horizontal\|framed` | `layout` igual, com o slot `:sidebar` (no modo de dados é ignorado; `rail` só existe no `variant="preview"`) |
| `float` | `float` (`layout="framed"` continua implicando) |
| `sidebar_open`, `on_toggle`, `target`, `persist` | iguais |
| `preloader` | `preloader` (`data-part` `shell-preloader`) |
| `header_sticky`, `header_blur` (padrão `true`) | iguais; padrão `true` no modo slot, `false` no modo de dados |
| `min_height` | `min_height` (padrão 520px, ou a viewport com `full`; no `app_shell` era `100vh`) |
| `main_class`, `class`, atributos globais | iguais |
| slot `:sidebar` | slot `:sidebar` (ativa o modo slot; `nav`/`format` são ignorados) |
| slot `:header` | slot `:topbar` |
| slots `:aside`, `:tab_bar`, bloco interno | iguais (`max-md:pb-16` agora só com `:tab_bar`) |
| `data-part` `app-shell`, `app-shell-main`, `app-shell-preloader` | `shell`, `shell-main`, `shell-preloader` |

### Removido

- `icon_button/1`, `selection_bar/1`, `action_menu/1`, `action_menu_item/1`, `action_menu_separator/1`, `app_shell/1`,
  `shell_floating/1`, os módulos `LedgerUI.Components.ActionMenu` e `LedgerUI.Components.AppShell` e os hooks
  `LedgerUI.ActionMenu` e `LedgerUI.AppShell`.

### Alterações

- `shell/1` é o único quadro do app, com dois modos: de dados (`nav` + `format`, desenhado por `sidebar/1`, como antes) ou
  de slot (`<:sidebar>` com o markup livre do `app_shell`). Traz tudo do `app_shell`: `layout`, `float`,
  `sidebar_open`/`on_toggle`/`target`/`persist` (hook `LedgerUI.Shell`), `preloader`, `header_sticky`, `header_blur`.
  A raiz é o `group/shell` das peças e leva `open`/`is-sidebar-open`, então `LedgerUI.open/close/toggle(.., "shell")`
  funcionam nos dois modos.
- `button/1` é o único componente de botão. O modo `canvas` aceita `appearance` `default primary accent soft ghost
  danger-soft topbar go` (`topbar` 40x40 e `go` 30px redondo têm medida fixa e ignoram `size`; `go` usa ícone `md`),
  `pip` com posição por aparência e o novo attr `part` (o `data-part`, padrão `button`). Corrigido: `canvas` com `icon`
  em string e sem conteúdo agora é quadrado.
- `dropdown` faz tudo o que o `action_menu` fazia: `trigger_style="ghost"` (botão "⋯"), slot `:title`, `row_mark`
  (tinge a linha da tabela aberta, `data-row-mark` + hook `LedgerUI.Dropdown`), `part` (prefixo do `data-part`) e `hook`.
  `dropdown_item` ganha `kbd` e `two_line`. O hook `Dropdown` passa a marcar a linha (`data-am-open`) com `data-row-mark`.
- `badge` e `tag` compartilham as classes das variantes `solid` e `soft` no módulo interno `Variants`. Saída idêntica
  (`outline`, `bordered` e `flat` diferem entre os dois e ficam em cada componente).

### Novidades

- `shell/1`: `full` (app em tela cheia: sem borda, raio e sombra, altura da viewport), `min_height` e o slot `:aside`
  (renderizado depois da página, sobre o shell: drawer, modal).
- Feedback (placa G10): os loops "em loop" do canvas, só com CSS e respeitando `prefers-reduced-motion`. `alert loop`
  (o alerta entra e sai, `mo-alin`); `progress`/`progress_bar loop` (a barra enche até o `value` e esvazia,
  `mo-fillw`); `empty_state loop` e `inline_empty loop` (o aviso aparece e some, `mo-stg`); `toast_card progress_loop`
  (preenchimento e % sobem sozinhos); `skeleton_group loop` com o slot `:loaded` (o placeholder e o conteúdo que chega,
  em revezamento); `toast_loop` (`mode="stack"`: toasts entrando e empilhando; `mode="swap"`: o toast de carregando
  dá lugar à resposta). Sem os atributos o HTML não muda.
- `empty_state variant="plain"` aceita `color` (`success` deixa a linha verde, "tudo em dia"); o padrão segue neutro.
- `connection_banner position="top|bottom"`: o toast de queda de conexão aparece no centro do topo ou da base (sem o
  atributo, na posição do toaster).

## 0.5.13 — 2026-11-21

### Correções

- `select`/`pillbox` com `on_search`: quando a busca é limpa (escolher um item, Esc, clicar fora, Tab), o hook envia
  `on_search` com `query: ""`, com o mesmo payload e `target`, para o servidor voltar à lista padrão. Uma busca pendente no
  debounce é cancelada. Nada é enviado se o texto já estava vazio ou sem `on_search` (#51).

## 0.5.12 — 2026-11-21

### Correções

- `rail_module`: com o grupo aberto, só o subitem ativo fica destacado; o cabeçalho do grupo marca o ativo apenas com o
  grupo fechado ou com a sidebar recolhida. O destaque segue o `aria-expanded` que o componente já alterna no cliente, sem
  JS novo. Sem filho ativo o HTML não muda (#50).

## 0.5.11 — 2026-11-21

### Novidades

- `landing_nav` `variant="hero"`: `theme="auto"` segue o tema da página (hero claro com texto escuro; o estado sólido ao
  rolar também), e `theme="light"` fixa o claro. O padrão continua `dark`, como na 0.5.8. `align="center"` centraliza os
  links entre a marca e as ações nas outras variantes (o `hero` já centralizava). Sem os atributos o HTML não muda (#48).
- Toaster: ações aceitam `navigate:` e `patch:` além de `href:` (em `send_toast`, `put_toast`, `update_toast`,
  `show_toast` e no flash) e trocam de tela pelo LiveView, sem recarregar; o toast fecha ao clicar. Só caminhos do mesmo
  site são aceitos (validação no servidor e no hook); valor inválido vira um botão sem link. `href` continua igual (#49).

## 0.5.10 — 2026-11-21

Inclui a 0.5.9 (só no GitHub).

### Novidades

- `input`: `shortcut="/"` (mesma sintaxe do `hotkey`, ex.: `"Mod+k"`) desenha um `kbd` no fim do campo e foca o campo pelo
  atalho; ignorado com o foco em outro campo de texto ou com Ctrl/Meta/Alt; Esc tira o foco; `aria-keyshortcuts`. Com
  vários campos com atalho, responde o primeiro visível. O hook fica na caixa do campo, então convive com `mask`. Sem o
  atributo o HTML não muda (#47).

## 0.5.9 — 2026-11-21

### Novidades

- `bar_chart`: eixo Y opcional. `y_axis` calcula ticks (`Chart.nice_ticks/1`: 1,7 → 0, 0,5, 1, 1,5, 2), `y_ticks` define à
  mão, `y_format` aceita função ou formatter do kit (`"brl_thousands"`, `"k"`…) e `y_grid` desenha a grade. Com eixo, as
  barras usam o maior tick como topo. Sem os atributos o HTML não muda (#41).
- Toast de status: ação ghost (`action: %{label: "Desfazer", event: "undo", variant: :ghost}`), em `send_toast`,
  `update_toast`, `show_toast` e no `status_toast` (`<:action variant="ghost">`). `action:` (singular) entra antes de
  `actions`. O padrão continua o botão cheio (#42).
- Toast de cartão: com `icon` e `progress`, o ícone do tipo fica e o fundo do tile enche de 0 a 100% (no lugar do anel
  girando); `update_toast` anima do nível anterior. Qualquer ícone do kit funciona no cartão do hook (#43).
- `autocomplete`: `label_hint`, como no `input` (#44).
- `radio_group` `variant="card"`: slot `<:trailing :let={opt}>` desenha conteúdo à direita dentro do card. Um botão ali não
  seleciona a opção; um texto ou badge sim; opção desabilitada desliga também o trailing (`inert`). Com trailing o card vira
  `<div>` com o `<label>` esticado por cima, sem controle interativo dentro de `<label>` (#45).
- `stat`: `badge` (com `badge_tone` e `badge_dot`, `"live"` pulsa) ou slot `<:label_badge>` ao lado do rótulo, e `prefix`
  ("R$") sobrescrito antes do valor (#46).

### Correções

- Toaster: `update_toast` com `progress` agora é aplicado no navegador (antes só `value`).

## 0.5.8 — 2026-11-21

### Componentes novos

- `hotkey`: atalho global (`keys="Mod+j"`, várias combinações) que dispara um evento ou um `%JS{}`; ignora campos de texto
  salvo `in_inputs`; aceita `phx-target` (#31).
- `persist`: guarda um valor do LiveView em `sessionStorage`/`localStorage` e o devolve por `on_restore` ao montar, inclusive
  depois de `push_navigate`. O valor fica no navegador: não use para segredos (#32).
- `scroll_target`: rola suave até `[data-block=<target>]` uma vez a cada mudança de `target`; `scope` e `block`; respeita
  `prefers-reduced-motion`. Também `LedgerUI.scroll_to(socket, selector, opts)` (#33).
- `placement_stage`: posiciona e redimensiona uma caixa sobre uma imagem (ex.: carimbo de assinatura num PDF) com mouse,
  toque e teclado; empurra o centro em fração (`on_place`) e a largura (`on_resize`); `disabled` (#34).

### Novidades

- `toaster`: formatos `status` (pílula escura embaixo, ícone de progresso ou anel de fila, `**negrito**`, uma ação, some em
  5 s ou 8 s com ação) e `card` (canto, descrição, várias ações, progresso, etapas); `kind` explícito ou inferido;
  `max_visible` com fila, dedupe por id, `status_position`/`card_position`, `persist_errors`; `update_toast` com
  `replace: true`; eventos `toast:show|update|dismiss`. O contrato `ledger:toast` continua (#37).
- `card_table`: `copy_toast` e `copy_toast_message` (`"%s copiado"`) mostram um toast com o valor copiado; padrão ligado no
  `card_table`, desligado no `table` (#35).
- `table`/`card_table`/`data_table`: `row_groups` usa um `tbody` por item. Liga sozinho quando `rows` é stream e há `:expand`
  ou painel de detalhe, e o detalhe não fica mais órfão no reset, na inserção no início ou no `stream_delete`.
  `row_groups={false}` volta ao `tbody` único (#24).
- `ai` composer: com `streaming`, Enter não envia (Shift+Enter ainda quebra linha) (#36).
- `error_page`: "voltar" e "copiar request id" sem handler inline, para páginas com CSP `script-src 'self'` e sem LiveView.
  `back_label` agora é um link para `back_href` (padrão `/`) que volta no histórico com JS; o listener vem do próprio
  `ledger_ui.esm.js` (#38).
- `landing_nav`: `variant="hero"` (transparente sobre hero escuro), `autohide` (some ao descer, volta ao subir), `spy`
  (marca a seção visível com `aria-current`) e slot `:signed_in` (#39).

### Correções

- `select multiple`: chip, `+N`, select oculto e `aria-selected` não se dessincronizam mais depois de um patch. Se o valor do
  servidor mudou, ele vence; senão a escolha do usuário fica. O `reset` do form volta ao último valor do servidor (#40).

### Desempenho

- Tabelas: a classe das células vai uma vez no `<table>` (seletores descendentes); 50×8 caiu de ~226 KB para ~68 KB de HTML
  (`card_table`: ~318 → ~161 KB), com paridade visual de 0 pixel (#25).
- `select`: a classe das opções vai uma vez no painel e `data-lu-label` só existe com slot `:option`; 1000 opções caíram de
  ~504 KB para ~161 KB (#25).
- `phone_input`: a lista de países vem de um módulo JS do pacote em vez de ir no HTML de cada campo; um campo caiu de ~77 KB
  para ~3,3 KB, seis campos de ~464 KB para ~20 KB (#26).
- Hooks: `select.js` e `treeview.js` cacheiam o DOM e só processam o que o patch mudou (select com 3000 opções: `updated` de
  ~52 ms para ~3 ms; treeview com 3000 nós: ~6 ms para ~0,7 ms). `landing_nav.js` remove todos os listeners (#27).
- Change tracking restaurado em `sidebar` (recolher: ~22 KB → ~0,9 KB), `command_palette` (abrir: 7 → 0,6 KB),
  `notification_center` (5,9 → 1,5 KB), header do `app_shell`, `tag`, `upload_drop` e `chart` (mudar a classe não reenvia
  mais o JSON) (#28).

### Atenção

- Tabelas: uma `class` em `:col` que mexa em padding ou fundo da célula agora sempre vence a regra da tabela (antes dependia
  da ordem no CSS).
- `sidebar`: `nav={{Mod, :fun}}` recebe só os assigns do corpo da sidebar, não mais `collapsed`, `class` e `rest`.
- `error_page`: o "voltar" virou `<a>`; passe `back_href` se `/` não for o destino certo sem JS.
- `toaster`: a pílula de status usa tokens (escura nos dois temas), e uma pílula com ação agora fecha sozinha em 8 s.

## 0.5.7 — 2026-11-21

### Novidades

- `drawer`, `sheet` e `modal`: `size="auto"` faz o painel acompanhar a largura do conteúdo (mínimo do `sm`, máximo da tela),
  sem rolagem horizontal quando o conteúdo cabe. `width` define a largura em px (`width={900}`) ou CSS
  (`width="min(90vw, 56rem)"`), sempre limitada à tela; vence `size`. Sem os dois, o HTML não muda. No `sheet`, vale com
  `placement="right"`/`"left"` (#29).
- `select`: `search="auto"` é o novo padrão: no `multiple` a busca fica numa caixa no topo do painel, focada ao abrir; no
  simples continua no controle. `control`, `panel` e `none` explícitos não mudam (#30).

### Correções

- `select`: no `overflow="count"` o controle tem a mesma altura do input em cada tamanho (o `sm` com chips ficava com 36px
  contra 32px e desalinhava o rótulo numa linha de filtros). A largura padrão continua 260px; em grade ou formulário use
  `class="w-full"` (#30).

### Desempenho (sem mudança de API nem de HTML)

- `data_table`, `card_table`, `menu_list` e `treeview` não passam mais o `assigns` inteiro para componentes internos, o que
  desligava o change tracking. Num `data_table` de 50 linhas, mudar `search` ou `page` enviava ~211 KB com todas as linhas;
  agora ~1,5 KB, sem nenhuma linha. No `card_table`, mudar `description`: de ~162 KB para ~0,4 KB.
- `table`: classe e estilo das células são calculados uma vez por coluna, não por célula (sem regex por célula).
- `table`: `selected` vira `MapSet` internamente; 8000 linhas com 8000 selecionadas renderizam em ~220 ms em vez de ~630 ms.
- `select`, `chart` e `tags_input`: o JSON constante de classes é montado na compilação; um formulário com 20 selects e 5
  gráficos renderiza ~30% mais rápido. `icon` sem regex no lookup.

## 0.5.6 — 2026-11-21

Inclui a 0.5.4 e a 0.5.5 (só no GitHub).

### Correções

- `card_table` e `data_table` não re-envolvem mais os slots `:col`/`:action`/`:expand`/`:foot` ao repassá-los para o `table`:
  as entradas originais seguem adiante. Antes, cada célula guardava closures que capturavam o `assigns` inteiro em cadeia, e
  qualquer cópia do estado da LiveView (relatório de crash, `:sys.get_state`) explodia de tamanho. Numa tabela de 4×4 o
  `flat_size` do estado caiu cerca de 10×, para ~2× o de uma tabela em markup puro, em qualquer profundidade de repasse (#23).

  Cada camada em que o **app** re-envolve as colunas (`<:col :for={c <- @col}>{render_slot(c, row)}</:col>`) ainda multiplica
  o tamanho pelo número de colunas. Para repassar colunas entre componentes, passe a lista de slots adiante (`col={@col}`) em vez
  de re-envolver.

## 0.5.5 — 2026-11-21

Inclui a 0.5.4 (só no GitHub).

### Correções

- `clipboard`: o toast de "copiado" agora aparece. O hook despachava `ledger:toast` no `window`, mas o toaster só escuta no
  próprio elemento; agora o evento vai para o toaster da página, com o `window` como fallback quando não há toaster (#20).
- `modal`: `size="sm"` volta a 440px, entre `xs` (320px) e `md` (560px), como no design. O `layout="page"` continua com 620px
  (#21).

## 0.5.4 — 2026-11-21

### Correções

- Os painéis flutuantes de `date_picker`, `time_picker` (variante `input`), `datetime_picker`, a lista de países do
  `phone_input` e o "+N" do `avatar_group` não são mais cortados por ancestrais com `overflow` (corpo de `card`/`card_table`,
  tabelas). Eles vão para a camada de topo (`popover="manual"` + `position: fixed`), com o mesmo posicionamento do `dropdown`:
  abrem embaixo do campo, viram para cima perto da borda da viewport e acompanham scroll e resize. O `date_picker` `inline`
  não muda. Hook novo: `LedgerUI.AvatarMore` (#22).

## 0.5.3 — 2026-11-21

- `theme_script`: `nonce` (e atributos globais) repassados ao `<script>`, para CSP estrita (`script-src 'nonce-...'`). Sem o
  attr, a saída não muda (#18).
- `theme_switch variant="cards"`: cartões Claro, Escuro e Sistema com miniatura do modo (Sistema com as duas metades),
  `radiogroup` com setas, Enter e espaço. Usa o mesmo hook e contrato das outras variantes (`localStorage["theme"]`,
  `data-theme`, `data-theme-choice`, `ledger:theme`) e sincroniza com elas (#19).
- Tema: um bloco `[data-theme=dark] [data-theme=light]` restaura o accent claro quando um elemento claro está dentro de um
  escuro (como a miniatura clara numa página escura). Fora desse aninhamento nada muda. Esse bloco usa o accent padrão do
  kit; um app com accent próprio que dependa desse aninhamento deve repetir o próprio accent nesse seletor.

## 0.5.2 — 2026-11-21

Inclui a 0.5.1 (só no GitHub).

### `auth_split` (#17)

- `<:top>`: faixa no alto da metade do formulário (marca à esquerda, link "Já tem conta?" à direita).
- `<:page_footer>`: rodapé da metade do formulário (termos, privacidade, ajuda). O `:footer` abaixo do formulário continua.
- `<:heading>`: título com markup (destaque, quebra de linha). `title` deixa de ser obrigatório.
- `form_width`: largura da coluna do formulário pela variável `--lu-auth-form-w` (padrão 360px). A classe muda de `w-[360px]`
  para `w-(--lu-auth-form-w,360px)`, sem mudança visual. A metade do formulário passa a ser uma coluna (topo, formulário
  centralizado, rodapé).

## 0.5.1 — 2026-11-21

### Correções

- `upload`: as entradas já enviadas também têm o botão de remover, ao lado do check, com o mesmo evento e `phx-value-ref` das
  entradas em andamento. Sem `on_remove` (exemplos estáticos), o cartão concluído continua só com o check (#16).

## 0.5.0 — 2026-11-21

### Gráficos (#14)

`chart/1` (opções no formato ApexCharts):
- `chart.stacked: true`: barras empilhadas com várias séries, em colunas ou horizontais. Sem `yaxis.max`, o topo do eixo é
  arredondado.
- `annotations.xaxis`: faixas no eixo X (`x`, `x2`, `tone="neg|warn|pos|info"`, `label.text`), desenhadas atrás das séries.
- `markers.size` (número ou lista por série), `stroke.curve: "straight" | "smooth"` e `stroke.dashArray` por série.
- `tooltip`: tooltip compartilhada com o valor de cada série na categoria (`tooltip.y.formatter`) e `total: true`. Abre também
  por teclado (Tab, setas, Home/End, Esc); o SVG ganha um `<desc>` com os dados.
- `xaxis.tickAmount`: limita os rótulos do eixo X.
- `nil` como ponto sem valor: a linha quebra no buraco (também no `line_chart`), e a tooltip mostra "—".
- Formatadores novos: `thousands_br` ("12 mil"), `k` ("1,5k"), `brl_thousands` ("R$ 12 mil") e `brl_full` ("R$ 1.234,56").
  No Elixir, `format_thousands_br/1`, `format_k/1`, `format_brl_thousands/1` e `format_brl_full/1` servem para o `line_chart`.

Sem as opções novas, os gráficos existentes desenham o mesmo SVG.

### `card_table` (#15)

- `<:toolbar>` e `<:selection :let={%{count: n, selected: s}}>` dentro do card, entre o cabeçalho e a tabela. A barra de
  seleção (fundo `accent-soft`, `aria-live`) aparece enquanto houver itens em `selected`, com badge de contagem
  (`selection_label`, `selection_label_plural`, `selection_badge`).
- `loading` (`loading_rows`, `loading_label`): linhas skeleton no lugar das linhas.
- `error` com `on_retry` (`retry_label`): estado de erro com botão para tentar de novo. Prevalece sobre `loading`.

## 0.4.3 — 2026-11-21

Sem mudança nos componentes; versão de organização do repositório.

- O showcase (vitrine Phoenix), a paridade visual (`parity/`) e as ferramentas de comparação e publicação
  (`scripts/visual`, `scripts/publish`) saíram do repositório público e vivem no repositório privado de design. O repositório
  público fica só com o pacote, os testes, a documentação e os scripts que geram arquivos do próprio pacote.
- README: sem referências às pastas que saíram.

## 0.4.2 — 2026-11-21

Sem mudança nos componentes; versão de organização do repositório.

- Os dados de design (canvas, vitrine de referência, `system/` com os READMEs de API) saíram do repositório público e vivem no
  repositório privado `devaction-labs/ledger_ui_design`. O showcase, os testes e os scripts leem por `LEDGER_DESIGN`
  (padrão `../ledger_ui_design`); sem ele, o showcase compila e os testes que dependem dos dados são pulados. O pacote Hex nunca
  incluiu essa pasta.
- `scripts/publish/`: exportação estática da vitrine (showcase sem servidor, com um runtime que executa os JS commands e monta os
  hooks) e do design system no formato de artifact.
- README: exemplo do `rail_link` regenerado.

## 0.4.1 — 2026-11-21

### Correções

- `rail_module` volta a abrir e fechar. O corpo do grupo usa o atributo `hidden`, e o preflight do Tailwind v4 o esconde com
  `display: none !important`, que vence o `display` inline do `JS.toggle`/`JS.show`. Agora o clique alterna o próprio atributo
  (`JS.toggle_attribute({"hidden", "hidden"})`), e fechar usa `JS.set_attribute({"hidden", ""})` (#11).
- O mesmo problema foi corrigido nos outros alvos escondidos pelo atributo `hidden`: grupos do `sidebar_nav_group` (incluindo o
  acordeão) e do `sub_nav`, caixa do `sidebar_profile`, resultados da busca e notificações do `header`, menu do
  `horizontal_nav_menu`/`horizontal_nav_link`, menus de time e usuário do `sidebar`, menu do `navbar_user` e popover do
  `theme_picker` (#11).

## 0.4.0 — 2026-11-21

### Correções

- `breadcrumb`: o conteúdo dinâmico dos `<:item>` volta a acompanhar os assigns no LiveView. O slot era desenhado dentro dos
  componentes internos a partir de um mapa derivado, e o rastreamento de mudanças não via a troca (#2).
- `avatar`: foto em retrato ou paisagem não sai mais do círculo (`absolute inset-0` na `<img>`). O mesmo vale para as fotos do
  cartão de usuário e dos logos do `app_shell`/`sidebar` e para o avatar de pessoa do `select` (#1).

### Atributos novos

- `chip`: `size="sm|md|lg"` (24, 30 e 32px; o padrão `md` não muda) (#5).
- `navbar_search`: `size="sm"`, compacto com 32px, raio de 8px e `px-2.5` (#3).
- `page_header`: `show_heading={false}` omite o `<h1>`; `density="compact"` usa 24px de padding no topo, em vez de 26px (#4).
- `sidebar`/`framed_sidebar`: a largura recolhida vem de `--lu-rail-collapsed` (padrão 60px) e pode ser definida com
  `collapsed_width={72}` (#9). A classe muda de `data-[collapsed]:w-[60px]` para `data-[collapsed]:w-(--lu-rail-collapsed,60px)`,
  sem mudança visual.
- `insight_button`: com `navigate`, `patch` ou `href`, gera um `<.link>`; `icon="..."` mostra um ícone no lugar do contador e
  vence o `count` (#7).
- `stat_item`: `value_id` (vira o `id` do valor), slots `:inner_block` e `:footer`. `kpi_card`: slot `:footer` no rodapé e
  `value_id` também na variante canvas (#10).
- `rail_link`: slot `<:trailing>` (ex.: `<.kbd>⌘K</.kbd>`) e `variant="sub"` (sub-link de 32px). `rail_module`: `badge` nos `:item`
  filhos. `rail_heading`: `variant="sans"` (11.5px, maiúsculas, peso 500) (#6).
- `notification_center` (variante `classic`): slot `:actions` e `closable` no cabeçalho; `size="sm"` no sino (32px);
  `count_tone` (attr ou por aba) deixa o contador neutro e aplica o tom só na aba selecionada, que acompanha a troca de aba
  via `group-aria-selected:*`, sem JS novo (#8).

## 0.3.0 — 2026-11-21

Os componentes são HEEx estilizado **só com utilitários do Tailwind CSS v4**; o pacote deixa de trazer folhas de estilo de componente.

### Quebra de compatibilidade

- **Sem `ledger.css` nem `ledger_ui.css` de componentes, sem classes `lu-*`.** `priv/static/ledger.css` e `priv/static/ledger_ui.css`
  foram removidos, assim como os exports de CSS do `package.json`. O app hospedeiro roda o Tailwind v4 e importa o tema do pacote
  (`assets/css/ledger_ui.css`: tokens, `@theme`, base e `@keyframes`, com o `@source` da `lib/` do pacote):

  ```css
  @import "tailwindcss";
  @import "../../deps/ledger_ui/assets/css/ledger_ui.css";
  ```

  Quem estilizava com `lu-*` ou com `var(--ink)`/`var(--accent)` passa a usar os utilitários do kit (`bg-panel`, `text-ink`,
  `border-line`, `bg-accent`...) ou as variáveis `--lu-*`. O `package.json` exporta `./ledger_ui.css`, `./css` e `./css/ledger_ui.css`
  (todos para `assets/css/ledger_ui.css`) e o módulo ES continua em `import {Hooks, DOM} from "ledger_ui"`.
- Os hooks não consultam mais classes `lu-*`: usam `data-part`, `data-state` e `aria-*` (os nós criados pelo JS recebem classes por
  `data-lu-cls`/`data-lu-config`, gerados no Elixir). Quem sobrescrevia seletores `.lu-*` precisa trocá-los por `[data-part=...]`.
- `card`: a superfície `flat` agora é o cinza (`bg-sunken`); o antigo `flat` da bandeja é `panel`; `canvas` e `page` são variantes
  novas. `table`: tamanho, cor e família do texto das células com especificidade zero (a classe da célula vence), seta de ordenação
  ao passar o mouse nas colunas inativas.
- `mix ledger_ui.install` e a skill passam a descrever o setup com o Tailwind v4.

### Tema como no Flux

- Duas entradas: o accent (`--color-accent`, `--color-accent-content`, `--color-accent-foreground`) e a escala de cinza
  (`--color-gray-50…950`). Tons 50–900 do accent, fundo suave, foco, fundos, bordas, textos e as cores do gráfico derivam delas em
  oklch; o padrão reproduz o Ledger. O snippet "Tema próprio" do README muda accent e cinza em **todos** os componentes.
- Utilitários do kit: `bg-accent`, `text-accent-content`, `bg-accent-50…900`, `bg-accent-soft`, `bg-page|shell|tray|panel|sunken|hover|selected`,
  `border-line`, `text-ink|ink-2|muted|subtle`, `bg-pos|neg|warn|info|lime|violet`, `shadow-xs…lg|btn`, `rounded-xs…2xl`, `font-sans|display|mono`.
- `LedgerUI.Color`: as cores semânticas (`color=`) em quatro variáveis locais (`--c`, `--c-on`, `--c-soft`, `--c-ink`).
- A paleta `crepusculo` (`data-palette`) alimenta o accent pelas mesmas entradas; modo (`data-theme`) e paleta continuam independentes.
- Vitrine: gerador de tema em `/temas` (accent + cinza), com o CSS pronto para colar.

### Componentes e atributos novos (rodadas de correção)

- `progress_ring/1`, `tooltip_tip/1` (só o balão), `count/1` e `delta/1` (em `badge`; `dot="live"` pisca por opacidade),
  `select` `listbox/1` público (painel estático), `dropdown` `menu_panel/1` público.
- `card variant="panel|canvas|page"`, `card_body` com padding; `pagination arrows_at="sides"`; `view_switcher` `stretch`;
  `calendar` mini `sm|md|lg`, faixa de uma semana e demo de escolha/intervalo; `time_picker_panel` na variante lista;
  `color_picker` `compact`/`row` (amostras 20/26/34px); `signature_pad name_input`; `text_editor` densidade compacta e barra animada.
- Atributos `loop`/`demo` (movimento do canvas feito pelo próprio componente, sem mock): `number_input`, `switch`, `checkbox`,
  `otp_input`, `textarea`, `tags_input`, `password_input`, `upload`, `breadcrumb`, `tabs`, `range`, `carousel`, `timer`, `cash_timer`,
  `avatar` (`speak`), `bar_chart`/`donut_chart`, `pixel_card` (`lit`), `sub_nav`, `connection_banner` (`state=off|re|on|cycle`),
  `command_palette` (`state="no_match"`), `toast_card` (`steps`), `navbar` (busca digitando, sino).
- `app_shell`/`sidebar`: cor e contador no link, título de navegação, contador no trilho, `min_height`; `theme_picker open`, `theme_switch`
  com `value` e slot de ícone; `ai_tool_trace` bare, `ai_chat` `default`/`canvas` e compacto; `kanban` local; `flow` com ramificação;
  `empty_state`/`error_state` compactos e flutuantes, `logo` com tom/glifo, `fab` estático.
- `pillbox`/`tags_input`: as etiquetas são os chips do design, `removable`/`chevron`; a linha "criar" só aparece com `create`.
- Senha: id seguro para nomes com colchetes, bolinhas de 18px e olho de 16px; `phone_input` com o prefixo discreto, sem seta.
- `Form.field` renderiza `inner_block`, `below` e `aside` no lugar (slots não passam como atributo: mantêm o change tracking);
  `Icon.svg_class/1` devolve as classes do `<svg>` para os hooks; `modal placement="top|bottom"` e o alinhamento mantém o centro.
- Vitrine: os exemplos são componentes reais (sem marcação crua) e os dez templates de tela usam só componentes da biblioteca.

### Correções

- `range`: o valor inferior do par é `--lu-rlo` (não colide com o ângulo `--lu-a` do aura).
- `steps`: os conectores têm 2px e ficam alinhados ao pixel; `code_block` mantém a família `monospace` do navegador.
- `theme_toggle`/`theme_switch`: o sol aparece no escuro (o original só trocava o atributo `data-icon`, nunca o desenho).
- `small` volta ao `smaller` do navegador (o preflight do Tailwind põe 80%), pela camada `base` do tema.

### Ferramentas

- Paridade de pixels `parity/run.py` (original `lu-*` x HEEx, em claro, escuro, crepúsculo e crepúsculo escuro; `--theme` com accent fúcsia + cinza slate),
  comparação visual canvas x vitrine `scripts/visual/` e `MIGRATION_REPORT.md` com os números finais. Nada disso vai no pacote Hex.
- README: instalação, temas, paletas, "Tema próprio" e um exemplo por componente (`mix run scripts/gen_readme_components.exs`),
  compilados por `test/readme_examples_test.exs`.

## 0.2.0 — 2026-11-21

Design v3 (paleta Crepúsculo, app em tela cheia, templates de página), API da vitrine completa, ícones Hugeicons sob demanda (`mix ledger_ui.icons`), skill do Claude Code (`mix ledger_ui.gen.skill`), movimento dos overlays e gráficos responsivos.

### A API da vitrine vira real

- Os nomes que a vitrine usa e faltavam são componentes de verdade (mesmos attrs e slots do componente de que
  são apelido, então `__components__/0`, os avisos de compilação e a skill os enxergam): `progress_bar`,
  `number_stepper`, `range_slider`, `radio` (um radio ou um grupo) e `radio_choice`, `cover_card`, `sheet`, `menu`,
  `typography`, `command_palette_dialog`, `date_time_picker`, `empty_state_card`, `rich_text_editor`,
  `comment_editor`, `icon_rail`, `shell_floating`; e `container`, `inline_empty`, `tree` (a árvore como dado) e
  `sub_nav`, novos. `list/1` não existe de propósito (é o do CoreComponents); a vitrine fica com `description_list`.
- `use LedgerUI, only: [...]` e `except: [...]` (nomes ou `nome: aridade`), para quem tem um CoreComponents com
  `button`, `input`, `table`, `header`, `icon`, `modal`...; um nome desconhecido derruba a compilação. README e
  moduledoc explicam.
- Slots que faltavam: `:trigger` em `dropdown`, `action_menu`, `filter_menu`, `context_menu` e `tooltip` (neste, o
  `trigger="click"` e o `content="..."` em forma de texto passam por `rest`), `:title` em `modal` e `drawer` (o
  `title="..."` continua valendo), `:actions` em `modal`, `:item` em `accordion`, `:option` em `segmented`, `:item` e
  `:view` em `sidebar`.
- Attrs que faltavam: `logo` `name`/`context`; `alert` `title`/`description` e `accent` sem valor; `status_toast`
  `status`/`title`/`action`; `divider` `label`; `tabs` `:tab active`; `modal` `show`; `drawer` `floating`;
  `icon_button` `color`/`shape` e as variantes do `button`; `bar_chart` `data`; `calendar` `month`; `color_picker`
  `swatches`; `date_picker` `range`; `password_input` `strength`; `scrollspy` `target`; `theme_picker` `current`;
  `time_picker` `step`; `timer` `seconds`; `step_group` `steps`/`current`; `trace` `spans`; `timeline` `items`;
  `ai_tool_trace` `steps`; `conversation_list` `current`; `sidebar` `workspace`; `tree_item` `icon="nome"`;
  `context_menu` `placement`; `illustration` `color`; `variant` como apelido do `layout`/`shape` em
  `description_list`, `form_section` e `pagination`; `navbar variant="canvas"`.
- `test/support/vitrine_code_known.ex` só guarda artefatos do gerador (modificadores do canvas escritos como
  `variant=`, `<.chip>` com prop de outro componente) e a decisão do `list`, cada um com o motivo.

### Design v3: paleta Crepúsculo, app em tela cheia e vitrine v2

- Paleta `crepusculo` (`<html data-palette="crepusculo">`, tokens claro/escuro no `ledger.css`): `theme_picker` a lista
  (`themes/0` ganha "Crepúsculo"), o hook guarda a escolha em `localStorage["ledger-palette"]` (lê a chave antiga
  `ledger-theme`) e `theme_script/1` a aplica antes da primeira pintura. `LedgerUI` e `theme_switch` documentam
  modo e paleta como duas chaves independentes.
- `app_shell full` (`lu-app full`: tela cheia, sem moldura); o `app/1` dos templates usa `lu-app full`.
- `button icon="nome"`: o ícone antes do rótulo (`icon` continua aceitando `true` para o botão quadrado só de ícone);
  `stat_item` aceita `delta`, `hint`, `goal`, `spark` e `delta_tone`; `aura motion` é apelido de `mode`.
- Showcase: seletor de paleta no topo e página "Temas" como na vitrine v2 (`data-palette` no `<html>`, `lu-palette`),
  os templates aceitam `?palette=crepusculo`, `/templates/paleta` (quadro `TCrepPaleta`) e `/templates/tabela-app`
  ("Pedidos · interativa"); o índice `/templates` lista os da `t/index.json` na mesma ordem e com os mesmos títulos,
  mais o grupo Crepúsculo. Paridade com os quadros `TCrep*` e com `design/vitrine/t/*.html`; o painel agora é
  comparado fora do gráfico de linha.
- Vitrine v2: as seções "Referência visual" saíram (os exemplos foram renumerados), `retired.json` deixou de existir
  e os demos "Referência visual" do canvas não viram extras. `test/vitrine_code_test.exs` compila o HEEx de cada
  seção contra a biblioteca; as que ainda não compilam estão em `test/support/vitrine_code_known.ex`, com o motivo.

### Gaveta e modal: movimento e dados do exemplo

- Gaveta/modal (`layout="page"` e hook `LedgerUI.Overlay`) com o movimento da vitrine: fundo .22s, gaveta .32s,
  modal opacidade .2s + transform .28s, curva `cubic-bezier(.2,.8,.2,1)` nos dois sentidos. A gaveta da página
  não deslizava porque o foco rolava o `.lu-app` (`overflow: hidden`); agora é `overflow: clip`.
- Showcase `/templates/tabela`: cada pedido tem seus itens, desconto, histórico e passos coerentes com a linha da
  tabela; `?pedido=` e `tabela-gaveta` começam sem seleção.

### Ícones e skill

- `mix ledger_ui.icons` (`get`, `sync`, `search`, `update`): baixa os ícones Hugeicons Stroke Rounded que a app usa
  para `config :ledger_ui, :icons_path` (commit fixado, `.hugeicons.json`, `LICENSE.md`), convertidos para o formato do kit.
  `<.icon>` os lê de `LedgerUI.Icons` (`:persistent_term`, recarrega ao achar a pasta alterada); embutidos vencem.
- Skill do Claude Code: `mix ledger_ui.gen.skill` e `mix ledger_ui.install` escrevem `.claude/skills/ledger-ui/`
  (`SKILL.md` + `references/<componente>.md`) a partir do pacote instalado; o compilador opt-in `:ledger_ui_skill`
  a regenera quando a versão muda (não faz nada em `:prod`).

### Integração

- `use LedgerUI` importa só function components e os helpers documentados (`show_toast/2`, `dismiss_alert/0`...);
  os helpers internos (`Chart.num/1`, `money/1`...) não vazam mais. Teste: `use_imports_test.exs`.
- Uma só paisagem: `Illustration.summit/1` (`svg.lu-summit`, tokens `--hero-*`, attr `tone`); `hero_summit/1` e
  `auth_art/1` delegam a ela.
- Novos: `button canvas` (`lu-btn`), `number_input canvas`, `segmented stretch`/`role`, `checkbox style` (vai no `label`).
- Showcase: as seções do vitrine que o canvas aposentou saem da página; as demais são renumeradas a partir de 01.

### Templates

- Showcase: seção "16 · Templates" (`/templates`) com nove telas LiveView do canvas (auth, painel,
  tabela de pedidos com gaveta e modal) e teste de paridade contra os quadros.
- `auth_page/1` e `auth_art/1` (tela `lu-auth`); `bulk_bar variant="float"` (`lu-bulkfloat`);
  `drawer` e `modal` com `layout="page"` (sobreposição controlada pelo LiveView; o modal vira
  `<form>` com `phx-submit`/`phx-change`).
- `line_chart sub_delta`; `alert` com `color`/`variant` nulos; `checkbox size={nil}`; `otp_input
  autofocus` marca a primeira caixa vazia (`on`); a rosca mostra `45%` em vez de `45.0%`;
  `label_aside` dos campos fica numa linha com o rótulo (`lu-row`).

## 0.1.0 — 2026-11-20

Primeira versão do Ledger UI: function components para Phoenix LiveView com o visual do canvas
"Ledger UI · Componentes" (claro e escuro).

### Componentes

- 140 componentes em 15 grupos, 110 módulos (`use LedgerUI` importa todos): fundamentos, ações,
  formulários (texto, seleção, datas e valores), exibição, métricas e gráficos, tabelas, fluxo de
  trabalho, feedback, navegação, sobreposições, estrutura e shell, temas e marca, IA.
- API dos function components conforme os guias do design system (`design/system/components`).
- Formulários aceitam `field={@form[:x]}`; listas e tabelas aceitam `@streams`.

### Arquitetura

- Classes resolvidas em compilação (`@styles` por módulo), `data-part`, prefixo global `keep-`.
- CSS do canvas sem alterações (`ledger.css`) e complemento `ledger_ui.css` para controles reais,
  estados de overlay e classes extras. Sem Tailwind.
- JS como módulo ES (`ledger_ui.esm.js`) exportando `{Hooks, DOM}`: 58 hooks `LedgerUI.*` e
  `DOM.onBeforeElUpdated` para preservar estado do cliente entre patches.
- Ícones Hugeicons renderizados no servidor; gráficos em SVG no servidor; ARIA no HTML do servidor.
- Abrir/fechar overlays com `Phoenix.LiveView.JS` (`LedgerUI.open/close/toggle`), sem ida ao servidor.

### Vitrine

- `showcase/`: app LiveView que replica a vitrine do kit (`mix phx.server`, porta 4100), com
  exemplos em HEEx e teste de paridade contra o canvas (`mix test test/parity_test.exs`).
