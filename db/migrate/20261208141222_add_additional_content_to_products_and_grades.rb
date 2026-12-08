class AddAdditionalContentToProductsAndGrades < ActiveRecord::Migration[8.1]
  def change
    add_column :products, :additional_content, :text
    add_column :grades, :additional_content, :text
  end
end
