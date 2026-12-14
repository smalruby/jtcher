module Passkeys
  # パスキーを結びつけるサイト(WebAuthn の Relying Party)。ドメインごとに分ける(親のドメインで共有しない)。
  # ふつうはリクエストのホスト。環境変数 WEBAUTHN_RP_ID / WEBAUTHN_ORIGIN があればそれを使う。
  module RelyingParty
    NAME = "jtcher"

    def self.for(host:, origin:, env: ENV)
      WebAuthn::RelyingParty.new(
        id: env["WEBAUTHN_RP_ID"].presence || host,
        allowed_origins: [env["WEBAUTHN_ORIGIN"].presence || origin],
        name: NAME
      )
    end
  end
end
