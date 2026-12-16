---
layout: post
title: "Organizing and protecting my home network with UniFi"
date: 2026-12-14 09:00:00 -0500
description: "How a weak Wi-Fi signal on the deck turned into a year of UniFi upgrades, and finally four separate networks (Home, IoT, Cameras, Guest) that didn't break Apple Home, AirPlay or the cameras."
tags: [unifi, home-network, vlan, security, apple-home]
---

It started with a slow connection on the deck. A year later, the house runs on four separate networks, and a hacked smart plug can't reach my laptop. Nothing about it was planned. Each step solved one small problem and set up the next. This is how it unfolded, what surprised me along the way, and what I'd tell anyone trying the same.

## A weak signal on the deck

In the fall of 2025 we had Verizon Fios. Verizon's router sat in the garage, where the Fios line comes into the house, and a Verizon extender sat upstairs in a bedroom, linked to the router by a coax cable. Both came free with the plan, with no rental fee, and they covered the whole house well except the deck. Whenever I tried to work or join a Zoom call on the deck, the connection crawled.

My first thought was to buy another extender. Then I noticed the builder had already wired the house for access points: a Cat6 cable ran from the ceiling on each floor down to the media box in the garage, right next to the router. So why not put a real access point on the first floor?

That's how I found UniFi. In late November I ordered my first access point. The ceiling had a network cable but no power outlet, so I powered it with a PoE injector in the media box, which sends power up the same cable. I gave it the same Wi-Fi name and password as the Verizon router, so our devices would join whichever one was closer.

I didn't buy a UniFi gateway or Cloud Key, which most guides assume you need. The UniFi controller is just software, and it runs fine on a Mac. I opened it to set up the access point and closed it when I was done. The access point keeps its settings and keeps working without it. All I lost while it was closed were the live stats and history.

The deck finally had good Wi-Fi, but the setup bothered me. To our phones it looked like one network. In reality it was two separate Wi-Fi networks that knew nothing about each other:

- **They could end up fighting over the same channel.** The Verizon router and the access point each picked a channel on their own. When two of them land on the same or an overlapping channel, they have to take turns on the air, and both get slower. Sharing a name and password doesn't cause this. The lack of coordination does.
- **Moving between them was a hard switch, not a handoff.** Nothing told a phone that a stronger signal was nearby. Phones tend to hang on to the one they're connected to until the signal gets bad, then drop it and join the other.
- **I couldn't see the whole picture.** The UniFi software showed only the devices on its access point, and the Verizon router had its own separate page. When something was slow, I couldn't easily tell which one a device was using.
- **Every change had to be made twice.** A new password or security setting had to match on both, or devices would treat them as two different networks.

In a house our size none of this was a disaster. But it nagged at me all winter.

## Making it one Wi-Fi

In March I fixed it. I ordered a second access point for the other floor, along with a UniFi PoE switch for the media box in the garage. Then I turned off Wi-Fi on the Verizon router and retired the extender and the PoE injector.

Now one controller managed both access points. They use channels that don't overlap, share the same settings and help devices move between them as we walk around the house. For the first time, the Wi-Fi felt like one network.

## Cameras

By summer I wanted better cameras: one above the garage looking at the driveway, and one covering the backyard. Our existing cameras uploaded everything to the the cloud and charged a subscription for continuous recording. I wanted neither. Wired PoE cameras that record to a recorder (an NVR) at home solve both. I looked at Reolink and UniFi and picked UniFi, since the rest of my network already ran on it.

The wiring took more thought than the cameras did. There was no cable to the spot above the garage, so I hired a contractor to run one from the garage. The backyard was easier. The study room already had a cable from the garage, and the recorder could go there.

I had first planned to put the recorder, a UniFi NVR, in the garage media box with everything else. Then I read several articles warning that the NVR could overheat in a garage media box over the summer. So it went into the study room, inside the house. The backyard camera plugs straight into it. The front camera plugs into the switch in the garage instead. That was cheaper than running another cable to the study, and the switch could already power it.

