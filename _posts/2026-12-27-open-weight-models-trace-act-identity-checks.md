---
description: "The proposed TRACE Act would require identity checks for some open weight models, with new registration duties for platforms and users."
layout: post
title: "Open Weight Models: What the TRACE Act Would Require"
slug: open-weight-models-trace-act-identity-checks
date: 2026-12-27
category: "Privacy"
tags: ["Open Weight Models", "TRACE Act", "AI Regulation", "AI Model Security"]
author: Marc
excerpt: "The proposed TRACE Act would bring identity checks to downloads and uploads of certain open weight models, AI agents, and tools. It is still a bill in the House Committee on Energy and Commerce. Here is who would have to register, how the bill protects their data, and where download checks fall short."
image: "/assets/img/posts/open-weight-models-trace-act-identity-checks.webp"
image_width: 1200
image_height: 630
last_modified_at: 2026-12-27
faq:
  - question: "What is the TRACE Act?"
    answer: "The TRACE Act, H.R. 11301, is a bipartisan bill introduced on December 9, 2026, by Reps. Josh Gottheimer and John Moolenaar. Per the <a href=\"https://www.congress.gov/bill/119th-congress/house-bill/11301\">Congress.gov tracker</a>, the House referred it to the Committee on Energy and Commerce. It would require platforms to register users who upload or download certain AI models, agents, and tools. It is not law."
  - question: "What does the TRACE Act cover?"
    answer: "The <a href=\"https://www.govinfo.gov/content/pkg/BILLS-119hr11301ih/html/BILLS-119hr11301ih.htm\">official bill text</a> covers foundation models, AI agents, and certain tools developed or provided by a foreign entity of concern, plus derivatives of such models. Foundation models also need to meet a size threshold, receive a Commerce Department designation, or carry an uploader declaration about offensive cyber or weapons use. Other models would not need registration."
  - question: "What would platforms and users have to hand over?"
    answer: "Downloaders would give their name, country, affiliation if any, verified email, and verified phone number, plus payment information when applicable. Individual uploaders would provide a government ID. Organizations uploading covered models would provide formation documents, an employer identification number if applicable, and verified identities of each beneficial owner, per the <a href=\"https://www.govinfo.gov/content/pkg/BILLS-119hr11301ih/html/BILLS-119hr11301ih.htm\">TRACE Act text</a>."
  - question: "Would identity checks stop attackers from getting open weight models?"
    answer: "Identity checks would give investigators a record of who downloaded a covered model from a platform. Once someone has the weights, copies travel through mirrors, private shares, and direct transfers. The original platform has no central way to recall those copies, so determined state-backed attackers would have other ways to obtain them."
---

The proposed TRACE Act would add identity checks to some AI downloads, but it would not end anonymous access to every open source model.

**TL;DR:** The TRACE Act, H.R. 11301, would require platforms like Hugging Face and GitHub to register people who upload or download certain open weight models, AI agents, and tools tied to foreign entities of concern. It is an introduced bill, not law. The bill includes real privacy limits, yet a registration form only records the download from the platform, and the stored identity data would attract attackers.

**Jump to a section:**

