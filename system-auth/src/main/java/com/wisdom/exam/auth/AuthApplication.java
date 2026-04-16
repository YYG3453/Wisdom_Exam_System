package com.wisdom.exam.auth;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.cloud.openfeign.EnableFeignClients;

/**
 * 认证授权服务启动类。
 *
 * @author Wisdom Exam Platform
 */
@SpringBootApplication(scanBasePackages = "com.wisdom.exam")
@EnableFeignClients(basePackages = "com.wisdom.exam.auth.client")
public class AuthApplication {

    public static void main(String[] args) {
        SpringApplication.run(AuthApplication.class, args);
    }
}
