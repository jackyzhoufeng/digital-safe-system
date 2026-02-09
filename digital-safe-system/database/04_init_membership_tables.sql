-- ============================================
-- 电子保险箱系统 - 会员系统数据表初始化脚本
-- 创建时间: 2026-02-06
-- 版本: v1.0
-- ============================================

USE digital_safe;

-- ============================================
-- 1. 会员等级表 (t_membership_level)
-- ============================================
CREATE TABLE IF NOT EXISTS t_membership_level (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    level_code VARCHAR(20) NOT NULL COMMENT '等级代码: free, basic, premium, lifetime',
    level_name VARCHAR(50) NOT NULL COMMENT '等级名称',
    level_order INT NOT NULL COMMENT '等级顺序(数字越大等级越高)',
    price DECIMAL(10,2) NOT NULL DEFAULT 0.00 COMMENT '价格(元)',
    duration_days INT DEFAULT NULL COMMENT '有效期天数(NULL表示永久)',
    privileges JSON NOT NULL COMMENT '权益配置(JSON)',
    description TEXT DEFAULT NULL COMMENT '等级描述',
    is_active TINYINT(1) NOT NULL DEFAULT 1 COMMENT '是否启用',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_level_code (level_code),
    KEY idx_level_order (level_order)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='会员等级表';

-- ============================================
-- 2. 用户会员信息表 (t_user_membership)
-- ============================================
CREATE TABLE IF NOT EXISTS t_user_membership (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    user_id BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
    level_id BIGINT UNSIGNED NOT NULL COMMENT '会员等级ID',
    level_code VARCHAR(20) NOT NULL COMMENT '等级代码',
    started_at DATETIME NOT NULL COMMENT '开始时间',
    expires_at DATETIME DEFAULT NULL COMMENT '到期时间(NULL表示永久)',
    auto_renew TINYINT(1) NOT NULL DEFAULT 0 COMMENT '是否自���续费',
    auto_renew_payment_method VARCHAR(20) DEFAULT NULL COMMENT '自动续费支付方式',
    status TINYINT(1) NOT NULL DEFAULT 1 COMMENT '状态: 0-已过期 1-正常 2-宽限期 3-已取消',
    grace_period_days INT DEFAULT 7 COMMENT '宽限期天数',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    KEY idx_user_id (user_id),
    KEY idx_level_id (level_id),
    KEY idx_expires_at (expires_at),
    KEY idx_status (status),
    CONSTRAINT fk_user_membership_user FOREIGN KEY (user_id) REFERENCES t_user(id) ON DELETE CASCADE,
    CONSTRAINT fk_user_membership_level FOREIGN KEY (level_id) REFERENCES t_membership_level(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户会员信息表';

-- ============================================
-- 3. 会员订单表 (t_membership_order)
-- ============================================
CREATE TABLE IF NOT EXISTS t_membership_order (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    order_no VARCHAR(64) NOT NULL COMMENT '订单号',
    user_id BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
    from_level_code VARCHAR(20) DEFAULT NULL COMMENT '原等级代码',
    to_level_code VARCHAR(20) NOT NULL COMMENT '目标等级代码',
    order_type VARCHAR(20) NOT NULL COMMENT '订单类型: new-新购 renew-续费 upgrade-升级',
    original_amount DECIMAL(10,2) NOT NULL COMMENT '原价',
    discount_amount DECIMAL(10,2) NOT NULL DEFAULT 0.00 COMMENT '优惠金额',
    final_amount DECIMAL(10,2) NOT NULL COMMENT '实付金额',
    coupon_code VARCHAR(50) DEFAULT NULL COMMENT '优惠券代码',
    payment_method VARCHAR(20) DEFAULT NULL COMMENT '支付方式: wechat, alipay, unionpay',
    status TINYINT(1) NOT NULL DEFAULT 0 COMMENT '状态: 0-待支付 1-已支付 2-已取消 3-已退款',
    paid_at DATETIME DEFAULT NULL COMMENT '支付时间',
    cancelled_at DATETIME DEFAULT NULL COMMENT '取消时间',
    refunded_at DATETIME DEFAULT NULL COMMENT '退款时间',
    notes TEXT DEFAULT NULL COMMENT '备注',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_order_no (order_no),
    KEY idx_user_id (user_id),
    KEY idx_status (status),
    KEY idx_created_at (created_at),
    CONSTRAINT fk_membership_order_user FOREIGN KEY (user_id) REFERENCES t_user(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='会员订单表';

-- ============================================
-- 4. 支付记录表 (t_payment_record)
-- ============================================
CREATE TABLE IF NOT EXISTS t_payment_record (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    payment_no VARCHAR(64) NOT NULL COMMENT '支付流水号',
    order_id BIGINT UNSIGNED NOT NULL COMMENT '订单ID',
    user_id BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
    payment_method VARCHAR(20) NOT NULL COMMENT '支付方式: wechat, alipay, unionpay',
    amount DECIMAL(10,2) NOT NULL COMMENT '支付金额',
    currency VARCHAR(10) NOT NULL DEFAULT 'CNY' COMMENT '货币类型',
    third_party_trade_no VARCHAR(100) DEFAULT NULL COMMENT '第三方交易号',
    third_party_response TEXT DEFAULT NULL COMMENT '第三方响应(JSON)',
    status TINYINT(1) NOT NULL DEFAULT 0 COMMENT '状态: 0-待支付 1-支付成功 2-支付失败 3-已退款',
    paid_at DATETIME DEFAULT NULL COMMENT '支付时间',
    callback_at DATETIME DEFAULT NULL COMMENT '回调时间',
    refund_amount DECIMAL(10,2) DEFAULT NULL COMMENT '退款金额',
    refunded_at DATETIME DEFAULT NULL COMMENT '退款时间',
    error_message TEXT DEFAULT NULL COMMENT '错误信息',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_payment_no (payment_no),
    KEY idx_order_id (order_id),
    KEY idx_user_id (user_id),
    KEY idx_third_party_trade_no (third_party_trade_no),
    KEY idx_status (status),
    CONSTRAINT fk_payment_order FOREIGN KEY (order_id) REFERENCES t_membership_order(id) ON DELETE CASCADE,
    CONSTRAINT fk_payment_user FOREIGN KEY (user_id) REFERENCES t_user(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='支付记录表';

-- ============================================
-- 5. 会员到期提醒表 (t_membership_expiry_reminder)
-- ============================================
CREATE TABLE IF NOT EXISTS t_membership_expiry_reminder (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    user_id BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
    membership_id BIGINT UNSIGNED NOT NULL COMMENT '会员信息ID',
    reminder_type VARCHAR(20) NOT NULL COMMENT '提醒类型: 30days, 15days, 7days, 3days, expired',
    reminder_days INT NOT NULL COMMENT '提前提醒天数',
    notification_methods JSON NOT NULL COMMENT '通知方式(JSON数组)',
    status TINYINT(1) NOT NULL DEFAULT 0 COMMENT '状态: 0-待发送 1-已发送 2-发送失败',
    sent_at DATETIME DEFAULT NULL COMMENT '发送时间',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (id),
    KEY idx_user_id (user_id),
    KEY idx_membership_id (membership_id),
    KEY idx_status (status),
    CONSTRAINT fk_expiry_reminder_user FOREIGN KEY (user_id) REFERENCES t_user(id) ON DELETE CASCADE,
    CONSTRAINT fk_expiry_reminder_membership FOREIGN KEY (membership_id) REFERENCES t_user_membership(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='会员到期提醒表';

-- ============================================
-- 6. API密钥表 (t_api_key)
-- ============================================
CREATE TABLE IF NOT EXISTS t_api_key (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    user_id BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
    api_key VARCHAR(64) NOT NULL COMMENT 'API密钥',
    api_secret VARCHAR(128) NOT NULL COMMENT 'API密钥(加密)',
    key_name VARCHAR(100) NOT NULL COMMENT '密钥名称',
    permissions JSON DEFAULT NULL COMMENT '权限列表(JSON数组)',
    daily_limit INT NOT NULL DEFAULT 1000 COMMENT '每日调用限制',
    daily_used INT NOT NULL DEFAULT 0 COMMENT '今���已使用次数',
    last_used_at DATETIME DEFAULT NULL COMMENT '最后使用时间',
    expires_at DATETIME DEFAULT NULL COMMENT '过期时间',
    is_active TINYINT(1) NOT NULL DEFAULT 1 COMMENT '是否启用',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_api_key (api_key),
    KEY idx_user_id (user_id),
    KEY idx_is_active (is_active),
    CONSTRAINT fk_api_key_user FOREIGN KEY (user_id) REFERENCES t_user(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='API密钥表';
