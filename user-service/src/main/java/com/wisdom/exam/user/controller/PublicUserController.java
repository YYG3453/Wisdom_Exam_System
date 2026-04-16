package com.wisdom.exam.user.controller;

import com.wisdom.exam.common.api.ApiResult;
import com.wisdom.exam.common.dto.auth.RegisterRequest;
import com.wisdom.exam.common.dto.auth.UserBrief;
import com.wisdom.exam.user.service.UserRegisterService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * 公开用户接口（注册等），经网关 /api/user/v1/public/** 访问。
 *
 * @author Wisdom Exam Platform
 */
@RestController
@RequestMapping("/v1/public")
@RequiredArgsConstructor
public class PublicUserController {

    private final UserRegisterService userRegisterService;

    @PostMapping("/register")
    public ApiResult<UserBrief> register(@Valid @RequestBody RegisterRequest request) {
        return ApiResult.ok(userRegisterService.register(request));
    }
}
