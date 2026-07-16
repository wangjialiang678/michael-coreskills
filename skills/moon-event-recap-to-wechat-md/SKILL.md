---
name: moon-event-recap-to-wechat-md
description: 将活动录音、活动回放、活动结束后的口述复盘、同场公开报道调研、其他参与方报道、小红书/社媒用户体验、合作伙伴记录、历史报道风格参考和精选图片，整合成可发布公众号 Markdown 图文稿、会后传播包、社区记忆包、伙伴/赞助方回顾包或活动组织者 AI 内容基础设施。Use when the user asks to 活动复盘转公众号, 活动录音整理成推文, 调研同一场活动已发布报道, 调研其他参与方报道, 看小红书/社媒用户体验, 结合公开资料和图片出 md, 做会议/活动报道, 会前预热稿, 会后报道, 品牌/社区活动传播, 战略叙事诊断, partner-specific event article, event organizer AI infrastructure, post-event content OS, or produce publish-ready Markdown with image placement, external-source research, public-material research map, user-judgment handoff, public-boundary checks, strategic narrative diagnosis, style-reference checks, asset recovery, and CTA.
---

# Event Recap To WeChat Markdown

Use this skill to turn mixed event material into ready-to-edit public outputs: a WeChat article draft, post-event content pack, community memory pack, partner/sponsor recap, or lightweight AI infrastructure layer for event organizers. The goal is not a neutral event summary; it is a source-aware传播与资产回收 workflow that preserves the现场感, names the public value of the event, integrates public reports and partner references responsibly, and places selected images in the narrative.

For final drafts, always apply `references/ai-collaboration-editorial-principles.md`. These principles protect the user's voice, reduce AI味, keep claims evidence-based, and prevent the agent from crossing public/private or partner boundaries.

Also apply `references/content-creation-principles.md` for broader content creation principles: real voice, scene before concept, evidence before fluency, expression/experiment tracks, platform fit, and asset recovery.

Use `references/writing-method-playbook.md` when drafting or revising substantial public copy. It turns Moon's content workbench experience into concrete writing moves: scene selection, judgment extraction, quote handling, image-led structure, public-source integration, and anti-press-release rewrites.

Use `references/output-contracts.md` when the user asks for a content pack, community memory pack, partner/sponsor pack, public learning pack, feedback recovery, or any deliverable beyond a single article.

Use `references/human-feedback-dictionary.md` whenever the user gives revision feedback such as "太 AI", "不像我", "太顺", "逻辑像拼贴", "有点敏感", "标题不对", or "不要写成这种形式".

Use `references/strategic-narrative-diagnosis.md` when the event article is for a recurring partner, brand, institution, developer/community organization, sponsor, or any user asks about 战略叙事, 生态召集能力, 组织定位, 伙伴语言风格, 微信历史报道风格, style knowledge base, or partner-specific event copy. In that mode, diagnose strategic value and style references before drafting.

When the user frames the work as a tool for communities, event organizers, ecosystem builders, recurring salons, or partner-led events, apply `references/community-event-infrastructure.md`. In that mode, produce reusable event infrastructure outputs, not only a single article.

When the user mentions that the event, work, project, or public program already has public reports, media coverage, partner posts, WeChat articles, official recaps, Xiaohongshu/Rednote notes, social posts, public attendee experiences, user comments, or "网上已经有人发了", use live web research and apply `references/external-report-research.md` before drafting. Current external coverage is time-sensitive; do not rely on memory. For interpretive or social-platform material, map sources and hand judgment back to the user before integrating.

If the source is only a raw transcript or recording with no publication goal yet, use an audio-to-article or transcript-cleanup workflow first if available. Use this skill when the user wants a finished activity article or event content package, especially when they provide a post-event oral debrief, partner notes, public reports, and images.

## Default Stance

- Treat the user's口述复盘 as the editorial backbone.
- Treat AI as an editor and structure helper, not as the author of the user's judgment.
- Treat recordings, transcripts, slides, chats, and partner records as evidence and texture.
- Treat partner-published records as references, not as copy to rewrite or silently absorb.
- Treat public online reports as research sources: useful for fact-checking, angles, public context, and attribution, but not as language to copy.
- Treat selected images as part of the narrative structure, not decoration.
- Treat every substantial event as potential community infrastructure: memory, publication, relationship follow-up, partner proof, and reusable assets.
- Produce the smallest useful output, but default to a Markdown draft when the user asks to "直接出 md", "排版好", "可发布", or "公众号稿".
- Do not fabricate attendance numbers, speaker intent, audience reactions, quotes, partner positions, or future plans.
- Preserve uncertainty, hesitation, discomfort, and relationship care when they are part of the user's real judgment.

