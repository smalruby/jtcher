class ApplicationController < ActionController::Base
  include Authentication

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  # 画面を開いた記録(AI への要望の「直近の流れ」。docs/adr/0013)。Turbo の枠の中の移動も残す。
  # 先読み(リンクに乗せたときの prefetch)と、遅れて読み込む数字の枠は残さない
  after_action :record_page_visit, if: :page_visit?

  private

  def page_visit?
    request.get? && response.successful? && request.format.html? && Current.user &&
      request.headers["X-Sec-Purpose"] != "prefetch" && !self.class.name.in?(%w[Today::SummariesController FeedbacksController])
  end

  def record_page_visit
    Current.user.page_visits.create!(path: request.fullpath, frame: request.headers["Turbo-Frame"], visited_at: Time.current)
  end
end
