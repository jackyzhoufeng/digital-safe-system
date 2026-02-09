# 电子保险箱系统设计文档

## 1. 文档信息

| 项目名称 | 电子保险箱系统 |
|---------|---------------|
| 文档版本 | v1.0 |
| 创建日期 | 2026-02-06 |
| 设计者 | 系统架构组 |

---

## 2. 系统架构设计

### 2.1 总体架构

采用**微服务架构**,分层设计,提供高可用、高安全、易扩展的系统。

```
┌─────────────────────────────────────────────────────────────┐
│                        客户端层                              │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐   │
│  │ Web前端  │  │ iOS App  │  │Android App│ │  H5页面  │   │
│  └──────────┘  └──────────┘  └──────────┘  └──────────┘   │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│                      网关层 (API Gateway)                    │
│  ┌────────────────────────────────────────────────────┐    │
│  │ Nginx + Kong Gateway                                │    │
│  │ - 路由转发  - 限流熔断  - 认证鉴权  - 日志记录     │    │
│  └────────────────────────────────────────────────────┘    │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│                       业务服务层                             │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐   │
│  │ 用户服务 │  │ 账户服务 │  │受益人服务│  │ 提醒服务 │   │
│  │User-Svc  │  │Acct-Svc  │  │ Bene-Svc │  │Remind-Svc│   │
│  └──────────┘  └──────────┘  └──────────┘  └──────────┘   │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐   │
│  │ 监测服务 │  │ 通知服务 │  │ 加密服务 │  │ 日志服务 │   │
│  │Monitor-  │  │ Notify-  │  │ Crypto-  │  │  Log-    │   │
│  │  Svc     │  │  Svc     │  │   Svc    │  │  Svc     │   │
│  └──────────┘  └──────────┘  └──────────┘  └──────────┘   │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│                      中间件层                                │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐   │
│  │  Redis   │  │ RabbitMQ │  │   Kafka  │  │  Consul  │   │
│  │  缓存    │  │ 消息队列 │  │  事件流  │  │ 服务发现 │   │
│  └──────────┘  └──────────┘  └──────────┘  └──────────┘   │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│                      数据层                                  │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐   │
│  │  MySQL   │  │PostgreSQL│  │    OSS   │  │    KMS   │   │
│  │  主库    │  │  日志库  │  │ 对象存储 │  │ 密钥管理 │   │
│  └──────────┘  └──────────┘  └──────────┘  └──────────┘   │
│  ┌──────────┐  ┌──────────┐                                │
│  │  MySQL   │  │Elasticsearch│                             │
│  │  从库    │  │   全文搜索  │                             │
│  └──────────┘  └──────────┘                                │
└─────────────────────────────────────────────────────────────┘
```

### 2.2 微服务划分

#### 2.2.1 用户服务 (User Service)
**职责:**
- 用户注册、登录、认证
- 用户信息管理
- 实名认证
- 安全设置管理
- 双因素认证(2FA)
- Session管理

**技术栈:** Spring Boot 3.x + Spring Security + JWT

#### 2.2.2 账户服务 (Account Service)
**职责:**
- 账户信息CRUD
- 账户分类管理
- 附件管理
- 账户信息加密/解密
- 版本历史管理

**技术栈:** Spring Boot 3.x + MyBatis-Plus

#### 2.2.3 受益人服务 (Beneficiary Service)
**职责:**
- 受益人添加、管理
- 受益人顺序调整
- 受益人权限设置
- 受益人确认流程
- Token生成与管理

**技术栈:** Spring Boot 3.x + MyBatis-Plus

#### 2.2.4 提醒服务 (Reminder Service)
**职责:**
- 提醒配置管理
- 定时任务调度
- 提醒触发逻辑
- 提醒历史记录

**技术栈:** Spring Boot 3.x + XXL-Job / Quartz

#### 2.2.5 监测服务 (Monitor Service)
**职责:**
- 用户活跃度监测
- 死亡判定逻辑
- 预警通知触发
- 活跃度统计分析

**技术栈:** Spring Boot 3.x + Scheduled Tasks

#### 2.2.6 通知服务 (Notification Service)
**职责:**
- 短信发送(阿里云SMS)
- 邮件发送(SMTP)
- 站内消息推送
- App推送(APNs/FCM)
- 消息模板管理

**技术栈:** Spring Boot 3.x + RabbitMQ

#### 2.2.7 加密服务 (Crypto Service)
**职责:**
- 数据加密/解密
- 密钥管理
- 密钥轮换
- 加密算法管理

**技术栈:** Spring Boot 3.x + Jasypt + KMS

#### 2.2.8 日志服务 (Log Service)
**职责:**
- 操作日志记录
- 审计日志记录
- 日志查询和分析
- 日志归档

**技术栈:** Spring Boot 3.x + ELK Stack

### 2.3 技术选型

| 分类 | 技术 | 说明 |
|-----|------|------|
| **后端框架** | Spring Boot 3.x | 主流Java微服务框架 |
| **安全框架** | Spring Security + JWT | 认证授权 |
| **ORM框架** | MyBatis-Plus | 数据持久化 |
| **数据库** | MySQL 8.0 | 主数据存储 |
| **缓存** | Redis 7.x | 缓存、分布式锁 |
| **消息队列** | RabbitMQ | 异步任务处理 |
| **事件流** | Kafka | 日志、审计事件 |
| **对象存储** | 阿里云OSS | 附件存储 |
| **密钥管理** | 阿里云KMS | 密钥管理 |
| **定时任务** | XXL-Job | 分布式任务调度 |
| **服务发现** | Consul / Nacos | 服务注册与发现 |
| **API网关** | Kong / Spring Cloud Gateway | 路由、限流、鉴权 |
| **容器化** | Docker + Kubernetes | 容器编排 |
| **监控** | Prometheus + Grafana | 监控告警 |
| **日志** | ELK Stack | 日志收集分析 |
| **前端** | Vue 3 + TypeScript + Vite | Web应用 |
| **移动端** | Flutter / React Native | 跨平台App |

---

## 3. 数据库设计

### 3.1 数据库选型

- **主数据库:** MySQL 8.0 (主从复制,读写分离)
- **日志数据库:** PostgreSQL (存储操作日志和审计日志)
- **缓存数据库:** Redis 7.x (缓存热点数据、Session、分布式锁)

### 3.2 核心数据表设计

#### 3.2.1 用户表 (t_user)

