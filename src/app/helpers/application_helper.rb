module ApplicationHelper
  def nav_item(label, path)
    link_to(label, path, aria: { current: ('page' if current_page?(path)) })
  end

  # Shows whitespace a reader would otherwise miss at the edges of a result.
  def visible_text(text)
    return content_tag(:span, '(empty)', class: 'muted') if text.empty?
    content_tag(:span, text, class: 'craft-text')
  end

  # Changes are marked with ins and del plus spoken labels, never color alone.
  def diff_markup(diff)
    safe_join(diff.edits.map do |edit|
      next edit.text if edit.kind == :keep
      tag_name, label = edit.kind == :insert ? [:ins, 'added'] : [:del, 'removed']
      content_tag(tag_name) do
        safe_join([content_tag(:span, " #{label}: ", class: 'sr-only'), edit.text,
                   content_tag(:span, " end #{label} ", class: 'sr-only')])
      end
    end)
  end
end
