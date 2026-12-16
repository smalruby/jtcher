require "test_helper"

# 振り返りの 20 の枠の色: 60% 未満はグレー、60% 以上は緑で高いほど濃い(docs/adr/0016)
class SlotShadeTest < ActionView::TestCase
  tests ApplicationHelper

  test "見込みの % で 5 段に分ける" do
    assert_equal "jt-slot--m0", slot_shade(0)
    assert_equal "jt-slot--m0", slot_shade(39)
    assert_equal "jt-slot--m1", slot_shade(59)
    assert_equal "jt-slot--m2", slot_shade(60)
    assert_equal "jt-slot--m3", slot_shade(75)
    assert_equal "jt-slot--m4", slot_shade(80)
    assert_equal "jt-slot--m4", slot_shade(100)
  end
end
