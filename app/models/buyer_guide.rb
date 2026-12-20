class BuyerGuide
  PAGES = {
    [ "Product", "base-oil" ] => {
      previous_title: "Base Oil Supplier & Exporter",
      previous_description: "Explore base oil for lubricant manufacturing, engine oils and industrial applications. Learn about SN150 and SN500 grades and request an export quotation.",
      title: "Base Oil for Lubricant Blending | SN150 and SN500",
      description: "Compare SN150 and SN500 base oils for lubricant blending. Check viscosity, pour point and flash point before requesting a shipment quote.",
      text: "SN150 is the lighter of these two grades. Blenders often use SN500 to raise the viscosity of a blend. Compare both oils at the same test temperature and check the pour point against the lowest expected operating temperature."
    },
    [ "Product", "rpo" ] => {
      previous_title: "Rubber Process Oil (RPO) Supplier for Tires",
      previous_description: "Rubber process oil (RPO) sourcing for tire and industrial rubber compounds. Explore oil types, selection criteria and packing options; request an export quotation.",
      title: "Rubber Process Oil (RPO) for Tire Compounds",
      description: "Evaluate rubber process oil for tire and industrial rubber compounds. Compare viscosity, polymer compatibility and test documentation for your application.",
      text: "Rubber process oil helps disperse fillers during mixing. When evaluating a replacement for an existing oil, trial it with the same polymer, filler loading and cure system. Compare mixing behaviour, hardness and aging before approving a change."
    },
    [ "Grade", "base-oil-sn-500" ] => {
      previous_title: "Base Oil SN500 Specifications",
      previous_description: "Review SN500 solvent-neutral base oil, a higher-viscosity component for lubricant formulations. Compare its characteristics with lighter SN150.",
      title: "SN500 Base Oil | Viscosity and Batch Specifications",
      description: "Review SN500 base oil for gear oils and industrial lubricants. Compare ASTM D445 viscosity, viscosity index and batch certificates before ordering.",
      text: "SN500 is a grade designation. To qualify a lot, compare its certificate of analysis with your agreed limits for kinematic viscosity at 100°C (ASTM D445) and viscosity index (ASTM D2270). Typical values alone cannot confirm compliance."
    }
  }.freeze

  def self.for(record)
    return unless record.respond_to?(:slug)

    guide = PAGES[[ record.class.name, record.slug ]]
    return unless guide

    # Only replace blank values or the copy reviewed on 14 December 2026.
    # Preserve subsequent edits in the CMS independently for each field.
    title = record.try(:meta_title).to_s.sub(/\s*\|\s*Global Synergy\s*\z/i, "").strip
    description = record.try(:meta_description).to_s.strip
    result = guide.dup
    result[:title] = title if title.present? && title != guide[:previous_title]
    result[:description] = description if description.present? && description != guide[:previous_description]
    result
  end
end
