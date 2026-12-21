# Dictionaries

`app/dictionaries/` holds fixed lists of values (skills, membership kinds…) as ActiveHash classes that inherit from `Dictionary`. The `id` is the value stored in the column, and labels stay in I18n (`dictionaries.<dictionary>.<id>`).

- One dictionary per concept, even when values overlap.
- Check a value by its key (`Skill.find_by(id: value)`), never with `.ids.include?`.
- Don't add new value-list constants to models.
