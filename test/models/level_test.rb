require "test_helper"

class LevelTest < ActiveSupport::TestCase
  test "上がるほど次のレベルまでが長い。LV2 は 12 pt、LV100 は約 12,000 pt、LV60 はその 4 割ほど" do
    assert_equal 12, Level::THRESHOLDS[2]
    assert_operator Level.need(60), :>, Level.need(10)
    assert_in_delta 12_000, Level::THRESHOLDS[100], 300
    assert_in_delta 0.41, Level::THRESHOLDS[60].fdiv(Level::THRESHOLDS[100]), 0.03
    assert_equal 1, Level.at(0)
    assert_equal 2, Level.at(12)
    assert_equal 100, Level.at(1_000_000)
  end

  test "次のレベルまでと、いまのレベルの中の進み" do
    level = Level.new(Level::THRESHOLDS[5] + 1)
    assert_equal 5, level.number
    assert_equal Level::THRESHOLDS[6] - Level::THRESHOLDS[5] - 1, level.to_next
    assert_operator level.progress, :>, 0
  end
end
