package com.wisdom.exam.common.exception;

import com.wisdom.exam.common.api.ResultCode;
import lombok.Getter;

import java.io.Serial;

/**
 * 业务异常，用于可预期的业务失败场景。
 *
 * @author Wisdom Exam Platform
 */
@Getter
public class BusinessException extends RuntimeException {

    @Serial
    private static final long serialVersionUID = 1L;

    private final int code;

    public BusinessException(String message) {
        super(message);
        this.code = ResultCode.BUSINESS_ERROR.getCode();
    }

    public BusinessException(ResultCode resultCode) {
        super(resultCode.getMessage());
        this.code = resultCode.getCode();
    }

    public BusinessException(int code, String message) {
        super(message);
        this.code = code;
    }
}