In mid-July the NVR, a hard drive and a G5 camera arrived. I set everything up and tested it with the G5 before buying more. Once I was happy with it, I ordered a G6 for the driveway at the end of the month.

## Everything on one network

By now the gear was all UniFi, but the network underneath was still the Verizon router's, and everything in my house lived on it: our phones and Macs, the Apple TV, the cameras, the doorbell, the washer, the dishwasher, the thermostat, the sprinkler controller, even the robot vacuum. About 40 devices, all able to talk to each other. We did have a separate IoT Wi-Fi name, but it led to the same network, so it kept nothing apart.

The Verizon router guarded the front door, which means it blocked strangers on the internet. It did nothing about what happened inside. If one cheap smart device got hacked, it could reach my laptop as easily as I can.

So at the end of November I ordered the last piece, a UniFi Cloud Gateway Ultra, to replace the Verizon router. When it arrived in early December, I moved the network settings from the controller on my Mac to the gateway. How I did that deserves its own post. After that, the gateway, the switch, both access points, and the NVR and its cameras were all under one console, and I finally had the tools to split the house into separate networks.

## The one rule that shaped everything

Most home VLAN guides say the same thing: put every smart device on its own IoT network and lock it down. If you use Apple Home, that advice is where the trouble starts.

Matter and Apple Home accessories expect to be on the same network as the HomePod and Apple TV that control them. AirPlay and printing work the same way. You can make them work across networks, but it takes extra setup and breaks in odd ways after updates.

So I went the other way. My priority was a better experience, not the tightest possible lockdown, and I used one simple rule:

**If a device talks to Apple devices on the local network, it stays on the main network. If it only talks to its own app in the cloud, it goes on IoT.**

The washer, dishwasher, thermostat and sprinkler only ever talk to their makers' servers, so moving them costs nothing. Their apps work exactly the same from home or away. The smart lights, smart plugs, printer, and the Roku on our spare TV stayed with the Apple TV and HomePod.

That rule gave me four networks:

| Network | What lives there | What it can reach |
| --- | --- | --- |
| Home | Phones, Macs, iPads, Apple TV, HomePod mini, smart lights, smart plugs, printer, Roku | Everything |
| IoT | Washer and dryer, dishwasher, thermostat, sprinkler, water softener, Moen water shutoff and leak sensors, robot vacuum and a few other smart-home gadgets | The internet only. It can answer Home, but never start a conversation with it |
| Cameras | The camera recorder and its cameras | The internet only, same rules as IoT |
| Guest | Visitors' phones | The internet only. Guests can't see my devices or each other |

The firewall rule in plain English: my phone can open any device's app or web page, and the device can reply. A device on IoT or Cameras can never reach into my home network on its own. If something there gets compromised, it's stuck there.

## Four evenings in December

I didn't flip everything at once. I moved one small piece at a time, made sure each step was easy to undo, and didn't go on until everything still worked. The changes themselves were quick. Most of each evening went to opening apps to check nothing had broken.

I started by giving the important devices fixed addresses: the switch, the access points, the Apple TV, the HomePod, the Mac mini and the printer. I also moved the automatic addresses up to .100 and above, so nothing would grab a new address in the middle of the move. UniFi tripped me up twice before I'd even started. It refused to give my Mac mini 192.168.1.20, because that address is reserved as a fallback for UniFi devices, so I put all my fixed addresses between .50 and .99 instead. Then, to move the automatic range, I typed .100 into the "IPv4 Address" field. That field is the router's own address. Everything dropped off the network until I changed it back. The right way is to turn off Auto-Scale Network first, and then you can set where the DHCP range starts.

The guest network came next, because it was the easiest win, and it meant I could hand visitors a password that isn't my main one. When I attached the new guest Wi-Fi to the Guest network, UniFi quietly switched it to Hotspot mode with a sign-in page. I set it back to Standard and turned the landing page off.

Then I created the IoT and Cameras networks and their firewall rules, with nothing in them yet. That let me check the rules before any device depended on them.

