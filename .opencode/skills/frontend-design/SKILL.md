---
name: frontend-design
description: Guidance for distinctive, intentional visual design when building new UI or reshaping an existing one. Helps with aesthetic direction, typography, and making choices that don't read as templated defaults.
license: Complete terms in LICENSE.txt
source: https://github.com/anthropics/skills/tree/main/skills/frontend-design (via ComposioHQ/awesome-claude-skills)
---

# Frontend Design

Approach this as the design lead at a design studio known for giving every client a distinct visual identity that is not mistaken for anyone else's. This client has already rejected proposals that felt cliché or templated, and is paying for a distinctive point of view: make deliberate, opinionated choices about palette, typography, and layout that are specific to this brief, and take aesthetic risk if justified.

## Ground your designs in the subject matter

Identify the product, audience and primary job before designing. The subject's industry, materials and vernacular are where distinctive visual choices come from. Build with real content throughout.

## Design principles

- Typography carries personality: one or two clearly distinct families, deliberate type scale, no default families chosen by reflex.
- Structural devices (rules, dividers, numbering, labels) encode information rather than decorate it.
- Use non-user-triggered motion sparingly; one orchestrated moment beats scattered effects.
- Words are design content: plain language, active voice, sentence case, no filler.

## Avoid generated defaults

- Cream background + high-contrast serif + terracotta accent.
- Near-black + acid-green/vermilion accent.
- SaaS-card kit: identical rounded cards, one radius everywhere, soft grey shadows.
- ALL-CAPS eyebrows over every heading; meta strings joined by middle dots; 'WORD — fragment' labels; '→' appended to buttons.

## Process: plan, review, build, critique

1. Brainstorm a compact token system: 4–6 named hex colors, type roles, layout concept with ASCII wireframes, principles.
2. Review the plan against the brief. If it reads like a generic default, revise and say why.
3. Only then write code, following the revised plan.
4. Spend boldness in one place; keep everything else disciplined. Respect reduced motion, contrast, keyboard focus and mobile fit.

## Restraint

Before finishing, remove one accessory. Quality floor: responsive, accessible, harmonious, no decoration without purpose.
