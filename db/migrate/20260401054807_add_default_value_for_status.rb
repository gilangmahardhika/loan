class AddDefaultValueForStatus < ActiveRecord::Migration[7.2]
  def change
    change_table :loans do |t|
      t.change_default :status, 0
    end
  end
end
