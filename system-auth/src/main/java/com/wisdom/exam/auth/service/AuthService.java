package com.wisdom.exam.auth.service;

import com.wisdom.exam.auth.client.UserInternalClient;
import com.wisdom.exam.common.api.ApiResult;
import com.wisdom.exam.common.api.ResultCode;
import com.wisdom.exam.common.dto.auth.LoginRequest;
import com.wisdom.exam.common.dto.auth.LoginResponse;
import com.wisdom.exam.common.dto.auth.RegisterRequest;
import com.wisdom.exam.common.dto.auth.UserBrief;
import com.wisdom.exam.common.exception.BusinessException;
import com.wisdom.exam.common.security.JwtProperties;
import com.wisdom.exam.common.security.JwtTokenProvider;
import io.jsonwebtoken.Claims;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.HashMap;
import java.util.Map;

/**
 * 认证业务：登录、注册、刷新令牌。
 *
 * @author Wisdom Exam Platform
 */
@Service
@RequiredArgsConstructor
public class AuthService {

    private final UserInternalClient userInternalClient;
    private final JwtTokenProvider jwtTokenProvider;
    private final JwtProperties jwtProperties;

    /**
     * 登录并颁发访问令牌与刷新令牌。
     */
    public LoginResponse login(LoginRequest request) {
        ApiResult<UserBrief> remote = userInternalClient.validateLogin(request);
        if (remote == null || remote.getCode() != ResultCode.SUCCESS.getCode() || remote.getData() == null) {
            int c = remote != null ? remote.getCode() : 500;
            throw new BusinessException(c, remote != null ? remote.getMessage() : "认证服务异常");
        }
        return buildLoginResponse(remote.getData());
    }

    /**
     * 注册用户并自动登录（颁发令牌）。
     */
    public LoginResponse register(RegisterRequest request) {
        ApiResult<UserBrief> reg = userInternalClient.register(request);
        if (reg == null || reg.getCode() != ResultCode.SUCCESS.getCode() || reg.getData() == null) {
            int c = reg != null ? reg.getCode() : 500;
            throw new BusinessException(c, reg != null ? reg.getMessage() : "注册失败");
        }
        return buildLoginResponse(reg.getData());
    }

    private LoginResponse buildLoginResponse(UserBrief user) {
        Map<String, Object> claims = new HashMap<>();
        claims.put("uid", user.getId());
        claims.put("sub", user.getUsername());
        claims.put("role", user.getRoleCode());
        claims.put("type", "access");
        String access = jwtTokenProvider.createToken(claims, jwtProperties.getAccessTtlMillis());
        Map<String, Object> refreshClaims = new HashMap<>();
        refreshClaims.put("uid", user.getId());
        refreshClaims.put("sub", user.getUsername());
        refreshClaims.put("role", user.getRoleCode());
        refreshClaims.put("type", "refresh");
        String refresh = jwtTokenProvider.createToken(refreshClaims, jwtProperties.getRefreshTtlMillis());
        return LoginResponse.builder()
                .accessToken(access)
                .refreshToken(refresh)
                .expiresIn(jwtProperties.getAccessTtlMillis())
                .user(user)
                .build();
    }

    /**
     * 使用刷新令牌换取新的访问令牌。
     */
    public LoginResponse refresh(String refreshToken) {
        Claims claims = jwtTokenProvider.parse(refreshToken);
        if (!"refresh".equals(claims.get("type"))) {
            throw new BusinessException(ResultCode.UNAUTHORIZED);
        }
        Long uid = claims.get("uid", Long.class);
        String username = claims.getSubject();
        Map<String, Object> accessClaims = new HashMap<>();
        accessClaims.put("uid", uid);
        accessClaims.put("sub", username);
        accessClaims.put("role", claims.get("role"));
        accessClaims.put("type", "access");
        String access = jwtTokenProvider.createToken(accessClaims, jwtProperties.getAccessTtlMillis());
        return LoginResponse.builder()
                .accessToken(access)
                .refreshToken(refreshToken)
                .expiresIn(jwtProperties.getAccessTtlMillis())
                .user(UserBrief.builder().id(uid).username(username).build())
                .build();
    }
}
