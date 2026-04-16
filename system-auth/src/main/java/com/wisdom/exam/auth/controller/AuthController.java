package com.wisdom.exam.auth.controller;

import com.wisdom.exam.common.api.ApiResult;
import com.wisdom.exam.common.dto.auth.LoginRequest;
import com.wisdom.exam.common.dto.auth.LoginResponse;
import com.wisdom.exam.common.dto.auth.RefreshTokenRequest;
import com.wisdom.exam.common.dto.auth.RegisterRequest;
import com.wisdom.exam.auth.service.AuthService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;

/**
 * 认证接口（网关 /api/auth/** → StripPrefix 后为 /login、/register、/refresh）。
 *
 * @author Wisdom Exam Platform
 */
@RestController
@RequiredArgsConstructor
public class AuthController {

    private final AuthService authService;

    @PostMapping("/login")
    public ApiResult<LoginResponse> login(@Valid @RequestBody LoginRequest request) {
        return ApiResult.ok(authService.login(request));
    }

    @PostMapping("/register")
    public ApiResult<LoginResponse> register(@Valid @RequestBody RegisterRequest request) {
        return ApiResult.ok(authService.register(request));
    }

    @PostMapping("/refresh")
    public ApiResult<LoginResponse> refresh(@Valid @RequestBody RefreshTokenRequest body) {
        return ApiResult.ok(authService.refresh(body.getRefreshToken()));
    }
}
