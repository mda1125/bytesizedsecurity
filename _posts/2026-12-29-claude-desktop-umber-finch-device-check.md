---
description: "Claude Desktop included an encrypted device check called Umber Finch. Here is what Anthropic says it collected and why critics compared it to malware."
layout: post
title: "Claude Desktop Umber Finch: Fraud Test or Malware?"
slug: claude-desktop-umber-finch-device-check
date: 2026-12-29
category: "Privacy"
tags: ["Claude Desktop", "Claude Privacy", "Device Fingerprinting", "AI Privacy"]
author: Marc
excerpt: "Researchers at LiteLoaderCC found an encrypted device-checking module called Umber Finch inside Claude Desktop, and Anthropic says it was a fraud prevention test on fewer than 10% of personal-plan accounts. The hidden, encrypted design and its broad reach into the machine led some critics to describe it as spyware, a form of malware. Here is what the primary sources show, where the criticism lands, and what to do on personal and work devices."
image: "/assets/img/posts/claude-desktop-umber-finch-device-check.webp"
image_width: 1200
image_height: 630
last_modified_at: 2026-12-29
faq:
  - question: "What is Umber Finch in Claude Desktop?"
    answer: "Umber Finch is an encrypted device-checking module the independent researchers at <a href=\"https://github.com/LiteLoaderCC/claude-risk-control-report/blob/main/README.en.md\">LiteLoaderCC</a> found inside Claude Desktop. Anthropic's server supplied the key to decrypt it after sign-in. Anthropic describes it in its <a href=\"https://support.claude.com/en/articles/19289096-removing-a-fraud-prevention-test-from-claude\">support notice</a> as part of a fraud prevention test meant to spot fake accounts created in bulk and resold to banned users or people in unsupported regions."
  - question: "Who was included in Anthropic's fraud prevention test?"
    answer: "According to <a href=\"https://support.claude.com/en/articles/19289096-removing-a-fraud-prevention-test-from-claude\">Anthropic's notice</a>, the test ran in Claude Desktop from December 15 to 27, 2026, and reached fewer than 10% of Free, Pro, Max, and Ultra accounts using the app. It never ran on Team, Enterprise, or API accounts, Claude Code in the terminal, third-party installs, or Claude for Government. A personal account used on a work device might have been included."
  - question: "Was Umber Finch malware?"
    answer: "Neither primary source calls it malware. Critics pointed to hidden, encrypted code decrypted with a key from Anthropic's server, with broad reach into the device. Anthropic says the check did not read chats, documents, or typed text and was unable to control the device, while admitting the code \"was broader than the test required.\" The fair description is undisclosed, overly broad device inspection by a trusted vendor, which shares design traits with malware."
  - question: "How do I remove the inactive Umber Finch code?"
    answer: "Update Claude Desktop. Per <a href=\"https://support.claude.com/en/articles/19289096-removing-a-fraud-prevention-test-from-claude\">Anthropic's notice</a>, the fixed versions are 20.3155.2 on the stable channel, 20.9373.0 or higher on latest, and 19.39161.8 or higher on staggered. The app updates automatically unless you use Linux or your organization manages updates. In those cases, update through apt, ask your IT team, or download the update from claude.ai/download."
table_captions:
  - "Who was included in the fraud prevention test"
---

Claude Desktop included an encrypted device check called Umber Finch, and the way it was built explains much of the backlash.

**TL;DR:** Independent researchers at LiteLoaderCC found an encrypted device-checking module called Umber Finch inside Claude Desktop. Anthropic says it was a fraud prevention test running from December 15 to 27, 2026, on fewer than 10% of Free, Pro, Max, and Ultra accounts using the app. Anthropic has turned the test off and is deleting the data, and recent Claude Desktop updates removed the desktop code. Some users described the module as spyware, a form of malware, because the code was hidden, encrypted, and able to inspect much of the device. Neither primary source calls it malware, and the lesson for defenders is to know what trusted apps inspect and to keep work devices on company-managed plans.

**Jump to a section:**

