# 記録を足す前後でレベルを比べ、上がったら @level_up に新しいレベルを入れる(Turbo Stream で知らせる)
module LevelUp
  private

  def with_level_up
    before = Points.new(Current.user).level.number
    result = yield
    after = Points.new(Current.user).level.number
    @level_up = after if after > before
    result
  end
end
