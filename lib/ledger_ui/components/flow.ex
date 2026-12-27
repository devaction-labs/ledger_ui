defmodule LedgerUI.Components.Flow do
  @moduledoc """
  Workflow editor: steps on a dotted board joined by connections that carry the condition of each
  branch, a toolbar at the bottom and the configuration panel of a step on the right.

      <.flow id="triage" edges={@edges} on_add="add_node" on_move="move_node" aria-label="Triage" class="h-[640px]">
        <:node id="in" kind="Trigger" kind_icon="mail" icon="mail" title="Invoice received">
          <.flow_section label="Event">An invoice arrives at the inbox.</.flow_section>
        </:node>
        <:node id="gate" kind="Approval" icon="shield" title="Approval" selected />
        <:toolbar><.button color="primary" size="md">Add node</.button></:toolbar>
        <:panel label="Approval">
          <.flow_panel_head icon="shield" title="Approval" on_close="close_panel" />
          <.flow_panel_body>…fields…</.flow_panel_body>
        </:panel>
      </.flow>

  ## Layout

  The server lays the steps out (no measuring): `edges` is a list of maps with `from` and `to`
  (node ids) and optionally `label` and `status` (`"done"` green, `"error"` red; an edge into the
  `selected` node takes the accent). A node's row is its depth along the edges, a parent is centred
  over its children, and every connection is an SVG path drawn in the gap above its target with the
  `label` on it. Without `edges` the nodes are a free grid, four to a row. Rows are
  #{200}px tall plus a gap, so keep a step's card about that size; the `LedgerUI.Flow` hook redraws
  the connections from the real node boxes.

  ## Dragging

  With `on_move` the nodes can be dragged on the board (pointer events); a drop pushes
  `%{"id" => id, "x" => x, "y" => y}` (to `target` when given). Keep the positions on the server
  and pass them back as the `x`/`y` of the `:node`; the connections follow while dragging.

  Events: `on_add` (the + button under nodes with no outgoing edge, `phx-value-id` of the node),
  `on_move` (a node was dragged).

  ## The editor board (`variant="compact"`)

  The board of the automation editor: 228px cards (kind line with an icon box, title, two lines of text,
  metrics), tight rows (16px between rows, 48px under a branch, 52px under a labelled connection), connections
  drawn as curves with a pill label on them, no frame around the board, a `zoom` control at the bottom left
  and the `:panel` slot rendered as it is, so it takes a `flow_inspector/1`. A card's `status` is `done` (a
  check), `waiting` or `error` (a coloured ring and a badge with its `status_label`), `running` or `skipped`.
  `:stage` places extra content in stage pixels, `:overlay` over the board.

  `node_width` and `node_top` size the cards and the space above the first row (the empty flow of the boards uses
  `node_width={260} node_top={64}`). With `on_add`, `add_style="dashed"` draws the `+` of each leaf as a dashed
  round button 40px under the card, joined to it by a 1px line, instead of the solid button stuck to the card.

      <.flow id="auto" variant="compact" zoom edges={@edges}>
        <:node id="t" kind="Trigger" icon="zap" tone="info" title="New request" status="done"
               metrics={[%{label: "runs", value: "21/wk"}]}>
          A customer opens a request in the portal.
        </:node>
        <:panel label="Step"><.flow_inspector kicker="Agent" title="Understand">fields</.flow_inspector></:panel>
      </.flow>

  ## Branching in the browser

  With `steps` (the kinds of step a person may add) every card gets a `+` at its bottom, right and
  left edges. A click opens the menu "Add step"; the chosen kind becomes a new card next to that
  edge, joined by a connection. A kind with `branches` (a condition) also opens one empty
  "Caminho ..." card per branch, each with its labelled connection; a click on an empty card opens
  the menu to fill it. Cards are dragged without a round trip, a click selects one and `Delete`
  removes it. Everything happens in the `LedgerUI.Flow` hook from `<template>`s rendered here
  (so the classes come from this module); `on_branch` is pushed with
  `%{"id" => new, "kind" => kind, "from" => id, "side" => "b" | "r" | "l"}` when set.

      <.flow id="auto" steps={[
        %{key: "acao", label: "Ação", title: "Atualizar pedido", sub: "Ação · ERP", icon: "zap", tone: "acc"},
        %{key: "cond", label: "Condição", title: "Valor acima de R$ 1.000?", sub: "Condição", icon: "filter", tone: "warn",
          branches: [%{label: "Sim", tone: "pos"}, %{label: "Não", tone: "neg"}]}
      ]}>
        <:node id="a" title="Pagamento falhou" icon="zap" />
      </.flow>
  """
  use LedgerUI.Component

  @ledger_ui_event_guard true

  alias LedgerUI.Components.Badge
  alias LedgerUI.Components.Button

  @pad 40
  @gap_x 48
  @node_h 200
  @gap_y 72
  @gap_y_branch 104
  @radius 16
  @dashed_extra 56

  @dims %{
    "default" => %{
      pad_x: @pad,
      pad_y: @pad,
      pad_b: @pad + 24,
      gap_x: @gap_x,
      node_h: @node_h,
      gap_y: @gap_y,
      gap_y_branch: @gap_y_branch,
      gap_y_label: @gap_y_branch,
      curve: :elbow
    },
    "compact" => %{
      pad_x: 16,
      pad_y: 24,
      pad_b: 16,
      gap_x: 11,
      node_h: 136,
      gap_y: 16,
      gap_y_branch: 48,
      gap_y_label: 52,
      curve: :bezier
    }
  }

  # ---------------------------------------------------------------------------
  # Layout (pure)
  # ---------------------------------------------------------------------------

  @doc """
  Lays `node_ids` out along `edges`.

  Returns `%{positions: %{id => {x, y}}, width: w, height: h, edges: [...]}` where every edge has
  its SVG path `d`, the `label` position `{lx, ly}`, `status`, `from` and `to`.
  """
  @spec layout([String.t()], [map()], keyword()) :: map()
  def layout(node_ids, edges, opts \\ []) do
    variant = to_string(Keyword.get(opts, :variant, "default"))
    dims = Map.fetch!(@dims, variant)
    dims = Map.put(dims, :pad_y, Keyword.get(opts, :top) || dims.pad_y)
    width = Keyword.get(opts, :node_width, node_width(variant))
    overrides = Keyword.get(opts, :positions, %{})
    selected = Keyword.get(opts, :selected)

    edges =
      edges |> Enum.map(&norm_edge/1) |> Enum.filter(&(&1.from in node_ids and &1.to in node_ids))

    base =
      if edges == [],
        do: grid(node_ids, width, dims),
        else: tree(node_ids, edges, width, dims)

    positions = Map.merge(base.positions, overrides)

    {w, h} =
      positions
      |> Map.values()
      |> Enum.reduce({0, 0}, fn {x, y}, {mw, mh} ->
        {max(mw, x + width), max(mh, y + dims.node_h)}
      end)

    %{
      positions: positions,
      width: w + dims.pad_x,
      height: h + dims.pad_b,
      edges: Enum.map(edges, &edge_path(&1, positions, width, selected, dims))
    }
  end

  defp node_width("compact"), do: 228
  defp node_width(_), do: 300

  defp norm_edge(e) do
    %{
      from: to_string(e[:from] || e["from"]),
      to: to_string(e[:to] || e["to"]),
      label: e[:label] || e["label"],
      status: e[:status] || e["status"]
    }
  end

  defp grid(ids, width, dims) do
    positions =
      ids
      |> Enum.with_index()
      |> Map.new(fn {id, i} ->
        {id,
         {dims.pad_x + rem(i, 4) * (width + dims.gap_x),
          dims.pad_y + div(i, 4) * (dims.node_h + dims.gap_y)}}
      end)

    %{positions: positions}
  end

  defp tree(ids, edges, width, dims) do
    depth = depths(ids, edges)
    parents = Enum.group_by(edges, & &1.to, & &1.from)
    # A node hangs under its first parent that sits one row above.
    primary =
      Map.new(ids, fn id ->
        parent = Enum.find(Map.get(parents, id, []), &(depth[&1] == depth[id] - 1))
        {id, parent}
      end)

    children =
      Enum.group_by(Enum.filter(ids, &primary[&1]), &primary[&1])

    roots = Enum.filter(ids, &(primary[&1] == nil))

    {units, _next} =
      Enum.reduce(roots, {%{}, 0}, fn root, {acc, next} -> place(root, children, acc, next) end)

    gaps = row_gaps(edges, depth, dims)
    rows = depth |> Map.values() |> Enum.max(fn -> 0 end)

    ys =
      Enum.reduce(0..rows, %{}, fn r, acc ->
        y =
          if r == 0, do: dims.pad_y, else: acc[r - 1] + dims.node_h + Map.get(gaps, r, dims.gap_y)

        Map.put(acc, r, y)
      end)

    positions =
      Map.new(ids, fn id ->
        {id, {round(dims.pad_x + units[id] * (width + dims.gap_x)), ys[depth[id]]}}
      end)

    %{positions: positions}
  end

  # Longest path from a root; the relaxation is bounded so a cycle cannot loop forever.
  defp depths(ids, edges) do
    start = Map.new(ids, &{&1, 0})

    Enum.reduce_while(1..max(length(ids), 1), start, fn _, acc ->
      next =
        Enum.reduce(edges, acc, fn %{from: f, to: t}, m ->
          if m[t] < m[f] + 1 and m[f] + 1 < length(ids), do: Map.put(m, t, m[f] + 1), else: m
        end)

      if next == acc, do: {:halt, acc}, else: {:cont, next}
    end)
  end

  defp place(id, children, acc, next) do
    case Map.get(children, id, []) do
      [] ->
        {Map.put(acc, id, next), next + 1}

      kids ->
        {acc, next} =
          Enum.reduce(kids, {acc, next}, fn k, {a, n} -> place(k, children, a, n) end)

        mid = (acc[List.first(kids)] + acc[List.last(kids)]) / 2
        {Map.put(acc, id, mid), next}
    end
  end

  # A gap with a branch or a label is taller than a plain one.
  defp row_gaps(edges, depth, dims) do
    branches =
      edges
      |> Enum.group_by(& &1.from)
      |> Enum.filter(fn {_, es} -> length(es) > 1 end)
      |> Map.new()

    edges
    |> Enum.filter(fn e -> e.label || Map.has_key?(branches, e.from) end)
    |> Map.new(fn e ->
      gap = if Map.has_key?(branches, e.from), do: dims.gap_y_branch, else: dims.gap_y_label
      {depth[e.to], gap}
    end)
  end

  defp edge_path(e, positions, width, selected, dims) do
    {fx, fy} = positions[e.from]
    {tx, ty} = positions[e.to]
    sx = fx + div(width, 2)
    ex = tx + div(width, 2)
    sy = fy + dims.node_h
    gap = if e.label, do: dims.gap_y_label, else: dims.gap_y
    # An edge that skips rows is drawn in the gap above its target.
    sy = if ty - sy > gap + 8, do: ty - gap, else: sy
    mid = sy + div(max(ty - sy, 2), 2)

    %{
      from: e.from,
      to: e.to,
      d: curve(dims.curve, sx, sy, ex, ty, mid),
      label: e.label,
      lx: div(sx + ex, 2),
      ly: mid,
      status: status(e, selected, dims.curve)
    }
  end

  defp curve(:elbow, sx, sy, ex, ey, mid), do: path(sx, sy, ex, ey, mid)

  defp curve(:bezier, sx, sy, ex, ey, mid),
    do: "M#{sx} #{sy} C#{sx} #{mid} #{ex} #{mid} #{ex} #{ey}"

  defp status(%{status: s}, _, _) when s in ["done", "error", :done, :error], do: to_string(s)
  defp status(%{to: id}, id, :elbow), do: "selected"
  defp status(_, _, _), do: nil

  @doc false
  def path(sx, sy, ex, ey, mid) do
    dx = ex - sx

    if dx == 0 do
      "M#{sx} #{sy} V#{ey}"
    else
      r = Enum.min([@radius, div(abs(dx), 2), max(mid - sy, 0), max(ey - mid, 0)])
      dir = if dx > 0, do: 1, else: -1

      "M#{sx} #{sy} V#{mid - r} Q#{sx} #{mid} #{sx + dir * r} #{mid} H#{ex - dir * r} " <>
        "Q#{ex} #{mid} #{ex} #{mid + r} V#{ey}"
    end
  end

  @stroke %{
    "done" => "var(--lu-pos)",
    "error" => "var(--lu-neg)",
    "selected" => "var(--lu-accent-500)",
    nil => "var(--lu-line-strong)"
  }

  @status_dot %{
    "running" => "text-info",
    "done" => "text-pos",
    "waiting" => "text-warn",
    "error" => "text-neg",
    "skipped" => "text-muted"
  }

  # ---------------------------------------------------------------------------
  # flow
  # ---------------------------------------------------------------------------

  attr :id, :string, required: true
  attr :edges, :list, default: []
  attr :on_add, :any, default: nil

  attr :steps, :list,
    default: [],
    doc:
      "Kinds of step the `+` handles add in the browser: maps with `:key`, `:label`, `:title`, `:sub`, `:icon`, `:tone` (`acc`, `pos`, `neg`, `warn`, `info`, `lime`) and optionally `:branches` (`[%{label: \"Sim\", tone: \"pos\"}]`)."

  attr :on_branch, :string,
    default: nil,
    doc: "Event pushed after a step is added in the browser (`id`, `kind`, `from`, `side`)."

  attr :menu_label, :string, default: nil
  attr :ghost_label, :string, default: nil
  attr :branch_label, :string, default: nil

  attr :on_move, :string,
    default: nil,
    doc: "Event pushed when a node is dragged (`id`, `x`, `y`)."

  attr :target, :any, default: nil, doc: "`phx-target` of `on_move`."
  attr :add_label, :string, default: nil

  attr :node_width, :integer,
    default: nil,
    doc: "Width of a step card in pixels (default 300; 228 with `variant=\"compact\"`)."

  attr :node_top, :integer,
    default: nil,
    doc:
      "Space above the first row in pixels (default 40; 24 with `variant=\"compact\"`). The boards of the editor use 24 and the empty flow 64."

  attr :add_style, :string,
    default: "solid",
    values: ~w(solid dashed),
    doc:
      "How `on_add` draws the `+` of a leaf in `variant=\"compact\"`: `solid` is the button stuck to the card; `dashed` is the dashed round `+` 40px below the card, joined to it by a 1px line (the editor boards)."

  attr :variant, :string,
    default: "default",
    values: ~w(default compact),
    doc:
      "`compact` is the board of the automation editor: 228px cards with a kind line, title, two lines of text and metrics, tight rows joined by curves with pill labels, no frame around the board, and the panel slot rendered as it is (see `flow_inspector/1`)."

  attr :zoom, :boolean,
    default: false,
    doc:
      "A zoom control at the bottom left of the board (out, the percentage, in, fit); the `LedgerUI.Flow` hook scales the stage between 50% and 200%."

  attr :zoom_out_label, :string, default: nil
  attr :zoom_in_label, :string, default: nil
  attr :fit_label, :string, default: nil
  attr :class, :any, default: nil
  attr :rest, :global

  slot :stage, doc: "Extra content placed inside the stage (absolute, in stage pixels)."

  slot :overlay,
    doc: "Extra content placed over the board, outside the scrolling stage (menus, empty hints)."

  slot :actions, doc: "Buttons beside the selected node; the node id is the slot argument."

  slot :hint do
    attr :title, :string
    attr :left, :integer
    attr :top, :integer
    attr :width, :integer
    attr :class, :string
  end

  slot :node, required: true do
    attr :id, :string, required: true
    attr :title, :string
    attr :icon, :string
    attr :kind, :string
    attr :kind_icon, :string

    attr :tone, :string,
      doc: "Colour of the icon box in `compact` (`info`, `violet`, `acc`, `warn`, ...)."

    attr :status, :string

    attr :status_label, :string,
      doc: "Text of the badge on a `waiting` or `error` card (compact)."

    attr :selected, :boolean
    attr :class, :string
    attr :metrics, :list
    attr :x, :integer
    attr :y, :integer
  end

  slot :panel do
    attr :label, :string
  end

  slot :toolbar

  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  def flow(assigns) do
    changed0 = assigns.__changed__

    assigns =
      I18n.texts(assigns,
        menu_label: "flow.add_step",
        ghost_label: "flow.choose",
        branch_label: "flow.path",
        add_label: "flow.add_after",
        zoom_out_label: "flow.zoom_out",
        zoom_in_label: "flow.zoom_in",
        fit_label: "flow.fit"
      )

    compact? = assigns.variant == "compact"
    node_width = assigns.node_width || if(compact?, do: 228, else: 300)

    ids = Enum.map(assigns.node, &to_string(&1.id))

    selected =
      Enum.find_value(assigns.node, fn n -> if n[:selected], do: to_string(n.id) end)

    overrides =
      for n <- assigns.node, is_integer(n[:x]) and is_integer(n[:y]), into: %{} do
        {to_string(n.id), {n.x, n.y}}
      end

    lay =
      layout(ids, assigns.edges,
        variant: assigns.variant,
        node_width: node_width,
        top: assigns.node_top,
        positions: overrides,
        selected: selected
      )

    dashed? = compact? and assigns.add_style == "dashed" and assigns.on_add != nil
    lay = if dashed?, do: Map.update!(lay, :height, &(&1 + @dashed_extra)), else: lay

    sources = MapSet.new(lay.edges, & &1.from)

    items =
      Enum.map(assigns.node, fn n ->
        id = to_string(n.id)
        {x, y} = lay.positions[id]
        %{slot: n, id: id, x: x, y: y, leaf?: not MapSet.member?(sources, id)}
      end)

    assigns =
      assigns
      |> assign(:lay, lay)
      |> assign(:items, items)
      |> assign(:stroke, @stroke)
      |> assign(:dots, @status_dot)
      |> assign(:node_h, @node_h)
      |> assign(:compact?, compact?)
      |> assign(:dashed?, dashed?)
      |> assign(:node_w, node_width)
      |> assign(:movable?, assigns.on_move != nil or assigns.steps != [])
      |> assign(:branch?, assigns.steps != [])
      |> assign(:attrs, flow_attrs(assigns))

    # `lay` and `items` are the graph: they are sent every time. The rest hangs from the attrs.
    assigns =
      settle(assigns, changed0,
        stroke: [],
        dots: [],
        node_h: [],
        compact?: [:variant],
        dashed?: [:variant, :add_style, :on_add],
        node_w: [:node_width, :variant],
        movable?: [:on_move, :steps],
        branch?: [:steps],
        attrs: [
          :rest,
          :steps,
          :branch_label,
          :on_branch,
          :on_move,
          :target,
          :node_width,
          :variant
        ]
      )

    ~H"""
    <div
      id={@id}
      data-part="flow"
      class={[root_class(@compact?), @class]}
      phx-hook="LedgerUI.Flow"
      {@attrs}
    >
      <div data-part="flow-board" class="relative min-w-0 flex-1">
        <div
          data-part="flow-scroll"
          data-flow-scroll
          class="absolute inset-0 overflow-auto bg-[radial-gradient(var(--lu-line-strong)_1px,transparent_1px)] bg-[size:18px_18px]"
        >
          <div
            data-part="flow-stage"
            data-flow-stage
            class={stage_class(@compact?)}
            style={"width:#{@lay.width}px;height:#{@lay.height}px"}
          >
            <svg
              aria-hidden="true"
              class="pointer-events-none absolute inset-0 size-full overflow-visible"
            >
              <path
                :for={e <- @lay.edges}
                data-edge
                data-from={e.from}
                data-to={e.to}
                d={e.d}
                fill="none"
                stroke={@stroke[e.status]}
                stroke-width="1.5"
              />
            </svg>
            <span
              :for={e <- @lay.edges}
              :if={e.label && @compact?}
              data-part="flow-edge-label"
              data-edge-label
              data-from={e.from}
              data-to={e.to}
              class="absolute -translate-x-1/2 -translate-y-1/2 rounded-full border border-line bg-panel px-2 py-0.5 text-[11.5px] text-ink-2"
              style={"left:#{e.lx}px;top:#{e.ly}px"}
            >
              {e.label}
            </span>
            <Badge.badge
              :for={e <- @lay.edges}
              :if={e.label && !@compact?}
              canvas
              data-edge-label
              data-from={e.from}
              data-to={e.to}
              class="absolute -translate-x-1/2 -translate-y-1/2"
              style={"left:#{e.lx}px;top:#{e.ly}px"}
            >
              {e.label}
            </Badge.badge>
            <div
              :for={h <- @hint}
              data-part="flow-hint"
              class={[
                "absolute rounded-[12px] border border-dashed border-line-strong bg-panel px-3.5 py-3 text-[13px]",
                h[:class]
              ]}
              style={"left:#{h[:left] || 372}px;top:#{h[:top] || 92}px;width:#{h[:width] || 240}px"}
            >
              <b :if={h[:title]} data-part="flow-hint-title" class="mb-0.5 block">{h[:title]}</b>
              {render_slot(h)}
            </div>
            <.compact_node
              :for={n <- @items}
              :if={@compact?}
              n={n}
              width={@node_w}
              movable?={@movable?}
              branch?={@branch?}
              dashed?={@dashed?}
              actions={@actions}
              on_add={@on_add}
              add_label={@add_label}
              menu_label={@menu_label}
            />
            {render_slot(@stage)}
            <div
              :for={n <- @items}
              :if={!@compact?}
              data-node={n.id}
              data-x={n.x}
              data-y={n.y}
              data-part="flow-node"
              data-selected={n.slot[:selected] && ""}
              class={node_classes(n, @movable?, @branch?)}
              style={"left:#{n.x}px;top:#{n.y}px;width:#{@node_w}px;min-height:#{@node_h - 80}px"}
            >
              <div
                data-part="flow-node-kind"
                class="flex items-center gap-1.5 border-b border-line px-3 py-1.5 text-[11px] tracking-[.06em] text-muted uppercase"
              >
                <.icon :if={n.slot[:kind_icon]} name={n.slot[:kind_icon]} size="sm" />
                <span>{n.slot[:kind]}</span>
                <span
                  :if={n.slot[:status]}
                  data-part="flow-node-status"
                  data-status={n.slot[:status]}
                  class={[
                    "ml-auto inline-block size-[7px] flex-none rounded-full bg-current",
                    @dots[n.slot[:status]]
                  ]}
                ></span>
              </div>
              <div data-part="flow-node-head" class="flex items-center gap-2.5 px-3 pt-2.5">
                <.icon :if={n.slot[:icon]} name={n.slot[:icon]} boxed />
                <b data-part="flow-node-title" class="min-w-0">{n.slot[:title]}</b>
              </div>
              <div data-part="flow-node-body" class="flex flex-col gap-2 px-3 pb-3">
                {if n.slot[:inner_block], do: render_slot(n.slot)}
              </div>
              <div
                :if={n.slot[:metrics] not in [nil, []]}
                data-part="flow-node-metrics"
                class="flex gap-3.5 border-t border-line px-3 py-2 text-xs text-muted"
              >
                <span :for={m <- n.slot[:metrics]}>
                  {metric_label(m)}
                  <a :if={metric(m, :href)} href={metric(m, :href)}><b>{metric(m, :value)}</b></a>
                  <b :if={!metric(m, :href)}>{metric(m, :value)}</b>
                </span>
              </div>
              <div
                :if={n.slot[:selected] && @actions != []}
                data-part="flow-node-actions"
                data-node-actions
                class="absolute top-0 left-full ml-2 flex flex-col gap-1.5"
              >
                {render_slot(@actions, n.id)}
              </div>
              <.handles :if={@branch?} label={@menu_label} />
              <Button.button
                :if={@on_add && n.leaf?}
                canvas
                size="sm"
                icon
                aria-label={@add_label}
                phx-click={@on_add}
                phx-value-id={n.id}
                class="absolute bottom-[-16px] left-1/2 -translate-x-1/2"
              >
                <.icon name="plus" />
              </Button.button>
            </div>
          </div>
        </div>
        <.branching
          :if={@branch?}
          steps={@steps}
          menu_label={@menu_label}
          ghost_label={@ghost_label}
          branch_label={@branch_label}
        />
        {render_slot(@overlay)}
        <div
          :if={@zoom}
          data-part="flow-zoom"
          class="absolute bottom-4 left-4 flex items-center gap-1 rounded-[12px] border border-line bg-panel p-1 shadow-xs"
        >
          <Button.button
            canvas
            appearance="ghost"
            size="sm"
            icon
            data-flow-zoom="out"
            aria-label={@zoom_out_label}
          >
            <.icon name="minus" />
          </Button.button>
          <span data-flow-zoom-value class="px-1 font-mono text-[12px] text-muted">100%</span>
          <Button.button
            canvas
            appearance="ghost"
            size="sm"
            icon
            data-flow-zoom="in"
            aria-label={@zoom_in_label}
          >
            <.icon name="plus" />
          </Button.button>
          <Button.button
            canvas
            appearance="ghost"
            size="sm"
            icon
            data-flow-zoom="fit"
            aria-label={@fit_label}
          >
            <.icon name="maximize" />
          </Button.button>
        </div>
        <div
          :if={@toolbar != []}
          data-part="flow-toolbar"
          class="absolute bottom-4 left-1/2 flex -translate-x-1/2 gap-2 rounded-lg border border-line bg-panel p-2 shadow-md"
        >
          {render_slot(@toolbar)}
        </div>
      </div>
      {if @compact?, do: render_slot(@panel)}
      <aside
        :for={p <- @panel}
        :if={!@compact?}
        data-part="flow-panel"
        aria-label={p[:label]}
        class="flex w-[380px] flex-none flex-col border-l border-line bg-panel"
      >
        {render_slot(p)}
      </aside>
    </div>
    """
  end

  defp root_class(true), do: "flex min-h-[720px] overflow-hidden [&_.sp]:flex-1"

  defp root_class(false),
    do: "flex min-h-[420px] overflow-hidden rounded-xl border border-line bg-tray [&_.sp]:flex-1"

  defp stage_class(true), do: "relative mx-auto min-h-full"
  defp stage_class(false), do: "relative min-h-full min-w-full"

  attr :n, :map, required: true
  attr :width, :integer, required: true
  attr :movable?, :boolean, required: true
  attr :branch?, :boolean, required: true
  attr :dashed?, :boolean, default: false
  attr :actions, :list, required: true
  attr :on_add, :any, default: nil
  attr :add_label, :string, default: nil
  attr :menu_label, :string, default: nil

  # The card of `variant="compact"`: kind line (icon, kind, state), title, two lines of text, metrics.
  defp compact_node(assigns) do
    ~H"""
    <div
      data-node={@n.id}
      data-x={@n.x}
      data-y={@n.y}
      data-part="flow-node"
      data-selected={@n.slot[:selected] && ""}
      data-status={@n.slot[:status]}
      class={compact_classes(@n, @movable?, @branch?)}
      style={"left:#{@n.x}px;top:#{@n.y}px;width:#{@width}px"}
    >
      <div data-part="flow-node-kind" class="flex items-center gap-2">
        <.icon
          :if={@n.slot[:icon]}
          name={@n.slot[:icon]}
          boxed
          box_size="24"
          box_radius="md"
          box_icon="18"
          tone={@n.slot[:tone] || "neutral"}
        />
        <span class="font-mono text-[10.5px] font-semibold tracking-[.08em] text-muted uppercase">
          {@n.slot[:kind]}
        </span>
        <span class="ml-auto flex items-center gap-1.5">
          <span
            :if={@n.slot[:status] == "done"}
            data-part="flow-node-status"
            data-status="done"
            class="text-pos [&>svg]:size-[15px]"
          >
            <.icon name="check-circle" />
          </span>
          <span
            :if={@n.slot[:status_label] && @n.slot[:status] in ["waiting", "error"]}
            data-part="flow-node-status"
            data-status={@n.slot[:status]}
            class={compact_badge(@n.slot[:status])}
          >
            {@n.slot[:status_label]}
          </span>
          <span
            :if={@n.slot[:status] in ["running"]}
            data-part="flow-node-status"
            data-status="running"
            class="inline-block size-[7px] flex-none rounded-full bg-info"
          ></span>
        </span>
      </div>
      <b data-part="flow-node-title" class="text-[14px] leading-[18px] font-semibold text-ink">
        {@n.slot[:title]}
      </b>
      <span
        :if={@n.slot[:inner_block]}
        data-part="flow-node-body"
        class="line-clamp-2 text-[12px] leading-4 text-muted"
      >
        {render_slot(@n.slot)}
      </span>
      <div
        :if={@n.slot[:metrics] not in [nil, []]}
        data-part="flow-node-metrics"
        class="mt-0.5 flex gap-3 border-t border-line pt-1.5 font-mono text-[10.5px] text-muted"
      >
        <span :for={m <- @n.slot[:metrics]}>
          {metric_text(m)}
        </span>
      </div>
      <div
        :if={@n.slot[:selected] && @actions != []}
        data-part="flow-node-actions"
        data-node-actions
        class="absolute top-0 left-full ml-2 flex flex-col gap-1.5"
      >
        {render_slot(@actions, @n.id)}
      </div>
      <.handles :if={@branch?} label={@menu_label} />
      <span
        :if={@on_add && @n.leaf? && @dashed?}
        data-part="flow-add-line"
        aria-hidden="true"
        class="absolute top-full left-1/2 h-10 w-px bg-line-strong"
      ></span>
      <button
        :if={@on_add && @n.leaf? && @dashed?}
        type="button"
        data-part="flow-add"
        aria-label={@add_label}
        phx-click={@on_add}
        phx-value-id={@n.id}
        class="absolute top-[calc(100%+40px)] left-1/2 grid size-8 -translate-x-1/2 cursor-pointer place-items-center rounded-full border border-dashed border-line-strong bg-panel text-muted hover:text-ink"
      >
        <.icon name="plus" />
      </button>
      <Button.button
        :if={@on_add && @n.leaf? && !@dashed?}
        canvas
        size="sm"
        icon
        aria-label={@add_label}
        phx-click={@on_add}
        phx-value-id={@n.id}
        class="absolute bottom-[-16px] left-1/2 -translate-x-1/2"
      >
        <.icon name="plus" />
      </Button.button>
    </div>
    """
  end

  @compact_status %{
    "waiting" =>
      "border-warn shadow-[0_0_0_3px_color-mix(in_oklab,var(--lu-warn)_22%,transparent)]",
    "error" => "border-neg shadow-[0_0_0_3px_color-mix(in_oklab,var(--lu-neg)_20%,transparent)]"
  }

  defp compact_classes(n, movable?, branch?) do
    [
      "absolute flex flex-col gap-1.5 rounded-[14px] border bg-panel p-3 shadow-sm transition-[border-color,box-shadow] duration-150",
      @compact_status[n.slot[:status]] ||
        "border-line data-[selected]:border-inverse data-[selected]:shadow-[0_0_0_3px_var(--lu-focus)]",
      branch? && "group/node",
      movable? && "cursor-grab touch-none",
      n.slot[:status] == "skipped" && "opacity-55",
      n.slot[:class]
    ]
  end

  defp compact_badge("waiting"),
    do:
      "inline-flex h-4 items-center rounded-sm bg-warn-soft px-[5px] text-[10.5px] leading-none font-medium whitespace-nowrap text-warn"

  defp compact_badge("error"),
    do:
      "inline-flex h-4 items-center rounded-sm bg-neg-soft px-[5px] text-[10.5px] leading-none font-medium whitespace-nowrap text-neg"

  defp metric_text(m) do
    case {metric_label(m), metric(m, :value)} do
      {nil, value} -> value
      {label, value} -> "#{label}: #{value}"
    end
  end

  # A selected step takes the accent border and the focus ring; a skipped one fades.
  defp node_classes(n, movable?, branch?) do
    [
      "absolute flex flex-col items-stretch rounded-lg border border-line-strong bg-panel p-0 shadow-xs transition-[border-color,box-shadow] duration-150",
      "data-[selected]:border-accent-500 data-[selected]:shadow-[0_0_0_3px_var(--lu-focus)]",
      branch? && "group/node",
      movable? && "cursor-grab touch-none",
      n.slot[:status] == "skipped" && "opacity-55",
      n.slot[:class]
    ]
  end

  defp flow_attrs(a) do
    rest = a.rest

    rest =
      if a.steps != [],
        do:
          rest |> Map.put(:"data-branch", "") |> Map.put(:"data-lu-branch-label", a.branch_label),
        else: rest

    rest = if a.on_branch, do: Map.put(rest, :"data-lu-branch-event", a.on_branch), else: rest
    rest = if a.on_move, do: Map.put(rest, :"data-lu-move-event", a.on_move), else: rest
    rest = if a.target, do: Map.put(rest, :"phx-target", a.target), else: rest

    rest =
      if a.node_width not in [nil, 300],
        do: Map.put(rest, :"data-lu-node-width", a.node_width),
        else: rest

    rest = if a.variant == "compact", do: Map.put(rest, :"data-lu-curve", "bezier"), else: rest

    if rest[:"aria-label"], do: Map.put_new(rest, :role, "group"), else: rest
  end

  # The three `+` of a card (bottom, right, left): they appear on hover and on the selected card.
  @handle "absolute z-[4] grid size-[22px] scale-[.7] cursor-pointer place-items-center rounded-full border border-line-strong bg-panel p-0 text-ink opacity-0 shadow-[0_2px_6px_rgba(0,0,0,.12)] transition-[opacity,scale,background] duration-150 hover:scale-[1.12] hover:border-accent-500 hover:bg-accent-500 hover:text-accent-foreground focus-visible:scale-100 focus-visible:opacity-100 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-focus-ring group-hover/node:scale-100 group-hover/node:opacity-100 group-data-[selected]/node:scale-100 group-data-[selected]/node:opacity-100 group-data-[ghost]/node:hidden group-data-[grab]/node:hidden"
  @sides %{
    "b" => "bottom-[-11px] left-1/2 -ml-[11px]",
    "r" => "top-1/2 right-[-11px] -mt-[11px]",
    "l" => "top-1/2 left-[-11px] -mt-[11px]"
  }
  @node_box "absolute flex w-[220px] items-center gap-2.5 rounded-lg border border-line-strong bg-panel px-3 py-2.5 shadow-xs transition-[border-color,box-shadow] duration-150 data-[selected]:border-accent-500 data-[selected]:shadow-[0_0_0_3px_var(--lu-focus)] group/node cursor-grab touch-none data-[grab]:z-[3] data-[grab]:cursor-grabbing data-[grab]:shadow-[0_10px_30px_rgba(0,0,0,.25),0_0_0_3px_var(--lu-focus)]"

  attr :label, :string, required: true

  defp handles(assigns) do
    changed0 = assigns.__changed__

    assigns =
      settle(assign(assigns, handle: @handle, sides: @sides), changed0, handle: [], sides: [])

    ~H"""
    <button
      :for={{side, pos} <- @sides}
      type="button"
      data-part="flow-handle"
      data-side={side}
      aria-label={@label}
      class={[@handle, pos]}
    >
      <.icon name="plus" size="sm" />
    </button>
    """
  end

  attr :steps, :list, required: true
  attr :menu_label, :string, required: true
  attr :ghost_label, :string, required: true
  attr :branch_label, :string, required: true

  # What the hook clones to add a card, a connection label or the menu; hidden, in a <template>.
  defp branching(assigns) do
    changed0 = assigns.__changed__
    assigns = settle(assign(assigns, box: @node_box), changed0, box: [])

    ~H"""
    <template
      :for={t <- @steps}
      data-flow-template="node"
      data-type={t[:key]}
      data-branches={branches_json(t)}
    >
      <div data-part="flow-node" data-kind={t[:key]} class={@box}>
        <.icon name={t[:icon] || "zap"} boxed tone={t[:tone] || "neutral"} />
        <span data-part="flow-node-text" class="flex min-w-0 flex-col">
          <b data-part="flow-node-title" class="text-[13px] leading-[18px]" data-slot="title">{t[
            :title
          ] || t[:label]}</b>
          <small data-part="flow-node-sub" class="text-xs text-muted" data-slot="sub">{t[:sub]}</small>
        </span>
        <.handles label={@menu_label} />
      </div>
    </template>
    <template data-flow-template="ghost">
      <div
        data-part="flow-node"
        data-ghost
        class={[
          @box,
          "cursor-pointer border-dashed bg-transparent text-muted hover:border-accent-500 hover:text-ink"
        ]}
      >
        <.icon name="plus" boxed tone="neutral" />
        <span data-part="flow-node-text" class="flex min-w-0 flex-col">
          <b data-part="flow-node-title" class="text-[13px] leading-[18px]" data-slot="title">{@ghost_label}</b>
          <small data-part="flow-node-sub" class="text-xs text-muted" data-slot="sub"></small>
        </span>
        <.handles label={@menu_label} />
      </div>
    </template>
    <template :for={tone <- ~w(pos neg warn info acc)} data-flow-template="label" data-type={tone}>
      <span
        data-part="flow-edge-label"
        data-edge-label
        class={[
          "absolute -translate-x-1/2 -translate-y-1/2 rounded-md px-2 py-0.5 text-[11px] font-semibold",
          label_tone(tone)
        ]}
      ></span>
    </template>
    <div
      data-part="flow-menu"
      role="menu"
      aria-label={@menu_label}
      hidden
      class="fixed z-[70] w-60 rounded-lg border border-line bg-panel p-1 shadow-md"
    >
      <div
        data-part="flow-menu-label"
        class="px-2.5 pt-1.5 pb-1 text-[11px] tracking-[.06em] text-muted uppercase"
      >
        {@menu_label}
      </div>
      <button
        :for={t <- @steps}
        type="button"
        role="menuitem"
        data-part="flow-menu-item"
        data-flow-type={t[:key]}
        class="flex w-full cursor-pointer items-center gap-2 rounded-md border-0 bg-transparent px-2.5 py-2 text-left text-sm text-ink hover:bg-hover"
      >
        <.icon name={t[:icon] || "zap"} size="md" />{t[:label]}<span
          data-part="flow-menu-sub"
          class="ml-auto text-[11.5px] text-muted"
        >{t[
          :sub
        ]}</span>
      </button>
    </div>
    """
  end

  defp label_tone("pos"), do: "bg-pos-soft text-pos"
  defp label_tone("neg"), do: "bg-neg-soft text-neg"
  defp label_tone("warn"), do: "bg-warn-soft text-warn"
  defp label_tone("info"), do: "bg-info-soft text-info"
  defp label_tone(_), do: "bg-accent-soft text-accent-content"

  defp branches_json(t) do
    case t[:branches] do
      b when b in [nil, []] ->
        nil

      b ->
        Phoenix.json_library().encode!(
          Enum.map(b, &%{label: &1[:label], tone: &1[:tone] || "pos"})
        )
    end
  end

  defp metric(m, key), do: m[key] || m[to_string(key)]
  defp metric_label(m), do: metric(m, :label)

  # ---------------------------------------------------------------------------
  # Parts
  # ---------------------------------------------------------------------------

  attr :label, :string, required: true
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def flow_section(assigns) do
    ~H"""
    <div
      data-part="flow-section"
      class={["rounded-[8px] bg-sunken px-2.5 py-2 text-[13px]", @class]}
      {@rest}
    >
      <div
        data-part="flow-section-label"
        class="mb-1 font-mono text-[10.5px] tracking-[.08em] text-muted uppercase"
      >
        {@label}
      </div>
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def flow_chips(assigns) do
    ~H"""
    <div data-part="flow-chips" class={["flex flex-wrap items-center gap-1.5", @class]} {@rest}>
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def flow_chip(assigns) do
    ~H"""
    <Badge.badge canvas class={["font-mono", @class]} {@rest}>
      {render_slot(@inner_block)}
    </Badge.badge>
    """
  end

  attr :title, :string, required: true
  attr :icon, :string, default: nil
  attr :on_close, :any, default: nil
  attr :close_label, :string, default: nil
  attr :class, :any, default: nil
  attr :rest, :global

  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  def flow_panel_head(assigns) do
    assigns = I18n.texts(assigns, close_label: "common.close")

    ~H"""
    <div
      data-part="flow-panel-head"
      class={["flex items-center gap-2.5 border-b border-line px-4 py-3.5", @class]}
      {@rest}
    >
      <.icon :if={@icon} name={@icon} boxed />
      <b data-part="flow-panel-title" class="min-w-0 flex-1">{@title}</b>
      <Button.button
        :if={@on_close}
        canvas
        appearance="ghost"
        size="sm"
        icon
        aria-label={@close_label}
        phx-click={@on_close}
      >
        <.icon name="x" />
      </Button.button>
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def flow_panel_tabs(assigns) do
    ~H"""
    <div
      data-part="flow-panel-tabs"
      class={["border-b border-line px-4", @class]}
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def flow_panel_body(assigns) do
    ~H"""
    <div
      data-part="flow-panel-body"
      class={["flex min-h-0 flex-1 flex-col gap-3.5 overflow-auto p-4", @class]}
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def flow_panel_foot(assigns) do
    ~H"""
    <div
      data-part="flow-panel-foot"
      class={["flex items-center gap-2 border-t border-line px-4 py-3 text-[12px] text-muted", @class]}
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :kicker, :string, default: nil, doc: "Small mono line above the title (the kind of step)."
  attr :title, :string, required: true

  attr :body_scroll, :boolean,
    default: false,
    doc:
      "The body scrolls (`overflow-auto`) when the fields are taller than the column, instead of being cut (`overflow-hidden`)."

  attr :tabs_pad, :string,
    default: "none",
    values: ~w(none sm md),
    doc:
      "Horizontal padding of the tab bar of the `:tabs` slot: `none` (default), `sm` (16px) or `md` (20px, the editor boards)."

  attr :class, :any, default: nil
  attr :rest, :global

  slot :tabs, doc: "The tab bar under the title (`<.tabs>`)."

  slot :inner_block,
    required: true,
    doc: "The fields (the scrolling body, 20px padding, 16px gaps)."

  slot :footer, doc: "The bar at the bottom (a `bg-tray` strip with a top border)."

  @doc """
  The inspector of a step for `<.flow variant="compact">`: a 400px column with the kicker and title,
  an optional tab bar, the fields and a footer bar. `body_scroll` lets a long body scroll instead of being cut,
  and `tabs_pad` (`sm`, `md`) pads the sides of the tab list (20px in the boards).

      <.flow_inspector kicker="Agent" title="Understand the request">
        <:tabs><.tabs ...>...</.tabs></:tabs>
        fields
        <:footer>Edited 4 min ago <.button class="ml-auto">Save</.button></:footer>
      </.flow_inspector>
  """
  def flow_inspector(assigns) do
    ~H"""
    <aside
      data-part="flow-inspector"
      class={["flex w-[400px] flex-none flex-col border-l border-line bg-panel", @class]}
      {@rest}
    >
      <div data-part="flow-inspector-head" class="flex flex-col gap-1 px-5 pt-5">
        <span
          :if={@kicker}
          class="font-mono text-[11px] tracking-[.08em] text-muted uppercase"
        >
          {@kicker}
        </span>
        <h2 data-part="flow-inspector-title" class="m-0 text-[17px] font-semibold text-ink">
          {@title}
        </h2>
      </div>
      <div
        :if={@tabs_pad != "none" and @tabs != []}
        data-part="flow-inspector-tabs"
        class={tabs_pad_class(@tabs_pad)}
      >
        {render_slot(@tabs)}
      </div>
      {if @tabs_pad == "none", do: render_slot(@tabs)}
      <div data-part="flow-inspector-body" class={body_class(@body_scroll)}>
        {render_slot(@inner_block)}
      </div>
      <footer
        :if={@footer != []}
        data-part="flow-inspector-foot"
        class="flex items-center gap-2 border-t border-line bg-tray px-5 py-3 text-[12.5px] text-muted"
      >
        {render_slot(@footer)}
      </footer>
    </aside>
    """
  end

  defp tabs_pad_class("sm"), do: "[&_[data-part=tabs-list]]:px-4"
  defp tabs_pad_class("md"), do: "[&_[data-part=tabs-list]]:px-5"

  defp body_class(true), do: "flex min-h-0 flex-1 flex-col gap-4 overflow-auto p-5"
  defp body_class(false), do: "flex flex-1 flex-col gap-4 overflow-hidden p-5"
end
