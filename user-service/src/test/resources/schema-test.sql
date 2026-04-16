CREATE TABLE IF NOT EXISTS sys_role (
  id BIGINT PRIMARY KEY,
  role_name VARCHAR(50) NOT NULL,
  role_code VARCHAR(50) NOT NULL,
  description VARCHAR(500),
  is_deleted TINYINT NOT NULL DEFAULT 0,
  create_time TIMESTAMP NOT NULL,
  update_time TIMESTAMP NOT NULL,
  create_by BIGINT,
  update_by BIGINT
);

CREATE TABLE IF NOT EXISTS sys_user (
  id BIGINT PRIMARY KEY,
  username VARCHAR(50) NOT NULL,
  password VARCHAR(100) NOT NULL,
  real_name VARCHAR(50) NOT NULL,
  gender TINYINT NOT NULL DEFAULT 0,
  phone VARCHAR(20),
  email VARCHAR(100),
  dept_id BIGINT,
  class_id BIGINT,
  role_id BIGINT NOT NULL,
  status TINYINT NOT NULL DEFAULT 1,
  is_deleted TINYINT NOT NULL DEFAULT 0,
  create_time TIMESTAMP NOT NULL,
  update_time TIMESTAMP NOT NULL,
  create_by BIGINT,
  update_by BIGINT,
  avatar VARCHAR(255),
  remark VARCHAR(500)
);
