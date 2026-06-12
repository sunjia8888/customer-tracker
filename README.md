# 客户进度跟进表 — 云端协作版

> V2.1.4 内部增强版 | 单文件 HTML/CSS/JS 架构

## 访问地址

```
https://customer-tracker-d8e1evycd708f16-1436789757.tcloudbaseapp.com
```

## 技术架构

| 层 | 技术 |
|----|------|
| 前端 | 单文件 HTML/CSS/JS（零外部依赖） |
| 数据库 | Supabase PostgreSQL (REST API + RLS) |
| 托管 | 腾讯云 CloudBase 静态托管 |
| 认证 | SHA256 密码哈希 + 数据库账号表 |

## 核心功能

- **11 步信贷流程追踪**：预约开户 → 已开户 → 预约下户 → 已下户 → 提交审批 → 补件中 → 已审批 → 已签约 → 已入押 → 已放款 / 已拒绝
- **三级权限体系**：总控(super) → 控制(deputy) → 子账号(sub)
- **行内编辑**：点击单元格直接修改，失焦自动保存
- **快捷筛选**：今日需跟进 / 已逾期 / 本周跟进
- **状态分布柱状图**：点击柱状图联动筛选
- **CSV 导入/导出**：导入前预览，支持筛选结果导出
- **回收站**：软删除，支持单条恢复
- **操作日志**：增删改完整记录
- **账号管理**：总控/控制可管理下级账号
- **安全特性**：SHA256 哈希、登录限流(5次错锁10分钟)、1小时自动退出
- **CloudBase 注入防护**：CSS + JS MutationObserver 双保险清理

## 快捷键

| 按键 | 功能 |
|------|------|
| Cmd/Ctrl + K | 聚焦搜索 |
| Cmd/Ctrl + N | 新增记录 |
| Esc | 关闭弹窗 |

## 文件说明

| 文件 | 说明 |
|------|------|
| `index.html` | 完整应用（V2.1.4） |
| `建表SQL.sql` | Supabase 建表脚本（3张表 + RLS 策略 + 索引 + 默认账号） |
| `使用说明.md` | 详细使用文档 |

## 部署

### 数据库

在 Supabase SQL Editor 中执行 `建表SQL.sql`（可重复执行，使用 `IF NOT EXISTS` 和 `DROP POLICY IF EXISTS`）。

### 前端

1. 上传 `index.html` 到 CloudBase 静态托管
2. 配置根路径重定向到最新版本目录

## 版本历史

- **V2.1.4**（当前稳定版）：CloudBase 注入全面清理（CSS + JS MutationObserver 双保险）
- V2.1.3：CloudBase 测试域名 CSS 隐藏
- V2.1.2：全局防花屏 CSS 保险
- V2.1.1：safeHighlight 搜索高亮 + 防花屏修复
- V2.1：内部增强版（账号管理、操作日志、快捷筛选）
- V2：云端协作版（Supabase 迁移）
- V1：本地单机版

## License

Internal use. All rights reserved.
