# SONGSELECT PETS 网站部署指南

> 最后更新：2026-04-16

---

## 目录

1. [准备 GitHub 仓库](#1-准备-github-仓库)
2. [部署方案](#2-部署方案)
   - [方案 A：自有服务器 + Nginx](#方案-a自有服务器--nginx)
   - [方案 B：Cloudflare Pages（推荐）](#方案-bcloudflare-pages推荐)
   - [方案 C：Vercel](#方案-cvercel)
   - [方案 D：Netlify](#方案-dnetlify)
3. [绑定域名与 HTTPS](#3-绑定域名与-https)
4. [Decap CMS 博客后台配置](#4-decap-cms-博客后台配置)
5. [写文章的方法](#5-写文章的方法)
6. [日常维护](#6-日常维护)
7. [常见问题](#7-常见问题)

---

## 1. 准备 GitHub 仓库

无论选哪种部署方案，都建议先把代码放到 GitHub。这样部署平台可以自动同步代码，更新网站只需 `git push`。

### 1.1 注册 GitHub

1. 打开 [github.com](https://github.com)，点右上角 `Sign up`
2. 填写邮箱、密码、用户名，完成验证
3. 免费账号够用，不用付费

### 1.2 创建仓库

1. 登录 GitHub，点右上角 `+` → `New repository`
2. 填写信息：
   - **Repository name**: `songselectpets`
   - **Description**: `SONGSELECT PETS official website`
   - **Public**（选这个，免费账号配合 Pages 使用）
   - **不要勾选** Add a README（我们已有文件）
3. 点 `Create repository`

### 1.3 推送代码

在服务器上执行（把 `你的用户名` 换成你的 GitHub 用户名）：

```bash
cd /root/.openclaw/workspace/pet-store

# 初始化 Git
git init
git add -A
git commit -m "initial commit"

# 关联 GitHub 仓库
git remote add origin https://github.com/你的用户名/songselectpets.git
git branch -M main
git push -u origin main
```

> **第一次推送需要认证：**
> GitHub 不再支持密码登录，需要使用 **Personal Access Token**：
> 1. GitHub → 点头像 → Settings → Developer settings → Personal access tokens → Tokens (classic)
> 2. 点 `Generate new token (classic)`
> 3. Note 随便填，Expiration 选 `No expiration`
> 4. 勾选 `repo` 权限
> 5. 点 `Generate token`，复制 token
> 6. `git push` 时用户名填 GitHub 用户名，密码填 token

### 1.4 后续更新代码

以后修改了文件，只需要：

```bash
cd /root/.openclaw/workspace/pet-store
git add -A
git commit -m "更新了xxx"
git push
```

如果部署平台配了自动部署，push 后网站会自动更新。

---

## 2. 部署方案

### 方案 A：自有服务器 + Nginx

> 适合：有自己的服务器、想完全掌控、有运维经验

#### A.1 安装 Nginx

**Ubuntu / Debian：**
```bash
apt update
apt install nginx -y
systemctl enable nginx
systemctl start nginx
```

**CentOS / RHEL：**
```bash
yum install epel-release -y
yum install nginx -y
systemctl enable nginx
systemctl start nginx
```

装完后访问 `http://你的服务器IP`，应该能看到 Nginx 欢迎页。

#### A.2 上传网站文件

```bash
mkdir -p /var/www/songselectpets
cp -r /root/.openclaw/workspace/pet-store/* /var/www/songselectpets/
chown -R nginx:nginx /var/www/songselectpets
chmod -R 755 /var/www/songselectpets
```

如果你的文件在本地电脑，用 `scp` 上传：

```bash
scp -r ./pet-store/* root@你的服务器IP:/var/www/songselectpets/
```

Windows 用户可以用 [WinSCP](https://winscp.net) 图形界面。

#### A.3 配置 Nginx

```bash
vim /etc/nginx/conf.d/songselectpets.conf
```

写入（把 `songselectpets.com` 换成你的域名）：

```nginx
server {
    listen 80;
    server_name songselectpets.com www.songselectpets.com;

    root /var/www/songselectpets;
    index index.html;

    # 启用 gzip 压缩
    gzip on;
    gzip_types text/css text/html application/javascript application/json image/svg+xml;

    location / {
        try_files $uri $uri/ /index.html;
    }

    # 静态资源缓存 30 天
    location ~* \.(css|js|jpg|jpeg|png|gif|ico|svg|woff|woff2)$ {
        expires 30d;
        add_header Cache-Control "public, immutable";
    }

    # Decap CMS 后台
    location /admin/ {
        try_files $uri /admin/index.html;
    }
}
```

测试并重启：

```bash
nginx -t
systemctl reload nginx
```

#### A.4 优点和缺点

| 优点 | 缺点 |
|------|------|
| 完全掌控，想怎么配怎么配 | 需要自己维护服务器 |
| 没有平台限制 | 需要自己搞 HTTPS 和 CDN |
| 适合有运维经验的人 | 费用：服务器月租 30-200 元 |

---

### 方案 B：Cloudflare Pages（推荐）

> 适合：不想管服务器、想要免费 + 全球 CDN + 自动 HTTPS、面向海外客户

Cloudflare Pages 是免费的静态网站托管服务，**自带全球 CDN 加速和免费 HTTPS**，部署后全世界访问都快。

#### B.1 注册 Cloudflare

1. 打开 [dash.cloudflare.com](https://dash.cloudflare.com)，注册账号（免费）
2. 登录后在左侧菜单找到 `Workers & Pages`

#### B.2 创建 Pages 项目

1. 点 `Create application` → `Pages` → `Connect to Git`
2. 授权 Cloudflare 访问你的 GitHub
3. 选择 `songselectpets` 仓库，点 `Begin setup`
4. 配置构建：
   - **Project name**: `songselectpets`（会变成 `songselectpets.pages.dev` 的子域名）
   - **Production branch**: `main`
   - **Build command**: `npm install marked && bash build-blog.sh`
   - **Build output directory**: `.`（根目录，留空或填 `.`）
5. 点 `Save and Deploy`

等 1-2 分钟，部署完成后会给你一个网址，类似 `https://songselectpets.pages.dev`。

#### B.3 自定义域名

1. 进入 Pages 项目 → `Custom domains` → `Set up a custom domain`
2. 输入你的域名（如 `songselectpets.com`）
3. Cloudflare 会自动配置 DNS 和 HTTPS

> **如果你的域名不在 Cloudflare 管理：**
> 先把域名的 DNS 服务器改成 Cloudflare 给的（在 Cloudflare → Websites → Add a site 会提示），然后等 DNS 生效。

#### B.4 自动部署

配好后，每次你往 GitHub push 代码，Cloudflare 会自动：
1. 拉取最新代码
2. 运行构建命令（如果有）
3. 部署新版本

你什么都不用做，push 就上线。

#### B.5 优点和缺点

| 优点 | 缺点 |
|------|------|
| **完全免费** | 需要 GitHub 账号 |
| 全球 CDN，国内国外都快 | 国内访问偶尔不稳定（可绑自定义域名解决） |
| 自动 HTTPS，不用操心 | 构建时间上限 20 分钟（够用） |
| 自动部署，push 就上线 | 免费版每月 500 次构建 |
| 自带 DDoS 防护 | — |

---

### 方案 C：Vercel

> 适合：和 Cloudflare Pages 类似，界面更友好，对 Next.js 等框架支持好

#### C.1 注册 Vercel

1. 打开 [vercel.com](https://vercel.com)，点 `Sign Up` → 用 GitHub 账号登录
2. 登录后点 `Add New...` → `Project`

#### C.2 导入项目

1. 选择 `songselectpets` 仓库，点 `Import`
2. 配置：
   - **Framework Preset**: `Other`
   - **Build Command**: `npm install marked && bash build-blog.sh`
   - **Output Directory**: `.`（或留空）
3. 点 `Deploy`

等 1 分钟部署完成，给你一个网址 `songselectpets.vercel.app`。

#### C.3 自定义域名

1. 进入项目 → `Settings` → `Domains`
2. 添加你的域名
3. 按提示到你的 DNS 管理后台添加 CNAME 记录

#### C.4 优点和缺点

| 优点 | 缺点 |
|------|------|
| 免费（Hobby 计划） | 国内访问速度一般 |
| 界面简洁好用 | 免费版有带宽限制（100GB/月，够用） |
| 自动部署 | — |
| 预览部署（每个 PR 自动生成预览链接） | — |

---

### 方案 D：Netlify

> 适合：和 Cloudflare Pages / Vercel 类似，对 Decap CMS 集成最好

#### D.1 注册 Netlify

1. 打开 [netlify.com](https://www.netlify.com)，用 GitHub 账号登录
2. 点 `Add new site` → `Import an existing project`

#### D.2 导入项目

1. 选择 `songselectpets` 仓库
2. 配置：
   - **Build command**: `npm install marked && bash build-blog.sh`
   - **Publish directory**: `.`
3. 点 `Deploy`

部署完成后给你一个随机网址，如 `https://fluffy-biscuit-123456.netlify.app`。

#### D.3 自定义域名

1. 进入项目 → `Domain management` → `Add custom domain`
2. 输入你的域名
3. 按提示配置 DNS（Netlify 会告诉你怎么填）

#### D.4 优点和缺点

| 优点 | 缺点 |
|------|------|
| 免费（100GB 带宽/月） | 国内访问速度一般 |
| 和 Decap CMS 集成最方便（自带 Identity + Git Gateway） | 免费版构建时间有限 |
| 自动部署 | — |
| 表单处理（不用 Formspree 也能用） | — |

---

## 3. 绑定域名与 HTTPS

### 3.1 购买域名

推荐平台：
- 国内：[阿里云万网](https://wanwang.aliyun.com)、[腾讯云](https://cloud.tencent.com/product/dns)
- 国外：[Namecheap](https://www.namecheap.com)、[Cloudflare Registrar](https://www.cloudflare.com/products/registrar/)（域名最便宜）

### 3.2 DNS 解析

到你的域名管理后台，添加记录：

**如果用 Cloudflare Pages / Vercel / Netlify：**
- 按照平台提示添加 `CNAME` 记录即可

**如果用自有服务器：**

| 类型 | 主机记录 | 记录值 |
|------|---------|--------|
| A    | @       | 你的服务器 IP |
| A    | www     | 你的服务器 IP |

等几分钟到几小时生效。验证：

```bash
ping songselectpets.com
```

### 3.3 HTTPS

| 部署方案 | HTTPS |
|---------|-------|
| Cloudflare Pages | ✅ 自动，不用操心 |
| Vercel | ✅ 自动，不用操心 |
| Netlify | ✅ 自动，不用操心 |
| 自有服务器 | 需要手动配置 ↓ |

**自有服务器开启 HTTPS：**

```bash
# 安装 Certbot
apt install certbot python3-certbot-nginx -y    # Ubuntu
# yum install certbot python3-certbot-nginx -y  # CentOS

# 申请证书
certbot --nginx -d songselectpets.com -d www.songselectpets.com

# 按提示操作：输入邮箱 → 同意条款 → 选 2 强制 HTTPS
```

自动续期验证：

```bash
certbot renew --dry-run
```

没报错就说明自动续期配置好了。

---

## 4. Decap CMS 博客后台配置

Decap CMS 让你在浏览器里写文章，保存到 GitHub，然后自动构建生成网页。

### 4.1 选择 OAuth 方案

| 部署平台 | 推荐方案 |
|---------|---------|
| Netlify | Netlify Identity（最简单） |
| Cloudflare Pages | GitHub OAuth App（需要自己配） |
| Vercel | GitHub OAuth App |
| 自有服务器 | GitHub OAuth App |

### 4.2 方案一：Netlify Identity（Netlify 用户）

1. 在 Netlify 后台进入你的项目
2. `Site settings` → `Identity` → 点 `Enable Identity`
3. `Identity` → `Services` → `Git Gateway` → `Enable Git Gateway`
4. `Identity` → `Settings` → `Registration` → 选 `Invite only`
5. 点 `Invite users` → 输入你的邮箱 → 去邮箱接受邀请并设密码

修改 `admin/config.yml`：

```yaml
backend:
  name: git-gateway
  branch: main
```

然后 push 到 GitHub，Netlify 自动部署。访问 `https://你的域名/admin/` 就能登录。

### 4.3 方案二：GitHub OAuth App（Cloudflare / Vercel / 自有服务器）

#### 步骤 1：创建 GitHub OAuth App

1. GitHub → 点头像 → Settings → Developer settings → OAuth Apps
2. 点 `New OAuth App`
3. 填写：
   - **Application name**: `SONGSELECT PETS CMS`
   - **Homepage URL**: `https://你的域名`
   - **Authorization callback URL**: `https://你的域名/admin/`
4. 点 `Register application`
5. 拿到 **Client ID**（页面上直接显示）
6. 点 `Generate a new client secret`，拿到 **Client Secret**

#### 步骤 2：部署 OAuth 代理

你需要一个代理服务来处理 OAuth 登录流程。用现成的方案：

**方式 A：用 cloudflare-pages-oauth（Cloudflare Pages 用户推荐）**

1. 在你的 Cloudflare Pages 项目中创建 `functions/api/callback.js`：

```javascript
export async function onRequest(context) {
  const { request, env } = context;
  const url = new URL(request.url);
  const code = url.searchParams.get('code');
  
  const response = await fetch('https://github.com/login/oauth/access_token', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', 'Accept': 'application/json' },
    body: JSON.stringify({
      client_id: env.GITHUB_CLIENT_ID,
      client_secret: env.GITHUB_CLIENT_SECRET,
      code,
    }),
  });
  
  const data = await response.json();
  
  return new Response(`<script>
    window.opener.postMessage('authorization:github:success:' + JSON.stringify(${JSON.stringify(data)}), '*');
    window.close();
  </script>`, { headers: { 'Content-Type': 'text/html' } });
}
```

2. 在 Cloudflare Pages → Settings → Environment variables 添加：
   - `GITHUB_CLIENT_ID` → 你的 Client ID
   - `GITHUB_CLIENT_SECRET` → 你的 Client Secret

**方式 B：用现成的第三方 OAuth 服务**

最简单的办法：用 [staticman](https://staticman.net) 或 [nicedoc.io](https://nicedoc.io) 提供的 OAuth 代理。或者在 GitHub 搜索 `decap cms oauth` 找到别人部署好的公共代理。

> ⚠️ 公共 OAuth 代理存在安全隐患，生产环境建议自己部署。

#### 步骤 3：修改 config.yml

```yaml
backend:
  name: github
  repo: 你的用户名/songselectpets
  branch: main
  base_url: https://你的OAuth代理地址
```

### 4.4 验证 CMS

访问 `https://你的域名/admin/`（或 Netlify 地址），应该能看到 Decap CMS 登录界面。登录成功后就能在浏览器里管理文章了。

---

## 5. 写文章的方法

### 方法 A：通过 Decap CMS 后台（推荐）

1. 访问 `https://你的域名/admin/`
2. 登录
3. 点 `Blog Articles` → `New Blog Article`
4. 填写标题、日期、描述、标签
5. 用富文本编辑器写正文（支持加粗、列表、图片等）
6. 点 `Publish` → 文章自动保存到 GitHub

**发布后需要构建 HTML：**

CMS 保存的是 `.md` 文件，需要运行 `build-blog.sh` 生成网页。如果你的部署平台配了自动构建（见下方），这步是自动的。

### 方法 B：直接在服务器上写

```bash
cd /var/www/songselectpets/blog
vim 2026-04-20-my-new-article.md
```

写入内容：

```markdown
---
title: "你的文章标题"
date: 2026-04-20
description: "文章简介，显示在列表页"
tags:
  - 标签1
  - 标签2
---

# 你的文章标题

正文内容，支持 Markdown 格式...

## 二级标题

更多内容...
```

保存后运行构建：

```bash
cd /var/www/songselectpets
bash build-blog.sh
```

### 方法 C：在本地写，push 到 GitHub 自动部署

1. 本地 clone 仓库
2. 在 `blog/` 目录下新建 `.md` 文件
3. `git add` → `git commit` → `git push`
4. 部署平台自动拉取 + 构建 + 上线

### 自动构建配置

在仓库根目录创建 `.github/workflows/build.yml`：

```yaml
name: Build Blog
on:
  push:
    paths:
      - 'blog/**/*.md'
      - 'blog/**/*.yaml'

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: 20
      - run: npm install marked
      - run: bash build-blog.sh
      - uses: stefanzweifel/git-auto-commit-action@v5
        with:
          commit_message: "auto build blog"
```

这样每次 CMS 发布或 push 新文章，GitHub 会自动生成 HTML，部署平台再自动部署。

### 文章格式说明

每篇文章开头必须有 **front matter**（用 `---` 包裹的元数据）：

| 字段 | 是否必填 | 说明 |
|------|---------|------|
| `title` | ✅ 必填 | 文章标题 |
| `date` | ✅ 必填 | 发布日期，格式 `YYYY-MM-DD` |
| `description` | 选填 | 文章简介，显示在博客列表页 |
| `tags` | 选填 | 标签列表，每个一行，前面加 `- ` |
| `image` | 选填 | 特色图片路径（如 `images/xxx.jpg`） |

正文支持标准 Markdown 语法：标题、加粗、斜体、列表、链接、图片、引用等。

---

## 6. 日常维护

### 更新网站内容

```bash
# 进入网站目录
cd /root/.openclaw/workspace/pet-store

# 修改文件后
git add -A
git commit -m "更新说明"
git push
# 部署平台自动更新网站
```

### 更新后手动同步到服务器（仅自有服务器方案）

```bash
cd /var/www/songselectpets
git pull
# 如果有新文章
bash build-blog.sh
```

### 查看 Nginx 日志（仅自有服务器方案）

```bash
tail -f /var/log/nginx/access.log    # 访问日志
tail -f /var/log/nginx/error.log     # 错误日志
```

### Nginx 常用命令

```bash
nginx -t                  # 检查配置语法
systemctl reload nginx    # 重载配置（不中断服务）
systemctl restart nginx   # 重启 Nginx
systemctl status nginx    # 查看运行状态
```

### SSL 证书续期（仅自有服务器方案）

Certbot 会自动续期，手动续期：

```bash
certbot renew
```

---

## 7. 常见问题

### Q: 访问网站显示 403 Forbidden

```bash
chown -R nginx:nginx /var/www/songselectpets
chmod -R 755 /var/www/songselectpets
```

### Q: 访问网站显示 Nginx 默认页

```bash
nginx -t
cat /etc/nginx/conf.d/songselectpets.conf
# 确认 root 指向正确的目录
```

### Q: 域名解析后访问不了

```bash
# 检查 DNS 是否生效
nslookup songselectpets.com

# 检查防火墙
ufw allow 80/tcp    # Ubuntu
ufw allow 443/tcp
# 或 CentOS
firewall-cmd --permanent --add-service=http
firewall-cmd --permanent --add-service=https
firewall-cmd --reload
```

### Q: Cloudflare Pages 部署失败

1. 检查 Build command 是否正确：`npm install marked && bash build-blog.sh`
2. 检查 Build output directory 是否为 `.`
3. 在 Deployments 页面点开失败的部署看日志

### Q: Decap CMS 登录后空白

- 检查 `admin/config.yml` 里的 `repo`、`branch`、`base_url` 是否正确
- 检查 OAuth 回调地址是否和 `admin/config.yml` 的后台地址一致
- 打开浏览器开发者工具（F12）看 Console 报错信息

### Q: build-blog.sh 报错 "Cannot find module 'marked'"

```bash
cd /var/www/songselectpets   # 或你的项目根目录
npm install marked
```

### Q: 国内访问 Cloudflare Pages 慢

1. 绑定自己的域名（不使用 `*.pages.dev`）
2. 域名用国内 DNS（如阿里云 DNS）
3. 或者换用自有服务器方案

### Q: CMS 发布文章后网站没更新

- 检查 GitHub Actions 是否跑成功（仓库 → Actions 标签页）
- 如果没有配 GitHub Actions，需要手动 `git pull && bash build-blog.sh`
- Cloudflare Pages / Vercel / Netlify 的自动部署可能有几分钟延迟

---

> 有任何问题随时问我。
