---
seo_title: "学术论文 | 荣淼课题组 | 上海大学"
layout: page
permalink: /publications/
title: 论文
description: 按年份倒序展示，支持中英文作者姓名、论文标题、年份和期刊或会议筛选。
nav: true
nav_order: 1
---

{% include bib_search.liquid %}

<div class="publications">

{% bibliography --group_by year --group_order descending %}

</div>
