package com.wisdom.exam.user.controller;

import com.wisdom.exam.common.api.ApiResult;
import com.wisdom.exam.common.exception.BusinessException;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

/**
 * 需携带 JWT 的受保护接口（用于联调 401 / 403）。
 *
 * @author Wisdom Exam Platform
 */
@RestController
@RequestMapping("/v1/secure")
public class SecureUserController {

    private static final String ROLE_SUPER = "ROLE_SUPER_ADMIN";

    @GetMapping("/me")
    public ApiResult<Map<String, Object>> me(HttpServletRequest request) {
        return ApiResult.ok(Map.of(
                "uid", request.getAttribute("jwtUid"),
                "username", request.getAttribute("jwtUsername"),
                "role", request.getAttribute("jwtRole")
        ));
    }

    /**
     * 仅超级管理员可访问，否则 403。
     */
    @GetMapping("/admin/ping")
    public ApiResult<String> adminPing(HttpServletRequest request) {
        String role = (String) request.getAttribute("jwtRole");
        if (!ROLE_SUPER.equals(role)) {
            throw new BusinessException(403, "需要超级管理员角色");
        }
        return ApiResult.ok("pong");
    }
}
