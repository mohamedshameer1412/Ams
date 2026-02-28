# Attendance Recording System Design

This document defines the attendance recording model for Teacher, Admin, and Student roles.

Role scope:
- Teacher: view today's timetable and mark attendance per subject/class/day
- Admin: view all attendance
- Student: view own attendance

---

## 1) Attendance schema

Primary tables used:

### `attendance_sessions`
Represents one attendance event for a teaching slot.

Core fields:
- `attendance_session_id` (PK)
- `teacher_assignment_id` (FK -> teacher + section + subject context)
- `session_date`
- `period_no`
- `lock_status` ENUM(`OPEN`,`LOCKED`)
- `locked_at`
- `locked_by_user_id`
- `created_by_user_id`
- `created_at`

Constraints and indexes:
- `UNIQUE (teacher_assignment_id, session_date, period_no)`
- `idx_attendance_sessions_date`
- `idx_attendance_sessions_teacher_date`
- `idx_attendance_sessions_lock`

### `attendance_records`
Stores per-student status for an attendance session.

Core fields:
- `attendance_record_id` (PK)
- `attendance_session_id` (FK -> attendance_sessions)
- `student_assignment_id` (FK -> student_assignments)
- `attendance_status` ENUM(`PRESENT`,`ABSENT`,`LATE`,`EXCUSED`)
- `remark`
- `marked_at`

Constraints and indexes:
- `UNIQUE (attendance_session_id, student_assignment_id)`
- `idx_attendance_records_student`
- `idx_attendance_records_status`

### Related tables used in joins
- `teacher_assignments`
- `student_assignments`
- `students`, `teachers`, `users`
- `classes`, `sections`, `subjects`

---

## 2) Attendance marking logic

## Teacher flow

1. Teacher opens **Today Timetable** page.
2. System loads timetable slots for current day by teacher assignment.
3. Teacher selects one slot (subject + class/section + period).
4. System finds or creates corresponding `attendance_session` for today.
5. System loads enrolled students from `student_assignments` for that section/year.
6. Teacher marks status per student.
7. Save operation:
   - Upsert into `attendance_records` for each student
   - Update `marked_at`
8. Show success summary (present/absent/late/excused counts).

Rules:
- Marking allowed only when session `lock_status = OPEN`.
- Teacher can edit same-day records until locked.

## Admin flow

- Admin can view all attendance with filters.
- Admin can optionally reopen/lock by policy.

## Student flow

- Student can view only own attendance records.
- No write permission.

---

## 3) Attendance locking logic

Purpose: prevent post-finalization edits.

Lock model:
- `attendance_sessions.lock_status` controls editability.
- `OPEN`: teacher can mark/update.
- `LOCKED`: records read-only for teacher; admin policy decides override.

Lock operation:
1. Validate requester authorization (teacher owner of session or admin).
2. Ensure session has attendance rows for expected students.
3. Set:
   - `lock_status = 'LOCKED'`
   - `locked_at = NOW()`
   - `locked_by_user_id = current_user_id`

Unlock operation (admin-only recommended):
- Set `lock_status = 'OPEN'`, clear lock metadata.
- Log audit event.

Recommended policy:
- Auto-lock after cutoff time (example: 6:00 PM) or explicit teacher finalize action.

---

## 4) Percentage calculation logic

Use monthly summary logic over `attendance_records` + `attendance_sessions`.

Definitions:
- **Attended** = `PRESENT` + `LATE`
- **Total sessions** = count of all marked sessions for scope
- **Percentage** = `(attended / total) * 100`

Scopes supported:
- Student overall
- Student by subject
- Student by class/section
- Date-range and monthly rollups

SQL strategy:
- Base joins:
  - `attendance_records ar`
  - `attendance_sessions s`
  - `teacher_assignments ta`
  - `student_assignments sa`
- Group by dimensions as needed.
- Use `NULLIF(COUNT(*), 0)` to avoid division by zero.

The existing `v_student_attendance_monthly` view already supports monthly percentage reporting.

---

## 5) Filtering logic

## Teacher filters
- default: today only
- by period
- by class/section
- by subject

## Admin filters
- date range (`from_date`, `to_date`)
- academic year
- class
- section
- teacher
- subject
- attendance status

## Student filters
- own records only
- month/year
- subject
- status

Implementation pattern:
1. Build dynamic WHERE clauses from provided filters.
2. Always include role scope restriction:
   - Teacher -> own teacher assignments only
   - Student -> own student assignment only
   - Admin -> unrestricted
3. Apply ordering (`session_date DESC`, `period_no ASC`).
4. Paginate for DataTables server-side mode.
5. Reuse same filter object for export endpoints to keep listing/export consistent.

