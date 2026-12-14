module ApplicationHelper
  def nav_link(label, path)
    link_to label, path, "aria-current": (current_page?(path) ? "page" : nil)
  end
end
