# Read-only by default. From project root: bin/rails runner global_synergy_seo_batch/preview_or_import.rb
# Production import ONLY after reviewed deployment: APPLY=1 bin/rails runner global_synergy_seo_batch/preview_or_import.rb
require "json"
require "digest"
root = File.expand_path(__dir__)
data = JSON.parse(File.read(File.join(root, "articles.json")))
apply = ENV.fetch("APPLY", "0") == "1"
abort "No posts found" if data.empty?
puts "MODE: #{apply ? 'WRITE NEW POSTS' : 'READ-ONLY PREVIEW'}"
records = []
data.each do |entry|
  slug = entry.fetch("slug")
  html_path = File.join(root, "articles", "#{slug}.html")
  html = File.read(html_path)
  abort "Missing article content: #{slug}" if html.strip.empty?
  existing = Post.find_by(slug: slug)
  if existing
    puts "EXISTS: #{slug} (ID #{existing.id}), will not overwrite"
    next
  end
  attributes = {
    title: entry.fetch("title"), slug: slug, post_type: "Articles",
    content: html, meta_title: entry.fetch("meta_title"),
    meta_description: entry.fetch("meta_description")
  }
  attributes[:summery] = entry.fetch("summary") if Post.column_names.include?("summery")
  record = Post.new(attributes)
  abort "INVALID #{slug}: #{record.errors.full_messages.join('; ')}" unless record.valid?
  records << record
  puts "READY: #{slug} | #{html.length} chars | SHA256 #{Digest::SHA256.hexdigest(html)[0, 12]}"
end
if apply
  # Atomic database creation: any failure rolls back the full batch.
  Post.transaction do
    records.each do |record|
      record.save!
      puts "CREATED: #{record.id} /posts/#{record.slug}"
    end
  end
else
  puts "NO CHANGES MADE: #{records.length} new posts ready for review"
end
