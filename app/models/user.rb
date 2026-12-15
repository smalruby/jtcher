# 使うのは本人だけ(docs/adr/0003)。作るのは bin/rails users:create。
class User < ApplicationRecord
  has_many :pass_estimates, dependent: :destroy
  validates :course, inclusion: {in: Course::KINDS.keys}
  has_secure_password
  has_many :sessions, dependent: :destroy
  has_many :passkeys, dependent: :destroy
  has_many :study_sessions, dependent: :destroy
  has_many :page_visits, dependent: :delete_all
  has_many :feedbacks, dependent: :destroy

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  # パスキーで使う、この人を表す値(端末に入る。メールアドレスなどは入れない乱数)
  def ensure_webauthn_id!
    update!(webauthn_id: WebAuthn.generate_user_id) if webauthn_id.blank?
    webauthn_id
  end
end
