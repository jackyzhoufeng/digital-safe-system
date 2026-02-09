package com.digitalsafe.common.response;

import lombok.AllArgsConstructor;
import lombok.Getter;

/**
 * 响应状态码枚举
 */
@Getter
@AllArgsConstructor
public enum ResultCode {

    // 成功
    SUCCESS(200, "操作成功"),

    // 客户端错误 4xx
    BAD_REQUEST(400, "请求参数错误"),
    UNAUTHORIZED(401, "未授权，请先登录"),
    FORBIDDEN(403, "没有权限访问该资源"),
    NOT_FOUND(404, "请求的资源不存在"),
    METHOD_NOT_ALLOWED(405, "请求方法不允许"),
    CONFLICT(409, "资源冲突"),
    VALIDATION_ERROR(422, "参数校验失败"),
    TOO_MANY_REQUESTS(429, "请求过于频繁，请稍后再试"),

    // 服务端错误 5xx
    INTERNAL_SERVER_ERROR(500, "服务器内部错误"),
    SERVICE_UNAVAILABLE(503, "服务暂时不可用"),

    // 业务错误 1xxx
    USER_NOT_FOUND(1001, "用户不存在"),
    USER_ALREADY_EXISTS(1002, "用户已存在"),
    USER_DISABLED(1003, "用户已被禁用"),
    USER_LOCKED(1004, "用户已被锁定"),
    WRONG_PASSWORD(1005, "密码错误"),
    PASSWORD_NOT_MATCH(1006, "两次输入的密码不一致"),
    OLD_PASSWORD_ERROR(1007, "原密码错误"),
    MOBILE_ALREADY_EXISTS(1008, "手机号已存在"),
    EMAIL_ALREADY_EXISTS(1009, "邮箱已存在"),
    LOGIN_FAILED(1010, "登录失败"),
    TWO_FACTOR_REQUIRED(1011, "需要双因素认证"),
    TWO_FACTOR_CODE_ERROR(1012, "双因素认证码错误"),

    // 账户相关 2xxx
    ACCOUNT_NOT_FOUND(2001, "账户不存在"),
    ACCOUNT_LIMIT_EXCEEDED(2002, "账户数量已达上限"),
    ACCOUNT_ACCESS_DENIED(2003, "无权访问该账户"),

    // 受益人相关 3xxx
    BENEFICIARY_NOT_FOUND(3001, "受益人不存在"),
    BENEFICIARY_LIMIT_EXCEEDED(3002, "受益人数量已达上限"),
    BENEFICIARY_ALREADY_EXISTS(3003, "受益人已存在"),
    BENEFICIARY_VERIFICATION_FAILED(3004, "受益人验证失败"),

    // 会员相关 4xxx
    MEMBERSHIP_NOT_FOUND(4001, "会员信息不存在"),
    MEMBERSHIP_EXPIRED(4002, "会员已过期"),
    MEMBERSHIP_INSUFFICIENT_PRIVILEGE(4003, "会员权益不足"),
    MEMBERSHIP_UPGRADE_NOT_ALLOWED(4004, "不允许降级会员"),

    // 订单相关 5xxx
    ORDER_NOT_FOUND(5001, "订单不存在"),
    ORDER_ALREADY_PAID(5002, "订单已支付"),
    ORDER_CANCELLED(5003, "订单已取消"),
    ORDER_EXPIRED(5004, "订单已过期"),

    // 支付相关 6xxx
    PAYMENT_FAILED(6001, "支付失败"),
    PAYMENT_TIMEOUT(6002, "支付超时"),
    PAYMENT_ALREADY_EXISTS(6003, "支付记录已存在"),
    REFUND_FAILED(6004, "退款失败"),

    // 文件相关 7xxx
    FILE_UPLOAD_FAILED(7001, "文件上传失败"),
    FILE_SIZE_EXCEEDED(7002, "文件大小超过限制"),
    FILE_TYPE_NOT_ALLOWED(7003, "文件类型不允许"),
    FILE_NOT_FOUND(7004, "文件不存在"),
    STORAGE_LIMIT_EXCEEDED(7005, "存储空间不足"),

    // 权限相关 8xxx
    PERMISSION_DENIED(8001, "权限不足"),
    TOKEN_INVALID(8002, "Token无效"),
    TOKEN_EXPIRED(8003, "Token已过期"),
    TOKEN_NOT_FOUND(8004, "Token不存在"),

    // 系统配置相关 9xxx
    CONFIG_NOT_FOUND(9001, "配置不存在"),
    CONFIG_INVALID(9002, "配置无效");

    private final Integer code;
    private final String message;
}
