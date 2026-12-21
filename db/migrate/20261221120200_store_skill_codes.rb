# frozen_string_literal: true

class StoreSkillCodes < ActiveRecord::Migration[8.1]
  SKILL_CODES = ["art", "audio", "code", "game_design", "writing"].freeze

  def up
    move_to_skill_code :needed_skills, :team_id
    move_to_skill_code :known_skills, :account_id
    drop_table :skills
  end

  def down
    raise ActiveRecord::IrreversibleMigration
  end

  private

  def move_to_skill_code(table, owner_column)
    add_column table, :skill, :string

    execute <<~SQL.squish
      UPDATE #{table} SET skill = skills.code FROM skills WHERE skills.id = #{table}.skill_id
    SQL
    execute <<~SQL.squish
      DELETE FROM #{table} WHERE skill IS NULL OR skill NOT IN (#{SKILL_CODES.map { |code| quote(code) }.join(", ")})
    SQL
    execute <<~SQL.squish
      DELETE FROM #{table} duplicate USING #{table} kept
      WHERE duplicate.#{owner_column} = kept.#{owner_column} AND duplicate.skill = kept.skill AND duplicate.id > kept.id
    SQL

    change_column_null table, :skill, false
    remove_column table, :skill_id
    add_index table, [owner_column, :skill], unique: true
  end
end
