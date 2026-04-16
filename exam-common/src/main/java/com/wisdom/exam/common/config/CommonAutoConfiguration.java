package com.wisdom.exam.common.config;

import com.wisdom.exam.common.exception.GlobalExceptionHandler;
import com.wisdom.exam.common.security.JwtProperties;
import com.wisdom.exam.common.security.JwtTokenProvider;
import org.springframework.boot.autoconfigure.AutoConfiguration;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Import;

/**
 * 公共组件自动装配。
 *
 * @author Wisdom Exam Platform
 */
@AutoConfiguration
@EnableConfigurationProperties(JwtProperties.class)
@Import(GlobalExceptionHandler.class)
public class CommonAutoConfiguration {

    @Bean
    public JwtTokenProvider jwtTokenProvider(JwtProperties jwtProperties) {
        return new JwtTokenProvider(jwtProperties);
    }
}
