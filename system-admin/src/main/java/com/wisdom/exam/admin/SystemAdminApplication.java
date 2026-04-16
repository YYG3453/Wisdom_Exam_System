package com.wisdom.exam.admin;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * 系统管理服务启动类。
 *
 * @author Wisdom Exam Platform
 */
@SpringBootApplication(scanBasePackages = "com.wisdom.exam")
public class SystemAdminApplication {

    public static void main(String[] args) {
        SpringApplication.run(SystemAdminApplication.class, args);
    }
}
