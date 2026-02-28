# Attendance Reporting System Design (DataTables)

This design defines a robust attendance reporting system for Admin/Teacher usage with DataTables server-side processing.

Features covered:
- Search
- Sorting
- Pagination
- Export: CSV, Excel, PDF, Print
- Filters: Class, Section, Subject, Teacher, Student, Date, Date range, Month

---

## 1) Filtering engine design

## 1.1 Request contract

Use a normalized filter payload (GET/POST) mapped from DataTables + custom filter form:

- DataTables fields:
  - `draw`
  - `start`
  - `length`
  - `order[0][column]`
  - `order[0][dir]`
  - `search[value]`
- Custom filters:
  - `academic_year`
  - `class_id`
  - `section_id`
  - `subject_id`
  - `teacher_id`
  - `student_id`
  - `date` (single date)
  - `from_date`
  - `to_date`
  - `month` (format `YYYY-MM`)

## 1.2 Filter precedence rules

1. If `date` is present, use exact date match and ignore date range/month.
2. Else if `from_date`/`to_date` present, apply inclusive range.
3. Else if `month` present, derive first/last day and apply range.
4. If none provided, default to current month for admin reports.

## 1.3 Role scoping

- **Admin**: unrestricted.
- **Teacher**: force `teacher_id = current_teacher_id` regardless of inbound filter.
- **Student**: force `student_id = current_student_id` (if student-facing reports enabled).

## 1.4 Search behavior

Global search (`search[value]`) should match against:
- student name
- admission number
- teacher name
- subject code/name
- class + section label
- attendance status

Use `LIKE` against a controlled whitelist of columns.

## 1.5 Sorting whitelist

Map DataTables column indexes to safe SQL expressions:

- `0 -> s.session_date`
- `1 -> s.period_no`
- `2 -> class_name`
- `3 -> section_name`
- `4 -> subject_name`
- `5 -> teacher_name`
- `6 -> student_name`
- `7 -> ar.attendance_status`

Reject unknown sort columns and fallback to `s.session_date DESC`.

---

## 2) Query structure

Use two-layer query design:

1. **Base CTE/subquery** with all joins and filter conditions.
2. **DataTables wrappers** for total count, filtered count, and paginated rows.

## 2.1 Base join graph

```sql
attendance_records ar
JOIN attendance_sessions s           ON s.attendance_session_id = ar.attendance_session_id
JOIN teacher_assignments ta          ON ta.teacher_assignment_id = s.teacher_assignment_id
JOIN student_assignments sa          ON sa.student_assignment_id = ar.student_assignment_id
JOIN students st                     ON st.student_id = sa.student_id
JOIN users su                        ON su.user_id = st.user_id
JOIN teachers t                      ON t.teacher_id = ta.teacher_id
JOIN users tu                        ON tu.user_id = t.user_id
JOIN subjects sub                    ON sub.subject_id = ta.subject_id
JOIN sections sec                    ON sec.section_id = ta.section_id
JOIN classes c                       ON c.class_id = sec.class_id
```

## 2.2 Core select (report rows)

Select fields:
- `s.session_date`
- `s.period_no`
- `c.class_name`
- `sec.section_name`
- `sub.subject_name`
- `CONCAT(tu.first_name, ' ', tu.last_name) AS teacher_name`
- `CONCAT(su.first_name, ' ', su.last_name) AS student_name`
- `st.admission_no`
- `ar.attendance_status`
- `ar.remark`

## 2.3 Counts for DataTables

- `recordsTotal`: count over unfiltered role-scoped dataset.
- `recordsFiltered`: count after applying current filters/search.

## 2.4 Pagination query

Apply:
- `ORDER BY <safe_column> <safe_direction>`
- `LIMIT :length OFFSET :start`

Use prepared statements for all bound values.

## 2.5 Aggregated summary query (optional cards)

For KPI cards above table:
- total sessions
- present count
- absent count
- late count
- attendance percentage

This query reuses identical filters to keep numbers consistent with table/export.

---

## 3) Export handling

## 3.1 Export endpoints

Provide dedicated endpoints with same filter contract:
- `GET /admin/reports/attendance/export/csv`
- `GET /admin/reports/attendance/export/excel`
- `GET /admin/reports/attendance/export/pdf`
- `GET /admin/reports/attendance/export/print`

## 3.2 Single source of truth

Build a shared `AttendanceReportQueryBuilder`:
- `buildFilters($input, $scope)`
- `buildBaseSql($filters)`
- `fetchRows($filters, $sort, $limit, $offset)`
- `fetchAllForExport($filters, $sort)`

DataTables and exports must both use this builder to avoid mismatch.

## 3.3 Format-specific behavior

### CSV
- Stream output line-by-line to reduce memory.
- UTF-8 BOM optional for Excel compatibility.

### Excel
- Use PhpSpreadsheet.
- Apply heading style, freeze first row, auto-size columns.

### PDF
- Use Dompdf or mPDF.
- Render printable HTML template with compact table style.
- Include report title + filter summary + generated timestamp.

### Print
- Render print-friendly HTML view in new tab.
- Include current filter chips and summary metrics.

## 3.4 Export audit

Log export metadata:
- user id
- role
- filters
- format
- timestamp

---

## 4) Performance optimization

## 4.1 Index strategy

Ensure/verify these indexes:

- `attendance_sessions(session_date)`
- `attendance_sessions(teacher_assignment_id, session_date)`
- `attendance_sessions(lock_status, session_date)`
- `attendance_records(student_assignment_id)`
- `attendance_records(attendance_status)`
- `teacher_assignments(teacher_id, section_id, subject_id, academic_year)`
- `student_assignments(student_id, section_id, academic_year)`
- `sections(class_id)`

Add composite indexes if real query plan indicates bottlenecks, for example:
- `attendance_records(attendance_session_id, attendance_status)`

## 4.2 Query plan discipline

- Always run `EXPLAIN` on filtered and unfiltered report queries.
- Avoid functions on indexed date columns in WHERE where possible.
- Convert month filter to range (`BETWEEN`) instead of `MONTH(date)=...`.

## 4.3 Server-side DataTables only

For large datasets:
- keep `length` max (e.g., 100)
- never fetch all rows for UI page
- return only requested slice

## 4.4 Caching strategy

- Cache lightweight aggregate cards for short TTL (e.g., 60 seconds) when filters are broad.
- Do not cache user-specific sensitive raw rows unless key-scoped by user + filter hash.

## 4.5 Operational controls

- Add rate limits on export endpoints.
- Queue very large PDF/Excel exports as background jobs.
- Use async notification when queued export is ready.

---

## DataTables response shape

```json
{
  "draw": 3,
  "recordsTotal": 12500,
  "recordsFiltered": 842,
  "data": [
    {
      "session_date": "2026-02-20",
      "period_no": 2,
      "class_name": "10",
      "section_name": "A",
      "subject_name": "Mathematics",
      "teacher_name": "Amit Sharma",
      "student_name": "Riya Patel",
      "admission_no": "ADM-1042",
      "attendance_status": "PRESENT",
      "remark": null
    }
  ]
}
```
