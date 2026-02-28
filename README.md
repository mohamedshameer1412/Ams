# Ams

Core PHP Attendance Management System starter adapted for XAMPP + MariaDB with secure role-based authentication and SaaS UI system guidance.

## Included files
- `database/schema_mariadb.sql` — MariaDB-compatible schema (including `password_resets`).
- `app/Config/database.php` — XAMPP DB defaults (`root` / blank password).
- `app/Core/Database.php` — PDO connector.
- `app/Core/SessionManager.php` — secure session lifecycle helpers.
- `app/Core/Csrf.php` — CSRF token generation/validation helpers.
- `app/Middleware/*` — auth, guest, role, CSRF middleware classes.
- `app/Controllers/Auth/*` — login, logout, forgot-password, reset-password controllers.
- `public/index.php` + `public/.htaccess` — front-controller routing setup.
- `public/assets/css/ui-system.css` — responsive SaaS UI tokens and component styling.
- `public/assets/js/ui-system.js` — sidebar interaction behavior.
- `bootstrap/app.php` — app bootstrap/autoload + session/csrf initialization.
- `routes/web.php` — central route list including separate dashboards by role.
- `docs/php_mvc_structure.md` — MVC architecture guide.
- `docs/auth_system_design.md` — secure role-based authentication design.
- `docs/saas_ui_system.md` — professional SaaS UI blueprint and component standards.
- `docs/admin_academic_management_modules.md` — Admin academic CRUD/assignment module architecture.
- `docs/timetable_system_design.md` — 6-day timetable design with clash prevention and editable workflow.
- `docs/attendance_recording_system_design.md` — Teacher/Admin/Student attendance recording workflow and locking logic.
- `docs/attendance_reporting_system_design.md` — DataTables reporting architecture with filters, exports, and performance guidance.

## XAMPP setup
1. Copy project to `C:\xampp\htdocs\Ams`
2. Start Apache and MySQL in XAMPP.
3. Create database `attendance_management` in phpMyAdmin.
4. Import `database/schema_mariadb.sql` in phpMyAdmin (Import tab).
5. Open `http://localhost/Ams/public`

## MariaDB import via CLI (optional)

```bash
mysql -u root attendance_management < database/schema_mariadb.sql
```
