package com.wisdom.exam.user.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.wisdom.exam.user.entity.SysUser;
import org.apache.ibatis.annotations.Mapper;

/**
 * 用户表 Mapper。
 *
 * @author Wisdom Exam Platform
 */
@Mapper
public interface SysUserMapper extends BaseMapper<SysUser> {
}
