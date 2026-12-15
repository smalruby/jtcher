# AI への要望を、AI が読む形(Markdown)で出す。スキル /jtcher-feedback が使う(docs/adr/0013)。
# どこまで読んだかは tmp/feedback_seen(git 管理外)に番号だけ残す。要望の記録そのものには状態を持たない。
#
#   bin/local rails feedbacks:new           まだ読んでいない要望
#   bin/local rails "feedbacks:show[12]"    1 件
#   bin/local rails "feedbacks:seen[12]"    12 番まで読んだ
namespace :feedbacks do
  seen_file = Rails.root.join("tmp/feedback_seen")
  seen = -> { seen_file.exist? ? seen_file.read.to_i : 0 }

  render = lambda do |fb|
    out = ["## 要望 ##{fb.id}(#{fb.category_label})", "",
      "- 残した日時: #{fb.created_at.iso8601}", "- 版: #{fb.version}"]
    out << "- 再現: #{Feedback::REPRODUCIBILITY[fb.reproducibility]}" if fb.reproducibility
    out << "- 問題: #{fb.question.key}(#{fb.question.label})" if fb.question
    if fb.screenshot.attached?
      out << "- スクリーンショット: #{ActiveStorage::Blob.service.path_for(fb.screenshot.key)}"
    end
    out << ""
    fb.fields.each { |name, label, _| out << "### #{label}" << (fb.answers[name].presence || "(空)") << "" }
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

  desc "まだ読んでいない AI への要望を出す"
  task new: :environment do
    list = Feedback.where(id: (seen.call + 1)..).order(:id)
    puts(list.empty? ? "新しい要望はありません(#{seen.call} 番まで読みました)" : list.map(&render).join("\n"))
  end

  desc "AI への要望を 1 件出す"
  task :show, [:id] => :environment do |_, args|
    puts render.call(Feedback.find(args[:id]))
  end

  desc "AI への要望を、この番号まで読んだことにする"
  task :seen, [:id] => :environment do |_, args|
    seen_file.write(Integer(args[:id]).to_s)
    puts "#{args[:id]} 番まで読みました"
  end
end
