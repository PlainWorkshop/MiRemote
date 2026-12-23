# MiRemote 派生尺寸

由 `miremote-icon.preview.png`（1024px，带平台圆角）用 `sips -z N N` 缩出。

| 文件 | 用途 |
| --- | --- |
| icon-16 / 24 / 32 / 48.png | 列表图标、favicon、快捷方式（16 可读，24 起清晰） |
| icon-64 / 96 / 128.png | 常规界面、设置页 |
| icon-180 / 192.png | iOS App 图标 / Android xxxhdpi |
| icon-256 / 512 / 1024.png | 商店图标、启动图 |

可编辑源文件（改色/改形后重新出图）：

- `../../miremote-icon.svg` — 未裁圆角的方形画布
- `../../miremote-icon.preview.svg` — 带 224px 圆角的预览
- `../../layers/01-background.svg`、`02-m-white.svg`、`03-m-cyan.svg`
- `../variant-mono.png` — 全白单色版（去强调色），1024px
- `../spec.json` — 生成规格，改完用 author-icon 重生成