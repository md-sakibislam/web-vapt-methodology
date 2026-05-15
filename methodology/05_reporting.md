# Phase 5 — Professional Reporting

> **Goal:** Translate technical findings into a document that both
> a CISO and a developer can act on immediately.

---

## 5.1 Report Structure

A professional VAPT report contains these sections in order:

```
1. Cover Page
   - Client name, assessment title, date, version
   - Assessor company name and contact

2. Document Control
   - Confidentiality clause
   - Version history table

3. Executive Summary
   - Assessment brief (1 paragraph, non-technical)
   - Findings count by severity (table)
   - Full findings index table

4. Scope of Work
   - All in-scope assets with URLs

5. Methodology
   - Phases followed
   - Risk rating scale (CVSS v3.1)
   - Tools used

6. Security Findings (bulk of report)
   - One section per finding
   - Consistent format (see 5.2)

7. Conclusion
   - Remediation priority order
   - Re-test recommendation
```

---

## 5.2 Single Finding Format

Every finding must follow this exact format for consistency:

```markdown
## [W-XX] Finding Title

| Field | Value |
|-------|-------|
| Ref ID | W-XX |
| Risk Rating | CRITICAL / HIGH / MEDIUM / LOW |
| CVSS Score | X.X |
| Host | affected.hostname.com |
| Path | /vulnerable/endpoint |

### Description
One clear paragraph explaining what the vulnerability is,
why it exists, and what it means technically.

### Steps to Reproduce
1. Navigate to [URL]
2. [Exact action taken]
3. [What to observe]
4. Include exact request/response where relevant

### Proof of Concept
[Screenshot or request/response from Burp Suite]

### Impact
- Bullet 1: specific consequence
- Bullet 2: specific consequence
- Bullet 3: business impact

### Recommendation
- Bullet 1: specific remediation action
- Bullet 2: specific remediation action
- Reference: [CVE link / vendor advisory / OWASP link]
```

---

## 5.3 CVSS v3.1 Scoring Guide

Always score using CVSS v3.1. Use the official calculator:
https://www.first.org/cvss/calculator/3.1

**Key metrics to understand:**

| Metric | Options | Meaning |
|--------|---------|---------|
| Attack Vector | Network/Adjacent/Local/Physical | How far away can attacker be? |
| Attack Complexity | Low/High | How hard is exploitation? |
| Privileges Required | None/Low/High | What access needed before attack? |
| User Interaction | None/Required | Does a victim need to click something? |
| Scope | Unchanged/Changed | Does it affect other systems? |
| Confidentiality | None/Low/High | What data is exposed? |
| Integrity | None/Low/High | Can data be modified? |
| Availability | None/Low/High | Can service be disrupted? |

**Score ranges:**
| Score | Severity |
|-------|---------|
| 9.0 – 10.0 | Critical |
| 7.0 – 8.9 | High |
| 4.0 – 6.9 | Medium |
| 0.1 – 3.9 | Low |
| 0.0 | Informational |

---

## 5.4 Writing Tips

**Executive Summary** — write for the CEO, not the developer:
- No technical jargon
- Focus on business risk
- "An attacker could access employee payroll records" not "unauthenticated API endpoint on port 8069"

**Finding Description** — write for the developer:
- Explain the root cause
- Reference the relevant standard (OWASP Top 10 category)
- Be specific about versions and configurations

**Impact** — answer: "so what?"
- What can an attacker actually do if they exploit this?
- What data is at risk?
- What regulations might be violated?

**Recommendation** — be actionable:
- Give the exact config change, not "fix this vulnerability"
- Include version numbers: "upgrade to version X.Y.Z"
- Prioritize: "immediate" vs "within 30 days" vs "next maintenance window"

---

## 5.5 Responsible Disclosure Checklist

Before submitting your report:

- [ ] All client data removed from personal devices after report delivery
- [ ] Raw scan output files deleted or securely stored
- [ ] No findings posted on social media or public platforms
- [ ] Engagement authorized in writing (signed scope document)
- [ ] Report delivered only to authorized contacts
- [ ] Re-test timeline agreed with client
- [ ] No exploit code included in the report
