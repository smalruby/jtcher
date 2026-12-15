# 出題の順番(設定)。朝の問題で、新しい問題をどの順に出すか。
# 本人は IT エンジニアで教育者ではない。第 1 章(教育史)から順に解くと、わからない問題が続いて気持ちが続かない。
# そこで、情報の章(エンジニアになじみのある順: 第 10 章 → 第 8 章)を先にしたり、教職の章と交互にしたりできる(docs/adr/0010)。
class Course
  KINDS = {
    "balanced" => ["バランス", "はじめの数日で章ごとの得意・不得意を測り、そのあとは 1 日に覚える数が 3 問ほどになるように、得意な章を中心に不得意な章も混ぜる。問題は章ごとにまとめて出す"],
    "info_first" => ["情報を先に", "情報の章を先に全部。そのあと教職の章を第 1 章から"],
    "sequential" => ["問題集の順", "第 1 章から順に"]
  }.freeze

  def self.label(kind) = KINDS.fetch(kind).first

  attr_reader :kind

  def initialize(kind)
    @kind = KINDS.key?(kind) ? kind : "balanced"
  end

  # 問題を出す順に並べる(questions は Question の配列)
  def order(questions)
    info_chapters = Chapter.where(field: "info").pluck(:number)
    book = questions.sort_by { [it.chapter_number, it.position] }
    info, teaching = book.partition { info_chapters.include?(it.chapter_number) }
    info = info.sort_by { [-it.chapter_number, it.position] }
    case @kind
    when "sequential" then book
    when "info_first" then info + teaching
    else interleave(info, teaching)
    end
  end

  private

  def interleave(a, b)
    Array.new([a.size, b.size].max) { |i| [a[i], b[i]] }.flatten.compact
  end
end
