module PackingsHelper
  def packing_details_label(name)
    "View #{name.presence || "packing"} details"
  end
end
