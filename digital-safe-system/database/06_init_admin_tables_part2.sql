-- ============================================
-- 电子保险箱系统 - 后台管理系统数据表初始化脚本 (第2部分)
-- 创建时间: 2026-02-06
-- 版本: v1.0
-- ============================================

USE digital_safe;

-- ============================================
-- 7. 工单表 (t_work_order)
-- ============================================
CREATE TABLE IF NOT EXISTS t_work_order (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    order_no VARCHAR(64) NOT NULL COMMENT '工单号',
    user_id BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
    category VARCHAR(50) NOT NULL COMMENT '工单类别: account-账户问题 payment-支付问题 technical-技术问题 other-其他',
    priority TINYINT(1) NOT NULL DEFAULT 2 COMMENT '优先级: 1-紧急 2-普通 3-低',
    title VARCHAR(200) NOT NULL COMMENT '标题',
    content TEXT NOT NULL COMMENT '内容',
    attachments JSON DEFAULT NULL COMMENT '附件列表(JSON数组)',
    status TINYINT(1) NOT NULL DEFAULT 0 COMMENT '状态: 0-待处理 1-处理中 2-已解决 3-已关闭',
    assigned_to BIGINT UNSIGNED DEFAULT NULL COMMENT '分配给(管理员ID)',
    resolved_at DATETIME DEFAULT NULL COMMENT '解决时间',
    closed_at DATETIME DEFAULT NULL COMMENT '关闭时间',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_order_no (order_no),
    KEY idx_user_id (user_id),
    KEY idx_status (status),
    KEY idx_assigned_to (assigned_to),
    KEY idx_created_at (created_at),
    CONSTRAINT fk_work_order_user FOREIGN KEY (user_id) REFERENCES t_user(id) ON DELETE CASCADE,
    CONSTRAINT fk_work_order_admin FOREIGN KEY (assigned_to) REFERENCES t_admin(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='工单表';

-- ============================================
-- 8. 工单回复表 (t_work_order_reply)
-- ============================================
CREATE TABLE IF NOT EXISTS t_work_order_reply (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    work_order_id BIGINT UNSIGNED NOT NULL COMMENT '工单ID',
    replier_type TINYINT(1) NOT NULL COMMENT '回复人类型: 1-用户 2-管理员',
    replier_id BIGINT UNSIGNED NOT NULL COMMENT '回复人ID',
    content TEXT NOT NULL COMMENT '回复内容',
    attachments JSON DEFAULT NULL COMMENT '附件列表(JSON数组)',
    is_internal TINYINT(1) NOT NULL DEFAULT 0 COMMENT '是否内部备注',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (id),
    KEY idx_work_order_id (work_order_id),
    KEY idx_created_at (created_at),
    CONSTRAINT fk_reply_work_order FOREIGN KEY (work_order_id) REFERENCES t_work_order(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='工单回复表';

-- ============================================
-- 9. 公告表 (t_announcement)
-- ============================================
CREATE TABLE IF NOT EXISTS t_announcement (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    title VARCHAR(200) NOT NULL COMMENT '标题',
    content TEXT NOT NULL COMMENT '内容',
    announcement_type VARCHAR(20) NOT NULL COMMENT '公告类型: system-系统公告 maintenance-维护通知 feature-功能更新',
    priority TINYINT(1) NOT NULL DEFAULT 2 COMMENT '优先级: 1-高 2-中 3-低',
    target_audience VARCHAR(20) NOT NULL DEFAULT 'all' COMMENT '目标受众: all-所有用户 free-免费用户 paid-付费用户',
    is_popup TINYINT(1) NOT NULL DEFAULT 0 COMMENT '是否弹窗显示',
    publish_at DATETIME DEFAULT NULL COMMENT '发布时间',
    expire_at DATETIME DEFAULT NULL COMMENT '过期时间',
    status TINYINT(1) NOT NULL DEFAULT 0 COMMENT '状态: 0-草稿 1-已发布 2-已过期',
    created_by BIGINT UNSIGNED NOT NULL COMMENT '创建人ID',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    KEY idx_status (status),
    KEY idx_publish_at (publish_at),
    KEY idx_created_by (created_by),
    CONSTRAINT fk_announcement_admin FOREIGN KEY (created_by) REFERENCES t_admin(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='公告表';

-- ============================================
-- 10. 优惠券表 (t_coupon)
-- ============================================
CREATE TABLE IF NOT EXISTS t_coupon (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    coupon_code VARCHAR(50) NOT NULL COMMENT '优惠券代码',
    coupon_name VARCHAR(100) NOT NULL COMMENT '优惠券名称',
    coupon_type TINYINT(1) NOT NULL COMMENT '类型: 1-满减 2-折扣 3-直减',
    discount_value DECIMAL(10,2) NOT NULL COMMENT '优惠值(满减/直减为金额,折扣为折扣率)',
    min_amount DECIMAL(10,2) DEFAULT NULL COMMENT '最低消费金额',
    applicable_levels JSON DEFAULT NULL COMMENT '适用会员等级(JSON数组)',
    total_quantity INT NOT NULL COMMENT '总数量',
    used_quantity INT NOT NULL DEFAULT 0 COMMENT '已使用数量',
    valid_from DATETIME NOT NULL COMMENT '有效期开始',
    valid_to DATETIME NOT NULL COMMENT '有效期结束',
    status TINYINT(1) NOT NULL DEFAULT 1 COMMENT '状态: 0-禁用 1-启��',
    created_by BIGINT UNSIGNED NOT NULL COMMENT '创建人ID',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_coupon_code (coupon_code),
    KEY idx_status (status),
    KEY idx_valid_period (valid_from, valid_to),
    CONSTRAINT fk_coupon_admin FOREIGN KEY (created_by) REFERENCES t_admin(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='优惠券表';

-- ============================================
-- 11. 用户优惠券表 (t_user_coupon)
-- ============================================
CREATE TABLE IF NOT EXISTS t_user_coupon (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    user_id BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
    coupon_id BIGINT UNSIGNED NOT NULL COMMENT '优惠券ID',
    coupon_code VARCHAR(50) NOT NULL COMMENT '优惠券代码',
    status TINYINT(1) NOT NULL DEFAULT 0 COMMENT '状态: 0-未使用 1-已使用 2-已过期',
    used_at DATETIME DEFAULT NULL COMMENT '使用时间',
    order_id BIGINT UNSIGNED DEFAULT NULL COMMENT '使用订单ID',
    received_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '领取时间',
    PRIMARY KEY (id),
    KEY idx_user_id (user_id),
    KEY idx_coupon_id (coupon_id),
    KEY idx_status (status),
    CONSTRAINT fk_user_coupon_user FOREIGN KEY (user_id) REFERENCES t_user(id) ON DELETE CASCADE,
    CONSTRAINT fk_user_coupon_coupon FOREIGN KEY (coupon_id) REFERENCES t_coupon(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户优惠券表';

-- ============================================
-- 12. 系统通知表 (t_system_notification)
-- ============================================
CREATE TABLE IF NOT EXISTS t_system_notification (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    user_id BIGINT UNSIGNED DEFAULT NULL COMMENT '用户ID(NULL表示全体用户)',
    notification_type VARCHAR(50) NOT NULL COMMENT '通知类型',
    title VARCHAR(200) NOT NULL COMMENT '标题',
    content TEXT NOT NULL COMMENT '内容',
    link_url VARCHAR(500) DEFAULT NULL COMMENT '链接地址',
    is_read TINYINT(1) NOT NULL DEFAULT 0 COMMENT '是否已读',
    read_at DATETIME DEFAULT NULL COMMENT '阅读时间',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (id),
    KEY idx_user_id (user_id),
    KEY idx_is_read (is_read),
    KEY idx_created_at (created_at),
    CONSTRAINT fk_notification_user FOREIGN KEY (user_id) REFERENCES t_user(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='系统通知表';
