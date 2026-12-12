defmodule LedgerUI.Components.Prose do
  @moduledoc """
  Typography for rendered text you do not control the markup of: a Markdown body, a task
  description, an article. The wrapper styles the elements inside it (`h1`-`h4`, `p`, `ul`, `ol`,
  `blockquote`, `code`, `pre`, `table`, `hr`, `a`, `img`) with theme tokens only (`ink`, `ink-2`,
  `muted`, `line`, `accent`), so it follows the theme and the palette; no class is needed on the
  content.

      <.prose>{raw(@task.description_html)}</.prose>
      <.prose size="lg" tag="article">{raw(@post.body_html)}</.prose>

  `size` is the scale: `base` (a 14.5px text in drawers, cards and task bodies) or `lg` (the
  article of the blog boards: an 18px text on a 30px line, `h2` of 26px, the quote in the display
  font). Escape what you do not trust before it gets here (`raw/1` is yours to call).
  """
  use LedgerUI.Component

  @common [
    "flex flex-col text-ink-2",
    "[&_a]:text-accent-content [&_a]:no-underline [&_a:hover]:underline",
    "[&_strong]:font-semibold [&_strong]:text-ink",
    "[&_code]:rounded-[5px] [&_code]:bg-sunken [&_code]:px-1.5 [&_code]:py-px [&_code]:font-mono [&_code]:text-[.88em] [&_code]:text-ink",
    "[&_pre]:m-0 [&_pre]:overflow-auto [&_pre]:rounded-[12px] [&_pre]:border [&_pre]:border-line [&_pre]:bg-tray [&_pre]:p-4 [&_pre]:font-mono [&_pre]:text-[13px] [&_pre]:leading-5 [&_pre]:text-ink",
    "[&_pre_code]:bg-transparent [&_pre_code]:p-0 [&_pre_code]:text-[length:inherit]",
    "[&_ul]:m-0 [&_ul]:list-disc [&_ul]:pl-6 [&_ol]:m-0 [&_ol]:list-decimal [&_ol]:pl-6 [&_li]:pl-1 [&_li+li]:mt-1.5 [&_li]:marker:text-muted",
    "[&_blockquote]:m-0 [&_blockquote]:border-l-[3px] [&_blockquote]:border-accent-500 [&_blockquote]:pl-5 [&_blockquote]:text-ink",
    "[&_hr]:m-0 [&_hr]:border-0 [&_hr]:border-t [&_hr]:border-line",
    "[&_table]:w-full [&_table]:border-collapse [&_table]:text-[13.5px] [&_th]:border-b [&_th]:border-line-strong [&_th]:px-3 [&_th]:py-2 [&_th]:text-left [&_th]:font-semibold [&_th]:text-ink [&_td]:border-b [&_td]:border-line [&_td]:px-3 [&_td]:py-2",
    "[&_img]:max-w-full [&_img]:rounded-[14px]",
    "[&_h1]:m-0 [&_h2]:m-0 [&_h3]:m-0 [&_h4]:m-0 [&_h1]:font-display [&_h2]:font-display [&_h3]:font-display [&_h4]:font-display [&_h1]:font-[650] [&_h2]:font-[650] [&_h3]:font-[650] [&_h4]:font-[650] [&_h1]:text-ink [&_h2]:text-ink [&_h3]:text-ink [&_h4]:text-ink",
    "[&_p]:m-0"
  ]

  @sizes %{
    "base" =>
      "gap-3.5 text-[14.5px] leading-[22px] [&_h1]:text-[22px] [&_h1]:leading-[1.2] [&_h1]:tracking-[-.02em] [&_h2]:text-[18px] [&_h2]:leading-[1.25] [&_h2]:tracking-[-.015em] [&_h3]:text-[16px] [&_h3]:leading-[1.3] [&_h3]:tracking-[-.01em] [&_h4]:text-[14.5px] [&_h4]:leading-[1.4] [&_blockquote]:text-[14.5px]",
    "lg" =>
      "gap-5 text-[18px] leading-[30px] [&_h1]:text-[34px] [&_h1]:leading-[1.15] [&_h1]:tracking-[-.03em] [&_h2]:mt-4 [&_h2]:text-[26px] [&_h2]:leading-[1.2] [&_h2]:tracking-[-.025em] [&_h3]:mt-2 [&_h3]:text-[21px] [&_h3]:leading-[1.25] [&_h3]:tracking-[-.02em] [&_h4]:text-[18px] [&_h4]:leading-[1.3] [&_blockquote]:font-display [&_blockquote]:text-[22px] [&_blockquote]:leading-8 [&_pre]:text-[14px]"
  }

  attr :size, :string,
    default: "base",
    values: ~w(base lg),
    doc: "The scale: `base` (14.5px text) or `lg` (the 18px article of the blog boards)."

  attr :tag, :string, default: "div", values: ~w(div article section)
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  @doc "The wrapper that styles the HTML inside it (see the module)."
  def prose(%{tag: "div"} = assigns) do
    ~H"""
    <div class={[prose_class(@size), @class]} data-part="prose" {@rest}>
      {render_slot(@inner_block)}
    </div>
    """
  end

  def prose(%{tag: "article"} = assigns) do
    ~H"""
    <article class={[prose_class(@size), @class]} data-part="prose" {@rest}>
      {render_slot(@inner_block)}
    </article>
    """
  end

  def prose(%{tag: "section"} = assigns) do
    ~H"""
    <section class={[prose_class(@size), @class]} data-part="prose" {@rest}>
      {render_slot(@inner_block)}
    </section>
    """
  end

  defp prose_class(size), do: [@common, @sizes[size]]
end
