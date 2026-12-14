require "digest"

class ContentPack
  # 教材パック(ディレクトリ)を取り込む。何度やっても同じ結果になる(key で上書き)。学習の記録は消さない。
  # パックから消えた問題・カード・ノートは消さずに active を false にする(記録がつながっているため)。
  #
  #   ContentPack::Import.new(dir).run!   # => ContentPack
  #
  # パックの形は docs/content-pack.md。見本は db/sample_content/。
  class Import
    class Invalid < StandardError; end

    FILES = %w[manifest.json slots.json chapters.json questions.json cards.json].freeze
    CHOICE_KEYS = %w[ア イ ウ エ].freeze

    def initialize(dir, now: Time.current)
      @dir = Pathname(dir)
      @now = now
    end

    def run!
      FILES.each { raise Invalid, "#{it} がありません" unless @dir.join(it).file? }
      manifest = read("manifest.json")
      version = manifest.fetch("version").to_s

      ActiveRecord::Base.transaction do
        import_slots(read("slots.json"))
        import_chapters(read("chapters.json"))
        import_questions(read("questions.json"), version)
        import_cards(read("cards.json"), version)
        import_notes(version)
        ContentPack.create!(version:, sha256: digest, imported_at: @now,
          counts: {questions: Question.active.count, cards: Card.active.count, notes: Note.active.count})
      end
    end

    private

    def read(name) = JSON.parse(@dir.join(name).read)

    def digest
      Digest::SHA256.hexdigest(Dir[@dir.join("**/*").to_s].select { File.file?(it) }.sort.map { Digest::SHA256.file(it).hexdigest }.join)
    end

    def import_slots(rows)
      rows.each do |r|
        Slot.find_or_initialize_by(number: r.fetch("number"))
          .update!(name: r.fetch("name"), chapter_numbers: r.fetch("chapters", []), prior: r.fetch("prior", 0.5))
      end
    end

    def import_chapters(rows)
      rows.each do |r|
        Chapter.find_or_initialize_by(number: r.fetch("number"))
          .update!(name: r.fetch("name"), slot_numbers: r.fetch("slots", []), field: r.fetch("field", "teaching"))
      end
    end

    def import_questions(rows, version)
      keys = rows.each_with_index.map do |r, i|
        choices = r.fetch("choices")
        raise Invalid, "#{r["key"]}: 選択肢はア〜エの 4 つ" unless choices.keys.sort == CHOICE_KEYS.sort
        raise Invalid, "#{r["key"]}: 正答が選択肢にありません" unless CHOICE_KEYS.include?(r.fetch("answer"))

        Question.find_or_initialize_by(key: r.fetch("key")).update!(
          source: r.fetch("source"), chapter_number: r["chapter"], slot_numbers: r.fetch("slots", []),
          position: r.fetch("position", i + 1), stem: r.fetch("stem"), choices:, answer: r.fetch("answer"),
          explanation: r["explanation"], tags: r.fetch("tags", []), active: true, content_version: version
        )
        r.fetch("key")
      end
      Question.where.not(key: keys).update_all(active: false)
    end

    def import_cards(rows, version)
      keys = rows.each_with_index.map do |r, i|
        Card.find_or_initialize_by(key: r.fetch("key")).update!(
          chapter_number: r["chapter"], slot_number: r["slot"], position: r.fetch("position", i + 1),
          front: r.fetch("front"), back: r.fetch("back"), question_keys: r.fetch("questions", []),
          active: true, content_version: version
        )
        r.fetch("key")
      end
      Card.where.not(key: keys).update_all(active: false)
    end

    # notes/<key>.md。1 行目の「# 見出し」を題にする。front matter は使わない(章は key の頭 chNN- から)。
    def import_notes(version)
      keys = Dir[@dir.join("notes/*.md").to_s].sort.map do |path|
        key = File.basename(path, ".md")
        body = File.read(path)
        title = body[/\A#\s*(.+)$/, 1] || key
        Note.find_or_initialize_by(key:).update!(title:, body:, chapter_number: key[/\Ach(\d+)-/, 1]&.to_i,
          active: true, content_version: version)
        key
      end
      Note.where.not(key: keys).update_all(active: false)
    end
  end
end
