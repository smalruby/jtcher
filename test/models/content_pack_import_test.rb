require "test_helper"

class ContentPackImportTest < ActiveSupport::TestCase
  SAMPLE = Rails.root.join("db/sample_content")

  test "見本を取り込む。2 回取り込んでも増えない" do
    pack = ContentPack::Import.new(SAMPLE).run!
    assert_equal "sample-1", pack.version
    assert_equal 13, Question.count
    assert_equal 20, Slot.count
    ContentPack::Import.new(SAMPLE).run!
    assert_equal 13, Question.count
    assert_equal 2, ContentPack.count
  end

  test "パックから消えた問題は消さずに使わない印を付ける(記録を残すため)" do
    ContentPack::Import.new(SAMPLE).run!
    Dir.mktmpdir do |dir|
      FileUtils.cp_r("#{SAMPLE}/.", dir)
      qs = JSON.parse(File.read("#{dir}/questions.json"))
      File.write("#{dir}/questions.json", JSON.generate(qs.drop(1)))
      ContentPack::Import.new(dir).run!
    end
    assert_equal 13, Question.count
    assert_equal 12, Question.active.count
  end

  test "正答が選択肢にない問題は取り込まない" do
    Dir.mktmpdir do |dir|
      FileUtils.cp_r("#{SAMPLE}/.", dir)
      qs = JSON.parse(File.read("#{dir}/questions.json"))
      qs[0]["answer"] = "オ"
      File.write("#{dir}/questions.json", JSON.generate(qs))
      assert_raises(ContentPack::Import::Invalid) { ContentPack::Import.new(dir).run! }
    end
    assert_equal 0, Question.count
  end
end
