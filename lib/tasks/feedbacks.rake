# AI への要望を、AI が読む形(Markdown)で出す。スキル /jtcher-feedback が使う(docs/adr/0013)。
# 扱い終えた要望の番号は tmp/feedback_seen(git 管理外)に 1 行 1 つ残す。要望の記録そのものには状態を持たない。
# 後回しにした要望は残さないので、次も「まだ読んでいない」に出る。
#
#   bin/local rails feedbacks:list          まだ扱っていない要望の一覧(1 件 1 行。人間に聞くとき)
#   bin/local rails feedbacks:new           まだ扱っていない要望の全文
#   bin/local rails "feedbacks:show[12]"    1 件の全文
#   bin/local rails "feedbacks:seen[12,15]" 12 番と 15 番を扱い終えた
namespace :feedbacks do
  seen_file = Rails.root.join("tmp/feedback_seen")
  seen = -> { seen_file.exist? ? seen_file.read.split.map(&:to_i) : [] }
  pending = -> { Feedback.where.not(id: seen.call).order(:id).includes(:user, :question) }

  render = lambda do |fb|
    out = ["## 要望 ##{fb.id}(#{fb.category_label})", "",
      "- 書いた人: #{fb.user.name}", "- 残した日時: #{fb.created_at.iso8601}", "- 版: #{fb.version}"]
    out << "- 再現: #{Feedback::REPRODUCIBILITY[fb.reproducibility]}" if fb.reproducibility
    out << "- 問題: #{fb.question.key}(#{fb.question.label})" if fb.question
    if fb.screenshot.attached?
      out << "- スクリーンショット: #{ActiveStorage::Blob.service.path_for(fb.screenshot.key)}"
    end
    out << ""
    fb.fields.each { |name, label, _| out << "### #{label}" << (fb.answers[name].presence || "(空)") << "" }
    # 欄をなくす前に書いた欄(例: こうしてほしい の「理由」)も出す
    (fb.answers.keys - fb.fields.map(&:first)).each { out << "### #{{"reason" => "理由(いまはない欄)"}.fetch(it, it)}" << fb.answers[it].to_s << "" }
    if fb.timeline.any?
      out << "### 直近の流れ(★ が本人が印を付けた行。ref は記録の手がかり)"
      fb.timeline.each do |l|
        span = [l["at"], l["until"]].compact.map { Time.zone.parse(it).strftime("%H:%M:%S") }.join("〜")
        out << "- #{l["picked"] ? "★" : "  "} #{span} #{l["text"]} `#{l["ref"]}`"
      end
      out << ""
    end
    out.join("\n")
  end

  desc "まだ扱っていない AI への要望を 1 件 1 行で出す"
  task list: :environment do
    list = pending.call
    puts "新しい要望はありません" if list.empty?
    list.each do |fb|
      puts "##{fb.id} #{fb.category_label} #{fb.user.name} #{fb.created_at.strftime("%m/%d %H:%M")} #{fb.summary.squish.truncate(60)}"
    end
  end

  desc "まだ扱っていない AI への要望を全文で出す"
  task new: :environment do
    list = pending.call
    puts(list.empty? ? "新しい要望はありません" : list.map(&render).join("\n"))
  end

  desc "AI への要望を 1 件出す"
  task :show, [:id] => :environment do |_, args|
    puts render.call(Feedback.find(args[:id]))
  end

  desc "AI への要望を、扱い終えたことにする(番号はいくつでも)"
  task :seen, [:id] => :environment do |_, args|
    ids = args.to_a.map { Integer(it) }
    seen_file.write((seen.call | ids).sort.join("\n") + "\n")
    puts "#{ids.map { "##{it}" }.join(" ")} を扱い終えました"
  end
end
