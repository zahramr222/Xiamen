require "json"

items = JSON.parse(
  File.read(File.join(__dir__, "grades.json"))
)

details = {
  "85-40" => {
    title: "Oxidized Bitumen 85/40 | Properties & Applications",
    description: "Explore oxidized bitumen 85/40, its grade designation, industrial applications and technical documentation requirements.",
    intro: "Oxidized Bitumen 85/40 is a blown bitumen grade generally designated by its softening point and penetration characteristics. Suitability for an application must be determined using the actual product specification.",
    use: "Potential applications include selected waterproofing, coating and industrial formulations, subject to technical approval."
  },
  "90-10" => {
    title: "Oxidized Bitumen 90/10 | Technical Overview",
    description: "Learn about oxidized bitumen 90/10, grade selection, industrial uses and important specification requirements.",
    intro: "Oxidized Bitumen 90/10 is a relatively hard grade of blown bitumen. Its actual softening point, penetration and performance must be confirmed by laboratory documentation.",
    use: "Application suitability depends on formulation requirements, processing conditions and the relevant industry specification."
  },
  "90-15" => {
    title: "Oxidized Bitumen 90/15 | Properties & Uses",
    description: "Discover oxidized bitumen 90/15, its technical characteristics, potential applications and purchasing considerations.",
    intro: "Oxidized Bitumen 90/15 belongs to the family of air-blown bitumen grades used in selected industrial processes.",
    use: "Technical evaluation should consider consistency, temperature behavior, compatibility and the specified end use."
  },
  "1-to-3-oil-content" => {
    title: "Paraffin Wax 1–3% Oil Content | Industrial Guide",
    description: "Explore paraffin wax with 1–3% oil content, typical industrial applications and key quality considerations.",
    intro: "Paraffin Wax with 1–3% Oil Content refers to a wax category defined partly by its residual oil percentage. Other properties depend on the feedstock and refining process.",
    use: "Applications may include selected candle, coating and industrial formulations where the full wax specification meets production requirements."
  }
}

apply = ENV["APPLY"] == "1"
puts "MODE: #{apply ? 'WRITE' : 'READ-ONLY PREVIEW'}"

records = []

items.each do |item|
  slug = item.fetch("slug")
  info = details.fetch(slug)
  product = Product.find_by!(name: item.fetch("product"))

  if Grade.exists?(slug: slug) ||
     product.grades.where("LOWER(name) = ?", item.fetch("name").downcase).exists?
    abort "REVIEW DUPLICATE: #{slug}"
  end

  content = <<~HTML
    <p>#{info.fetch(:intro)}</p>
    <h2>Industrial Applications</h2>
    <p>#{info.fetch(:use)}</p>
    <h2>Technical Documentation</h2>
    <p>Before procurement, verify the certificate of analysis, applicable test methods, safety data sheet and required packing specifications. Grade names alone do not guarantee compliance with a particular standard.</p>
    <h2>Product Inquiries</h2>
    <p>Discuss grade requirements, available documentation and sourcing options with Global Synergy.</p>
    <p><a href="/inquiry">Send a product inquiry</a></p>
  HTML

  grade = Grade.new(
    product: product,
    name: item.fetch("name"),
    slug: slug,
    content: content,
    meta_title: info.fetch(:title),
    meta_description: info.fetch(:description)
  )

  abort "INVALID #{slug}: #{grade.errors.full_messages.join(', ')}" unless grade.valid?

  records << grade
  puts "READY: #{product.slug}/#{slug}"
end

if apply
  Grade.transaction do
    records.each do |grade|
      grade.save!
      puts "CREATED: #{grade.id} | #{grade.slug}"
    end
  end
else
  puts "VALIDATED: #{records.length}"
  puts "DATABASE CHANGES: NONE"
end