```sql
CREATE TABLE `t_user` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '用户ID',
  `uuid` VARCHAR(64) NOT NULL COMMENT '用户UUID',
  `mobile` VARCHAR(20) DEFAULT NULL COMMENT '手机号',
  `email` VARCHAR(100) DEFAULT NULL COMMENT '邮箱',
  `password_hash` VARCHAR(255) NOT NULL COMMENT '密码哈希(bcrypt)',
  `salt` VARCHAR(64) NOT NULL COMMENT '密码盐',

  -- 实名信息
  `real_name` VARCHAR(100) DEFAULT NULL COMMENT '真实姓名',
  `id_card` VARCHAR(255) DEFAULT NULL COMMENT '身份证号(加密存储)',
  `id_card_verified` TINYINT(1) DEFAULT 0 COMMENT '实名认证状态: 0-未认证, 1-已认证',
  `id_card_verified_at` DATETIME DEFAULT NULL COMMENT '认证时间',

  -- 安全设置
  `two_factor_enabled` TINYINT(1) DEFAULT 0 COMMENT '是否启用2FA',
  `two_factor_secret` VARCHAR(255) DEFAULT NULL COMMENT '2FA密钥(加密存储)',
  `security_question_1` VARCHAR(500) DEFAULT NULL COMMENT '安全问题1(加密)',
  `security_answer_1` VARCHAR(500) DEFAULT NULL COMMENT '安全答案1(加密)',
  `security_question_2` VARCHAR(500) DEFAULT NULL COMMENT '安全问题2(加密)',
  `security_answer_2` VARCHAR(500) DEFAULT NULL COMMENT '安全答案2(加密)',

  -- 活跃度设置
  `activity_threshold_days` INT DEFAULT 180 COMMENT '活跃度阈值(天)',
  `last_active_at` DATETIME DEFAULT NULL COMMENT '最后活跃时间',
  `death_determined_at` DATETIME DEFAULT NULL COMMENT '判定死亡时间',
  `death_status` TINYINT(1) DEFAULT 0 COMMENT '死亡状态: 0-活跃, 1-预警, 2-疑似死亡, 3-已确认死亡',

  -- 状态字段
  `status` TINYINT(1) DEFAULT 1 COMMENT '账户状态: 0-禁用, 1-正常, 2-冻结',
  `is_deleted` TINYINT(1) DEFAULT 0 COMMENT '是否删除: 0-未删除, 1-已删除',
  `deleted_at` DATETIME DEFAULT NULL COMMENT '删除时间',

  -- 时间戳
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',

  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_uuid` (`uuid`),
  UNIQUE KEY `uk_mobile` (`mobile`),
  UNIQUE KEY `uk_email` (`email`),
  KEY `idx_last_active` (`last_active_at`),
  KEY `idx_death_status` (`death_status`),
  KEY `idx_status` (`status`, `is_deleted`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户表';
```

#### 3.2.2 用户登录日志表 (t_user_login_log)

```sql
CREATE TABLE `t_user_login_log` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '日志ID',
  `user_id` BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
  `login_type` TINYINT NOT NULL COMMENT '登录方式: 1-密码, 2-短信, 3-生物识别, 4-2FA',
  `login_status` TINYINT NOT NULL COMMENT '登录状态: 0-失败, 1-成功',
  `fail_reason` VARCHAR(255) DEFAULT NULL COMMENT '失败原因',
  `ip_address` VARCHAR(50) NOT NULL COMMENT 'IP地址',
  `user_agent` VARCHAR(500) DEFAULT NULL COMMENT 'User-Agent',
  `device_type` VARCHAR(50) DEFAULT NULL COMMENT '设备类型',
  `location` VARCHAR(255) DEFAULT NULL COMMENT '登录地点',
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '登录时间',

  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户登录日志表';
```

#### 3.2.3 账户信息表 (t_account)

```sql
CREATE TABLE `t_account` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '账户ID',
  `uuid` VARCHAR(64) NOT NULL COMMENT '账户UUID',
  `user_id` BIGINT UNSIGNED NOT NULL COMMENT '用户ID',

  -- 账户基本信息
  `account_type` TINYINT NOT NULL COMMENT '账户类型: 1-银行卡, 2-股票, 3-基金, 4-保险, 5-数字货币, 6-其他',
  `account_name` VARCHAR(200) NOT NULL COMMENT '账户名称',
  `account_no` VARCHAR(500) DEFAULT NULL COMMENT '账户号码(加密存储)',
  `institution_name` VARCHAR(200) DEFAULT NULL COMMENT '机构名称(如银行名、证券公司)',

  -- 加密数据(JSON格式,包含所有敏感信息)
  `encrypted_data` TEXT NOT NULL COMMENT '加密数据(AES-256)',
  `encryption_version` INT DEFAULT 1 COMMENT '加密版本',
  `data_hash` VARCHAR(64) NOT NULL COMMENT '数据哈希(用于校验)',

  -- 附件信息
  `has_attachment` TINYINT(1) DEFAULT 0 COMMENT '是否有附件',
  `attachment_count` INT DEFAULT 0 COMMENT '附件数量',

  -- 版本控制
  `version` INT DEFAULT 1 COMMENT '版本号',
  `parent_id` BIGINT DEFAULT NULL COMMENT '父版本ID(用于版本回溯)',

  -- 状态字段
  `status` TINYINT(1) DEFAULT 1 COMMENT '状态: 0-禁用, 1-正常',
  `is_deleted` TINYINT(1) DEFAULT 0 COMMENT '软删除: 0-未删除, 1-已删除',
  `deleted_at` DATETIME DEFAULT NULL COMMENT '删除时间',

  -- 时间戳
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',

  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_uuid` (`uuid`),
  KEY `idx_user_id` (`user_id`, `is_deleted`),
  KEY `idx_account_type` (`account_type`),
  KEY `idx_created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='账户信息表';
```

#### 3.2.4 账户附件表 (t_account_attachment)

```sql
CREATE TABLE `t_account_attachment` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '附件ID',
  `account_id` BIGINT UNSIGNED NOT NULL COMMENT '账户ID',
  `file_name` VARCHAR(255) NOT NULL COMMENT '文件名',
  `file_type` VARCHAR(50) NOT NULL COMMENT '文件类型',
  `file_size` BIGINT NOT NULL COMMENT '文件大小(字节)',
  `oss_bucket` VARCHAR(100) NOT NULL COMMENT 'OSS bucket',
  `oss_key` VARCHAR(500) NOT NULL COMMENT 'OSS key',
  `oss_url` VARCHAR(1000) DEFAULT NULL COMMENT 'OSS访问URL(临时)',
  `is_deleted` TINYINT(1) DEFAULT 0 COMMENT '是否删除',
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '上传时间',

  PRIMARY KEY (`id`),
  KEY `idx_account_id` (`account_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='账户附件表';
```

#### 3.2.5 账户历史版本表 (t_account_history)

```sql
CREATE TABLE `t_account_history` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '历史记录ID',
  `account_id` BIGINT UNSIGNED NOT NULL COMMENT '账户ID',
  `version` INT NOT NULL COMMENT '版本号',
  `account_name` VARCHAR(200) NOT NULL COMMENT '账户名称',
  `encrypted_data` TEXT NOT NULL COMMENT '加密数据快照',
  `change_type` TINYINT NOT NULL COMMENT '变更类型: 1-创建, 2-修改, 3-删除',
  `changed_by` BIGINT UNSIGNED NOT NULL COMMENT '操作人ID',
  `change_remark` VARCHAR(500) DEFAULT NULL COMMENT '变更备注',
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '变更时间',

  PRIMARY KEY (`id`),
  KEY `idx_account_id` (`account_id`, `version`),
  KEY `idx_created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='账户历史版本表';
```

#### 3.2.6 受益人表 (t_beneficiary)

```sql
CREATE TABLE `t_beneficiary` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '受益人ID',
  `uuid` VARCHAR(64) NOT NULL COMMENT '受益人UUID',
  `user_id` BIGINT UNSIGNED NOT NULL COMMENT '用户ID',

  -- 受益人信息
  `beneficiary_name` VARCHAR(100) NOT NULL COMMENT '受益人姓名(加密)',
  `beneficiary_id_card` VARCHAR(255) NOT NULL COMMENT '受益人身份证(加密)',
  `beneficiary_mobile` VARCHAR(255) NOT NULL COMMENT '受益人手机号(加密)',
  `beneficiary_email` VARCHAR(255) DEFAULT NULL COMMENT '受益人邮箱(加密)',
  `relationship` VARCHAR(50) NOT NULL COMMENT '与用户关系',

  -- 顺序和状态
  `priority_order` TINYINT NOT NULL COMMENT '优先级顺序: 1-第一, 2-第二, 3-第三',
  `status` TINYINT(1) DEFAULT 0 COMMENT '状态: 0-待确认, 1-已确认, 2-已拒绝, 3-已失效',
  `confirmed_at` DATETIME DEFAULT NULL COMMENT '确认时间',

  -- 权限设置
  `accessible_account_ids` TEXT DEFAULT NULL COMMENT '可访问的账户ID列表(JSON数组)',
  `access_all_accounts` TINYINT(1) DEFAULT 1 COMMENT '是否可访问全部账户',
  `special_note` TEXT DEFAULT NULL COMMENT '特殊说明/留言(加密)',

  -- 时间戳
  `is_deleted` TINYINT(1) DEFAULT 0 COMMENT '是否删除',
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',

  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_uuid` (`uuid`),
  KEY `idx_user_id` (`user_id`, `is_deleted`),
  KEY `idx_priority` (`user_id`, `priority_order`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='受益人表';
```

#### 3.2.7 受益人访问Token表 (t_beneficiary_token)

```sql
CREATE TABLE `t_beneficiary_token` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Token ID',
  `token` VARCHAR(255) NOT NULL COMMENT 'Token值(加密)',
  `token_hash` VARCHAR(64) NOT NULL COMMENT 'Token哈希(用于查询)',
  `user_id` BIGINT UNSIGNED NOT NULL COMMENT '原用户ID',
  `beneficiary_id` BIGINT UNSIGNED NOT NULL COMMENT '受益人ID',

  -- Token信息
  `token_type` TINYINT DEFAULT 1 COMMENT 'Token类型: 1-继承访问',
  `max_use_count` INT DEFAULT 1 COMMENT '最大使用次数',
  `used_count` INT DEFAULT 0 COMMENT '已使用次数',
  `expires_at` DATETIME NOT NULL COMMENT '过期时间',

  -- 状态
  `status` TINYINT(1) DEFAULT 1 COMMENT '状态: 0-已失效, 1-有效, 2-已使用',
  `first_used_at` DATETIME DEFAULT NULL COMMENT '首次使用时间',
  `last_used_at` DATETIME DEFAULT NULL COMMENT '最后使用时间',

  -- 时间戳
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',

  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_token_hash` (`token_hash`),
  KEY `idx_beneficiary_id` (`beneficiary_id`),
  KEY `idx_expires_at` (`expires_at`),
  KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='受益人访问Token表';
```

#### 3.2.8 提醒配置表 (t_reminder_config)

```sql
CREATE TABLE `t_reminder_config` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '配置ID',
  `user_id` BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
  `account_id` BIGINT UNSIGNED DEFAULT NULL COMMENT '账户ID(NULL表示全局配置)',

  -- 提醒设置
  `reminder_enabled` TINYINT(1) DEFAULT 1 COMMENT '是否启用提醒',
  `reminder_cycle` VARCHAR(20) NOT NULL COMMENT '提醒周期: weekly/monthly/quarterly/half-yearly/yearly/custom',
  `reminder_interval_days` INT DEFAULT NULL COMMENT '自定义提醒间隔天数',
  `reminder_time` TIME DEFAULT '09:00:00' COMMENT '提醒时间',
  `reminder_content` VARCHAR(500) DEFAULT NULL COMMENT '自定义提醒内容',

  -- 提醒渠道
  `notify_sms` TINYINT(1) DEFAULT 1 COMMENT '短信通知',
  `notify_email` TINYINT(1) DEFAULT 1 COMMENT '邮件通知',
  `notify_app` TINYINT(1) DEFAULT 1 COMMENT 'App推送',
  `notify_site` TINYINT(1) DEFAULT 1 COMMENT '站内消息',

  -- 下次提醒时间
  `next_reminder_time` DATETIME NOT NULL COMMENT '下次提醒时间',
  `last_reminded_at` DATETIME DEFAULT NULL COMMENT '上次提醒时间',

  -- 时间戳
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',

  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_account_id` (`account_id`),
  KEY `idx_next_reminder` (`next_reminder_time`, `reminder_enabled`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='提醒配置表';
```

#### 3.2.9 提醒记录表 (t_reminder_log)

```sql
CREATE TABLE `t_reminder_log` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '记录ID',
  `config_id` BIGINT UNSIGNED NOT NULL COMMENT '配置ID',
  `user_id` BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
  `account_id` BIGINT UNSIGNED DEFAULT NULL COMMENT '账户ID',

  -- 提醒信息
  `reminder_time` DATETIME NOT NULL COMMENT '提醒时间',
  `reminder_content` TEXT NOT NULL COMMENT '提醒内容',
  `notification_channels` VARCHAR(100) NOT NULL COMMENT '通知渠道(JSON数组)',

  -- 响应信息
  `user_responded` TINYINT(1) DEFAULT 0 COMMENT '用户是否响应',
  `responded_at` DATETIME DEFAULT NULL COMMENT '响应时间',
  `response_action` TINYINT DEFAULT NULL COMMENT '响应操作: 1-确认更新, 2-延后提醒, 3-忽略',
  `postpone_days` INT DEFAULT NULL COMMENT '延后天数',

  -- 时间戳
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',

  PRIMARY KEY (`id`),
  KEY `idx_config_id` (`config_id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_reminder_time` (`reminder_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='提醒记录表';
```

#### 3.2.10 用户活跃度记录表 (t_user_activity)

```sql
CREATE TABLE `t_user_activity` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '活动ID',
  `user_id` BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
  `activity_type` TINYINT NOT NULL COMMENT '活动类型: 1-登录, 2-查看账户, 3-编辑账户, 4-响应提醒, 5-其他操作',
  `activity_detail` VARCHAR(500) DEFAULT NULL COMMENT '活动详情',
  `ip_address` VARCHAR(50) DEFAULT NULL COMMENT 'IP地址',
  `user_agent` VARCHAR(500) DEFAULT NULL COMMENT 'User-Agent',
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '活动时间',

  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`, `created_at`),
  KEY `idx_activity_type` (`activity_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户活跃度记录表';
```

#### 3.2.11 死亡判定预警表 (t_death_alert)

```sql
CREATE TABLE `t_death_alert` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '预警ID',
  `user_id` BIGINT UNSIGNED NOT NULL COMMENT '用户ID',
  `alert_level` TINYINT NOT NULL COMMENT '预警级别: 1-30天前, 2-15天前, 3-7天前, 4-3天前',
  `alert_time` DATETIME NOT NULL COMMENT '预警时间',
  `threshold_date` DATE NOT NULL COMMENT '阈值日期',
  `notification_sent` TINYINT(1) DEFAULT 0 COMMENT '是否已发送通知',
  `notification_channels` VARCHAR(100) DEFAULT NULL COMMENT '通知渠道',
  `user_responded` TINYINT(1) DEFAULT 0 COMMENT '用户是否响应',
  `responded_at` DATETIME DEFAULT NULL COMMENT '响应时间',
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',

  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_alert_time` (`alert_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='死亡判定预警表';
```

#### 3.2.12 受益人通知记录表 (t_beneficiary_notification)

```sql
CREATE TABLE `t_beneficiary_notification` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '通知ID',
  `user_id` BIGINT UNSIGNED NOT NULL COMMENT '原用户ID',
  `beneficiary_id` BIGINT UNSIGNED NOT NULL COMMENT '受益人ID',
  `token_id` BIGINT UNSIGNED NOT NULL COMMENT 'Token ID',

  -- 通知信息
  `notification_time` DATETIME NOT NULL COMMENT '通知时间',
  `notification_channels` VARCHAR(100) NOT NULL COMMENT '通知渠道(JSON)',
  `notification_content` TEXT NOT NULL COMMENT '通知内容',

  -- 响应信息
  `beneficiary_responded` TINYINT(1) DEFAULT 0 COMMENT '受益人是否响应',
  `responded_at` DATETIME DEFAULT NULL COMMENT '响应时间(首次登录时间)',
  `response_deadline` DATETIME NOT NULL COMMENT '响应截止时间',

  -- 状态
  `status` TINYINT(1) DEFAULT 0 COMMENT '状态: 0-待响应, 1-已响应, 2-已过期, 3-已失效',

  -- 时间戳
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',

  PRIMARY KEY (`id`),
  KEY `idx_beneficiary_id` (`beneficiary_id`),
  KEY `idx_token_id` (`token_id`),
  KEY `idx_response_deadline` (`response_deadline`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='受益人通知记录表';
```

#### 3.2.13 审计日志表 (t_audit_log)

```sql
CREATE TABLE `t_audit_log` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '日志ID',
  `user_id` BIGINT UNSIGNED DEFAULT NULL COMMENT '用户ID',
  `operator_type` TINYINT NOT NULL COMMENT '操作者类型: 1-用户, 2-受益人, 3-系统',
  `operator_id` BIGINT UNSIGNED DEFAULT NULL COMMENT '操作者ID',

  -- 操作信息
  `action_type` VARCHAR(50) NOT NULL COMMENT '操作类型',
  `action_module` VARCHAR(50) NOT NULL COMMENT '操作模块',
  `action_detail` TEXT DEFAULT NULL COMMENT '操作详情(JSON)',
  `resource_type` VARCHAR(50) DEFAULT NULL COMMENT '资源类型',
  `resource_id` BIGINT DEFAULT NULL COMMENT '资源ID',

  -- 请求信息
  `ip_address` VARCHAR(50) NOT NULL COMMENT 'IP地址',
  `user_agent` VARCHAR(500) DEFAULT NULL COMMENT 'User-Agent',
  `request_url` VARCHAR(500) DEFAULT NULL COMMENT '请求URL',
  `request_method` VARCHAR(10) DEFAULT NULL COMMENT '请求方法',

  -- 结果信息
  `result_status` TINYINT(1) DEFAULT 1 COMMENT '操作结果: 0-失败, 1-成功',
  `error_message` TEXT DEFAULT NULL COMMENT '错误信息',

  -- 时间戳
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '操作时间',

  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`, `created_at`),
  KEY `idx_operator` (`operator_type`, `operator_id`),
  KEY `idx_action_type` (`action_type`),
  KEY `idx_created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='审计日志表';
```

#### 3.2.14 系统配置表 (t_system_config)

```sql
CREATE TABLE `t_system_config` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '配置ID',
  `config_key` VARCHAR(100) NOT NULL COMMENT '配置键',
  `config_value` TEXT NOT NULL COMMENT '配置值',
  `config_type` VARCHAR(20) NOT NULL COMMENT '配置类型: string/int/bool/json',
  `config_desc` VARCHAR(500) DEFAULT NULL COMMENT '配置说明',
  `is_encrypted` TINYINT(1) DEFAULT 0 COMMENT '是否加密',
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',

  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_config_key` (`config_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='系统配置表';
```

### 3.3 数据库索引策略

#### 3.3.1 高频查询索引
- 用户表: `mobile`, `email`, `uuid`, `last_active_at`, `death_status`
- 账户表: `user_id + is_deleted`, `account_type`, `created_at`
- 受益人表: `user_id + priority_order`, `status`
- 提醒配置表: `next_reminder_time + reminder_enabled`

#### 3.3.2 联合索引
- `t_account`: (`user_id`, `is_deleted`, `account_type`)
- `t_user_activity`: (`user_id`, `created_at`)
- `t_audit_log`: (`user_id`, `created_at`)

### 3.4 数据库分库分表策略

**当前阶段:** 单库单表,通过主从复制实现读写分离

**扩展方案:**
- **分表:** 当单表数据量 > 1000万时,按用户ID哈希分表
- **分库:** 当单库压力过大时,按业务域垂直拆分
- **历史数据归档:** 超过2年的日志数据归档到历史库

---

## 4. 接口设计

### 4.1 RESTful API设计规范

#### 4.1.1 URL规范
```
https://api.safebox.com/v1/{module}/{resource}
```

#### 4.1.2 HTTP方法
- `GET`: 查询资源
- `POST`: 创建资源
- `PUT`: 完整更新资源
- `PATCH`: 部分更新资源
- `DELETE`: 删除资源

#### 4.1.3 统一响应格式

**成功响应:**
```json
{
  "code": 200,
  "message": "Success",
  "data": {},
  "timestamp": 1707206400000,
  "requestId": "uuid"
}
```

**错误响应:**
```json
{
  "code": 400,
  "message": "参数错误",
  "error": "INVALID_PARAMETER",
  "details": ["账户名称不能为空"],
  "timestamp": 1707206400000,
  "requestId": "uuid"
}
```

### 4.2 核心接口列表

#### 4.2.1 用户服务接口

| 接口 | 方法 | 路径 | 说明 |
|-----|------|------|------|
| 用户注册 | POST | /v1/users/register | 手机号/邮箱注册 |
| 用户登录 | POST | /v1/users/login | 账号密码登录 |
| 短信登录 | POST | /v1/users/login/sms | 短信验证码登录 |
| 退出登录 | POST | /v1/users/logout | 退出当前会话 |
| 获取用户信息 | GET | /v1/users/profile | 获取当前用户信息 |
| 更新用户信息 | PUT | /v1/users/profile | 更新个人信息 |
| 修改密码 | POST | /v1/users/password/change | 修改登录密码 |
| 重置密码 | POST | /v1/users/password/reset | 通过安全问题重置密码 |
| 实名认证 | POST | /v1/users/identity/verify | 提交实名认证 |
| 绑定2FA | POST | /v1/users/2fa/bind | 绑定双因素认证 |
| 验证2FA | POST | /v1/users/2fa/verify | 验证2FA码 |
| 获取登录日志 | GET | /v1/users/login-logs | 查询登录历史 |

#### 4.2.2 账户服务接口

| 接口 | 方法 | 路径 | 说明 |
|-----|------|------|------|
| 创建账户 | POST | /v1/accounts | 新增账户信息 |
| 账户列表 | GET | /v1/accounts | 查询账户列表 |
| 账户详情 | GET | /v1/accounts/{id} | 查询账户详情(需二次验证) |
| 更新账户 | PUT | /v1/accounts/{id} | 更新账户信息 |
| 删除账户 | DELETE | /v1/accounts/{id} | 软删除账户 |
| 永久删除账户 | DELETE | /v1/accounts/{id}/permanent | 永久删除(不可恢复) |
| 账户分类统计 | GET | /v1/accounts/statistics | 按类型统计账户 |
| 上传附件 | POST | /v1/accounts/{id}/attachments | 上传账户附件 |
| 删除附件 | DELETE | /v1/accounts/{id}/attachments/{attachmentId} | 删除附件 |
| 获取附件URL | GET | /v1/accounts/{id}/attachments/{attachmentId}/url | 获取临时访问URL |
| 获取历史版本 | GET | /v1/accounts/{id}/history | 查询历史版本 |
| 回溯版本 | POST | /v1/accounts/{id}/rollback | 回溯到指定版本 |

#### 4.2.3 受益人服务接口

| 接口 | 方法 | 路径 | 说明 |
|-----|------|------|------|
| 添加受益人 | POST | /v1/beneficiaries | 添加受益人 |
| 受益人列表 | GET | /v1/beneficiaries | 查询受益人列表 |
| 受益人详情 | GET | /v1/beneficiaries/{id} | 查询受益人详情 |
| 更新受益人 | PUT | /v1/beneficiaries/{id} | 更新受益人信息 |
| 删除受益人 | DELETE | /v1/beneficiaries/{id} | 删除受益人 |
| 调整受益人顺序 | POST | /v1/beneficiaries/reorder | 调整优先级顺序 |
| 设置访问权限 | POST | /v1/beneficiaries/{id}/permissions | 设置可访问账户 |
| 受益人确认 | POST | /v1/beneficiaries/confirm/{token} | 受益人确认接受 |
| 受益人拒绝 | POST | /v1/beneficiaries/reject/{token} | 受益人拒绝 |

#### 4.2.4 提醒服务接口

| 接口 | 方法 | 路径 | 说明 |
|-----|------|------|------|
| 创建提醒配置 | POST | /v1/reminders | 创建提醒配置 |
| 提醒配置列表 | GET | /v1/reminders | 查询提醒配置 |
| 更新提醒配置 | PUT | /v1/reminders/{id} | 更新配置 |
| 删除提醒配置 | DELETE | /v1/reminders/{id} | 删除配置 |
| 提醒历史 | GET | /v1/reminders/logs | 查询提醒历史 |
| 响应提醒 | POST | /v1/reminders/logs/{id}/respond | 响应提醒 |
| 延后提醒 | POST | /v1/reminders/logs/{id}/postpone | 延后提醒 |

#### 4.2.5 监测服务接口

| 接口 | 方法 | 路径 | 说明 |
|-----|------|------|------|
| 获取活跃度状态 | GET | /v1/monitor/activity-status | 查询当前活跃度状态 |
| 活跃度记录 | GET | /v1/monitor/activity-logs | 查询活跃度记录 |
| 设置活跃度阈值 | PUT | /v1/monitor/threshold | 设置活跃度阈值 |
| 预警记录 | GET | /v1/monitor/alerts | 查询预警记录 |
| 响应预警 | POST | /v1/monitor/alerts/{id}/respond | 响应预警通知 |

#### 4.2.6 受益人继承接口

| 接口 | 方法 | 路径 | 说明 |
|-----|------|------|------|
| Token登录 | POST | /v1/inheritance/login/{token} | 使用Token登录 |
| 验证Token | GET | /v1/inheritance/verify/{token} | 验证Token有效性 |
| 查看继承信息 | GET | /v1/inheritance/accounts | 查看可访问的账户 |
| 下载信息 | GET | /v1/inheritance/accounts/export | 导出账户信息(PDF) |

#### 4.2.7 通知服务接口

| 接口 | 方法 | 路径 | 说明 |
|-----|------|------|------|
| 站内消息列表 | GET | /v1/notifications | 查询站内消息 |
| 标记已读 | POST | /v1/notifications/{id}/read | 标记消息已读 |
| 批量已读 | POST | /v1/notifications/read-all | 全部标记已读 |
| 删除消息 | DELETE | /v1/notifications/{id} | 删除站内消息 |

### 4.3 接口鉴权设计

#### 4.3.1 JWT Token机制

**Token结构:**
```json
{
  "header": {
    "alg": "HS256",
    "typ": "JWT"
  },
  "payload": {
    "userId": 123456,
    "uuid": "user-uuid",
    "type": "access",
    "iat": 1707206400,
    "exp": 1707292800
  },
  "signature": "..."
}
```

**Token类型:**
- **Access Token:** 有效期2小时,用于API调用
- **Refresh Token:** 有效期30天,用于刷新Access Token

#### 4.3.2 请求头规范

```
Authorization: Bearer {access_token}
X-Request-ID: {uuid}
X-Device-ID: {device_id}
X-App-Version: {version}
```

#### 4.3.3 敏感操作二次验证

对于查看账户详情、修改密码等敏感操作,需要二次验证:

**验证方式:**
1. 短信验证码
2. 2FA动态码
3. 生物识别

**流程:**
```
1. 客户端发起敏感操作请求
2. 服务端返回需要二次验证(code=403, error=REQUIRE_VERIFICATION)
3. 客户端请求验证码/展示2FA输入
4. 客户端携带验证码重新请求
5. 服务端验证通过后返回数据
```

---

## 5. 安全设计

### 5.1 数据加密方案

#### 5.1.1 传输加密
- **协议:** TLS 1.3
- **证书:** EV SSL证书
- **HSTS:** 强制HTTPS访问

#### 5.1.2 存储加密

**敏感字段加密(AES-256-GCM):**
- 身份证号
- 银行卡号
- 账户密码
- 安全问题答案
- 受益人信息
- 账户详细数据

**加密流程:**
```
明文数据 -> AES-256-GCM加密(使用KEK加密的DEK) -> 密文存储
```

**密钥层级:**
- **KEK (Key Encryption Key):** 存储在KMS中,用于加密DEK
- **DEK (Data Encryption Key):** 存储在数据库中(被KEK加密),用于加密业务数据

#### 5.1.3 密码存储
```java
// 使用bcrypt + salt
String hashedPassword = BCrypt.hashpw(plainPassword, BCrypt.gensalt(12));
```

### 5.2 认证授权方案

#### 5.2.1 多因素认证(MFA)

**第一因素(知道):**
- 用户密码

**第二因素(拥有):**
- 短信验证码
- TOTP动态码(Google Authenticator)

**第三因素(是):**
- 指纹识别
- 面部识别(Face ID / FaceRecognition)

#### 5.2.2 权限控制(RBAC)

**角色定义:**
- **普通用户(USER):** 管理自己的账户信息
- **受益人(BENEFICIARY):** 只读访问已故用户的账户信息
- **系统管理员(ADMIN):** 系统配置管理(不可查看用户数据)

**权限矩阵:**

| 资源 | USER | BENEFICIARY | ADMIN |
|-----|------|-------------|-------|
| 查看自己账户 | ✓ | ✗ | ✗ |
| 编辑自己账户 | ✓ | ✗ | ✗ |
| 查看继承账户 | ✗ | ✓(仅授权账户) | ✗ |
| 系统配置 | ✗ | ✗ | ✓ |

### 5.3 安全审计

#### 5.3.1 审计日志记录

**必须记录的操作:**
- 登录/登出
- 账户信息查看(需记录IP、时间、查看内容)
- 账户信息修改
- 受益人管理操作
- 敏感配置修改
- Token使用记录

#### 5.3.2 异常行为检测

**检测规则:**
- 短时间多次登录失败(5次/30分钟) -> 账户锁定
- 异地登录 -> 短信/邮件预警
- 非常用设备登录 -> 需要验证
- 频繁查看账户(10次/分钟) -> 触发风控

### 5.4 数据备份与容灾

#### 5.4.1 备份策略

**备份��型:**
- **全量备份:** 每日凌晨2:00执行
- **增量备份:** 每小时执行一次
- **归档备份:** 每月1号归档上月数据

**备份保留:**
- 全量备份保留30天
- 增量备份保留7天
- 归档备份永久保留(冷存储)

#### 5.4.2 容灾方案

**同城容灾:**
- 主数据中心 + 同城灾备中心
- 数据实时同步(主从复制 + 半同步)
- RPO ≈ 0, RTO < 15分钟

**异地容灾:**
- 异地数据中心(跨地域)
- 数据异步同步
- RPO < 15分钟, RTO < 1小时

---

## 6. 核心业务流程设计

### 6.1 用户注册流程

```mermaid
sequenceDiagram
    participant User as 用户
    participant Web as 前端
    participant API as 用户服务
    participant SMS as 短信服务
    participant DB as 数据库

    User->>Web: 输入手机号/邮箱
    Web->>API: 发送验证码请求
    API->>SMS: 调用短信服务
    SMS-->>User: 收到验证码

    User->>Web: 输入验证码+密码+安全问题
    Web->>API: 提交注册信息
    API->>DB: 创建用户记录
    API->>API: 生成JWT Token
    API-->>Web: 返回Token
    Web-->>User: 注册成功,跳转首页
```

### 6.2 账户信息添加流程

```mermaid
sequenceDiagram
    participant User as 用户
    participant Web as 前端
    participant API as 账户服务
    participant Crypto as 加密服务
    participant OSS as 对象存储
    participant DB as 数据库

    User->>Web: 填写账户信息
    Web->>API: 提交账户数据(需二次验证)
    API->>API: 验证用户身份(2FA/短信)

    API->>Crypto: 加密敏感数据
    Crypto-->>API: 返回密文

    alt 有附件
        API->>OSS: 上传附件
        OSS-->>API: 返回OSS Key
    end

    API->>DB: 保存账户记录
    API->>DB: 记录审计日志
    API-->>Web: 返回成功
    Web-->>User: 显示添加成功
```

### 6.3 受益人继承流程

```mermaid
sequenceDiagram
    participant System as 监测服务
    participant Notify as 通知服务
    participant B1 as 第一受益人
    participant B2 as 第二受益人
    participant DB as 数据库

    System->>System: 检测到用户180天未活跃
    System->>System: 发送多次预警无响应
    System->>DB: 标记用户为"疑似死亡"

    System->>Notify: 生成Token并通知第一受益人
    Notify->>B1: 发送短信+邮件(包含Token)

    alt 第一受益人7天内登录
        B1->>System: 使用Token登录
        System->>B1: 展示账户信息
        System->>DB: 使其他受益人Token失效
    else 第一受益人未响应
        System->>System: 等待7天
        System->>Notify: 通知第二受益人
        Notify->>B2: 发送短信+邮件

        alt 第二受益人7天内登录
            B2->>System: 使用Token登录
            System->>B2: 展示账户信息
        else 第二受益人未响应
            System->>System: 通知第三受益人...
        end
    end
```

### 6.4 提醒机制流程

```mermaid
sequenceDiagram
    participant Scheduler as 定时任务
    participant Remind as 提醒服务
    participant Notify as 通知服务
    participant User as 用户
    participant DB as 数据库

    Scheduler->>Remind: 每小时扫描提醒配置表
    Remind->>DB: 查询next_reminder_time <= now()
    DB-->>Remind: 返回待提醒列表

    loop 遍历每个提醒
        Remind->>Notify: 发送提醒通知
        Notify->>User: 短信/邮件/App推送/站内消息
        Remind->>DB: 记录提醒日志
        Remind->>DB: 更新next_reminder_time
    end

    alt 用户响应提醒
        User->>Remind: 确认更新/延后
        Remind->>DB: 更新responded_at
        Remind->>DB: 记录活跃度
    end
```

### 6.5 活跃度监测流程

```mermaid
sequenceDiagram
    participant Scheduler as 定时任务
    participant Monitor as 监测服务
    participant Notify as 通知服务
    participant User as 用户
    participant DB as 数据库

    Scheduler->>Monitor: 每日检查用户活跃度
    Monitor->>DB: 查询所有用户last_active_at

    loop 遍历每个用户
        Monitor->>Monitor: 计算距离last_active_at的天数

        alt 距离阈值30天
            Monitor->>Notify: 发送第一次预警
            Monitor->>DB: 记录预警(level=1)
        else if 距离阈值15天
            Monitor->>Notify: 发送第二次预警
            Monitor->>DB: 记录预警(level=2)
        else if 距离阈值7天
            Monitor->>Notify: 发送第三次预警(含紧急联系人)
            Monitor->>DB: 记录预警(level=3)
        else if 距离阈值3天
            Monitor->>Notify: 发送最后预警(电话)
            Monitor->>DB: 记录预警(level=4)
        else if 超过阈值
            Monitor->>DB: 标记death_status=2(疑似死亡)
            Monitor->>Monitor: 触发受益人通知流程
        end
    end

    alt 用户任意时间登录/操作
        User->>Monitor: 产生活跃行为
        Monitor->>DB: 更新last_active_at
        Monitor->>DB: 重置death_status=0
        Monitor->>DB: 清除预警记录
    end
```

---

## 7. 性能优化方案

### 7.1 缓存策略

#### 7.1.1 Redis缓存设计

**缓存内容:**
- 用户基本信息(TTL: 30分钟)
- 用户Session(TTL: 2小时)
- 账户列表(TTL: 10分钟,更新时删除)
- 配置信息(TTL: 1小时)
- 验证码(TTL: 5分钟)

**缓存Key设计:**
```
user:info:{userId}
user:session:{sessionId}
account:list:{userId}:{page}:{pageSize}
config:{configKey}
sms:code:{mobile}
```

**缓存更新策略:**
- **Cache-Aside模式:** 应用代码负责缓存维护
- **Write-Through模式:** 写数据库的同时更新缓存

#### 7.1.2 本地缓���

使用Caffeine缓存系统配置、字典数据等不常变化的数据

### 7.2 数据库优化

#### 7.2.1 读写分离
- 主库: 写操作
- 从库: 读操作(查询列表、统计等)

#### 7.2.2 连接池优化
```yaml
datasource:
  hikari:
    maximum-pool-size: 20
    minimum-idle: 10
    connection-timeout: 30000
    idle-timeout: 600000
    max-lifetime: 1800000
```

#### 7.2.3 SQL优化
- 避免SELECT *,只查询需要的字段
- 合理使用索引
- 避免深度分页(使用游标分页)
- 慢查询监控(> 100ms记录)

### 7.3 接口性能优化

#### 7.3.1 异步处理
- 提醒发送 -> MQ异步
- 通知发送 -> MQ异步
- 日志写入 -> MQ异步
- 附件上传 -> 异步处理

#### 7.3.2 批量操作
- 批量查询受益人信息
- 批量发送通知
- 批量记录审计日志

#### 7.3.3 分页查询
```
GET /v1/accounts?page=1&pageSize=20&sort=created_at:desc
```

### 7.4 前端性能优化

- 路由懒加载
- 图片懒加载
- 资源CDN加速
- Gzip压缩
- 首屏SSR渲染

---

## 8. 监控与运维

### 8.1 监控体系

#### 8.1.1 系统监控

**指标:**
- CPU使用率
- 内存使用率
- 磁盘IO
- 网络IO
- 进程存活

**工具:** Prometheus + Grafana

#### 8.1.2 应用监控

**指标:**
- QPS/TPS
- 接口响应时间(P50/P95/P99)
- 错误率
- 慢查询
- JVM GC

**工具:** Spring Boot Actuator + Prometheus

#### 8.1.3 业务监控

**指标:**
- 用户注册量
- 活跃用户数
- 账户添加量
- 提醒发送成功率
- Token使用率

#### 8.1.4 日志监控

**工具:** ELK Stack
- Elasticsearch: 日志存储和检索
- Logstash: 日志收集和处理
- Kibana: 日志可视化

### 8.2 告警机制

**告警级别:**
- **P0(��急):** 系统宕机、数据丢失 -> 电话 + 短信 + 邮件
- **P1(严重):** 接口大量错误、数据库异常 -> 短信 + 邮件
- **P2(警告):** CPU/内存高、慢查询增多 -> 邮件
- **P3(提示):** 普通业务告警 -> 站内消息

**告警渠道:**
- 电话(OnCall值班)
- 短信
- 邮件
- 企业微信/钉钉机器人

### 8.3 部署架构

```
┌─────────────────────────────────────────────────────┐
│                     用户流量                         │
└──────────────────┬──────────────────────────────────┘
                   ↓
┌─────────────────────────────────────────────────────┐
│              DNS (阿里云DNS / Route53)               │
└──────────────────┬──────────────────────────────────┘
                   ↓
┌─────────────────────────────────────────────────────┐
│           WAF (Web应用防火墙 + DDoS防护)             │
└──────────────────┬───────────────────────���──────────┘
                   ↓
┌─────────────────────────────────────────────────────┐
│        SLB / ALB (负载均衡器 + SSL卸载)              │
└──────────────────┬──────────────────────────────────┘
                   ↓
┌─────────────────────────────────────────────────────┐
│         Kubernetes Cluster (K8s集群)                 │
│  ┌──────────────┐  ┌──────────────┐  ┌────────────┐│
│  │ API Gateway  │  │ Ingress      │  │ Service    ││
│  │   (Kong)     │  │ Controller   │  │ Mesh       ││
│  └──────────────┘  └──────────────┘  └────────────┘│
│                                                      │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐         │
│  │User-Svc  │  │Acct-Svc  │  │Bene-Svc  │  ...    │
│  │(Pod×3)   │  │(Pod×3)   │  │(Pod×2)   │         │
│  └──────────┘  └──────────┘  └──────────┘         │
└─────────────────────────────────────────────────────┘
                   ↓
┌─────────────────────────────────────────────────────┐
│              数据层 (RDS / Redis / OSS)              │
└─────────────────────────────────────────────────────┘
```

**部署说明:**
- 使用K8s进行容器编排
- 每个微服务至少2个Pod实例(高可用)
- 配置HPA(水平自动扩缩容)
- 配置健康检查(Liveness / Readiness)

### 8.4 CI/CD流程

```
代码提交 -> GitLab
    ↓
触发Pipeline
    ↓
代码检查(SonarQube)
    ↓
单元测试
    ↓
构建Docker镜像
    ↓
推送镜像仓库
    ↓
部署��测试环境
    ↓
自动化测试
    ↓
(人工审批)
    ↓
部署到预发环境
    ↓
(人工审批)
    ��
灰度发布到生产环境
    ↓
全量发布
```

---

## 9. 测试计划

### 9.1 单元测试

**覆盖率要求:** 核心业务代码 > 80%

**测试框架:**
- JUnit 5
- Mockito
- Spring Boot Test

### 9.2 集成测试

**测试内容:**
- 接口测试(Postman / RestAssured)
- 数据库集成测试
- Redis集成测试
- MQ消息测试

### 9.3 性能测试

**工具:** JMeter / Gatling

**测试场景:**
- 并发登录(1000并发)
- 账户查询(5000并发)
- 账户创建(500并发)

**指标要求:**
- TPS > 1000
- 响应时间 P95 < 500ms
- 错误率 < 0.1%

### 9.4 安全测试

**测试内容:**
- SQL注入测试
- XSS攻击测试
- CSRF攻击测试
- 敏感数据泄露测试
- 权限绕过测试

**工具:** OWASP ZAP / Burp Suite

### 9.5 压力测试

**目标:**
- 确定系统最大承载能���
- 验证系统在高负载下的稳定性
- 测试自动扩缩容机制

---

## 10. 项目里程碑

### 10.1 阶段一:MVP版本(2个月)

**目标:** 实现核心功能,可用于内部测试

**功能清单:**
- ✓ 用户注册、登录、认证
- ✓ 账户信息CRUD(支持银行卡、股票、基金)
- ✓ 数据AES-256加密存储
- ✓ 基础安全机制(JWT、密码策略)
- ✓ 审计日志

**交付物:**
- 后端API服务
- Web管理后台
- 接口文档
- 部署文档

### 10.2 阶段二:完善功能(2个月)

**目标:** 完善业务功能,准备公测

**功能清单:**
- ✓ 受益人管理
- ✓ 提醒机制(定时任务)
- ✓ 用户活跃度监测
- ✓ 移动端App(Flutter)
- ✓ 短信/邮件通知集成

**交付物:**
- iOS/Android App
- 完整的通知体系
- 用户使用手册

### 10.3 阶段三:高级功能(2个月)

**目标:** 实现差异化功能,正式上线

**功能清单:**
- ✓ 受益人继承机制(Token生成、顺序通知)
- ✓ 双因素认证(TOTP)
- ✓ 生物识别(Face ID / Touch ID)
- ✓ 账户信息导出(PDF加水印)
- ✓ 完善的活跃度预警体系

**交付物:**
- 正式版本1.0
- 运营数据看板
- 用户FAQ

### 10.4 阶段四:优化与运营(持续)

**目标:** 持续优化,提升用户体验

**工作内容:**
- 性能优化(响应时间、并发能力)
- 用户体验优化(UI/UX改进)
- 运营数据分析
- 新增账户类型支持
- 国际化(多语言)

---

## 11. 风险与应对

### 11.1 技术风险

| 风险 | 影响 | 应对措施 |
|-----|------|---------|
| 数据加密性能问题 | ��口响应慢 | 1. 使用硬件加密卡HSM<br>2. 异步加密<br>3. 缓存加密结果 |
| 数据库性能瓶颈 | 系统卡顿 | 1. 读写分离<br>2. 分库分表<br>3. 引入NoSQL |
| 高并发压力 | 系统崩溃 | 1. 负载均衡<br>2. 自动扩缩容<br>3. 限流熔断 |
| 第三方服务故障 | 功能不可用 | 1. 多厂商备份(短信、OSS)<br>2. 降级方案<br>3. 重试机制 |

### 11.2 业务风险

| 风险 | 影响 | 应对措施 |
|-----|------|---------|
| 死亡判定错误 | 法律纠纷 | 1. 完善的预警机制(多次提醒)<br>2. 申诉流程<br>3. 明确的免责条款 |
| 受益人冒领 | 信息泄露 | 1. 多重身份验证<br>2. Token一次性使用<br>3. 完整的审计日志 |
| 账户信息被盗 | 用户损失 | 1. 强加密<br>2. 异常登录检测<br>3. 操作二次验证 |

### 11.3 合规风险

| 风险 | 影响 | 应对措施 |
|-----|------|---------|
| 数据跨境问题 | 违法违规 | 1. 数据本地化存储<br>2. 咨询法律顾问<br>3. 合规审计 |
| 个人信息保护 | 被监管处罚 | 1. 符合《个人信息保护法》<br>2. 隐私政策完善<br>3. 数据最小化原则 |
| 继承权纠纷 | 法律诉讼 | 1. 明确定位为"信息传递平台"<br>2. 完善的免责条款<br>3. 保险对冲风险 |

---

## 12. 附录

### 12.1 错误码设计

| 错误码 | 说明 |
|-------|------|
| 200 | 成功 |
| 400 | 请求参数错误 |
| 401 | 未认证 |
| 403 | 无权限 / 需要二次验证 |
| 404 | 资源不存在 |
| 429 | 请求过于频繁 |
| 500 | 服务器内部错误 |
| 1001 | 手机号已注册 |
| 1002 | 验证码错误 |
| 1003 | 密码强度不够 |
| 1004 | 用户不存在 |
| 1005 | 密码错误 |
| 1006 | 账户已被锁定 |
| 2001 | 账户不存在 |
| 2002 | 账户类型不支持 |
| 2003 | 账户数量超过限制 |
| 3001 | 受益人数量超过限制(最��3个) |
| 3002 | 受益人已存在 |
| 3003 | Token已失效 |
| 3004 | Token已使用 |

### 12.2 系统配置示例

```yaml
# application.yml
server:
  port: 8080

spring:
  datasource:
    url: jdbc:mysql://localhost:3306/safebox?useSSL=true
    username: safebox_user
    password: ${DB_PASSWORD}
  redis:
    host: localhost
    port: 6379
    password: ${REDIS_PASSWORD}

security:
  jwt:
    secret: ${JWT_SECRET}
    expiration: 7200  # 2小时
  encryption:
    kek-id: ${KMS_KEY_ID}

notification:
  sms:
    provider: aliyun
    access-key: ${SMS_ACCESS_KEY}
    secret-key: ${SMS_SECRET_KEY}
  email:
    host: smtp.exmail.qq.com
    port: 465
    username: ${EMAIL_USERNAME}
    password: ${EMAIL_PASSWORD}

monitor:
  activity:
    default-threshold-days: 180
    alert-days: [30, 15, 7, 3]

inheritance:
  token:
    expiration-days: 30
    max-use-count: 1
    wait-days: 7  # 受益人响应等待期
```

### 12.3 数据字典

#### 账户类型(account_type)
- 1: 银行卡账户
- 2: 股票账户
- 3: 基金账户
- 4: 保险账户
- 5: 数字货币账户
- 6: 其他资产账户

#### 用户状态(status)
- 0: 禁用
- 1: 正常
- 2: 冻结

#### 死亡状态(death_status)
- 0: 活跃
- 1: 预警中
- 2: 疑似死亡
- 3: 已确认死亡

#### 受益人状态(beneficiary.status)
- 0: 待确认
- 1: 已确认
- 2: 已拒绝
- 3: 已失效

#### 提醒周期(reminder_cycle)
- weekly: 每周
- monthly: 每月
- quarterly: 每季度
- half-yearly: 每半年
- yearly: 每年
- custom: 自定义

---

## 13. 总结

本设计文档基于需求文档,从系统架构、数据库设计、接口设计、安全设计等多个维度,提供了电子保险箱系统的完整技术方案。

**核心设计原则:**
1. **安全第一:** 多层加密、多因素认证、审计日志
2. **高可用:** 微服务架构、容器化部署、自动扩缩容
3. **易扩展:** 模块化设计、服务解耦、插件化
4. **合规性:** 符合个人信息保护法、数据安全法

**关键技术亮点:**
- AES-256-GCM数据加密 + KMS密钥管理
- JWT + 2FA多因素认证
- 基于优先级的受益人继承机制
- 完善的用户活跃度监测和预警体系
- 微服务架构 + K8s容器编排

**后续工作:**
1. 进行详细的UI/UX设计
2. 搭建开发环境和CI/CD流程
3. 按阶段实施开发计划
4. 进行全面的测试和安全审计
5. 准备上线和运营

---

**文档版本历史:**
- v1.0 (2026-02-06): 初始版本,完成整体设计
