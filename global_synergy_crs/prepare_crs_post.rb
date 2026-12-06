# Usage from the Rails project root:
#   bin/rails runner prepare_crs_post.rb                # read-only preview (no save)
#   APPLY=1 bin/rails runner prepare_crs_post.rb        # explicitly save (after review)
# This script must run in the intended environment; do NOT run APPLY=1 in production until approved.
slug = 'crs-1-vs-crs-2-differences-applications-selection'
html = File.read(File.join(__dir__, 'crs1_vs_crs2.html'))
attributes = {
  title: 'CRS-1 vs CRS-2: Differences, Applications and Selection Guide',
  slug: slug,
  post_type: 'Articles',
  content: html,
  meta_title: 'CRS-1 vs CRS-2: Key Differences, Uses & Selection',
  meta_description: 'Compare CRS-1 and CRS-2 cationic rapid-setting bitumen emulsions: viscosity, tack coats, chip seals, specifications and buyer selection tips.'
}
attributes[:summery] = 'Compare CRS-1 and CRS-2 emulsions by viscosity, applications and purchasing requirements.' if Post.column_names.include?('summery')
existing = Post.find_by(slug: slug)
if existing
  puts "EXISTS: post #{existing.id} /posts/#{existing.slug}; no changes"
  exit
end
post = Post.new(attributes)
if ENV['APPLY'] == '1'
  if post.save
    puts "CREATED: post #{post.id} /posts/#{post.slug}"
  else
    abort "NOT SAVED: #{post.errors.full_messages.join('; ')}"
  end
else
  puts 'PREVIEW ONLY — no database write'
  puts "Title: #{post.title}"
  puts "Slug: #{post.slug}"
  puts "Post type: #{post.post_type}"
  puts "HTML length: #{post.content.length} chars"
  puts "Validation: #{post.valid? ? 'OK' : post.errors.full_messages.join('; ')}"
end
