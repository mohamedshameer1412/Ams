<?php

return [
    ['GET', '/', 'HomeController@index', ['guest']],

    ['GET', '/login', 'Auth\\LoginController@index', ['guest']],
    ['POST', '/login', 'Auth\\LoginController@authenticate', ['guest', 'csrf']],

    ['POST', '/logout', 'Auth\\LogoutController@logout', ['auth', 'csrf']],

    ['GET', '/forgot-password', 'Auth\\ForgotPasswordController@index', ['guest']],
    ['POST', '/forgot-password', 'Auth\\ForgotPasswordController@requestReset', ['guest', 'csrf']],
    ['GET', '/reset-password', 'Auth\\ResetPasswordController@index', ['guest']],
    ['POST', '/reset-password', 'Auth\\ResetPasswordController@reset', ['guest', 'csrf']],

    ['GET', '/admin/dashboard', 'Admin\\DashboardController@index', ['auth', 'role:Admin']],
    ['GET', '/teacher/dashboard', 'Teacher\\DashboardController@index', ['auth', 'role:Teacher']],
    ['GET', '/student/dashboard', 'Student\\DashboardController@index', ['auth', 'role:Student']],
];
