{% comment %}
  Shared projects body for /projects.html. Facts come from _data/projects.yml — edit the data file.
{% endcomment %}
{% assign d = site.data.projects %}
{% for p in d.products %}
## {{ p.name }}

**{{ p.tagline }}**

{% if p.badges %}{% for b in p.badges %}[![{{ b.label }}]({{ b.image }})]({{ b.url }})
{% endfor %}
{% endif %}
{{ p.description }}

{% if p.links %}### Key links

| | |
|---|---|
{% for l in p.links %}| {{ l.icon }} **{{ l.label }}** | {{ l.text }} |
{% endfor %}
{% endif %}
{% if p.quick_start %}### Quick start

{{ p.quick_start.dependency }}

{{ p.quick_start.code }}

{% endif %}
{% if p.architecture %}### {{ p.architecture.title }}

{{ p.architecture.body }}

{% endif %}
{% if p.stories %}### Stories behind the code

{% for s in p.stories %}{% assign post = site.posts | where: "slug", s.slug | first %}- [{{ s.title }}]({{ post.url | prepend: site.baseurl }})
{% endfor %}
{% endif %}
{% if p.status %}### Status

{% for item in p.status %}- **{{ item.label }}:** {{ item.text }}
{% endfor %}
{% endif %}
{% if p.adoption %}<span id="{{ p.adoption.anchor }}"></span>
### Adoption evidence

{% for q in p.adoption.quotes %}> *"{{ q.quote }}"*
> — {{ q.attribution }}

{% endfor %}
{{ p.adoption.evidence }}

{% endif %}
---

{% endfor %}
## The Office-stamper ecosystem

{{ d.ecosystem.intro }}

{% for item in d.ecosystem.projects %}- **[{{ item.name }}]({{ item.url }}) — {{ item.role }}**: {{ item.description }}
{% endfor %}
---

## Other ongoing projects

### Personal and client sites

{% for site_item in d.other.sites %}- {{ site_item.name }} — {{ site_item.url }}
{% endfor %}
### Docs-as-code experiments

{% for item in d.other.experiments %}- {{ item }}
{% endfor %}
## Backlog — product ideas

{% for item in d.backlog %}- {{ item.title }}
  - Description: {{ item.description }}
  - {{ item.field }}: {{ item.detail }}
{% endfor %}
## How I prioritize

{{ d.prioritization.intro }}

{% for item in d.prioritization.criteria %}- {{ item }}
{% endfor %}
{{ d.prioritization.closing }}
