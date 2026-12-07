---
description: "GL.iNet says the reverse shells researchers flagged were its own cleanup work. See what GoodCloud lets a vendor do and how to turn it off."
layout: post
title: "GL.iNet GoodCloud: Cloud Management Is Vendor Access"
slug: glinet-goodcloud-reverse-shells-vendor-access
category: "Threats"
tags: ["GL.iNet", "GoodCloud", "Router Security"]
author: Marc
excerpt: "After GL.iNet's GoodCloud remote-management service was breached, researchers found root-level reverse shells on customer routers and assumed attackers opened them. GL.iNet now says the Nov. 20 to 21 connections it identified were its own cleanup work. Here is what each side says, where the accounts differ, and how to turn off cloud management or retire a router safely."
image: "/assets/img/posts/glinet-goodcloud-reverse-shells-vendor-access.webp"
image_width: 1200
image_height: 630
last_modified_at: 2026-12-07
faq:
  - question: "What is GL.iNet GoodCloud?"
    answer: "GoodCloud is GL.iNet's cloud service for managing its routers and KVMs over the internet. Once a device is bound to a GL.iNet account, you check its status and open its admin panel from anywhere. <a href=\"https://docs.gl-inet.com/router/en/4/interface_guide/cloud/\">GL.iNet's docs</a> say remote web and terminal access are on by default after binding on firmware 4.10 and later."
  - question: "Did GL.iNet run reverse shells on customer routers?"
    answer: "GL.iNet says yes, for part of the incident. Its <a href=\"https://www.gl-inet.com/en-us/blogs/blog/goodcloud-security-incident-timeline-and-update-2026-12-04\">Dec. 4 update</a> says connections to 170.39.226.219 from 19:13 UTC on Nov. 20 to 12:57 UTC on Nov. 21, reverse shells included, were its own investigation and remediation. It has not said how it opened them, what it ran, or how many devices it touched."
  - question: "How do you turn off GoodCloud on a GL.iNet router?"
    answer: "Log in to the admin panel and click the cloud icon. On firmware 4.10 and later, click Unbind and the service turns off. On 4.7 to 4.9, click the gear in the Cloud Service pop-up and choose Disable. On 4.6 and earlier, toggle GoodCloud off under Applications. These steps come from <a href=\"https://docs.gl-inet.com/router/en/4/interface_guide/cloud/\">GL.iNet's GoodCloud guide</a>."
  - question: "Should you factory reset a GL.iNet router before selling it?"
    answer: "Yes, and unbind it from GoodCloud first. <a href=\"https://docs.gl-inet.com/router/en/4/faq/repair_network_or_reset_firmware/\">GL.iNet says</a> a factory reset erases your configuration, credentials, and logs. Its security notice adds a normal reset might not rewrite every flash region, so a router you suspect was compromised is a better fit for recycling than resale."
  - question: "Does turning off AstroWarp protect a GL.iNet router?"
    answer: "No. <a href=\"https://www.gl-inet.com/en-us/blogs/blog/glinet-security-notice-2026-11-20\">GL.iNet's security notice</a> says the router flaw ran commands as root even when AstroWarp was turned off, and turning AstroWarp off does not rule out GoodCloud exposure. Devices never connected to GoodCloud were not exposed through this attack path, so the cloud connection is the setting to check."
---

The router maker says the shells researchers flagged were its own cleanup. The researchers still have questions.

**TL;DR:** After GL.iNet's GoodCloud service was breached in November, researchers reported root-level reverse shells on customer routers, and owners assumed attackers had opened them. On Dec. 4, GL.iNet said the reverse-shell connections it listed, from Nov. 20 to 21, were its own cleanup work, per [its incident update](https://www.gl-inet.com/en-us/blogs/blog/goodcloud-security-incident-timeline-and-update-2026-12-04). It has not said how it opened them or how many devices it touched. The lesson is old and practical: cloud management is a door, and the vendor holds a key. Turn GoodCloud off if you do not use it, and unbind and reset a router before it leaves your hands.

---

Your router has a remote control. Cloud management is how you reach it from a hotel room. It is also a path for anyone who gets into the vendor's cloud. This post covers what GL.iNet says, what researchers found, where the two accounts differ, and what to do about it.

**Jump to a section:**