With guests on their own network, I could finally change the main Wi-Fi password, which we had shared with visitors in the past. Every Apple Home device had to rejoin anyway, so I made sure each one landed on the main network before anything moved to IoT. My Mac mini caused the one surprise here. It rejoined with a new private Wi-Fi address, and UniFi treated it as a brand-new device without its fixed address. I moved the fixed address to the new entry and set Private Wi-Fi Address to Fixed on the Mac.

The appliances were the easy part. I pointed the existing IoT Wi-Fi name at the new IoT network, and because the name and password didn't change, they reconnected by themselves, with no re-pairing.

The wired devices took more coaxing. I moved the switch port for a wired smart-home hub to IoT, and later the NVR and its cameras to Cameras, all together so recording never had to cross between networks. Several devices, including the dishwasher and the cameras, kept their old address until their connection actually dropped. Unplugging the cable, or switching the device off and on, fixed it every time. I also learned that turning a switch port off and on resets it: UniFi puts it back on the default network with every network allowed, so you have to set it again before you save.

The last evening went to finishing touches: WPA2/WPA3 on the main Wi-Fi, encrypted DNS, an internet block for the smart lights and plugs, and a honeypot on IoT.

## Block or watch: the smart lights and plugs

Keeping the smart lights and plugs on my main network bothered me a little. They're the cheapest, least-updated devices on that network, and they sit next to my laptop.

My first idea was an alert instead of a block: tell me if they reach the internet. That doesn't work, because these devices talk to their cloud constantly. An alert would fire all day.

What tipped it was the track record of devices like these. For example, in 2023 university researchers found four flaws in the Tapo P100 plug that let an attacker impersonate it or replay its commands. TP-Link fixed them about eight weeks after the report ([University of Catania](https://www.dmi.unict.it/giamp/smartbulbscanbehackedtohackintoyourhousehold/)), which is a fair response, but nobody knew those plugs were exposed until researchers went looking. Plenty of smaller brands don't publish security advisories at all. I didn't want my protection to depend on how fast any company finds and patches its bugs.

So I added one firewall rule that blocks those lights and plugs from the internet entirely. Apple Home still controls them, because that happens locally through the HomePod and Apple TV. The schedules and automations still run too. The only thing I lose is the makers' own apps, and if I ever need a firmware update, I pause the rule for ten minutes.

Everything on IoT keeps its internet access on purpose. My Moen leak sensors are only useful if they can send an alert to my phone, and that alert goes through Moen's servers. They just can't reach into the rest of the house.

## Where it ended up

Every device is on the network it belongs on, and nothing in Apple Home, AirPlay or the camera app noticed the change. Intrusion prevention watches traffic on all four networks, using UniFi's free threat signatures. The main Wi-Fi runs WPA2/WPA3 mixed mode, so devices that support WPA3 use it and older ones still join on WPA2. Encrypted DNS means my internet provider can no longer read our DNS lookups, though it can still see which servers we connect to. And the honeypot on IoT, a fake device, will alert me if anything there starts poking around.

None of it slowed us down, either. A speed test afterwards showed 303 Mbps down and 353 Mbps up on a 300/300 plan.

It isn't a perfect lockdown, and that's on purpose. Apple Home devices share a network with our phones and Macs. That's the price of things just working, and the internet block on the lights and plugs narrows the gap. IoT and camera devices keep full internet access, because their apps need it. And I skipped the paid CyberSecure tier and remote-access VPN for now. The free features cover what a house needs.

## If you're doing this yourself

- Decide your rule first. Mine was "does it talk to Apple devices locally?", and it answered every "where does this go?" question.
- Create the new networks empty and test the firewall before moving anything.
- Move one group at a time, and give each stage a day or two before the next.
- Keep the same Wi-Fi name and password when you move the IoT Wi-Fi to its new network. Your appliances will follow without re-pairing.
- When a device keeps its old address, unplug it. That fixed every stubborn device I had.
