class CreateCrafts < ActiveRecord::Migration[5.0]
  def change
    create_table :crafts do |t|
      t.string :title, null: false, limit: 80
      t.text :input, null: false
      t.text :pipeline, null: false
      t.text :output, null: false
      t.timestamps
    end
    add_index :crafts, :created_at
  end
end
