package com.wisdom.exam.user.web;

import com.wisdom.exam.common.exception.BusinessException;
import com.wisdom.exam.common.security.JwtTokenProvider;
import io.jsonwebtoken.Claims;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;
import org.springframework.web.servlet.HandlerInterceptor;

/**
 * 简易 JWT 拦截器：校验 Bearer Token 并写入请求属性。
 *
 * @author Wisdom Exam Platform
 */
@Component
@RequiredArgsConstructor
public class JwtAuthInterceptor implements HandlerInterceptor {

    private final JwtTokenProvider jwtTokenProvider;

    @Override
    public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) {
        String auth = request.getHeader("Authorization");
        if (auth == null || !auth.startsWith("Bearer ")) {
            throw new BusinessException(401, "未提供访问令牌");
        }
        String token = auth.substring(7).trim();
        try {
            Claims claims = jwtTokenProvider.parse(token);
            request.setAttribute("jwtUid", claims.get("uid", Long.class));
            request.setAttribute("jwtUsername", claims.getSubject());
            request.setAttribute("jwtRole", claims.get("role", String.class));
            return true;
        } catch (Exception ex) {
            throw new BusinessException(401, "访问令牌无效或已过期");
        }
    }
}
