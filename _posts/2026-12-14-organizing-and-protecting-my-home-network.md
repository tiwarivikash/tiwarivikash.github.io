---
layout: post
title: "Organizing and protecting my home network with UniFi"
date: 2026-12-14 09:00:00 -0500
description: "How I split my house into four UniFi networks (Home, IoT, Cameras, Guest) without breaking Apple Home, AirPlay or the cameras."
tags: [unifi, home-network, vlan, security, apple-home]
---

Over four days in December I reorganized my home network into four separate networks, so a problem with one device can't spread to the rest of the house. I also made sure nothing we use every day broke along the way. This is how I did it, what surprised me, and what I'd tell anyone trying the same.

## How it started

This whole project began with a weak Wi-Fi signal on the deck.

We had Verizon Fios, with Verizon's router in the garage, where the Fios line comes into the house. A Verizon extender sat upstairs in a bedroom, linked to the router by a coax cable. Both came free with the plan, with no rental fee, and they covered the whole house well except the deck. Whenever I tried to work out there, the connection crawled.

My first thought was to buy another extender. Then I noticed the builder had already wired the house for access points: a Cat6 cable ran from the ceiling on each floor down to the media box in the garage, right next to the router. So why not put a real access point on the first floor?

That's how I found UniFi. The ceiling had a network cable but no power outlet, so I powered the first access point with a PoE injector, which sends power down the same cable. I gave it the same Wi-Fi name and password as the Verizon router, so our devices would join whichever one was closer.

The deck finally had good Wi-Fi, but the setup bothered me. To our phones it looked like one network. In reality it was two separate Wi-Fi networks that knew nothing about each other:

- **They could end up fighting over the same channel.** The Verizon router and the access point each picked a channel on their own. When two of them land on the same or an overlapping channel, they have to take turns on the air, and both get slower. Sharing a name and password doesn't cause this. The lack of coordination does.
- **Moving between them was a hard switch, not a handoff.** Nothing told a phone that a stronger signal was nearby. Phones tend to hang on to the one they're connected to until the signal gets bad, then drop it and join the other. Walking from the garage end of the house to the deck on a video call could freeze it for a moment.
- **I couldn't see the whole picture.** The UniFi software showed only the devices on its access point, and the Verizon router had its own separate page. When something was slow, I couldn't easily tell which one a device was using.
- **Every change had to be made twice.** A new password or security setting had to match on both, or devices would treat them as two different networks.

In a house our size none of this was a disaster, but the fix was easy: a second UniFi access point, with Wi-Fi turned off on the Verizon router and the extender retired. With one controller managing both access points, they use channels that don't overlap, share the same settings and help devices move between them as we walk around the house.

I didn't buy a UniFi gateway or Cloud Key at this point, which most guides assume you need. The UniFi controller is just software, and it runs fine on a Mac. I opened it to set up the access points and could close it when I was done. The access points keep their settings and keep working without it. All I lost while it was closed were the live stats and history.

Next came cameras. PoE injectors weren't enough to power everything, so I added a UniFi PoE switch. The last piece, in early December, was a UniFi Cloud Gateway Ultra to replace the Verizon router, and that's what made separate networks possible.

## Why I did this

Until this month, everything in my house lived on one network: our phones and Macs, the Apple TV, the cameras, the doorbell, the washer, the dishwasher, the thermostat, the sprinkler controller, even the robot vacuum. About 40 devices, all able to talk to each other. We did have a separate IoT Wi-Fi name, but it led to the same network, so it kept nothing apart.

The old Verizon router guarded the front door, which means it blocked strangers on the internet. It did nothing about what happened inside. If one cheap smart device got hacked, it could reach my laptop as easily as I can.

With the gateway, the switch, both access points, and the NVR and its cameras all under one console, I finally had the tools to fix this properly.

## The one rule that shaped everything

Most home VLAN guides say the same thing: put every smart device on its own IoT network and lock it down. If you use Apple Home, that advice is where the trouble starts.

Matter and Apple Home accessories expect to be on the same network as the HomePod and Apple TV that control them. AirPlay and printing work the same way. You can make them work across networks, but it takes extra setup and breaks in odd ways after updates.

So I went the other way. My priority was a better experience, not the tightest possible lockdown, and I used one simple rule:

**If a device talks to Apple devices on the local network, it stays on the main network. If it only talks to its own app in the cloud, it goes on IoT.**

The washer, dishwasher, thermostat and sprinkler only ever talk to their makers' servers, so moving them costs nothing. Their apps work exactly the same from home or away. The smart lights, smart plugs, printer, and the Roku on our spare TV stayed with the Apple TV and HomePod.

## The four networks

I ended up with four networks, each with its own Wi-Fi name or switch ports.

| Network | What lives there | What it can reach |
| --- | --- | --- |
| Home | Phones, Macs, iPads, Apple TV, HomePod mini, smart lights, smart plugs, printer, Roku | Everything |
| IoT | Washer and dryer, dishwasher, thermostat, sprinkler, water softener, Moen water shutoff and leak sensors, robot vacuum and a few other smart-home gadgets | The internet only. It can answer Home, but never start a conversation with it |
| Cameras | The camera recorder and its cameras | The internet only, same rules as IoT |
| Guest | Visitors' phones | The internet only. Guests can't see my devices or each other |

The firewall rule in plain English: my phone can open any device's app or web page, and the device can reply. A device on IoT or Cameras can never reach into my home network on its own. If something there gets compromised, it's stuck there.

## How I rolled it out

I didn't flip everything at once. I split the work into small stages, each one easy to undo, and checked that everything still worked before moving on.

