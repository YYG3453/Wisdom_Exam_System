package com.wisdom.exam.common.dto.auth;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * 登录后返回的用户摘要信息。
 *
 * @author Wisdom Exam Platform
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class UserBrief {

    private Long id;
    private String username;
    private String realName;
    private Long roleId;
    private String roleCode;
    private Long deptId;
    private Long classId;
}
