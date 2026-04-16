package com.wisdom.exam.user.controller;

import com.wisdom.exam.common.api.ApiResult;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

/**
 * 用户服务对外健康检查与占位接口。
 *
 * @author Wisdom Exam Platform
 */
@RestController
@RequestMapping("/v1")
public class UserPortalController {

    @GetMapping("/health")
    public ApiResult<Map<String, String>> health() {
        return ApiResult.ok(Map.of("service", "user-service", "status", "UP"));
    }
}
