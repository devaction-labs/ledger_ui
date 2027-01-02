# Ledger UI

Componentes Phoenix LiveView com o design Ledger UI: HEEx estilizado **só com utilitários do Tailwind CSS v4**.
Nenhuma classe CSS do pacote, nenhum CSS de componente: o pacote traz apenas o tema (tokens, `@theme`, base e `@keyframes`).
Sem `lu-*`; o visual vem das utilitárias que o Tailwind do **seu** app gera a partir de `lib/` do pacote.

## Requisitos

- **Elixir** `~> 1.20` e **Phoenix** `~> 1.8`.
- **`phoenix_live_view` 1.2.13 ou mais novo.** A faixa declarada é `~> 1.2 and >= 1.2.13`: a serialização de `%JS{}` exige a 1.2 e os ganhos de diff só se sustentam a partir da 1.2.13 (atributos globais só contam como alterados quando mudam).
- **Tailwind CSS v4**, que gera as utilitárias a partir de `lib/` do pacote (veja Instalação).
- **Navegadores:** versões atuais de Chrome e Edge, Firefox e Safari. O piso estimado é Chrome/Edge 119, Firefox 128 e Safari 16.4, por causa de cor relativa em `oklch(from ...)`, `@property`, `color-mix()` e do próprio Tailwind v4; `:has()` e `@starting-style` (só a entrada animada) exigem versões um pouco mais novas em alguns casos, a Popover API tem detecção e cai para o comportamento anterior, e `contenteditable="plaintext-only"` (usado pelo `number_input`) é mais recente no Firefox. O piso vem da leitura do CSS e dos hooks e ainda não foi verificado em Safari nem em Firefox reais.
- **Direção do texto:** só da esquerda para a direita. **RTL não é suportado**: o kit não foi desenhado nem testado para `dir="rtl"`.

## Instalação

```elixir
# mix.exs
def deps do
  [{:ledger_ui, "~> 0.50.0"}]
end
```

CSS: o Tailwind v4 do app precisa rodar (no Phoenix 1.8 já roda, via `tailwind` do `mix.exs`). Importe o tema **depois** do Tailwind:

```css
/* assets/css/app.css */
@import "tailwindcss";
@import "../../deps/ledger_ui/assets/css/ledger_ui.css";   /* já traz o @source da lib do pacote */
```

O `@source "../../lib"` está dentro do `ledger_ui.css`: o Tailwind lê os componentes do pacote e gera só as utilitárias usadas.
Nada mais é carregado (não há `ledger.css` nem outra folha). O corpo recebe `font-size: 14px` (no `body`, nunca no `html`,
para os `rem` do Tailwind continuarem em 16px).

JavaScript (hooks dos componentes com comportamento no cliente):

```js
// assets/js/app.js  (esbuild: adicione a pasta deps ao NODE_PATH)
import {Hooks as LedgerHooks} from "ledger_ui"

new LiveSocket("/live", Socket, {
  hooks: {...LedgerHooks},
  params: {_csrf_token: csrfToken}
})
```

Não há mais passo `dom:`: menus, painéis, modais e gavetas continuam abertos e posicionados depois de um patch do servidor
porque os hooks usam a API do LiveView 1.2 (`this.js().ignoreAttributes`, `setAttribute`, `addClass`), com o estado "sticky".
A opção `dom: {onBeforeElUpdated(from, to) { LedgerDOM.onBeforeElUpdated(from, to) }}` é legada e não faz mais nada (o `DOM` continua
exportado e pode ficar configurada em apps que a 0.12.0 já tinham; os atributos `keep-*` e o evento `lu:sync` não existem mais):
os campos (cor, data, hora, número e intervalo) mantêm o valor do cliente sozinhos, com ou sem ela.
`dom: DOM` é recomendado só para as transições de página (`<html data-lu-transitions>`, View Transitions): o `DOM.onDocumentPatch` abre a
transição quando a resposta da navegação chega (ver `guides/shell-live.md`, seção 6).

As chaves de `Hooks` são `"LedgerUI.<Nome>"`. O módulo ES é `priv/static/ledger_ui.esm.js` (o `package.json` aponta para ele).
Sem bundler, sirva `priv/static` (`Plug.Static at: "/ledger_ui", from: {:ledger_ui, "priv/static"}`) e use
`<script type="module">` com `import {Hooks, DOM} from "/ledger_ui/ledger_ui.esm.js"`.
`ledger.js` é só a biblioteca de gráficos/runtime (`window.LedgerUI`); os ícones são renderizados no servidor.

`LedgerUI.open/2`, `close/2` e `toggle/2` abrem/fecham elementos (classe `open`) via `Phoenix.LiveView.JS`;
no servidor use `LedgerUI.open(socket, id)`.

`LedgerUI.JS.insert_at_cursor/1` (chamado pelo nome completo, não vem no `use LedgerUI`) insere um texto na posição do cursor de um
`textarea` ou `input` de texto, sem ida ao servidor (p.ex. uma lista de variáveis num editor de modelos). O texto substitui a seleção,
o campo recebe o foco e um evento `input` (para o `phx-change`); um campo nunca focado recebe o texto no fim. `maxlength` não limita:

```heex
<.textarea id="msg" name="msg" tokens />
<button type="button" phx-click={LedgerUI.JS.insert_at_cursor(to: "#msg", text: "{{cliente.nome}}")}>Nome</button>
```

## Performance

O guia [LiveView eficiente](guides/liveview-eficiente.md) reúne 26 regras com as fontes e as decisões analisadas e não recomendadas (colocated hooks, LiveComponents).

**Compressão do websocket.** O Phoenix vem com ela desligada. Os diffs do LiveView são texto repetitivo e comprimem de 30 a 70 vezes
(medido: uma tabela de 500 linhas, 4,26 MB sem compressão, vira 61 KB com gzip). Ligue no endpoint do app:

```elixir
# lib/my_app_web/endpoint.ex
socket "/live", Phoenix.LiveView.Socket,
  websocket: [compress: true, connect_info: [session: @session_options]]
```

**Tabelas.**

- `<.table rows={@users} row_id={&"user-#{&1.id}"}>`: passe um `row_id` único e o LiveView atualiza só a linha que mudou (sem `row_id`, ou com id repetido, a lista é acompanhada por posição, e inserir no topo reenvia as linhas seguintes).
- Tabela manual (`table_row` dentro de um `:for` do app): use `:key`. Sem ele, inserir uma linha no topo reenviou 63% do payload numa tabela de 500 linhas.

  ```heex
  <.table_row :for={user <- @users} :key={user.id}>
    <:cell>{user.name}</:cell>
  </.table_row>
  ```
- Listas longas ou que crescem: use streams (o servidor não guarda os itens), com `limit:` para não acumular linhas no DOM (`stream(socket, :users, users, limit: -100)`). Ressalva: não use `limit:` (nem `at:` positivo) com `row_groups` (stream com `:expand`, ou com `details` e painel ou colunas `priority`) nem com o slot `:empty`: o `limit:` conta todos os filhos do contêiner, inclusive `<thead>`, `<tfoot>` e o estado vazio, e a tabela pode perdê-los. Use `at: 0` ou `at: -1` e tire as linhas antigas com `stream_delete/3`.

