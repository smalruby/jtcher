# 開いた画面のパスを、人と AI が読める名前にする(例: /study_sessions/8 → 「朝の問題の画面(#8)」)
class Feedback::PathLabel
  NAMES = {
    "today#show" => "今日の画面", "mornings#new" => "朝の問題(問題のタブ)", "baths#new" => "暗記カードの画面(カードのタブ)",
    "reflections#show" => "振り返りの画面", "reflections/slots#show" => "振り返りの枠", "exams#new" => "テスト・模試の画面",
    "essays#new" => "論述の練習の画面", "notes#index" => "ノートの一覧", "passkeys#index" => "設定の画面",
    "current_questions#show" => "次の問題へ進んだ", "questions#show" => "問題の画面", "feedbacks#new" => "要望を書く画面"
  }.freeze

  def initialize(path, user)
    @path = path
    @user = user
  end

  def to_s
    params = Rails.application.routes.recognize_path(@path, method: :get)
    key = "#{params[:controller]}##{params[:action]}"
    case key
    when "study_sessions#show" then "#{session_name(params[:id])}の画面"
    when "session_questions#show" then "#{session_name(params[:study_session_id])}: #{question_number(params)} 問目を番号から開いた"
    when "notes#show" then "ノート(#{params[:key]})"
    else NAMES.fetch(key, @path)
    end
  rescue ActionController::RoutingError
    @path
  end

  private

  def session(id) = @sessions_cache ||= @user.study_sessions.find_by(id:)

  def session_name(id)
    s = session(id)
    s ? "#{s.kind_label}(##{s.id})" : "勉強(##{id})"
  end

  def question_number(params)
    s = session(params[:study_session_id])
    (s&.question_keys&.index(params[:key]) || -1) + 1
  end
end
