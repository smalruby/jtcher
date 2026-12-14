namespace :users do
  desc "使う人を作る(EMAIL / PASSWORD / NAME を環境変数で)"
  task create: :environment do
    user = User.create!(email_address: ENV.fetch("EMAIL"), password: ENV.fetch("PASSWORD"), name: ENV["NAME"])
    puts "作りました: #{user.email_address}"
  end
end
