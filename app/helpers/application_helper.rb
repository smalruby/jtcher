module ApplicationHelper
  # メニュー: [PC の名前, 行き先, スマホのタブの名前(nil はタブに出さない), アイコン]。
  # スマホの設定・要望・ログアウトは、今日の画面の右上のアカウントのメニューから(layouts/_account_menu)
  def nav_items
    [
      ["今日", root_path, "今日", :today],
      ["朝の問題", new_morning_path, "問題", :question],
      ["暗記カード", new_bath_path, "カード", :cards],
      ["振り返り", reflection_path, "振り返り", :reflection],
      ["テスト・模試", new_exam_path, nil, :exam],
      ["ノート", notes_path, nil, :note],
      ["論述の練習", new_essay_path, nil, :essay],
      ["設定", passkeys_path, nil, :settings]
    ]
  end

  def nav_current?(path)
    (path == root_path) ? current_page?(path) : request.path.start_with?(path.sub(%r{/new\z}, ""))
  end

  # 線のアイコン(24px の枠、currentColor)。絵文字は使わない(docs/design-system.md)
  NAV_ICONS = {
    today: '<circle cx="12" cy="12" r="4"/><path d="M12 2v2M12 20v2M4.9 4.9l1.4 1.4M17.7 17.7l1.4 1.4M2 12h2M20 12h2M4.9 19.1l1.4-1.4M17.7 6.3l1.4-1.4"/>',
    question: '<rect x="4" y="3" width="16" height="18" rx="2"/><path d="M8 8h8M8 12h8M8 16h5"/>',
    cards: '<rect x="3" y="6" width="14" height="14" rx="2"/><path d="M7 3h12a2 2 0 0 1 2 2v12"/>',
    reflection: '<path d="M4 20V10M10 20V4M16 20v-7M22 20H2"/>',
    exam: '<rect x="4" y="3" width="16" height="18" rx="2"/><path d="M8 8h2M8 12h2M8 16h2M13 8h3M13 12h3M13 16h3"/>',
    note: '<path d="M6 3h9l4 4v14H6z"/><path d="M15 3v4h4M9 12h7M9 16h7"/>',
    essay: '<path d="M4 20h4L19 9l-4-4L4 16z"/><path d="M13 7l4 4"/>',
    settings: '<path d="M4 6h10M18 6h2M4 12h4M12 12h8M4 18h12M20 18h0"/><circle cx="16" cy="6" r="2"/><circle cx="10" cy="12" r="2"/><circle cx="18" cy="18" r="2"/>',
    account: '<circle cx="12" cy="8" r="4"/><path d="M4 21a8 8 0 0 1 16 0"/>',
    feedback: '<path d="M4 5h16v11H9l-5 4z"/><path d="M8 9h8M8 12h5"/>',
    logout: '<path d="M14 4h5v16h-5M10 8l-4 4 4 4M6 12h10"/>'
  }.freeze

  def nav_icon(name)
    tag.svg(NAV_ICONS.fetch(name).html_safe, viewBox: "0 0 24 24", class: "size-6 shrink-0", fill: "none", stroke: "currentColor",
      "stroke-width": 1.8, "stroke-linecap": "round", "stroke-linejoin": "round", "aria-hidden": true)
  end

  # 最近の勉強の 1 行の数字。種類ごとに数えるものが違う
  #   暗記カード・見返し: めくったカード / その回のカード(同じカードを何周しても 1 枚)
  #   論述: 書いた問題 / 問題の数
  #   模試・テストで提出前: 答えた問題 / 問題の数
  #   問題(朝の問題・復習・提出した模試など): 正解 / 解いた問題
  def session_summary(s)
    if s.cards?
      "#{s.card_reviews.effective.distinct.count(:card_id)} / #{s.card_keys.size} 枚"
    elsif s.essay?
      "#{s.current_drafts.count { it.length.positive? }} / #{Essay::COUNT} 問 書いた"
    elsif s.exam? && s.attempts.empty?
      "#{s.latest_exam_answers.size} / #{s.question_keys.size} 問 答えた"
    else
      "#{s.correct_count} / #{s.attempts.size} 問"
    end
  end

  # 「バランス」のいまの段(docs/adr/0014)
  # 振り返りの 20 の枠の色(見込み % の下限 → クラス)。60% 未満はグレー、60% 以上は緑で、高いほど濃い(docs/adr/0016)
  SLOT_SHADES = [[0, "jt-slot--m0"], [40, "jt-slot--m1"], [60, "jt-slot--m2"], [70, "jt-slot--m3"], [80, "jt-slot--m4"]].freeze

  def slot_shade(pct) = SLOT_SHADES.rfind { |min, _| pct >= min }.last

  STAGES = {1 => "1 段目: 得意な章を多めに", 2 => "2 段目: 不得意な章を増やす", 3 => "3 段目: 不得意な章が中心"}.freeze

  def stage_label(picker)
    mastery = picker.mastery
    return "得意・不得意を判定中(あと #{mastery.remaining_diagnosis} 問)" if mastery.diagnosing?
    STAGES.fetch(picker.plan.stage)
  end
end
