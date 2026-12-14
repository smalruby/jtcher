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

  test "枠だけで開いたときも、一覧の印が開いたノートに付く" do
    first = Note.active.ordered.first
    other = Note.create!(key: "ch10-other", title: "第10章 見本その2", chapter_number: 10, body: "# 見本その2\n本文", content_version: "test")
    get note_path(other), headers: {"Turbo-Frame" => "note"}
    assert_select "turbo-stream[action=replace][target=notes_list]"
    list = Nokogiri::HTML(Nokogiri::HTML(response.body).at("turbo-stream template").inner_html)
    assert_equal [note_path(other)], list.css("a[aria-current=page]").pluck("href")
    assert_not_equal note_path(first), note_path(other)
  end
end
