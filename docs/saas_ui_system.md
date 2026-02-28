# SaaS UI System for Attendance Management System

This guide defines a professional, responsive UI system for a Core PHP Attendance Management SaaS product using Bootstrap 5 and Bootstrap Icons.

Dependencies:
- Bootstrap 5.x
- Bootstrap Icons
- DataTables + Bootstrap 5 integration

---

## 1) Layout blueprint

### Global shell
Use a two-column app shell with sticky top navbar:

- Left: responsive sidebar navigation
- Right: content area with top navbar and page container

Structure:

```html
<body class="ams-app">
  <div class="d-flex ams-layout">
    <aside class="ams-sidebar" data-ams-sidebar></aside>
    <main class="flex-grow-1 min-vh-100">
      <header class="ams-topbar sticky-top"></header>
      <section class="container-fluid py-3 py-lg-4">
        <div class="ams-card p-3 p-lg-4">Page content</div>
      </section>
    </main>
  </div>
</body>
```

Grid rules:
- Desktop: fixed sidebar (272px), fluid content.
- Tablet/mobile: off-canvas sidebar with overlay.
- Content max-width for reporting pages: 1600px.

---

## 2) Sidebar design

### Behavior
- Desktop: always visible.
- Mobile: hidden by default; opened by toggle in navbar.
- Preserve active state by route matching.

### Sections
- Primary: Dashboard, Attendance, Timetable
- Management: Classes, Sections, Subjects, Users
- Utilities: Reports, Settings

### Item style
- Use icon + label + optional badge.
- 40px minimum interactive height.
- Active state uses darker background and white text.

Example item:

```html
<a class="nav-link active d-flex align-items-center gap-2" href="/admin/dashboard">
  <i class="bi bi-speedometer2"></i>
  <span>Dashboard</span>
</a>
```

---

## 3) Navbar design

### Layout
Left:
- Sidebar toggle button (shown on <= lg)
- Breadcrumb/page title

Right:
- Quick actions button
- Notifications dropdown
- Profile dropdown

### Visual style
- White background
- Bottom border and subtle shadow
- Height between 64px and 72px

### Navbar controls
Use icon buttons with clear hover/focus states and visible keyboard outline.

---

## 4) Dropdown design

Use Bootstrap dropdown with enhanced structure:

- Header block with title
- Scrollable content area for long lists
- Footer action (View all, Manage)

Professional standards:
- Width: 280px to 360px
- Rounded corners: 12px
- Drop shadow: soft elevation
- Item hover: neutral tint
- Include icon and metadata text per row

Example:

```html
<div class="dropdown-menu dropdown-menu-end p-0 shadow-sm border-0 rounded-3">
  <div class="px-3 py-2 border-bottom fw-semibold">Notifications</div>
  <a class="dropdown-item py-2" href="#">
    <i class="bi bi-calendar-check me-2"></i>Attendance finalized
  </a>
  <div class="px-3 py-2 border-top">
    <a href="/notifications" class="small text-primary text-decoration-none">View all</a>
  </div>
</div>
```

---

## 5) Input design

Use consistent form controls across all modules.

Standards:
- Height: 44px (default), 38px (dense table filters)
- Radius: 10px
- Border: neutral gray
- Focus: primary ring and border
- Labels: medium weight with helper text support

Validation style:
- Success: green border with helper text
- Error: red border with actionable message
- Keep server-side error messages directly under field

Input groups:
- Use icon prefix for search/email/username fields.
- Use suffix for clear/filter actions.

---

## 6) DataTable styling guide

Use DataTables Bootstrap 5 renderer.

### Table container
- Wrap in `.ams-table-wrap`
- Keep header sticky when used on long grids
- Avoid horizontal overflow by prioritizing responsive collapse

### DataTable settings
- Default page length: 10
- Enable column ordering except action columns
- Use server-side processing for large attendance logs
- Add export buttons: CSV, Excel, Print

### Styling targets
- Header background: light neutral
- Row hover: subtle blue tint
- Pagination buttons: rounded, compact
- Search input styled using `.ams-form-control`

Recommended initialization:

```javascript
new DataTable('#attendanceTable', {
  responsive: true,
  pageLength: 10,
  order: [[0, 'desc']],
  columnDefs: [{ targets: -1, orderable: false }]
});
```

---

## 7) Modal design guide

Use Bootstrap modal with custom animation class `.ams-modal`.

Modal variants:
- Create modal: primary header accent
- Update modal: neutral header accent
- Delete confirm modal: danger accent and compact content

Behavior rules:
- Focus trap enabled
- Escape closes non-destructive modal
- Delete modal requires explicit confirmation button
- Show loading state on submit

Animation:
- Enter: fade + slight translate/scale (240ms)
- Exit: fade out (200ms)

Structure:

```html
<div class="modal fade ams-modal" id="entityModal" tabindex="-1">
  <div class="modal-dialog modal-dialog-centered">
    <div class="modal-content">
      <div class="modal-header">
        <h5 class="modal-title">Create Record</h5>
      </div>
      <div class="modal-body">...</div>
      <div class="modal-footer">...</div>
    </div>
  </div>
</div>
```

---

## 8) Component standard rules

1. Use Bootstrap Icons consistently (`bi bi-*`); do not mix icon packs in the same page.
2. Keep spacing on 8px scale (`8, 16, 24, 32`).
3. Use semantic color tokens only (`primary`, `success`, `warning`, `danger`).
4. Minimum contrast ratio 4.5:1 for text.
5. Every interactive component must have visible keyboard focus.
6. Keep card radius and input radius consistent across modules.
7. Use reusable component partials for navbar, sidebar, table wrapper, modal, and form field.
8. Keep animation subtle and under 300ms.
9. Respect responsive breakpoints:
   - `<= 991px`: off-canvas sidebar
   - `>= 992px`: persistent sidebar
10. Data-dense pages must provide search, filter, pagination, and export actions.

---

Implementation assets in this repository:
- `public/assets/css/ui-system.css`
- `public/assets/js/ui-system.js`
