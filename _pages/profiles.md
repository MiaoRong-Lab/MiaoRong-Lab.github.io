---
seo_title: "团队成员 | 荣淼课题组 | 上海大学"
layout: page
permalink: /people/
title: 成员
description: 荣淼课题组成员。
nav: true
nav_order: 2
---

## 课题组负责人

{% assign leader = site.data.members.leader %}

<div class="people-gallery people-gallery-featured" markdown="0">
  <article class="gallery-card">
    <img class="gallery-photo" src="{{ '/assets/img/rong.jpg' | relative_url }}" width="128" height="154" alt="{{ leader.zh | escape }}">
    <h3>{{ leader.zh | escape }} / {{ leader.en | escape }}</h3>
    <div class="gallery-meta">{{ leader.role | escape }}</div>
    <p>{{ leader.topic | escape }}</p>
    <div class="person-links">
      <a href="mailto:{{ site.data.socials.email }}">Email</a>
      <a href="https://dblp.org/pid/163/2637.html">DBLP</a>
      <a href="{{ '/publications/' | relative_url }}#{{ leader.zh | url_encode }}">Papers</a>
    </div>
  </article>
</div>

## 课题组成员

<div class="people-gallery" markdown="0">
  {% for member in site.data.members.students %}
    <article class="gallery-card">
      <div class="gallery-avatar">{{ member.initials | escape }}</div>
      <h3>{{ member.zh | escape }} / {{ member.en | escape }}</h3>
      <div class="gallery-meta">{{ member.role | escape }}</div>
      {% if member.topic %}<p>{{ member.topic | escape }}</p>{% endif %}
      {% if member.papers or member.repo %}
        <div class="person-links">
          {% if member.papers %}<a href="{{ '/publications/' | relative_url }}#{{ member.zh | url_encode }}">Papers</a>{% endif %}
          {% if member.repo %}<a href="https://github.com/MiaoRong-Lab/{{ member.repo | escape }}">Code</a>{% endif %}
        </div>
      {% endif %}
    </article>
  {% endfor %}
</div>
