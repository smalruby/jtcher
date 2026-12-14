# 画面の隅に出す版(読み込み直したときに新しい版に変わったかを見るため)。起動したときの git のコミットと、その日時。
# git がない場所(Docker の中など)では APP_VERSION を使う。
Rails.application.config.x.version = ENV["APP_VERSION"].presence || begin
  out = IO.popen(["git", "-C", Rails.root.to_s, "log", "-1", "--format=%h %cd", "--date=format-local:%m/%d %H:%M"], err: File::NULL, &:read).strip
  out.presence || "dev"
rescue SystemCallError
  "dev"
end
