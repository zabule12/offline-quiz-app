# Profile Edge Cases & Defensive Handling

| # | Edge Case | Implemented Safeguard |
| :--- | :--- | :--- |
| 1 | **Empty or whitespace-only name** | `User.validateName` returns `'Name required'` in `ProfileSetupScreen`, and `ProfileService.saveProfile` rejects invalid names returning `false` without modifying SQLite. |
| 2 | **Department not selected** | `DropdownButtonFormField` enforces `User.validateDepartment` returning `'Department required'` until one of the 7 departments is chosen. |
| 3 | **Optional Student ID left blank or deleted** | `User.normalizeStudentId` converts empty/whitespace strings to `null` in SQLite, while `User.displayStudentId` renders `'Not provided'` across UI screens. |
| 4 | **Duplicate Student ID in SQLite** | `SqliteDatabaseService.savePrimaryProfile` clears any conflicting `student_id` on non-primary legacy rows (`id != 1`) inside a transaction before saving row `id = 1`, preventing `UNIQUE` constraint crashes. |
| 5 | **App crash or interruption mid-save** | All profile writes (`savePrimaryProfile`) and resets (`clearProfileAndProgress`) execute inside atomic SQLite transactions (`db.transaction`). |
| 6 | **Corrupted or missing profile row** | `ProfileService.initializeProfile` and `getProfile` catch parsing/DB errors and fall back safely to setup (`isNew: true`) or default metadata (`Unnamed Student` / `Undeclared`). |
| 7 | **Portrait & landscape orientation on setup** | `ProfileSetupScreen` wraps the form inside `SafeArea`, `SingleChildScrollView`, and `ConstrainedBox`, keeping all fields and the `Continue` button accessible in both orientations. |
| 8 | **Legacy v1 databases without new columns** | `_migrateUsersTable` runs `ALTER TABLE` automatically during `onUpgrade` and `onOpen`, keeping prior `QuizAttempts` (`user_id = 1`) intact without `ON DELETE CASCADE` loss. |