**Classes e ícones.** O kit evita reenviar nos diffs as classes e os ícones que não mudaram (#85); por exemplo, trocar o texto de um botão com ícone passou de 2 180 B para 45 B (sem compressão).

**JavaScript.** `import {Hooks, DOM} from "ledger_ui"` registra os 74 hooks (107 KB gzip no bundle minificado do esbuild). Se a página não usa os pesados, importe só o core (56 hooks + `DOM`, 66 KB gzip) e acrescente, um a um, os que precisar:

```js
// assets/js/app.js
import {Hooks as LedgerHooks, DOM as LedgerDOM} from "ledger_ui/core"
import Chart from "ledger_ui/hooks/chart"
import PhoneInput from "ledger_ui/hooks/phone_input"

const hooks = {...LedgerHooks, "LedgerUI.Chart": Chart, "LedgerUI.PhoneInput": PhoneInput}
```

Ficam fora do core: `ai_composer`, `calendar`, `chart`, `code_block`, `color_picker`, `date_picker`, `datetime_picker`, `donut_chart`, `flow`, `image_input`, `line_chart`, `phone_input`, `pixel_card`, `signature_pad`, `sortable`, `text_editor`, `time_picker`, `treeview` (a lista está em [`scripts/gen_hooks_index.exs`](https://github.com/devaction-labs/ledger_ui/blob/master/scripts/gen_hooks_index.exs)). Um componente cujo hook não foi registrado só perde a parte interativa.

Com o formato padrão do Phoenix (esbuild `iife`, sem `splitting`) todo `import()` entra no bundle. Para carregar um hook só quando o elemento aparece, use `splitting: true` com `format: "esm"` e o helper `lazyHook`, que monta o hook real quando o módulo chega (e repassa `disconnected` e `destroyed` se vierem antes):

```js
import {Hooks, lazyHook} from "ledger_ui/core"
const hooks = {...Hooks, "LedgerUI.Chart": lazyHook(() => import("ledger_ui/hooks/chart"))}
```

Sem `splitting` o `lazyHook` funciona igual, só não economiza nada.

Para não montar essa lista à mão, a entrada `ledger_ui/lazy-hooks` traz os mesmos 77 hooks, com as mesmas chaves, já divididos: 26 importados direto (shell, sidebar, toaster, link ativo, dropdown, overlay, tema e os que aplicam estado salvo ou escutam `phx:*` no `mounted`; a lista comentada está em [`scripts/gen_hooks_index.exs`](https://github.com/devaction-labs/ledger_ui/blob/master/scripts/gen_hooks_index.exs)) e os outros 51 como `lazyHook`. Com `splitting: true` e `format: "esm"` o chunk inicial fica em 32 KB gzip e cada hook restante é baixado quando o primeiro elemento dele monta; sem `splitting` funciona igual, sem economia. Um hook lazy perde o `push_event` que chegar antes do chunk dele: se o app envia um evento a um gráfico, timer, carrossel ou editor logo no `mount`, registre esse hook direto.

```js
import {Hooks as LedgerHooks, DOM as LedgerDOM} from "ledger_ui/lazy-hooks"
import Chart from "ledger_ui/hooks/chart" // só se o app envia "ledger:chart" no mount

const hooks = {...LedgerHooks, "LedgerUI.Chart": Chart}
```

**Cromo persistente.** Shell, sidebar, toaster e paleta de comandos reenviam o mesmo HTML a cada navegação (medido: ~170 KB por navegação no formato da pesquisa). Ponha o cromo num LiveView aninhado e sticky, no layout, e ele sobrevive às navegações entre LiveViews:

```heex
<%!-- lib/my_app_web/components/layouts/root.html.heex --%>
{live_render(@conn, MyAppWeb.ShellLive, id: "shell", sticky: true)}
```

(`@conn` no layout raiz, que é renderizado fora do LiveView; dentro de um template de LiveView use `@socket`.)

No layout Aurora o kit já traz as duas metades: `<.shell layout="aurora" sticky>` desenha só o cromo (o rail, fixo ao lado da página) no `ShellLive`, e cada página renderiza `<.shell_main>`, o painel na mesma grade, sem o cromo (com `focus_on_patch` e `scroll_memory`). O exemplo completo (layout raiz, roteador e `ShellLive`) está na doc de `LedgerUI.Components.Shell`, "Persistent shell".

**`live_session` e o cromo persistente.** Um LiveView sticky só sobrevive à navegação dentro da mesma `live_session`: o LiveView documenta que "Redirecting between `live_session`s will always force a full page reload". Se o roteador tem uma `live_session` por módulo ou por plano, quase todo clique no menu troca de `live_session` e recarrega a página, e o shell sticky não ajuda. Nesse caso junte as rotas numa só `live_session` e decida o requisito por rota num `on_mount` (lendo `socket.view` ou o `metadata:` da rota), em vez de uma sessão por requisito.

**`command_palette` com `defer_items`.** Com a paleta fechada, os itens não vão no HTML: `defer_items` manda um JSON compacto e o hook monta as linhas ao abrir (abrir continua instantâneo; 40 itens passam de ~54 KB para ~10 KB por montagem). Ponha em toda paleta que tenha mais que alguns itens:

```heex
<.command_palette id="palette" items={@pages} defer_items />
```

**Embrulhando um componente.** Não chame um componente do kit com `{@rest}` (nem `{assigns}`) dentro de um wrapper HEEx. O LiveView entrega `__changed__: nil` ao componente do kit, que então reenvia tudo a cada chamada (medido num `card_table` de 25 linhas: selecionar uma linha passa de ~1 KB para ~81 KB sem compressão, e trocar o texto de um badge, de 28 B para 403 B). O HTML sai igual, então o custo não aparece na tela. Delegue por função, que preserva o `__changed__` recebido:

```elixir
# lento: o kit recebe __changed__: nil
def status_badge(assigns) do
  ~H"""
  <.badge variant="soft" color={@color} {@rest}>{render_slot(@inner_block)}</.badge>
  """
end

# rápido: chamada de função, o __changed__ recebido é preservado
def status_badge(assigns) do
  assigns |> assign(:variant, "soft") |> LedgerUI.Components.Badge.badge()
end
```

Wrappers de campo que só traduzem erro não são necessários: use `config :ledger_ui, :error_translator, {Mod, :fun}`. `mix ledger_ui.doctor` aponta, com `arquivo:linha`, os wrappers com `{@rest}`, os `:for` sem `:key` e o que mais o kit já cobre. Veja também o guia [LiveView eficiente](guides/liveview-eficiente.md) e o [UPGRADING](UPGRADING.md).

## Uso

```elixir
# em MyAppWeb.html_helpers/0 (ou onde importa componentes)
use LedgerUI
```

```heex
<.button color="primary" icon="huge-sparkles">Novo</.button>
```

### Junto com o CoreComponents do Phoenix (`only` / `except`)

O `use LedgerUI` importa todos os componentes. Os nomes que o `CoreComponents` gerado pelo Phoenix 1.8 também define
(`button`, `input`, `table`, `header`, `icon`, `modal`, `label`, `error`...) ficam ambíguos onde são chamados: o
compilador recusa `<.button>` se dois módulos importados têm `button/1`. Escolha de quem é cada nome com `except:`
(todos menos estes) ou `only:` (só estes); o nome vale para qualquer aridade, `nome: 1` para uma só:

```elixir
# em MyAppWeb.html_helpers/0
import MyAppWeb.CoreComponents
use LedgerUI, except: [:button, :input, :table, :header, :icon, :modal, :label, :error]

# ou só o que interessa
use LedgerUI, only: [:card, :badge, :progress_bar, :sidebar, :tabs]
```

O que ficou de fora continua à mão pelo módulo (`<LedgerUI.Components.Button.button>`), ou por um `import` seu com
prefixo. Um nome que não é componente do Ledger UI derruba a compilação.

## Temas e paletas

Duas chaves independentes no `<html>`: o **modo** e a **paleta**.

```html
<html data-theme="light"> <!-- ou "dark" -->
<html data-theme="dark" data-palette="crepusculo">
```

* `data-theme="light|dark"` troca o modo (todo componente tem `dark:`); `<.theme_switch>` alterna e guarda a escolha.
* `data-palette="panelo"` é a paleta padrão desde a Fase 9 (neutro quase preto, um acento azul, superfícies chapadas, raios 6/8/10/14/18); sem o atributo vale o Panelo.
  `ledger` (Aurora, o padrão até a Fase 9), `classic`, `crepusculo` (índigo, Inter Tight nos títulos, céu rosado) e `midone` continuam por `data-palette`.
  `<.theme_picker>` escolhe a paleta. Qualquer modo combina com qualquer paleta.
* `<.theme_script />` no `<head>` do layout raiz aplica o modo e a paleta guardados antes da primeira pintura (sem flash).
* O tema declara `color-scheme` (`light` em `:root` e `[data-theme="light"]`, `dark` em `[data-theme="dark"]`): barras de rolagem,
  `<select>` nativo, `<input type="date">` e autofill acompanham o modo sem CSS do app. Um `[data-theme="light"]` dentro de um
  `dark` volta a `light`. As paletas não mexem nisso: valem em qualquer modo.

### Usar o Ledger só numa parte do site

Por padrão a camada `base` pinta o `body` (fundo, cor, fonte 14px/20px, suavização e `font-feature-settings`). Se o app só usa o kit
numa parte (por exemplo, app logado com a landing pública fora do Ledger), desligue a regra no `body`; o escopo `[data-ui="ledger"]`
recebe a mesma regra:

```heex
<body data-lu-base="off">
  <div data-ui="ledger">...</div>   <%!-- tipo, cor e fundo do Ledger só aqui --%>
</body>
```

Sem `data-lu-base` nada muda. Os seletores usam `:where()`, então a especificidade é zero e qualquer regra do app sobrescreve.

### Tema próprio

Como no Flux, o kit lê só duas entradas: o **accent** (3 variáveis) e a **escala de cinza** (`--color-gray-50…950`). Todo o resto
(tons 50–900 do accent, fundo suave, foco, fundos, bordas e textos) deriva delas em oklch; o padrão reproduz o Ledger.
Cole isto no `app.css`, depois dos dois `@import`s, e **todo** componente muda de accent e de cinza (a vitrine tem um gerador em `/temas`):

```css
@theme {                                   /* cinza: troque a escala inteira */
  --color-gray-50: var(--color-slate-50);
  --color-gray-100: var(--color-slate-100);
  --color-gray-200: var(--color-slate-200);
  --color-gray-300: var(--color-slate-300);
  --color-gray-400: var(--color-slate-400);
  --color-gray-500: var(--color-slate-500);
  --color-gray-600: var(--color-slate-600);
  --color-gray-700: var(--color-slate-700);
  --color-gray-800: var(--color-slate-800);
  --color-gray-900: var(--color-slate-900);
  --color-gray-950: var(--color-slate-950);
}
@theme {                                   /* accent */
  --color-accent: var(--color-fuchsia-600);
  --color-accent-content: var(--color-fuchsia-600);   /* texto colorido sobre o fundo */
  --color-accent-foreground: var(--color-white);      /* texto sobre o accent cheio */
}
@layer theme {
  [data-theme=dark] {                      /* o accent no escuro */
    --color-accent: var(--color-fuchsia-500);
    --color-accent-content: var(--color-fuchsia-400);
    --color-accent-foreground: var(--color-white);
  }
}
```

Utilitários do kit para o seu próprio HEEx: `bg-accent`, `text-accent-content`, `text-accent-foreground`, `bg-accent-50…900`,
`bg-accent-soft`, `bg-page|shell|tray|panel|sunken|hover|selected`, `border-line`, `text-ink|ink-2|muted|subtle`, `bg-inverse text-on-inverse`,
`bg-pos|neg|warn|info|lime|violet` (+ `-soft`), `shadow-xs…lg|btn`, `rounded-xs…2xl`, `font-sans|display|mono`.
A vitrine (página **Temas**) tem o gerador de tema com o CSS pronto para colar.

### Gradiente da marca

`--lu-fill-brand` vai do tom escuro do kit ao accent e segue o tema e o `--color-accent`. É opcional, peça a peça: `button variant="brand"`,
`segmented selected_style="brand"`, `sidebar active_style="brand"`, `progress variant="brand"`, `tone="brand"` nas barras e colunas e
`stroke: "brand"` no `line_chart`. No seu HEEx: `bg-fill-brand text-on-fill-brand`. Para outro gradiente, redefina as pontas no CSS do app:

```css
:root, [data-theme], [data-palette] {
  --lu-fill-brand-from: #1a1033;
  --lu-fill-brand-to: #6d2b93;      /* com o texto em --lu-on-fill-brand (#fafafa): confira 4,5:1 */
}
```

### Cores semânticas (`color=`)

`neutral`, `primary` (o accent), `secondary`, `info`, `success`, `warning`, `error`, `dark`, `white`, `lime`, `light`, `mono`, `current`.
`LedgerUI.Color.vars/1` devolve as quatro variáveis locais (`--c`, `--c-on`, `--c-soft`, `--c-ink`) que as variantes leem.

## Idioma / Locale

Todo texto padrão dos componentes (rótulos, `aria-label`, `title`, placeholders, textos só para leitores de tela, estados vazios, paginação, nomes de meses e dias da semana, toasts, upload, paleta de comandos, IA...) existe em inglês (`"en"`), português do Brasil (`"pt_BR"`, também aceito como `"pt"`, `"pt-BR"` e `:pt_BR`) e espanhol neutro (`"es"`, também `"es-MX"`, `"es_AR"`, `"es-419"`...). O espanhol não passou por revisão de uma pessoa nativa: corrija o que achar estranho (veja "Qualquer outro idioma: Gettext" abaixo). Os números e as datas seguem o idioma: em `"es"` o milhar é `.` e o decimal `,` (`1.234,56`). As traduções ficam em um só lugar, `LedgerUI.I18n`. O locale vale na seguinte ordem, do mais forte ao mais fraco:

1. o attr `locale` do componente: `<.pagination locale="pt_BR" ... />`;
2. o locale do processo: `LedgerUI.put_locale("pt_BR")`;
3. o locale do Gettext do app (só se você configurar o backend, veja abaixo);
4. a config da aplicação: `config :ledger_ui, locale: "pt_BR"`;
5. `"en"` (o padrão: sem nada configurado nada muda).

Um texto passado pelo chamador (`label="Fechar"`, `close_label="Fechar"`...) vence qualquer tradução.

```elixir
# config/config.exs: o idioma de toda a aplicação
config :ledger_ui, locale: "pt_BR"

# um plug do pipeline do router: o idioma desta requisição (sessão, cookie, usuário...)
def set_locale(conn, _opts) do
  LedgerUI.put_locale(get_session(conn, :locale))
  conn
end

# uma LiveView: o idioma do processo dela, na renderização estática e na conectada
on_mount {LedgerUI.I18n, :default}              # lê "locale" da sessão (se houver)
on_mount {LedgerUI.I18n, {:locale, "pt_BR"}}    # ou um fixo
```

```heex
<.pagination page={3} total_pages={10} locale="pt_BR" />
```

### Qualquer outro idioma: Gettext

Para francês, alemão, italiano... (ou para mudar uma palavra de `en`, `pt_BR` ou `es`) use o Gettext do seu app, o mesmo do `gettext("...")` de sempre. O pacote não traz esses idiomas prontos. São três passos:

1. **Configure o backend** (uma linha; sem ela nada muda):

   ```elixir
   # config/config.exs
   config :ledger_ui, :gettext, MyAppWeb.Gettext
   ```

2. **Gere o modelo e crie o arquivo do idioma:**

   ```sh
   mix ledger_ui.gettext                          # grava priv/gettext/ledger_ui.pot
   mix gettext.merge priv/gettext --locale fr     # cria priv/gettext/fr/LC_MESSAGES/ledger_ui.po
   ```

3. **Traduza o `ledger_ui.po`:** cada entrada tem o `msgctxt` (a chave do texto), o `msgid` (o texto em inglês) e o `msgstr` (o seu). `msgstr` vazio não é traduzido: o kit usa o texto dele (`es`, `pt_BR`) ou o inglês.

Pronto: o kit passa a seguir o idioma do Gettext, o mesmo que o app já usa (`Gettext.put_locale(MyAppWeb.Gettext, "fr")` num plug ou `on_mount`). Nada de `locale="fr"` em cada componente (o attr continua valendo e é o mais forte). Dois cuidados: o Gettext devolve `"en"` quando o app nunca escolheu um idioma, e com o backend configurado esse idioma vem antes do `config :ledger_ui, locale:`; coloque o idioma do app no Gettext. E o kit só consulta o backend para idiomas que têm `ledger_ui.po`, então um backend sem o arquivo não é perguntado.

Meses e dias são uma entrada por item (`date.months.0`...), grupos de rótulos uma por rótulo, e o jeito de escrever números e datas também é entrada (`format.decimal_sep`, `format.thousands_sep`, `date.format`...). Os `%{nome}` são os mesmos do Gettext. Textos que o app passa ao componente continuam do app: `<.input label={gettext("Name")} />`.

O `on_mount` é necessário porque a LiveView conectada é outro processo, e o locale do processo da primeira renderização não passa para ele. Trocar o locale com a página aberta funciona pelo attr `locale` (que muda com um assign); mudar só o locale do processo vale a partir da próxima renderização completa do componente.

Os hooks de JS não têm texto próprio: os componentes mandam os textos traduzidos em atributos `data-lu-*` (o inglês só é o último recurso do hook, quando o atributo não vem). Para ficar idêntico ao de antes, o atributo só é escrito quando o texto difere do inglês.

**Componentes com texto padrão em português.** Estes já eram em português antes do i18n e continuam assim enquanto nenhum locale for configurado (attr, processo ou app); com `locale="en"` (ou `config :ledger_ui, locale: "en"`) passam para o inglês: `notification_center`, `rating` e `rating_distribution`, `tag` (`remove_label`), `tabs` (`soon_label`), `card_table` (`retry_label`), `cash_timer`, `table_toolbar` (`filters_label`, `clear_label`, `remove_label`), `textarea` (contador de mínimo), `number_input` (rótulos e separadores), `phone_input` (nomes dos países), `chart` (`line_chart`, `donut_chart` e `waterfall_chart`: o `label` padrão) e todo o `ai.ex` (`ai_chat`, `ai_composer`, `ai_proposal`, `ai_message`, `conversation_list`...).

**Erros dos campos (tradutor).** Os erros do changeset (`{msg, opts}`) que chegam por `field={@form[:x]}` saem como o Ecto os escreve, com `%{count}` e afins já trocados (`"can't be blank"`). Para traduzi-los (Gettext, por exemplo), configure um tradutor `{Módulo, :função}` que recebe o `{msg, opts}` e devolve o texto, igual ao `translate_error/1` do `core_components.ex` do Phoenix:

```elixir
config :ledger_ui, :error_translator, {MyAppWeb.CoreComponents, :translate_error}
```

```heex
<.input field={@form[:name]} label="Nome" />  <%!-- "não pode ficar em branco" --%>
```

Vale para todo componente que lê um `field` (`input`, `textarea`, `number_input`, `select`, `autocomplete`, `date_picker` com `field`, `start_field` e `end_field`, `date_time_picker`, `checkbox`, `switch`, `radio_group`, `pillbox`, `segmented`, `otp_input`, `phone_input`, `password_input`, `text_editor`...). Sem a config nada muda. As strings passadas à mão em `errors={[...]}` não passam pelo tradutor (já são o texto final); só os erros que vêm do `field`.

## Ícones

`<.icon>` desenha no servidor os 145 ícones do dicionário embutido (`LedgerUI.Components.Icon.names/0`).
Qualquer outro ícone do [Hugeicons Stroke Rounded](https://hugeicons.com/icons/stroke-rounded) (set gratuito, MIT)
vem para a sua app com `mix ledger_ui.icons`, sem dependência extra:

```elixir
# config/config.exs (numa release: {:minha_app, "priv/hugeicons"})
config :ledger_ui, :icons_path, "priv/hugeicons"
```

```sh
mix ledger_ui.icons get search-01 tick-02   # baixa esses (aceita huge-search-01)
mix ledger_ui.icons sync                    # baixa o que <.icon name="huge-..."> usa em lib/, assets/js e priv/templates
mix ledger_ui.icons sync --prune            # ...e remove os que ninguém usa
mix ledger_ui.icons search invoice          # procura nomes no repositório
mix ledger_ui.icons update                  # sobe para o commit mais novo de main (ou --ref TAG)
```

```heex
<.icon name="huge-invoice-01" size="sm" />
```

Os SVGs são convertidos para o formato do kit (traço `currentColor`, 1.5, pontas redondas, sem cor fixa: o `<svg>` do `<.icon>` define o traço) e gravados em `priv/hugeicons/` junto com `.hugeicons.json` (commit, nomes) e `LICENSE.md`. A pasta é
lida uma vez para o `:persistent_term`; o markup é o mesmo dos embutidos (`<svg data-icon="...">`). Ordem de busca:
nome embutido exato, arquivo vendorizado, nome embutido sem o sufixo `-NN`; nome desconhecido não renderiza e avisa
no log. Ícones baixados depois do boot são achados sem reiniciar. O download usa o commit fixado na task (ou o do manifesto).

## Skill do Claude Code

Gera `.claude/skills/ledger-ui/` na sua app a partir do pacote instalado (atributos, valores, slots e docs de cada
function component), para um agente escrever HEEx certo sem adivinhar:

```sh
mix ledger_ui.install       # escreve a skill, aponta AGENTS.md/CLAUDE.md para ela e imprime as linhas de setup
mix ledger_ui.gen.skill     # só (re)gera a skill; --path muda a pasta
```

```
.claude/skills/ledger-ui/
  SKILL.md                  # nome, versão, regras e a tabela de componentes
  references/<componente>.md
```

Para renovar a cada atualização do pacote, ligue o compilador no `mix.exs` da app:

```elixir
def project do
  [compilers: [:ledger_ui_skill] ++ Mix.compilers(), ...]
end
```

Ele regenera a skill quando a versão do `ledger_ui` instalada difere da registrada no `SKILL.md`; não faz nada se a
skill ainda não existe, se já está na versão e em `:prod`.

### Skills deste repositório (para quem contribui)

A skill acima é para a **sua app** usar o pacote. Este repositório tem outro conjunto, em `.claude/skills/`, para quem
**trabalha no próprio `ledger_ui`** (criar, mudar ou entender um componente):

| | Skill da app (`mix ledger_ui.gen.skill`) | Skills do repositório (`.claude/skills/`) |
|---|---|---|
| Para quem | quem usa o pacote | quem contribui com o pacote |
| Onde fica | `.claude/skills/ledger-ui/` da sua app, gerada do pacote instalado | `.claude/skills/ledger-ui*` deste repositório, versionadas |
| Conteúdo | atributos, slots e docs por componente | como o componente funciona, instala, usa e se implementa: arquivo-fonte, testes, hooks, textos (i18n) e os passos do `CONVENTIONS.md` |

Há uma skill `ledger-ui` (visão geral: instalação, regras e como criar um componente) e **uma skill por componente**, `ledger-ui-<componente>`
(`_` vira `-`). As de componente têm `disable-model-invocation`: o Claude Code não carrega as 120 e tantas descrições em toda
sessão. Para usar uma, chame pelo nome ou peça para o agente ler o arquivo dela:

```sh
/ledger-ui-card-table            # no Claude Code, dentro deste repositório
```

```
.claude/skills/ledger-ui-card-table/SKILL.md   # o mesmo conteúdo, para ler direto
```

Cada skill de componente tem quatro seções: **How it works** (resumo, arquivo-fonte e hooks), **Install** (tema, `use LedgerUI` e o
`import` exato do hook, no pacote `ledger_ui/core` ou no `ledger_ui/hooks/<nome>` quando o hook é pesado), **Use** (docs com exemplos, atributos e
slots) e **Implement / change** (fonte, testes, hooks, i18n e os passos do `CONVENTIONS.md`).

Elas são **geradas, nunca escritas à mão**. Um componente novo ganha a skill assim: registre o módulo em `@modules` (`lib/ledger_ui/components.ex`) e rode

```sh
mix run scripts/gen_skills.exs
```

O comando reescreve as skills, remove as de componentes que não existem mais (só pastas `ledger-ui*`) e a tabela abaixo. O
teste `test/ledger_ui/skills_gen_test.exs` falha, dizendo esse comando, se uma skill estiver faltando, desatualizada ou sobrando, ou se a tabela estiver velha.
O `mix` precisa do Elixir 1.20 e de `mix deps.get`; a saída não traz a versão do pacote, então um release não deixa as skills velhas.

Tabela de todas as skills (a coluna "Para quê" é a primeira frase do `@moduledoc`, em inglês, pois a documentação dos módulos é em inglês):

<!-- skills:start -->
| Skill | Componentes | Para quê (da documentação, em inglês) |
|---|---|---|
| `/ledger-ui-accordion` | `accordion`, `accordion_item` | A list of sections that open under their titles (`<.accordion>` with `<.accordion_item>`). |
| `/ledger-ui-activity-feed` | `activity_feed`, `activity_item` | Activity feed: who did what, when, with the quote or the tags that go with it. |
| `/ledger-ui-ai` | `ai_insights`, `ai_promo`, `ai_insights_button`, `ai_greeting`, `ai_tool_trace`, `ai_message`, `ai_proposal`, `ai_composer`, `prompt_suggestions`, `conversation_list`, `ai_chat` | The assistant ("Assistente (IA)"): the conversation, its messages, the proposals the user approves, the queries the assistant shows it made, the field to ask, the list of conversations and the starting suggestions. |
| `/ledger-ui-ai-card` | `ai_card` | AI card: a short answer of the assistant about a record (a summary of the company, the next step of a deal), with the actions that go with it. |
| `/ledger-ui-alert` | `alert` | Persistent inline notice with colour, variant, shape, accent stripe, actions and a close button. |
| `/ledger-ui-aura` | `aura` | Ring of light that runs along the border of any element while something works in the background. |
| `/ledger-ui-auth-split` | `auth_split`, `auth_page`, `auth_art`, `oauth_button`, `auth_sent`, `auth_alert`, `auth_submit` | The sign in and sign up screen in two halves, as the canvas draws it: on the left a centered column (the brand mark, the title and subtitle, the `:providers` buttons and the divider, the form and a line under it) and, on the right, either a picture filling its half with a testimonial over its lower part or the `:aside` panel (tray background, content centered: a badge, a headline, a KPI card). |
| `/ledger-ui-autocomplete` | `autocomplete` | A text input with a list of suggestions under it. |
| `/ledger-ui-avatar` | `avatar`, `avatar_group` | Avatars: an image or initials in a rounded square, a circle, a squircle or any mask shape, with a status dot, a gradient ring, and stacked in groups. |
| `/ledger-ui-badge` | `badge`, `count`, `delta` | Badges: `color` x `variant` x `size` x `shape`, with a dot, an icon or a remove button. |
| `/ledger-ui-banner` | `banner` | Banner: a notice card at the top of a page that announces something new and offers one action. |
| `/ledger-ui-brand-swatches` | `brand_swatches` | Brand swatches: the color picker of an appearance page, a row of round swatches and a field for a custom hex. |
| `/ledger-ui-breadcrumb` | `breadcrumb` | The trail of pages above the current one; the last `:item` is the current page. |
| `/ledger-ui-breakdown-list` | `breakdown_list` | The breakdown of a total by origin: a list of rows, each with an icon in a soft frame of its series colour, the label, its share and a detail, the value and the change with an arrow, then a row with the total. |
| `/ledger-ui-bulk-bar` | `bulk_bar` | The bar of bulk actions for a table with selection: how many are selected, optional fields, buttons for the actions and a close that clears the selection. |
| `/ledger-ui-button` | `button`, `button_group`, `insight_button` | Buttons, styled only with Tailwind utilities: `button/1` (which also covers the icon-only, top bar (`appearance="topbar"`) and round "go" (`appearance="go"`) buttons), `button_group/1` and `insight_button/1`. |
| `/ledger-ui-calendar` | `calendar`, `due_calendar` | A calendar for dates that matter (due dates, appointments, deadlines): a month grid or a week grid of hours with colored event chips, month/week switching and keyboard navigation; plus `due_calendar/1`, the agenda of due items by day. |
| `/ledger-ui-calendar-heat` | `calendar_heat` | Calendar heat map: one month as a grid of 7 columns, one cell per day with the day number (top right, semibold) and the count (bottom, muted), optionally with a 16px avatar. |
| `/ledger-ui-card` | `card`, `card_header`, `card_heading`, `card_subheading`, `card_actions`, `card_body`, `card_footer`, `card_bleed` | The card of the system, styled only with Tailwind utilities: one single surface (`bg-panel`, `rounded-[18px]`, 1px `border-line`, `shadow-xs`), no tray around it. |
| `/ledger-ui-card-table` | `card_table`, `card_table_columns`, `ctable_sub` | The "card" table: one row per record in a single card surface (`rounded-[18px]`, 1px border, `shadow-xs`; `size="canvas"` is the Aurora metric: radius 20, no shadow, 52px header, title weight 500, `shape="plain"` radius 14; styled with utilities only; the table touches the card and its bottom corners are cut by it), with an optional heading, a footer line and sub-lines. |
| `/ledger-ui-carousel` | `carousel`, `carousel_slide` | Carousels without Swiper: slides on a track, and the `LedgerUI.Carousel` hook for arrows, pagination, autoplay, keyboard, swipe and effects. |
| `/ledger-ui-cash-timer` | `cash_timer` | Status card of a cash register shift: an icon in the colour of the state, a title and a line, the time the register has been open (ticking in the browser) and a balance, a difference or an action. |
| `/ledger-ui-chart` | `line_chart`, `donut_chart`, `waterfall_chart`, `bar_chart`, `cohort_heatmap`, `bar_list`, `heatmap`, `chart` | Charts drawn by the package itself, as SVG (axis labels, grid lines, legend, tooltips, light and dark). |
| `/ledger-ui-checkbox` | `checkbox`, `checkbox_group` | `checkbox/1` (the box with label and description) and `checkbox_group/1` (one checkbox per option of a list field). |
| `/ledger-ui-chip` | `chip` | The chip: a small tag for a quick filter, an applied filter or a selected person. |
| `/ledger-ui-clipboard` | `clipboard`, `clipboard_input` | Copy to clipboard: `clipboard/1`, a button that copies a text, and `clipboard_input/1`, a field with a copy button joined to it. |
| `/ledger-ui-code-block` | `code_block` | Code, terminal output, logs and diffs in a dark card (the same dark palette in every theme), styled only with Tailwind utilities: an optional header with a title and a copy button, line numbers, wrapping, added, removed and highlighted lines, and a small size for tool output inside a `LedgerUI.Components.Trace.trace/1`. |
| `/ledger-ui-collapse` | `collapse`, `collapse_text` | A section that opens and closes under its trigger (`<.collapse>`) and a text clamped to a few lines with a "show more" link (`<.collapse_text>`). |
| `/ledger-ui-color-picker` | `color_picker` | A color picker that outputs hex text: a saturation/brightness area to drag, a hue slider, an optional opacity slider, a hex field and a row of preset swatches. |
| `/ledger-ui-command-palette` | `command_palette`, `command_palette_dialog`, `command_pill` | A dialog opened with Ctrl K (or `LedgerUI.open/1`) where the person types, narrows the results by scope and jumps to a page or runs an action from the keyboard (`<.command_palette>`). |
| `/ledger-ui-composer` | `composer` | Composer: the one-line field that starts a post in a feed, with the avatar of who writes. |
| `/ledger-ui-connection-banner` | `connection_banner` | The notice of a lost connection. |
| `/ledger-ui-container` | `container_fixed`, `container_fluid`, `container` | Page containers: `container_fixed/1` centers its content up to the `xl` breakpoint (1280px), `container_fluid/1` fills the width. |
| `/ledger-ui-context-menu` | `context_menu` | A menu that opens under the pointer on a right click. |
| `/ledger-ui-contribution-chart` | `contribution_chart` | Contribution chart: the year of activity as a grid of weeks (7 rows, one column per week, filled column by column), with the summary figures above and the scale under it. |
| `/ledger-ui-count-up` | `count_up` | A figure that counts up to its value when the card around it enters (see `enter` of `kpi_card` and `breakdown_list`). |
| `/ledger-ui-countdown-bar` | `countdown_bar` | A thin bar that shows how much is left of a span of time or a stock: the fraction `value` (0 to 1) of the track is filled, like the 70% of "next delivery in 20h". |
| `/ledger-ui-counter` | `counter` | Counter: the small box that shows how many items a title, a group or a menu entry holds. |
| `/ledger-ui-cover` | `cover`, `cover_card` | The canvas cover: a wide band in the accent gradient (or a quiet surface) that heads a profile or a page, with a title on it, or a record's avatar overlapping its lower edge. |
| `/ledger-ui-data-list` | `data_list`, `list_row` | Data list: rows of 40px with a divider, the list of tasks, deals and contacts of the Panelo screens. |
| `/ledger-ui-data-table` | `data_table`, `data_table_presence`, `data_table_pager`, `table_search`, `table_toolbar` | A table with a search box, sortable headers, a pagination footer and row selection, in the two looks of Ledger UI: `advanced` (title bar, the table as a card, summary and pager underneath) and `grid` (search at the right, the gridjs table, summary and pager). |
| `/ledger-ui-date-picker` | `date_picker_panel`, `date_picker_calendar`, `date_picker` | Date picker: one date, several dates or a range, with limits, disabled days, a custom text format and presets. |
| `/ledger-ui-datetime-picker` | `datetime_picker_panel`, `datetime_picker`, `date_time_picker` | A date and a time chosen in one panel: a calendar with a list of times beside it or, for a range, two months side by side with a start and an end time. |
| `/ledger-ui-day-label` | `day_label` | Day label: the small line that splits a list by day ("Hoje", "Amanhã", "17 set"). |
| `/ledger-ui-description-list` | `description_list` | Label and value pairs in a grid, as the canvas description list: the label small and faint, the value in the ink colour. |
| `/ledger-ui-divider` | `divider` | A 1px separator in the `line` colour, horizontal or vertical, with optional centred or left-aligned text. |
| `/ledger-ui-donut-list` | `donut_list`, `donut_alert` | A ring with the total in the middle and, under it, a list with one row per slice: a coloured dot, the label, the amount and the percentage (the "orders by status" block of a dashboard). |
| `/ledger-ui-drawer` | `drawer`, `sheet`, `sheet_header`, `sheet_body`, `sheet_footer` | Side panel (`<.drawer>`) and its sheet parts (`<.sheet_header>`, `<.sheet_body>`, `<.sheet_footer>`). |
| `/ledger-ui-dropdown` | `dropdown`, `dropdown_item`, `dropdown_separator`, `menu_panel`, `dropdown_label`, `dropdown_header`, `dropdown_search`, `dropdown_checkbox`, `dropdown_radio`, `dropdown_submenu`, `dropdown_footer`, `action_button` | Dropdown menu: a button (or any trigger) that opens a floating menu of links and actions. |
| `/ledger-ui-email` | `email_layout`, `email_p`, `email_code`, `email_facts`, `email_steps` | Ledger UI's transactional e-mail: one layout for the e-mails a system sends (a sign-in code, a reset link, an order update): the logo, a card with an icon badge, an eyebrow, a title, text, a block of code, facts or steps, a main button with its address spelled out, a note and a footer. |
| `/ledger-ui-empty-state` | `empty_state`, `empty_state_card`, `inline_empty` | Empty state: what the area is, why it is empty and the one next step. |
| `/ledger-ui-entity-square` | `entity_square` | Entity square: the 20px square that stands for a company, an account or a space. |
| `/ledger-ui-error-page` | `error_page`, `error_state`, `error_links` | The canvas's error screens (styled only with Tailwind utilities): the whole page an `ErrorHTML` renders (`error_page/1`), the error inside the app (`error_state/1`) and the list of links under the actions (`error_links/1`). |
| `/ledger-ui-fab` | `fab`, `fab_dial` | Floating action buttons: `fab/1`, one button (the canvas's solid ink button, or the retracting pill) and `fab_dial/1`, a speed-dial that opens a column of actions. |
| `/ledger-ui-filter-chip` | `filter_chip` | A filter chip with its label inside: "Status  Todos ▾". |
| `/ledger-ui-filter-chips` | `filter_chips` | Filter chips: the row of small toggles that narrows a list or a table (a label, an owner, a status). |
| `/ledger-ui-filter-menu` | `filter_menu` | A filter button that opens a menu of filters: one row per group that opens a second panel to its side with the group's options as checkboxes (or radios), plus flat sections (a sort order) in the same menu. |
| `/ledger-ui-flow` | `flow`, `flow_section`, `flow_chips`, `flow_chip`, `flow_panel_head`, `flow_panel_tabs`, `flow_panel_body`, `flow_panel_foot`, `flow_inspector` | Workflow editor: steps on a dotted board joined by connections that carry the condition of each branch, a toolbar at the bottom and the configuration panel of a step on the right. |
| `/ledger-ui-folder-tabs` | `folder_tabs` | Folder tabs (Aurora): every tab is an SVG shaped like a folder tab (rounded top, the right side sloping down in a curve), overlapping the next one. |
| `/ledger-ui-form` | `label`, `error`, `help_text`, `field` | The pieces Ledger UI's forms are made of: a caption (`label/1`), a help line (`help_text/1`), an error line (`error/1`) and the `field/1` wrapper that puts them around any control. |
| `/ledger-ui-form-section` | `form_section` | A group of fields under a small title, laid out in a grid. |
| `/ledger-ui-glow-text` | `glow_text` | Text with a living gradient: the colors drift across the letters. |
| `/ledger-ui-group-chip` | `group_chip` | Group chip: the label that opens a group of rows of a list (a status, a stage, a week). |
| `/ledger-ui-hero-card` | `hero_card`, `hero_summit` | The hero card: the welcome or the insight at the top of a page. |
| `/ledger-ui-hotkey` | `hotkey` | `hotkey/1`: a global keyboard shortcut that pushes an event to the LiveView or runs a `%JS{}`. |
| `/ledger-ui-icon` | `icon` | Server-side SVG icons (Hugeicons Stroke Rounded), no JavaScript needed. |
| `/ledger-ui-illustration` | `illustration`, `empty_box`, `summit`, `scene` | Light illustrations for empty states and result screens, drawn with the theme tokens (or inline SVG), so the package needs no static images. |
| `/ledger-ui-image-input` | `image_input` | An image field: the picture (an avatar, a logo) in a round or rounded frame, with an edit overlay and a small button to remove or revert it. |
| `/ledger-ui-input` | `input` | Single-line text field styled only with Tailwind utilities: `outlined`, `filled` or `plain`, `rounded` or `pill`, three sizes, icon, prefix and suffix, states, masks. |
| `/ledger-ui-input-group` | `input_group`, `input_group_addon` | Joins inputs, addons, selects and buttons into one row with shared borders. |
| `/ledger-ui-kanban` | `kanban`, `kanban_column`, `kanban_card`, `kanban_lost` | Kanban board: a row of tinted columns holding cards that are dragged between them. |
| `/ledger-ui-kpi-card` | `kpi_card`, `kpi_back_item` | Indicator card. |
| `/ledger-ui-kpi-strip` | `kpi_strip` | A strip of key figures split by dividers: an icon, the label, a large value and a delta with an arrow (the "general report" row of a dashboard). |
| `/ledger-ui-kpi-tabs` | `kpi_tabs` | Each key figure is a tab: pick one and the chart beside it changes to that series (the "sales report" block of a dashboard). |
| `/ledger-ui-landing-nav` | `landing_nav`, `landing_login`, `landing_cta`, `landing_mega`, `landing_product`, `landing_feature`, `landing_mega_side`, `landing_announcement` | The marketing-site top bar: the logo on the left, the links in the center (one may open a mega menu), Entrar and the primary button on the right. |
| `/ledger-ui-live-badge` | `live_badge` | Live badge: the small red tag with a pulsing dot that says a page or a block is live. |
| `/ledger-ui-logo` | `logo` | The Ledger UI mark. |
| `/ledger-ui-map-tracker` | `map_tracker`, `map_places`, `map_legend` | A map with routes, markers and a card for the selected item (`<.map_tracker>`), for tracking vehicles, deliveries and stops, or for showing places: stores, pickup points, delivery areas. |
| `/ledger-ui-mask` | `mask` | Crops its content to one of nine mask shapes: `squircle`, `reuleaux-triangle`, `diamond`, `hexagon`, `hexagon-2`, `octagon`, `star`, `star-2` and `heart`. |
| `/ledger-ui-menu-list` | `menu_list`, `menu_item`, `menu_row`, `menu` | Menu lists: a vertical list of links with one active entry, plus `menu_item` and `menu_row`. |
| `/ledger-ui-mini-card` | `mini_card` | The canvas's mini card: a small card for a shortcut (an icon box over a bold label) or for a short figure (a faint label over a mono value). |
| `/ledger-ui-modal` | `modal` | Modal dialog for short tasks and confirmations (`<.modal>`). |
| `/ledger-ui-navbar` | `navbar`, `navbar_brand`, `navbar_crumbs`, `navbar_workspace`, `navbar_chip`, `navbar_slash`, `navbar_links`, `navbar_tabs`, `navbar_title`, `navbar_search`, `navbar_cluster`, `navbar_bell`, `navbar_icon`, `navbar_fullscreen`, `navbar_lang`, `impersonation_banner`, `navbar_sep`, `navbar_env`, `navbar_sync`, `navbar_avatars`, `navbar_user`, `navbar_menu_head`, `navbar_menu_status`, `navbar_menu_row`, `navbar_menu_item` | The app top bar: a container (`navbar/1`) and small pieces to put in it. |
| `/ledger-ui-next-up` | `next_up` | Next up: the card that lists what comes next on the calendar of a person. |
| `/ledger-ui-note-card` | `note_card` | Note card: one entry of the list of notes (title, date, excerpt, tags and numbers). |
| `/ledger-ui-note-document` | `note_document` | Note document: the open note of a split view: title, a grid of facts, the text and a checklist. |
| `/ledger-ui-notification-center` | `notification_center` | A bell with a count when something is unread and, under it, a panel with the notifications (`<.notification_center>`). |
| `/ledger-ui-number-input` | `number_input`, `number_stepper` | A numeric field for money and quantities that shows the number the way the person's locale writes it (`1.234,56` in pt-BR, `1,234.56` in en) and submits the plain machine value (`1234.56`). |
| `/ledger-ui-otp-input` | `otp_input` | A one-time code made of single-character boxes. |
| `/ledger-ui-page-trail` | `page_trail` | `page_trail/1`: the screen tabs of the navbar. |
| `/ledger-ui-pagination` | `pagination` | Pagination: the canvas pager (`shape` `canvas`, `rounded` or `pill`) or the classic bar of buttons (`shape="classic"`), in three sizes. |
| `/ledger-ui-palette` | `palette` | Swatches of the kit palette: the accent scale, warm-neutral base, status signals and chart series. |
| `/ledger-ui-panel-card` | `panel_column`, `panel_card`, `panel_field` | Panel card: the card of a column of the record page of a contact ("Informações de contato", "Sobre", "Empresa"), a title and the pairs of label and value, that the person can put in another order. |
| `/ledger-ui-password-input` | `password_input` | A password field with the eye button that shows what was typed. |
| `/ledger-ui-persist` | `persist` | `persist/1`: keeps a piece of LiveView state in the browser and gives it back when it mounts. |
| `/ledger-ui-phone-input` | `phone_input` | A phone number field with a country picker: a button at the left with the ISO code and the calling code (`BR +55`), and the number input. |
| `/ledger-ui-pie-chart` | `pie_chart` | Pie chart: slices with rounded corners and a 4px gap, in the single hue of the `ink` (the slices go from solid to a light grey), with a legend that lifts the slice on hover. |
| `/ledger-ui-pill-select` | `pill_select` | A quick filter of chips where the chosen ones take the accent: one choice by default, several with `multiple`. |
| `/ledger-ui-pillbox` | `pillbox` | Multiple (or single) choice drawn as pills inside the field, with a searchable list under it. |
| `/ledger-ui-pixel-card` | `pixel_card` | The pixel card: a card to choose from (a model, a module, an integration) that, on hover or keyboard focus, lights up a matrix of pixels in its top right corner, in the card's colour. |
| `/ledger-ui-pixel-chart` | `pixel_chart` | Pixel chart: a mosaic of square cells where each column is a stack of two or three series, drawn on the server as plain HTML (no JavaScript, no SVG). |
| `/ledger-ui-placement-stage` | `placement_stage` | An image (a rendered PDF page, a photo) with a dashed box on it that the user positions by clicking or dragging, and resizes from a corner handle. |
| `/ledger-ui-popover` | `popover` | A card with an arrow next to its trigger (`<.popover>`), for more than a tooltip holds. |
| `/ledger-ui-profile-card` | `profile_card` | Profile card: who or what a record is, in one row: a mark, the name and a line under it (the company of the block "Ficha do contato", an account, a team). |
| `/ledger-ui-progress` | `progress`, `progress_stack`, `stacked_bar`, `progress_row`, `progress_bar`, `progress_ring` | Progress bar (`progress/1`), the stacked bar of parts of a total (`progress_stack/1`, also `stacked_bar/1`), the labelled row of the Panelo dashboards (`progress_row/1`) and the ring (`progress_ring/1`). |
| `/ledger-ui-prose` | `prose` | Typography for rendered text you do not control the markup of: a Markdown body, a task description, an article. |
| `/ledger-ui-radio` | `radio_group`, `radio_choice`, `radio` | Single choice among visible options: `radio_group/1`, in six forms. |
| `/ledger-ui-rail` | `rail`, `rail_user_menu` | `rail/1`: the floating navigation rail of the Aurora look, with a preview card on each item, and `rail_user_menu/1`, the account menu for its bottom group. |
| `/ledger-ui-range` | `range`, `range_slider` | Range slider: a rounded track with a round thumb, one value or a range of two. |
| `/ledger-ui-rank-list` | `rank_list` | A ranking of items with a thumb: name, `value · units` and the change in percent with a trend arrow, under a header (title, subtitle and an action such as "See all") and over a footer ("8 of 12 categories"). |
| `/ledger-ui-rating` | `rating`, `rating_distribution` | A star rating: read-only, with a fractional value and the count of reviews, or interactive, as a group of native radios; and `rating_distribution/1`, the summary with the average and a bar per grade. |
| `/ledger-ui-record-page` | `record_page`, `record_timeline`, `record_group`, `record_event`, `record_card`, `record_toggle`, `record_label`, `record_fields`, `record_field`, `record_activity` | Record page: the sheet of one company or one contact, with its header, a timeline grouped by day or period and the panel of details (the blocks "Ficha da empresa" and "Ficha do contato" of the Panelo direction). |
| `/ledger-ui-resource-panel` | `resource_panel` | Resource panel: the card of navigation that sits beside an icon rail (or alone as a sidebar), made of items, children, section labels and a tree of spaces. |
| `/ledger-ui-ring-month` | `ring_month` | The month as a ring: one spoke per day (day 1 at the top, clockwise), the outer ring with the share of each series and a hollow circle where the pace says the total should be. |
| `/ledger-ui-scroll-area` | `scroll_area` | A box that scrolls with a thin scrollbar (6px, transparent track). |
| `/ledger-ui-scroll-target` | `scroll_target` | `scroll_target/1`: scrolls smoothly to a block when the server changes `target`. |
| `/ledger-ui-scrollspy` | `scrollspy` | A list of links to the sections of the page that marks the section in view. |
| `/ledger-ui-section-header` | `section_header` | Section header: the title of a block of a page, with its counter, a line of facts and an action. |
| `/ledger-ui-segment-bar` | `segment_bar` | A thin bar split into segments, each as wide as its share of the total and tinted by its tone: how many items of a KPI are out of stock, on order... |
| `/ledger-ui-segmented` | `segmented` | A segmented control: a row of toggle buttons where exactly one is chosen. |
| `/ledger-ui-select` | `select`, `listbox` | Select: the styled native `<select>` (`native`) and a searchable listbox driven by the `LedgerUI.Select` hook (`priv/static/ledger_ui/hooks/select.js`). |
| `/ledger-ui-settings-form` | `settings_form` | Settings form: a settings page in one card, as rows of a label on the left and its control on the right. |
| `/ledger-ui-shell` | `shell`, `shell_main`, `main_sidebar`, `main_sidebar_link`, `sidebar_profile`, `sidebar_panel`, `sidebar_nav`, `sidebar_nav_link`, `sidebar_nav_count`, `sidebar_nav_heading`, `sidebar_nav_group`, `sidebar_nav_divider`, `sidebar_panel_min`, `sidebar_min_group`, `sidebar_min_link`, `sidebar_min_divider`, `sideblock`, `header`, `sidebar_toggle`, `horizontal_nav_menu`, `horizontal_nav_link`, `horizontal_nav_divider`, `right_sidebar`, `right_sidebar_toggle`, `framed_sidebar`, `tab_bar`, `rail_toggle`, `rail_link`, `rail_heading`, `rail_module`, `rail_workspace`, `rail_user`, `page_header`, `monochrome_toggle`, `icon_rail`, `sub_nav` | The one frame of the app: the side menu, the top bar, the page and the parts that lie over them. |
| `/ledger-ui-sidebar` | `sidebar`, `upgrade_card`, `sidebar_script`, `sidebar_collapse` | The side menu of the shell, in seven formats that read the same data: |
| `/ledger-ui-signature-pad` | `signature_pad` | A signature field: sign with a finger, a pen or the mouse (pointer events), or type a name that is set in a handwriting font. |
| `/ledger-ui-skeleton` | `skeleton`, `skeleton_group` | Loading placeholder that mirrors the final layout. |
| `/ledger-ui-sparkline` | `sparkline` | The canvas's sparkline: a line with a soft fill under it, drawn on the server from a list of numbers (the highest at the top), so it renders without JavaScript. |
| `/ledger-ui-spinner` | `spinner` | Short loading indicator: five designs, five sizes and the system colours. |
| `/ledger-ui-split-view` | `split_view` | Split view: a list on the left, a divider and the open document on the right (the Notas screen). |
| `/ledger-ui-stat` | `stat_item`, `stat_group` | Short figures side by side: the label over the number, a divider between them, inside a card, a sunken strip or a bare row. |
| `/ledger-ui-status-dot` | `status_dot` | Status dot: the 16px circle that tells where a task is. |
| `/ledger-ui-step-group` | `step_group`, `step_group_line` | A framed card for processes in steps (a build, a deploy, issuing an invoice, an import). |
| `/ledger-ui-steps` | `steps`, `stepper` | Steps: numbered or plain points joined by a line (`steps/1`) and the progress stepper of a wizard (`stepper/1`). |
| `/ledger-ui-sticky` | `sticky` | A block that sticks to the top of the page and takes classes while the page is scrolled: a header that gets an edge, a bar that gets a shadow. |
| `/ledger-ui-switch` | `switch` | A switch: a checkbox drawn as a track and thumb, for an effect that is immediate. |
| `/ledger-ui-table` | `table`, `table_head`, `table_body`, `table_row`, `table_cell`, `table_foot`, `table_empty`, `table_checkbox`, `table_expand_toggle`, `table_detail_row`, `table_skeleton` | Ledger UI's tables: basic, bordered, hoverable, zebra, the grid and the lean `data` looks, with `:col` slots the way Phoenix's generated `CoreComponents.table/1` takes them. |
| `/ledger-ui-tabs` | `tabs` | Tabs: `line` (also called `underline`), `boxed`, `pill`, `text`, `segmented` and `nav`, plus the `classic` underline tabs with count badges, horizontal or vertical. |
| `/ledger-ui-tag` | `tag`, `tag_group` | Tags: clickable badges that represent an attribute, a filter or an action. |
| `/ledger-ui-tags-input` | `tags_input` | A tag input: what is typed becomes a tag on Enter, Tab or a comma (pasting a comma separated list creates several); tags are removed with Backspace or their remove button. |
| `/ledger-ui-target-sparkline` | `target_sparkline` | A sparkline with a goal: the line and its soft fill, a dashed line at the `target` with its label, and the points that miss the target drawn as `warn` dots. |
| `/ledger-ui-task-table` | `task_table` | Task table, `variant="overview"`: one panel per project, its tasks grouped by label, each group with its own pager. |
| `/ledger-ui-text-editor` | `text_editor`, `text_editor_content`, `rich_text_editor`, `comment_editor` | Rich text editor on a plain `contenteditable` (bold, italic, underline, strike, quote, code, headings, lists, sub/superscript, indent, text direction, size, font, colors, alignment, links and clean), plus its compact `variant="comment"` form for threads. |
| `/ledger-ui-textarea` | `textarea` | Multi-line text field: `outlined`, `filled` or `plain`, fixed or resizable, with a live character counter, autogrow, `{{token}}` highlighting and optional header/footer bars. |
| `/ledger-ui-theme-cards` | `theme_cards` | Theme cards: the "Interface theme" of an appearance page, 190px cards with a thumbnail of the app and the name under it. |
| `/ledger-ui-theme-picker` | `theme_picker` | Lets the user choose a named palette: a menu in the top bar or a grid of previews on a settings page. |
| `/ledger-ui-theme-switch` | `theme_switch`, `theme_script`, `theme_toggle` | The light / dark / system choice. |
| `/ledger-ui-tick-strip` | `tick_strip` | One thin stroke per item, coloured by its status: the mini chart of a `kpi_card` that shows how many items are fine (`pos`), low (`warn`) or out (`neg`). |
| `/ledger-ui-time-picker` | `time_picker_panel`, `time_picker` | Time picker: an input with a clock icon that opens a scrollable list of times (`variant="input"`), or a list of fixed slots (`variant="list"`). |
| `/ledger-ui-timeline` | `timeline`, `timeline_item`, `timeline_event`, `timeline_day` | Events down a line, each marked by a filled, outlined, icon or avatar point. |
| `/ledger-ui-timer` | `timer` | A timer that ticks in the browser: a ring with the time in the middle (a shift, a countdown, any stretch of time) and a small pill of it for a top bar. |
| `/ledger-ui-toast` | `toaster`, `toast_card`, `status_toast`, `toast_loop` | Notifications: the toaster, toasts pushed by the server, and the cards drawn in the page. |
| `/ledger-ui-todo-list` | `todo_list` | To-do list: tasks in colored groups that fold, each with a checkbox and a "+ To do" row. |
| `/ledger-ui-tool` | `tool`, `tool_approval` | A tool call an agent makes (running a command, reading a file), from input to output, as a line of a `LedgerUI.Components.Trace.trace/1`: a plain line while it runs, a step that opens on its output once it has one, red when it fails. |
| `/ledger-ui-tooltip` | `tooltip`, `tip`, `tip_host`, `tooltip_tip` | A short hint around a trigger (`<.tooltip>`). |
| `/ledger-ui-top-card` | `top_card`, `count_card`, `split_card`, `total_chart` | The cards at the top of a board: `top_card/1`, the frame the other three share, and on it `count_card/1` (a count with the rows that make it up), `split_card/1` (a value split in bands, each a button) and `total_chart/1` (a value and its columns). |
| `/ledger-ui-trace` | `trace`, `trace_line`, `trace_step` | What an agent did, one line per step: an icon, a title that truncates, an optional description (a count, a duration, a diff) and a status. |
| `/ledger-ui-treeview` | `treeview`, `tree_item`, `tree` | A tree view: a hierarchical list whose branches expand and collapse. |
| `/ledger-ui-typography` | `heading`, `text`, `text_link`, `inline_code`, `kbd`, `typography` | Ledger UI's type scale: headings, running text, text links, inline code and keyboard keys. |
| `/ledger-ui-upload` | `upload_drop`, `upload_zone`, `upload_file`, `upload_thumbs`, `upload_button`, `upload` | File uploads built on LiveView uploads: the drop panel with each file's progress, errors and cancel button (shown on finished entries too, so a sent file can be removed before submitting), and the styled "Choose File" button. |
| `/ledger-ui-vehicle` | `vehicle`, `vehicle_load`, `vehicle_card` | A vehicle drawn by its type (`vehicle/1`), the truck with its load bays (`vehicle_load/1`) and the card of a vehicle on a trip (`vehicle_card/1`). |
| `/ledger-ui-view-switcher` | `view_switcher` | The views of a collection (List, Board, Table...) as a segmented control, with an optional "+ View" menu to add one and a menu of saved views. |
| `/ledger-ui-waitlist` | `waitlist` | Waitlist: the side panel of the booking calendar, with counted tabs and one card per person. |
| `/ledger-ui-workspace-switcher` | `workspace_switcher` | Workspace switcher: the head of a sidebar card, the black logo of the workspace, its name, the up-down chevron and the avatar of the person. |
<!-- skills:end -->

## Componentes

Um exemplo por componente, agrupado como na vitrine. Os atributos, valores e slots de cada um estão no `@doc`/`attr` do módulo
(e na skill, abaixo). Cada bloco é compilado por `test/readme_examples_test.exs`; a seção é gerada por
[`mix run scripts/gen_readme_components.exs`](https://github.com/devaction-labs/ledger_ui/blob/master/scripts/gen_readme_components.exs) (no repositório, não no pacote Hex).

<!-- components:start -->

### Fundamentos

#### Divider

A 1px separator in the `line` colour, horizontal or vertical, with optional centred or left-aligned text.

`<.divider>`

```heex
<.divider label="ou continue com" />
```

#### Icon

Server-side SVG icons (Hugeicons Stroke Rounded), no JavaScript needed.

`<.icon>`

```heex
<.icon name="home" size="xl" />
```

### Ações

#### Button

Buttons, styled only with Tailwind utilities: `button/1` (which also covers the icon-only, top bar (`appearance="topbar"`) and round "go"…

`<.button>`

```heex
<.button canvas appearance="default" icon="huge-filter" />
```

`<.button_group>` — Joins buttons side by side into one segmented control (corners only at the ends).

```heex
<.button_group>
  Texto
</.button_group>
```

`<.insight_button>` — The top bar pill with a count badge (`New AI insights`).

```heex
<.insight_button>
  Texto
</.insight_button>
```

#### Fab

Floating action buttons: `fab/1`, one button (the canvas's solid ink button, or the retracting pill) and `fab_dial/1`, a speed-dial that opens a column of…

`<.fab>`

```heex
<.fab id="new" label="Novo pedido" variant="canvas" offset={18} />
```

`<.fab_dial>`

```heex
<.fab_dial label="label" id="fab_dial-1" variant="pill">
  <:action label="label">Texto</:action>
</.fab_dial>
```

### Formulários — texto

#### FormSection

A group of fields under a small title, laid out in a grid.

`<.form_section>` — Renders a form section; the inner block is its fields.

```heex
<.form_section title="title" variant="aside">
  Texto
</.form_section>
```

#### Input

Single-line text field styled only with Tailwind utilities: `outlined`, `filled` or `plain`, `rounded` or `pill`, three sizes, icon, prefix and suffix,…

`<.input>` — Renders a text-like `<input>`, with its caption, help and errors when given.

```heex
<.input label="Razão social" />
```

#### InputGroup

Joins inputs, addons, selects and buttons into one row with shared borders.

`<.input_group>` — Renders the row; `label` adds a caption above it, `help` and `errors` a line below.

```heex
<.input_group variant="filled">
  Texto
</.input_group>
```

`<.input_group_addon>` — A text or icon box at either end (or between the inputs) of an `input_group`.

```heex
<.input_group_addon>
  Texto
</.input_group_addon>
```

#### OtpInput

A one-time code made of single-character boxes.

`<.otp_input>` — Renders the boxes, with their caption, help and errors when given.

```heex
<.otp_input length={6} />
```

#### PasswordInput

A password field with the eye button that shows what was typed.

`<.password_input>` — Renders the field and the eye.

```heex
<.password_input value={@senha} />
```

#### TextEditor

Rich text editor on a plain `contenteditable` (bold, italic, underline, strike, quote, code, headings, lists, sub/superscript, indent, text direction, size,…

`<.comment_editor>` — Same as `text_editor/1` (same attributes and slots), under the name the design vitrine uses.

```heex
<.comment_editor />
```

`<.rich_text_editor>` — Same as `text_editor/1` (same attributes and slots), under the name the design vitrine uses.

```heex
<.rich_text_editor field={@form[:body]} toolbar={[:bold, :italic, :list, :link]} />
```

`<.text_editor>` — Renders a rich text editor.

```heex
<.text_editor />
```

`<.text_editor_content>` — Shows saved rich text, read-only, in the editor's type.

```heex
<.text_editor_content />
```

#### Textarea

Multi-line text field: `outlined`, `filled` or `plain`, fixed or resizable, with a live character counter, autogrow, `{{token}}` highlighting and optional…

`<.textarea>` — Renders a `<textarea>` inside its frame, with its caption, help and errors.

```heex
<.textarea value="Curto" />
```

#### Typography

Ledger UI's type scale: headings, running text, text links, inline code and keyboard keys.

`<.heading>` — A heading, `<h1>` to `<h6>`.

```heex
<.heading>
  Texto
</.heading>
```

`<.inline_code>` — Code inside running text: mono 12.5px on the fill colour, in the primary text colour.

```heex
<.inline_code>
  Texto
</.inline_code>
```

`<.kbd>` — A keyboard key.

```heex
<.kbd>↵</.kbd>
```

`<.text>` — A run of text, a paragraph unless `as` says otherwise.

```heex
<.text>
  Texto
</.text>
```

`<.text_link>` — A link inside running text, underlined (1px) in a theme colour and style.

```heex
<.text_link>
  Texto
</.text_link>
```

`<.typography>` — Same as `text/1` (same attributes and slots), under the name the design vitrine uses.

```heex
<.typography>
  Texto
</.typography>
```

### Formulários — seleção

#### Checkbox

`checkbox/1` (the box with label and description) and `checkbox_group/1` (one checkbox per option of a list field).

`<.checkbox>`

```heex
<.checkbox color="info" size="md" />
```

`<.checkbox_group>`

```heex
<.checkbox_group />
```

#### Chip

The chip: a small tag for a quick filter, an applied filter or a selected person.

`<.chip>`

```heex
<.chip label="Entrega" />
```

#### FilterMenu

A filter button that opens a menu of filters: one row per group that opens a second panel to its side with the group's options as checkboxes (or radios),…

`<.filter_menu>`

```heex
<.filter_menu id="filter_menu-1" placement="bottom-start">
  <:trigger>Filtrar</:trigger>
  Status Pago Aberto Atrasado Aplicar
</.filter_menu>
```

#### Pillbox

Multiple (or single) choice drawn as pills inside the field, with a searchable list under it.

`<.pillbox>`

```heex
<.pillbox />
```

#### Radio

Single choice among visible options: `radio_group/1`, in six forms.

`<.radio>` — A radio, or a group of them: with `options` (or `<:radio>` slots) it is `radio_group/1`; without, one radio with its `label`, `color` and `size`.

```heex
<.radio color="neutral" size="xs" />
```

`<.radio_choice>` — Same as `radio_group/1` (same attributes and slots), under the name the design vitrine uses.

```heex
<.radio_choice color="secondary" />
```

`<.radio_group>`

```heex
<.radio_group />
```

#### Segmented

A segmented control: a row of toggle buttons where exactly one is chosen.

`<.segmented>`

```heex
<.segmented size="sm">
  <:option selected>Dia</:option>
  <:option>Mês</:option>
</.segmented>
```

#### Select

Select: the styled native `<select>` (`native`) and a searchable listbox driven by the `LedgerUI.Select` hook (`priv/static/ledger_ui/hooks/select.js`).

`<.listbox>` — A static list of choices (the open panel of a select, without the trigger): the chosen row is bold with a check, a `disabled` option is dimmed and a `hint`…

```heex
<.listbox options={@options} />
```

`<.select>`

```heex
<.select value="mercad" />
```

#### Switch

A switch: a checkbox drawn as a track and thumb, for an effect that is immediate.

`<.switch>`

```heex
<.switch color="error" />
```

### Formulários — datas e valores

#### Calendar

A calendar for dates that matter (due dates, appointments, deadlines): a month grid or a week grid of hours with colored event chips, month/week switching…

`<.calendar>` — Renders the calendar.

```heex
<.calendar id="calendar-1" month={~D[2026-10-01]} events={@events} />
```

`<.due_calendar>` — The agenda of due items, one row per item: the weekday and day, the title, a status badge (overdue in `neg`, today highlighted) and the amount on the right.

```heex
<.due_calendar />
```

#### ColorPicker

A color picker that outputs hex text: a saturation/brightness area to drag, a hue slider, an optional opacity slider, a hex field and a row of preset swatches.

`<.color_picker>` — Renders the color picker.

```heex
<.color_picker field={@form[:color]} swatches={@palette} />
```

#### DatePicker

Date picker: one date, several dates or a range, with limits, disabled days, a custom text format and presets.

`<.date_picker>` — Renders a date input with its calendar.

```heex
<.date_picker field={@form[:period]} range presets={~w(this_month last_month qtd ytd)} />
```

`<.date_picker_calendar>` — The month: title, arrows, weekday letters and day buttons.

```heex
<.date_picker_calendar />
```

`<.date_picker_panel>` — The calendar surface of the picker: month title with arrows, weekday letters and the days, optionally with a column of `presets` on the left.

```heex
<.date_picker_panel />
```

#### DatetimePicker

A date and a time chosen in one panel: a calendar with a list of times beside it or, for a range, two months side by side with a start and an end time.

`<.date_time_picker>` — Same as `datetime_picker/1` (same attributes and slots), under the name the design vitrine uses.

```heex
<.date_time_picker />
```

`<.datetime_picker>` — Renders the date and time input with its panel.

```heex
<.datetime_picker />
```

`<.datetime_picker_panel>` — The static panel: a calendar with the list of times beside it.

```heex
<.datetime_picker_panel />
```

#### ImageInput

An image field: the picture (an avatar, a logo) in a round or rounded frame, with an edit overlay and a small button to remove or revert it.

`<.image_input>` — Renders the image field.

```heex
<.image_input size="sm" />
```

#### NumberInput

A numeric field for money and quantities that shows the number the way the person's locale writes it (`1.234,56` in pt-BR, `1,234.56` in en) and submits the…

`<.number_input>` — Renders the number input.

```heex
<.number_input />
```

`<.number_stepper>` — Same as `number_input/1` (same attributes and slots), under the name the design vitrine uses.

```heex
<.number_stepper value="3" />
```

#### PlacementStage

An image (a rendered PDF page, a photo) with a dashed box on it that the user positions by clicking or dragging, and resizes from a corner handle.

`<.placement_stage>`

```heex
<.placement_stage id="pdf-stage" src={@image} alt="Página 1" box={@box} on_place="place" on_resize="resize" />
```

#### Range

Range slider: a rounded track with a round thumb, one value or a range of two.

`<.range>` — Renders a range slider.

```heex
<.range />
```

`<.range_slider>` — Same as `range/1` (same attributes and slots), under the name the design vitrine uses.

```heex
<.range_slider value={54} color="info" />
```

#### Rating

A star rating: read-only, with a fractional value and the count of reviews, or interactive, as a group of native radios; and `rating_distribution/1`, the…

`<.rating>` — Renders a rating.

```heex
<.rating value={4} size="lg" />
```

`<.rating_distribution>` — The summary of a rating: the average, its stars, the total and a bar per grade.

```heex
<.rating_distribution counts={@counts} />
```

#### SignaturePad

A signature field: sign with a finger, a pen or the mouse (pointer events), or type a name that is set in a handwriting font.

`<.signature_pad>` — Renders the signature pad.

```heex
<.signature_pad field={@form[:signature]} />
```

#### TimePicker

Time picker: an input with a clock icon that opens a scrollable list of times (`variant="input"`), or a list of fixed slots (`variant="list"`).

`<.time_picker>` — Renders a time input.

```heex
<.time_picker field={@form[:at]} step={30} />
```

`<.time_picker_panel>` — The popup surface: a popover with the list of times (or, `variant="bare"`, the plain list).

```heex
<.time_picker_panel />
```

#### Upload

File uploads built on LiveView uploads: the drop panel with each file's progress, errors and cancel button (shown on finished entries too, so a sent file…

`<.upload>` — Renders the drop panel and the list of chosen files.

```heex
<.upload upload={@upload} color="info" variant="soft" />
```

`<.upload_button>` — A button that opens the file chooser: a `<label>` with the button classes holding an invisible file input.

```heex
<.upload_button>
  Texto
</.upload_button>
```

`<.upload_drop>` — The dashed drop area: icon, label with the browse link, and a hint.

```heex
<.upload_drop />
```

`<.upload_file>` — A file card: badge, name, status, progress bar and the remove (or retry) button.

```heex
<.upload_file name="name" />
```

`<.upload_thumbs>` — The grid of 64px thumbnails.

```heex
<.upload_thumbs />
```

`<.upload_zone>` — The compact drop zone with the kit's variants, colors, shapes and sizes.

```heex
<.upload_zone>
  Texto
</.upload_zone>
```

### Exibição

#### Avatar

Avatars: an image or initials in a rounded square, a circle, a squircle or any mask shape, with a status dot, a gradient ring, and stacked in groups.

`<.avatar>`

```heex
<.avatar initials="AN" />
```

`<.avatar_group>`

```heex
<.avatar_group />
```

#### Badge

Badges: `color` x `variant` x `size` x `shape`, with a dot, an icon or a remove button.

`<.badge>`

```heex
<.badge color="error" variant="solid">3</.badge>
```

`<.count>` — The little counter box (18px, rounded 5px) for unread items and pending work.

```heex
<.count>
  Texto
</.count>
```

`<.delta>` — A variation with its arrow: `up` or `down`, green or red by meaning.

```heex
<.delta>
  Texto
</.delta>
```

#### Card

The card of the system, styled only with Tailwind utilities: one single surface (`bg-panel`, `rounded-[18px]`, 1px `border-line`, `shadow-xs`), no tray…

`<.card>`

```heex
<.card title="xs">
  …
</.card>
```

`<.card_actions>`

```heex
<.card_actions>
  Texto
</.card_actions>
```

`<.card_bleed>` — Content that bleeds to the card's edges (negative margin of the padding `--card-p`, 16px).

```heex
<.card_bleed>
  Texto
</.card_bleed>
```

`<.card_body>`

```heex
<.card_body>
  Texto
</.card_body>
```

`<.card_footer>`

```heex
<.card_footer>
  Texto
</.card_footer>
```

`<.card_header>`

```heex
<.card_header>
  Texto
</.card_header>
```

`<.card_heading>`

```heex
<.card_heading>
  Texto
</.card_heading>
```

`<.card_subheading>`

```heex
<.card_subheading>
  Texto
</.card_subheading>
```

#### Carousel

Carousels without Swiper: slides on a track, and the `LedgerUI.Carousel` hook for arrows, pagination, autoplay, keyboard, swipe and effects.

`<.carousel>`

```heex
<.carousel id="carousel-1">
  Texto
</.carousel>
```

`<.carousel_slide>`

```heex
<.carousel_slide>
  Texto
</.carousel_slide>
```

#### Cover

The canvas cover: a wide band in the accent gradient (or a quiet surface) that heads a profile or a page, with a title on it, or a record's avatar…

`<.cover>`

```heex
<.cover />
```

`<.cover_card>` — Same as `cover/1` (same attributes and slots), under the name the design vitrine uses.

```heex
<.cover_card title="tone=neutral">
  …
</.cover_card>
```

#### DescriptionList

Label and value pairs in a grid, as the canvas description list: the label small and faint, the value in the ink colour.

`<.description_list>`

```heex
<.description_list variant="inline">
  <:item>Texto</:item>
</.description_list>
```

#### HeroCard

The hero card: the welcome or the insight at the top of a page.

`<.hero_card>`

```heex
<.hero_card eyebrow="Configuração" title="Falta pouco para emitir sua primeira NF-e">
  <.step_group current={2} steps={@passos} />
  <:actions>
    <.button color="mono" variant="solid" size="md" shape="rounded">Continuar</.button>
  </:actions>
</.hero_card>
```

`<.hero_summit>` — The landscape of `hero_card/1`: a thin delegate to `LedgerUI.Components.Illustration.summit/1` (`svg.lu-summit` painted with the `--hero-*` tokens).

```heex
<.hero_summit />
```

#### Illustration

Light illustrations for empty states and result screens, drawn with the theme tokens (or inline SVG), so the package needs no static images.

`<.empty_box>`

```heex
<.empty_box />
```

`<.illustration>`

```heex
<.illustration color="info" />
```

`<.scene>` — A drawn scene, only inline SVG.

```heex
<.scene name="voyage" />
```

`<.summit>` — The summit landscape of the design: sky, sun, stars, three ridges and a dotted trail, painted with the `--lu-hero-*` tokens (light, dark and `crepusculo`,…

```heex
<.summit />
```

#### MiniCard

The canvas's mini card: a small card for a shortcut (an icon box over a bold label) or for a short figure (a faint label over a mono value).

`<.mini_card>`

```heex
<.mini_card label="label" title="info">
  …
</.mini_card>
```

#### PixelCard

The pixel card: a card to choose from (a model, a module, an integration) that, on hover or keyboard focus, lights up a matrix of pixels in its top right…

`<.pixel_card>`

```heex
<.pixel_card title="title" />
```

#### StepGroup

A framed card for processes in steps (a build, a deploy, issuing an invoice, an import).

`<.step_group>`

```heex
<.step_group steps={@steps} />
```

`<.step_group_line>`

```heex
<.step_group_line n={1}>
  Texto
</.step_group_line>
```

#### Tag

Tags: clickable badges that represent an attribute, a filter or an action.

`<.tag>`

```heex
<.tag color="info" variant="soft">Varejo</.tag>
```

`<.tag_group>`

```heex
<.tag_group>
  Texto
</.tag_group>
```

#### Timeline

Events down a line, each marked by a filled, outlined, icon or avatar point.

`<.timeline>`

```heex
<.timeline items={@events} />
```

`<.timeline_day>`

```heex
<.timeline_day label="label" />
```

`<.timeline_event>`

```heex
<.timeline_event />
```

`<.timeline_item>`

```heex
<.timeline_item />
```

#### Treeview

A tree view: a hierarchical list whose branches expand and collapse.

`<.tree>` — A tree written as data: the same as `treeview/1` with one `tree_item/1` per map.

```heex
<.tree items={@folders} selected={@current} />
```

`<.tree_item>`

```heex
<.tree_item label="Inventário nov" icon="huge-file" />
```

`<.treeview>`

```heex
<.treeview id="treeview-1">
  <.tree_item label="Fiscal" icon="huge-folder" count="12" expanded>
    <.tree_item label="NF-e emitidas" icon="huge-file" count="9" />
    <.tree_item label="Canceladas" icon="huge-file" count="3" selected />
  </.tree_item>
  <.tree_item label="Financeiro" icon="huge-folder" count="28">
  </.tree_item>
  <.tree_item label="Estoque" icon="huge-folder" count="41" expanded>
    <.tree_item label="Inventário nov" icon="huge-file" />
  </.tree_item>
</.treeview>
```

### Métricas e gráficos

#### Chart

Charts drawn by the package itself, as SVG (axis labels, grid lines, legend, tooltips, light and dark).

`<.bar_chart>`

```heex
<.bar_chart data={@monthly} highlight="Oct" />
```

`<.bar_list>`

```heex
<.bar_list>
  <:item label="label" value="value" amount={@amount}>Texto</:item>
</.bar_list>
```

`<.chart>` — The generic, options-driven chart: ApexCharts-shaped options drawn as SVG by the `LedgerUI.Chart` hook (supported subset only; everything else is ignored).

```heex
<.chart id="id" options={@options} />
```

`<.cohort_heatmap>`

```heex
<.cohort_heatmap columns={@columns} rows={@rows} />
```

`<.donut_chart>`

```heex
<.donut_chart id="id" />
```

`<.heatmap>`

```heex
<.heatmap label="label" />
```

`<.line_chart>`

```heex
<.line_chart id="id" />
```

`<.waterfall_chart>`

```heex
<.waterfall_chart />
```

#### KpiCard

Indicator card.

`<.kpi_card>`

```heex
<.kpi_card color="neutral">
  …
</.kpi_card>
```

`<.kpi_back_item>`: o verso opcional do card (slot `:back`). Com ele o card vira ao passar o mouse, ao receber foco pelo teclado e num toque; `Esc` volta. Sem o slot o card não muda.

```heex
<.kpi_card label="Margem média" value="21,4" unit="%" delta="−1,6 p.p." trend="down">
  <:back source="Preço de venda − custo" updated_at="atualizado 09:40">
    <.kpi_back_item label="Por que está assim">Desconto acima da tabela em 14 pedidos.</.kpi_back_item>
    <.kpi_back_item label="O que fazer">Revisar a regra de coeficiente.</.kpi_back_item>
  </:back>
</.kpi_card>
```

#### Sparkline

The canvas's sparkline: a line with a soft fill under it, drawn on the server from a list of numbers (the highest at the top), so it renders without JavaScript.

`<.sparkline>`

```heex
<.sparkline id="sparkline-1" values={@series} />
```

#### Stat

Short figures side by side: the label over the number, a divider between them, inside a card, a sunken strip or a bare row.

`<.stat_group>`

```heex
<.stat_group card={false}>
  <.stat_item label="Abertas" value="12" />
  <.stat_item label="Vencidas" value="3" delta="1" trend="up" delta_tone="bad" />
  <.stat_item label="Pagas no mês" value="R$ 48,2 mil" delta="9%" trend="up" />
</.stat_group>
```

`<.stat_item>`

```heex
<.stat_item label="Itens" value="14" />
```

### Tabelas

#### CardTable

The "card" table: one row per record in a single card surface (`rounded-[18px]`, 1px border, `shadow-xs`; `size="canvas"` is the Aurora metric: radius 20,…

`<.card_table>`

```heex
<.card_table rows={@rows} id="card_table-1" variant="flat">
  <:col>Texto</:col>
</.card_table>
```

`<.card_table_columns>` — The "Colunas" menu of a `card_table`: a button that opens a popover with the numbered list of the columns.

```heex
<.card_table_columns columns={@columns} for="for" id="id" on_change={@on_change} />
```

`<.ctable_sub>` — A second line inside a `card_table` cell (12px, faint) that leaves by its own `priority`; or, with `when_hidden="p2"`, shows only once the columns of…

```heex
<.ctable_sub>
  Texto
</.ctable_sub>
```

#### DataTable

A table with a search box, sortable headers, a pagination footer and row selection, in the two looks of Ledger UI: `advanced` (title bar, the table as a…

`<.data_table>`

```heex
<.data_table id="id" rows={@rows}>
  <:col>Texto</:col>
</.data_table>
```

`<.data_table_pager>` — The pager of the data table footer: the page numbers (`rounded`, `pill`, `circle`, `canvas`) or the buttons of `pages`.

```heex
<.data_table_pager page={1} pages={1} />
```

`<.data_table_presence>` — Presence in a cell: a 2px outline in the colour of the person over the cell, with their name on a tag above its top left corner.

```heex
<.data_table_presence name="name" />
```

`<.table_search>` — The search field of the title bar (a sunken box, 32px).

```heex
<.table_search id="id" />
```

`<.table_toolbar>` — The toolbar above a table: search, controls, actions, and the row of applied filters as removable chips.

```heex
<.table_toolbar />
```

#### Table

Ledger UI's tables: basic, bordered, hoverable, zebra, the grid and the lean `data` looks, with `:col` slots the way Phoenix's generated…

`<.table>`

```heex
<.table id="table-1" variant="grid" />
```

`<.table_body>`

```heex
<.table_body>
  Texto
</.table_body>
```

`<.table_cell>`

```heex
<.table_cell />
```

`<.table_checkbox>`

```heex
<.table_checkbox label="label" />
```

`<.table_detail_row>`

```heex
<.table_detail_row row_id="row_id">
  Texto
</.table_detail_row>
```

`<.table_empty>`

```heex
<.table_empty id="id">
  Texto
</.table_empty>
```

`<.table_expand_toggle>`

```heex
<.table_expand_toggle row_id="row_id" />
```

`<.table_foot>`

```heex
<.table_foot />
```

`<.table_head>`

```heex
<.table_head />
```

`<.table_row>`

```heex
<.table_row />
```

`<.table_skeleton>`

```heex
<.table_skeleton id="id" />
```

### Fluxo de trabalho

#### CashTimer

Status card of a cash register shift: an icon in the colour of the state, a title and a line, the time the register has been open (ticking in the browser)…

`<.cash_timer>`

```heex
<.cash_timer id="id" title="title" />
```

#### Flow

Workflow editor: steps on a dotted board joined by connections that carry the condition of each branch, a toolbar at the bottom and the configuration panel…

`<.flow>`

```heex
<.flow id="id">
  <:node id="id">Texto</:node>
</.flow>
```

`<.flow_chip>`

```heex
<.flow_chip>
  Texto
</.flow_chip>
```

`<.flow_chips>`

```heex
<.flow_chips>
  Texto
</.flow_chips>
```

`<.flow_inspector>` — The inspector of a step for `<.flow variant="compact">`: a 400px column with the kicker and title, an optional tab bar, the fields and a footer bar.

```heex
<.flow_inspector title="title">
  Texto
</.flow_inspector>
```

`<.flow_panel_body>`

```heex
<.flow_panel_body>
  Texto
</.flow_panel_body>
```

`<.flow_panel_foot>`

```heex
<.flow_panel_foot>
  Texto
</.flow_panel_foot>
```

`<.flow_panel_head>`

```heex
<.flow_panel_head title="title" />
```

`<.flow_panel_tabs>`

```heex
<.flow_panel_tabs>
  Texto
</.flow_panel_tabs>
```

`<.flow_section>`

```heex
<.flow_section label="label">
  Texto
</.flow_section>
```

#### Kanban

Kanban board: a row of tinted columns holding cards that are dragged between them.

`<.kanban>`

```heex
<.kanban id="id">
  Texto
</.kanban>
```

`<.kanban_card>`

```heex
<.kanban_card id="id" />
```

`<.kanban_column>`

```heex
<.kanban_column id="id" label="label" />
```

`<.kanban_lost>`

```heex
<.kanban_lost label="label" />
```

#### Timer

A timer that ticks in the browser: a ring with the time in the middle (a shift, a countdown, any stretch of time) and a small pill of it for a top bar.

`<.timer>`

```heex
<.timer id="timer-1" color="primary" />
```

### Feedback

#### Alert

Persistent inline notice with colour, variant, shape, accent stripe, actions and a close button.

`<.alert>`

```heex
<.alert color="warning" accent="left" />
```

#### Aura

Ring of light that runs along the border of any element while something works in the background.

`<.aura>`

```heex
<.aura motion="spin" tone="ai">
  …
</.aura>
```

#### ConnectionBanner

The notice of a lost connection.

`<.connection_banner>`

```heex
<.connection_banner description="Conectado" />
```

#### EmptyState

Empty state: what the area is, why it is empty and the one next step.

`<.empty_state>`

```heex
<.empty_state title="title" />
```

`<.empty_state_card>` — Same as `empty_state/1` (same attributes and slots), under the name the design vitrine uses.

```heex
<.empty_state_card title="title" />
```

`<.inline_empty>` — The one-line empty state inside a panel or a table cell: an icon and a sentence, in a dashed box with no background (13/18px text, 8px gap).

```heex
<.inline_empty icon="inbox" text="Sem comentários" />
```

#### ErrorPage

The canvas's error screens (styled only with Tailwind utilities): the whole page an `ErrorHTML` renders (`error_page/1`), the error inside the app…

`<.error_links>`

```heex
<.error_links>
  <:link>Texto</:link>
</.error_links>
```

`<.error_page>`

```heex
<.error_page code={404} />
```

`<.error_state>`

```heex
<.error_state code={@code} />
```

#### Form

The pieces Ledger UI's forms are made of: a caption (`label/1`), a help line (`help_text/1`), an error line (`error/1`) and the `field/1` wrapper that puts…

`<.error>` — A validation message in the small red text.

```heex
<.error>
  Texto
</.error>
```

`<.field>` — Wraps a control with its caption, help line and errors.

```heex
<.field>
  Texto
</.field>
```

`<.help_text>` — The small line under a control.

```heex
<.help_text>
  Texto
</.help_text>
```

`<.label>` — A caption for the control with the id `for`.

```heex
<.label>
  Texto
</.label>
```

#### Progress

Progress bar (`progress/1`), the stacked bar of parts of a total (`progress_stack/1`, also `stacked_bar/1`), the labelled row of the Panelo dashboards…

`<.progress>`

```heex
<.progress indeterminate />
```

`<.progress_bar>` — Same as `progress/1` (same attributes and slots), under the name the design vitrine uses.

```heex
<.progress_bar size="md" />
```

`<.progress_ring>` — Circular progress: a conic arc around a hole with the value in the centre.

```heex
<.progress_ring />
```

`<.progress_row>` — A row of the Panelo dashboards: name (140px), a 6px bar that takes the rest, a muted note (96px, right) and a value in weight 500 (84px, right).

```heex
<.progress_row label="label" />
```

`<.progress_stack>`

```heex
<.progress_stack><:segment value={52} color="primary" />…</.progress_stack>
```

`<.stacked_bar>` — The stacked bar of the Panelo board: 6px, radius 3, the solid tones of the palette with a 2px gap between segments.

```heex
<.stacked_bar>
  <:segment value={@value}>Texto</:segment>
</.stacked_bar>
```

#### Skeleton

Loading placeholder that mirrors the final layout.

`<.skeleton>`

```heex
<.skeleton animation="wave" />
```

`<.skeleton_group>`

```heex
<.skeleton_group label="Carregando contas">…</.skeleton_group>
```

#### Spinner

Short loading indicator: five designs, five sizes and the system colours.

`<.spinner>`

```heex
<.spinner variant="border" size="md" color="info" />
```

#### Toast

Notifications: the toaster, toasts pushed by the server, and the cards drawn in the page.

`<.status_toast>`

```heex
<.status_toast status="run" title="Backup orbit-db na fila" />
```

`<.toast_card>`

```heex
<.toast_card kind="neutral" title="Pedido #2488 excluído" />
```

`<.toast_loop>` — The loop of the toaster, for docs and design reviews (CSS only, no hook, no behaviour): the toasts of the `:toast` slots enter and pile up (`mode="stack"`)…

```heex
<.toast_loop>
  <:toast>Texto</:toast>
</.toast_loop>
```

`<.toaster>`

```heex
<.toaster />
```

### Navegação

#### Breadcrumb

The trail of pages above the current one; the last `:item` is the current page.

`<.breadcrumb>`

```heex
<.breadcrumb variant="plain">
  <:item>Texto</:item>
</.breadcrumb>
```

#### ContextMenu

A menu that opens under the pointer on a right click.

`<.context_menu>`

```heex
<.context_menu id="context_menu-1" placement="bottom-start">
  <:trigger>Abrir ↵</:trigger>
  Abrir ↵ Renomear F2 Copiar link ⌘ L Mover para Excluir ⌫
</.context_menu>
```

#### Dropdown

Dropdown menu: a button (or any trigger) that opens a floating menu of links and actions.

`<.action_button>` — A `button/1`-looking icon button for an item with a single action (`danger` makes it the `error` colour).

```heex
<.action_button label="label" />
```

`<.dropdown>`

```heex
<.dropdown id="dropdown-1" color="mono">
  Texto
</.dropdown>
```

`<.dropdown_checkbox>`

```heex
<.dropdown_checkbox>
  Texto
</.dropdown_checkbox>
```

`<.dropdown_footer>`

```heex
<.dropdown_footer />
```

`<.dropdown_header>`

```heex
<.dropdown_header>
  Texto
</.dropdown_header>
```

`<.dropdown_item>`

```heex
<.dropdown_item>
  Texto
</.dropdown_item>
```

`<.dropdown_label>`

```heex
<.dropdown_label>
  Texto
</.dropdown_label>
```

`<.dropdown_radio>`

```heex
<.dropdown_radio>
  Texto
</.dropdown_radio>
```

`<.dropdown_search>`

```heex
<.dropdown_search />
```

`<.dropdown_separator>`

```heex
<.dropdown_separator />
```

`<.dropdown_submenu>`

```heex
<.dropdown_submenu label="label">
  Texto
</.dropdown_submenu>
```

`<.menu_panel>` — The menu box on its own, always visible and in the flow of the page (no trigger, no top layer, no hook): the same surface as the open menu of `dropdown/1`…

```heex
<.menu_panel>
  Texto
</.menu_panel>
```

#### FolderTabs

Folder tabs (Aurora): every tab is an SVG shaped like a folder tab (rounded top, the right side sloping down in a curve), overlapping the next one.

`<.folder_tabs>`

```heex
<.folder_tabs id="ft-sm" size="sm" active="receita" on_change="tab" label="Painel compacto">
  <:tab id="geral" label="Visão geral" />
  <:tab id="receita" label="Receita" />
  <:tab id="clientes" label="Clientes" />
  <:content>
    <div class="rounded-b-2xl rounded-tr-2xl border border-line bg-panel p-5 text-sm text-ink-2">Tamanho sm: abas de 220×44.</div>
  </:content>
</.folder_tabs>
```

#### MenuList

Menu lists: a vertical list of links with one active entry, plus `menu_item` and `menu_row`.

`<.menu>` — Same as `menu_list/1` (same attributes and slots), under the name the design vitrine uses.

```heex
<.menu />
```

`<.menu_item>`

```heex
<.menu_item>
  Texto
</.menu_item>
```

`<.menu_list>`

```heex
<.menu_list color="primary" variant="pill" />
```

`<.menu_row>`

```heex
<.menu_row />
```

#### Pagination

Pagination: the canvas pager (`shape` `canvas`, `rounded` or `pill`) or the classic bar of buttons (`shape="classic"`), in three sizes.

`<.pagination>`

```heex
<.pagination page={1} size="sm" />
```

#### Scrollspy

A list of links to the sections of the page that marks the section in view.

`<.scrollspy>`

```heex
<.scrollspy id="scrollspy-1" target="#doc">
  <:item href="#dados">Dados</:item>
  <:item href="#fiscal">Fiscal</:item>
</.scrollspy>
```

#### Steps

Steps: numbered or plain points joined by a line (`steps/1`) and the progress stepper of a wizard (`stepper/1`).

`<.stepper>`

```heex
<.stepper color="info">
  <:step>Texto</:step>
</.stepper>
```

`<.steps>`

```heex
<.steps>
  <:step>Texto</:step>
</.steps>
```

#### Tabs

Tabs: `line` (also called `underline`), `boxed`, `pill`, `text`, `segmented` and `nav`, plus the `classic` underline tabs with count badges, horizontal or…

`<.tabs>`

```heex
<.tabs id="tabs-1" variant="line">
  <:tab>Visão geral</:tab>
  <:tab>Faturas</:tab>
  <:tab>Uso</:tab>
</.tabs>
```

### Sobreposições

#### Accordion

A list of sections that open under their titles (`<.accordion>` with `<.accordion_item>`).

`<.accordion>`

```heex
<.accordion id="accordion-1" variant="basic" color="primary">
  <:item title="Como emitir uma NF-e?" open>…</:item>
</.accordion>
```

`<.accordion_item>`

```heex
<.accordion_item id="id" />
```

#### CommandPalette

A dialog opened with Ctrl K (or `LedgerUI.open/1`) where the person types, narrows the results by scope and jumps to a page or runs an action from the…

`<.command_palette>`

```heex
<.command_palette id="id" />
```

`<.command_palette_dialog>` — Same as `command_palette/1` (same attributes and slots), under the name the design vitrine uses.

```heex
<.command_palette_dialog id="command_palette_dialog-1" />
```

`<.command_pill>` — The search pill that opens a `command_palette/1` (the trigger of the Midone template): a round button with the search icon and the shortcut.

```heex
<.command_pill for="for" />
```

#### Drawer

Side panel (`<.drawer>`) and its sheet parts (`<.sheet_header>`, `<.sheet_body>`, `<.sheet_footer>`).

`<.drawer>`

```heex
<.drawer id="account" placement="right" floating>…</.drawer>
```

`<.sheet>` — Same as `drawer/1` (same attributes and slots), under the name the design vitrine uses.

```heex
<.sheet id="sheet-exemplo" placement="bottom">
  <:title>…</:title>
  …
</.sheet>
```

`<.sheet_body>` — The scrolling body of a sheet: it takes the height the header and the footer leave.

```heex
<.sheet_body>
  Texto
</.sheet_body>
```

`<.sheet_footer>` — The footer of a sheet: the buttons, aligned to the end on a tinted bar (`tone="body"` drops the tint, `align="between"` puts the first button on the left).

```heex
<.sheet_footer>
  Texto
</.sheet_footer>
```

`<.sheet_header>` — The header of a sheet: title and description (or `:content`), a back arrow, buttons and the close ×.

```heex
<.sheet_header />
```

#### Modal

Modal dialog for short tasks and confirmations (`<.modal>`).

`<.modal>`

```heex
<.modal id="modal-1" close_variant="plain" />
```

#### NotificationCenter

A bell with a count when something is unread and, under it, a panel with the notifications (`<.notification_center>`).

`<.notification_center>`

```heex
<.notification_center id="notification_center-1" />
```

#### Popover

A card with an arrow next to its trigger (`<.popover>`), for more than a tooltip holds.

`<.popover>`

```heex
<.popover id="popover-1" placement="top">
  <:trigger>top</:trigger>
  Ticket médio · R$ 168,40
</.popover>
```

#### Tool

A tool call an agent makes (running a command, reading a file), from input to output, as a line of a `LedgerUI.Components.Trace.trace/1`: a plain line while…

`<.tool>` — One tool call, as a line of a `trace/1` (or a panel).

```heex
<.tool id="tool-1" />
```

`<.tool_approval>` — A tool call that waits for the user: the question, the input and Deny / Approve.

```heex
<.tool_approval id="id" />
```

#### Tooltip

A short hint around a trigger (`<.tooltip>`).

`<.tip>` — Light mode (opt-in) of `tooltip/1`: wraps the trigger in a span with `data-lu-tip` (text, plus `data-lu-tip-placement`, `-color`, `-arrow`, `-delay` only…

```heex
<.tip text="text">
  Texto
</.tip>
```

`<.tip_host>` — The container of the light tooltips (`tip/1`): carries the ONE delegated `LedgerUI.Tip` hook of everything inside it, and the classes the hook gives the…

```heex
<.tip_host id="id">
  Texto
</.tip_host>
```

`<.tooltip>`

```heex
<.tooltip id="tooltip-1" placement="top">
  <:trigger></:trigger>
  dark
</.tooltip>
```

`<.tooltip_tip>` — Only the bubble of a tooltip, in the page flow: no trigger, no hook, no floating.

```heex
<.tooltip_tip>
  Texto
</.tooltip_tip>
```

### Estrutura e shell

#### Container

Page containers: `container_fixed/1` centers its content up to the `xl` breakpoint (1280px), `container_fluid/1` fills the width.

`<.container>` — A centered container with a gutter, sized by `size`.

```heex
<.container size="lg">…</.container>
```

`<.container_fixed>` — A centered container, as wide as the `xl` breakpoint at most.

```heex
<.container_fixed />
```

`<.container_fluid>` — A container as wide as its parent.

```heex
<.container_fluid />
```

#### Hotkey

`hotkey/1`: a global keyboard shortcut that pushes an event to the LiveView or runs a `%JS{}`.

`<.hotkey>`

```heex
<.hotkey id="save" keys="Mod+s" on_press="save" />
```

#### LandingNav

The marketing-site top bar: the logo on the left, the links in the center (one may open a mega menu), Entrar and the primary button on the right.

`<.landing_announcement>` — The thin announcement strip above the bar; the close button hides it with `JS.hide`.

```heex
<.landing_announcement id="id">
  Texto
</.landing_announcement>
```

`<.landing_cta>` — The primary button of the bar.

```heex
<.landing_cta>
  Texto
</.landing_cta>
```

`<.landing_feature>` — One feature of the mega menu: an icon in a box, the title and a line of description.

```heex
<.landing_feature title="title" />
```

`<.landing_login>` — The "Entrar" link of the bar.

```heex
<.landing_login>
  Texto
</.landing_login>
```

`<.landing_mega>` — The mega menu content (inside a `:link` of `landing_nav/1`): the features and, optionally, a side panel.

```heex
<.landing_mega>
  Texto
</.landing_mega>
```

`<.landing_mega_side>` — The highlighted panel beside the features: an eyebrow, the title, the text, a thumbnail and a link.

```heex
<.landing_mega_side title="title" />
```

`<.landing_nav>`

```heex
<.landing_nav id="landing_nav-1" variant="tint" />
```

`<.landing_product>` — A product card of `landing_mega variant="cards"`: logo and name, a large title, a link and a preview.

```heex
<.landing_product title="title" />
```

#### Navbar

The app top bar: a container (`navbar/1`) and small pieces to put in it.

`<.impersonation_banner>` — The warning strip of an admin viewing the app as another user.

```heex
<.impersonation_banner name="name" />
```

`<.navbar>`

```heex
<.navbar variant="float" />
```

`<.navbar_avatars>` — The people on the page, as overlapping avatars; the rest is a `+N` bubble.

```heex
<.navbar_avatars users={@users} />
```

`<.navbar_bell>` — The notifications button; `dot` shows the dot of something unread.

```heex
<.navbar_bell count={12} />
```

`<.navbar_brand>` — The logo and the name of the app.

```heex
<.navbar_brand />
```

`<.navbar_chip>` — A selector in a path of selectors (organization, project).

```heex
<.navbar_chip label="label" />
```

`<.navbar_cluster>` — The top-bar actions in one capsule: a single surface (panel, thin border, 12px corners, `shadow-xs`, 4px of padding and 2px between the pieces); the buttons…

```heex
<.navbar_cluster shape="pill" size="sm">
  <.navbar_search icon_only phx-click="open_search" />
  <.navbar_bell count={12} />
</.navbar_cluster>
```

`<.navbar_crumbs>` — The path to the page.

```heex
<.navbar_crumbs items={@items} />
```

`<.navbar_env>` — The environment pill (`Produção`, `Homologação`); `tone` is `ok` (green) or `warn` (amber).

```heex
<.navbar_env label="label" />
```

`<.navbar_fullscreen>` — The fullscreen button of the bar: it dispatches `lu:fullscreen` (the kit's JS toggles the browser fullscreen of the page) and, while the page is fullscreen,…

```heex
<.navbar_fullscreen />
```

`<.navbar_icon>` — An icon button of the bar (search on a small screen, help, the menu of the mobile bar).

```heex
<.navbar_icon label="label" name="name" />
```

`<.navbar_lang>` — The language switcher: a small segmented group.

```heex
<.navbar_lang locales={@locales} />
```

`<.navbar_links>` — The main links, centered.

```heex
<.navbar_links items={@items} />
```

`<.navbar_menu_head>` — The head of the user menu: the avatar, the name and the email, and a `:badge` (the role) at the end.

```heex
<.navbar_menu_head user={@user} />
```

`<.navbar_menu_item>` — An item of the menu: a link (`navigate`, `href`, `patch`, with `method="delete"` for a sign-out) or, with only `phx-click`, an action.

```heex
<.navbar_menu_item>
  Texto
</.navbar_menu_item>
```

`<.navbar_menu_row>` — A row of the menu with a label and a control at the end (`theme_switch/1`, `navbar_lang/1`).

```heex
<.navbar_menu_row label="label">
  Texto
</.navbar_menu_row>
```

`<.navbar_menu_status>` — The status line of the menu: a green dot, the label and an `:action` at the end.

```heex
<.navbar_menu_status label="label" />
```

`<.navbar_search>` — The search field of the bar.

```heex
<.navbar_search placeholder="Search" kbd="⌘ K" />
```

`<.navbar_sep>` — The thin vertical line between the icons and the user.

```heex
<.navbar_sep />
```

`<.navbar_slash>` — The `/` between two selectors.

```heex
<.navbar_slash />
```

`<.navbar_sync>` — The save state: a green check and a muted text (`Salvo há 2 min`).

```heex
<.navbar_sync text="text" />
```

`<.navbar_tabs>` — The tabs of the page, for the `:tabs` slot of `navbar/1`.

```heex
<.navbar_tabs items={@items} />
```

`<.navbar_title>` — The centered title of the mobile bar.

```heex
<.navbar_title>
  Texto
</.navbar_title>
```

`<.navbar_user>` — The user of the bar: the avatar, with a status ring (`"ring"`) or with the name (`"named"`).

```heex
<.navbar_user user={@user} />
```

`<.navbar_workspace>` — The workspace switcher: logo, name, a line under it and a chevron.

```heex
<.navbar_workspace name="name" />
```

#### PageTrail

`page_trail/1`: the screen tabs of the navbar.

`<.page_trail>`

```heex
<.page_trail id="trail" trail={@page_trail} recent={0} />
```

#### Persist

`persist/1`: keeps a piece of LiveView state in the browser and gives it back when it mounts.

`<.persist>`

```heex
<.persist id="draft-persist" key="draft" value={@draft} on_restore="restore" />
```

#### Rail

`rail/1`: the floating navigation rail of the Aurora look, with a preview card on each item, and `rail_user_menu/1`, the account menu for its bottom group.

`<.rail>`

```heex
<.rail id="rail-states" current="/painel">
  <:item path="/painel" icon="home" label="Painel" />
  <:item path="/contatos" icon="users" label="Contatos (com alerta)" alert={true} />
  <:item path="/relatorios" icon="bar" label="Relatórios (desabilitado)" disabled={true} />
  <:item path="/caixa" icon="wallet" label="Caixa" />
</.rail>
```

`<.rail_user_menu>` — The account menu of the rail: the avatar is the trigger of a 280px popover with the header (avatar, name, e-mail), Profile, Settings, Theme…

```heex
<.rail_user_menu id="rail-user-menu" name="Ana Souza" email="ana@example.com" profile_path="/perfil" settings_path="/config" sign_out_path="/sair" />
```

#### ScrollArea

A box that scrolls with a thin scrollbar (6px, transparent track).

`<.scroll_area>`

```heex
<.scroll_area class="h-64">…</.scroll_area>
```

#### ScrollTarget

`scroll_target/1`: scrolls smoothly to a block when the server changes `target`.

`<.scroll_target>`

```heex
<.scroll_target id="detail-st" target={@focus} block="start" scope="#detail-doc" />
```

#### Shell

The one frame of the app: the side menu, the top bar, the page and the parts that lie over them.

`<.framed_sidebar>` — The menu of the framed shell: the brand, an optional workspace and search, the navigation (`rail_link/1`, `rail_module/1`) and the bottom items.

```heex
<.framed_sidebar id="id">
  Texto
</.framed_sidebar>
```

`<.header>` — The header: the animated sidebar toggle, the search bar, the dark mode and monochrome toggles, the notifications, the right sidebar toggle and a profile slot.

```heex
<.header />
```

`<.horizontal_nav_divider>` — The line between the links of a horizontal navigation box.

```heex
<.horizontal_nav_divider />
```

`<.horizontal_nav_link>` — A link of a horizontal navigation box.

```heex
<.horizontal_nav_link>
  Texto
</.horizontal_nav_link>
```

`<.horizontal_nav_menu>` — A dropdown of the horizontal navigation: an icon and a label, and a box of links.

```heex
<.horizontal_nav_menu id="id" label="label" />
```

`<.icon_rail>` — Same as `main_sidebar/1` (same attributes and slots), under the name the design vitrine uses.

```heex
<.icon_rail />
```

`<.main_sidebar>` — The main sidebar: the icon rail with the logo, the section links and the bottom links.

```heex
<.main_sidebar />
```

`<.main_sidebar_link>` — One icon link of the main sidebar.

```heex
<.main_sidebar_link>
  Texto
</.main_sidebar_link>
```

`<.monochrome_toggle>` — The monochrome mode: the palette button of the header or a switch.

```heex
<.monochrome_toggle />
```

`<.page_header>` — The title of a page.

```heex
<.page_header />
```

`<.rail_heading>` — A small uppercase title over a group of `rail_link/1`s; hidden in the rail.

```heex
<.rail_heading>
  Texto
</.rail_heading>
```

`<.rail_link>` — A page of the framed menu: the icon, the label, an optional badge and a tooltip for the rail.

```heex
<.rail_link label="label" />
```

`<.rail_module>` — A module of the framed menu: a button that opens the pages under it.

```heex
<.rail_module id="id" label="label">
  <:icon>Texto</:icon>
  <:item>Texto</:item>
</.rail_module>
```

`<.rail_toggle>` — A button that collapses and expands the `framed_sidebar/1` with that id, from anywhere.

```heex
<.rail_toggle for="for" />
```

`<.rail_user>` — The person at the bottom of the framed menu: their picture and, outside the rail, their name.

```heex
<.rail_user name="name">
  Texto
</.rail_user>
```

`<.rail_workspace>` — The workspace switcher under the brand of the framed menu.

```heex
<.rail_workspace name="name" />
```

`<.right_sidebar>` — A drawer from the right with an overlay, a top row (`:title` and the close button), the content and a `:footer`.

```heex
<.right_sidebar id="id" />
```

`<.right_sidebar_toggle>` — The header button that toggles a `right_sidebar/1`.

```heex
<.right_sidebar_toggle target="target" />
```

`<.shell>`

```heex
<.shell />
```

`<.shell_main>` — The page of a persistent shell: the panel of `layout="aurora"` without the chrome.

```heex
<.shell_main>
  Texto
</.shell_main>
```

`<.sidebar_min_divider>` — The line between the lists of the minimized panel.

```heex
<.sidebar_min_divider />
```

`<.sidebar_min_group>` — A list of icon links of the minimized panel.

```heex
<.sidebar_min_group>
  Texto
</.sidebar_min_group>
```

`<.sidebar_min_link>` — An icon link of the minimized panel.

```heex
<.sidebar_min_link>
  Texto
</.sidebar_min_link>
```

`<.sidebar_nav>` — A list of the sidebar panel (or the sideblock).

```heex
<.sidebar_nav>
  Texto
</.sidebar_nav>
```

`<.sidebar_nav_count>` — The count (or the key hint) at the end of a link of the sidebar panel (`<:count>` of `sidebar_nav_link/1` renders it).

```heex
<.sidebar_nav_count>
  Texto
</.sidebar_nav_count>
```

`<.sidebar_nav_divider>` — The line between the lists of the sidebar panel.

```heex
<.sidebar_nav_divider />
```

`<.sidebar_nav_group>` — A collapsible group of the sidebar panel.

```heex
<.sidebar_nav_group label="label">
  <:item>Texto</:item>
</.sidebar_nav_group>
```

`<.sidebar_nav_heading>` — The title over a group of links of the sidebar panel, with no toggle (`sidebar_nav_group/1` is the collapsible one).

```heex
<.sidebar_nav_heading>
  Texto
</.sidebar_nav_heading>
```

`<.sidebar_nav_link>` — A plain link of the sidebar panel, active with `active` or when its path is `current`.

```heex
<.sidebar_nav_link>
  Texto
</.sidebar_nav_link>
```

`<.sidebar_panel>` — The sidebar panel next to the main sidebar: its title and the scrolling body.

```heex
<.sidebar_panel>
  Texto
</.sidebar_panel>
```

`<.sidebar_panel_min>` — The minimized sidebar panel (`layout="minimal"`): a header, the icon links and a footer.

```heex
<.sidebar_panel_min>
  Texto
</.sidebar_panel_min>
```

`<.sidebar_profile>` — The avatar at the bottom of the main sidebar and the profile box it opens on its right.

```heex
<.sidebar_profile id="id" name="name" src="src" />
```

`<.sidebar_toggle>` — The animated hamburger: three bars that turn into an arrow while the sidebar is open.

```heex
<.sidebar_toggle />
```

`<.sideblock>` — The sideblock (`layout="sideblock"`): one wide sidebar with the logo and the navigation.

```heex
<.sideblock>
  Texto
</.sideblock>
```

`<.sub_nav>` — The sub navigation next to the icon rail: a title and groups of links that open and close.

```heex
<.sub_nav title="Cases">
  <:group label="Status">…</:group>
</.sub_nav>
```

`<.tab_bar>` — A phone's bottom bar of tabs: one icon per section, the current one in the accent color.

```heex
<.tab_bar>
  <:tab>Texto</:tab>
</.tab_bar>
```

#### Sidebar

The side menu of the shell, in seven formats that read the same data:

`<.sidebar>`

```heex
<.sidebar variant="inset" />
```

`<.sidebar_collapse>` — A button with a label that collapses and expands the menu (the `data-lu-sb-toggle` the `LedgerUI.Sidebar` hook listens to).

```heex
<.sidebar_collapse />
```

`<.sidebar_script>` — The inline script that applies the saved choice of `format="aurora"` before the first paint, in both directions (the same `localStorage["ledger-rail"]` the…

```heex
<.sidebar_script />
```

`<.upgrade_card>` — The dashed card at the foot of a sidebar: a title with an icon, a line of text, an optional line and a small button.

```heex
<.upgrade_card title="title">
  Texto
</.upgrade_card>
```

### Temas e marca

#### GlowText

Text with a living gradient: the colors drift across the letters.

`<.glow_text>` — Renders the gradient text.

```heex
<.glow_text tone="warm">Black Friday</.glow_text>
```

#### Logo

The Ledger UI mark.

`<.logo>`

```heex
<.logo size={28} name="Ledger" />
```

#### ThemePicker

Lets the user choose a named palette: a menu in the top bar or a grid of previews on a settings page.

`<.theme_picker>`

```heex
<.theme_picker id="theme_picker-1" themes={@themes} current="ledger" />
```

#### ThemeSwitch

The light / dark / system choice.

`<.theme_script>` — Inline script for the root layout `<head>`: applies the stored mode (`data-theme`) and palette (`data-palette`) before the first paint, so there is no flash.

```heex
<.theme_script />
```

`<.theme_switch>`

```heex
<.theme_switch id="theme_switch-1" variant="icons" />
```

`<.theme_toggle>` — A single button that flips light and dark: a moon in light mode, a sun in dark (both are in the markup, the `dark:` variant shows the right one).

```heex
<.theme_toggle />
```

### IA

#### Ai

The assistant ("Assistente (IA)"): the conversation, its messages, the proposals the user approves, the queries the assistant shows it made, the field to…

`<.ai_chat>` — The whole conversation: greeting and suggestions, the messages and the field to ask.

```heex
<.ai_chat id="id" />
```

`<.ai_composer>` — The field to ask the assistant: context chips, text, attachment and send (a form).

```heex
<.ai_composer />
```

`<.ai_greeting>` — The greeting of the assistant: the first line in a gradient and the question under it.

```heex
<.ai_greeting />
```

`<.ai_insights>` — Card of AI insights: icon, title, sentence with bold numbers, impact badge and action.

```heex
<.ai_insights insights={@insights} />
```

`<.ai_insights_button>` — The pill of the AI suggestions for the top bar: the sparkles, the label and, with `count`, the number of new suggestions.

```heex
<.ai_insights_button />
```

`<.ai_message>` — A message of the conversation.

```heex
<.ai_message />
```

`<.ai_promo>` — Call to the assistant pinned on the sidebar, with insight count and main action.

```heex
<.ai_promo />
```

`<.ai_proposal>` — An action the assistant proposes, which only happens when the user approves.

```heex
<.ai_proposal id="id" title="title" />
```

`<.ai_tool_trace>` — What the assistant consulted: summary (count and time) and one row per query.

```heex
<.ai_tool_trace steps={@steps} />
```

`<.conversation_list>` — The conversations of the assistant, by day, with a button for a new one and a search.

```heex
<.conversation_list conversations={@convs} current={@conv_id} />
```

`<.prompt_suggestions>` — The starting suggestions: cards, pills or a grey grid.

```heex
<.prompt_suggestions items={@items} />
```

#### CodeBlock

Code, terminal output, logs and diffs in a dark card (the same dark palette in every theme), styled only with Tailwind utilities: an optional header with a…

`<.code_block>` — Renders the code block.

```heex
<.code_block id="code_block-1" language="elixir" code={@code} />
```

#### Trace

What an agent did, one line per step: an icon, a title that truncates, an optional description (a count, a duration, a diff) and a status.

`<.trace>` — The list of steps.

```heex
<.trace spans={@spans} />
```

`<.trace_line>` — One step: icon, title, description and status; a link with `href`, `navigate` or `patch`.

```heex
<.trace_line />
```

`<.trace_step>` — A step that opens: the line is the summary and the block shows under it.

```heex
<.trace_step>
  Texto
</.trace_step>
```

### Outros

#### ActivityFeed

Activity feed: who did what, when, with the quote or the tags that go with it.

`<.activity_feed>`

```heex
<.activity_feed>
  Texto
</.activity_feed>
```

`<.activity_item>`

```heex
<.activity_item>
  Texto
</.activity_item>
```

#### AiCard

AI card: a short answer of the assistant about a record (a summary of the company, the next step of a deal), with the actions that go with it.

`<.ai_card>`

```heex
<.ai_card>
  Texto
</.ai_card>
```

#### AuthSplit

The sign in and sign up screen in two halves, as the canvas draws it: on the left a centered column (the brand mark, the title and subtitle, the…

`<.auth_alert>` — The notice on top of a form with errors: a cross icon and the message (`role="alert"`).

```heex
<.auth_alert>
  Texto
</.auth_alert>
```

`<.auth_art>` — The art half of `auth_page/1`: the mountain landscape (`Illustration.summit/1`), floating `:chip` cards and a glass `:quote`.

```heex
<.auth_art />
```

`<.auth_page>` — The sign in / sign up / recovery screen of the canvas: on the left the brand, a centered column (max 380px, `inner_block`) and a footer line; on the right…

```heex
<.auth_page>
  Texto
</.auth_page>
```

`<.auth_sent>` — The "link sent" block: a tile with a mail icon and the message beside it (`role="status"`).

```heex
<.auth_sent>
  Texto
</.auth_sent>
```

`<.auth_split>` — The sign in / sign up / recovery screen in two halves (see the moduledoc for `card` and `full`).

```heex
<.auth_split>
  Texto
</.auth_split>
```

`<.auth_submit>` — The form's submit button, full width and accent.

```heex
<.auth_submit>
  Texto
</.auth_submit>
```

`<.oauth_button>` — A sign in button for an identity provider: the icon and the label, as a link (`href`) or a button.

```heex
<.oauth_button>
  Texto
</.oauth_button>
```

#### Autocomplete

A text input with a list of suggestions under it.

`<.autocomplete>`

```heex
<.autocomplete />
```

#### Banner

Banner: a notice card at the top of a page that announces something new and offers one action.

`<.banner>`

```heex
<.banner>
  Texto
</.banner>
```

#### BrandSwatches

Brand swatches: the color picker of an appearance page, a row of round swatches and a field for a custom hex.

`<.brand_swatches>`

```heex
<.brand_swatches colors={@colors} name="name" />
```

#### BreakdownList

The breakdown of a total by origin: a list of rows, each with an icon in a soft frame of its series colour, the label, its share and a detail, the value and…

`<.breakdown_list>`

```heex
<.breakdown_list rows={@rows} />
```

#### BulkBar

The bar of bulk actions for a table with selection: how many are selected, optional fields, buttons for the actions and a close that clears the selection.

`<.bulk_bar>`

```heex
<.bulk_bar count={1} id="id" />
```

#### CalendarHeat

Calendar heat map: one month as a grid of 7 columns, one cell per day with the day number (top right, semibold) and the count (bottom, muted), optionally…

`<.calendar_heat>`

```heex
<.calendar_heat month={@month} />
```

#### Clipboard

Copy to clipboard: `clipboard/1`, a button that copies a text, and `clipboard_input/1`, a field with a copy button joined to it.

`<.clipboard>`

```heex
<.clipboard id="id" />
```

`<.clipboard_input>`

```heex
<.clipboard_input id="id" />
```

#### Collapse

A section that opens and closes under its trigger (`<.collapse>`) and a text clamped to a few lines with a "show more" link (`<.collapse_text>`).

`<.collapse>`

```heex
<.collapse id="id">
  <:trigger>Texto</:trigger>
  Texto
</.collapse>
```

`<.collapse_text>` — A text clamped to `lines` lines, with a link under it that shows the rest and hides it again.

```heex
<.collapse_text id="id">
  Texto
</.collapse_text>
```

#### Composer

Composer: the one-line field that starts a post in a feed, with the avatar of who writes.

`<.composer>`

```heex
<.composer />
```

#### ContributionChart

Contribution chart: the year of activity as a grid of weeks (7 rows, one column per week, filled column by column), with the summary figures above and the…

`<.contribution_chart>`

```heex
<.contribution_chart label="label" levels={@levels} />
```

#### CountUp

A figure that counts up to its value when the card around it enters (see `enter` of `kpi_card` and `breakdown_list`).

`<.count_up>`

```heex
<.count_up id="id" value={@value} />
```

#### CountdownBar

A thin bar that shows how much is left of a span of time or a stock: the fraction `value` (0 to 1) of the track is filled, like the 70% of "next delivery in…

`<.countdown_bar>`

```heex
<.countdown_bar value={@value} />
```

#### Counter

Counter: the small box that shows how many items a title, a group or a menu entry holds.

`<.counter>`

```heex
<.counter />
```

#### DataList

Data list: rows of 40px with a divider, the list of tasks, deals and contacts of the Panelo screens.

`<.data_list>`

```heex
<.data_list>
  Texto
</.data_list>
```

`<.list_row>`

```heex
<.list_row />
```

#### DayLabel

Day label: the small line that splits a list by day ("Hoje", "Amanhã", "17 set").

`<.day_label>`

```heex
<.day_label />
```

#### DonutList

A ring with the total in the middle and, under it, a list with one row per slice: a coloured dot, the label, the amount and the percentage (the "orders by…

`<.donut_alert>` — The alert row of the Midone "orders by status" block: an icon, the text and a trailing action, tinted by `tone` (`pending` or `danger`).

```heex
<.donut_alert>
  Texto
</.donut_alert>
```

`<.donut_list>`

```heex
<.donut_list items={@items} />
```

#### Email

Ledger UI's transactional e-mail: one layout for the e-mails a system sends (a sign-in code, a reset link, an order update): the logo, a card with an icon…

`<.email_code>` — A verification code, one box per character.

```heex
<.email_code value="value" />
```

`<.email_facts>` — Rows of label and value: `{label, value}`, `{label, value, :mono}` or `{label, value, :total}`.

```heex
<.email_facts rows={@rows} />
```

`<.email_layout>`

```heex
<.email_layout subject="subject" title="title">
  <:body>Texto</:body>
</.email_layout>
```

`<.email_p>` — A paragraph of the e-mail body, styled for mail clients.

```heex
<.email_p>
  Texto
</.email_p>
```

`<.email_steps>` — A row of steps: `{label, done?}` pairs, in order.

```heex
<.email_steps steps={@steps} />
```

#### EntitySquare

Entity square: the 20px square that stands for a company, an account or a space.

`<.entity_square>`

```heex
<.entity_square />
```

#### FilterChip

A filter chip with its label inside: "Status Todos ▾".

`<.filter_chip>`

```heex
<.filter_chip label="label">
  Texto
</.filter_chip>
```

#### FilterChips

Filter chips: the row of small toggles that narrows a list or a table (a label, an owner, a status).

`<.filter_chips>`

```heex
<.filter_chips>
  <:chip>Texto</:chip>
</.filter_chips>
```

#### GroupChip

Group chip: the label that opens a group of rows of a list (a status, a stage, a week).

`<.group_chip>`

```heex
<.group_chip>
  Texto
</.group_chip>
```

#### KpiStrip

A strip of key figures split by dividers: an icon, the label, a large value and a delta with an arrow (the "general report" row of a dashboard).

`<.kpi_strip>`

```heex
<.kpi_strip items={@items} />
```

#### KpiTabs

Each key figure is a tab: pick one and the chart beside it changes to that series (the "sales report" block of a dashboard).

`<.kpi_tabs>`

```heex
<.kpi_tabs id="id" tabs={@tabs} />
```

#### LiveBadge

Live badge: the small red tag with a pulsing dot that says a page or a block is live.

`<.live_badge>`

```heex
<.live_badge />
```

#### MapTracker

A map with routes, markers and a card for the selected item (`<.map_tracker>`), for tracking vehicles, deliveries and stops, or for showing places: stores, pickup points, delivery areas.

`<.map_tracker>`

```heex
<.map_tracker id="id" />
```

`<.map_places>`

```heex
<.map_places items={[%{id: "centro", title: "Loja Centro", icon: "store"}]} />
```

`<.map_legend>`

```heex
<.map_legend items={[%{label: "Loja"}]} />
```

#### Mask

Crops its content to one of nine mask shapes: `squircle`, `reuleaux-triangle`, `diamond`, `hexagon`, `hexagon-2`, `octagon`, `star`, `star-2` and `heart`.

`<.mask>`

```heex
<.mask />
```

#### NextUp

Next up: the card that lists what comes next on the calendar of a person.

`<.next_up>`

```heex
<.next_up items={@items} />
```

#### NoteCard

Note card: one entry of the list of notes (title, date, excerpt, tags and numbers).

`<.note_card>`

```heex
<.note_card title="title" />
```

#### NoteDocument

Note document: the open note of a split view: title, a grid of facts, the text and a checklist.

`<.note_document>`

```heex
<.note_document title="title" />
```

#### Palette

Swatches of the kit palette: the accent scale, warm-neutral base, status signals and chart series.

`<.palette>`

```heex
<.palette />
```

#### PanelCard

Panel card: the card of a column of the record page of a contact ("Informações de contato", "Sobre", "Empresa"), a title and the pairs of label and value,…

`<.panel_card>`

```heex
<.panel_card>
  Texto
</.panel_card>
```

`<.panel_column>`

```heex
<.panel_column id="id">
  Texto
</.panel_column>
```

`<.panel_field>`

```heex
<.panel_field label="label">
  Texto
</.panel_field>
```

#### PhoneInput

A phone number field with a country picker: a button at the left with the ISO code and the calling code (`BR +55`), and the number input.

`<.phone_input>` — Renders the phone input.

```heex
<.phone_input />
```

#### PieChart

Pie chart: slices with rounded corners and a 4px gap, in the single hue of the `ink` (the slices go from solid to a light grey), with a legend that lifts…

`<.pie_chart>`

```heex
<.pie_chart label="label" slices={@slices} />
```

#### PillSelect

A quick filter of chips where the chosen ones take the accent: one choice by default, several with `multiple`.

`<.pill_select>`

```heex
<.pill_select options={@options} />
```

#### PixelChart

Pixel chart: a mosaic of square cells where each column is a stack of two or three series, drawn on the server as plain HTML (no JavaScript, no SVG).

`<.pixel_chart>`

```heex
<.pixel_chart id="id" label="label" series={@series} />
```

#### ProfileCard

Profile card: who or what a record is, in one row: a mark, the name and a line under it (the company of the block "Ficha do contato", an account, a team).

`<.profile_card>`

```heex
<.profile_card name="name" />
```

#### Prose

Typography for rendered text you do not control the markup of: a Markdown body, a task description, an article.

`<.prose>` — The wrapper that styles the HTML inside it (see the module).

```heex
<.prose>
  Texto
</.prose>
```

#### RankList

A ranking of items with a thumb: name, `value · units` and the change in percent with a trend arrow, under a header (title, subtitle and an action such as…

`<.rank_list>`

```heex
<.rank_list rows={@rows} />
```

#### RecordPage

Record page: the sheet of one company or one contact, with its header, a timeline grouped by day or period and the panel of details (the blocks "Ficha da…

`<.record_activity>`

```heex
<.record_activity icon="icon" title="title" />
```

`<.record_card>`

```heex
<.record_card>
  Texto
</.record_card>
```

`<.record_event>`

```heex
<.record_event>
  Texto
</.record_event>
```

`<.record_field>`

```heex
<.record_field label="label">
  Texto
</.record_field>
```

`<.record_fields>`

```heex
<.record_fields>
  Texto
</.record_fields>
```

`<.record_group>`

```heex
<.record_group label="label">
  Texto
</.record_group>
```

`<.record_label>`

```heex
<.record_label>
  Texto
</.record_label>
```

`<.record_page>`

```heex
<.record_page title="title">
  Texto
</.record_page>
```

`<.record_timeline>`

```heex
<.record_timeline>
  Texto
</.record_timeline>
```

`<.record_toggle>`

```heex
<.record_toggle>
  Texto
</.record_toggle>
```

#### ResourcePanel

Resource panel: the card of navigation that sits beside an icon rail (or alone as a sidebar), made of items, children, section labels and a tree of spaces.

`<.resource_panel>`

```heex
<.resource_panel>
  <:item label="label">Texto</:item>
</.resource_panel>
```

#### RingMonth

The month as a ring: one spoke per day (day 1 at the top, clockwise), the outer ring with the share of each series and a hollow circle where the pace says…

`<.ring_month>`

```heex
<.ring_month id="id" />
```

#### SectionHeader

Section header: the title of a block of a page, with its counter, a line of facts and an action.

`<.section_header>`

```heex
<.section_header title="title" />
```

#### SegmentBar

A thin bar split into segments, each as wide as its share of the total and tinted by its tone: how many items of a KPI are out of stock, on order...

`<.segment_bar>`

```heex
<.segment_bar segments={@segments} />
```

#### SettingsForm

Settings form: a settings page in one card, as rows of a label on the left and its control on the right.

`<.settings_form>`

```heex
<.settings_form>
  <:row label="label">Texto</:row>
</.settings_form>
```

#### SplitView

Split view: a list on the left, a divider and the open document on the right (the Notas screen).

`<.split_view>`

```heex
<.split_view>
  <:list>Texto</:list>
  Texto
</.split_view>
```

#### StatusDot

Status dot: the 16px circle that tells where a task is.

`<.status_dot>`

```heex
<.status_dot />
```

#### Sticky

A block that sticks to the top of the page and takes classes while the page is scrolled: a header that gets an edge, a bar that gets a shadow.

`<.sticky>`

```heex
<.sticky id="id">
  Texto
</.sticky>
```

#### TagsInput

A tag input: what is typed becomes a tag on Enter, Tab or a comma (pasting a comma separated list creates several); tags are removed with Backspace or their…

`<.tags_input>`

```heex
<.tags_input />
```

#### TargetSparkline

A sparkline with a goal: the line and its soft fill, a dashed line at the `target` with its label, and the points that miss the target drawn as `warn` dots.

`<.target_sparkline>`

```heex
<.target_sparkline id="id" target={@target} values={@values} />
```

#### TaskTable

Task table, `variant="overview"`: one panel per project, its tasks grouped by label, each group with its own pager.

`<.task_table>`

```heex
<.task_table id="id" title="title" />
```

#### ThemeCards

Theme cards: the "Interface theme" of an appearance page, 190px cards with a thumbnail of the app and the name under it.

`<.theme_cards>`

```heex
<.theme_cards name="name">
  <:option value="value" label="label">Texto</:option>
</.theme_cards>
```

#### TickStrip

One thin stroke per item, coloured by its status: the mini chart of a `kpi_card` that shows how many items are fine (`pos`), low (`warn`) or out (`neg`).

`<.tick_strip>`

```heex
<.tick_strip items={@items} />
```

#### TodoList

To-do list: tasks in colored groups that fold, each with a checkbox and a "+ To do" row.

`<.todo_list>`

```heex
<.todo_list groups={@groups} id="id" />
```

#### TopCard

The cards at the top of a board: `top_card/1`, the frame the other three share, and on it `count_card/1` (a count with the rows that make it up),…

`<.count_card>` — A count with the rows that make it up.

```heex
<.count_card count={@count} id="id" label="label" />
```

`<.split_card>` — A value split in bands.

```heex
<.split_card bands={@bands} id="id" title="title" value={@value} />
```

`<.top_card>` — The frame of the top cards.

```heex
<.top_card id="id" title="title" />
```

`<.total_chart>` — A value and its columns.

```heex
<.total_chart id="id" label="label" value={@value} />
```

#### Vehicle

A vehicle drawn by its type (`vehicle/1`), the truck with its load bays (`vehicle_load/1`) and the card of a vehicle on a trip (`vehicle_card/1`).

`<.vehicle>`

```heex
<.vehicle type="semi" tone="green" width={220} label="Carreta" />
```

`<.vehicle_card>`

```heex
<.vehicle_card title="FT-204" from="Salvador" to="Feira de Santana" type="semi" status="Em rota" live progress={64} />
```

`<.vehicle_load>`

```heex
<.vehicle_load
  id="carga"
  cols={2}
  selected="A1"
  bays={[%{id: "A1", weight: "480 kg", detail: "SSA-FEC"}, %{id: "A2", state: "available"}]}
/>
```

#### ViewSwitcher

The views of a collection (List, Board, Table...) as a segmented control, with an optional "+ View" menu to add one and a menu of saved views.

`<.view_switcher>`

```heex
<.view_switcher id="id" />
```

#### Waitlist

Waitlist: the side panel of the booking calendar, with counted tabs and one card per person.

`<.waitlist>`

```heex
<.waitlist id="id" />
```

#### WorkspaceSwitcher

Workspace switcher: the head of a sidebar card, the black logo of the workspace, its name, the up-down chevron and the avatar of the person.

`<.workspace_switcher>`

```heex
<.workspace_switcher name="name" />
```

<!-- components:end -->

## Vitrine

A vitrine com todos os componentes, exemplos e templates é mantida à parte (com os dados de design, a paridade visual e a
publicação), fora deste repositório. Veja [`CONVENTIONS.md`](https://github.com/devaction-labs/ledger_ui/blob/master/CONVENTIONS.md) para contribuir com componentes e [`MIGRATION.md`](https://github.com/devaction-labs/ledger_ui/blob/master/MIGRATION.md) para as regras de
HEEx + Tailwind. O relatório da migração (paridade de pixels por caso e tema) está em [`MIGRATION_REPORT.md`](https://github.com/devaction-labs/ledger_ui/blob/master/MIGRATION_REPORT.md). Esses arquivos ficam no repositório, não no pacote Hex.

## Templates

A vitrine traz dez telas completas (`/templates`), montadas só com componentes da biblioteca e funcionando de verdade
(cada uma é uma LiveView, em tela cheia; `?theme=dark` escolhe o tema, `?palette=crepusculo` a paleta).
