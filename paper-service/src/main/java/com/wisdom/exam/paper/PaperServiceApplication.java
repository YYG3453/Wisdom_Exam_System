package com.wisdom.exam.paper;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication(scanBasePackages = "com.wisdom.exam")
public class PaperServiceApplication {
    public static void main(String[] args) {
        SpringApplication.run(PaperServiceApplication.class, args);
    }
}
