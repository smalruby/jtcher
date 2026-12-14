# 模試・診断。本番と同じく 20 の枠から出し、時間を計る。提出するまでは答えを選び直せる。
module Exam
  KINDS = {
    "weekly_test" => {label: "週テスト", per_slot: 1, weak_extra: 2, weak_slots: 5, minutes: 105, note: "日曜に。20 の枠から 1 問ずつと、弱い枠 5 つから 2 問ずつで 30 問 105 分"},
    "mock" => {label: "模試", per_slot: 1, minutes: 70, note: "本番と同じ 20 問 70 分"},
    "diagnostic" => {label: "診断", per_slot: 3, minutes: 210, note: "20 の枠から 3 問ずつ 60 問。時間は本番の 3 倍の 210 分"}
  }.freeze

  def self.kind?(kind) = KINDS.key?(kind)
end
