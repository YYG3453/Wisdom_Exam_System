package com.wisdom.exam.user.controller;

import com.wisdom.exam.common.api.ApiResult;
import com.wisdom.exam.common.exception.BusinessException;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * 演示用错误码接口（联调 HTTP 状态与 JSON code）。
 *
 * @author Wisdom Exam Platform
 */
@RestController
@RequestMapping("/v1/demo")
public class DemoErrorController {

    @GetMapping("/business/{code}")
    public ApiResult<Void> business(@PathVariable int code) {
        throw new BusinessException(code, "演示业务异常，HTTP 与 code 对齐");
    }

    @GetMapping("/server-error")
    public ApiResult<Void> serverError() {
        throw new RuntimeException("演示未捕获运行时异常 -> HTTP 500");
    }
}
