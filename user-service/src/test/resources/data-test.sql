DELETE FROM sys_user;
DELETE FROM sys_role;

INSERT INTO sys_role (id, role_name, role_code, description, is_deleted, create_time, update_time)
VALUES (1, '超级管理员', 'ROLE_SUPER_ADMIN', '系统', 0, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
       (2, '在校学生', 'ROLE_STUDENT', '默认注册', 0, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP);

INSERT INTO sys_user (id, username, password, real_name, gender, role_id, status, is_deleted, create_time, update_time)
VALUES (1900000000000000001, 'admin', '$2b$12$PDHcOtpEJ/lUVxGZh/fhC.cDHlBt6QC7X081Inu2.AaCGIv2nChim', '管理员', 1, 1, 1, 0, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP);
