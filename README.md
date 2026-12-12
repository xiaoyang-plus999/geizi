# gezi

一个已经接好自动发布流水线的静态站点仓库。内容放在 `site/`，推到 `main` 即自动上线到 GitHub Pages。

```
gezi/
├─ site/                   ← 网站根目录（放你的 HTML/CSS/JS/图片）
│  └─ index.html
├─ .github/workflows/pages.yml   ← push 后自动部署
└─ publish.ps1             ← 首次发布脚本
```

## 发布

```powershell
cd D:\Documents\deepseek-harness\default-workspace\projects\gezi
.\publish.ps1
```

- 有 PAT（`GITHUB_TOKEN` 环境变量或 `.tmp\gh_token.txt`）：自动建仓库并推送。
- 没有：走 Git Credential Manager，浏览器弹一次授权，授权后自动完成。
- 也可以直接打开 GitHub Desktop → File → Add local repository → 选这个目录 → Publish repository。

发布后地址：`https://<用户名>.github.io/gezi/`（首次需在仓库 Settings → Pages 里把 Source 设为 GitHub Actions）。

## 换内容

把真实文件覆盖到 `site/` 下即可，`index.html` 是占位页，可以整个替换。