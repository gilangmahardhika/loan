class CreateLoans < ActiveRecord::Migration[7.2]
  def change
    create_table :loans do |t|
      t.references :user, null: false, foreign_key: true
      t.decimal :mrp
      t.decimal :dp
      t.integer :vehicle_year
      t.string :police_number
      t.string :machine_number
      t.integer :status

      t.timestamps
    end
    add_index :loans, :police_number, unique: true
    add_index :loans, :machine_number, unique: true
    add_index :loans, :status
  end
end
