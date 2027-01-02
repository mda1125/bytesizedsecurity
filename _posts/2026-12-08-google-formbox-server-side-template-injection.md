---
description: "Google's Formbox treated form answers as template code. See what template injection is, how the $75K bug chain worked, and how developers prevent it."
layout: post
title: "Template Injection: When a Form Answer Becomes Code"
slug: google-formbox-server-side-template-injection
category: "DevSecOps"
tags: ["Template Injection", "SSTI", "Secure Coding"]
author: Marc
excerpt: "Researcher Simon Koeck says Google's Formbox, a service for hosting simple web forms, treated typed answers as template code. He chained this flaw with three others into code execution on Google's servers and earned a $75,000 reward. Here is what template injection means in plain words, how the chain worked, why a boring form is a way in, and what developers and defenders do about it."
image: "/assets/img/posts/google-formbox-server-side-template-injection.webp"
image_width: 1200
image_height: 630
last_modified_at: 2026-12-08
faq:
  - question: "What is template injection?"
    answer: "A template is a page with blanks, and the server fills each blank with a value. Template injection happens when user input becomes part of the template itself instead of a value in a blank. The server then evaluates the input as template code. <a href=\"https://portswigger.net/web-security/server-side-template-injection\">PortSwigger</a> calls the server-side version server-side template injection, or SSTI."
  - question: "What happened in the Google Formbox template injection?"
    answer: "Researcher Simon Koeck found Formbox, a Google service hosting simple web forms, compiled form answers as Django templates. He chained it with objects exposed to templates, an eval call on stored form definitions, and broad credentials to run Python on Google's servers. <a href=\"https://simonkoeck.com/writeups/google-formbox-django-template-rce\">His writeup</a> says Google marked it fixed on Nov. 26, 2026."
  - question: "Does escaping HTML stop template injection?"
    answer: "No. Escaping changes characters such as angle brackets in the output, but the template engine runs input before the escaping step. In <a href=\"https://simonkoeck.com/writeups/google-formbox-django-template-rce\">Koeck's test</a>, HTML characters came back escaped while a Django expression still returned 13. The fix is to pass input as data, so it never becomes template text."
  - question: "How do you prevent template injection?"
    answer: "Pass user input into templates as data, never by joining it into template text. Do not let users write templates unless you must, and then use a logic-less engine or a sandbox. <a href=\"https://portswigger.net/web-security/server-side-template-injection\">PortSwigger's guidance</a> adds a locked-down container. Also trim what templates see, and parse stored data instead of running it."
table_captions:
  - "Formbox disclosure timeline, 2026"
  - "How the template bug became code execution"
---

A plain web form treated typed answers as code. The fix is one rule.

