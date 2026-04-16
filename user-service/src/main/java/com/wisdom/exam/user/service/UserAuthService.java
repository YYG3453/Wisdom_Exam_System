package com.wisdom.exam.user.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.wisdom.exam.common.dto.auth.LoginRequest;
import com.wisdom.exam.common.dto.auth.UserBrief;
import com.wisdom.exam.common.exception.BusinessException;
import com.wisdom.exam.user.entity.SysRole;
import com.wisdom.exam.user.entity.SysUser;
import com.wisdom.exam.user.mapper.SysRoleMapper;
import com.wisdom.exam.user.mapper.SysUserMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.stereotype.Service;

/**
 * 用户认证相关业务（内部校验密码）。
 *
 * @author Wisdom Exam Platform
 */
@Service
@RequiredArgsConstructor
public class UserAuthService {

    private final SysUserMapper sysUserMapper;
    private final SysRoleMapper sysRoleMapper;
    private final BCryptPasswordEncoder passwordEncoder = new BCryptPasswordEncoder();

    /**
     * 校验用户名密码并返回用户摘要。
     */
    public UserBrief validateLogin(LoginRequest request) {
        SysUser user = sysUserMapper.selectOne(new LambdaQueryWrapper<SysUser>()
                .eq(SysUser::getUsername, request.getUsername()));
        if (user == null) {
            throw new BusinessException(401, "用户名或密码错误");
        }
        if (user.getStatus() != null && user.getStatus() == 0) {
            throw new BusinessException(403, "账号已禁用");
        }
        if (!passwordEncoder.matches(request.getPassword(), user.getPassword())) {
            throw new BusinessException(401, "用户名或密码错误");
        }
        SysRole role = user.getRoleId() == null ? null : sysRoleMapper.selectById(user.getRoleId());
        return UserBrief.builder()
                .id(user.getId())
                .username(user.getUsername())
                .realName(user.getRealName())
                .roleId(user.getRoleId())
                .roleCode(role != null ? role.getRoleCode() : null)
                .deptId(user.getDeptId())
                .classId(user.getClassId())
                .build();
    }
}
