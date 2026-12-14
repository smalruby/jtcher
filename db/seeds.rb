# 開発用: 見本の教材と、架空の利用者(パスワードは tmp/dev_password。無ければ乱数で作る)。
# 毎日使うデータベース(production。bin/local)には入れない。
return if Rails.env.production?

ContentPack::Import.new(Rails.root.join("db/sample_content")).run!
path = Rails.root.join("tmp/dev_password")
File.write(path, SecureRandom.alphanumeric(16)) unless path.exist?
User.find_or_create_by!(email_address: "ai@example.com") {
  it.password = path.read.strip
  it.name = "見本"
}
