package com.wisdom.exam.common.api;

import lombok.Getter;

/**
 * 统一状态码定义。
 *
 * @author Wisdom Exam Platform
 */
@Getter
public enum ResultCode {
    /** 成功 */
    SUCCESS(200, "操作成功"),
    /** 通用失败 */
    FAILED(400, "操作失败"),
    /** 未认证 */
    UNAUTHORIZED(401, "未认证或登录已过期"),
    /**
     * 需额外授权 / 配额（HTTP 402 Payment Required，用于演示与扩展；业务上可映射「授权过期」等场景）。
     */
    PAYMENT_REQUIRED(402, "授权或配额不足"),
    /** 无权限 */
    FORBIDDEN(403, "无访问权限"),
    /** 资源不存在 */
    NOT_FOUND(404, "资源不存在"),
    /** 参数错误 */
    BAD_REQUEST(400, "请求参数错误"),
    /** 业务异常 */
    BUSINESS_ERROR(600, "业务异常"),
    /** 系统异常 */
    SYSTEM_ERROR(500, "系统异常");

    private final int code;
    private final String message;

    ResultCode(int code, String message) {
        this.code = code;
        this.message = message;
    }
}
