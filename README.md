# 诗路诗词学习

鸿蒙原生（HarmonyOS NEXT）诗词学习应用：浏览 → 搜索 → 详情译注 → 笔记 → 收藏 → 打卡 → 测验 → 错题 → 统计。

## 运行环境

| 项 | 要求 |
|----|------|
| IDE | DevEco Studio 6.0 及以上 |
| SDK | HarmonyOS NEXT API 12（compatibleSdkVersion 6.0.0(20) / runtimeOS=HarmonyOS） |
| 语言 | ArkTS / ArkUI（Stage 模型） |
| 设备 | 手机 / 平板模拟器或真机 |
| Node | 随 DevEco 自带 hvigor（modelVersion 6.0.0） |

## 打开与运行

1. 用 DevEco Studio 打开本目录（`PoetryStudy`）
2. 等待 ohpm / hvigor 同步完成
3. 选择目标设备（模拟器或真机）→ Run
4. 首次启动自动完成：RDB 建表、预置 34 首诗词、Preferences 初始化

## 构建配置对齐说明

本项目配置已与可正常同步的模板工程 `D:\Software\DevEco\DevecoProject` 对齐：

- `modelVersion`：oh-package.json5 / hvigor/hvigor-config.json5 / oh-package-lock.json5 均为 **6.0.0**
- `compatibleSdkVersion` / `targetSdkVersion`：**6.0.0(20)**，`runtimeOS: HarmonyOS`
- `entry/build-profile.json5`：targets 含 default + ohosTest
- `module.json5`：home action 为 `ohos.want.action.home`，权限含 INTERNET
- 已补 `code-linter.json5`、`.gitignore`、`local.properties`、layered_image 图标资源

## 预置数据说明

- 种子数据源：`entry/src/main/ets/service/InitDataService.ets`（34 首，含原文/注释/译文）
- 播种策略：`first_init` Preferences 标记 + `COUNT(*)` 双检查，幂等不重复插入
- 手动重置：个人中心 → 清空全部数据（业务表清空 + first_init 置 false，**poem 预置数据保留**）
- 注意：清空数据后 poem 不会被删除，因此不会自动重播种子；若需重新播种，可卸载重装应用

## 权限说明

| 权限 | 用途 | 申请时机 |
|------|------|---------|
| ohos.permission.INTERNET | 网络访问能力预留 | 无需动态申请 |

- module.json5 已声明 requestPermissions
- 应用不涉及跨设备同步，无需任何运行时权限

## 评分点自查

见 `doc/评分点自查.md`（必做 9 项全完成；截图待模拟器补充）。

## 相关文档

- `doc/项目结构.md` — 目录、状态管理、路由
- `doc/数据库设计.md` — 8 表 DDL、关键 SQL、事务策略
- `doc/评分点自查.md` — 评分对照与风险说明
- `doc/测试用例表.md` — 42 条测试用例（含空态/幂等/清空数据）
## 已知限制与风险

1. **运行证据**：模拟器/真机截图与录屏需在安装 DevEco Studio 后补充，当前仓库仅含源码与文档
2. **从错题重练**：当前实现为跳转测验页生成新卷（10 题混合），未单独实现"仅错题题干"的组卷模式（错题条目内可查看题干/答案）
3. **种子数据重播**：清空业务数据不删 poem，因此无需/不会自动重播（避免 ID 漂移导致今日推荐取模变化）

## 代码结构（速览）

```
entry/src/main/ets/
├── entryability/   EntryAbility 初始化链
├── pages/          13 页面（首页/列表/详情/收藏/打卡/测验/回顾/结果/记录/错题/搜索/笔记/我的）
├── components/     6 组件（@Prop/@Link/@Builder 覆盖）
├── model/          9 模型（DatabaseHelper + 8 业务，JOIN/统计/分页）
├── service/        1 服务（InitDataService）
├── entity/         7 实体
└── common/         6 工具（Constant/Preferences/Date/Id/Toast/Logger）
```
