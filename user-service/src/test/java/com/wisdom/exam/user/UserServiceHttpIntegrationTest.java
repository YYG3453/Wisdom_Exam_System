package com.wisdom.exam.user;

import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.wisdom.exam.common.api.ApiResult;
import com.wisdom.exam.common.dto.auth.LoginRequest;
import com.wisdom.exam.common.dto.auth.RegisterRequest;
import com.wisdom.exam.common.dto.auth.UserBrief;
import com.wisdom.exam.common.security.JwtTokenProvider;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.jdbc.Sql;
import org.springframework.test.web.servlet.MockMvc;

import java.util.HashMap;
import java.util.Map;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/**
 * 登录、注册、演示错误码、受保护接口的 HTTP 层集成测试（H2 内存库）。
 *
 * @author Wisdom Exam Platform
 */
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Sql(scripts = {"/schema-test.sql", "/data-test.sql"}, executionPhase = Sql.ExecutionPhase.BEFORE_TEST_METHOD)
class UserServiceHttpIntegrationTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @Autowired
    private JwtTokenProvider jwtTokenProvider;

    @Test
    @DisplayName("登录成功 -> HTTP 200 + code 200")
    void loginOk() throws Exception {
        LoginRequest req = new LoginRequest();
        req.setUsername("admin");
        req.setPassword("admin123");
        mockMvc.perform(post("/v1/internal/validate-login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(req)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(200))
                .andExpect(jsonPath("$.data.username").value("admin"));
    }

    @Test
    @DisplayName("密码错误 -> HTTP 401 + code 401")
    void loginWrongPassword() throws Exception {
        LoginRequest req = new LoginRequest();
        req.setUsername("admin");
        req.setPassword("wrong");
        mockMvc.perform(post("/v1/internal/validate-login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(req)))
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.code").value(401));
    }

    @Test
    @DisplayName("注册成功 -> HTTP 200")
    void registerOk() throws Exception {
        RegisterRequest r = new RegisterRequest();
        r.setUsername("stu001");
        r.setPassword("secret12");
        r.setRealName("测试学生");
        mockMvc.perform(post("/v1/public/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(r)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(200))
                .andExpect(jsonPath("$.data.roleCode").value("ROLE_STUDENT"));
    }

    @Test
    @DisplayName("重复注册 -> HTTP 409")
    void registerConflict() throws Exception {
        RegisterRequest r = new RegisterRequest();
        r.setUsername("dup001");
        r.setPassword("secret12");
        mockMvc.perform(post("/v1/public/register")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(r)));
        mockMvc.perform(post("/v1/public/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(r)))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value(409));
    }

    @Test
    @DisplayName("参数校验失败 -> HTTP 400")
    void registerValidation400() throws Exception {
        RegisterRequest r = new RegisterRequest();
        r.setUsername("ab");
        r.setPassword("short");
        mockMvc.perform(post("/v1/public/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(r)))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.code").value(400));
    }

    @Test
    @DisplayName("演示业务码 402 / 403 / 502 / 503")
    void demoBusinessHttpStatuses() throws Exception {
        mockMvc.perform(get("/v1/demo/business/402"))
                .andExpect(status().isPaymentRequired())
                .andExpect(jsonPath("$.code").value(402));
        mockMvc.perform(get("/v1/demo/business/403"))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.code").value(403));
        mockMvc.perform(get("/v1/demo/business/502"))
                .andExpect(status().isBadGateway())
                .andExpect(jsonPath("$.code").value(502));
        mockMvc.perform(get("/v1/demo/business/503"))
                .andExpect(status().isServiceUnavailable())
                .andExpect(jsonPath("$.code").value(503));
    }

    @Test
    @DisplayName("未捕获异常 -> HTTP 500")
    void demoServerError500() throws Exception {
        mockMvc.perform(get("/v1/demo/server-error"))
                .andExpect(status().isInternalServerError())
                .andExpect(jsonPath("$.code").value(500));
    }

    @Test
    @DisplayName("受保护接口无 Token -> HTTP 401")
    void secureWithoutToken401() throws Exception {
        mockMvc.perform(get("/v1/secure/me"))
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.code").value(401));
    }

    @Test
    @DisplayName("受保护接口学生访问管理员接口 -> HTTP 403")
    void secureAdminForbidden403() throws Exception {
        RegisterRequest r = new RegisterRequest();
        r.setUsername("stu403");
        r.setPassword("secret12");
        String body = mockMvc.perform(post("/v1/public/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(r)))
                .andExpect(status().isOk())
                .andReturn().getResponse().getContentAsString();
        ApiResult<UserBrief> reg = objectMapper.readValue(body, new TypeReference<ApiResult<UserBrief>>() {
        });
        String token = buildAccessToken(reg.getData().getId(), reg.getData().getUsername(), reg.getData().getRoleCode());
        mockMvc.perform(get("/v1/secure/admin/ping")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.code").value(403));
    }

    @Test
    @DisplayName("受保护 /me 带有效 Token -> HTTP 200 数据显示")
    void secureMeOk() throws Exception {
        String token = buildAccessToken(1900000000000000001L, "admin", "ROLE_SUPER_ADMIN");
        mockMvc.perform(get("/v1/secure/me")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.username").value("admin"));
    }

    private String buildAccessToken(long uid, String username, String role) {
        Map<String, Object> claims = new HashMap<>();
        claims.put("uid", uid);
        claims.put("sub", username);
        claims.put("role", role);
        claims.put("type", "access");
        return jwtTokenProvider.createToken(claims, 3600_000L);
    }
}
