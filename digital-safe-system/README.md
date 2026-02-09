# 电子保险箱系统 (Digital Safe System)

## 项目概述

电子保险箱系统是一个完整的数字资产管理平台，帮助用户安全存储和管理各类账户信息，并支持受益人继承机制。

## 项目特性

### 核心功能
- ✅ 用户注册登录（手机号/邮箱）
- ✅ 双因素认证(2FA)
- ✅ 账户信息加密存储（AES-256-GCM）
- ✅ 受益人管理和验证
- ✅ 自动提醒机制
- ✅ 用户活动监测
- ✅ 继承触发机制
- ✅ 会员制度（4个等级）
- ✅ 在线支付（微信/支付宝/银联）
- ✅ 完整后台管理系统

### 技术栈

#### 后端
- Java 17
- Spring Boot 3.2.0
- Spring Cloud 2023.0.0
- Spring Security
- MyBatis-Plus 3.5.5
- MySQL 8.0
- Redis 7.x
- JWT认证

#### 前端
- **Web应用**: Vue 3 + TypeScript + Element Plus
- **小程序**: 微信小程序原生框架

#### 基础设施
- Docker + Kubernetes
- Kong Gateway
- Elasticsearch
- PostgreSQL（日志）
- OSS（对象存储）

## 项目结构

```
digital-safe-system/
├── backend/                    # 后端代码
│   ├── pom.xml                # 父POM文件
│   ├── common/                # 公共模块 ✅
│   ├── gateway/               # API网关
│   ├── user-service/          # 用户服务
│   ├── account-service/       # 账户服务
│   ├── beneficiary-service/   # 受益人服务
│   ├── reminder-service/      # 提醒服务
│   ├── monitor-service/       # 监测服务
│   ├── notification-service/  # 通知服务
│   ├── crypto-service/        # 加密服务
│   ├── log-service/           # 日志服务
│   ├── membership-service/    # 会员服务
│   ├── payment-service/       # 支付服务
│   └── admin-service/         # 后台管理服务
├── frontend/                   # 前端代码
│   ├── web-app/               # Web应用
│   └── miniprogram/           # 微信小程序
├── database/                   # 数据库脚本 ✅
│   ├── 01_init_main_tables.sql
│   ├── 02_init_main_tables_part2.sql
│   ├── 03_init_main_tables_part3.sql
│   ├── 04_init_membership_tables.sql
│   ├── 05_init_admin_tables_part1.sql
│   ├── 06_init_admin_tables_part2.sql
│   ├── 07_init_admin_tables_part3.sql
│   ├── 08_init_data.sql
│   └── README.md
└── docs/                       # 文档目录
    ├── 后台管理系统-需求文档.md
    ├── 后台管理系统-设计文档.md
    ├── 会员制度补充设计.md
    └── 会员制度系统架构图.md
```

## 当前进度

### ✅ 已完成
1. **数据库设计**
   - 38张表的完整SQL脚本
   - 主系统表（14张）
   - 会员系统表（6张）
   - 后台管理系统表（18张）
   - 初始数据（会员等级、角色权限、超级管理员）

2. **后端公共模块**
   - 统一响应结果类（Result）
   - 分页响应类（PageResult）
   - 业务异常类（BusinessException）
   - 全局异常处理器
   - JWT工具类
   - AES-256-GCM加密工具类
   - 响应状态码枚举

### 🔄 进行中
3. **后端微服务开发**
   - Common模块基础代码 ✅
   - 各微服务实现中...

### 📋 待开发
4. **前端应用**
   - Web应用（Vue 3）
   - 微信小程序

5. **部署配置**
   - Docker配置
   - Kubernetes配置
   - Nginx配置

## 数据库设计

### 主系统表（14张）
- t_user - 用户表
- t_account - 账户信息表
- t_beneficiary - 受益人表
- t_account_beneficiary - 账户-受益人关联表
- t_reminder_config - 提醒配置表
- t_reminder_log - 提醒记录表
- t_user_activity - 用户活动监测表
- t_inheritance_trigger - 继承触发记录表
- t_inheritance_notification - 继承通知记录表
- t_account_access_log - 账户访问记录表
- t_data_change_history - 数据变更历史表
- t_system_config - 系统配置表
- t_attachment - 附件表
- t_operation_log - 操作日志表

