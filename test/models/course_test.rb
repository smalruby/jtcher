require "test_helper"

class CourseTest < ActiveSupport::TestCase
  setup { ContentPack::Import.new(Rails.root.join("db/sample_content")).run! }

  def chapters(kind) = Course.new(kind).order(Question.active.where(source: "book").to_a).map(&:chapter_number)

  test "問題集の順は第 1 章から" do
    assert_equal chapters("sequential").sort, chapters("sequential")
  end

  test "情報を先に: 情報の章(第 10 章から)が先、そのあと教職の章を第 1 章から" do
    order = chapters("info_first")
    info = order.take_while { it >= 8 }
    assert_equal info.sort.reverse, info
    assert_equal 10, order.first
    assert_equal order.drop(info.size).sort, order.drop(info.size)
  end

  test "バランス: 情報と教職を交互に、情報から" do
    order = chapters("balanced")
    assert_operator order[0], :>=, 8
    assert_operator order[1], :<, 8
    assert_operator order[2], :>=, 8
  end

  test "朝の問題の新しい問題は、設定した順番で出る" do
    user = User.create!(email_address: "c@example.com", password: "password-123456", name: "c", course: "info_first")
    assert_equal 10, Morning::Picker.new(user).pick.first.chapter_number
    user.update!(course: "sequential")
    assert_equal 1, Morning::Picker.new(user).pick.first.chapter_number
  end
end