- [What is the TRACE Act?](#what-is-trace-act)
- [What does the TRACE Act cover?](#scope)
- [What would platforms and users have to hand over?](#registration)
- [What privacy and security guardrails does the bill include?](#guardrails)
- [Would identity checks stop attackers from getting open weight models?](#effectiveness)
- [What happens if the identity data is breached?](#breach-risk)
- [Who would carry the cost of these AI regulation changes?](#compliance-cost)
- [What should security and engineering teams do now?](#takeaways)

---

Open weight models, also called open weight AI models, are models whose trained parameters, called weights, are available to download and run on your own hardware. Some people will read the TRACE Act as an ID requirement for every open source download. The text is more specific, and a few of its details matter a lot to anyone who runs or redistributes these models. Here is what the bill says, where it protects users, and how I would prepare as a defender.

## What is the TRACE Act? {#what-is-trace-act}

> The TRACE Act is a bipartisan House bill, H.R. 11301, introduced on December 9, 2026. It would require platforms to register users before they upload or download certain AI models, agents, and tools.

Reps. Josh Gottheimer (D-NJ) and John Moolenaar (R-MI) introduced the bill. According to the [Congress.gov tracker](https://www.congress.gov/bill/119th-congress/house-bill/11301), the House referred it to the Committee on Energy and Commerce on the same day. As of December 27, 2026, it has not passed either chamber. Nothing in it applies to you today.

The proposal applies KYC, or know your customer, to file transfers. Banks already use these checks to verify who opens an account.

In their [December 9 press release](https://gottheimer.house.gov/media/press-releases/release-gottheimer-moolenaar-introduce-bipartisan-legislation-to-stop-cybercriminals-from-using-open-source-ai-hacking-tools), the sponsors argue for the bill on national security and cyber attribution grounds. They say Chinese state-backed hackers anonymously download open source AI tools, including ARTEX, from U.S. platforms such as Hugging Face and GitHub, which makes it harder for investigators to identify attackers. Rep. Gottheimer said platforms should know who uploads or downloads these models and tools, so investigators hold bad actors accountable.

Attribution is a legitimate problem for defenders. Our post on [ARTEX honeypots and AI attack agent sandboxes](/2026/12/03/artex-honeypots-ai-attack-agent-sandbox/) looks at the same tool from the defender's side. The question is whether registering downloads solves the problem well enough to justify the data collection.

## What does the TRACE Act cover? {#scope}

> The bill covers certain foundation models, AI agents, and tools developed or provided by a foreign entity of concern, along with models derived from their foundation models. It does not cover every open source AI model.

Section 2(f) of the [official TRACE Act text on GovInfo](https://www.govinfo.gov/content/pkg/BILLS-119hr11301ih/html/BILLS-119hr11301ih.htm) starts with origin. The foundation model, AI agent, or tool must be developed or provided by a foreign entity of concern (FEOC), or derived from a foundation model developed or provided by one. A foundation model is a general-purpose AI model trained on broad data and adaptable to many tasks.

The bill borrows its FEOC definition from [42 U.S.C. 18741(a)(5)](https://www.law.cornell.edu/uscode/text/42/18741). The definition includes foreign terrorist organizations, entities on the Treasury Department's sanctions list, and foreign entities owned or controlled by, or subject to the jurisdiction or direction of, certain foreign governments. The sponsors name China as the main example.

Derivatives count too. Under Section 2(f)(8), a derived model includes anything created by:

- **Fine-tuning:** further training an existing model on additional data.
- **Distilling:** training a smaller or different model to reproduce the behavior of another model.
- **Merging:** combining the weights of two or more models.
- **Quantizing:** reducing the numerical precision of weights so the model uses less memory.
- **Any other modification** of the weights.

So a U.S. developer who quantizes or fine-tunes an FEOC base model would still be working with a derivative under this bill.

For a foundation model, Section 2(f)(5)(B) adds a second test. At least one of these must apply:

1. Its total parameter count, including adapters, mergers, and other modifications, meets or exceeds a level set by the Commerce Department.
2. The Commerce Secretary designates it as covered at any time.
3. The uploader declares the model was trained, tuned, or marketed for offensive cyber operations or for developing chemical, biological, radiological, or nuclear (CBRN) weapons.

Under Section 2(c), Commerce would set the parameter threshold through its Office of Information and Communications Technology and Services within one year after enactment, then update it at least annually. Until then, nobody knows where the size cutoff would land.

The extra test applies only to foundation models. AI agents and tools meeting the origin test would fall under the bill without needing to cross a parameter threshold. The bill defines a tool as software, a dataset, or another component designed or marketed to support those covered uses or to remove or bypass the safeguards of an FEOC model or its derivatives.

Section 2(f)(9) defines a download as any transfer of a covered model's weights or files, including through a website, a command-line interface (CLI), or an application programming interface (API). Pulling a model from a build script would count the same as clicking a download button.

The rules would apply to online services hosting or distributing covered models for download by the public or by account holders, if the service is based in the United States or serves U.S. users.

## What would platforms and users have to hand over? {#registration}

> Downloaders would provide contact and affiliation details with a verified email and phone number. Individual uploaders would provide a government ID, and organizations would provide business and ownership records.

Under Section 2(a), Commerce would have up to one year after enactment to impose these requirements, and platforms would collect the information before allowing any upload or download.

| Who | Information required | Government ID required? |
|---|---|---|
| Downloader | Name, country, affiliation (if any), verified email, verified phone number, and payment information (if applicable) | No |
| Individual uploader | Government ID | Yes |
| Organization uploader | Legal formation or registration documents, employer identification number (EIN, a U.S. business tax ID) if applicable, and the name and verified identity of each beneficial owner | Not specified beyond identity verification |

Affiliation means the organization, employer, or institution, if any, on whose behalf the user acts. A beneficial owner is a person who ultimately owns or controls an organization. The bill's definition of registration information in Section 2(f)(13) also includes records of each upload or download, with the date, time, internet protocol (IP) address, and the model involved.

### What penalties does the TRACE Act set?

Under Section 2(d) of the [GovInfo bill text](https://www.govinfo.gov/content/pkg/BILLS-119hr11301ih/html/BILLS-119hr11301ih.htm), a covered platform in violation would face fines up to $50,000 per violation. A user who knowingly gives false information would face fines up to $10,000 per violation.

The same subsection gives platforms a safe harbor, meaning protection from liability under set conditions. A platform would not be liable for a user's false information or for a covered model it reasonably failed to identify if it meets every condition. It must keep a written compliance program meeting Commerce standards, require registration for each covered model, and rely in good faith on user information. The platform would also have 10 business days to require registration or remove a model after receiving a user report or learning from a model card or repository description the model is covered.

## What privacy and security guardrails does the bill include? {#guardrails}

> The bill limits platforms to using registration data for compliance. It bans selling the data, restricts government disclosure, requires encryption and deletion, and sets a 30-day deadline for breach notices.

The sponsors wrote several protections into Section 2(b) of the [TRACE Act text](https://www.govinfo.gov/content/pkg/BILLS-119hr11301ih/html/BILLS-119hr11301ih.htm), and any fair reading should include them:

- **Purpose limitation:** platforms would collect, use, and keep registration information only to comply with the law.
- **No sales:** platforms would be barred from selling, licensing, renting, trading, or otherwise transferring the data to third parties, including data brokers, for money or other value.
- **Prohibited uses:** platforms would not use the data, or information derived from it, for targeted advertising, unrelated user profiling, or training or improving AI models.
- **Data minimization:** platforms would not require users to provide anything beyond the listed information.
- **Security safeguards:** platforms would maintain reasonable administrative, technical, and physical safeguards, including encryption, consistent with Commerce standards issued in consultation with the Director of the National Institute of Standards and Technology (NIST).
- **Deletion:** platforms would delete a user's registration information no later than two years after the user's last access to the account.
- **Limited disclosure:** the Commerce Secretary or law enforcement would need a warrant, court order, or subpoena to receive the data. Two exceptions remain: contracted service providers and the user requesting their own data.
- **Breach notification:** after finding unauthorized access, a platform would notify each affected user and the Commerce Secretary within 30 days.

Section 2(e) limits how to interpret the law. Platforms would still serve any compliant user, and models, agents, or tools outside the bill's scope would need no registration. Neither platforms nor the government would have to review or approve a model before upload.

These are meaningful constraints. The bill does not create a public registry, and it does not let platforms sell identity data.

## Would identity checks stop attackers from getting open weight models? {#effectiveness}

> Not reliably. An identity gate records who downloaded a file from a covered platform, but once open weights leave the repository, the platform loses control over later copies.

Think of a library checking your ID before handing you a photocopy. The librarian knows who received the copy. The librarian does not know who receives copies of the copy.

Open weights behave the same way. After the first download, files move through public mirrors, private shares, and direct transfers. No central off switch exists to recall them or to check the identity of the next recipient. The bill defines covered platforms as online services hosting or distributing models to the public or to account holders.

A registration record would still help some investigations. If an attacker downloaded a tool directly under a real identity, law enforcement would have a legal path to request the record. Determined state-backed hackers, including the Chinese actors the [sponsors' press release](https://gottheimer.house.gov/media/press-releases/release-gottheimer-moolenaar-introduce-bipartisan-legislation-to-stop-cybercriminals-from-using-open-source-ai-hacking-tools) describes using tools like ARTEX, have other options. They would obtain an existing copy from a mirror or a private contact, or use someone else's identity. The penalty for false information depends on catching and reaching the person who gave it.

The result is uneven. Researchers, students, and ordinary developers would register every time, while the actors with the most resources would have the easiest time going around the gate.

## What happens if the identity data is breached? {#breach-risk}

> Affected users and the Commerce Secretary would receive notice within 30 days. The notice would not undo the exposure of government IDs, ownership records, or verified phone numbers.

Each covered platform would hold verified contact details for downloaders and identity documents or verification records for uploaders. Service providers would process some of it too. Together, these records would show who downloaded which AI models and when.

Assume a breach will happen at some point. Encryption, security safeguards, and deletion schedules reduce risk, and the TRACE Act requires them. Even well-intentioned safeguards and a 30-day breach notice rule do not make an identity database bullet resistant. You reset a leaked password in minutes. Replacing the details on a government ID or changing your phone number takes far more effort.

The retention rule also leaves data in place for a long time. The two-year deletion clock starts only after the last time the user accesses the account, so an active account would keep its records indefinitely.

ByteSizedSecurity covered related incidents in [the myColorado app breach and digital ID risks](/2026/11/25/mycolorado-app-breach-physical-id/) and in our [Fireworks AI breach and third-party vendor risk lessons](/2026/11/15/fireworks-ai-breach-third-party-vendor-risk/). Both show why defenders should ask how much sensitive data a service stores before handing more over.

If Congress moves the bill forward, I would like to see lawmakers require platforms to verify an ID without retaining a copy of the document. Tying retention to each individual download, rather than to the last account login, would further limit the amount of data an attacker finds after breaking in.

## Who would carry the cost of these AI regulation changes? {#compliance-cost}

> Open weight hosts and smaller builders would carry much of the new work. Large closed-API providers already have compliance teams.

The TRACE Act arrived during a wider debate over AI regulation. OpenAI has not endorsed the bill. Separately, on December 15, 2026, [OpenAI Global Affairs published "Advancing at the Pace of Human Control"](https://openaiglobalaffairs.substack.com/p/advancing-at-the-pace-of-human-control). According to the post, Sam Altman and Greg Brockman went to Washington to discuss a proposal with Congress and the Trump Administration for a new federal AI agency focused on the most capable AI systems. Under the proposal, the agency would set limits on capabilities and require developers to pass safety checkpoints before going further. The post does not mention the TRACE Act.

Lawmakers and AI labs have good-faith reasons to work on safety, but the costs of new rules still land unevenly. A closed-API provider keeps its model on its own servers and already authenticates customers. An open weight host distributes files uploaded by many independent developers, and it would need to identify which uploads derive from FEOC models, verify identities, manage deletion, and respond to reports within 10 business days.

A large company spreads this fixed cost across a big compliance team. A small hosting project or an independent developer has fewer people to do the same work. Some smaller hosts would choose to remove models instead. The bill's safe harbor lists removal as one permitted response to a report.

## What should security and engineering teams do now? {#takeaways}

> Build an inventory of the open weight models you use and trace each one to its base model. Review model files before production, and watch the bill's progress without rushing changes.

There is no need to change your downloads because of this bill today, and the following work improves AI model security whether or not Congress passes it.

1. **Inventory your open weight models and their provenance.** List every model, AI agent, and related tool running in development and production. Record the source repository, exact revision, download date, license, and original developer.
2. **Trace derivatives to their base weights.** Check whether fine-tuned, distilled, merged, or quantized versions started from an FEOC base model. Read the model card and record the full lineage. Flag unknown origins for review instead of guessing.
3. **Vet model artifacts and configuration files.** Compare file hashes against the original publisher, prefer safer weight formats such as safetensors (a file format storing model weights without executable code), and review configuration files and any custom code before loading. Run new models in an isolated environment first. Our post on [AGENTS.md downloads and AI coding agents](/2026/10/26/agents-md-downloads-hijack-ai-coding-agents/) shows why files bundled with a download deserve a review.
4. **Limit the identity data your own services collect.** If you host models for others, document what user data you store, who accesses it, and when you delete it.
5. **Monitor the House Committee on Energy and Commerce.** Follow the [Congress.gov page for H.R. 11301](https://www.congress.gov/bill/119th-congress/house-bill/11301) for hearings, amendments, or a vote. Assign one person to check it periodically and bring in legal counsel if the bill advances.

Start with the inventory. Knowing where your models came from helps with security reviews, licensing, and incident response today, and it gives you a ready answer if the TRACE Act or a similar law moves forward.

Follow ByteSizedSecurity for clear breakdowns of security news and practical steps for defenders.

## Sources {#sources}

- [GovInfo: H.R. 11301, TRACE Act, introduced text](https://www.govinfo.gov/content/pkg/BILLS-119hr11301ih/html/BILLS-119hr11301ih.htm)
- [Congress.gov: H.R. 11301 tracker](https://www.congress.gov/bill/119th-congress/house-bill/11301)
- [Rep. Josh Gottheimer: Gottheimer, Moolenaar introduce bipartisan TRACE Act](https://gottheimer.house.gov/media/press-releases/release-gottheimer-moolenaar-introduce-bipartisan-legislation-to-stop-cybercriminals-from-using-open-source-ai-hacking-tools)
- [Cornell Law School Legal Information Institute: 42 U.S.C. 18741](https://www.law.cornell.edu/uscode/text/42/18741)
- [OpenAI Global Affairs: Advancing at the Pace of Human Control](https://openaiglobalaffairs.substack.com/p/advancing-at-the-pace-of-human-control)
