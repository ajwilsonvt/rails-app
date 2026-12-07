class AddVersionToCrafts < ActiveRecord::Migration[8.1]
  def change
    add_column :crafts, :version, :integer, null: false, default: 1

    # Texts saved earlier under one title become its versions, oldest first.
    reversible do |direction|
      direction.up do
        execute <<~SQL
          UPDATE crafts SET version =
            (SELECT COUNT(*) FROM crafts AS earlier
             WHERE earlier.title = crafts.title AND earlier.id <= crafts.id)
        SQL
      end
    end

    add_index :crafts, [:title, :version], unique: true
  end
end
