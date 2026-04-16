package com.wisdom.exam.common.security;

import lombok.Data;
import org.springframework.boot.context.properties.ConfigurationProperties;

/**
 * JWT 配置项，可由 Nacos / 本地 yml 覆盖。
 *
 * @author Wisdom Exam Platform
 */
@Data
@ConfigurationProperties(prefix = "exam.jwt")
public class JwtProperties {
    /** HS256 密钥（生产环境请使用足够长度随机串并通过密钥管理注入） */
    private String secret = "wisdom-exam-platform-jwt-secret-key-change-me-32bytes-min";
    /** 访问令牌过期毫秒，默认 2 小时 */
    private long accessTtlMillis = 2L * 60 * 60 * 1000;
    /** 刷新令牌过期毫秒，默认 7 天 */
    private long refreshTtlMillis = 7L * 24 * 60 * 60 * 1000;
}
