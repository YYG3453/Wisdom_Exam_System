package com.wisdom.exam.user;

import org.mybatis.spring.annotation.MapperScan;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * 用户与组织服务启动类。
 *
 * @author Wisdom Exam Platform
 */
@SpringBootApplication(scanBasePackages = "com.wisdom.exam")
@MapperScan("com.wisdom.exam.user.mapper")
public class UserServiceApplication {

    public static void main(String[] args) {
        SpringApplication.run(UserServiceApplication.class, args);
    }
}
