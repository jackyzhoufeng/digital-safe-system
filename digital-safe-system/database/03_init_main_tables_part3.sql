-- ============================================
-- 电子保险箱系统 - 主系统数据表初始化脚本 (第3部分)
-- 创建时间: 2026-02-06
-- 版本: v1.0
-- ============================================

USE digital_safe;

-- ============================================
-- 12. 系统配置表 (t_system_config)
-- ============================================
CREATE TABLE IF NOT EXISTS t_system_config (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    config_key VARCHAR(100) NOT NULL COMMENT '配置键',
    config_value TEXT NOT NULL COMMENT '配置值',
    config_type VARCHAR(20) NOT NULL DEFAULT 'string' COMMENT '配置类型: string, number, boolean, json',
    description VARCHAR(255) DEFAULT NULL COMMENT '配置描述',
    is_encrypted TINYINT(1) NOT NULL DEFAULT 0 COMMENT '是否加密',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_config_key (config_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='系统配置表';

-- ============================================
-- 13. 附件表 (t_attachment)
-- ============================================
CREATE TABLE IF NOT EXISTS t_attachment (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    uuid VARCHAR(64) NOT NULL COMMENT '附件UUID',
    user_id BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
    entity_type VARCHAR(50) NOT NULL COMMENT '关联实体类型: account',
    entity_id BIGINT UNSIGNED NOT NULL COMMENT '关联实体ID',
    file_name VARCHAR(255) NOT NULL COMMENT '文件名',
    file_size BIGINT NOT NULL COMMENT '文件大小(字节)',
    file_type VARCHAR(50) NOT NULL COMMENT '文件类型',
    storage_path VARCHAR(500) NOT NULL COMMENT '存储路径',
    storage_provider VARCHAR(20) NOT NULL DEFAULT 'oss' COMMENT '存储提供商: oss, s3',
    is_encrypted TINYINT(1) NOT NULL DEFAULT 1 COMMENT '是否加密',
    encryption_key_id VARCHAR(100) DEFAULT NULL COMMENT '加密密钥ID',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted_at DATETIME DEFAULT NULL COMMENT '删除时间(软删除)',
    PRIMARY KEY (id),
    UNIQUE KEY uk_uuid (uuid),
    KEY idx_user_id (user_id),
    KEY idx_entity (entity_type, entity_id),
    KEY idx_created_at (created_at),
    CONSTRAINT fk_attachment_user FOREIGN KEY (user_id) REFERENCES t_user(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='附件表';

-- ============================================
-- 14. 操作日志表 (t_operation_log)
-- ============================================
CREATE TABLE IF NOT EXISTS t_operation_log (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    user_id BIGINT UNSIGNED DEFAULT NULL COMMENT '用户ID',
    operation_type VARCHAR(50) NOT NULL COMMENT '操作类型',
    operation_module VARCHAR(50) NOT NULL COMMENT '操作模块',
    operation_desc VARCHAR(255) DEFAULT NULL COMMENT '操作描述',
    request_method VARCHAR(10) DEFAULT NULL COMMENT '请求方法',
    request_url VARCHAR(500) DEFAULT NULL COMMENT '请求URL',
    request_params TEXT DEFAULT NULL COMMENT '请求参数',
    response_status INT DEFAULT NULL COMMENT '响应状态码',
    response_time INT DEFAULT NULL COMMENT '响应时间(毫秒)',
    ip_address VARCHAR(50) DEFAULT NULL COMMENT 'IP地址',
    user_agent TEXT DEFAULT NULL COMMENT '用户代理',
    error_message TEXT DEFAULT NULL COMMENT '错误信息',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (id),
    KEY idx_user_id (user_id),
    KEY idx_operation_type (operation_type),
    KEY idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='操作日志表';

-- ============================================
-- 插入初始系统配置
-- ============================================
INSERT INTO t_system_config (config_key, config_value, config_type, description) VALUES
('system.name', '电子保险箱系统', 'string', '系统名称'),
('system.version', '1.0.0', 'string', '系统版本'),
('security.password_min_length', '8', 'number', '密码最小长度'),
('security.password_require_special', 'true', 'boolean', '密码是否需要特殊字符'),
('security.login_max_attempts', '5', 'number', '登录最大尝试次数'),
('security.login_lock_duration', '1800', 'number', '登录锁定时长(秒)'),
('activity.inactivity_threshold_days', '180', 'number', '不活跃阈值天数'),
('activity.inheritance_trigger_days', '365', 'number', '继承触发天数'),
('storage.max_file_size', '10485760', 'number', '最大文件大小(字节,10MB)'),
('storage.allowed_file_types', '["jpg","jpeg","png","pdf","doc","docx","xls","xlsx"]', 'json', '允许的文件类型');
