-- 智慧在线考试与能力评估平台 — 全量表结构（MySQL 8.0）
-- 数据库名：dev_exam_platform（可按环境替换）

CREATE DATABASE IF NOT EXISTS `dev_exam_platform` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `dev_exam_platform`;

SET NAMES utf8mb4;

-- ========== 用户与权限 ==========
CREATE TABLE IF NOT EXISTS `sys_role` (
  `id` bigint NOT NULL COMMENT '角色ID',
  `role_name` varchar(50) NOT NULL COMMENT '角色名称',
  `role_code` varchar(50) NOT NULL COMMENT '角色编码',
  `description` varchar(500) DEFAULT NULL COMMENT '角色描述',
  `is_deleted` tinyint NOT NULL DEFAULT '0' COMMENT '逻辑删除',
  `create_time` datetime NOT NULL COMMENT '创建时间',
  `update_time` datetime NOT NULL COMMENT '修改时间',
  `create_by` bigint DEFAULT NULL COMMENT '创建人ID',
  `update_by` bigint DEFAULT NULL COMMENT '修改人ID',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_role_name` (`role_name`),
  UNIQUE KEY `uk_role_code` (`role_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='角色表';

CREATE TABLE IF NOT EXISTS `sys_user` (
  `id` bigint NOT NULL COMMENT '用户ID',
  `username` varchar(50) NOT NULL COMMENT '用户名',
  `password` varchar(100) NOT NULL COMMENT '加密密码',
  `real_name` varchar(50) NOT NULL COMMENT '真实姓名',
  `gender` tinyint NOT NULL DEFAULT '0' COMMENT '性别',
  `phone` varchar(20) DEFAULT NULL,
  `email` varchar(100) DEFAULT NULL,
  `dept_id` bigint DEFAULT NULL COMMENT '院系ID',
  `class_id` bigint DEFAULT NULL COMMENT '班级ID',
  `role_id` bigint NOT NULL COMMENT '角色ID',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '状态',
  `is_deleted` tinyint NOT NULL DEFAULT '0',
  `create_time` datetime NOT NULL,
  `update_time` datetime NOT NULL,
  `create_by` bigint DEFAULT NULL,
  `update_by` bigint DEFAULT NULL,
  `avatar` varchar(255) DEFAULT NULL,
  `remark` varchar(500) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_username` (`username`),
  KEY `idx_dept` (`dept_id`),
  KEY `idx_class` (`class_id`),
  KEY `idx_role` (`role_id`),
  KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户表';

CREATE TABLE IF NOT EXISTS `sys_menu` (
  `id` bigint NOT NULL,
  `parent_id` bigint NOT NULL DEFAULT '0',
  `menu_name` varchar(50) NOT NULL,
  `menu_type` tinyint NOT NULL COMMENT '0目录1菜单2按钮',
  `path` varchar(255) DEFAULT NULL,
  `component` varchar(255) DEFAULT NULL,
  `icon` varchar(50) DEFAULT NULL,
  `sort` int NOT NULL DEFAULT '0',
  `perms` varchar(100) DEFAULT NULL,
  `is_show` tinyint NOT NULL DEFAULT '1',
  `is_deleted` tinyint NOT NULL DEFAULT '0',
  `create_time` datetime NOT NULL,
  `update_time` datetime NOT NULL,
  `create_by` bigint DEFAULT NULL,
  `update_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_parent` (`parent_id`),
  KEY `idx_type_show` (`menu_type`,`is_show`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='菜单表';

CREATE TABLE IF NOT EXISTS `sys_role_menu` (
  `id` bigint NOT NULL,
  `role_id` bigint NOT NULL,
  `menu_id` bigint NOT NULL,
  `is_deleted` tinyint NOT NULL DEFAULT '0',
  `create_time` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_role_menu` (`role_id`,`menu_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='角色菜单关联';

CREATE TABLE IF NOT EXISTS `sys_dept` (
  `id` bigint NOT NULL,
  `dept_name` varchar(50) NOT NULL,
  `parent_id` bigint NOT NULL DEFAULT '0',
  `sort` int NOT NULL DEFAULT '0',
  `status` tinyint NOT NULL DEFAULT '1',
  `is_deleted` tinyint NOT NULL DEFAULT '0',
  `create_time` datetime NOT NULL,
  `update_time` datetime NOT NULL,
  `create_by` bigint DEFAULT NULL,
  `update_by` bigint DEFAULT NULL,
  `remark` varchar(500) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_parent` (`parent_id`),
  KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='院系表';

CREATE TABLE IF NOT EXISTS `sys_class` (
  `id` bigint NOT NULL,
  `class_name` varchar(50) NOT NULL,
  `dept_id` bigint NOT NULL,
  `major` varchar(50) DEFAULT NULL,
  `grade` varchar(20) DEFAULT NULL,
  `status` tinyint NOT NULL DEFAULT '1',
  `is_deleted` tinyint NOT NULL DEFAULT '0',
  `create_time` datetime NOT NULL,
  `update_time` datetime NOT NULL,
  `create_by` bigint DEFAULT NULL,
  `update_by` bigint DEFAULT NULL,
  `remark` varchar(500) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_dept` (`dept_id`),
  KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='班级表';

CREATE TABLE IF NOT EXISTS `sys_log_operation` (
  `id` bigint NOT NULL,
  `user_id` bigint NOT NULL,
  `username` varchar(50) NOT NULL,
  `operation` varchar(100) NOT NULL,
  `method` varchar(255) DEFAULT NULL,
  `params` text,
  `ip` varchar(50) DEFAULT NULL,
  `operate_time` datetime NOT NULL,
  `is_deleted` tinyint NOT NULL DEFAULT '0',
  `remark` varchar(500) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_user_time` (`user_id`,`operate_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='操作日志';

CREATE TABLE IF NOT EXISTS `sys_log_login` (
  `id` bigint NOT NULL,
  `user_id` bigint NOT NULL,
  `username` varchar(50) NOT NULL,
  `login_type` tinyint NOT NULL,
  `login_ip` varchar(50) DEFAULT NULL,
  `login_time` datetime NOT NULL,
  `status` tinyint NOT NULL DEFAULT '1',
  `error_msg` varchar(500) DEFAULT NULL,
  `is_deleted` tinyint NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `idx_user_time` (`user_id`,`login_time`),
  KEY `idx_type` (`login_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='登录日志';

-- ========== 课程 ==========
CREATE TABLE IF NOT EXISTS `course` (
  `id` bigint NOT NULL,
  `course_name` varchar(100) NOT NULL,
  `course_code` varchar(50) NOT NULL,
  `dept_id` bigint NOT NULL,
  `teacher_id` bigint NOT NULL,
  `course_desc` text,
  `status` tinyint NOT NULL DEFAULT '1',
  `is_deleted` tinyint NOT NULL DEFAULT '0',
  `create_time` datetime NOT NULL,
  `update_time` datetime NOT NULL,
  `create_by` bigint DEFAULT NULL,
  `update_by` bigint DEFAULT NULL,
  `cover_img` varchar(255) DEFAULT NULL,
  `credit` decimal(5,2) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_course_code` (`course_code`),
  KEY `idx_dept_teacher` (`dept_id`,`teacher_id`,`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='课程';

CREATE TABLE IF NOT EXISTS `course_chapter` (
  `id` bigint NOT NULL,
  `course_id` bigint NOT NULL,
  `chapter_name` varchar(100) NOT NULL,
  `parent_id` bigint NOT NULL DEFAULT '0',
  `sort` int NOT NULL DEFAULT '0',
  `is_deleted` tinyint NOT NULL DEFAULT '0',
  `create_time` datetime NOT NULL,
  `update_time` datetime NOT NULL,
  `create_by` bigint DEFAULT NULL,
  `update_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_course_parent` (`course_id`,`parent_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='章节';

CREATE TABLE IF NOT EXISTS `course_knowledge` (
  `id` bigint NOT NULL,
  `knowledge_name` varchar(100) NOT NULL,
  `chapter_id` bigint NOT NULL,
  `course_id` bigint NOT NULL,
  `sort` int NOT NULL DEFAULT '0',
  `is_deleted` tinyint NOT NULL DEFAULT '0',
  `create_time` datetime NOT NULL,
  `update_time` datetime NOT NULL,
  `create_by` bigint DEFAULT NULL,
  `update_by` bigint DEFAULT NULL,
  `remark` varchar(500) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_chapter_course` (`chapter_id`,`course_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='知识点';

-- ========== 题库 ==========
CREATE TABLE IF NOT EXISTS `question` (
  `id` bigint NOT NULL,
  `question_type` tinyint NOT NULL,
  `course_id` bigint NOT NULL,
  `knowledge_id` bigint NOT NULL,
  `question_content` text NOT NULL,
  `difficulty` tinyint NOT NULL,
  `score` decimal(5,2) NOT NULL,
  `creator_id` bigint NOT NULL,
  `audit_status` tinyint NOT NULL DEFAULT '0',
  `audit_user_id` bigint DEFAULT NULL,
  `audit_time` datetime DEFAULT NULL,
  `audit_remark` varchar(500) DEFAULT NULL,
  `is_collect` tinyint NOT NULL DEFAULT '0',
  `is_error` tinyint NOT NULL DEFAULT '0',
  `error_remark` varchar(500) DEFAULT NULL,
  `is_deleted` tinyint NOT NULL DEFAULT '0',
  `create_time` datetime NOT NULL,
  `update_time` datetime NOT NULL,
  `es_index` varchar(100) DEFAULT NULL,
  `remark` varchar(500) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_course_knowledge` (`course_id`,`knowledge_id`),
  KEY `idx_type_diff_audit` (`question_type`,`difficulty`,`audit_status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='题目';

CREATE TABLE IF NOT EXISTS `question_option` (
  `id` bigint NOT NULL,
  `question_id` bigint NOT NULL,
  `option_content` text NOT NULL,
  `option_sort` int NOT NULL,
  `is_correct` tinyint NOT NULL DEFAULT '0',
  `is_deleted` tinyint NOT NULL DEFAULT '0',
  `create_time` datetime NOT NULL,
  `update_time` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_q` (`question_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='题目选项';

CREATE TABLE IF NOT EXISTS `question_answer` (
  `id` bigint NOT NULL,
  `question_id` bigint NOT NULL,
  `answer_content` text NOT NULL,
  `analysis` text,
  `is_deleted` tinyint NOT NULL DEFAULT '0',
  `create_time` datetime NOT NULL,
  `update_time` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_q` (`question_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='题目答案';

CREATE TABLE IF NOT EXISTS `question_attachment` (
  `id` bigint NOT NULL,
  `question_id` bigint NOT NULL,
  `file_id` bigint NOT NULL,
  `file_type` tinyint NOT NULL,
  `file_desc` varchar(500) DEFAULT NULL,
  `is_deleted` tinyint NOT NULL DEFAULT '0',
  `create_time` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_q_f` (`question_id`,`file_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='题目附件';

CREATE TABLE IF NOT EXISTS `question_recycle` (
  `id` bigint NOT NULL,
  `question_id` bigint NOT NULL,
  `delete_time` datetime NOT NULL,
  `delete_user_id` bigint NOT NULL,
  `is_recover` tinyint NOT NULL DEFAULT '0',
  `recover_time` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_q_time` (`question_id`,`delete_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='题目回收站';

CREATE TABLE IF NOT EXISTS `question_check` (
  `id` bigint NOT NULL,
  `question_id` bigint NOT NULL,
  `similar_question_id` bigint NOT NULL,
  `similarity` decimal(5,2) NOT NULL,
  `create_time` datetime NOT NULL,
  `creator_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_q_sim` (`question_id`,`similar_question_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='题目查重';

-- ========== 试卷 ==========
CREATE TABLE IF NOT EXISTS `paper` (
  `id` bigint NOT NULL,
  `paper_name` varchar(100) NOT NULL,
  `paper_code` varchar(50) NOT NULL,
  `course_id` bigint NOT NULL,
  `paper_type` tinyint NOT NULL,
  `total_score` decimal(5,2) NOT NULL,
  `pass_score` decimal(5,2) NOT NULL,
  `exam_duration` int NOT NULL,
  `creator_id` bigint NOT NULL,
  `status` tinyint NOT NULL DEFAULT '0',
  `is_deleted` tinyint NOT NULL DEFAULT '0',
  `create_time` datetime NOT NULL,
  `update_time` datetime NOT NULL,
  `cover_watermark` varchar(100) DEFAULT NULL,
  `allow_preview` tinyint NOT NULL DEFAULT '1',
  `remark` varchar(500) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_paper_code` (`paper_code`),
  KEY `idx_course_type` (`course_id`,`paper_type`,`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='试卷';

CREATE TABLE IF NOT EXISTS `paper_question` (
  `id` bigint NOT NULL,
  `paper_id` bigint NOT NULL,
  `question_id` bigint NOT NULL,
  `question_sort` int NOT NULL,
  `paper_question_score` decimal(5,2) NOT NULL,
  `is_deleted` tinyint NOT NULL DEFAULT '0',
  `create_time` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_pq` (`paper_id`,`question_id`),
  KEY `idx_sort` (`question_sort`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='试卷题目';

CREATE TABLE IF NOT EXISTS `paper_strategy` (
  `id` bigint NOT NULL,
  `paper_id` bigint NOT NULL,
  `knowledge_id` bigint NOT NULL,
  `difficulty` tinyint NOT NULL,
  `question_type` tinyint NOT NULL,
  `question_count` int NOT NULL,
  `score_ratio` decimal(5,2) NOT NULL,
  `is_deleted` tinyint NOT NULL DEFAULT '0',
  `create_time` datetime NOT NULL,
  `update_time` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_paper` (`paper_id`,`knowledge_id`,`difficulty`,`question_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='组卷策略';

CREATE TABLE IF NOT EXISTS `paper_recycle` (
  `id` bigint NOT NULL,
  `paper_id` bigint NOT NULL,
  `delete_time` datetime NOT NULL,
  `delete_user_id` bigint NOT NULL,
  `is_recover` tinyint NOT NULL DEFAULT '0',
  `recover_time` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_p_time` (`paper_id`,`delete_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='试卷回收站';

-- ========== 考试 ==========
CREATE TABLE IF NOT EXISTS `exam` (
  `id` bigint NOT NULL,
  `exam_name` varchar(100) NOT NULL,
  `exam_code` varchar(50) NOT NULL,
  `paper_id` bigint NOT NULL,
  `course_id` bigint NOT NULL,
  `exam_type` tinyint NOT NULL,
  `start_time` datetime NOT NULL,
  `end_time` datetime NOT NULL,
  `late_time` int NOT NULL DEFAULT '15',
  `last_enter_time` datetime DEFAULT NULL,
  `allow_retry` tinyint NOT NULL DEFAULT '0',
  `retry_count` int NOT NULL DEFAULT '0',
  `pass_score` decimal(5,2) NOT NULL,
  `allow_view_answer` tinyint NOT NULL DEFAULT '1',
  `allow_view_analysis` tinyint NOT NULL DEFAULT '1',
  `status` tinyint NOT NULL DEFAULT '0',
  `creator_id` bigint NOT NULL,
  `invigilator_id` bigint DEFAULT NULL,
  `is_deleted` tinyint NOT NULL DEFAULT '0',
  `create_time` datetime NOT NULL,
  `update_time` datetime NOT NULL,
  `remark` varchar(500) DEFAULT NULL,
  `watermark_config` varchar(255) DEFAULT NULL,
  `view_permission` tinyint NOT NULL DEFAULT '1',
  `export_encrypt` tinyint NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_exam_code` (`exam_code`),
  KEY `idx_paper_course` (`paper_id`,`course_id`,`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='考试任务';

CREATE TABLE IF NOT EXISTS `exam_examinee` (
  `id` bigint NOT NULL,
  `exam_id` bigint NOT NULL,
  `user_id` bigint NOT NULL,
  `class_id` bigint NOT NULL,
  `dept_id` bigint NOT NULL,
  `exam_status` tinyint NOT NULL DEFAULT '0',
  `enter_time` datetime DEFAULT NULL,
  `submit_time` datetime DEFAULT NULL,
  `used_time` int DEFAULT NULL,
  `retry_times` int NOT NULL DEFAULT '0',
  `is_qualified` tinyint DEFAULT NULL,
  `total_score` decimal(5,2) DEFAULT NULL,
  `create_time` datetime NOT NULL,
  `update_time` datetime NOT NULL,
  `is_deleted` tinyint NOT NULL DEFAULT '0',
  `invigilator_remark` varchar(500) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_exam_user` (`exam_id`,`user_id`),
  KEY `idx_class_dept` (`class_id`,`dept_id`,`exam_status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='考生考试关联';

CREATE TABLE IF NOT EXISTS `exam_paper` (
  `id` bigint NOT NULL,
  `exam_id` bigint NOT NULL,
  `user_id` bigint NOT NULL,
  `paper_id` bigint NOT NULL,
  `paper_no` varchar(50) NOT NULL,
  `question_shuffle` tinyint NOT NULL DEFAULT '1',
  `option_shuffle` tinyint NOT NULL DEFAULT '1',
  `single_question_limit` int DEFAULT NULL,
  `create_time` datetime NOT NULL,
  `update_time` datetime NOT NULL,
  `is_deleted` tinyint NOT NULL DEFAULT '0',
  `expire_time` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_paper_no` (`paper_no`),
  KEY `idx_exam_user` (`exam_id`,`user_id`),
  KEY `idx_paper` (`paper_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='考生试卷';

CREATE TABLE IF NOT EXISTS `exam_answer` (
  `id` bigint NOT NULL,
  `exam_paper_id` bigint NOT NULL,
  `question_id` bigint NOT NULL,
  `user_id` bigint NOT NULL,
  `exam_id` bigint NOT NULL,
  `answer_content` text,
  `answer_time` datetime NOT NULL,
  `update_time` datetime NOT NULL,
  `is_correct` tinyint DEFAULT NULL,
  `score` decimal(5,2) DEFAULT NULL,
  `corrector_id` bigint DEFAULT NULL,
  `correct_time` datetime DEFAULT NULL,
  `correct_remark` varchar(500) DEFAULT NULL,
  `is_deleted` tinyint NOT NULL DEFAULT '0',
  `answer_status` tinyint NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `idx_paper_q` (`exam_paper_id`,`question_id`),
  KEY `idx_user_exam` (`user_id`,`exam_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='考生答题';

CREATE TABLE IF NOT EXISTS `exam_invigilate_log` (
  `id` bigint NOT NULL,
  `exam_id` bigint NOT NULL,
  `invigilator_id` bigint NOT NULL,
  `operate_type` tinyint NOT NULL,
  `user_id` bigint NOT NULL,
  `operate_content` varchar(500) NOT NULL,
  `operate_time` datetime NOT NULL,
  `operate_ip` varchar(50) DEFAULT NULL,
  `is_deleted` tinyint NOT NULL DEFAULT '0',
  `remark` varchar(500) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_exam_inv` (`exam_id`,`invigilator_id`),
  KEY `idx_user_type` (`user_id`,`operate_type`,`operate_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='监考日志';

CREATE TABLE IF NOT EXISTS `exam_abnormal` (
  `id` bigint NOT NULL,
  `exam_id` bigint NOT NULL,
  `user_id` bigint NOT NULL,
  `abnormal_type` tinyint NOT NULL,
  `abnormal_time` datetime NOT NULL,
  `abnormal_count` int NOT NULL DEFAULT '1',
  `abnormal_desc` text,
  `screenshot_url` varchar(255) DEFAULT NULL,
  `invigilator_id` bigint DEFAULT NULL,
  `handle_status` tinyint NOT NULL DEFAULT '0',
  `handle_time` datetime DEFAULT NULL,
  `handle_remark` varchar(500) DEFAULT NULL,
  `is_deleted` tinyint NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `idx_exam_user` (`exam_id`,`user_id`),
  KEY `idx_type_status` (`abnormal_type`,`handle_status`,`abnormal_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='考试异常';

CREATE TABLE IF NOT EXISTS `exam_recycle` (
  `id` bigint NOT NULL,
  `exam_id` bigint NOT NULL,
  `delete_time` datetime NOT NULL,
  `delete_user_id` bigint NOT NULL,
  `is_recover` tinyint NOT NULL DEFAULT '0',
  `recover_time` datetime DEFAULT NULL,
  `delete_remark` varchar(500) DEFAULT NULL,
  `is_deleted` tinyint NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `idx_exam_time` (`exam_id`,`delete_time`,`is_recover`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='考试回收站';

-- ========== 成绩与评估 ==========
CREATE TABLE IF NOT EXISTS `score` (
  `id` bigint NOT NULL,
  `exam_id` bigint NOT NULL,
  `user_id` bigint NOT NULL,
  `paper_id` bigint NOT NULL,
  `total_score` decimal(5,2) NOT NULL,
  `pass_score` decimal(5,2) NOT NULL,
  `is_qualified` tinyint NOT NULL,
  `ranking` int DEFAULT NULL,
  `dept_ranking` int DEFAULT NULL,
  `correct_status` tinyint NOT NULL DEFAULT '0',
  `score_release_time` datetime DEFAULT NULL,
  `score_modify_time` datetime DEFAULT NULL,
  `modify_user_id` bigint DEFAULT NULL,
  `modify_remark` varchar(500) DEFAULT NULL,
  `is_deleted` tinyint NOT NULL DEFAULT '0',
  `create_time` datetime NOT NULL,
  `update_time` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_exam_user` (`exam_id`,`user_id`),
  KEY `idx_paper` (`paper_id`,`is_qualified`,`correct_status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='成绩';

CREATE TABLE IF NOT EXISTS `score_review` (
  `id` bigint NOT NULL,
  `score_id` bigint NOT NULL,
  `user_id` bigint NOT NULL,
  `apply_time` datetime NOT NULL,
  `review_reason` text NOT NULL,
  `review_status` tinyint NOT NULL DEFAULT '0',
  `reviewer_id` bigint DEFAULT NULL,
  `review_time` datetime DEFAULT NULL,
  `review_result` text,
  `new_score` decimal(5,2) DEFAULT NULL,
  `is_deleted` tinyint NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `idx_score_user` (`score_id`,`user_id`,`review_status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='成绩复核';

CREATE TABLE IF NOT EXISTS `plagiarism_check` (
  `id` bigint NOT NULL,
  `exam_id` bigint NOT NULL,
  `paper_id` bigint NOT NULL,
  `user_id1` bigint NOT NULL,
  `user_id2` bigint NOT NULL,
  `similarity` decimal(5,2) NOT NULL,
  `plagiarism_type` tinyint NOT NULL,
  `check_time` datetime NOT NULL,
  `check_user_id` bigint NOT NULL,
  `handle_status` tinyint NOT NULL DEFAULT '0',
  `handle_time` datetime DEFAULT NULL,
  `handle_remark` varchar(500) DEFAULT NULL,
  `is_deleted` tinyint NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `idx_exam_paper` (`exam_id`,`paper_id`),
  KEY `idx_users` (`user_id1`,`user_id2`,`handle_status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='雷同卷检测';

-- ========== 文件与消息 ==========
CREATE TABLE IF NOT EXISTS `file` (
  `id` bigint NOT NULL,
  `file_name` varchar(255) NOT NULL,
  `file_path` varchar(512) NOT NULL,
  `file_size` bigint NOT NULL,
  `file_type` tinyint NOT NULL,
  `file_suffix` varchar(20) NOT NULL,
  `upload_user_id` bigint NOT NULL,
  `upload_time` datetime NOT NULL,
  `is_compress` tinyint NOT NULL DEFAULT '0',
  `compress_path` varchar(512) DEFAULT NULL,
  `is_watermark` tinyint NOT NULL DEFAULT '0',
  `watermark_content` varchar(100) DEFAULT NULL,
  `file_status` tinyint NOT NULL DEFAULT '1',
  `is_deleted` tinyint NOT NULL DEFAULT '0',
  `remark` varchar(500) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_user_type` (`upload_user_id`,`file_type`,`file_status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='文件';

CREATE TABLE IF NOT EXISTS `message` (
  `id` bigint NOT NULL,
  `user_id` bigint NOT NULL,
  `message_type` tinyint NOT NULL,
  `message_title` varchar(100) NOT NULL,
  `message_content` text NOT NULL,
  `push_channel` tinyint NOT NULL DEFAULT '1',
  `push_status` tinyint NOT NULL DEFAULT '0',
  `read_status` tinyint NOT NULL DEFAULT '0',
  `read_time` datetime DEFAULT NULL,
  `push_time` datetime DEFAULT NULL,
  `fail_reason` varchar(500) DEFAULT NULL,
  `is_deleted` tinyint NOT NULL DEFAULT '0',
  `create_time` datetime NOT NULL,
  `update_time` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_user_type` (`user_id`,`message_type`,`read_status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='消息通知';

CREATE TABLE IF NOT EXISTS `error_question` (
  `id` bigint NOT NULL,
  `user_id` bigint NOT NULL,
  `question_id` bigint NOT NULL,
  `exam_id` bigint DEFAULT NULL,
  `error_time` datetime NOT NULL,
  `error_reason` text,
  `error_count` int NOT NULL DEFAULT '1',
  `master_status` tinyint NOT NULL DEFAULT '0',
  `review_time` datetime DEFAULT NULL,
  `is_deleted` tinyint NOT NULL DEFAULT '0',
  `create_time` datetime NOT NULL,
  `update_time` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_user_q` (`user_id`,`question_id`),
  KEY `idx_exam_master` (`exam_id`,`master_status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='错题本';

-- ========== 系统与多租户 ==========
CREATE TABLE IF NOT EXISTS `system_param` (
  `id` bigint NOT NULL,
  `param_code` varchar(50) NOT NULL,
  `param_name` varchar(100) NOT NULL,
  `param_value` text NOT NULL,
  `param_type` tinyint NOT NULL,
  `remark` varchar(500) DEFAULT NULL,
  `status` tinyint NOT NULL DEFAULT '1',
  `is_deleted` tinyint NOT NULL DEFAULT '0',
  `create_time` datetime NOT NULL,
  `update_time` datetime NOT NULL,
  `update_user_id` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_param_code` (`param_code`),
  KEY `idx_type_status` (`param_type`,`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='系统参数';

CREATE TABLE IF NOT EXISTS `system_dict` (
  `id` bigint NOT NULL,
  `dict_type` varchar(50) NOT NULL,
  `dict_code` varchar(50) NOT NULL,
  `dict_value` varchar(100) NOT NULL,
  `sort` int NOT NULL DEFAULT '0',
  `status` tinyint NOT NULL DEFAULT '1',
  `is_deleted` tinyint NOT NULL DEFAULT '0',
  `create_time` datetime NOT NULL,
  `update_time` datetime NOT NULL,
  `remark` varchar(500) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_type_code` (`dict_type`,`dict_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='系统字典';

CREATE TABLE IF NOT EXISTS `tenant` (
  `id` bigint NOT NULL,
  `tenant_name` varchar(100) NOT NULL,
  `tenant_code` varchar(50) NOT NULL,
  `tenant_type` tinyint NOT NULL,
  `contact_person` varchar(50) DEFAULT NULL,
  `contact_phone` varchar(20) DEFAULT NULL,
  `contact_email` varchar(100) DEFAULT NULL,
  `status` tinyint NOT NULL DEFAULT '1',
  `expire_time` datetime DEFAULT NULL,
  `is_deleted` tinyint NOT NULL DEFAULT '0',
  `create_time` datetime NOT NULL,
  `update_time` datetime NOT NULL,
  `create_user_id` bigint DEFAULT NULL,
  `remark` varchar(500) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_tenant_code` (`tenant_code`),
  KEY `idx_type_status` (`tenant_type`,`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='租户';

CREATE TABLE IF NOT EXISTS `tenant_user` (
  `id` bigint NOT NULL,
  `tenant_id` bigint NOT NULL,
  `user_id` bigint NOT NULL,
  `user_role_in_tenant` varchar(50) DEFAULT NULL,
  `join_time` datetime NOT NULL,
  `leave_time` datetime DEFAULT NULL,
  `is_deleted` tinyint NOT NULL DEFAULT '0',
  `create_time` datetime NOT NULL,
  `update_time` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_tenant_user` (`tenant_id`,`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='租户用户';

CREATE TABLE IF NOT EXISTS `monitor_service` (
  `id` bigint NOT NULL,
  `service_name` varchar(100) NOT NULL,
  `service_code` varchar(50) NOT NULL,
  `status` tinyint NOT NULL,
  `cpu_usage` decimal(5,2) DEFAULT NULL,
  `memory_usage` decimal(5,2) DEFAULT NULL,
  `disk_usage` decimal(5,2) DEFAULT NULL,
  `response_time` int DEFAULT NULL,
  `error_count` int NOT NULL DEFAULT '0',
  `monitor_time` datetime NOT NULL,
  `is_deleted` tinyint NOT NULL DEFAULT '0',
  `remark` varchar(500) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_name_code` (`service_name`,`service_code`),
  KEY `idx_status_time` (`status`,`monitor_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='服务监控';

CREATE TABLE IF NOT EXISTS `monitor_interface` (
  `id` bigint NOT NULL,
  `interface_url` varchar(512) NOT NULL,
  `service_name` varchar(100) NOT NULL,
  `request_method` varchar(10) NOT NULL,
  `request_count` int NOT NULL DEFAULT '1',
  `success_count` int NOT NULL DEFAULT '0',
  `error_count` int NOT NULL DEFAULT '0',
  `avg_response_time` int DEFAULT NULL,
  `max_response_time` int DEFAULT NULL,
  `min_response_time` int DEFAULT NULL,
  `monitor_time` datetime NOT NULL,
  `is_deleted` tinyint NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `idx_url_method` (`interface_url`(255),`request_method`),
  KEY `idx_service_time` (`service_name`,`monitor_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='接口监控';

-- ========== 初始数据 ==========
INSERT INTO `sys_role` (`id`,`role_name`,`role_code`,`description`,`is_deleted`,`create_time`,`update_time`)
VALUES (1,'超级管理员','ROLE_SUPER_ADMIN','系统最高权限',0,NOW(),NOW())
ON DUPLICATE KEY UPDATE `role_name`=VALUES(`role_name`);

INSERT INTO `sys_role` (`id`,`role_name`,`role_code`,`description`,`is_deleted`,`create_time`,`update_time`)
VALUES (2,'在校学生','ROLE_STUDENT','默认注册角色',0,NOW(),NOW())
ON DUPLICATE KEY UPDATE `role_name`=VALUES(`role_name`);

INSERT INTO `sys_user` (`id`,`username`,`password`,`real_name`,`gender`,`role_id`,`status`,`is_deleted`,`create_time`,`update_time`)
VALUES (1900000000000000001,'admin','$2b$12$PDHcOtpEJ/lUVxGZh/fhC.cDHlBt6QC7X081Inu2.AaCGIv2nChim','系统管理员',1,1,1,0,NOW(),NOW())
ON DUPLICATE KEY UPDATE `username`=VALUES(`username`);
