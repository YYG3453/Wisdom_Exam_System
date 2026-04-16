package com.wisdom.exam.auth.config;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.wisdom.exam.common.exception.BusinessException;
import feign.Response;
import feign.codec.ErrorDecoder;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import java.io.IOException;
import java.io.InputStream;

/**
 * 仅绑定到 {@link com.wisdom.exam.auth.client.UserInternalClient}：解析下游 JSON 错误体为 {@link BusinessException}。
 *
 * @author Wisdom Exam Platform
 */
@Configuration(proxyBeanMethods = false)
public class FeignClientConfig {

    @Bean
    public ErrorDecoder userServiceErrorDecoder(ObjectMapper objectMapper) {
        return new ErrorDecoder() {
            private final ErrorDecoder defaults = new ErrorDecoder.Default();

            @Override
            public Exception decode(String methodKey, Response response) {
                if (response.body() == null) {
                    return defaults.decode(methodKey, response);
                }
                try (InputStream in = response.body().asInputStream()) {
                    JsonNode root = objectMapper.readTree(in);
                    if (root.hasNonNull("code") && root.path("code").isInt()) {
                        int code = root.path("code").asInt();
                        String message = root.path("message").asText("请求失败");
                        if (code != 200) {
                            return new BusinessException(code, message);
                        }
                    }
                } catch (IOException ignored) {
                    // fall through
                }
                if (response.status() >= 400 && response.status() < 600) {
                    return new BusinessException(response.status(), "下游服务调用失败");
                }
                return defaults.decode(methodKey, response);
            }
        };
    }
}
