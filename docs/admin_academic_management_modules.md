# Admin Academic Management Modules Design

This document defines Admin-side academic management modules for Core PHP + XAMPP + MariaDB.

Scope:
- Classes CRUD
- Sections CRUD
- Subjects CRUD
- Teachers CRUD
- Students CRUD
- Assign Teacher to Class/Section/Subject
- Assign Student to Class/Section

UI conventions:
- DataTables for listing pages
- Export buttons (CSV, Excel, PDF/Print)
- Custom modal pattern for Create/Update/Delete (CUD)

---

## 1) Module flow

## 1.1 Classes CRUD

### List
- Route: `GET /admin/classes`
- Show DataTable columns:
  - `class_id`
  - `class_name`
  - `actions` (Edit/Delete)

### Create
- Trigger: "Add Class" button opens create modal.
- Submit: `POST /admin/classes`
- On success: close modal, reload DataTable rowset, show success toast.

### Update
- Trigger: row action opens edit modal pre-filled.
- Submit: `POST /admin/classes/{id}/update`
- On success: close modal, redraw row, success toast.

### Delete
- Trigger: row action opens delete confirm modal.
- Submit: `POST /admin/classes/{id}/delete`
- Soft safety: block deletion when sections/assignments exist.

---

## 1.2 Sections CRUD

### List
- Route: `GET /admin/sections`
- Columns:
  - `section_id`
  - `class_name`
  - `section_name`
  - `actions`

### Create/Update/Delete
- Same modal lifecycle as classes.
- Create/update requires selecting `class_id`.
- Delete blocked if teacher/student assignments reference section.

---

## 1.3 Subjects CRUD

### List
- Route: `GET /admin/subjects`
- Columns:
  - `subject_code`
  - `subject_name`
  - `actions`

### Create/Update/Delete
- Create subject with unique code and unique name.
- Delete blocked if linked to teacher assignments/timetable.

---

## 1.4 Teachers CRUD

### List
- Route: `GET /admin/teachers`
- Columns:
  - `teacher_id`
  - `employee_code`
  - `full_name`
  - `email`
  - `status`
  - `actions`

### Create
- Create `users` row (role = Teacher) + `teachers` row in one transaction.

### Update
- Update profile fields (name/email/status).
- Optional password reset flow via auth module (not inline plaintext edit).

### Delete
- Prefer deactivate (`is_active = 0`) instead of hard delete.
- Hard delete blocked if assignment history exists.

---

## 1.5 Students CRUD

### List
- Route: `GET /admin/students`
- Columns:
  - `student_id`
  - `admission_no`
  - `full_name`
  - `email`
  - `status`
  - `actions`

### Create/Update/Delete
- Same pattern as Teachers:
  - Transaction for create (`users` + `students`).
  - Deactivate preferred over hard delete.
  - Hard delete blocked when attendance/assignment history exists.

---

## 1.6 Assign Teacher to Class/Section/Subject

### List
- Route: `GET /admin/teacher-assignments`
- Columns:
  - teacher
  - class
  - section
  - subject
  - academic_year
  - assigned_on
  - actions

### Create Assignment
- Modal fields:
  - teacher
  - class (optional UI helper)
  - section
  - subject
  - academic_year
- Submit: `POST /admin/teacher-assignments`
- Unique guard: `(teacher_id, section_id, subject_id, academic_year)`.

### Update/Delete
- Update limited to assignment metadata (or replace with delete + recreate).
- Delete blocked if timetable/attendance sessions already exist.

---

## 1.7 Assign Student to Class/Section

### List
- Route: `GET /admin/student-assignments`
- Columns:
  - student
  - class
  - section
  - academic_year
  - roll_number
  - actions

### Create Assignment
- Modal fields:
  - student
  - class (optional helper)
  - section
  - academic_year
  - roll_number
- Unique guards:
  - `(student_id, section_id, academic_year)`
  - `(section_id, academic_year, roll_number)`

### Update/Delete
- Update roll number and assignment metadata.
- Delete blocked if attendance records already exist for that assignment.

---

## 2) Validation logic

Common server-side rules (always enforce server-side even if client validates):

1. Required fields must be non-empty after trim.
2. IDs must be numeric and reference active records.
3. String lengths:
   - class name <= 50
   - section <= 20
   - subject code <= 20
   - subject name <= 100
   - employee code <= 30
   - admission no <= 40
4. Email format validation + uniqueness in `users`.
5. Role integrity:
   - teacher create -> role must be `Teacher`
   - student create -> role must be `Student`
6. Uniqueness checks mapped to DB indexes before write for friendly error messages.
7. Assignment validation:
   - section must belong to selected class when class provided in UI.
   - assignment duplicates rejected.
