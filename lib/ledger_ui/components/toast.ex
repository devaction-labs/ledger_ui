defmodule LedgerUI.Components.Toast do
  @moduledoc """
  Notifications: the toaster, toasts pushed by the server, and the cards drawn in the page.

  Mount the toaster once, in the layout every LiveView renders (it reads the flash):

      <.toaster flash={@flash} />

  Then, from the server:

      conn |> put_toast("Saved", color: "success") |> redirect(to: ~p"/orders")
      socket |> put_toast("Saved", color: "success") |> push_navigate(to: ~p"/orders")
      socket |> send_toast("Copied", color: "info", position: "center-top")
      socket |> send_toast("Sending…", id: "nfe-42", kind: :loading)
      socket |> update_toast("nfe-42", replace: true, kind: :success, title: "Sent")
      socket |> dismiss_toast("nfe-42")
      socket |> clear_toasts()

  `put_toast/3` goes through the flash (it survives a redirect and the standard `:info`/`:error`
  flash messages are drawn too); `send_toast/3` pushes to the page at once. From the browser,
  with no round trip (both go through a `ledger:toast` event the toaster hook listens to):

      <button phx-click={show_toast("Copied", color: "info")}>Copy</button>
      <button phx-click={dismiss_toast("nfe-42")}>Hide</button>

  Options: `id` (the same id updates a toast in place), `title` (`**object**` is drawn in bold in the
  status pill), `description`, `kind` (the format, `:status` or `:card`, or the colour kind `neutral info
  success warning error loading`), `status` (`run queue ok err warn`, the status pill; `:run` is the water, `:queue` is the
  dashed circle of a task waiting), `color`, `position`, `duration` (ms; `0` or `:infinity` keeps it until
  closed), `close`, `timer`, `template` (id of a `<template>` whose first element is shown), `actions`
  (`[label:, event:, value:, target:, href:, navigate:, patch:, js:, dismiss:, variant:, color:]`), `aura` (`true :dual :glow`,
  with `aura_size`/`aura_color`), `progress` (0..100, also `value`),
  `steps`/`step` and `invert` (kept for compatibility: it no longer darkens the toast, the surface is the light one of the Panelo).

  ## Two formats

    * **status**: the pill (bottom centre by default; the surface is the same in the three kinds: `bg-panel`, 1px `line-strong`
      border, radius 12, `shadow-popover`, 400 x 56, in both themes: tokens only). The lead (18px) is water: a circle with a rim
      that fills in waves, by itself or with `progress` (then "64%" is written after the message); with `status: :queue` it is a
      dashed circle (no water, no animation); the result is a dot with a halo (`ok`, `err`, `warn`). It carries at most one action.
      It goes away in 5 s, 8 s with an action, and stays while it works (`kind: :loading`, `status: :run`, `progress` under 100).
    * **time to close**: a toast with a timer (`duration` > 0) draws it in the close button, as water that drains (full when the
      toast appears, empty when it closes; no bar). The pointer over the stack holds the water and the clock together. A toast
      without a timer (running, `persist_errors`, `duration: 0`) has a plain x.
    * **card**: description, any number of actions, progress and `steps`. It stays while it has actions;
      with `persist_errors` an error or a warning card stays until closed.

  `look: "board"` (also `status_toast look="board"`) draws the notice of the app boards instead of the pill: a white
  rounded card with an `icon` (`sparkles`, `check-circle`... in the colour of the status; the dot when there is
  none), the `title`, the `description` as a dimmed second line and the action as a bold link:

      socket |> send_toast("Draft ready", look: "board", icon: "sparkles", description: "1,284 words", action: [label: "Review", navigate: ~p"/posts/7"])

  The pill's action is the `mono` button, `xs` (28px, black on light, white on dark); `variant: :ghost` draws it as text only (no background), the way
  "Hide" and "Undo" read in the design. `action:` is one action, `actions:` a list (the pill shows the first):

      socket |> send_toast("Cancelling **PUB-1005279**", status: :queue, action: %{label: "Undo", event: "undo", variant: :ghost})
      socket |> send_toast("Batch **#118** issued", action: [label: "View", href: "/notes"])
      socket |> send_toast("Order **ORD-7** sent", action: [label: "View order", navigate: ~p"/orders/7"])

  `href` is a plain link (the page reloads). `navigate:` and `patch:` are LiveView links (`data-phx-link`):
  the screen changes with no reload, and the toast closes on the click. They take a path of this site only
  (`/orders/7`, `/orders?tab=open`): a URL with a host, `//host`, `javascript:` or a backslash is dropped from
  the action. This holds for `send_toast`, `put_toast`, `update_toast`, `show_toast` and the flash. In
  `status_toast/1` an `:action` slot takes the same `href`/`navigate`/`patch`; in `toast_card/1` write a
  `<.link navigate={...}>` inside the `:action` slot.

  In a card with `progress`, `icon` keeps the document-type icon (PDF, NF-e...) and the tile's background fills
  from 0 to 100% with the progress (instead of the spinning ring); `update_toast` moves the level.

  `kind: :status | :card` forces the format. Otherwise a description, an aura, `steps`, `progress` or
  more than one action make a card, and everything else a pill. Each format has its own place:
  `<.toaster position="center-bottom" card_position="right-top" />` (`status_position` is the pill's
  when it must differ from `position`), and a toast's own `position:` wins.

  ## Anchored in the content area

  By default the stacks sit 16px from the viewport edges. `anchor` is a CSS selector of the content area
  (the shell's main panel): the pill is centred in it, `24px` above its bottom edge, and the card sits
  `84px` below its top and `24px` from its right edge, placed again on resize. `offset_x` and `offset_top`
  (pixels) override those distances (with no `anchor` they inset from the viewport). With either of them a
  visible `[data-part=bulk-bar]` lifts the bottom stacks to `92px`, above the bar. Without these attrs
  nothing changes.

      <.toaster anchor="[data-part=shell-main]" card_position="right-top" />

  ## Queue and updates

  Each stack shows `max_visible` toasts (three, the blades of the pile); the rest wait in a queue and
  come in as the others leave, their time counting from then. The newest is in front, next to the edge;
  the ones behind show only a 10px edge on a solid surface (never transparency) and the stack opens
  under the pointer, the newest next to the edge. A toast sent with an id already on screen
  (or in the queue) updates that toast in place: it keeps its place in the stack and the new message
  comes up where the old one was. `update_toast/3` changes only the options it is given; with
  `replace: true` it swaps the whole toast (the way a loading toast turns into its result, even in the
  other format) and starts its time again:

      socket |> send_toast("Importing **orders.csv**", id: "imp", status: :run, progress: 10)
      socket |> update_toast("imp", progress: 64)
      socket |> update_toast("imp", replace: true, kind: :status, color: :success, title: "Imported **orders.csv**")

  One toast can carry several messages. The steps of a process go to the same id; in the status pill
  `steps`/`step` show as `2/4` while it works, the water fills, and the result fills the same ball in
  its colour (green, yellow, red):

      socket |> send_toast("Validating **NF-e 1234**", id: "nfe", kind: :status, status: :run, steps: 4, step: 1)
      socket |> update_toast("nfe", title: "Signing **NF-e 1234**", step: 2)
      socket |> update_toast("nfe", replace: true, kind: :status, color: :success, title: "**NF-e 1234** authorised")

  Repeated events of one kind use `group: true` and one id: each new send shows the latest message and
  counts it, instead of stacking another toast:

      socket |> send_toast("New order **#2493**", id: "orders", group: true, action: [label: "View", navigate: "/orders"])

  The client side is the `LedgerUI.Toaster` hook (`priv/static/ledger_ui/hooks/toaster.js`).

  `toast_card/1` and `status_toast/1` draw the same cards where they are written. For docs and design
  reviews, `toast_card progress_loop` fills and counts by itself, and `toast_loop/1` plays the toaster's
  loops (toasts piling up, or a loading toast giving way to its answer) with CSS only.
  """
  use LedgerUI.Component

  alias LedgerUI.Components.Aura
  import LedgerUI.Components.Spinner, only: [spinner: 1]
  alias Phoenix.LiveView

  @flash_key "ledger_toast"
  @event "ledger:toast"
  @default_toaster "ledger-toaster"

  @positions ~w(left-top left-bottom center-top center-bottom right-top right-bottom)

  @toast_keys ~w(id title description kind status look color position duration close timer template actions
                 aura aura_size aura_color value progress steps step invert icon message replace action group)
  @action_keys ~w(label event value target href navigate patch dismiss variant color js)
  @flash_kinds %{
    "info" => "info",
    "error" => "error",
    "warning" => "warning",
    "success" => "success"
  }

  # ---------------------------------------------------------------------------
  # classes (Tailwind utilities). The toasts the hook draws in the browser use the same strings: they
  # travel to it as JSON in `data-lu-cls` (see `hook_classes/0`), so there is one source for both.
  # ---------------------------------------------------------------------------

  @toaster_fixed "pointer-events-none fixed inset-0 z-[var(--ledger-z-toast,60)]"
  @toaster_contained "relative h-[230px] overflow-hidden rounded-md border border-line bg-tray"

  # where the stack sits, by `position` (the stack is `absolute` inside the toaster)
  @stack_pos %{
    "center-bottom" => "bottom-4 left-1/2 -translate-x-1/2 flex-col-reverse items-center",
    "center-top" => "top-4 left-1/2 -translate-x-1/2 flex-col items-center",
    "right-bottom" => "right-4 bottom-4 flex-col-reverse items-end",
    "right-top" => "top-4 right-4 flex-col items-end",
    "left-bottom" => "bottom-4 left-4 flex-col-reverse items-start",
    "left-top" => "top-4 left-4 flex-col items-start"
  }

  # what happens to the toasts of a stack: the newest is the first child (the hook prepends), drawn in front
  # (z 3, 2, 1); with `stack`, the ones behind are blades: only a 10px edge shows, on a solid surface
  # (the panel mixed with 6% and 12% ink, never opacity), and the stack opens when the pointer is over it
  @stack_kids "w-(--lu-toast-w) max-w-full [&>*]:[transition:transform_.3s_cubic-bezier(.2,.8,.2,1),margin_.3s_cubic-bezier(.2,.8,.2,1)] " <>
                "[&>*]:animate-[lu-tin_.3s_cubic-bezier(.2,.8,.2,1)] " <>
                "[&>:nth-child(1)]:z-3 [&>:nth-child(2)]:z-2 [&>:nth-child(3)]:z-1 " <>
                "motion-reduce:[&>*]:animate-none motion-reduce:[&>*]:transition-none"
  # the blade's corner is the card's (12px, `rounded-lg` in midone), not `inherit`: a card with a description sits in a wrapper
  # with no radius, so `inherit` gave it square corners (the pill is the child itself and has the radius)
  @stack_blades "[&:not(:hover)>:nth-child(n+4)]:hidden " <>
                  "[&:not(:hover)>:nth-child(2)]:[transform:scale(.95)] [&:not(:hover)>:nth-child(3)]:[transform:scale(.9)] " <>
                  "[&:not(:hover)>:nth-child(n+2)]:after:pointer-events-none [&:not(:hover)>:nth-child(n+2)]:after:absolute " <>
                  "[&:not(:hover)>:nth-child(n+2)]:after:-inset-px [&:not(:hover)>:nth-child(n+2)]:after:z-20 " <>
                  "[&:not(:hover)>:nth-child(n+2)]:after:rounded-[12px] [&:not(:hover)>:nth-child(n+2)]:after:midone:rounded-lg [&:not(:hover)>:nth-child(n+2)]:after:border " <>
                  "[&:not(:hover)>:nth-child(n+2)]:after:border-line-strong [&:not(:hover)>:nth-child(n+2)]:after:content-[''] " <>
                  "[&:not(:hover)>:nth-child(2)]:after:bg-[color-mix(in_oklab,var(--lu-bg-panel)_94%,var(--lu-ink))] " <>
                  "[&:not(:hover)>:nth-child(3)]:after:bg-[color-mix(in_oklab,var(--lu-bg-panel)_88%,var(--lu-ink))]"
  # the aura ring wraps the 400px card plus 2x its thickness (`--w`), never the container
  @aura_w "box-border w-[calc(var(--lu-toast-w)+2*var(--w))] flex-none max-[432px]:max-w-full"
  # bottom stacks: the blades go up (origin at their top, so the 10px edge stays); top stacks: down. The overlap of a blade is
  # its own height minus the 10px edge: the hook writes `--lu-h` (the card's `offsetHeight`) on every card; 56px (the title-only
  # card) is the fallback of a card drawn by the server with no hook
  @stack_bottom "#{@stack_blades} [&>*]:origin-top [&:not(:hover)>:nth-child(2)]:mb-[calc(10px-var(--lu-h,56px))] [&:not(:hover)>:nth-child(3)]:mb-[calc(10px-var(--lu-h,56px))] [&:hover>*+*]:mb-2"
  @stack_top "#{@stack_blades} [&>*]:origin-bottom [&:not(:hover)>:nth-child(2)]:mt-[calc(10px-var(--lu-h,56px))] [&:not(:hover)>:nth-child(3)]:mt-[calc(10px-var(--lu-h,56px))] [&:hover>*+*]:mt-2"

  # the card
  # Width (Phase 9, addendum B): ALWAYS `--lu-toast-w` (400px). It never follows the text (no `w-max`/`inline-flex`),
  # nor the container (`flex-none`: a narrow flex parent does not shrink it; no `w-full`: a wide one does not
  # stretch it). Only a viewport narrower than 432px lets it give way (`max-w-full`).
  @fixed_w "w-(--lu-toast-w) flex-none max-[432px]:max-w-full"
  @card "relative flex min-h-14 #{@fixed_w} items-start gap-3 overflow-hidden rounded-[12px] border py-3 pe-3.5 text-sm leading-5 shadow-popover " <>
          "midone:rounded-lg midone:py-4"
  # The 3px bar of the tone (`--c`) exists only for the tones (info, success, warning, error, primary...), never for the
  # neutral kind (its `--c` is the ink: black in light, white in dark). Without the bar the padding is the one of the other
  # surfaces (`ps-3.5`, 14px).
  @card_bar "ps-[27px] midone:ps-7 " <>
              "before:absolute before:inset-y-3 before:left-3.5 before:w-[3px] before:rounded-[2px] before:bg-(--c) before:content-[''] " <>
              "midone:before:absolute midone:before:inset-y-4 midone:before:left-3 midone:before:w-[3px] midone:before:rounded-full midone:before:bg-(--c) midone:before:content-['']"
  @card_flat "ps-3.5"
  @card_light "border-line-strong bg-panel text-ink midone:bg-popover"
  # `tone="dark"` / `invert` no longer darken the card: the same light surface (Panelo), by tokens
  @card_dark "border-line-strong bg-panel text-ink midone:bg-popover"
  @card_fail "border-[color-mix(in_oklab,var(--lu-neg)_30%,transparent)] bg-neg-soft"
  @tile "relative grid size-[30px] flex-none place-items-center rounded-md"
  @tile_light "bg-(--c-soft) text-(--c-ink)"
  @tile_dark @tile_light
  @body "relative flex min-w-0 flex-1 flex-col gap-0.5 pt-1 [&_b]:font-semibold"
  @desc_light "text-[13px] leading-[18px] text-ink/85 [&_b]:font-semibold [&_b]:text-ink"
  @desc_dark "text-[13px] leading-[18px] text-ink/85 [&_b]:font-semibold [&_b]:text-ink"
  # the close button: 24px, round, the x icon (14px, `size-3.5`) in muted
  @close "relative grid size-6 flex-none cursor-pointer place-items-center rounded-full border-0 bg-transparent p-0 text-muted transition-colors duration-150 hover:bg-hover"
  # With a timer (only the toasts the hook draws, `duration` > 0): the time left is water draining in the button (level = time
  # left, full when it appears, empty when it closes). `::after` is the rim, `::before` the water (a crest of waves over a
  # flat level, `--lu-lvl` goes 100% -> 0% in `--lu-dur`); both sit at `z -1` inside the button (`isolate`), the x above them.
  # `--lu-ps` is `running` or `paused`: the hook sets it with the clock, so water and clock stop together.
  @close_timer @close <>
                 " isolate after:absolute after:inset-px after:-z-1 after:rounded-full after:content-[''] after:shadow-[inset_0_0_0_1.5px_color-mix(in_oklab,var(--lu-accent-500)_45%,transparent)]" <>
                 " before:absolute before:inset-px before:-z-1 before:rounded-full before:content-[''] before:[clip-path:circle(calc(50%_-_3.5px)_at_50%_50%)]" <>
                 " before:[background:radial-gradient(11px_3px_at_50%_calc(100%_-_var(--lu-lvl)),color-mix(in_oklab,var(--lu-accent-500)_34%,var(--lu-bg-panel))_60%,transparent_62%)_0_0/22px_100%_repeat-x,linear-gradient(to_top,color-mix(in_oklab,var(--lu-accent-500)_22%,var(--lu-bg-panel))_var(--lu-lvl),transparent_var(--lu-lvl))_0_0/100%_100%]" <>
                 " before:[animation:lu-drain_var(--lu-dur)_linear_forwards_var(--lu-ps,running),lu-wave_1.6s_linear_infinite_var(--lu-ps,running)]" <>
                 " motion-reduce:before:[animation:lu-drain_var(--lu-dur)_linear_forwards_var(--lu-ps,running)]"
  @close_icon "relative z-1"
  @fill "absolute inset-0 origin-left transition-transform duration-500"
  # the type icon of a card in progress: the tile's background fills from the bottom with the progress
  @tile_filling "isolate overflow-hidden"
  @tile_fill "absolute inset-0 -z-10 origin-bottom bg-[color-mix(in_oklab,currentColor_24%,transparent)] transition-transform duration-500 motion-reduce:transition-none"
  @fill_run "bg-[color-mix(in_oklab,var(--lu-accent-500)_10%,transparent)]"
  @fill_done "bg-[color-mix(in_oklab,var(--lu-pos)_12%,transparent)]"
  @pct "relative self-center text-[12.5px] font-semibold tabular-nums text-muted"
  @fill_loop "absolute inset-0 origin-left animate-[lu-fill_5s_cubic-bezier(.4,.1,.3,1)_infinite] motion-reduce:animate-none"
  @pct_loop "[counter-reset:n_var(--n)] animate-[lu-pct_5s_cubic-bezier(.4,.1,.3,1)_infinite] after:content-[counter(n)_'%'] motion-reduce:animate-none"
  @segs "mt-2 flex gap-[3px]"
  @seg "h-1 flex-1 rounded-[2px] bg-sunken"
  @seg_done "h-1 flex-1 rounded-[2px] bg-accent-500"
  @seg_cur "h-1 flex-1 rounded-[2px] bg-(--lu-violet) animate-[lu-pulse_1.2s_infinite]"
  @wrap @fixed_w
  @title "truncate"

  # Long text: the description is cut in `clamp` lines (it is all in the DOM) and a "Show more" button opens the
  # card (`data-expanded`, set by the `LedgerUI.ToastMore` hook). `data-clamped` (also the hook's) says the text
  # really is cut: only then the actions wait for the card to open.
  @clamp_lines %{
    1 => "line-clamp-1 in-data-[expanded]:line-clamp-none",
    2 => "line-clamp-2 in-data-[expanded]:line-clamp-none",
    3 => "line-clamp-3 in-data-[expanded]:line-clamp-none",
    4 => "line-clamp-4 in-data-[expanded]:line-clamp-none",
    5 => "line-clamp-5 in-data-[expanded]:line-clamp-none",
    6 => "line-clamp-6 in-data-[expanded]:line-clamp-none"
  }
  # "Show more" = `button variant=ghost size=xs` in muted (h-7 px-2.5 rounded-sm 13px, geometry of `Button`'s `xs`)
  @more "mt-1 box-border inline-flex h-7 w-fit flex-none cursor-pointer items-center gap-1.5 self-start rounded-sm border-0 bg-transparent px-2.5 text-[13px] leading-none font-medium whitespace-nowrap text-muted shadow-none hover:bg-hover hover:text-ink transition-colors duration-150 midone:rounded-md [&[hidden]]:hidden"
  @more_chevron "size-3 flex-none transition-transform duration-180 in-data-[expanded]:rotate-180 motion-reduce:transition-none"
  @actions_hide "[[data-clamped]:not([data-expanded])_&]:hidden"
  @actions "flex flex-none items-start gap-3 " <> @actions_hide

  # the status toast follows the Panelo: a light surface with a border (`bg-panel`, `border-line-strong`), ink text, in the
  # light and the dark theme alike. Tokens only: no colour of its own.
  # One size in the whole system: 400 x 56 (`h-14`). The text fits the box (2 lines, then cut), never the box the text;
  # only "Show more" (`data-expanded`) lets it grow.
  @stoast "box-border flex h-14 #{@fixed_w} items-center gap-2.5 rounded-[12px] border border-line-strong bg-panel py-2.5 pr-2.5 pl-3 text-[14px] leading-[19px] text-ink/85 shadow-popover midone:rounded-lg " <>
            "data-[expanded]:h-auto data-[expanded]:min-h-14 [&_b]:font-semibold [&_b]:text-ink"
  @msg "min-w-0 flex-1 text-ink/85"
  # the action is the `mono` button, `xs` (28px, px 10, radius 8). The `midone:` parts of the button (a white sheen) are left out.
  @act [LedgerUI.Components.Button.classes("mono", "solid", "xs", "rounded")]
       |> List.flatten()
       |> Enum.filter(&is_binary/1)
       |> Enum.flat_map(&String.split/1)
       |> Enum.reject(&String.starts_with?(&1, "midone:"))
       |> Kernel.++(["midone:rounded-md"])
       |> Enum.join(" ")
  @act_ghost "box-border inline-flex h-7 flex-none cursor-pointer items-center rounded-sm border-0 bg-transparent px-2.5 text-[13px] leading-none font-medium whitespace-nowrap text-muted shadow-none hover:bg-hover hover:text-ink transition-colors duration-150 midone:rounded-md"
  @st_pct "flex-none font-mono text-xs font-medium tabular-nums text-muted"
  @dot "mx-1 size-2 flex-none rounded-full"
  @dot_ok "bg-pos shadow-[0_0_0_4px_var(--lu-pos-soft)]"
  @dot_warn "bg-warn shadow-[0_0_0_4px_var(--lu-warn-soft)]"
  @dot_err "bg-neg shadow-[0_0_0_4px_var(--lu-neg-soft)]"
  # the result of a status toast: the same 18px ball as the water, full, in the colour of the result
  @ball "box-border size-[18px] flex-none rounded-full border-[1.5px] bg-clip-content p-[2px]"
  @ball_ok "border-pos bg-pos"
  @ball_warn "border-warn bg-warn"
  @ball_err "border-neg bg-neg"
  # several messages in one toast: the count of grouped events and the step of a process
  @st_count "box-border h-5 min-w-5 flex-none rounded-full bg-accent-500 px-1.5 text-center text-[11.5px] leading-5 font-semibold tabular-nums text-(--lu-on-accent)"

  # The lead of a running status toast is WATER (18px): the rim is the lead's own `::after` (never a box-shadow of the lead, so the
  # water cannot cover it), the water is the `<i data-part="status-toast-liquid">` inside, cut by `clip-path: circle(5.5px)`: a uniform
  # 2px gap to the rim (never `inset-[3px]`, which leaves an uneven gap at sub-pixels). `--stc` is the rim, `--stw` the water,
  # `--lu-stp` the level (0-100%).
  @st "relative box-border size-[18px] flex-none rounded-full [--stc:var(--lu-accent-500)] [--stw:color-mix(in_oklab,var(--lu-accent-500)_55%,var(--lu-bg-panel))] " <>
        "after:pointer-events-none after:absolute after:inset-0 after:z-1 after:rounded-full after:content-[''] after:shadow-[inset_0_0_0_1.5px_var(--stc)]"
  # no `percent`: the level fills by itself (6s; also with `prefers-reduced-motion`, which only stops the waves)
  @st_auto "animate-[lu-st-fill_6s_ease-in-out_infinite]"
  # with `percent`: the level is the value and moves in 500ms
  @st_set "[transition:--lu-stp_500ms] motion-reduce:transition-none"
  @st_liquid "absolute inset-0 overflow-hidden rounded-full [clip-path:circle(5.5px_at_50%_50%)] " <>
               "bg-[linear-gradient(to_top,var(--stw)_calc(var(--lu-stp)_-_8%),color-mix(in_oklab,var(--lu-accent-500)_8%,transparent)_0)] " <>
               "before:absolute before:top-full before:left-1/2 before:-ml-[120%] before:aspect-square before:w-[240%] before:rounded-[42%] before:bg-(--stw) before:content-[''] " <>
               "before:[translate:0_calc(var(--lu-stp)_*_-1.12_/_2.4)] before:animate-[lu-st-wave_4s_linear_infinite] motion-reduce:before:animate-none " <>
               "after:absolute after:top-full after:left-1/2 after:-ml-[120%] after:-mt-[1.5px] after:aspect-square after:w-[240%] after:rounded-[38%] after:bg-[color-mix(in_srgb,var(--stw)_55%,transparent)] after:content-[''] " <>
               "after:[translate:0_calc(var(--lu-stp)_*_-1.12_/_2.4)] after:animate-[lu-st-wave_4s_linear_infinite_reverse] motion-reduce:after:animate-none"
  # queue: a task waiting: a dashed circle, no water, no animation
  @st_queue "relative box-border size-[18px] flex-none rounded-full border-[1.5px] border-dashed border-subtle"

  # `look: "board"`: the notice of the app boards: a white rounded card with a coloured icon (or the dot), the title,
  # a dimmed second line and the action as a bold link (white with a border, the icon colours are the `pos`/`neg`/`warn` tokens)
  @board "flex #{@fixed_w} items-center gap-3 rounded-[12px] border border-line-strong bg-panel px-4 py-3 text-ink shadow-popover"
  @board_text "flex min-w-0 flex-col gap-0.5"
  @board_title "text-[14px] font-medium"
  @board_desc "text-[13px] text-muted [&_b]:font-semibold [&_b]:text-ink"
  @board_act "ml-2 cursor-pointer border-0 bg-transparent p-0 text-[13px] font-semibold text-ink no-underline"
  @board_icon "size-[18px] flex-none"
  @board_tone %{"ok" => "text-pos", "err" => "text-neg", "warn" => "text-warn"}

  @kind_colors ~w(neutral primary secondary info success warning error)
  @action_colors ~w(neutral primary error)
  @action_variants ~w(outline solid soft ghost)

  # The class strings of the toasts the browser draws (the `LedgerUI.Toaster` hook); they go to it
  # as JSON in `data-lu-cls`. The names are the hook's. Everything in it is a constant (module
  # attributes and pure functions of the other components' class tables), so it is built, and
  # encoded, once at compile time (#87): a render does not rebuild the ~20 KB JSON.
  aura = LedgerUI.Components.Aura.parts()

  @hook_classes %{
    "stack" => %{
      "kids" => @stack_kids,
      "bottom" => @stack_bottom,
      "top" => @stack_top
    },
    "wrap" => @wrap,
    "title" => @title,
    "clamp" => Map.new(@clamp_lines, fn {n, cls} -> {Integer.to_string(n), cls} end),
    "more" => @more,
    "more_chevron" => @more_chevron,
    "actions_hide" => @actions_hide,
    "card" => @card,
    "card_bar" => @card_bar,
    "card_flat" => @card_flat,
    "light" => @card_light,
    "dark" => @card_dark,
    "fail" => @card_fail,
    "tile" => @tile,
    "tile_filling" => @tile_filling,
    "tile_fill" => @tile_fill,
    "tile_light" => @tile_light,
    "tile_dark" => @tile_dark,
    "body" => @body,
    "desc_light" => @desc_light,
    "desc_dark" => @desc_dark,
    "close" => @close,
    "close_timer" => @close_timer,
    "close_icon" => @close_icon,
    "fill" => @fill,
    "fill_run" => @fill_run,
    "fill_done" => @fill_done,
    "pct" => @pct,
    "segs" => @segs,
    "seg" => @seg,
    "seg_done" => @seg_done,
    "seg_cur" => @seg_cur,
    "counter" => @desc_light,
    "colors" => Map.new(@kind_colors, &{&1, LedgerUI.Color.vars(&1)}),
    "spinner" => LedgerUI.Components.Spinner.classes("primary", "border", "sm") <> " self-center",
    "spinner_tile" => LedgerUI.Components.Spinner.classes("primary", "border", "sm"),
    "buttons" =>
      for(
        c <- @action_colors,
        v <- @action_variants,
        into: %{},
        do: {c <> ":" <> v, cx(LedgerUI.Components.Button.classes(c, v, "sm", "rounded"))}
      ),
    "icon" =>
      "inline flex-none fill-none stroke-current stroke-[1.75] [stroke-linecap:round] [stroke-linejoin:round] align-middle",
    "icon_sm" => "size-3.5",
    "icon_md" => "size-4",
    "aura" => %{
      "base" => aura.base <> " " <> @aura_w <> " [--r:13px]",
      "modes" => aura.modes,
      "tones" => aura.tones,
      "widths" => aura.widths,
      "shadow" => aura.shadow
    },
    "board" => @board,
    "board_text" => @board_text,
    "board_title" => @board_title,
    "board_desc" => @board_desc,
    "board_act" => @board_act,
    "board_icon" => @board_icon,
    "board_ok" => @board_tone["ok"],
    "board_err" => @board_tone["err"],
    "board_warn" => @board_tone["warn"],
    "stoast" => @stoast,
    "msg" => @msg,
    "act" => @act,
    "act_ghost" => @act_ghost,
    "st_pct" => @st_pct,
    "dot_ok" => @dot <> " " <> @dot_ok,
    "dot_err" => @dot <> " " <> @dot_err,
    "dot_warn" => @dot <> " " <> @dot_warn,
    "ball_ok" => @ball <> " " <> @ball_ok,
    "ball_err" => @ball <> " " <> @ball_err,
    "ball_warn" => @ball <> " " <> @ball_warn,
    "st_count" => @st_count,
    "st" => @st,
    "st_auto" => @st <> " " <> @st_auto,
    "st_set" => @st <> " " <> @st_set,
    "st_liquid" => @st_liquid,
    "st_queue" => @st_queue
  }

  @hook_classes_json Jason.encode!(@hook_classes)

  @doc false
  def hook_classes, do: @hook_classes

  # ---------------------------------------------------------------------------
  # toaster
  # ---------------------------------------------------------------------------

  attr :id, :string, default: @default_toaster
  attr :flash, :map, default: %{}, doc: "The `@flash`, where `put_toast/3` leaves its toasts."
  attr :position, :string, default: "center-bottom", values: @positions
  attr :duration, :integer, default: 5000

  attr :status_position, :string,
    default: nil,
    values: [nil | @positions],
    doc: "Where the status pill goes; `position` when `nil`."

  attr :card_position, :string,
    default: nil,
    values: [nil | @positions],
    doc: "Where the card goes (`\"right-top\"` is the usual); `position` when `nil`."

  attr :max_visible, :integer,
    default: 3,
    doc:
      "Toasts in view at once, per stack; the rest wait in a queue and enter as the others leave. " <>
        "With `stack` (the blades) three is the most that fits."

  attr :stack, :boolean, default: true
  attr :persist_errors, :boolean, default: false
  attr :timer, :boolean, default: true

  attr :invert, :boolean,
    default: false,
    doc:
      "Compatibility: it no longer darkens the toasts; they keep the light surface of the Panelo (`bg-panel`, border, ink text) in both themes."

  attr :close_label, :string, default: nil
  attr :loading_label, :string, default: nil

  attr :more_label, :string,
    default: nil,
    doc: "The \"Show more\" button of the toasts the browser draws."

  attr :less_label, :string,
    default: nil,
    doc: "The \"Show less\" button of the toasts the browser draws."

  attr :contained, :boolean,
    default: false,
    doc: "Draw the toaster inside its parent (a demo panel) instead of over the page."

  attr :anchor, :string,
    default: nil,
    doc:
      "CSS selector of the content area (`\"[data-part=shell-main]\"`): the stacks are placed in it instead of the viewport (the pill centred in it at `bottom: 24px`, the card at `top: 84px; right: 24px` of it), and again on resize. Needs the page (not `contained`)."

  attr :offset_x, :integer,
    default: nil,
    doc:
      "Pixels: the inset of the left and right stacks (`24` with an `anchor`, `16` otherwise) and the shift of the centred ones."

  attr :offset_top, :integer,
    default: nil,
    doc: "Pixels: the distance of the top stacks from the top edge (`84` with an `anchor`)."

  attr :class, :any, default: nil
  attr :rest, :global

  slot :inner_block,
    doc: "Toasts already on screen at render time (a static preview), in the stack."

  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  def toaster(assigns) do
    changed0 = assigns.__changed__

    assigns =
      I18n.texts(assigns,
        close_label: "common.close",
        loading_label: "common.loading",
        more_label: "toast.more",
        less_label: "toast.less"
      )

    assigns =
      assigns
      |> assign(:attrs, toaster_attrs(assigns))
      |> assign(:root_cls, if(assigns.contained, do: @toaster_contained, else: @toaster_fixed))
      |> assign(
        :stack_cls,
        cx([
          "absolute flex gap-0",
          @stack_pos[assigns.position],
          @stack_kids,
          assigns.stack &&
            if(String.ends_with?(assigns.position, "top"), do: @stack_top, else: @stack_bottom),
          !assigns.contained && "pointer-events-none"
        ])
      )

    # `close_label` and `loading_label` are filled by `I18n.texts/3`, which marks them as changed
    # when `locale` changes. `data-lu-cls` is not an assign: the call has no variable, so the
    # LiveView sends it once, with the first render.
    assigns =
      settle(assigns, changed0,
        attrs: [
          :anchor,
          :card_position,
          :close_label,
          :duration,
          :flash,
          :invert,
          :less_label,
          :loading_label,
          :locale,
          :more_label,
          :max_visible,
          :offset_top,
          :offset_x,
          :persist_errors,
          :rest,
          :stack,
          :status_position,
          :timer
        ],
        root_cls: [:contained],
        stack_cls: [:position, :contained, :stack]
      )

    ~H"""
    <div
      id={@id}
      data-part="toaster"
      class={[@root_cls, @class]}
      data-pos={@position}
      phx-hook="LedgerUI.Toaster"
      data-lu-cls={hook_classes_json()}
      {@attrs}
    >
      <div data-part="toast-stack" class={@stack_cls} id={@id <> "-stack"} phx-update="ignore">
        {render_slot(@inner_block)}
      </div>
    </div>
    """
  end

  @doc false
  def hook_classes_json, do: @hook_classes_json

  # Only non-default settings are rendered; the hook has the defaults. `data-lu-cls` is not in
  # this map: it is a separate attribute of the template, so the ~20 KB string is not part of what
  # a new flash changes (the map is one dynamic: it goes whole when any of its values changes).
  defp toaster_attrs(a) do
    %{}
    |> put_if(a.duration != 5000, :"data-lu-duration", a.duration)
    |> put_if(a.max_visible != 3, :"data-lu-max-visible", a.max_visible)
    |> put_if(a.status_position != nil, :"data-lu-status-position", a.status_position)
    |> put_if(a.card_position != nil, :"data-lu-card-position", a.card_position)
    |> put_if(a.anchor != nil, :"data-lu-anchor", a.anchor)
    |> put_if(a.offset_x != nil, :"data-lu-offset-x", a.offset_x)
    |> put_if(a.offset_top != nil, :"data-lu-offset-top", a.offset_top)
    |> put_if(not a.stack, :"data-lu-stack", "false")
    |> put_if(not a.timer, :"data-lu-timer", "false")
    |> put_if(a.invert, :"data-lu-invert", "true")
    |> put_if(a.persist_errors, :"data-lu-persist-errors", "true")
    |> put_if(
      I18n.non_default(a.close_label, "common.close") != nil,
      :"data-lu-close-label",
      a.close_label
    )
    |> put_if(
      I18n.non_default(a.loading_label, "common.loading") != nil,
      :"data-lu-loading-label",
      a.loading_label
    )
    |> put_if(
      I18n.non_default(a.more_label, "toast.more") != nil,
      :"data-lu-more-label",
      a.more_label
    )
    |> put_if(
      I18n.non_default(a.less_label, "toast.less") != nil,
      :"data-lu-less-label",
      a.less_label
    )
    |> put_if(flash_json(a.flash) != nil, :"data-lu-flash", flash_json(a.flash))
    |> Map.merge(Map.delete(a.rest, :"data-lu-cls"))
  end

  defp put_if(map, true, key, value), do: Map.put(map, key, value)
  defp put_if(map, _, _key, _value), do: map

  defp flash_json(flash) when is_map(flash) do
    from_key =
      case Map.get(flash, @flash_key) do
        json when is_binary(json) -> decode_list(json)
        _ -> []
      end

    standard =
      for {key, kind} <- @flash_kinds, msg = Map.get(flash, key), is_binary(msg) and msg != "" do
        %{"title" => msg, "kind" => kind, "_k" => "flash:#{key}:#{:erlang.phash2(msg)}"}
      end

    case from_key ++ standard do
      [] -> nil
      list -> Jason.encode!(list)
    end
  end

  defp flash_json(_), do: nil

  defp decode_list(json) do
    case Jason.decode(json) do
      {:ok, list} when is_list(list) -> list
      _ -> []
    end
  end

  # ---------------------------------------------------------------------------
  # Server API
  # ---------------------------------------------------------------------------

  @doc """
  Leaves a toast in the flash (survives a redirect). Works on a `Plug.Conn` and on a socket.

      conn |> put_toast("Saved", color: "success") |> redirect(to: "/")
  """
  def put_toast(conn_or_socket, message, opts \\ [])

  def put_toast(%Plug.Conn{} = conn, message, opts) do
    json = append_flash(conn.assigns[:flash], toast_payload(message, opts))
    Phoenix.Controller.put_flash(conn, @flash_key, json)
  end

  def put_toast(%LiveView.Socket{} = socket, message, opts) do
    json = append_flash(socket.assigns[:flash], toast_payload(message, opts))
    LiveView.put_flash(socket, @flash_key, json)
  end

  defp append_flash(flash, payload) do
    existing =
      case flash && Map.get(flash, @flash_key) do
        json when is_binary(json) -> decode_list(json)
        _ -> []
      end

    Jason.encode!(existing ++ [payload])
  end

  @doc """
  Pushes a toast to the page at once. The message is the title, or pass `title:` in the options.

      send_toast(socket, "Copied", color: "info")
      send_toast(socket, id: "x", kind: :loading, title: "Working…")
  """
  def send_toast(socket, message_or_opts, opts \\ [])

  def send_toast(%LiveView.Socket{} = socket, opts, []) when is_list(opts),
    do: push(socket, "show", toast_payload(nil, opts))

  def send_toast(%LiveView.Socket{} = socket, message, opts),
    do: push(socket, "show", toast_payload(message, opts))

  @doc "Changes only the given options of the toast `id`, keeping the rest."
  def update_toast(%LiveView.Socket{} = socket, id, opts) do
    push(socket, "update", Map.put(normalize(opts), "id", to_string(id)))
  end

  @doc """
  Removes a toast. On a socket it pushes to the page; on a `%JS{}` (or alone) it is the browser
  command (see `dismiss_toast/1`).
  """
  def dismiss_toast(%LiveView.Socket{} = socket, id),
    do: push(socket, "dismiss", %{"id" => to_string(id)})

  def dismiss_toast(%JS{} = js, id), do: dismiss_js(js, id)

  @doc "Removes every toast of the page."
  def clear_toasts(%LiveView.Socket{} = socket), do: push(socket, "clear", %{})

  defp push(socket, op, payload),
    do: LiveView.push_event(socket, @event, Map.put(payload, "op", op))

  # ---------------------------------------------------------------------------
  # Browser commands
  # ---------------------------------------------------------------------------

  @doc """
  JS command that shows a toast in the browser, with no round trip.

      <button phx-click={show_toast("Copied", color: "info")}>Copy</button>

  Takes the options of `send_toast/3` plus `to:` (the toaster selector, `"#ledger-toaster"`).
  """
  def show_toast(message, opts \\ [])

  def show_toast(%JS{} = js, message) when is_binary(message), do: show_toast(js, message, [])
  def show_toast(message, opts) when is_list(opts), do: show_toast(%JS{}, message, opts)

  def show_toast(%JS{} = js, message, opts) do
    {to, opts} = Keyword.pop(opts, :to, "#" <> @default_toaster)
    payload = message |> toast_payload(opts) |> Map.put("op", "show")
    JS.dispatch(js, @event, to: to, detail: payload)
  end

  @doc "JS command that removes the toast `id` in the browser."
  def dismiss_toast(id) when is_binary(id), do: dismiss_js(%JS{}, id)

  defp dismiss_js(js, id),
    do:
      JS.dispatch(js, @event,
        to: "#" <> @default_toaster,
        detail: %{"op" => "dismiss", "id" => to_string(id)}
      )

  @doc false
  def toast_payload(message, opts) do
    payload = normalize(opts)
    payload = if message, do: Map.put_new(payload, "title", to_string(message)), else: payload
    Map.put_new(payload, "id", "toast-" <> Integer.to_string(System.unique_integer([:positive])))
  end

  @doc false
  def normalize(opts) do
    for {key, value} <- opts, to_string(key) in @toast_keys, into: %{} do
      key = to_string(key)
      {key, normalize_value(key, value)}
    end
    |> progress_as_value()
    |> single_action()
    |> icon_shapes()
  end

  # The hook only knows a handful of icons; the shapes of the one a toast names (`icon:`) travel with it.
  defp icon_shapes(%{"icon" => name} = payload) when is_binary(name) and name != "" do
    assigns = %{name: name}

    html =
      ~H|<.icon name={@name} size="md" />|
      |> Phoenix.HTML.Safe.to_iodata()
      |> IO.iodata_to_binary()

    case svg_inner(html) do
      shapes when shapes not in [nil, ""] -> Map.put(payload, "icon_shapes", shapes)
      _ -> payload
    end
  end

  defp icon_shapes(payload), do: payload

  # What `<svg[^>]*>(.*)</svg>` captured: from the `>` that closes the first `<svg` to the last `</svg>`.
  defp svg_inner(html) do
    with {start, _} <- :binary.match(html, "<svg"),
         rest = binary_part(html, start, byte_size(html) - start),
         {gt, 1} <- :binary.match(rest, ">"),
         [_ | _] = closes <- :binary.matches(rest, "</svg>"),
         {last, _} = List.last(closes),
         true <- last > gt do
      binary_part(rest, gt + 1, last - gt - 1)
    else
      _ -> nil
    end
  end

  # `action:` is one action (a map or a keyword); it joins `actions` (first)
  defp single_action(%{"action" => action} = payload) do
    payload |> Map.delete("action") |> Map.update("actions", [action], &[action | &1])
  end

  defp single_action(payload), do: payload

  # `progress` is the name the apps use; the toast draws it as `value`
  defp progress_as_value(%{"progress" => progress} = payload),
    do: payload |> Map.delete("progress") |> Map.put_new("value", progress)

  defp progress_as_value(payload), do: payload

  defp normalize_value("actions", value), do: Enum.map(value, &normalize_action/1)
  defp normalize_value("action", value), do: normalize_action(value)
  defp normalize_value(_key, value), do: norm(value)

  defp normalize_action(action) do
    for {key, value} <- action, to_string(key) in @action_keys, into: %{} do
      key = to_string(key)
      {key, if(key == "js", do: LedgerUI.Helpers.js_json(value), else: norm(value))}
    end
    |> drop_unsafe_links()
  end

  # `navigate`/`patch` only take a path of this site; anything else is dropped (the hook checks again).
  defp drop_unsafe_links(action) do
    Enum.reduce(~w(navigate patch), action, fn key, acc ->
      case acc do
        %{^key => value} -> if local_path?(value), do: acc, else: Map.delete(acc, key)
        _ -> acc
      end
    end)
  end

  defp local_path?("/" <> rest = path) when is_binary(path) do
    not String.starts_with?(rest, "/") and not String.contains?(path, "\\") and
      not control_char?(path)
  end

  defp local_path?(_), do: false

  defp control_char?(<<c, _::binary>>) when c <= 0x1F or c == 0x7F, do: true
  defp control_char?(<<_, rest::binary>>), do: control_char?(rest)
  defp control_char?(<<>>), do: false

  defp norm(:infinity), do: "infinity"
  defp norm(v) when v in [true, false, nil], do: v
  defp norm(v) when is_atom(v), do: Atom.to_string(v)
  defp norm(v), do: v

  # ---------------------------------------------------------------------------
  # toast_card
  # ---------------------------------------------------------------------------

  @kinds ~w(neutral primary success warning error info)

  attr :id, :string, default: nil

  attr :tone, :string,
    default: "light",
    values: ~w(light dark),
    doc:
      "Compatibility: `dark` no longer darkens the card; it has the same light surface (`bg-panel`, `border-line-strong`, ink text) as `light`, by tokens, in both themes."

  attr :kind, :string, default: "neutral", values: @kinds
  attr :icon, :string, default: nil
  attr :title, :string, required: true
  attr :description, :string, default: nil

  attr :clamp, :any,
    default: 2,
    doc:
      "Lines of the description before it is cut with an ellipsis and a \"Show more\" button appears " <>
        "(`1..6`, an integer; `false`: never cut). The whole text is always in the DOM. The `:action` slot waits " <>
        "for the card to open while the text is really cut."

  attr :more_label, :string,
    default: nil,
    doc: "Text of the button that opens the card (default: \"Show more\")."

  attr :less_label, :string,
    default: nil,
    doc: "Text of the button that closes it (default: \"Show less\")."

  attr :dismissible, :boolean, default: true
  attr :close_label, :string, default: nil
  attr :on_dismiss, :any, default: nil
  attr :busy, :boolean, default: false

  attr :busy_label, :string,
    default: nil,
    doc: "Accessible name of the spinner (none when `nil`)."

  attr :progress, :integer, default: nil
  attr :progress_state, :string, default: "run", values: ~w(run done fail)

  attr :progress_loop, :boolean,
    default: false,
    doc:
      "Demo: the fill and the % go from 4 to 100 by themselves, in a 5s loop (`lu-fill`/`lu-pct`); it wins over `progress`."

  attr :steps, :integer,
    default: nil,
    doc: "Number of steps: draws one segment per step under the text (the hook's `steps`)."

  attr :step, :integer,
    default: 0,
    doc: "Steps done; the next segment is the current one (violet, pulsing). `steps` is required."

  attr :steps_loop, :boolean,
    default: false,
    doc: "Demo: the segments advance by themselves, in a 6s loop (up to 5 steps)."

  attr :aura, :string, default: nil, values: [nil, "", "spin", "dual", "glow"]
  attr :aura_tone, :string, default: "accent", values: ~w(accent ai info pos warn neg violet)
  attr :aura_width, :string, default: "default", values: ~w(xs sm default lg)
  attr :aura_shadow, :boolean, default: true

  attr :aura_style, :string,
    default: nil,
    doc: "Inline style of the aura wrapper (e.g. a fixed width); it is full width by default."

  attr :class, :any, default: nil
  attr :rest, :global

  slot :action, doc: "Buttons between the text and the close button."
  slot :icon_tile, doc: "Replaces the icon inside the tile."

  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  def toast_card(assigns) do
    changed0 = assigns.__changed__

    assigns =
      I18n.texts(assigns,
        close_label: "common.close",
        more_label: "toast.more",
        less_label: "toast.less"
      )

    loop? = assigns.progress_loop
    assigns = if loop?, do: assign(assigns, :progress, nil), else: assigns
    state = if assigns.progress || loop?, do: assigns.progress_state
    aura? = assigns.aura not in [nil, ""]
    dark? = assigns.tone == "dark"
    kind = card_kind(state, assigns.kind)
    aura_parts = Aura.parts()

    assigns =
      assigns
      |> assign(
        :classes,
        cx([
          @card,
          if(kind == "neutral", do: @card_flat, else: @card_bar),
          LedgerUI.Color.vars(kind),
          if(state == "fail",
            do: [@card_fail, "text-ink"],
            else: if(dark?, do: @card_dark, else: @card_light)
          )
        ])
      )
      |> assign(:tile_cls, [
        @tile,
        if(dark?, do: @tile_dark, else: @tile_light),
        tile_fill(state, assigns) && @tile_filling
      ])
      |> assign(:clamp_n, clamp_lines(assigns.clamp, assigns.description))
      |> assign(:desc_cls, if(dark?, do: @desc_dark, else: @desc_light))
      |> assign(:more_cls, @more)
      |> assign(:more_id, more_id(assigns))
      |> assign(:body_cls, @body)
      |> assign(:close_cls, @close)
      |> assign(:tile_fill_cls, @tile_fill)
      |> assign(:segs, segs(assigns))
      |> assign(:segs_cls, @segs)
      |> assign(:pct_cls, [
        @pct,
        if(state == "done", do: "text-pos"),
        loop? && state == "run" && @pct_loop
      ])
      |> assign(:state, state)
      |> assign(:aura?, aura?)
      |> assign(:fill, fill(state, assigns.progress, loop?))
      |> assign(:tile_level, tile_fill(state, assigns))
      |> assign(:spin, assigns.busy or (state == "run" and !tile_fill(state, assigns)))
      |> assign(:pct, pct(state, assigns.progress, loop?))
      |> assign(
        :aura_classes,
        cx([
          aura_parts.base,
          @aura_w <> " [--r:13px]",
          aura_parts.modes[assigns.aura],
          aura_parts.tones[assigns.aura_tone],
          aura_parts.widths[assigns.aura_width],
          assigns.aura_shadow && aura_parts.shadow
        ])
      )
      |> assign(:dismiss_js, dismiss_card(assigns, aura?))

    # `state` is read from `progress`, `progress_state` and `progress_loop`; the pieces that are
    # constants (`body_cls`, `close_cls`...) have no source and go with the first render only.
    # `close_label` is not listed: `I18n.texts/3` already marks it when `locale` changes.
    assigns =
      settle(assigns, changed0,
        classes: [:kind, :tone, :progress, :progress_state, :progress_loop],
        tile_cls: [:tone, :progress, :progress_state, :progress_loop, :icon, :icon_tile],
        clamp_n: [:clamp, :description],
        desc_cls: [:tone],
        more_cls: [],
        more_id: [:id, :description, :title, :kind],
        body_cls: [],
        close_cls: [],
        tile_fill_cls: [],
        segs: [:steps, :step, :steps_loop],
        segs_cls: [],
        pct_cls: [:progress, :progress_state, :progress_loop],
        state: [:progress, :progress_state, :progress_loop],
        aura?: [:aura],
        fill: [:progress, :progress_state, :progress_loop],
        tile_level: [:progress, :progress_state, :progress_loop, :icon, :icon_tile],
        spin: [:busy, :progress, :progress_state, :progress_loop, :icon, :icon_tile],
        pct: [:progress, :progress_state, :progress_loop],
        aura_classes: [:aura, :aura_tone, :aura_width, :aura_shadow],
        dismiss_js: [:dismissible, :on_dismiss, :aura]
      )

    ~H"""
    <span :if={@aura?} data-part="toast-aura" class={@aura_classes} style={@aura_style}>
      <.toast_card_body
        action={@action}
        body_cls={@body_cls}
        busy_label={@busy_label}
        class={@class}
        classes={@classes}
        close_cls={@close_cls}
        close_label={@close_label}
        clamp_n={@clamp_n}
        desc_cls={@desc_cls}
        description={@description}
        dismiss_js={@dismiss_js}
        dismissible={@dismissible}
        fill={@fill}
        icon={@icon}
        icon_tile={@icon_tile}
        id={@id}
        less_label={@less_label}
        more_cls={@more_cls}
        more_id={@more_id}
        more_label={@more_label}
        pct={@pct}
        pct_cls={@pct_cls}
        rest={@rest}
        segs={@segs}
        segs_cls={@segs_cls}
        spin={@spin}
        step={@step}
        steps={@steps}
        tile_cls={@tile_cls}
        tile_fill_cls={@tile_fill_cls}
        tile_level={@tile_level}
        title={@title}
      />
    </span>
    <.toast_card_body
      :if={!@aura?}
      action={@action}
      body_cls={@body_cls}
      busy_label={@busy_label}
      class={@class}
      classes={@classes}
      close_cls={@close_cls}
      close_label={@close_label}
      clamp_n={@clamp_n}
      desc_cls={@desc_cls}
      description={@description}
      dismiss_js={@dismiss_js}
      dismissible={@dismissible}
      fill={@fill}
      icon={@icon}
      icon_tile={@icon_tile}
      id={@id}
      less_label={@less_label}
      more_cls={@more_cls}
      more_id={@more_id}
      more_label={@more_label}
      pct={@pct}
      pct_cls={@pct_cls}
      rest={@rest}
      segs={@segs}
      segs_cls={@segs_cls}
      spin={@spin}
      step={@step}
      steps={@steps}
      tile_cls={@tile_cls}
      tile_fill_cls={@tile_fill_cls}
      tile_level={@tile_level}
      title={@title}
    />
    """
  end

  @seg_loop %{
    1 => "animate-[lu-seg_6s_steps(1)_infinite]",
    2 => "animate-[lu-seg2_6s_steps(1)_infinite]",
    3 => "animate-[lu-seg3_6s_steps(1)_infinite]",
    4 => "animate-[lu-seg4_6s_steps(1)_infinite]",
    5 => "animate-[lu-seg5_6s_steps(1)_infinite]"
  }

  # the segments of a stepped card: a list of `class` (nil when the card has no steps)
  # constants of the card's template: functions with no assign, so a patch does not send them again
  defp clamp_cls(n), do: @clamp_lines[n]
  defp more_chevron, do: @more_chevron
  defp actions_cls, do: @actions

  # the lines a description is cut in (`nil`: it is not: no `clamp`, or nothing to cut)
  defp clamp_lines(n, description)
       when is_integer(n) and n in 1..6 and is_binary(description) and description != "",
       do: n

  defp clamp_lines(_clamp, _description), do: nil

  # the `phx-hook` of the "Show more" button needs an id: the card's, or one made of the description
  defp more_id(%{id: id}) when is_binary(id) and id != "", do: id <> "-more"

  defp more_id(%{description: description} = assigns),
    do:
      "toast-more-" <>
        Integer.to_string(:erlang.phash2({description, assigns[:title], assigns[:kind]}))

  defp segs(%{steps: n}) when not is_integer(n) or n < 1, do: nil

  defp segs(%{steps: n, step: step, steps_loop: loop?}) do
    for i <- 1..n do
      cond do
        loop? and Map.has_key?(@seg_loop, i) -> [@seg, @seg_loop[i]]
        i <= step -> @seg_done
        i == step + 1 -> @seg_cur
        true -> @seg
      end
    end
  end

  # the type icon of a card in progress: the tile's background fills (instead of the spinning ring)
  defp tile_fill("run", %{icon: icon, icon_tile: [], progress: p})
       when is_binary(icon) and is_integer(p),
       do: "transform:scaleY(#{scale(p)})"

  defp tile_fill(_, _), do: nil

  defp card_kind("done", _), do: "success"
  defp card_kind("fail", _), do: "error"
  defp card_kind(_, kind), do: kind

  # the fill behind the card: `{class, style}` (the width is a value, so it is a style)
  defp fill(nil, _, _), do: nil

  defp fill("run", _, true),
    do: {[@fill_loop, @fill_run], "transform:scaleX(.04)"}

  defp fill("run", p, _), do: {[@fill, @fill_run], "transform:scaleX(#{scale(p)})"}
  defp fill("done", _, _), do: {[@fill, @fill_done], "transform:none"}
  defp fill("fail", _, _), do: nil

  # `.42`, `1`: the fill's scale, without the leading zero.
  defp scale(p) do
    case Float.round(max(0, min(100, p)) / 100, 2) do
      1.0 -> "1"
      f -> f |> Float.to_string() |> String.replace_prefix("0.", ".")
    end
  end

  # in the loop the number is a counter drawn by CSS (`--n` runs from 4 to 100)
  defp pct("run", _, true), do: ""
  defp pct("run", p, _), do: "#{p}%"
  defp pct("done", _, _), do: "100%"
  defp pct(_, _, _), do: nil

  defp dismiss_card(%{dismissible: false}, _), do: nil

  defp dismiss_card(%{on_dismiss: on_dismiss}, aura?) do
    hide =
      JS.hide(
        to: {:closest, if(aura?, do: "[data-part=toast-aura]", else: "[data-part=toast-card]")}
      )

    case on_dismiss do
      %JS{} = js -> JS.concat(hide, js)
      _ -> hide
    end
  end

  # `**bold**` becomes `<b>bold</b>` (as the hook's `rich()`); the rest is escaped by HEEx, never `raw/1`.
  defp rich(text) do
    assigns = %{
      parts:
        for part <- Regex.split(~r/\*\*(.+?)\*\*/, to_string(text), include_captures: true) do
          case Regex.run(~r/\A\*\*(.+?)\*\*\z/, part) do
            [_, bold] -> {:b, bold}
            _ -> {:text, part}
          end
        end
    }

    ~H"""
    <%= for {kind, part} <- @parts do %>
      <b :if={kind == :b}>{part}</b>
      <%= if kind == :text do %>
        {part}
      <% end %>
    <% end %>
    """
  end

  defp toast_card_body(assigns) do
    ~H"""
    <div data-part="toast-card" id={@id} class={[@classes, @class]} {@rest}>
      <span :if={@fill} data-part="toast-fill" class={elem(@fill, 0)} style={elem(@fill, 1)}></span>
      <span :if={@icon || @icon_tile != []} data-part="toast-tile" class={@tile_cls}>
        <span
          :if={@tile_level}
          data-part="toast-tile-fill"
          class={@tile_fill_cls}
          style={@tile_level}
        ></span>{if @icon_tile == [], do: icon_tag(@icon), else: render_slot(@icon_tile)}
      </span>
      <div data-part="toast-body" class={@body_cls}>
        <b class="truncate" data-part="toast-title">{@title}</b>
        <%= if @description do %>
          <span
            data-part="toast-description"
            data-clamp={@clamp_n}
            class={[@desc_cls, clamp_cls(@clamp_n)]}
          >{rich(@description)}</span>
          <button
            :if={@clamp_n}
            id={@more_id}
            type="button"
            data-part="toast-more"
            data-more={@more_label}
            data-less={@less_label}
            aria-expanded="false"
            phx-hook="LedgerUI.ToastMore"
            class={@more_cls}
          >
            <span data-part="toast-more-label">{@more_label}</span>
            <.icon name="chevron-down" class={more_chevron()} />
          </button>
        <% end %>
        <div
          :if={@segs}
          data-part="toast-segs"
          class={@segs_cls}
          role="progressbar"
          aria-label={@title}
          aria-valuemin="0"
          aria-valuemax={@steps}
          aria-valuenow={@step}
        >
          <i :for={cls <- @segs} data-part="toast-seg" class={cls}></i>
        </div>
      </div>
      <div :if={@action != []} data-part="toast-actions" class={actions_cls()}>
        {render_slot(@action)}
      </div>
      <.spinner
        :if={@spin}
        variant="border"
        size="sm"
        color="primary"
        label={@busy_label}
        class="self-center"
      />
      <span :if={@pct} data-part="toast-pct" class={@pct_cls}>{@pct}</span>
      <button
        :if={@dismissible}
        type="button"
        data-part="toast-close"
        class={@close_cls}
        aria-label={@close_label}
        phx-click={@dismiss_js}
      >
        <.icon name="x" size="sm" />
      </button>
    </div>
    """
  end

  defp icon_tag(name) do
    assigns = %{name: name}
    ~H|<.icon name={@name} size="md" />|
  end

  # ---------------------------------------------------------------------------
  # status_toast
  # ---------------------------------------------------------------------------

  attr :state, :string, default: "run", values: ~w(run queue ok err warn)

  attr :status, :string,
    default: nil,
    values: [nil, "run", "queue", "ok", "err", "warn"],
    doc: "The same as `state`; it wins when given."

  attr :percent, :integer,
    default: nil,
    doc:
      "The real level (0..100) of a running toast: the water of the lead rises to it (500ms) and \"64%\" is written " <>
        "after the message. Without it the water fills by itself, in a loop."

  attr :look, :string,
    default: "default",
    values: ~w(default board),
    doc:
      "`board`: the white card of the app boards (icon or dot, title, dimmed `description`, the action as a bold link)."

  attr :icon, :string, default: nil, doc: "The icon of the `board` look (the dot when `nil`)."
  attr :description, :string, default: nil, doc: "The dimmed second line of the `board` look."

  attr :clamp, :any,
    default: 2,
    doc:
      "Lines of the message before it is cut with an ellipsis and a \"Show more\" button appears beside it " <>
        "(`1..6`, an integer; `false`: never cut). The whole text is always in the DOM. Not in the `board` look."

  attr :more_label, :string,
    default: nil,
    doc: "Text of the button that opens the toast (default: \"Show more\")."

  attr :less_label, :string,
    default: nil,
    doc: "Text of the button that closes it (default: \"Show less\")."

  attr :locale, :string,
    default: nil,
    doc:
      "`\"en\"` or `\"pt_BR\"`; default: the process locale, the app config, `\"en\"` (see `LedgerUI.I18n`)."

  attr :class, :any, default: nil

  attr :rest, :global,
    include: ~w(action action_variant),
    doc:
      "`title=\"...\"` is the message when there is no inner block; `action=\"Cancel\"` is a text button after it " <>
        "(the `:action` slot takes real ones); `action_variant=\"ghost\"` draws it as text only, without a background."

  slot :action do
    attr :ghost, :boolean
    attr :variant, :string, doc: "`\"ghost\"`: text only, no background (the same as `ghost`)."
    attr :on_click, :any
    attr :id, :string
    attr :href, :string
    attr :navigate, :string
    attr :patch, :string
  end

  slot :inner_block

  def status_toast(%{look: "board"} = assigns) do
    {title, rest} = Map.pop(assigns.rest, :title)
    {_action, rest} = Map.pop(rest, :action)

    assigns =
      assigns
      |> assign(:state, assigns.status || assigns.state)
      |> assign(:attrs, Map.put_new(rest, :role, "status"))
      |> assign(:title_text, title)
      |> assign(:board, @board)
      |> assign(:board_text, @board_text)
      |> assign(:board_title, @board_title)
      |> assign(:board_desc, @board_desc)
      |> assign(:board_act, @board_act)
      |> assign(:icon_cls, [
        @board_icon,
        @board_tone[assigns.status || assigns.state] || @board_tone["ok"]
      ])
      |> assign(:dot_ok, @dot <> " " <> @dot_ok)
      |> assign(:dot_err, @dot <> " " <> @dot_err)
      |> assign(:dot_warn, @dot <> " " <> @dot_warn)

    ~H"""
    <div data-part="status-toast" data-look="board" class={[@board, @class]} {@attrs}>
      <.icon :if={@icon} name={@icon} class={@icon_cls} />
      <span :if={!@icon && @state not in ["err", "warn"]} data-part="status-toast-dot" class={@dot_ok}></span>
      <span :if={!@icon && @state == "err"} data-part="status-toast-dot" class={@dot_err}></span>
      <span :if={!@icon && @state == "warn"} data-part="status-toast-dot" class={@dot_warn}></span>
      <span data-part="status-toast-msg" class={@board_text}>
        <span class={@board_title}>
          {if blank_slot?(@inner_block), do: @title_text, else: render_slot(@inner_block)}
        </span>
        <span :if={@description} class={@board_desc}>{rich(@description)}</span>
      </span>
      <%= for a <- @action do %>
        <a
          :if={a[:href] || a[:navigate] || a[:patch]}
          id={a[:id]}
          data-part="status-toast-action"
          class={@board_act}
          {LedgerUI.LinkAttrs.resolve(href: a[:href], navigate: a[:navigate], patch: a[:patch])}
        >
          {render_slot(a)}
        </a>
        <button
          :if={!(a[:href] || a[:navigate] || a[:patch])}
          id={a[:id]}
          type="button"
          data-part="status-toast-action"
          class={@board_act}
          phx-click={click(a[:on_click])}
        >
          {render_slot(a)}
        </button>
      <% end %>
    </div>
    """
  end

  def status_toast(assigns) do
    changed0 = assigns.__changed__

    assigns =
      I18n.texts(assigns, more_label: "toast.more", less_label: "toast.less")

    {title, rest} = Map.pop(assigns.rest, :title)
    {action_rest, rest} = Map.pop(rest, :action)
    {action_variant, rest} = Map.pop(rest, :action_variant)
    # `action` is a slot; the string form is left in the assigns by Phoenix
    {action, actions} =
      case assigns.action do
        text when is_binary(text) -> {text, []}
        list when is_list(list) -> {action_rest, list}
        _ -> {action_rest, []}
      end

    assigns = assign(assigns, state: assigns.status || assigns.state, action: actions)

    assigns =
      assigns
      |> assign(:attrs, Map.put_new(rest, :role, "status"))
      |> assign(:title_text, title)
      |> assign(:action_text, action)
      |> assign(:action_ghost?, to_string(action_variant) == "ghost")
      |> assign(:custom_msg?, !LedgerUI.Components.Modal.Support.blank?(assigns.inner_block))
      |> assign(:stoast, @stoast)
      |> assign(:msg_cls, @msg)
      |> assign(:clamp_n, status_clamp(assigns.clamp, rest, title, assigns.inner_block))
      |> assign(:more_id, status_more_id(rest, title, assigns.inner_block))
      |> assign(:more_cls, @more)
      |> assign(:act, @act)
      |> assign(:act_ghost, @act_ghost)
      |> assign(:lead, lead(assigns.state, assigns.percent))
      |> assign(:liquid, @st_liquid)
      |> assign(:st_pct, @st_pct)
      |> assign(:dot_ok, @ball <> " " <> @ball_ok)
      |> assign(:dot_err, @ball <> " " <> @ball_err)
      |> assign(:dot_warn, @ball <> " " <> @ball_warn)

    # A new message or action text does not send the classes again.
    assigns =
      settle(assigns, changed0,
        attrs: [:rest],
        title_text: [:rest],
        action_text: [:rest, :action],
        action_ghost?: [:rest],
        custom_msg?: [:inner_block],
        stoast: [],
        msg_cls: [],
        clamp_n: [:clamp, :rest, :inner_block],
        more_id: [:rest],
        more_cls: [],
        act: [],
        act_ghost: [],
        lead: [:state, :status, :percent],
        liquid: [],
        st_pct: [],
        dot_ok: [],
        dot_err: [],
        dot_warn: []
      )

    ~H"""
    <div data-part="status-toast" class={[@stoast, @class]} {@attrs}>
      <span
        :if={@state in ["run", "queue"]}
        data-part="status-toast-lead"
        class={elem(@lead, 0)}
        {lead_attrs(@lead)}
      ><i :if={@state == "run"} data-part="status-toast-liquid" class={@liquid}></i></span>
      <span :if={@state == "ok"} data-part="status-toast-dot" class={@dot_ok}></span>
      <span :if={@state == "err"} data-part="status-toast-dot" class={@dot_err}></span>
      <span :if={@state == "warn"} data-part="status-toast-dot" class={@dot_warn}></span>
      <span
        data-part="status-toast-msg"
        data-clamp={@clamp_n}
        class={[@msg_cls, clamp_cls(@clamp_n)]}
      >{if @custom_msg?,
        do: render_slot(@inner_block),
        else: @title_text}</span>
      <button
        :if={@clamp_n}
        id={@more_id}
        type="button"
        data-part="toast-more"
        data-more={@more_label}
        data-less={@less_label}
        aria-expanded="false"
        phx-hook="LedgerUI.ToastMore"
        class={@more_cls}
      ><span data-part="toast-more-label">{@more_label}</span></button>
      <span :if={@state == "run" and @percent} data-part="status-toast-pct" class={@st_pct}>{@percent}%</span>
      <button
        :if={@action_text}
        type="button"
        data-part="status-toast-action"
        class={if @action_ghost? or @state in ["run", "queue"], do: @act_ghost, else: @act}
      >{@action_text}</button>
      <%= for a <- @action do %>
        <a
          :if={a[:href] || a[:navigate] || a[:patch]}
          id={a[:id]}
          data-part="status-toast-action"
          class={if ghost?(a), do: @act_ghost, else: @act}
          {LedgerUI.LinkAttrs.resolve(href: a[:href], navigate: a[:navigate], patch: a[:patch])}
        >
          {render_slot(a)}
        </a>
        <button
          :if={!(a[:href] || a[:navigate] || a[:patch])}
          id={a[:id]}
          type="button"
          data-part="status-toast-action"
          class={if ghost?(a), do: @act_ghost, else: @act}
          phx-click={click(a[:on_click])}
        >
          {render_slot(a)}
        </button>
      <% end %>
    </div>
    """
  end

  # the status toast cuts its message too; the button is there from the start (the hook hides it when the text fits),
  # so a message it cannot know (a slot) gets one as well. Without an `id` the button's is made of the `title`:
  # give an `id` to two toasts with the same title and the same message
  defp status_clamp(n, _rest, _title, _inner) when is_integer(n) and n in 1..6, do: n
  defp status_clamp(_n, _rest, _title, _inner), do: nil

  defp status_more_id(%{id: id}, _title, _inner) when is_binary(id) and id != "",
    do: id <> "-more"

  # a slot message is told apart by its call site (the fingerprint of its markup, or the code of its function:
  # not the values it closes over, which change with the caller's assigns and would make the id disagree with
  # the change tracking)
  defp status_more_id(_rest, title, inner),
    do: "toast-more-" <> Integer.to_string(:erlang.phash2({title, slot_site(inner)}))

  defp slot_site([%{inner_block: %Phoenix.LiveView.Rendered{fingerprint: fp}} | _]), do: fp

  defp slot_site([%{inner_block: fun} | _]) when is_function(fun) do
    for key <- [:module, :new_index, :new_uniq], do: elem(:erlang.fun_info(fun, key), 1)
  end

  defp slot_site(_), do: nil

  # the water of a running toast fills by itself, unless the level is known (`percent`)
  defp lead_attrs({_, nil}), do: %{}
  defp lead_attrs({_, style}), do: %{style: style}

  defp lead("queue", _), do: {@st_queue, nil}
  defp lead("run", nil), do: {@st <> " " <> @st_auto, nil}

  defp lead("run", percent),
    do: {@st <> " " <> @st_set, "--lu-stp:#{max(0, min(100, percent))}%"}

  defp lead(_, _), do: {@st, nil}

  defp blank_slot?(slot), do: LedgerUI.Components.Modal.Support.blank?(slot)

  defp ghost?(a), do: !!a[:ghost] or to_string(a[:variant]) == "ghost"

  defp click(nil), do: nil
  defp click(%JS{} = js), do: js
  defp click(event) when is_binary(event), do: JS.push(event)

  # ---------------------------------------------------------------------------
  # toast_loop
  # ---------------------------------------------------------------------------

  @loop_stack [
    "animate-[lu-ts1_9s_cubic-bezier(.3,.7,.4,1)_infinite] motion-reduce:animate-none",
    "animate-[lu-ts2_9s_cubic-bezier(.3,.7,.4,1)_infinite] opacity-0 motion-reduce:animate-none",
    "animate-[lu-ts3_9s_cubic-bezier(.3,.7,.4,1)_infinite] opacity-0 motion-reduce:animate-none"
  ]
  @loop_swap [
    "animate-[lu-swapa_5s_ease_infinite] motion-reduce:animate-none",
    "animate-[lu-swapb_5s_ease_infinite] opacity-0 motion-reduce:animate-none"
  ]

  attr :mode, :string,
    default: "stack",
    values: ~w(stack swap),
    doc:
      "`stack`: up to three toasts come in one after the other and pile up (9s loop); `swap`: the first one " <>
        "(a loading toast) gives way to the second (its answer), in the same place (5s loop)."

  attr :class, :any, default: nil
  attr :rest, :global

  slot :toast,
    required: true,
    doc:
      "A toast (`toast_card/1`, `status_toast/1`...): three at most for `stack`, two for `swap`."

  @doc """
  The loop of the toaster, for docs and design reviews (CSS only, no hook, no behaviour): the toasts
  of the `:toast` slots enter and pile up (`mode="stack"`) or swap in place (`mode="swap"`).

      <.toast_loop mode="swap" class="w-[400px]">
        <:toast><.toast_card kind="primary" icon="sparkles" title="Issuing NF-e…" busy /></:toast>
        <:toast><.toast_card kind="success" icon="check-circle" title="NF-e authorised" /></:toast>
      </.toast_loop>
  """
  def toast_loop(%{mode: "swap"} = assigns) do
    assigns = assign(assigns, :anims, Enum.zip(assigns.toast, @loop_swap))

    ~H"""
    <div
      data-part="toast-loop"
      data-mode="swap"
      class={["grid *:col-start-1 *:row-start-1", @class]}
      {@rest}
    >
      <div :for={{toast, anim} <- @anims} data-part="toast-loop-slot" class={anim}>
        {render_slot(toast)}
      </div>
    </div>
    """
  end

  def toast_loop(assigns) do
    assigns = assign(assigns, :anims, Enum.zip(Enum.take(assigns.toast, 3), @loop_stack))

    ~H"""
    <div data-part="toast-loop" data-mode="stack" class={["relative h-24", @class]} {@rest}>
      <div
        :for={{toast, anim} <- @anims}
        data-part="toast-loop-slot"
        class={["absolute inset-x-0 bottom-0", anim]}
      >
        {render_slot(toast)}
      </div>
    </div>
    """
  end
end
