-- ============================================
-- 电子保险箱系统 - 主系统数据表初始化脚本 (第2部分)
-- 创建时间: 2026-02-06
-- 版本: v1.0
-- ============================================

USE digital_safe;

-- ============================================
-- 6. 提醒记录表 (t_reminder_log)
-- ============================================
CREATE TABLE IF NOT EXISTS t_reminder_log (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    user_id BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
    reminder_config_id BIGINT UNSIGNED DEFAULT NULL COMMENT '提醒配置ID',
    reminder_type VARCHAR(20) NOT NULL COMMENT '提醒类型',
    title VARCHAR(200) NOT NULL COMMENT '提醒标题',
    content TEXT NOT NULL COMMENT '提醒内容',
    notification_method VARCHAR(20) NOT NULL COMMENT '通知方式: email, sms, push',
    recipient VARCHAR(100) NOT NULL COMMENT '接收人',
    status TINYINT(1) NOT NULL DEFAULT 0 COMMENT '状态: 0-待发送 1-已发送 2-发送失败',
    sent_at DATETIME DEFAULT NULL COMMENT '发送时间',
    error_message TEXT DEFAULT NULL COMMENT '错误信息',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (id),
    KEY idx_user_id (user_id),
    KEY idx_status (status),
    KEY idx_created_at (created_at),
    CONSTRAINT fk_reminder_log_user FOREIGN KEY (user_id) REFERENCES t_user(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='提醒记录表';

-- ============================================
-- 7. 用户活动监测表 (t_user_activity)
-- ============================================
CREATE TABLE IF NOT EXISTS t_user_activity (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    user_id BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
    activity_type VARCHAR(50) NOT NULL COMMENT '活动类型: login-登录 account_view-查看账户 account_edit-编辑账户 etc',
    activity_detail JSON DEFAULT NULL COMMENT '活动详情(JSON)',
    ip_address VARCHAR(50) DEFAULT NULL COMMENT 'IP地址',
    user_agent TEXT DEFAULT NULL COMMENT '用户代理',
    device_info JSON DEFAULT NULL COMMENT '设备信息(JSON)',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (id),
    KEY idx_user_id (user_id),
    KEY idx_activity_type (activity_type),
    KEY idx_created_at (created_at),
    CONSTRAINT fk_activity_user FOREIGN KEY (user_id) REFERENCES t_user(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户活动监测表';

-- ============================================
-- 8. 继承触发记录表 (t_inheritance_trigger)
-- ============================================
CREATE TABLE IF NOT EXISTS t_inheritance_trigger (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    user_id BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
    trigger_type VARCHAR(20) NOT NULL COMMENT '触发类型: inactivity-不活跃 manual-手动 death_certificate-死亡证明',
    trigger_reason TEXT DEFAULT NULL COMMENT '触发原因',
    inactive_days INT DEFAULT NULL COMMENT '不活跃天数',
    status TINYINT(1) NOT NULL DEFAULT 0 COMMENT '状态: 0-待处理 1-处理中 2-已完成 3-已取消',
    triggered_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '触发时间',
    processed_at DATETIME DEFAULT NULL COMMENT '处理时间',
    completed_at DATETIME DEFAULT NULL COMMENT '完成时间',
    notes TEXT DEFAULT NULL COMMENT '备注',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    KEY idx_user_id (user_id),
    KEY idx_status (status),
    KEY idx_triggered_at (triggered_at),
    CONSTRAINT fk_inheritance_user FOREIGN KEY (user_id) REFERENCES t_user(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='继承触发记录表';

-- ============================================
-- 9. 继承通知记录表 (t_inheritance_notification)
-- ============================================
CREATE TABLE IF NOT EXISTS t_inheritance_notification (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    inheritance_trigger_id BIGINT UNSIGNED NOT NULL COMMENT '继承触发记录ID',
    beneficiary_id BIGINT UNSIGNED NOT NULL COMMENT '受益人ID',
    notification_type VARCHAR(20) NOT NULL COMMENT '通知类型: initial-初次通知 reminder-提醒 final-最终通知',
    notification_method VARCHAR(20) NOT NULL COMMENT '通知方式: email, sms',
    recipient VARCHAR(100) NOT NULL COMMENT '接收人',
    verification_code VARCHAR(10) DEFAULT NULL COMMENT '验证码',
    verification_code_expires_at DATETIME DEFAULT NULL COMMENT '验证码过期时间',
    is_verified TINYINT(1) NOT NULL DEFAULT 0 COMMENT '是否已验证',
    verified_at DATETIME DEFAULT NULL COMMENT '验证时间',
    status TINYINT(1) NOT NULL DEFAULT 0 COMMENT '状态: 0-待发送 1-已发送 2-已验证 3-已过期',
    sent_at DATETIME DEFAULT NULL COMMENT '发送时间',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    KEY idx_trigger_id (inheritance_trigger_id),
    KEY idx_beneficiary_id (beneficiary_id),
    KEY idx_status (status),
    CONSTRAINT fk_notification_trigger FOREIGN KEY (inheritance_trigger_id) REFERENCES t_inheritance_trigger(id) ON DELETE CASCADE,
    CONSTRAINT fk_notification_beneficiary FOREIGN KEY (beneficiary_id) REFERENCES t_beneficiary(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='继承通知记录表';

-- ============================================
-- 10. 账户访问记录表 (t_account_access_log)
-- ============================================
CREATE TABLE IF NOT EXISTS t_account_access_log (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    account_id BIGINT UNSIGNED NOT NULL COMMENT '账户ID',
    user_id BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
    access_type VARCHAR(20) NOT NULL COMMENT '访问类型: view-查看 edit-编辑 delete-删除 export-导出',
    ip_address VARCHAR(50) DEFAULT NULL COMMENT 'IP地址',
    user_agent TEXT DEFAULT NULL COMMENT '用户代理',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (id),
    KEY idx_account_id (account_id),
    KEY idx_user_id (user_id),
    KEY idx_created_at (created_at),
    CONSTRAINT fk_access_account FOREIGN KEY (account_id) REFERENCES t_account(id) ON DELETE CASCADE,
    CONSTRAINT fk_access_user FOREIGN KEY (user_id) REFERENCES t_user(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='账户访问记录表';

-- ============================================
-- 11. 数据变更历史表 (t_data_change_history)
-- ============================================
CREATE TABLE IF NOT EXISTS t_data_change_history (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    user_id BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
    entity_type VARCHAR(50) NOT NULL COMMENT '实体类型: account, beneficiary, user',
    entity_id BIGINT UNSIGNED NOT NULL COMMENT '实体ID',
    action VARCHAR(20) NOT NULL COMMENT '操作: create-创建 update-更新 delete-删除',
    old_value JSON DEFAULT NULL COMMENT '旧值(JSON)',
    new_value JSON DEFAULT NULL COMMENT '新值(JSON)',
    changed_fields JSON DEFAULT NULL COMMENT '变更字段列表(JSON数组)',
    ip_address VARCHAR(50) DEFAULT NULL COMMENT 'IP地址',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (id),
    KEY idx_user_id (user_id),
    KEY idx_entity (entity_type, entity_id),
    KEY idx_created_at (created_at),
    CONSTRAINT fk_history_user FOREIGN KEY (user_id) REFERENCES t_user(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='数据变更历史表';
