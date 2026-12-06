require "digest"

path = File.join(__dir__, "mc_content.html")
abort "CONTENT FILE MISSING" unless File.file?(path)

content = File.read(path)
abort "CONTENT EMPTY" if content.strip.empty?

grade = Grade.find_by(
  slug: "cutback-bitumen-medium-curing"
)

abort "MC GRADE NOT FOUND" unless grade
abort "UNEXPECTED GRADE ID" unless grade.id == 34

if grade.content.to_s == content
  puts "MC ALREADY UPDATED"
  exit
end

puts "GRADE: #{grade.id} | #{grade.name}"
puts "CURRENT SHA256: #{Digest::SHA256.hexdigest(grade.content.to_s)}"
puts "NEW SHA256: #{Digest::SHA256.hexdigest(content)}"

if ENV["APPLY"] == "1"
  abort "EMPTY EXISTING CONTENT - REVIEW REQUIRED" if grade.content.blank?

  grade.update!(content: content)
  puts "MC UPDATED SUCCESSFULLY"
else
  puts "PREVIEW ONLY - NO DATABASE CHANGES"
end
