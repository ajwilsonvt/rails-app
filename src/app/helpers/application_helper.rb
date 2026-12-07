module ApplicationHelper
  def nav_item(label, path)
    content_tag(:li, link_to(label, path), class: ('active' if current_page?(path)))
  end

  # Shows whitespace a reader would otherwise miss at the edges of a result.
  def visible_text(text)
    return content_tag(:span, '(empty)', class: 'text-muted') if text.empty?
    content_tag(:span, text, class: 'craft-text')
  end
end
