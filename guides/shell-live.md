# Cromo persistente: um `ShellLive` sticky

O cromo de uma página (menu, paleta de comandos, toaster, sino) costuma ser refeito a cada
navegação, porque mora no `render/1` de cada LiveView. Um LiveView aninhado e sticky monta o cromo
uma vez e o mantém entre as navegações.

Este guia mostra o desenho. O `ShellLive` de exemplo não vem pronto no kit: adapte ao seu app.

## Antes de começar: `live_session`

Um LiveView sticky só sobrevive a navegações **dentro da mesma `live_session`**. A documentação do
LiveView diz: "Redirecting between `live_session`s will always force a full page reload". Se o
roteador tem uma `live_session` por módulo ou plano, quase todo clique no menu troca de sessão: o
resultado é HTTP completo, novo join, e o sticky não sobrevive.

Alternativa: uma `live_session` só, com o requisito de cada rota num `on_mount` que leia
`socket.view` ou o `metadata:` da rota.

```elixir
live_session :app, on_mount: [{MyAppWeb.Plans, :require_plan}] do
  live "/items", ItemsLive, :index, metadata: %{plan: :basic}
  live "/reports", ReportsLive, :index, metadata: %{plan: :pro}
end
```

## 1. O layout raiz renderiza o `ShellLive`

```heex
<%!-- root.html.heex --%>
<body>
  {live_render(@conn, MyAppWeb.ShellLive, id: "shell", sticky: true)}
  {@inner_content}
</body>
```

O `ShellLive` não conhece a rota atual, e não precisa: a marcação do item ativo é do cliente.

## 2. Menu com rota ativa no cliente

`active_link` liga o hook `LedgerUI.ActiveLink`; cada item declara em `match` o caminho (prefixo)
que o torna ativo. O hook escuta `phx:page-loading-stop` e `popstate`, compara `location.pathname`
com `data-lu-match` (o prefixo mais longo vence, em fronteira de segmento) e aplica
`aria-current="page"` e as classes de ativo. O menu não recebe nada do servidor na troca de rota.

```heex
<.sidebar_nav id="menu" active_link>
  <.sidebar_nav_link navigate={~p"/items"} match="/items">Itens</.sidebar_nav_link>
  <.sidebar_nav_link navigate={~p"/reports"} match="/reports">Relatórios</.sidebar_nav_link>
</.sidebar_nav>
```

Também aceitam `match`: `rail_link`, `main_sidebar` (`active_link` no contêiner e `match` em cada
`<:item>`), `navbar_links` e `navbar_tabs` (`match:` em cada item). Dentro de um `framed_sidebar`,
embrulhe os links num `sidebar_nav` com `active_link`. Sem `match`, nada muda.

## 3. Paleta de comandos leve

Num cromo persistente a paleta fica na página o tempo todo. `defer_items` não renderiza as linhas no
servidor: manda um JSON compacto e o hook monta as linhas na primeira abertura.

```heex
<.command_palette id="palette" items={@pages} defer_items />
```

## 4. Toaster e flash de outros LiveViews

O `ShellLive` é outro processo: o `put_flash` de uma página não chega nele. Faça as páginas
publicarem por PubSub e o `ShellLive` mostrar o toast.

```elixir
defmodule MyAppWeb.ShellLive do
  use MyAppWeb, :live_view
  import LedgerUI.Components.Toast, only: [send_toast: 3]

  def mount(_params, session, socket) do
    user_id = session["user_id"]

    if connected?(socket) do
      Phoenix.PubSub.subscribe(MyApp.PubSub, "user:#{user_id}")
    end

    {:ok, assign(socket, user_id: user_id, notifications: MyApp.Inbox.recent(user_id)),
     layout: false}
  end

  def handle_info({:toast, message, opts}, socket),
    do: {:noreply, send_toast(socket, message, opts)}

  def handle_info({:notification, n}, socket),
    do: {:noreply, update(socket, :notifications, &[n | &1])}

  def render(assigns) do
    ~H"""
    <.sidebar_nav id="menu" active_link>...</.sidebar_nav>
    <.command_palette id="palette" items={MyAppWeb.Nav.pages()} defer_items />
    <.notification_center id="bell" items={@notifications} on_read="read" on_read_all="read_all" />
    <.toaster />
    """
  end
end
```

