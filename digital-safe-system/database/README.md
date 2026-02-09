# 数据库初始化脚本

## 说明

本目录包含电子保险箱系统的所有数据库初始化脚本。

## 脚本执行顺序

请按照以下顺序执行SQL脚本：

1. **01_init_main_tables.sql** - 主系统核心表（用户、账户、受益人、提醒配置、提醒记录）
2. **02_init_main_tables_part2.sql** - 主系统扩展表（活动监测、继承触发、继承通知、访问日志）
3. **03_init_main_tables_part3.sql** - 主系统辅助表（系统配置、附件、操作日志）
4. **04_init_membership_tables.sql** - 会员系统表（会员等级、用户会员、订单、支付、提醒、API密钥）
5. **05_init_admin_tables_part1.sql** - 后台管理系统核心表（管理员、角色、权限、关联表、操作日志）
6. **06_init_admin_tables_part2.sql** - 后台管理系统扩展表（工单、公告、优惠券、通知）
7. **07_init_admin_tables_part3.sql** - 后台管理系统辅助表（统计、监控、告警、备份、营销、反馈）
8. **08_init_data.sql** - 初始数据（会员等级、管理员角色、权限、超级管理员账户）

## 快速执行

### 方式一：逐个执行
```bash
mysql -u root -p < 01_init_main_tables.sql
mysql -u root -p < 02_init_main_tables_part2.sql
mysql -u root -p < 03_init_main_tables_part3.sql
mysql -u root -p < 04_init_membership_tables.sql
mysql -u root -p < 05_init_admin_tables_part1.sql
mysql -u root -p < 06_init_admin_tables_part2.sql
mysql -u root -p < 07_init_admin_tables_part3.sql
mysql -u root -p < 08_init_data.sql
```

### 方式二：批量执行
```bash
cat 01_init_main_tables.sql \
    02_init_main_tables_part2.sql \
    03_init_main_tables_part3.sql \
    04_init_membership_tables.sql \
    05_init_admin_tables_part1.sql \
    06_init_admin_tables_part2.sql \
    07_init_admin_tables_part3.sql \
    08_init_data.sql | mysql -u root -p
```

## 数据库结构

### 主系统表（14张）
1. `t_user` - 用户表
2. `t_account` - 账户信息表
3. `t_beneficiary` - 受益人表
4. `t_account_beneficiary` - 账户-受益人关联表
5. `t_reminder_config` - 提醒配置表
6. `t_reminder_log` - 提醒记录表
7. `t_user_activity` - 用户活动监测表
8. `t_inheritance_trigger` - 继承触发记录表
9. `t_inheritance_notification` - 继承通知记录表
10. `t_account_access_log` - 账户访问记录表
11. `t_data_change_history` - 数据变更历史表
12. `t_system_config` - 系统配置表
13. `t_attachment` - 附件表
14. `t_operation_log` - 操作日志表

### 会员系统表（6张）
1. `t_membership_level` - 会员等级表
2. `t_user_membership` - 用户会员信息表
3. `t_membership_order` - 会员订单表
4. `t_payment_record` - 支付记录表
5. `t_membership_expiry_reminder` - 会员到期提醒表
6. `t_api_key` - API密钥表

### 后台管理系统表（18张）
1. `t_admin` - 管理员表
2. `t_admin_role` - 角色表
3. `t_admin_permission` - 权限表
4. `t_admin_role_rel` - 管理员-角色关联表
5. `t_role_permission_rel` - 角色-权限关联表
6. `t_admin_operation_log` - 管理员操作日志表
7. `t_work_order` - 工单表
8. `t_work_order_reply` - 工单回复表
9. `t_announcement` - 公告表
10. `t_coupon` - 优惠券表
11. `t_user_coupon` - 用户优惠券表
12. `t_system_notification` - 系统通知表
13. `t_statistics` - 数据统计表
14. `t_system_monitor` - 系统监控表
15. `t_system_alert` - 系统告警表
16. `t_backup_record` - 数据备份记录表
17. `t_marketing_campaign` - 营销活动表
18. `t_user_feedback` - 用户反馈表

**总计：38张表**

## 默认账户

### 超级管理员
- 用户名：`admin`
- 密码：`Admin@123456`
- 权限：所有权限

## 会员等级

1. **免费版 (free)** - ¥0
   - 5个账户，1个受益人
   - 100MB存储空间
   - 基础功能

2. **基础会员 (basic)** - ¥99/年
   - 20个账户，2个受益人
   - 1GB存储空间
   - 数据导出功能

3. **高级会员 (premium)** - ¥299/年
   - 100个账户，3个受益人
   - 10GB存储空间
   - API访问权限

4. **终身会员 (lifetime)** - ¥1999（一次性）
   - 无限账户，5个受益人
   - 100GB存储空间
   - 所有高级功能

## 注意事项

1. 执行脚本前请确保MySQL服务已启动
2. 建议使用MySQL 8.0或以上版本
3. 默认字符集为utf8mb4，支持emoji和特殊字符
4. 所有表都使用InnoDB引擎，支持事务和外键
5. 敏感字段（密码、身份证号等）需要应用层加密
6. 建议定期备份数据库

## 数据库配置建议

```ini
[mysqld]
character-set-server=utf8mb4
collation-server=utf8mb4_unicode_ci
max_connections=1000
innodb_buffer_pool_size=2G
innodb_log_file_size=256M
```