## Entry Routes

Before running the full workflow, choose the user's entry route. If the user names an entry, follow it. If several entries apply, run them in this order: strategic judgment -> public research -> draft or asset pack.

### Entry 1: Fast Draft

Use when the user wants a publishable article now: "直接出 md", "先给我一版", "活动报道", "公众号稿", "可发布草稿".

- First output: WeChat Markdown Draft.
- Minimum input: event facts, user's debrief or notes, available images, publication boundaries.
- Apply public research or strategic diagnosis only when needed by the material; do not slow down a simple article request with unnecessary pre-work.

### Entry 2: Strategic Judgment

Use when the article is for a brand, institution, community, recurring partner, sponsor, ecosystem event, or the user asks how the event should be narrated.

- First output: Strategic Narrative Diagnostic or Article Direction Card, not a full draft.
- Required reference: `references/strategic-narrative-diagnosis.md`.
- Ask for 3-5 historical WeChat articles, event announcements, recaps, official pages, or partner copy when style fit matters.
- Draft only after the user accepts or adjusts the strategic direction.

### Entry 3: Public Research

Use when the event, work, project, or public program already has official reports, media coverage, partner posts, WeChat articles, Xiaohongshu/Rednote notes, social posts, public attendee experiences, user comments, or comparable online material.

- First output: Public Material Research Map.
- Required reference: `references/external-report-research.md`.
- Distinguish facts, public context, other-party angles, experience signals, and risks.
- Hand interpretive choices back to the user before integrating weak, sensitive, or participant-generated material.

### Entry 4: Asset Pack

Use when the user asks for a reusable workflow, community memory, event organizer infrastructure, partner proof, short-content package, case asset, or material others can learn from.

- First output: 24-Hour Recap Pack, Community Memory Pack, Partner/Sponsor Pack, or Asset Recovery Card.
- Required reference: `references/output-contracts.md`; also apply `references/community-event-infrastructure.md` for community/event organizer systems.
- Include reusable source cards, short posts, follow-up questions, partner notes, and next-event signals when the material supports them.

## Workflow

1. Build an input map:
   - Entry route: fast draft, strategic judgment, public research, or asset pack.
   - 活动事实: name, date, city/platform, format, organizers, partners, speakers, audience.
   - 用户口述: why this event mattered, what surprised them, what they want readers to remember, next action.
   - Source material: audio, transcript, notes, slides, chat logs, agenda, registration copy, partner articles/posts.
   - External research need: whether to search media reports, partner/organizer pages, WeChat articles, Xiaohongshu/Rednote notes, social posts, public attendee/user experiences, press releases, forum posts, or event pages.
   - Images: cover candidate, scene photos, speaker photos, audience/action photos, artifacts, screenshots, posters.
   - Boundaries: public, semi-public, off-record, needs consent, anonymize, do not mention.
   - Infrastructure need: single article, 24-hour recap pack, partner/sponsor pack, community memory pack, or asset recovery pack.
   - Strategic narrative need: ecosystem convening, industry credibility, developer/learner connection, partner relationship, brand position, conversion, public knowledge, or internal alignment.
   - Style knowledge base: past WeChat reports, event announcements, recaps, partner announcements, website copy, registration pages, or examples that define the partner's language style.
   - Feedback signals: any user wording about AI味, voice, title, logic, sensitivity, length, or output form.
2. Ask only for blockers. If details are missing but the article can be drafted, continue and add them to `发布前确认`.
3. Run strategic narrative diagnosis when needed:
   - Use `references/strategic-narrative-diagnosis.md` for partner, brand, institution, sponsor, community, developer-ecosystem, or recurring organization articles.
   - Identify the article's primary strategic value, target reader, organization role, event evidence, historical style references, occupied expressions, and approval constraints.
   - If the user has no style references but asks for partner-specific language, ask for 3-5 past articles or produce only a neutral direction card first.
   - Do not copy historical articles. Extract style, role, reader relationship, CTA patterns, and boundaries.
