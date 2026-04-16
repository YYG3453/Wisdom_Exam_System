package com.wisdom.exam.auth.client;

import com.wisdom.exam.common.api.ApiResult;
import com.wisdom.exam.common.dto.auth.LoginRequest;
import com.wisdom.exam.common.dto.auth.RegisterRequest;
import com.wisdom.exam.common.dto.auth.UserBrief;
import com.wisdom.exam.auth.config.FeignClientConfig;
import org.springframework.cloud.openfeign.FeignClient;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;

/**
 * 调用用户服务内部认证接口。
 *
 * @author Wisdom Exam Platform
 */
@FeignClient(name = "user-service", contextId = "userInternal", url = "${exam.services.user-base-url:}",
        configuration = FeignClientConfig.class)
public interface UserInternalClient {

    @PostMapping("/v1/internal/validate-login")
    ApiResult<UserBrief> validateLogin(@RequestBody LoginRequest request);

    @PostMapping("/v1/public/register")
    ApiResult<UserBrief> register(@RequestBody RegisterRequest request);
}