**TL;DR:** Researcher Simon Koeck says Formbox, a Google service for hosting simple web forms, treated form answers as template code, per [his Dec. 7 writeup](https://simonkoeck.com/writeups/google-formbox-django-template-rce). He chained this flaw with three others into code execution on Google's servers and earned a $75,000 reward. Google marked the issue fixed on Nov. 26, he says. The flaw has a name, server-side template injection, and the rule it breaks is old: treat user input as data, never as code.

---

Most sites have a form. You type a name, press submit, and a page greets you by name. A template builds the greeting, and one mistake in how the template gets filled in hands a stranger control of the server. Koeck's report shows how it happened on a Google-run service. This post explains the idea in plain words, walks through his chain, and ends with fixes for developers and defenders.

**Jump to a section:**

- [What is template injection in plain words?](#what-is-template-injection)
- [What happened with Google's Formbox?](#what-happened)
- [How did one template bug turn into code execution?](#the-chain)
- [Why is even a boring form a way in?](#boring-form)
- [How do developers prevent template injection?](#developer-fixes)
- [What should defenders check?](#defenders)
- [What do we still not know?](#limits)

This post is not sponsored, and neither Google nor Koeck reviewed it. Almost every technical detail comes from Koeck's own writeup, because we found no Google account of the bug. We say so wherever it matters.

## What is template injection in plain words? {#what-is-template-injection}

> A template is a page with blanks. Template injection happens when a site lets user input become part of the template itself, so the server treats typed text as instructions instead of a value to fill in.

Think of a form letter starting with "Dear ____,". The letter is fixed. The blank is where each person's name goes. Web developers call the fixed letter a template and each blank a placeholder. A template engine is the software responsible for filling the blanks and producing the finished page. Django is a Python web framework with its own template engine, and its placeholders look like `{{ name }}`.

Koeck's writeup puts the risk in three sentences:

> "A template is a page with placeholders that the server fills in before sending the result. That’s safe as long as user input only goes into the placeholders. If user input becomes part of the template itself, the user can write their own placeholders, and the server evaluates them."

This second case is server-side template injection, or SSTI. "Server-side" means the page is built on the server, not in your browser. The danger is in the word "evaluates." Placeholders in many template engines do more than hold a value. They look things up, call functions, and loop. A stranger who writes placeholders is writing a small program for your server to run. [PortSwigger's Web Security Academy](https://portswigger.net/web-security/server-side-template-injection) says these flaws arise when user input is concatenated into templates instead of passed in as data. The worst case is remote code execution (RCE), which means running commands on the server from afar.

Here is the difference in Django. This code is our own illustration, since Koeck did not publish Formbox's source for this step.

Safe, because the answer is data filling the blank:

```python
from django.template import Context, Template

Template("Thanks, {{ name }}!").render(Context({"name": answer}))
```

Unsafe, because the answer becomes part of the template:

```python
Template("Thanks, " + answer + "!").render(Context({}))
```

If someone types `{{ 6|add:7 }}`, the first version prints those characters back as text. The second evaluates them and prints `Thanks, 13!`. We ran both against Django 6.1 to check. The only change between safe and unsafe is where the answer goes.

## What happened with Google's Formbox? {#what-happened}

> Koeck found Formbox, a Google service hosting simple web forms. Its error page compiled his answers as Django templates, and a second tag rendered another input as a fresh template. Google's fix makes form answers plain text.

Koeck started with a Content Security Policy (CSP), a rule list a site publishes to tell browsers which addresses its pages are allowed to load from or send data to. The CSP on the YouTube blog listed a submission URL under `services.google.com/fb/`. The path was served by a separate App Engine application (Google's hosting platform for web apps) called Formbox. Koeck says Google uses it to host simple forms such as newsletter sign-ups and contact forms. Each form is a record in Datastore, Google's database service. Formbox renders the form, validates answers, and stores submissions, including uploaded files.

Koeck writes Formbox answered both page requests and submissions from visitors who had not logged in. When validation failed, Formbox showed the form again with his input in it. The error page became his test bench.

Plain HTML characters came back escaped, while Django template syntax came back evaluated. He submitted `{{ 6|add:7 }}` and the page returned `13`. Because Formbox compiled the answer itself as a template, he writes, escaping the HTML output did not help.

A second step removed a limit. Formbox also registered a custom tag called `csp_render`, which renders a value as a template. Koeck used one field to call it on a second request parameter outside the form fields, so the text was compiled as a brand-new template, unescaped, with Formbox's full context. A context is the set of objects a template sees.

Koeck says Google's fix closes this first step. Formbox now treats form answers as plain text on both `services.google.com` and `www.google.com`, he writes, and his test strings now come back as text.

Dates from Koeck's timeline:

| Date (2026) | Event |
|---|---|
| Aug. 31 | Report submitted |
| Sep. 5 | Triaged |
| Sep. 28 | Accepted |
| Oct. 15 | Reward decided at $75,000 |
| Nov. 26 | Status changed to fixed |
| Dec. 7 | Writeup published |

Koeck's timeline says Google rated the bug as a "Normal Google Applications (T2)" issue. It was reachable through `www.google.com`, a Tier 1 target, but he writes Google rated the code execution by the permissions available to it. Google's [VRP rules table](https://bughunters.google.com/about/rules/google-friends/google-and-alphabet-vulnerability-reward-program-vrp-rules) lists $75,000 for remote code execution in that tier, which matches his figure. From report to fixed status took 87 days, by our count from his dates.

## How did one template bug turn into code execution? {#the-chain}

> Four weaknesses lined up: input compiled as a template, objects with too much reach inside the template, stored form definitions run through eval, and broad credentials. Closing the first step breaks the chain.

Koeck lists four problems, and the first is the injection itself. The other three decided how far it went. His steps, in plain words:

1. **Reading files.** Django lets a template look up values and call methods taking no arguments. Per [Django's docs](https://docs.djangoproject.com/en/5.1/ref/templates/api/#variables-and-lookups), it skips names starting with an underscore and methods marked `alters_data`. Koeck writes everything else is reachable. One reachable object was a file path pointing at Formbox's template folder, and its methods list folders and read files. He confirmed reads of system files and saw Formbox's Python source, which contained embedded production credentials.
2. **Reading other forms.** The template also saw the stored record for the form on screen. The record exposed a method to query every form, so he reached other forms' stored settings without their access checks.
3. **Reaching loaded code.** Documented Python behavior led from the path object to every module Formbox had loaded.
4. **Getting a token.** Through those modules, the template found the Datastore client and Python's garbage collector, which tracks objects in memory. This surfaced a credential with Datastore access.
5. **Running code.** Formbox loaded forms from Datastore, and when a form's raw definition was empty, it passed the stored definition to `eval`, a function for running text as Python. With the token, Koeck inserted a new form whose definition was his own code.
6. **Proving it, once.** The code returned the process user ID, group ID, process ID, hostname, and Python version as form fields, then deleted its own form. He reports `uid=99 gid=99 pid=4` and a second request returning a 404.

| Link in the chain | What went wrong, per Koeck | Defense |
|---|---|---|
| Input compiled as a template | The error page and the `csp_render` tag | Pass input as data |
| Objects with too much reach | A file path object and a live database record in the template | Give templates plain values only |
| `eval` on stored data | Form definitions were executed | Parse data, never evaluate it |
| Broad credentials | A service account with wide permissions, credentials in source | Least privilege, no secrets in code, rotation |

How far did the access reach? Koeck says the injection exposed a credential for `google-formbox@appspot.gserviceaccount.com` with the `cloud-platform` scope. A permissions check returned 58 granted permissions in the `google-formbox` project, covering Datastore, Cloud Storage, Cloud SQL, Kubernetes secrets, Artifact Registry, deployment services, and service-account operations.

He adds a caution. Formbox is a first-party Google deployment, and internal deployments like it often have access to Stubby, Google's internal RPC (remote procedure call) system. Code inside Formbox might reach internal services beyond the service account's cloud permissions. He stopped at his proof and made no Stubby calls, so he says he cannot name which internal services this instance was able to reach.

## Why is even a boring form a way in? {#boring-form}

> A form is a door built to accept input from strangers. If the server does anything clever with the input, such as building a template, the strangers get a say. The damage depends on what the server reaches.

Four reasons stand out from the sources.

**Forms are open by design.** Koeck writes Formbox answered requests without logging in. Public input is the point of a form, so every step touching it needs care.

**The bug hides in plumbing.** The flaw sat in an error page echoing input back, not in a feature anyone calls risky. PortSwigger says these bugs often go unnoticed "not because they are complex but because they are only really apparent to auditors who are explicitly looking for them."

**The usual test passes.** Koeck's HTML characters came back escaped, the result a cross-site scripting (XSS) check hopes for. XSS means injecting script to run in other people's browsers. PortSwigger notes template injection in plain text "is in fact often mistaken for a simple XSS vulnerability." A clean XSS result says nothing about template injection.

**The damage is set by the server, not the form.** The same bug is minor on a box with nothing to reach and severe on one holding files, source code, and credentials. Formbox kept many forms in one database, so one flaw reached other forms' stored settings. [OWASP's testing guide](https://owasp.org/www-project-web-security-testing-guide/v42/4-Web_Application_Security_Testing/07-Input_Validation_Testing/18-Testing_for_Server-side_Template_Injection) lists wiki pages, reviews, marketing applications, and CMS systems among the features with user-supplied markup to check.

## How do developers prevent template injection? {#developer-fixes}

> Pass user input into a template as data, never by building template text from it. Keep reach out of the template, parse stored data instead of running it, and grant services only the access they need.

1. **Pass input as data.** Keep templates as fixed files, and hand user values in through the context, as in the safe example above. PortSwigger is direct: "The best way to prevent server-side template injection is to not allow any users to modify or submit new templates."
2. **If users must write templates, narrow the engine.** PortSwigger suggests a logic-less engine such as Mustache, and a sandbox as a second layer. It warns sandboxing untrusted code "is inherently difficult and prone to bypasses." Its further option is to run the template environment in a locked-down container. Our post on [why AI attack agents need a sandbox](/2026/12/03/artex-honeypots-ai-attack-agent-sandbox/) covers isolation too.
3. **Trim what templates see.** Pass strings and numbers, not file paths, database records, or service clients. Koeck's note on the engine applies here: "Django’s protections are narrow." A template reaches whatever its context holds.
4. **Parse, never execute.** Koeck's fix list says it plainly: "Form definitions should be parsed, not executed." Store configuration in a data format such as JSON and read it with a parser. Never pass stored text to `eval`.
5. **Apply least privilege.** Give each service account only the permissions its job needs, keep secrets out of source code, and rotate anything exposed. Koeck says the credentials in Formbox "need review and rotation." We covered the same idea in [overly permissive IAM in the LexisNexis breach](/2026/03/06/lexisnexis-breach-unpatched-app-leaky-iam-and-your-data/) and in [why an AI agent shouldn't inherit your permissions](/2026/09/03/your-ai-agent-shouldnt-have-your-permissions/).

Each fix breaks a different link in the table above. Any one of them would have limited the result.

## What should defenders check? {#defenders}

> Search code for templates built from strings, test your own forms with a harmless math probe, and review what each service credential reaches. Only test systems you own or have written permission to test.

- **Review code.** Look for places where template text is assembled from strings and variables before rendering. OWASP's Flask example does this with `Jinja2.from_string('Hello ' + name + '!')`.
- **Probe with a harmless expression.** On your own apps, submit a math expression in the engine's syntax. PortSwigger's example is `${7*7}`, and a response of `Hello 49` shows the server evaluated it. For Django, `{{ 6|add:7 }}` should come back as plain text, not `13`.
- **Audit service accounts.** List what each credential is allowed to do. Koeck's 58-permission check is a reminder to ask before an incident, not after it.
- **Scan for secrets in source.** Embedded credentials turned a file read into a bigger problem here. Find them, move them to a secret store, and rotate them.
- **Check error and echo pages.** Pages showing user input back are where this bug surfaced, so include them in review.

The writeup lists no step for everyday users, and we found no Google notice asking anyone to act. This was a server-side flaw, and Koeck says Google fixed it.

## What do we still not know? {#limits}

> We found no Google statement or public listing for this bug. The exploit details, the reward, and the timeline come from Koeck's writeup. What else Google changed beyond the first step is not stated.

- **Google's account.** We found no Google statement, advisory, or Bug Hunters listing for this bug. The VRP rules table only shows the amount fits the tier. Press coverage from [SecurityWeek](https://www.securityweek.com/researcher-earns-75000-for-google-com-vulnerability/) and [The Register](https://www.theregister.com/security/2026/12/07/google-pays-75k-bounty-for-executing-code-in-feedback-forms/5315091) repeats Koeck's account and adds no Google confirmation.
- **Scope of the fix.** Koeck confirms his test strings now return as text. His writeup does not say whether Google also removed the `eval`, trimmed the template context, or rotated credentials.
- **Internal reach.** Koeck made no Stubby calls, so the internal impact is untested.
- **Other exploitation.** Neither the writeup nor the coverage says whether anyone found the bug before Koeck.
- **Time zones.** Koeck's timeline gives dates and clock times without a zone, so we show dates only.

If you do one thing today, search your code for any place where user text is joined into a template before it is rendered. Then ask what the service would reach if the join were abused.
