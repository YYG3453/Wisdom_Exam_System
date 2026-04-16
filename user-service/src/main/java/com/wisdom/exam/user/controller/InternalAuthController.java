package com.wisdom.exam.user.controller;

import com.wisdom.exam.common.api.ApiResult;
import com.wisdom.exam.common.dto.auth.LoginRequest;
import com.wisdom.exam.common.dto.auth.UserBrief;
import com.wisdom.exam.user.service.UserAuthService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * 对内认证接口（仅供 system-auth 等服务调用，不经公网路由暴露）。
 *
 * @author Wisdom Exam Platform
 */
@RestController
@RequestMapping("/v1/internal")
@RequiredArgsConstructor
public class InternalAuthController {

    private final UserAuthService userAuthService;

    /**
     * 校验用户名密码。
     */
    @PostMapping("/validate-login")
    public ApiResult<UserBrief> validateLogin(@Valid @RequestBody LoginRequest request) {
        return ApiResult.ok(userAuthService.validateLogin(request));
    }
}
