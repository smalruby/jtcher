require "test_helper"

class NotesTest < ActionDispatch::IntegrationTest
  setup do
    ContentPack::Import.new(Rails.root.join("db/sample_content")).run!
    User.create!(email_address: "a@example.com", password: "password-123456", name: "a")
    post session_path, params: {email_address: "a@example.com", password: "password-123456"}
  end

  test "一覧と中身。Turbo Frame で開くと枠だけを返す" do
    note = Note.active.first
    get notes_path
    assert_select "turbo-frame#note .jt-note h2", text: note.title
    get note_path(note), headers: {"Turbo-Frame" => "note"}
    assert_select "turbo-frame#note"
    assert_select "nav", count: 0
    get note_path(note)
    assert_select "nav[aria-label=ノートの一覧]"
  end
end