Em qualquer LiveView da aplicação:

```elixir
Phoenix.PubSub.broadcast(MyApp.PubSub, "user:#{user.id}", {:toast, "Salvo", color: "success"})
```

## 5. Sino com contador por PubSub

O `notification_center` mostra o contador pelo número de itens não lidos. Quem produz a
notificação publica `{:notification, n}` no tópico do usuário; o `ShellLive` a põe no topo da lista
e o sino se atualiza sem recarregar nada. Marcar como lido é do servidor: `on_read` e `on_read_all`
chegam ao `ShellLive`, que troca `read` nos itens. Para listas longas, `items` também aceita um
stream.

## 6. Navegação otimista, transição de página e reconexão silenciosa

Tudo abaixo vem com `import {Hooks, DOM} from "ledger_ui"` (o `ledger_ui/base.js` é carregado junto).

**Marca otimista e progresso (`LedgerUI.ActiveLink`).** No `pointerdown` (ou no clique, pelo
teclado) sobre um link do LiveView dentro de um menu com `active_link`, o item recebe na hora
`data-state="on"`, `aria-current="page"` e as classes de ativo, e fica assim até a navegação
terminar (um patch do menu não desfaz). A marca volta para o item da URL se o ponteiro for solto
fora do link, se o LiveView avisar erro, se chegar um `lu:revert` ou depois de 8 s sem resposta
(o hook dispara `lu:revert` no item, com `detail: {reason: "timeout", href}`: é onde o app mostra
um aviso). Uma navegação com mais de 150 ms ganha uma linha de 2px no topo do
`[data-part=shell-main]` (`[data-part=shell-progress]`), que completa e some no fim.

**`lu:revert`: desfazer um estado otimista.** O mesmo contrato vale para ações locais: aplique no
DOM, confirme no servidor e, se falhar, peça o desfazer.

```heex
<.button id={"pin-#{@id}"}
  phx-click={JS.toggle_attribute({"data-pinned", "true", "false"}) |> JS.push("pin", value: %{id: @id})}
  data-lu-revert={JS.toggle_attribute({"data-pinned", "true", "false"})}>Fixar</.button>
```

```elixir
# no handle_event, em caso de erro
{:noreply, push_event(socket, "lu:revert", %{id: "pin-" <> id})}
```

O cliente dispara o evento `lu:revert` (borbulha, cancelável, payload em `detail`) no elemento do
`id` e, se ninguém chamar `preventDefault()`, roda o comando do `data-lu-revert`. Sem `id` o evento
sai no `window` e vale para todos os estados pendentes; uma queda de conexão dispara esse global
com `detail.reason = "error"`. Um hook que guarda estado otimista escuta `lu:revert` no `window` e
desfaz quando o alvo é o `window` ou um elemento seu.

**Transição de página (View Transitions).** Opt-in com `<html data-lu-transitions>`. Numa navegação
(`navigate` ou `patch`) o painel `[data-part=shell-main]` esmaece (120 ms) e o novo sobe 8px e
assenta (220 ms); a aba ativa das `folder_tabs` desliza até a nova posição; o cromo não pisca. Passe
`dom: DOM` ao `LiveSocket`: a transição abre só quando a resposta chega e a página segue viva
enquanto o servidor trabalha.

```js
new LiveSocket("/live", Socket, {hooks: Hooks, dom: DOM, params: {_csrf_token: csrfToken}})
```

Sem `dom: DOM` a transição abre no `phx:page-loading-start` e o navegador segura o quadro antigo
até o `phx:page-loading-stop` (ou 2 s). Nada é animado com `prefers-reduced-motion: reduce` nem em
navegador sem a API. Os nomes `lu-main` e `lu-tab` têm de ser únicos na página: um `shell-main` e
um grupo de abas com aba ativa. O `lu-tab` vem do próprio `folder_tabs` (classe na aba ativa); com
dois grupos visíveis ao mesmo tempo, passe `view_transition={false}` num deles.