- [What happened to GoodCloud in November?](#what-happened)
- [What did the researchers find on the routers?](#researchers-found)
- [What does GL.iNet say the reverse shells were?](#glinet-says)
- [Where do the two accounts still differ?](#open-questions)
- [Why does cloud management mean vendor access?](#vendor-access)
- [How do you turn off GoodCloud?](#turn-off-goodcloud)
- [How do you recycle or sell a GL.iNet router safely?](#recycle)
- [What do we still not know?](#limits)

This post is not sponsored, and neither GL.iNet nor RemoteToHome reviewed it. We link primary sources first and say so when only one side has spoken. We do not claim GL.iNet acted improperly. We report what it says and what researchers found.

## What happened to GoodCloud in November? {#what-happened}

> GL.iNet says an unauthorized party used a flaw in GoodCloud, its remote-management service, to send commands to some connected routers and KVMs and install malware on some. It fixed the cloud side on Nov. 20.

GL.iNet makes small travel routers and remote KVMs, devices for controlling a computer from afar. GoodCloud lets owners manage them over the internet. On Nov. 20, 2026, GL.iNet posted [a security notice](https://www.gl-inet.com/en-us/blogs/blog/glinet-security-notice-2026-11-20) saying an unauthorized party had exploited a vulnerability in the service and installed malware on some devices.

The company's [Dec. 4 timeline](https://www.gl-inet.com/en-us/blogs/blog/goodcloud-security-incident-timeline-and-update-2026-12-04) fills in the clock. A later log review found unauthorized activity starting Nov. 19 at 01:32 UTC, and monitoring spotted abnormal connections the next day at 03:08 UTC. At 05:44 UTC, GL.iNet corrected a permission error in GoodCloud's messaging service.

GL.iNet describes two separate weaknesses. The first was in the cloud. A client was able to send management messages to other users' devices without permission. GL.iNet's [vulnerability report](https://github.com/gl-inet/CVE-issues/blob/main/GoodCloud/EMQX%20Authorization%20Bypass%20Leading%20to%20Remote%20Code%20Execution.md) says exploiting it required control of at least one GL.iNet device already connected to GoodCloud.

The second was in router firmware. In [a second report](https://github.com/gl-inet/CVE-issues/blob/main/4.0.0/AstroWarp%28SDWAN%29%20API%20Command%20Injection%20via%20thevirtual_ip_info%20Field%20Allows%20Arbitrary%20Command%20Execution%20as%20Root.md), GL.iNet says a command injection flaw in the AstroWarp (SD-WAN) component let crafted input run as root, even with AstroWarp turned off.

GL.iNet released security firmware for seven KVM models on Nov. 22 and 18 router models on Nov. 23. It says devices never connected to GoodCloud were not exposed through this attack path. It gives no count of affected devices, and says malware counts and unauthorized-command counts should not be merged into one figure. It says CVE reports are submitted and identifiers are pending.

## What did the researchers find on the routers? {#researchers-found}

> On Nov. 21, owners and the consultancy RemoteToHome reported processes on GL-AXT1800 routers handing a root command prompt to a server at 170.39.226.219. They treated the address as the attacker's.

A reverse shell flips the usual direction. The router dials out, then gives whoever answers a command prompt. On Nov. 21, a forum user [posted a running process](https://forum.gl-inet.com/t/quickly-check-if-your-router-is-under-attack/73070/10) on a GL-AXT1800 doing exactly this. Hours later, RemoteToHome, a security consultancy and GL.iNet business partner managing many GL.iNet routers, [posted the same find](https://forum.gl-inet.com/t/quickly-check-if-your-router-is-under-attack/73070/34) on a router running firmware 4.8.3 and bound to GoodCloud. Each shell used a different port on the same address.

The same day, a forum account titled GL.iNet Staff called the address ["the reported malicious IP"](https://forum.gl-inet.com/t/quickly-check-if-your-router-is-under-attack/73070/33) and posted steps for ending the process.

RemoteToHome's [incident log](https://github.com/RemoteToHome-io/gl-security-incident-2026) reads the mechanism this way. The command arrived through GoodCloud inside the address field of a `virtual_ip_info` message, and the router ran it as root. GL.iNet's own report names the same field. RemoteToHome's latest tally counts a root shell on 25 of the 216 routers it manages, and says this is not a random sample. Its log also covers a separate, older backdoor, which GL.iNet says it is still investigating.

## What does GL.iNet say the reverse shells were? {#glinet-says}

> GL.iNet says connections to 170.39.226.219 from Nov. 20 at 19:13 UTC to Nov. 21 at 12:57 UTC, reverse shells included, were its own investigation and remediation work.

In its [Dec. 4 update](https://www.gl-inet.com/en-us/blogs/blog/goodcloud-security-incident-timeline-and-update-2026-12-04), GL.iNet says the activity matching these details was "conducted as part of our investigation and remediation of this incident." The details are the address and device-initiated TCP connections on ports 5088, 30000 to 46005, 50000, or 50001. Port 5088 was used for device repair. GL.iNet says the confirmation covers only activity matching those details.

GL.iNet apologized. It acknowledged the connections might have set off alerts in monitoring tools, and wrote "We should have communicated this information earlier." On Nov. 27, its co-founder and COO had [already taken responsibility](https://forum.gl-inet.com/t/73365) for "the slow and incomplete communication" around the incident.

The update also lists what GL.iNet has done. It notified U.S. law enforcement, is engaging CISA, hired outside legal counsel and an independent security firm to review its firmware, cloud services, and source code, and is retaining a forensic firm. A fair reading: GL.iNet is investigating, has admitted its communication fell short, and has asked outsiders to check its work.

## Where do the two accounts still differ? {#open-questions}

> The sources agree on the address and the window. They differ on how the shells started, how long some ran, and whether GL.iNet's notice has caught up.

- **How the shells started.** GL.iNet's Dec. 4 page does not say. RemoteToHome says the commands it recovered used the same router flaw the attackers used, and [its record](https://github.com/RemoteToHome-io/gl-security-incident-2026/blob/main/docs/gl-statements.md) adds every shell it recovered started inside GL.iNet's stated window. GL.iNet has not addressed either claim in the pages we read.
- **How long they ran.** GL.iNet's window ends Nov. 21 at 12:57 UTC. RemoteToHome says shells on routers never restarted kept redialing afterward, one as late as Nov. 26. GL.iNet's statement does not say when the loops stopped.
- **Who might have listened.** RemoteToHome says the shells were unencrypted. In a lab test, a connection redirected to its own listener got a root shell. It also says it has no evidence anyone else took over a real connection.
- **The notice itself.** GL.iNet's [security notice](https://www.gl-inet.com/en-us/blogs/blog/glinet-security-notice-2026-11-20), last updated Nov. 26, still cites a community report of one of these shells as documenting "unauthorized remote command access."
- **Counts.** GL.iNet gives none. Press reports quote older RemoteToHome tallies, so figures differ.
- **Consent.** Neither GL.iNet's page nor [BleepingComputer's report](https://www.bleepingcomputer.com/news/security/glinet-admits-using-reverse-shells-on-routers-during-breach-response/) says whether owners were asked first. BleepingComputer says GL.iNet had not answered its follow-up questions as of Dec. 5.

## Why does cloud management mean vendor access? {#vendor-access}

> Cloud management routes control through the vendor's servers. Anything the vendor's cloud is allowed to send to your router is also on offer to whoever breaks into the cloud.

Remote access is the feature, not a side effect. [GL.iNet's GoodCloud guide](https://docs.gl-inet.com/router/en/4/interface_guide/cloud/) says remote access to the router's web admin panel and terminal "will be enabled by default once the router is bound to GoodCloud" in firmware 4.10. For KVMs, [GL.iNet's docs](https://docs.gl-inet.com/kvm/en/faq/disable_cloud/) say the cloud service is on by default. Its Dec. 4 update adds the service also runs on some KVM models before the device is linked to an account.

Toggles on one screen did not tell the whole story either. GL.iNet's notice says AstroWarp being off does not rule out GoodCloud exposure.

None of this is unique to GL.iNet. Any product with a management channel has the same shape. You gain control from anywhere, and the vendor, plus anyone who breaches the vendor, gains a path in. We covered the same pattern in [third-party vendor risk after the Fireworks AI breach](/2026/11/15/fireworks-ai-breach-third-party-vendor-risk/).

A fair expectation follows. A vendor tells you before it uses the path, and afterward says what it ran. GL.iNet's own apology says it should have communicated earlier.

I owned one of these routers. I have not used it in a while, but this incident and GL.iNet's handling of it lost any trust I had in the product. I guess it is time to recycle it. Which raises a practical question, covered below.

## How do you turn off GoodCloud? {#turn-off-goodcloud}

> Open the router's admin panel, click the cloud icon, and unbind or disable the service. The exact steps depend on your firmware version, and GL.iNet documents all of them.

First, check what you rely on. If GoodCloud is how you reach the router while away, set up another way before you turn it off. Then follow [GL.iNet's GoodCloud guide](https://docs.gl-inet.com/router/en/4/interface_guide/cloud/):

1. **Firmware 4.10 and later.** Log in to the admin panel and click the cloud icon at top right. It opens the GL.iNet Account page. Click **Unbind**. GL.iNet says the cloud service is disabled automatically.
2. **Firmware 4.7 to 4.9.** Click the cloud icon, click the gear in the Cloud Service pop-up, and select **Disable**.
3. **Firmware 4.6 or earlier.** Go to **Applications**, then **GoodCloud**, toggle it off, and click **Apply**.
4. **KVMs.** Per [GL.iNet's KVM guide](https://docs.gl-inet.com/kvm/en/faq/disable_cloud/), log in, click **Cloud Service** at upper right, click the gear, and select **Disable**. To turn it back on, you must log in locally or over Tailscale.

Also install the latest stable security firmware for your exact model. GL.iNet's notice lists the model tables, and says you update from the router's admin page.

## How do you recycle or sell a GL.iNet router safely? {#recycle}

> Unbind the router from GoodCloud, then factory reset it. GL.iNet documents each step but not the order. The order below is ours, and GL.iNet's notice adds extra steps if you suspect compromise.

GL.iNet publishes no retirement checklist. These are its documented steps, in the order we would take them:

1. **Unbind it.** Use the steps above so the router is no longer linked to your account. GL.iNet also lets you remove a device from the Bound Devices list on the GoodCloud site, and says the admin panel syncs the change.
2. **If you know or suspect it was accessed, reinstall the firmware without keeping settings.** GL.iNet's [security notice](https://www.gl-inet.com/en-us/blogs/blog/glinet-security-notice-2026-11-20) calls this the strongest standard recovery when access is known or suspected, and says a reset alone does not install the security fixes. Its [upgrade guide](https://docs.gl-inet.com/router/en/4/tutorials/how_to_upgrade_downgrade_router/) explains the Keep Settings toggle you leave off during the install.
3. **Factory reset it.** [GL.iNet's reset guide](https://docs.gl-inet.com/router/en/4/faq/repair_network_or_reset_firmware/) gives two methods. In the admin panel, go to **System**, then **Reset Firmware**. Or hold the reset button for 10 seconds once the router has fully booted. GL.iNet says this erases your configuration, credentials, and logs.
4. **Replace what lived on it.** If the router connected to GoodCloud, GL.iNet's notice says to change the administrator password and replace VPN keys, SSH keys, and other credentials stored on or reachable from it. An update cannot revoke a key already copied, so remove old keys at the server or VPN end too. Our [SSH key guide](/2024/05/08/secure-ssh-keys/) covers rotation.

One caution comes from the notice. GL.iNet says a normal reset or firmware reinstall might not rewrite every flash region. It adds this does not mean those areas were changed. For a router you think was compromised, we would recycle it through an e-waste channel instead of selling it. This is our view, not GL.iNet's advice.

## What do we still not know? {#limits}

> We do not know how many devices were affected, how GL.iNet opened its connections, what it ran, or whether the older malware is tied to the November attack.

- **Scope.** GL.iNet has not published a count of affected devices or said whether computers attached to affected KVMs were accessed.
- **The older malware.** GL.iNet says it is still checking how the older `urandom_seed` malware reached devices and whether it connects to the November incident.
- **The full account.** GL.iNet's COO said a fact-checked report would follow once the scope is known. No date has been given.
- **One side of the story.** RemoteToHome is an independent partner, not an official source. GL.iNet has not confirmed several of its findings.

If you do one thing today, update the firmware and turn GoodCloud off on any device you do not manage remotely. It takes a few clicks, and it closes the path this incident used.
