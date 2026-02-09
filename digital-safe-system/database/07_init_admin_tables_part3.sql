-- ============================================
-- 电子保险箱系统 - 后台管理系统数据表初始化脚本 (第3部分)
-- 创建时间: 2026-02-06
-- 版本: v1.0
-- ============================================

USE digital_safe;

-- ============================================
-- 13. 数据统计表 (t_statistics)
-- ============================================
CREATE TABLE IF NOT EXISTS t_statistics (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    stat_date DATE NOT NULL COMMENT '统计日期',
    stat_type VARCHAR(50) NOT NULL COMMENT '统计类型: daily-日统计 monthly-月统计',
    total_users INT NOT NULL DEFAULT 0 COMMENT '总用户数',
    new_users INT NOT NULL DEFAULT 0 COMMENT '新增用户数',
    active_users INT NOT NULL DEFAULT 0 COMMENT '活跃用户数',
    paid_users INT NOT NULL DEFAULT 0 COMMENT '付费用户数',
    total_accounts INT NOT NULL DEFAULT 0 COMMENT '总账户数',
    new_accounts INT NOT NULL DEFAULT 0 COMMENT '新增账户数',
    total_orders INT NOT NULL DEFAULT 0 COMMENT '总订单数',
    paid_orders INT NOT NULL DEFAULT 0 COMMENT '已支付订单数',
    total_revenue DECIMAL(15,2) NOT NULL DEFAULT 0.00 COMMENT '总收入',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_stat_date_type (stat_date, stat_type),
    KEY idx_stat_date (stat_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='数据统计表';

-- ============================================
-- 14. 系统监控表 (t_system_monitor)
-- ============================================
CREATE TABLE IF NOT EXISTS t_system_monitor (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    service_name VARCHAR(100) NOT NULL COMMENT '服务名称',
    metric_type VARCHAR(50) NOT NULL COMMENT '指标类型: cpu, memory, disk, api_response_time',
    metric_value DECIMAL(10,2) NOT NULL COMMENT '指标值',
    threshold_value DECIMAL(10,2) DEFAULT NULL COMMENT '阈值',
    is_alert TINYINT(1) NOT NULL DEFAULT 0 COMMENT '是否告警',
    alert_message TEXT DEFAULT NULL COMMENT '告警信息',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (id),
    KEY idx_service_name (service_name),
    KEY idx_metric_type (metric_type),
    KEY idx_is_alert (is_alert),
    KEY idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='系统监控表';

-- ============================================
-- 15. 系统告警表 (t_system_alert)
-- ============================================
CREATE TABLE IF NOT EXISTS t_system_alert (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    alert_type VARCHAR(50) NOT NULL COMMENT '告警类型: system-系统 security-安全 business-业务',
    alert_level TINYINT(1) NOT NULL COMMENT '告警级别: 1-严重 2-警告 3-提示',
    alert_title VARCHAR(200) NOT NULL COMMENT '告警标题',
    alert_content TEXT NOT NULL COMMENT '告警内容',
    alert_source VARCHAR(100) DEFAULT NULL COMMENT '告警来源',
    status TINYINT(1) NOT NULL DEFAULT 0 COMMENT '状态: 0-未处理 1-处理中 2-已处理 3-已忽略',
    handled_by BIGINT UNSIGNED DEFAULT NULL COMMENT '处理人ID',
    handled_at DATETIME DEFAULT NULL COMMENT '处理时间',
    handle_notes TEXT DEFAULT NULL COMMENT '处理备注',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    KEY idx_alert_type (alert_type),
    KEY idx_alert_level (alert_level),
    KEY idx_status (status),
    KEY idx_created_at (created_at),
    CONSTRAINT fk_alert_admin FOREIGN KEY (handled_by) REFERENCES t_admin(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='系统告警表';

-- ============================================
-- 16. 数据备份记录表 (t_backup_record)
-- ============================================
CREATE TABLE IF NOT EXISTS t_backup_record (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    backup_type VARCHAR(20) NOT NULL COMMENT '备份类型: full-全量 incremental-增量',
    backup_name VARCHAR(200) NOT NULL COMMENT '备份名称',
    backup_path VARCHAR(500) NOT NULL COMMENT '备份路径',
    backup_size BIGINT NOT NULL COMMENT '备份大小(字节)',
    database_name VARCHAR(100) NOT NULL COMMENT '数据库名称',
    status TINYINT(1) NOT NULL DEFAULT 0 COMMENT '状态: 0-进行中 1-成功 2-失败',
    started_at DATETIME NOT NULL COMMENT '开始时间',
    completed_at DATETIME DEFAULT NULL COMMENT '完成时间',
    error_message TEXT DEFAULT NULL COMMENT '错误信息',
    created_by BIGINT UNSIGNED DEFAULT NULL COMMENT '创建人ID',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (id),
    KEY idx_backup_type (backup_type),
    KEY idx_status (status),
    KEY idx_started_at (started_at),
    CONSTRAINT fk_backup_admin FOREIGN KEY (created_by) REFERENCES t_admin(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='数据备份记录表';

-- ============================================
-- 17. 营销活动表 (t_marketing_campaign)
-- ============================================
CREATE TABLE IF NOT EXISTS t_marketing_campaign (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    campaign_name VARCHAR(200) NOT NULL COMMENT '活动名称',
    campaign_type VARCHAR(50) NOT NULL COMMENT '活动类型: discount-折扣 gift-赠送 referral-推荐',
    description TEXT DEFAULT NULL COMMENT '活动描述',
    target_audience VARCHAR(20) NOT NULL DEFAULT 'all' COMMENT '目标受众: all-所有用户 new-新用户 old-老用户',
    start_time DATETIME NOT NULL COMMENT '开始时间',
    end_time DATETIME NOT NULL COMMENT '结束时间',
    budget DECIMAL(15,2) DEFAULT NULL COMMENT '预算',
    actual_cost DECIMAL(15,2) NOT NULL DEFAULT 0.00 COMMENT '实际花费',
    participant_count INT NOT NULL DEFAULT 0 COMMENT '参与人数',
    conversion_count INT NOT NULL DEFAULT 0 COMMENT '转化人数',
    status TINYINT(1) NOT NULL DEFAULT 0 COMMENT '状态: 0-未开始 1-进行中 2-已结束 3-已取消',
    created_by BIGINT UNSIGNED NOT NULL COMMENT '创建人ID',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    KEY idx_campaign_type (campaign_type),
    KEY idx_status (status),
    KEY idx_time_range (start_time, end_time),
    CONSTRAINT fk_campaign_admin FOREIGN KEY (created_by) REFERENCES t_admin(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='营销活动表';

-- ============================================
-- 18. 用户反馈表 (t_user_feedback)
-- ============================================
CREATE TABLE IF NOT EXISTS t_user_feedback (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    user_id BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
    feedback_type VARCHAR(50) NOT NULL COMMENT '反馈类型: bug-问题反馈 feature-功能建议 complaint-投诉 praise-表扬',
    title VARCHAR(200) NOT NULL COMMENT '标题',
    content TEXT NOT NULL COMMENT '内容',
    attachments JSON DEFAULT NULL COMMENT '附件列表(JSON数组)',
    contact_info VARCHAR(200) DEFAULT NULL COMMENT '联系方式',
    status TINYINT(1) NOT NULL DEFAULT 0 COMMENT '状态: 0-待处理 1-处理中 2-已处理 3-已关闭',
    handled_by BIGINT UNSIGNED DEFAULT NULL COMMENT '处理人ID',
    handle_notes TEXT DEFAULT NULL COMMENT '处理备注',
    handled_at DATETIME DEFAULT NULL COMMENT '处理时间',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    KEY idx_user_id (user_id),
    KEY idx_feedback_type (feedback_type),
    KEY idx_status (status),
    KEY idx_created_at (created_at),
    CONSTRAINT fk_feedback_user FOREIGN KEY (user_id) REFERENCES t_user(id) ON DELETE CASCADE,
    CONSTRAINT fk_feedback_admin FOREIGN KEY (handled_by) REFERENCES t_admin(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户反馈表';
