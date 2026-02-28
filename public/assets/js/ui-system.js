document.addEventListener('DOMContentLoaded', function () {
    const sidebar = document.querySelector('[data-ams-sidebar]');
    const toggles = document.querySelectorAll('[data-ams-sidebar-toggle]');

    toggles.forEach((button) => {
        button.addEventListener('click', () => {
            if (!sidebar) return;
            sidebar.classList.toggle('is-open');
        });
    });
});
