namespace :content do
  desc "教材パック(ディレクトリ)を取り込む。DIR を省くと見本(db/sample_content)"
  task :import, [:dir] => :environment do |_, args|
    dir = args[:dir].presence || Rails.root.join("db/sample_content")
    pack = ContentPack::Import.new(dir).run!
    puts "取り込みました: 版 #{pack.version} #{pack.counts}"
  end
end
