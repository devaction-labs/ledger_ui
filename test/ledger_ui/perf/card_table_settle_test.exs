defmodule LedgerUI.Perf.CardTableSettleTest do
  # `card_table/1` and the `:back` of `kpi_card/1` hand the template values derived from the attrs.
  # Each one is settled on the attrs it reads (`LedgerUI.Helpers.settle/3`), so a new `meta`, a new
  # toolbar or a new formula sends only that text. And whatever the table inside the card reads
  # (`size` and `head` for its header...) must reach it: a stale page is the failure to look for.
  use ExUnit.Case, async: true
  use Phoenix.Component
  use LedgerUI

  import LedgerUI.DiffCase

  defp ct(assigns) do
    ~H"""
    <.card_table
      id="ct"
      rows={@rows}
      row_id={&"r-#{&1.id}"}
      title={@title}
      meta={@meta}
      description={@desc}
      size={@size}
      head={@head}
      shape={@shape}
      bordered={@bordered}
      variant={@variant}
    >
      <:toolbar><span>{@q}</span></:toolbar>
      <:col :let={r} label="ID">{r.id}</:col>
      <:col :let={r} label="Name">{r.name}</:col>
      <:foot>{@foot}</:foot>
    </.card_table>
    """
  end

  # `variant="flat"` is in a card only with a title, `:top`, `:actions` or `:foot`.
  defp ct_flat(assigns) do
    ~H"""
    <.card_table id="ct" rows={@rows} variant="flat" title={@title} size={@size}>
      <:top :if={@top}>{@top}</:top>
      <:actions :if={@actions}>{@actions}</:actions>
      <:col :let={r} label="ID">{r.id}</:col>
      <:foot :if={@foot}>{@foot}</:foot>
    </.card_table>
    """
  end

  defp kpi_back(assigns) do
    ~H"""
    <.kpi_card id={@id} label={@l} value={@v} delta={@d} trend="up" class={@c} locale={@loc}>
      <:back title={@bt} source={@bs} updated_at={@u}>
        <dt>Formula</dt><dd>{@f}</dd>
      </:back>
    </.kpi_card>
    """
  end

  @rows [%{id: 1, name: "a"}, %{id: 2, name: "b"}]

  @card %{
    rows: @rows,
    title: "T",
    meta: "2",
    desc: "d",
    q: "",
    foot: "f",
    size: "md",
    head: nil,
    shape: "rounded",
    bordered: true,
    variant: "rows"
  }

  @kpi %{
    id: "k1",
    l: "MRR",
    v: "1",
    d: "+1%",
    c: nil,
    loc: nil,
    bt: "How",
    bs: "Billing",
    u: "now",
    f: "sum"
  }

  describe "card_table: every source reaches the page" do
    test "size md" do
      each_source(&ct/1, @card,
        title: "U",
        meta: "3",
        desc: "e",
        q: "x",
        foot: "g",
        bordered: false,
        head: "compact",
        size: "canvas",
        variant: "flat",
        rows: tl(@rows)
      )
    end

    test "size canvas" do
      canvas = %{@card | size: "canvas"}

      each_source(&ct/1, canvas,
        title: "U",
        meta: "3",
        desc: "e",
        q: "x",
        foot: "g",
        bordered: false,
        shape: "plain",
        head: "compact",
        size: "md",
        variant: "flat",
        rows: tl(@rows)
      )
    end

    test "title, meta and description appear and leave" do
      for {k, v} <- [title: nil, meta: nil, desc: nil], do: check(&ct/1, @card, [{k, v}])

      for {k, v} <- [title: "T", meta: "1", desc: "d"],
          do: check(&ct/1, Map.put(@card, k, nil), [{k, v}])
    end

    test "the header of the table follows size and head (stale header)" do
      # {size, head} of the base and the changes that alter the header of the table
      for {size, head, changes} <- [
            {"md", nil, size: "canvas", head: "compact", head: "canvas"},
            {"canvas", nil, size: "md", head: "default", head: "compact"},
            {"md", "compact", size: "canvas", head: nil, head: "canvas"}
          ],
          change <- changes do
        check(&ct/1, %{@card | size: size, head: head}, [change])
      end
    end

    test "flat: the card appears and leaves with title, :top, :actions and :foot" do
      none = %{rows: @rows, title: nil, size: "md", top: nil, actions: nil, foot: nil}

      for {k, v} <- [title: "T", top: "tabs", actions: "act", foot: "f"],
          do: check(&ct_flat/1, none, [{k, v}])

      for {k, v} <- [title: "T", top: "tabs", actions: "act", foot: "f"] do
        base = %{none | k => v}
        check(&ct_flat/1, base, [{k, nil}])
        check(&ct_flat/1, base, size: "canvas")
      end
    end
  end

  describe "kpi_card :back: every source reaches the page" do
    test "with an id" do
      each_source(&kpi_back/1, @kpi,
        id: "k2",
        l: "ARR",
        v: "2",
        d: "+2%",
        c: "mt-2",
        loc: "pt_BR",
        bs: "CRM",
        u: "then",
        f: "avg",
        bt: "Why"
      )
    end

    test "without an id the back is named after the label and the value" do
      each_source(&kpi_back/1, %{@kpi | id: nil, bt: nil},
        l: "ARR",
        v: "2",
        loc: "pt_BR",
        bt: "Why"
      )
    end
  end

  describe "kpi_card :back without the locale attr follows the process locale" do
    alias Phoenix.LiveView.Diff

    test "a later change of the process locale shows in the patch of another assign" do
      on_exit(fn -> LedgerUI.put_locale(nil) end)
      LedgerUI.put_locale("en")
      {full, prints, comps} = LedgerUI.DiffCase.full_render(&kpi_back/1, @kpi)
      before_html = LedgerUI.DiffCase.html(&kpi_back/1, %{@kpi | bt: nil})

      LedgerUI.put_locale("pt_BR")
      next = %{@kpi | bt: nil, v: "2"}

      {patch, _, _} =
        Diff.render(
          %Phoenix.LiveView.Socket{},
          kpi_back(Map.put(next, :__changed__, %{v: true, bt: true})),
          prints,
          comps
        )

      merged =
        full
        |> Phoenix.LiveViewTest.Diff.merge_diff(patch)
        |> Diff.to_iodata()
        |> IO.iodata_to_binary()

      assert merged == LedgerUI.DiffCase.html(&kpi_back/1, next)
      assert merged =~ LedgerUI.I18n.t("kpi_card.back_hint", "pt_BR")
      refute merged =~ LedgerUI.I18n.t("kpi_card.back_hint", "en")
      refute before_html == merged
    end
  end

  describe "bytes of the patch" do
    test "meta, toolbar, foot and description send only themselves" do
      for {key, value} <- [meta: "3", q: "x", foot: "g", desc: "e"] do
        json = patch(&ct/1, @card, [{key, value}])
        assert byte_size(json) < 200, "#{key}: #{byte_size(json)} B: #{json}"
        refute json =~ "rounded"
      end
    end

    test "a new value of the back sends the value, not the card's classes" do
      json = patch(&kpi_back/1, @kpi, v: "184,400")
      assert byte_size(json) < 400, "#{byte_size(json)} B: #{json}"

      json = patch(&kpi_back/1, @kpi, f: "avg")
      refute json =~ "perspective"
      assert byte_size(json) < 400
    end
  end
end
