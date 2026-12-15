---
seo_title: "开源代码 | 荣淼课题组 | 上海大学"
layout: page
permalink: /repositories/
title: 代码
description: 代码、数据和复现实验材料。
nav: true
nav_order: 4
---

<div class="repo-gallery" markdown="0">
  {% for repo in site.data.repositories %}
    <article class="repo-card">
      <h3>{{ repo.name | escape }}</h3>
      <div class="repo-kicker">{{ repo.details | escape }}</div>
      <p>{{ repo.description | escape }}</p>
      <a href="https://github.com/MiaoRong-Lab/{{ repo.name | escape }}" aria-label="GitHub · {{ repo.name | escape }}">GitHub</a>
    </article>
  {% endfor %}
</div>
