# NOTICE

## 本仓库是什么

`IvanXxxxyyuffff/hongguo-player` 是 [yangbin1322/hongguo-player](https://github.com/yangbin1322/hongguo-player) 的**镜像分发站**，仅用于提供下载入口与下载页，**不托管源代码**。

## 二进制来源

- 所有安装包均由 GitHub Actions（`.github/workflows/sync-upstream.yml`）从上游 Release 原样下载，**未重新打包、未修改、未加壳**。
- 每次同步都会逐个比对上游 Release 记录的 `sha256` digest，校验失败则同步中止。
- 当前文件的 SHA-256 见 [docs/versions.json](docs/versions.json) 与下载页校验表。

## 版权与授权

- 客户端由上游作者「洋滨」开发，版权归其所有。
- 上游仓库未声明开源许可证，本镜像**不主张任何权利**，也不对上游代码或二进制做任何授权声明。
- 若原作者认为本镜像不妥，请在本仓库提 Issue，会在确认后立即删除相关内容。

## 免责

- 本项目为非官方第三方客户端，与红果短剧官方无关。
- 仅供个人学习与技术交流使用，**免费分享，禁止倒卖**。
- 使用产生的任何后果由使用者自行承担。