8. Delete validation:
   - fail fast when foreign key dependents exist.
9. CSRF token required for all CUD operations.
10. Authorization required: only Admin role can access these module routes.

---

## 3) Database interaction

Pattern:
- Repository/service layer handles SQL.
- Prepared statements only.
- Transactions for multi-table writes.
- Paginated/filterable list queries for DataTables server-side mode.

## 3.1 CRUD pattern examples

### Create Teacher (transaction)
1. Insert into `users` with hashed password and `role_id` for Teacher.
2. Insert into `teachers` with `user_id`, `employee_code`.
3. Commit.

Rollback if any step fails.

### Create Student (transaction)
1. Insert into `users` with Student role.
2. Insert into `students` with `user_id`, `admission_no`.
3. Commit.

### Create Teacher Assignment
- Insert into `teacher_assignments`.
- Catch duplicate key violation and return domain error: "Teacher already assigned for this section/subject/year".

### Create Student Assignment
- Insert into `student_assignments`.
- Handle unique violations for both assignment duplication and roll number conflict.

## 3.2 DataTables queries

- Use server-side parameters:
  - search term
  - order column + direction
  - start/length
- Return payload:
  - `draw`
  - `recordsTotal`
  - `recordsFiltered`
  - `data`

## 3.3 Export strategy

From same filters/search state:
- CSV export endpoint
- Excel export endpoint
- Print/PDF endpoint

Keep export query logic shared with list query builder to avoid mismatch.

---

## 4) UI workflow

## 4.1 Listing page composition

- Page header: title + "Create" button.
- Filter row: search, class/section filters where relevant.
- DataTable container with action column.
- Export buttons: CSV, Excel, Print.

## 4.2 Custom modal workflow (CUD)

### Create modal
- Open empty form.
- Submit via AJAX.
- Disable submit button + show spinner while processing.
- On success: close modal, reset form, refresh DataTable, show toast.

### Update modal
- Open with pre-filled values from row data or detail API.
- Submit via AJAX.
- On success: close and redraw only updated row if possible.

### Delete modal
- Show entity summary and dependency warning.
- Require explicit confirm action.
- On success: remove row and show toast.

## 4.3 Responsive behavior

- Desktop: full table with all columns.
- Tablet: hide low-priority columns and use row-details expansion.
- Mobile: card/list fallback using DataTables responsive plugin.
- Modals full-width on small screens (`modal-fullscreen-sm-down`).

---

## 5) Error handling plan

## 5.1 Validation errors
- Return HTTP 422 + field-level messages.
- Render inline under each input.

## 5.2 Authorization/authentication errors
- Unauthenticated: HTTP 401 -> redirect to login.
- Unauthorized role: HTTP 403 with generic message.

## 5.3 Domain conflicts
- Duplicate assignment, duplicate code/email/roll number: HTTP 409.
- Show human-readable, non-technical conflict message.

## 5.4 FK dependency errors on delete
- Return HTTP 409 with dependency-specific message, for example:
  - "Cannot delete section with active student assignments."

## 5.5 Unexpected server errors
- Return HTTP 500 with generic UI message.
- Log full stack trace + request context to server logs.
- Do not expose SQL errors to UI.

## 5.6 UX rules for errors
- Keep modal open when error occurs.
- Preserve user input after failed submit.
- Focus first invalid field.
- Use consistent alert component for global errors.

---

## Suggested route map (Admin only)

- `GET /admin/classes`
- `POST /admin/classes`
- `POST /admin/classes/{id}/update`
- `POST /admin/classes/{id}/delete`

- `GET /admin/sections`
- `POST /admin/sections`
- `POST /admin/sections/{id}/update`
- `POST /admin/sections/{id}/delete`

- `GET /admin/subjects`
- `POST /admin/subjects`
- `POST /admin/subjects/{id}/update`
- `POST /admin/subjects/{id}/delete`

- `GET /admin/teachers`
- `POST /admin/teachers`
- `POST /admin/teachers/{id}/update`
- `POST /admin/teachers/{id}/delete`

- `GET /admin/students`
- `POST /admin/students`
- `POST /admin/students/{id}/update`
- `POST /admin/students/{id}/delete`

- `GET /admin/teacher-assignments`
- `POST /admin/teacher-assignments`
- `POST /admin/teacher-assignments/{id}/update`
- `POST /admin/teacher-assignments/{id}/delete`

- `GET /admin/student-assignments`
- `POST /admin/student-assignments`
- `POST /admin/student-assignments/{id}/update`
- `POST /admin/student-assignments/{id}/delete`
