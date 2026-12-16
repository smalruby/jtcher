require "test_helper"

class ReflectionTest < ActionDispatch::IntegrationTest
  setup do
    ContentPack::Import.new(Rails.root.join("db/sample_content")).run!
    @user = User.create!(email_address: "a@example.com", password: "password-123456", name: "a")
    post session_path, params: {email_address: "a@example.com", password: "password-123456"}
    @q = Question.find_by!(key: "sample-001")
    s = @user.study_sessions.create!(kind: "morning", question_keys: [@q.key], started_at: Time.current)
    Attempt.answer!(study_session: s, question: @q, chosen: (Question::CHOICE_KEYS - [@q.answer]).first)
  end

  test "20 の枠と弱いところ、まちがえた問題。枠を押すと Turbo Frame にその枠の問題" do
    get reflection_path
    assert_select ".jt-slot", 20
    # 見込みの低い枠も赤くしない。高いほど濃いミント(docs/adr/0016)
    assert_select ".jt-slot.jt-slot--mint[style*='--slot-p']", 20
    assert_select "turbo-frame#slot_detail", text: /弱いところ/
    assert_select "turbo-frame#slot_detail a[href=?]", question_path(@q)

    slot = @q.slot_numbers.first
    get reflection_slot_path(slot)
    assert_select "turbo-frame#slot_detail h2", text: /問#{slot}/
    assert_select "turbo-frame#slot_detail b.text-ng", text: "×"

    get question_path(@q)
    assert_select ".jt-choice--answer"
    assert_select "li", text: /× /
  end
end
