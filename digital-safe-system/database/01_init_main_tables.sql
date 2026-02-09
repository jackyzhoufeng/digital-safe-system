-- ============================================
-- 电子保险箱系统 - 主系统数据表初始化脚本
-- 创建时间: 2026-02-06
-- 版本: v1.0
-- ============================================

-- 创建数据库
CREATE DATABASE IF NOT EXISTS digital_safe DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE digital_safe;

-- ============================================
-- 1. 用户表 (t_user)
-- ============================================
CREATE TABLE IF NOT EXISTS t_user (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    uuid VARCHAR(64) NOT NULL COMMENT '用户UUID',
    mobile VARCHAR(20) DEFAULT NULL COMMENT '手机号',
    email VARCHAR(100) DEFAULT NULL COMMENT '邮箱',
    password_hash VARCHAR(255) NOT NULL COMMENT '密码哈希',
    salt VARCHAR(64) NOT NULL COMMENT '密码盐值',
    nickname VARCHAR(50) DEFAULT NULL COMMENT '昵称',
    avatar_url VARCHAR(255) DEFAULT NULL COMMENT '头像URL',
    real_name VARCHAR(50) DEFAULT NULL COMMENT '真实姓名',
    id_card_no VARCHAR(18) DEFAULT NULL COMMENT '身份证号(加密)',
    membership_level_code VARCHAR(20) NOT NULL DEFAULT 'free' COMMENT '会员等级代码',
    membership_expires_at DATETIME DEFAULT NULL COMMENT '会员到期时间',
    two_factor_enabled TINYINT(1) NOT NULL DEFAULT 0 COMMENT '是否启用双因素认证',
    two_factor_secret VARCHAR(255) DEFAULT NULL COMMENT '双因素认证密钥(加密)',
    status TINYINT(1) NOT NULL DEFAULT 1 COMMENT '状态: 0-禁用 1-正常 2-锁定',
    last_login_at DATETIME DEFAULT NULL COMMENT '最后登录时间',
    last_login_ip VARCHAR(50) DEFAULT NULL COMMENT '最后登录IP',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted_at DATETIME DEFAULT NULL COMMENT '删除时间(软删除)',
    PRIMARY KEY (id),
    UNIQUE KEY uk_uuid (uuid),
    UNIQUE KEY uk_mobile (mobile),
    UNIQUE KEY uk_email (email),
    KEY idx_membership_level (membership_level_code),
    KEY idx_status (status),
    KEY idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户表';

-- ============================================
-- 2. 账户信息表 (t_account)
-- ============================================
CREATE TABLE IF NOT EXISTS t_account (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    uuid VARCHAR(64) NOT NULL COMMENT '账户UUID',
    user_id BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
    account_type VARCHAR(20) NOT NULL COMMENT '账户类型: bank-银行 stock-证券 crypto-数字货币 insurance-保险 other-其他',
    platform_name VARCHAR(100) NOT NULL COMMENT '平台名称',
    account_name VARCHAR(100) NOT NULL COMMENT '账户名称',
    account_number VARCHAR(255) NOT NULL COMMENT '账户号码(加密)',
    login_url VARCHAR(255) DEFAULT NULL COMMENT '登录地址',
    username VARCHAR(255) DEFAULT NULL COMMENT '用户名(加密)',
    password VARCHAR(255) DEFAULT NULL COMMENT '密码(加密)',
    security_question TEXT DEFAULT NULL COMMENT '安全问题(加密JSON)',
    notes TEXT DEFAULT NULL COMMENT '备注信息(加密)',
    estimated_value DECIMAL(15,2) DEFAULT NULL COMMENT '预估价值',
    currency VARCHAR(10) DEFAULT 'CNY' COMMENT '货币单位',
    attachments JSON DEFAULT NULL COMMENT '附件列表(JSON数组)',
    tags JSON DEFAULT NULL COMMENT '标签(JSON数组)',
    is_important TINYINT(1) NOT NULL DEFAULT 0 COMMENT '是否重要',
    status TINYINT(1) NOT NULL DEFAULT 1 COMMENT '状态: 0-禁用 1-正常',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted_at DATETIME DEFAULT NULL COMMENT '删除时间(软删除)',
    PRIMARY KEY (id),
    UNIQUE KEY uk_uuid (uuid),
    KEY idx_user_id (user_id),
    KEY idx_account_type (account_type),
    KEY idx_status (status),
    KEY idx_created_at (created_at),
    CONSTRAINT fk_account_user FOREIGN KEY (user_id) REFERENCES t_user(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='账户信息表';

-- ============================================
-- 3. 受益人表 (t_beneficiary)
-- ============================================
CREATE TABLE IF NOT EXISTS t_beneficiary (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    uuid VARCHAR(64) NOT NULL COMMENT '受益人UUID',
    user_id BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
    name VARCHAR(50) NOT NULL COMMENT '受益人姓名',
    relationship VARCHAR(20) NOT NULL COMMENT '关系: spouse-配偶 child-子女 parent-父母 sibling-兄弟姐妹 friend-朋友 other-其他',
    mobile VARCHAR(20) DEFAULT NULL COMMENT '手机号',
    email VARCHAR(100) DEFAULT NULL COMMENT '邮箱',
    id_card_no VARCHAR(255) DEFAULT NULL COMMENT '身份证号(加密)',
    address VARCHAR(255) DEFAULT NULL COMMENT '地址',
    priority INT NOT NULL DEFAULT 1 COMMENT '优先级: 1-最高',
    verification_method VARCHAR(20) NOT NULL DEFAULT 'email' COMMENT '验证方式: email-邮箱 sms-短信 both-两者',
    verification_code_hash VARCHAR(255) DEFAULT NULL COMMENT '验证码哈希',
    is_verified TINYINT(1) NOT NULL DEFAULT 0 COMMENT '是否已验证',
    verified_at DATETIME DEFAULT NULL COMMENT '验证时间',
    notes TEXT DEFAULT NULL COMMENT '备注',
    status TINYINT(1) NOT NULL DEFAULT 1 COMMENT '状态: 0-禁用 1-正常',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted_at DATETIME DEFAULT NULL COMMENT '删除时间(软删除)',
    PRIMARY KEY (id),
    UNIQUE KEY uk_uuid (uuid),
    KEY idx_user_id (user_id),
    KEY idx_priority (priority),
    KEY idx_status (status),
    CONSTRAINT fk_beneficiary_user FOREIGN KEY (user_id) REFERENCES t_user(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='受益人表';

-- ============================================
-- 4. 账户-受益人关联表 (t_account_beneficiary)
-- ============================================
CREATE TABLE IF NOT EXISTS t_account_beneficiary (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    account_id BIGINT UNSIGNED NOT NULL COMMENT '账户ID',
    beneficiary_id BIGINT UNSIGNED NOT NULL COMMENT '受益人ID',
    share_percentage DECIMAL(5,2) NOT NULL DEFAULT 100.00 COMMENT '分配比例(%)',
    notes TEXT DEFAULT NULL COMMENT '备注',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_account_beneficiary (account_id, beneficiary_id),
    KEY idx_beneficiary_id (beneficiary_id),
    CONSTRAINT fk_ab_account FOREIGN KEY (account_id) REFERENCES t_account(id) ON DELETE CASCADE,
    CONSTRAINT fk_ab_beneficiary FOREIGN KEY (beneficiary_id) REFERENCES t_beneficiary(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='账户-受益人关联表';

-- ============================================
-- 5. 提醒配置表 (t_reminder_config)
-- ============================================
CREATE TABLE IF NOT EXISTS t_reminder_config (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    user_id BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
    reminder_type VARCHAR(20) NOT NULL COMMENT '提醒类型: activity-活动检测 custom-自定义',
    frequency VARCHAR(20) NOT NULL COMMENT '频率: daily-每日 weekly-每周 monthly-每月 quarterly-每季度 custom-自定义',
    custom_cron VARCHAR(50) DEFAULT NULL COMMENT '自定义Cron表达式',
    notification_methods JSON NOT NULL COMMENT '通知方式(JSON数组): email, sms, push',
    is_enabled TINYINT(1) NOT NULL DEFAULT 1 COMMENT '是否启用',
    next_trigger_at DATETIME DEFAULT NULL COMMENT '下次触发时间',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    KEY idx_user_id (user_id),
    KEY idx_next_trigger (next_trigger_at),
    CONSTRAINT fk_reminder_user FOREIGN KEY (user_id) REFERENCES t_user(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='提醒配置表';