- [What is Umber Finch in Claude Desktop?](#what-is-umber-finch)
- [Who was included in Anthropic's fraud prevention test?](#who-was-included)
- [What data did the Claude Desktop device check collect?](#data-collected)
- [Was Umber Finch malware?](#malware-question)
- [Did the 136-field report show what Claude sent?](#lab-vs-live)
- [How do I remove the inactive Umber Finch code?](#remove-code)
- [What should you do about trusted apps on personal and work devices?](#takeaways)

---

Researchers found a component named `umber-finch` inside Anthropic's Claude Desktop app. They describe an encrypted file whose key arrived from Anthropic's servers after sign-in. Anthropic describes a limited test to catch account resellers. Both descriptions come from primary sources, and the gap between them is where the criticism lives. Here is what each source says, why the design drew comparisons to malware, and what individuals and security teams should take from it.

## What is Umber Finch in Claude Desktop? {#what-is-umber-finch}

> Umber Finch is an encrypted device-checking module inside Claude Desktop. Anthropic's server supplied the key to decrypt it after sign-in, and Anthropic says it supported a fraud prevention test.

The [LiteLoaderCC English report](https://github.com/LiteLoaderCC/claude-risk-control-report/blob/main/README.en.md) describes a file named `resources/umber-finch.bin` in the Windows install. Unlike ordinary app files, it was encrypted, and its key was not stored anywhere on the computer itself. After sign-in, the app asked Anthropic's servers for a device check token. The response included a temporary grant, and the first 32 bytes of the grant formed the key to decrypt the file. Inside was a small program written in WebAssembly (wasm), a compact format for running code.

LiteLoaderCC also found the server sent a list of requested checks with the key. The report says the outer wrapper collected only fields named in the list, and it does not say the list limited what the inner program queried. For context, LiteLoaderCC maintains an unofficial plugin framework for Claude Desktop, and its report says it is not affiliated with Anthropic.

Anthropic's side comes from its support notice, [Removing a fraud prevention test from Claude](https://support.claude.com/en/articles/19289096-removing-a-fraud-prevention-test-from-claude). Anthropic says it saw a spike in account abuse, including efforts to create fake accounts in bulk and resell them to people who had been banned or live in regions Anthropic does not support. The company ran the test in December 2026 to better identify the accounts behind this activity.

## Who was included in Anthropic's fraud prevention test? {#who-was-included}

> The test ran in Claude Desktop from December 15 to 27, 2026, on fewer than 10% of Free, Pro, Max, and Ultra accounts using the app. Team, Enterprise, API, and several other groups were excluded.

According to [Anthropic's notice](https://support.claude.com/en/articles/19289096-removing-a-fraud-prevention-test-from-claude), the test never ran on Team or Enterprise plans, API accounts, or Claude Code in the terminal. The FAQ adds third-party installs and Claude for Government to the excluded list. Anthropic also says a personal plan used on a work device might have been included.

| Group | Included in the test? |
|---|---|
| Free, Pro, Max, and Ultra accounts using Claude Desktop | Yes, fewer than 10% |
| Personal plan used on a work device | Possibly |
| Team and Enterprise plans | No |
| API accounts | No |
| Claude Code in the terminal | No |
| Third-party installs and Claude for Government | No |

The table follows Anthropic's notice. The researchers' report adds a related detail: the device check ran only for first-party sign-ins, and only when a remote gate and organization eligibility allowed it.

Anthropic's notice also covers phones. The iOS and Android apps "also included code related to a similar test." Those checks are turned off, the associated data is being deleted, and upcoming mobile updates will remove the code.

## What data did the Claude Desktop device check collect? {#data-collected}

> Anthropic lists device identifiers, hardware details, security and network settings, region settings, device management status, and the presence of certain device-disguising tools. It says it did not read chats, documents, or anything typed.

[Anthropic's notice](https://support.claude.com/en/articles/19289096-removing-a-fraud-prevention-test-from-claude) says the details varied by device and included:

- **Device identifiers:** machine IDs, hardware serial numbers, and public keys from the computer's security chip, called a TPM (Trusted Platform Module). These were hashed, meaning turned into a one-way fingerprint identifying the original value without revealing it, on the computer before sending. The one exception is a public key the app created, which Anthropic hashed before storing it.
- **Hardware:** processor, memory, graphics card, and disk model.
- **System and security settings:** operating system version, disk encryption status, and antivirus status.
- **Network settings:** connection type, including whether a VPN or proxy was in use.
- **Region settings:** time zone, language, and country.
- **Device setup:** whether the computer was accessed remotely or managed by an employer or school.
- **Specific tools:** whether certain tools were present, such as ones used to disguise a device.

Anthropic says the check did not read chats, documents, or anything typed, and it was unable to control the device. The company also answers a common worry directly: finding a file named Umber Finch does not mean the check ran or data was collected. Claude Desktop created the file when it asked Anthropic's servers for permission to run the check, before collecting anything.

Anthropic says it is deleting the data collected during the test, except where legally required to keep it. The test is off for all users.

## Was Umber Finch malware? {#malware-question}

> Neither primary source calls it malware. The comparison comes from how the code was built and delivered: hidden, encrypted, decrypted with a key from Anthropic's server, and able to inspect far more of the device than the stated test needed.

The criticism spread quickly. [The Register reported](https://www.theregister.com/security/2026/12/28/anthropic-under-fire-for-hoovering-up-metadata-on-claude-users/5318502) Anthropic was "under fire" over the metadata collection, and [BleepingComputer covered](https://www.bleepingcomputer.com/news/security/anthropic-removes-claude-app-system-scanner-after-backlash/) the removal after a privacy backlash. [Decrypt reported](https://decrypt.co/385700/claude-desktop-spyware-keystrokes-scan-pc-anthropic) users calling the module spyware. Spyware is one kind of malware.

Three design choices explain why the comparison came up:

1. **Users had no clear notice.** The researchers found no personal setting to turn the device check off, and Anthropic acknowledges the code "led to confusion about what data we were collecting, and why."
2. **It was encrypted and decrypted with a server-supplied key.** The code sat on the computer in encrypted form, and Anthropic's server decided when to send the key and which checks to request. A user inspecting the installed app would see a sealed file, not readable logic.
3. **It had broad reach into the device.** The researchers' offline run showed the component asking about loaded modules, listening ports, usernames, environment variables, and security settings, well beyond a basic hardware inventory.

Those traits overlap with how some malware hides and receives instructions. Intent and behavior still matter, though. Anthropic says the check collected the categories listed above, did not read chats or typed text, and was unable to control the device. The researchers say the file "does not open a socket or read your chats" on its own, and they call their report "not a panic piece."

Anthropic's own admission sits between the two views. The notice says: "While our intention was only to gather limited data that would help us prevent abuse, this code was broader than the test required, and could have allowed for access to data that we did not collect." Anthropic also says it will be more transparent about similar tests in the future. [The Register](https://www.theregister.com/security/2026/12/28/anthropic-under-fire-for-hoovering-up-metadata-on-claude-users/5318502) quotes Addy Osmani, a member of Anthropic's technical staff, who said he had "zero involvement in this change being shipped" and added, "I feel it was overzealous in what was being collected."

Fraud prevention is a legitimate goal, and device signals help spot account farms. The problem is consent and scope. A trusted app inspecting a machine without clear notice asks users to trust a promise about what the code did, rather than letting them see it. For security teams, undisclosed inspection code also complicates audits, because the installed files do not reveal what runs.

## Did the 136-field report show what Claude sent? {#lab-vs-live}

> No. The 136-field report and 153 system queries came from an offline lab run, which shows what the component asks, not what Claude reported. The researchers' one live capture, on December 25, showed the server requesting 26 checks.

This distinction matters because the larger numbers spread widely. In the [LiteLoaderCC report](https://github.com/LiteLoaderCC/claude-risk-control-report/blob/main/README.en.md), the researchers rebuilt the app's worker environment offline, loaded the decrypted program, and ran it. The run made 153 native system queries and produced a 136-field report. The researchers state plainly: "That report does not represent any real Claude run." The process was a test program, some inputs were placeholders, and details such as the process ID and loaded modules belonged to the test machine.

In the offline run, the component queried items such as usernames, environment variables, loaded modules, listening ports, and security settings. It also looked for signs of virtual machines, debuggers, and hooking tools. Those findings describe capability.

The live evidence is narrower. On the evening of December 25, 2026, the researchers captured traffic after a Windows Claude Desktop signed in to a first-party account. The server's response listed 26 requested checks. One capture shows one run, not every user or version.

On December 28, LiteLoaderCC checked the official macOS arm64 and Windows x64 packages of stable version 20.3155.2 and found Umber Finch gone. The researchers note they did not re-audit other reporting channels, such as telemetry and crash reports.

The same report also examines Claude Code CLI and the Android app. Those sections describe separate telemetry and device-check paths. The researchers found no Umber Finch in the CLI, so those findings should not be read as part of the Umber Finch test.

## How do I remove the inactive Umber Finch code? {#remove-code}

> Update Claude Desktop. The fixed versions are 20.3155.2 on stable, 20.9373.0 or higher on latest, and 19.39161.8 or higher on staggered. Linux and organization-managed installs might need a manual update.

[Anthropic's notice](https://support.claude.com/en/articles/19289096-removing-a-fraud-prevention-test-from-claude) says older versions still contain the inactive code, and updating removes it. Claude Desktop updates automatically unless you use Linux or your organization manages updates. If you use Linux and installed Claude with apt, Anthropic says to run `sudo apt update && sudo apt upgrade` to get the latest version. If your organization manages updates, ask your IT team. Updates are also available at claude.ai/download.

On phones, Anthropic says you do not need to do anything right now. Install the upcoming iOS or Android update from the App Store or Google Play when it arrives, or let automatic updates handle it.

## What should you do about trusted apps on personal and work devices? {#takeaways}

> Keep apps updated, know which accounts you use on work devices, and give security teams visibility into the software running on managed machines. A trusted vendor's app deserves the same scrutiny as any other software with deep system access.

1. **Update Claude Desktop now.** Updating removes the inactive code. Check the version for your release channel against the list above.
2. **Keep work devices on company-managed plans.** Anthropic says a personal account on a work device might have been included, while Team and Enterprise plans were excluded. Personal AI accounts on work laptops fall outside company controls. Our post on [the CISA ChatGPT incident and shadow AI](/2026/02/16/cisa-chatgpt-incident-shadow-ai-problem/) covers this pattern in depth.
3. **Inventory desktop AI apps and their permissions.** Record which AI apps run on managed devices, which accounts sign in, and who approves updates. Our guide on [why your AI agent shouldn't have your permissions](/2026/09/03/your-ai-agent-shouldnt-have-your-permissions/) explains how to limit what AI tools reach.
4. **Review app permissions on every device.** Desktop apps and phone apps both collect device data. Our post on [Meta's camera roll fine and photo permissions](/2026/11/16/meta-camera-roll-fine-photo-permissions/) walks through a similar permission review for phones.
5. **Ask vendors for transparency.** When a vendor runs a security or fraud test, ask what it collects, who it covers, and how users learn about it. Anthropic says it will be more transparent about similar tests, and customers hold vendors to such commitments.

Start with the update, then check which accounts your team uses on work devices. Trusted apps earn trust through clear notice and narrow collection.

Follow ByteSizedSecurity for clear breakdowns of security news and practical steps for defenders.

## Sources {#sources}

- [Anthropic: Removing a fraud prevention test from Claude](https://support.claude.com/en/articles/19289096-removing-a-fraud-prevention-test-from-claude)
- [LiteLoaderCC: What Does Claude Actually See? (English report)](https://github.com/LiteLoaderCC/claude-risk-control-report/blob/main/README.en.md)
- [BleepingComputer: Anthropic removes Claude app system scanner after privacy backlash](https://www.bleepingcomputer.com/news/security/anthropic-removes-claude-app-system-scanner-after-backlash/)
- [The Register: Anthropic under fire for hoovering up metadata on Claude users](https://www.theregister.com/security/2026/12/28/anthropic-under-fire-for-hoovering-up-metadata-on-claude-users/5318502)
- [Decrypt: Users Find 'Spyware' in Claude Desktop. Anthropic Calls It a Test](https://decrypt.co/385700/claude-desktop-spyware-keystrokes-scan-pc-anthropic)