1. **Prep.** I gave the important devices fixed addresses (switch, access points, Apple TV, HomePod, Mac mini, printer) and moved automatic addresses up to .100 and above. That way nothing would grab a new address in the middle of the move.
2. **Guest Wi-Fi.** A new guest network, isolated from everything. It was the easiest win, and it let me hand out a password that isn't my main one.
3. **Empty networks.** I created the IoT and Cameras networks and their firewall rules with nothing in them yet, so I could check the rules before any device depended on them.
4. **Apple devices first.** I changed the main Wi-Fi password, now that guests have their own network. Every Apple Home device had to rejoin anyway, so I made sure each one landed on the main network before anything moved to IoT.
5. **IoT Wi-Fi.** I pointed the existing IoT Wi-Fi name at the new IoT network. Because the name and password didn't change, the appliances reconnected by themselves, with no re-pairing.
6. **Wired devices.** I moved the switch port for a wired smart-home hub to IoT.
7. **Cameras.** I moved the NVR and its cameras to the Cameras network together, so recording never had to cross between networks.
8. **Finishing touches.** WPA2/WPA3 on the main Wi-Fi, encrypted DNS, an internet block for the smart lights and plugs, and a honeypot on IoT.

The actual changes took four evenings. Most of each one was checking apps, not clicking buttons.

## What tripped me up

A few things in UniFi caught me out. None was hard to fix, but each cost me a few minutes of head-scratching.

- **192.168.1.20 is off limits.** I tried to give my Mac mini that address and UniFi refused. It's reserved as a fallback address for UniFi devices. I put all my fixed addresses between .50 and .99 instead.
- **The "IPv4 Address" field is the router itself.** I wanted to move the start of the automatic address range to .100 and typed it into that field. That changed the router's own address, and everything dropped off the network until I changed it back. To change the automatic range, turn off Auto-Scale Network first. Then you can set where the DHCP range starts.
- **Picking the Guest network quietly switches on a sign-in page.** When I attached my new guest Wi-Fi to the Guest network, UniFi flipped it to Hotspot mode with a captive portal. I set it back to Standard and turned the landing page off.
- **Devices don't always notice they've moved.** When I moved a wired hub, the dishwasher and the cameras, several kept their old address until their connection actually dropped. Unplugging the cable, or switching the device off and on, fixed it every time.
- **Turning a switch port off and on resets it.** UniFi puts the port back on the default network with every network allowed, so you have to set it again before you save.
- **Apple's private Wi-Fi addresses can break fixed IPs.** When my Mac mini rejoined with the new password, it used a different private address, and UniFi treated it as a new device. I moved the fixed address to the new entry and set Private Wi-Fi Address to Fixed on the Mac.

## Block or watch: the smart lights and plugs

Keeping the smart lights and plugs on my main network bothered me a little. They're the cheapest, least-updated devices on that network, and they sit next to my laptop.

My first idea was an alert instead of a block: tell me if they reach the internet. That doesn't work, because these devices talk to their cloud constantly. An alert would fire all day.

What tipped it was the plugs' own track record. Mine are TP-Link Tapo, and in 2023 university researchers found four flaws in the Tapo P100 plug that let an attacker impersonate it or replay its commands. TP-Link fixed them about eight weeks after the report ([University of Catania](https://www.dmi.unict.it/giamp/smartbulbscanbehackedtohackintoyourhousehold/)), which is a fair response, but nobody knew the plugs were exposed until researchers went looking. Plenty of smaller brands don't publish security advisories at all. I didn't want my protection to depend on how fast any company finds and patches its bugs.

So I added one firewall rule that blocks those lights and plugs from the internet entirely. Apple Home still controls them, because that happens locally through the HomePod and Apple TV. The schedules and automations still run too. The only thing I lose is the makers' own apps, and if I ever need a firmware update, I pause the rule for ten minutes.

Everything on IoT keeps its internet access on purpose. My Moen leak sensors are only useful if they can send an alert to my phone, and that alert goes through Moen's servers. They just can't reach into the rest of the house.

## Where it ended up

Every device is on the network it belongs on, and nothing in Apple Home, AirPlay or the camera app noticed the change. On top of the four networks I now have:

- Intrusion prevention watching traffic on all four networks, using UniFi's free threat signatures
- WPA2/WPA3 mixed mode on the main Wi-Fi, so devices that support WPA3 use it and older ones still join on WPA2
- Encrypted DNS, so my internet provider can no longer read our DNS lookups, though it can still see which servers we connect to
- A honeypot on IoT, a fake device that alerts me if anything there starts poking around

And a speed test afterwards showed 303 Mbps down and 353 Mbps up on a 300/300 plan, so none of this slowed anything down.

## What I gave up on purpose

- Apple Home devices share a network with our phones and Macs. That's the price of things just working, and the internet block on the lights and plugs narrows the gap.
- IoT and camera devices keep full internet access, because their apps need it.
- I skipped the paid CyberSecure tier and remote-access VPN for now. The free features cover what a house needs.

## If you're doing this yourself

- Decide your rule first. Mine was "does it talk to Apple devices locally?", and it answered every "where does this go?" question.
- Create the new networks empty and test the firewall before moving anything.
- Move one group at a time, and give each stage a day or two before the next.
- Keep the same Wi-Fi name and password when you move the IoT Wi-Fi to its new network. Your appliances will follow without re-pairing.
- When a device keeps its old address, unplug it. That fixed every stubborn device I had.
- Write it all down as you go. My notes made this post easy to write.