**Reconexão silenciosa.** `<.connection_banner />` dentro da LiveView (é o padrão; o toast
imediato de antes é `variant="toast"`). O cliente
espera 3 s depois da queda antes de escrever `data-lu-offline="re"` no `<html>` (a faixa mostra
"Reconectando…"); quando o servidor volta, `data-lu-offline="on"` ("Conectado") por 1,5 s e o
atributo some. Uma queda curta não mostra nada. Deixe sem estilo as classes `.phx-error` e
`.phx-client-error` do LiveView se não quiser a página escurecida.

## 7. Prefetch no hover do menu

A prévia do item já abre no hover; o mesmo pouso pode aquecer o destino. Com `prefetch`, o hook
`LedgerUI.RailPreview` manda o evento `"lu:prefetch"` depois de 80 ms de hover (ou de foco pelo
teclado) num item com destino. O kit não guarda nada: quem decide o que aquecer é o app.

```heex
<.rail id="rail" current={@current_path} prefetch>
  <:item path={~p"/contatos"} icon="users" label="Contatos" />
</.rail>
```

No `sidebar format="aurora"` (e em qualquer menu que use o hook), ponha `data-lu-prefetch` no
próprio componente ou num elemento que o contém: o hook procura o atributo nos ancestrais.

### O que o cliente manda

- O evento vai para o LiveView que renderiza o menu (o `ShellLive`), com `%{"to" => to}`. `to` é o
  `href` do item como está no HTML: caminho e query do próprio site (`"/contatos?aba=ativos"`).
- Uma vez por destino e por hover: sair antes dos 80 ms cancela, e nada é reenviado enquanto o
  ponteiro continua no mesmo item. Voltar ao item depois de sair manda de novo.
- Não manda para a página atual (`aria-current="page"`), item desabilitado, link para outro site,
  `target="_blank"` nem `download`; nem com `navigator.connection.saveData` ligado ou com o socket
  desconectado.
- Sem `prefetch` (o padrão) o hook não manda nada. Ligue só depois de escrever o `handle_event`:
  um evento sem tratador derruba o LiveView.

### O contrato do `handle_event`

```elixir
def handle_event("lu:prefetch", %{"to" => to}, socket) do
  MyApp.Prefetch.warm(to, socket.assigns.current_user)
  {:noreply, socket}
end
```

`MyApp.Prefetch.warm/2` é do app. Um desenho que funciona: casar `to` com as rotas conhecidas, rodar
numa `Task` supervisionada a mesma consulta que o `mount/3` da página faz e guardar o resultado num
cache com validade curta (ETS ou Cachex, uns 30 s), com o usuário (ou o tenant) na chave. O `mount/3`
da página lê do cache primeiro e, se achar, entrega o `assign_async` já resolvido
(`Phoenix.LiveView.AsyncResult.ok/1`); se não achar, carrega como sempre.

O que o tratador pode fazer:

- aquecer um cache de leitura do destino (a consulta do `mount/3`, contadores, a primeira página
  de uma lista);
- ignorar o pedido: destino desconhecido, cache ainda quente, servidor ocupado. O prefetch é uma
  dica; a página tem de abrir igual sem ele.

O que ele não deve fazer:

- navegar (`push_navigate`, `push_patch`, `redirect`) ou mudar o que o shell mostra: o usuário só
  pousou o ponteiro;
- efeito colateral: gravar, marcar como lido, registrar visita, enviar e-mail, publicar no PubSub;
- confiar em `to`: ele vem do navegador. Valide contra as rotas do app (um `case` com os caminhos
  conhecidos ou `Phoenix.Router.route_info/4`) e aplique a mesma autorização do `mount/3` da página
  de destino, senão o cache guarda dados que o usuário não poderia ver;
- bloquear o `ShellLive`: consulta lenta vai para uma `Task`, não para dentro do `handle_event`;
- responder (`{:reply, ...}`): o hook não espera resposta.

Passar o ponteiro pelo menu gera um evento por item em que ele pousa 80 ms. Se o aquecimento for
caro, o próprio cache resolve: destino já quente não consulta de novo.

## Limites

- Navegar entre `live_session`s diferentes remonta o shell.
- O hook marca o item ativo só no cliente. Uma tela que precisa saber a rota no servidor usa
  `handle_params` na própria página.
