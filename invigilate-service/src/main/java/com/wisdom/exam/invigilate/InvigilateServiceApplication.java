package com.wisdom.exam.invigilate;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication(scanBasePackages = "com.wisdom.exam")
public class InvigilateServiceApplication {
    public static void main(String[] args) {
        SpringApplication.run(InvigilateServiceApplication.class, args);
    }
}
