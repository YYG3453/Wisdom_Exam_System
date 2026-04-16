package com.wisdom.exam.examcore;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication(scanBasePackages = "com.wisdom.exam")
public class ExamCoreApplication {
    public static void main(String[] args) {
        SpringApplication.run(ExamCoreApplication.class, args);
    }
}