4. Run external report research when needed:
   - Use `references/external-report-research.md` when the user says there are public reports, participant posts, other-party recaps, social-platform reactions, or when the activity involves a public brand, institution, work, project, or community.
   - Search the live web for same-event coverage using event name, organizer, partner names, speaker names, date, city, and distinctive agenda terms.
   - For WeChat Official Account sources, use a WeChat article extraction workflow when available; otherwise search for public links and cite them.
   - For Xiaohongshu/Rednote, social posts, public comments, and attendee/user notes, treat material as experience signals unless independently verified.
   - Build a compact source matrix: source, URL, publisher/date, useful material, how it can be used, reliability, attribution need, risk.
   - Do not let external coverage decide the user's article angle; use it to support, contrast, verify, or enrich the user's editorial backbone.
   - For interpretive, weak, sensitive, or participant-generated material, provide a `使用者判断层` and let the user decide whether to adopt, anonymize, weaken, confirm, or ignore it.
5. Apply collaboration and editorial principles:
   - Use `references/ai-collaboration-editorial-principles.md` for AI collaboration boundaries, anti-AI-writing checks, evidence calibration, partner attribution, and cautious publishing rules.
   - Use `references/writing-method-playbook.md` to choose concrete writing moves before drafting.
   - If the article contains strong claims, partner references, audience stories, or sensitive images, run the principle checklist before drafting and again before finalizing.
6. Choose the output contract:
   - Use `references/output-contracts.md` to decide whether to produce a WeChat Markdown draft, 24-hour recap pack, community memory pack, partner/sponsor pack, public learning pack, asset recovery card, or feedback recovery card.
   - If the user asks for a single article, keep the output focused.
   - If the user asks for infrastructure, community operations, partner proof, or reuse, return a pack rather than only an article.
7. Decide the best article form:
   - `活动复盘报道`: what happened, why it mattered, who was there, what comes next.
   - `现场观察文`: one public insight revealed by the room, supported by scenes and quotes.
   - `方法提炼文`: turn event practice into a reusable method, checklist, or playbook.
   - `人物/群像文`: show participants, partners, creators, or audience through concrete moments.
   - `伙伴联动文`: emphasize cross-organization collaboration, shared problem, and mutual value.
   - `品牌/机构会后报道`: synthesize official facts, public reports, and the user's现场观察 without sounding like a press release.
   - `下场预告文`: use this event as proof for a next workshop, community action, recruitment, or collaboration.
   - `会后传播包`: create one main article plus 3-5 reusable short outputs.
   - `社区记忆包`: preserve questions, scenes, learning, relationship notes, and reusable source cards for future events.
   - `伙伴/赞助方回顾包`: show partner contribution, public value, evidence, and next collaboration possibilities with careful attribution.
8. Reconcile sources:
   - Compare partner records with the user's memory and the recording.
   - Compare public reports with the user's memory, event facts, and partner records.
   - Attribute externally published claims when they are distinctive.
   - Use short quotes only when they carry voice, evidence, or emotional weight.
   - If sources conflict, prefer the user's boundary and mark uncertainty for confirmation.
9. Build the article before drafting:
   - One-sentence thesis.
   - 3-5 section arc.
   - Key scene or quote for each section.
   - Image placement plan.
   - Strategic narrative plan: what role/value the article proves for the organization and which event evidence supports it.
   - Style plan: which historical style patterns to follow, which occupied phrases to avoid, and how the article should sound like this partner without copying old text.
   - External-source usage plan: cite, paraphrase, fact-check only, or do not use.
   - Public-material decision plan: which materials require user judgment before use, especially social posts, participant experiences, and other-party interpretations.
   - Asset recovery plan: source cards, quote cards, method notes, next-event questions, partner follow-up, case proof, or offer signal.
   - CTA tied to the actual event: next event, reply invitation, registration, partner thanks, resource link, or collaboration opening.
