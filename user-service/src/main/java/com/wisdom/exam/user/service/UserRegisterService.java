package com.wisdom.exam.user.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.wisdom.exam.common.dto.auth.RegisterRequest;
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
 * 用户注册（默认角色：在校学生 ROLE_STUDENT）。
 *
 * @author Wisdom Exam Platform
 */
@Service
@RequiredArgsConstructor
public class UserRegisterService {

    /** 与初始化脚本 sys_role.id=2 对齐 */
    public static final long DEFAULT_STUDENT_ROLE_ID = 2L;

    private final SysUserMapper sysUserMapper;
    private final SysRoleMapper sysRoleMapper;
    private final BCryptPasswordEncoder passwordEncoder = new BCryptPasswordEncoder();

    /**
     * 注册新用户。
     */
    public UserBrief register(RegisterRequest request) {
        Long cnt = sysUserMapper.selectCount(new LambdaQueryWrapper<SysUser>()
                .eq(SysUser::getUsername, request.getUsername()));
        if (cnt != null && cnt > 0) {
            throw new BusinessException(409, "用户名已存在");
        }
        SysRole student = sysRoleMapper.selectById(DEFAULT_STUDENT_ROLE_ID);
        if (student == null) {
            throw new BusinessException(500, "系统未初始化学生角色，请联系管理员");
        }
        SysUser user = new SysUser();
        user.setUsername(request.getUsername());
        user.setPassword(passwordEncoder.encode(request.getPassword()));
        user.setRealName(request.getRealName() != null && !request.getRealName().isBlank()
                ? request.getRealName()
                : request.getUsername());
        user.setGender(0);
        user.setRoleId(DEFAULT_STUDENT_ROLE_ID);
        user.setStatus(1);
        sysUserMapper.insert(user);
        return UserBrief.builder()
                .id(user.getId())
                .username(user.getUsername())
                .realName(user.getRealName())
                .roleId(user.getRoleId())
                .roleCode(student.getRoleCode())
                .deptId(user.getDeptId())
                .classId(user.getClassId())
                .build();
    }
}