### 会员系统表（6张）
- t_membership_level - 会员等级表
- t_user_membership - 用户会员信息表
- t_membership_order - 会员订单表
- t_payment_record - 支付记录表
- t_membership_expiry_reminder - 会员到期提醒表
- t_api_key - API密钥表

### 后台管理系统表（18张）
- t_admin - 管理员表
- t_admin_role - 角色表
- t_admin_permission - 权限表
- t_admin_role_rel - 管理员-角色关联表
- t_role_permission_rel - 角色-权限关联表
- t_admin_operation_log - 管理员操作日志表
- t_work_order - 工单表
- t_work_order_reply - 工单回复表
- t_announcement - 公告表
- t_coupon - 优惠券表
- t_user_coupon - 用户优惠券表
- t_system_notification - 系统通知表
- t_statistics - 数据统计表
- t_system_monitor - 系统监控表
- t_system_alert - 系统告警表
- t_backup_record - 数据备份记录表
- t_marketing_campaign - 营销活动表
- t_user_feedback - 用户反馈表

## 会员等级

| 等级 | 价格 | 账户数 | 受益人 | 存储空间 | 特色功能 |
|------|------|--------|--------|----------|----------|
| 免费版 | ¥0 | 5个 | 1个 | 100MB | 基础功能 |
| 基础会员 | ¥99/年 | 20个 | 2个 | 1GB | 数据导出 |
| 高级会员 | ¥299/年 | 100个 | 3个 | 10GB | API访问 |
| 终身会员 | ¥1999 | 无限 | 5个 | 100GB | 所有功能 |

## 快速开始

### 1. 数据库初始化

```bash
cd database
# 按顺序执行SQL脚本
mysql -u root -p < 01_init_main_tables.sql
mysql -u root -p < 02_init_main_tables_part2.sql
mysql -u root -p < 03_init_main_tables_part3.sql
mysql -u root -p < 04_init_membership_tables.sql
mysql -u root -p < 05_init_admin_tables_part1.sql
mysql -u root -p < 06_init_admin_tables_part2.sql
mysql -u root -p < 07_init_admin_tables_part3.sql
mysql -u root -p < 08_init_data.sql
```

### 2. 后端服务启动

```bash
cd backend
# 编译项目
mvn clean install

# 启动各个微服务（示例）
cd user-service
mvn spring-boot:run
```

### 3. 前端应用启动

#### Web应用
```bash
cd frontend/web-app
npm install
npm run dev
```

#### 微信小程序
使用微信开发者工具打开 `frontend/miniprogram` 目录

## 默认账户

### 超级管理员
- 用户名: `admin`
- 密码: `Admin@123456`

## API文档

启动后访问: `http://localhost:8080/doc.html`

## 安全特性

1. **数据加密**: AES-256-GCM加密算法
2. **密码存储**: BCrypt哈希 + 随机盐值
3. **身份认证**: JWT Token
4. **双因素认证**: TOTP算法
5. **权限控制**: RBAC权限模型
6. **接口限流**: 防止恶意攻击
7. **SQL注入防护**: MyBatis-Plus参数化查询
8. **XSS防护**: 输入输出过滤

## 性能优化

1. **数据库**: 主从复制、读写分离
2. **缓存**: Redis缓存热点数据
3. **CDN**: 静态资源加速
4. **负载均衡**: Kubernetes自动扩缩容
5. **异步处理**: 消息队列处理耗时操作

## 开发规范

1. **代码规范**: 阿里巴巴Java开发手册
2. **Git提交**: Conventional Commits规范
3. **API设计**: RESTful API规范
4. **文档注释**: JavaDoc + Swagger注解

## 许可证

本项目仅供学习和参考使用

## 联系方式

如有问题，请提交Issue或联系开发团队

---

**创建时间**: 2026-02-06
**版本**: v1.0.0
**状态**: 开发中
