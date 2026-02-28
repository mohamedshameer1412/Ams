# 6-Day Timetable System Design (Mon–Sat)

This design provides a production-ready timetable model for Admin scheduling.

---

## 1) Table structure

## 1.1 `timetable`

Purpose: Store class/section period slots for Monday through Saturday with teacher and subject assignments.

Key fields:
- `timetable_id` (PK)
- `academic_year` (e.g., `2025-26`)
- `class_id` (FK -> `classes`)
- `section_id` (FK -> `sections`, nullable for class-wide slot)
- `teacher_id` (FK -> `teachers`)
- `subject_id` (FK -> `subjects`)
- `day_of_week` ENUM(`MON`,`TUE`,`WED`,`THU`,`FRI`,`SAT`)
- `period_no` (1..N)
- `start_time`, `end_time`
- `is_active`

Constraints:
- `UNIQUE (academic_year, teacher_id, day_of_week, period_no)` => prevent teacher clash
- `UNIQUE (academic_year, class_id, day_of_week, period_no)` => prevent class overlap
- `UNIQUE (academic_year, section_id, day_of_week, period_no)` => prevent section overlap
- `CHECK (start_time < end_time)`

Indexes:
- `idx_timetable_lookup (academic_year, class_id, section_id, day_of_week, period_no)`

## 1.2 Related masters
- `classes`
- `sections`
- `subjects`
- `teachers`

These are already modeled and referenced by foreign keys.

---

## 2) Conflict detection logic

Conflicts are detected at two levels:

1. **Application pre-check (friendly errors)**
   - Teacher clash query:
     - same `academic_year`, `teacher_id`, `day_of_week`, `period_no`, active
   - Class overlap query:
     - same `academic_year`, `class_id`, `day_of_week`, `period_no`, active
   - Section overlap query (if section selected):
     - same `academic_year`, `section_id`, `day_of_week`, `period_no`, active

2. **Database unique constraints (hard safety)**
   - If race condition occurs, DB rejects duplicate unique slot.
   - Return HTTP 409 + human-readable message.

Edit flow conflict behavior:
- Exclude current row (`timetable_id <> :id`) during pre-check on update.

---

## 3) Validation algorithm

Input validation steps (server-side):

1. Required checks:
   - `academic_year`, `class_id`, `teacher_id`, `subject_id`, `day_of_week`, `period_no`, `start_time`, `end_time`
2. Domain checks:
   - `day_of_week` in `MON..SAT`
   - `period_no >= 1`
   - `start_time < end_time`
3. Referential checks:
   - class/teacher/subject exist and active
   - if section provided, section belongs to class
4. Clash pre-checks:
   - teacher slot free
   - class slot free
   - section slot free (if section provided)
5. Save within transaction:
   - insert/update timetable row
6. Handle DB constraint violations:
   - map unique key name -> user-facing conflict message

---

## 4) UI flow

## 4.1 Listing page

Route: `GET /admin/timetable`

- DataTable columns:
  - academic year
  - class
  - section
  - day
  - period
  - time range
  - subject
  - teacher
  - status
  - actions
- Features:
  - search
  - filters (year, class, section, teacher, day)
  - export buttons (CSV, Excel, Print)
  - responsive row-details on small screens

## 4.2 Create/Update/Delete modal workflow

- **Create**: custom modal opens with empty form
- **Update**: custom modal pre-fills current slot data
- **Delete**: confirm modal with summary (class/day/period/teacher)

On submit:
1. Disable submit button + show loading state
2. AJAX request to backend
3. Success -> close modal, reload DataTable, show toast
4. Validation error -> keep modal open, show inline errors
5. Conflict error -> show top alert and highlight relevant fields

## 4.3 Editable behavior

Editable rules:
- Admin can edit all active timetable rows.
- Past academic-year entries may be read-only by policy (optional).
- Soft deactivate using `is_active = 0` for audit-friendly history.

---

## 5) Example pseudo-code

```pseudo
function saveTimetableSlot(payload, currentId = null):
    validateRequired(payload)
    validateDay(payload.day_of_week in [MON,TUE,WED,THU,FRI,SAT])
    validateTime(payload.start_time < payload.end_time)
    assertExists('classes', payload.class_id)
    assertExists('teachers', payload.teacher_id)
    assertExists('subjects', payload.subject_id)

    if payload.section_id is not null:
        assertSectionBelongsToClass(payload.section_id, payload.class_id)

    if teacherClash(payload, currentId):
        return conflict("Teacher already assigned in this period")

    if classClash(payload, currentId):
        return conflict("Class already has a period in this slot")

    if payload.section_id is not null and sectionClash(payload, currentId):
        return conflict("Section already has a period in this slot")

    beginTransaction()
    try:
        if currentId is null:
            insert into timetable (...)
        else:
            update timetable set ... where timetable_id = currentId
        commit()
        return success()
    catch UniqueConstraintError as e:
        rollback()
        if e.key == 'uq_timetable_teacher_slot':
            return conflict("Teacher clash detected")
        if e.key == 'uq_timetable_class_slot':
            return conflict("Class overlap detected")
        if e.key == 'uq_timetable_section_slot':
            return conflict("Section overlap detected")
        return conflict("Conflicting timetable slot")
    catch Exception:
        rollback()
        return serverError("Unable to save timetable slot")
```

