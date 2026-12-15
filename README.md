# 荣淼课题组主页

这是上海大学机电工程与自动化学院荣淼课题组的 GitHub Pages 主页源码，基于 [al-folio](https://github.com/alshedivat/al-folio) 和 Jekyll 构建。

线上访问地址：

https://miaorong-lab.github.io/

## 本地预览

推荐使用 Docker 预览，避免本机 Ruby/Jekyll 环境配置问题。

```powershell
docker compose pull
docker compose up -d
```

启动后访问：

http://localhost:8080/

如果修改了 `_config.yml`，需要重启容器：

```powershell
docker compose down
docker compose up -d
```

## 常用维护位置

- 首页内容：`_pages/about.md`
- 论文列表：`_bibliography/papers.bib`
- 成员信息和中英文姓名在 `_data/members.yml` 中维护。学生起止年份填在 `years`，中英文方向分别填在 `topic_zh` 和 `topic`。填写 `papers: true` 显示论文入口，`repo` 填课题组的仓库名。
- 代码页使用 `_data/repositories.yml`，每条记录包含 `name`、`details` 和 `description`。在论文 BibTeX 条目中填写 `code`（该仓库的 GitHub 地址）和 `doi`，代码页会自动显示论文链接。
- 新闻保留原链接，默认不加入站点地图。
- 图片资源：`assets/img/`
- 全站配置：`_config.yml`
- 样式调整：`_sass/`

## 部署说明

源码维护在 `main` 分支。推送到 `main` 后，GitHub Actions 会自动构建静态页面，并发布到 `gh-pages` 分支。

GitHub Pages 设置中保持：

- Source: `Deploy from a branch`
- Branch: `gh-pages`
- Folder: `/root`

## 发布前检查

在论文页面输入成员的中文或英文姓名，选择年份和期刊或会议，复制网址后重新打开即可验证筛选结果。旧的作者和论文锚点链接仍然有效。

Jekyll 构建结束时，`_plugins/check_lab_site.rb` 会检查 BibTeX 解析、必填字段、重复键和 DOI，以及生成页面的站内文件、锚点和重复论文按钮。检查失败会阻止本次发布。外部出版社链接的有效性仍需人工核对。

## 中英文页面

中文仍为默认语言，英文入口为 `/en/`。中英文研究方向在 `_data/research.yml` 成对维护，导航、筛选和首页标签在 `_data/ui.yml` 中维护。两种语言的介绍、项目和招生正文分别位于 `_pages/about.md` 与 `_pages/en-about.md`。

新增论文、成员或代码项目只需更新原有数据文件。两个版本共用文章题名、署名、BibTeX 和项目资料。构建会检查四组页面的导航、语言切换和条目数量。
