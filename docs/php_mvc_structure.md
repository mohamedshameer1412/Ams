# Core PHP Attendance Management System — XAMPP + MariaDB MVC Architecture

## 1) Folder tree

```text
Ams/
├── app/
│   ├── Config/
│   │   └── database.php
│   └── Core/
│       └── Database.php
├── bootstrap/
│   └── app.php
├── database/
│   └── schema_mariadb.sql
├── docs/
│   └── php_mvc_structure.md
├── public/
│   ├── .htaccess
│   └── index.php
├── routes/
│   └── web.php
└── README.md
```

### Recommended full production tree

```text
attendance-management/
├── app/
│   ├── Core/
│   ├── Config/
│   ├── Middleware/
│   ├── Controllers/
│   │   ├── Admin/
│   │   ├── Teacher/
│   │   └── Student/
│   ├── Models/
│   ├── Services/
│   ├── Repositories/
│   ├── Views/
│   │   ├── layouts/
│   │   ├── components/
│   │   ├── admin/
│   │   ├── teacher/
│   │   └── student/
│   └── Helpers/
├── bootstrap/
├── public/
├── routes/
│   ├── web.php
│   ├── admin.php
│   ├── teacher.php
│   └── student.php
├── database/
│   ├── migrations/
│   └── schema_mariadb.sql
└── storage/
```

## 2) Purpose of each directory

- `public/`: XAMPP Apache document root target (`http://localhost/Ams/public`).
- `public/.htaccess`: enables central routing by rewriting all non-file requests to `index.php`.
- `bootstrap/`: app startup and autoload wiring.
- `app/Config`: environment-specific settings, especially MariaDB connection for XAMPP.
- `app/Core`: shared system classes (DB, router, request/response).
- `routes/`: central route declarations and role-based modules.
- `database/`: MariaDB schema and optional migrations/seeders.
- `docs/`: architecture and implementation guide.

## 3) Routing strategy

- Use **Front Controller** pattern: all traffic enters `public/index.php`.
- Use Apache rewrite (`public/.htaccess`) to route `/admin/*`, `/teacher/*`, `/student/*` centrally.
- Split route files:
  - `routes/web.php` for public/auth routes.
  - `routes/admin.php`, `routes/teacher.php`, `routes/student.php` for module routes.
- Apply middleware pipeline before controller execution:
  - `AuthMiddleware`
  - `RoleMiddleware:admin|teacher|student`
  - `CsrfMiddleware` for POST/PUT/DELETE.

## 4) Controller structure

Keep controllers thin and module-based:

- `Controllers/Admin/*`
  - `DashboardController`, `UserController`, `ClassController`, `SubjectController`, `AttendanceController`, `TimetableController`, `CsvImportController`
- `Controllers/Teacher/*`
  - `DashboardController`, `AttendanceController`, `TimetableController`, `StudentController`
- `Controllers/Student/*`
  - `DashboardController`, `AttendanceController`, `TimetableController`

Controller responsibility:
1. Validate request input.
2. Authorize via middleware/context.
3. Delegate business logic to services.
4. Return view/JSON response.

## 5) Model structure

MariaDB-aligned models (one per table):

- `Role`, `User`
- `Teacher`, `Student`
- `ClassRoom`, `Section`, `Subject`
- `TeacherAssignment`, `StudentAssignment`
- `TimetableEntry`
- `AttendanceSession`, `AttendanceRecord`

Data access strategy:
- Keep SQL in repositories for complex joins/reports.
- Use model for entity-level rules.
- Use services for workflows (CSV import, attendance marking, timetable planning).

## 6) View structure

Use a shared layout system:

- `Views/layouts/app.php` (base shell)
- `Views/layouts/admin.php`
- `Views/layouts/teacher.php`
- `Views/layouts/student.php`

Reusable components:
- `Views/components/navbar.php`
- `Views/components/sidebar.php`
- `Views/components/flash.php`
- `Views/components/table.php`
- `Views/components/pagination.php`

Module screens:
- `Views/admin/*`
- `Views/teacher/*`
- `Views/student/*`

---

## XAMPP-specific notes

1. Place project under: `C:\xampp\htdocs\Ams`
2. Access app via: `http://localhost/Ams/public`
3. Start Apache + MySQL from XAMPP Control Panel.
4. Create DB in phpMyAdmin: `attendance_management`
5. Import SQL file: `database/schema_mariadb.sql`
6. Keep DB user defaults (`root` / blank password) for local dev only.