10. Draft as Markdown or package:
   - Use the layout rules in `references/wechat-md-layout.md` when producing final Markdown.
   - Use the selected contract in `references/output-contracts.md` for multi-output packs.
   - Put images near the paragraph they support.
   - Use real image paths/URLs when provided; otherwise use stable placeholders like `IMAGE_01` and descriptive alt text.
   - Keep paragraphs short enough for mobile reading.
   - Include source links or a `素材使用说明` section when external reports are used materially.
   - When producing an infrastructure pack, include reusable outputs and asset recovery notes after the main draft.
   - Include `发布前确认` for facts, permissions, names, image choices, or links that need final approval.
11. Run a final editorial check:
   - Is there one clear reason this article should exist?
   - Does the article make the organization's strategic role more legible without overclaiming?
   - Does it fit the partner's historical language style without copying prior copy?
   - Are the strongest scenes shown before abstract conclusions?
   - Are partner references transformed and attributed rather than copied?
   - Are external reports used with source awareness rather than copied or over-weighted?
   - Are social/user experience materials clearly treated as signals rather than facts?
   - Has the user been given final judgment over interpretive public materials?
   - Are private details, client details, audience stories, and off-record comments protected?
   - Are factual claims supported by source material, or weakened into observations/questions?
   - Does AI stay in its role as editor rather than replacing the user's judgment?
   - Does the piece sound like a lived event, not a press release or generic AI recap?
12. If the user reacts to a draft:
   - Use `references/human-feedback-dictionary.md` to translate natural feedback into concrete edits.
   - Do not treat "太 AI", "不像我", "敏感", or "不对劲" as surface polish requests.
   - Re-run the relevant output contract and quality gates after major revisions.

## Output Modes

### Intake Gap Card

Use when there are serious missing details or boundary risks.

```markdown
## 还差哪些信息

| 缺口 | 为什么影响发布 | 可先怎么处理 |
| --- | --- | --- |

## 可以先写的方向

## 需要确认后再写的内容
```

### Article Direction Card

Use when the user asks for angles before drafting.

```markdown
## 最强传播方向

## 标题候选

## 文章结构

## 图片使用建议

## 合作伙伴内容怎么用

## 发布风险
```

### Infrastructure Pack

Use when the user asks for a community/event organizer workflow, post-event content OS, or reusable activity infrastructure. Follow `references/output-contracts.md`.

```markdown
## 会后内容基础设施包

## 主稿 / 主输出

## 社交短内容

## 图片与素材使用

## 伙伴/嘉宾/赞助方回顾

## 社区记忆与资产回收

## 发布前确认
```

### WeChat Markdown Draft

Use by default when the user asks for a finished draft.

```markdown
## 标题候选

## 摘要

## 封面图建议

# 正文标题

导语段落。

![图1: 现场/人物/材料说明](IMAGE_01)
*图注。*

## 小标题

正文段落。

> 短引用或现场原话。

![图2: 说明](IMAGE_02)

## 结尾

CTA。

---

## 发布前确认

- 人名/机构名:
- 图片授权/图注:
- 合作伙伴引用:
- 活动链接/报名链接:
```

## Style Rules

- Start from a concrete scene, tension, or public question; avoid "本次活动圆满举行" as the opening unless the user requests official copy.
- Keep the event's living texture: room details, audience questions, speaker hesitations, artifacts, photos, and small turning points.
- Do not over-summarize every agenda item. Select the moments that support the article's claim.
- Use partner materials and public reports to widen perspective, cross-check facts, and add public context.
- Preserve Moon's voice: concrete before conceptual, field detail before trend judgment, relationship boundary before promotional enthusiasm.
- Avoid AI-flavored transitions, promotional slogans, and overly complete frameworks unless the source supports them.
- Use the feedback dictionary for revision requests instead of guessing what the user means.
- Close with a soft, specific action instead of a generic slogan.

## Guardrails

- Do not publish private conversations, client details, financial terms, identifiable audience stories, or off-record comments without permission.
- Do not turn a partner's claim into the user's stance unless that relationship is explicit.
- Do not copy public reports or partner articles. Paraphrase, cite, or mark as reference-only.
- Do not use images whose publication permission is unclear without flagging them.
- Do not imply co-hosting, endorsement, sponsorship, or partnership beyond the source material.
- Do not turn community members into growth proof or promotional evidence without context and consent.
- If the material is thin, draft a lighter recap and clearly mark what would make it stronger.
