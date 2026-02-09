-- ============================================
-- 电子保险箱系统 - 初始数据插入脚本
-- 创建时间: 2026-02-06
-- 版本: v1.0
-- ============================================

USE digital_safe;

-- ============================================
-- 1. 插入会��等级数据
-- ============================================
INSERT INTO t_membership_level (level_code, level_name, level_order, price, duration_days, privileges, description, is_active) VALUES
('free', '免费版', 1, 0.00, NULL, '{
  "max_accounts": 5,
  "max_beneficiaries": 1,
  "storage_mb": 100,
  "reminder_frequency": ["monthly"],
  "activity_threshold_range": [180, 180],
  "history_retention_days": 30,
  "data_export": false,
  "batch_import": false,
  "api_access": false,
  "api_daily_limit": 0
}', '基础功能体验版，适合初次使用的用户', 1),

('basic', '基础会员', 2, 99.00, 365, '{
  "max_accounts": 20,
  "max_beneficiaries": 2,
  "storage_mb": 1024,
  "reminder_frequency": ["weekly", "monthly", "quarterly"],
  "activity_threshold_range": [90, 365],
  "history_retention_days": 90,
  "data_export": true,
  "export_formats": ["pdf_watermark"],
  "export_monthly_limit": 5,
  "batch_import": true,
  "api_access": false
}', '适合个人用户，提供更多账户管理和提醒功能', 1),

('premium', '高级会员', 3, 299.00, 365, '{
  "max_accounts": 100,
  "max_beneficiaries": 3,
  "storage_mb": 10240,
  "reminder_frequency": ["custom"],
  "activity_threshold_range": [30, 730],
  "history_retention_days": 365,
  "data_export": true,
  "export_formats": ["pdf", "excel"],
  "export_monthly_limit": 20,
  "batch_import": true,
  "api_access": true,
  "api_daily_limit": 1000,
  "data_migration": true
}', '适合高净值用户，提供完整的资产管理功能', 1),

('lifetime', '终身会员', 4, 1999.00, NULL, '{
  "max_accounts": -1,
  "max_beneficiaries": 5,
  "storage_mb": 102400,
  "reminder_frequency": ["custom"],
  "activity_threshold_range": [7, 1095],
  "history_retention_days": -1,
  "data_export": true,
  "export_formats": ["pdf", "excel", "json"],
  "export_monthly_limit": -1,
  "batch_import": true,
  "api_access": true,
  "api_daily_limit": 10000,
  "data_migration": true,
  "data_recovery": true
}', '一次购买，终身使用，享受所有高级功能', 1);

-- ============================================
-- 2. 插入管理员角色数据
-- ============================================
INSERT INTO t_admin_role (role_code, role_name, description, is_system, sort_order, status) VALUES
('super_admin', '超级管���员', '拥有系统所有权限', 1, 1, 1),
('admin', '系统管理员', '拥有大部分管理权限', 1, 2, 1),
('operator', '运营人员', '负责用户管理和内容运营', 0, 3, 1),
('customer_service', '客服人员', '负责工单处理和用户反馈', 0, 4, 1),
('finance', '财务人员', '负责订单和财务数据管理', 0, 5, 1),
('viewer', '只读用户', '只能查看数据，不能修改', 0, 6, 1);

-- ============================================
-- 3. 插入管理员权限数据（菜单和功能）
-- ============================================
-- 一级菜单
INSERT INTO t_admin_permission (parent_id, permission_code, permission_name, permission_type, resource_url, icon, sort_order, is_visible, status) VALUES
(NULL, 'dashboard', '工作台', 1, '/dashboard', 'dashboard', 1, 1, 1),
(NULL, 'user_management', '用户管理', 1, '/users', 'user', 2, 1, 1),
(NULL, 'membership_management', '会员管理', 1, '/membership', 'vip', 3, 1, 1),
(NULL, 'order_management', '订单管理', 1, '/orders', 'shopping-cart', 4, 1, 1),
(NULL, 'finance_management', '财务管理', 1, '/finance', 'money', 5, 1, 1),
(NULL, 'content_management', '内容管理', 1, '/content', 'file-text', 6, 1, 1),
(NULL, 'customer_service', '客户服务', 1, '/service', 'customer-service', 7, 1, 1),
(NULL, 'statistics', '数据统计', 1, '/statistics', 'bar-chart', 8, 1, 1),
(NULL, 'system_config', '系统配置', 1, '/system', 'setting', 9, 1, 1),
(NULL, 'log_management', '日志管理', 1, '/logs', 'file', 10, 1, 1),
(NULL, 'monitor', '系统监控', 1, '/monitor', 'monitor', 11, 1, 1),
(NULL, 'marketing', '营销管理', 1, '/marketing', 'gift', 12, 1, 1);

-- 用户管理子菜单
INSERT INTO t_admin_permission (parent_id, permission_code, permission_name, permission_type, resource_url, icon, sort_order, is_visible, status) VALUES
((SELECT id FROM t_admin_permission WHERE permission_code = 'user_management'), 'user_list', '用户列表', 1, '/users/list', NULL, 1, 1, 1),
((SELECT id FROM t_admin_permission WHERE permission_code = 'user_management'), 'user_detail', '用户详情', 1, '/users/detail', NULL, 2, 1, 1),
((SELECT id FROM t_admin_permission WHERE permission_code = 'user_management'), 'account_list', '账户列表', 1, '/users/accounts', NULL, 3, 1, 1),
((SELECT id FROM t_admin_permission WHERE permission_code = 'user_management'), 'beneficiary_list', '受益人列表', 1, '/users/beneficiaries', NULL, 4, 1, 1);

-- 用户管理按钮权限
INSERT INTO t_admin_permission (parent_id, permission_code, permission_name, permission_type, resource_url, method, sort_order, is_visible, status) VALUES
((SELECT id FROM t_admin_permission WHERE permission_code = 'user_list'), 'user_view', '查看用户', 2, '/api/v1/admin/users/*', 'GET', 1, 0, 1),
((SELECT id FROM t_admin_permission WHERE permission_code = 'user_list'), 'user_edit', '编辑用户', 2, '/api/v1/admin/users/*', 'PUT', 2, 0, 1),
((SELECT id FROM t_admin_permission WHERE permission_code = 'user_list'), 'user_disable', '禁用用户', 2, '/api/v1/admin/users/*/disable', 'POST', 3, 0, 1),
((SELECT id FROM t_admin_permission WHERE permission_code = 'user_list'), 'user_export', '导出用户', 2, '/api/v1/admin/users/export', 'POST', 4, 0, 1);

-- 创建超级管理员账户（密码: Admin@123456）
INSERT INTO t_admin (username, password_hash, salt, real_name, mobile, email, is_super_admin, status) VALUES
('admin', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z58QhPQNLQX07P4zzE', 'random_salt_123', '系统管理员', '13800138000', 'admin@digitalsafe.com', 1, 1);

-- 为超级管理员分配角色
INSERT INTO t_admin_role_rel (admin_id, role_id) VALUES
((SELECT id FROM t_admin WHERE username = 'admin'), (SELECT id FROM t_admin_role WHERE role_code = 'super_admin'));
