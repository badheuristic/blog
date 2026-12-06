---
title: what the pipeline didn't show me
date: 2026-11-14
summary: "Ten days of moving the hub location work off the spreadsheet: what got in the way, what I got wrong, and what I'd do differently."
tags: [data, workflow, lessons]
draft: true
---

My last entry ended with a plan: take the parts of the hub location work that need to last out of the spreadsheet and put them in the main application. Ten days later most of that is done. The validation runs on a schedule on a server instead of on my laptop. It reads its inputs straight from a copy of the production database. Its results and rules are loaded into the application, reviewers answer on a map page instead of in a sheet, and hubs at "ready" will soon move to their checked location on their own once a week. Getting there was harder than I expected, though, and not always because of the code.

The first difficulty was that almost every step depended on someone else. I don't have production access, so every environment value, every deploy and every database permission went through a colleague, often at the end of their working day in a different timezone. The person who signed off each batch of corrections was out of office when a batch was ready. Neither is unusual, but I had designed the process as if they weren't there: each batch of corrections was a file, a merge request and a sign-off. Every one of those was a point where the work stopped until a particular person was free. My manager put it plainly. The pipeline should work with no software engineering intervention, and merge requests count as intervention. So the thing that gets approved is now the rules, once, through their own review and decision log entry. The job applies whatever those rules produce, every change is recorded, and there's an undo for when something goes wrong.

The second difficulty was the data itself. Two things I took at face value turned out to mean something else. Submissions from the field app carried a "Dupe" label, and I'd been excluding them. It turned out the label was put on every submission after a hub's first one, good or bad, so it was hiding later readings rather than bad ones. Dropping the exclusion showed a few hubs where a second person had submitted a point far from the first, which nobody had seen. The other was the hub phones' GPS. A tight cluster of readings looks like strong evidence, but it only shows the phone stayed in one place, not that the place is the hub. Some tight clusters sat hundreds of metres from where the hub actually was. I'd also set the threshold for "tight" at 10 m before measuring anything. When I did measure it against an independent reading, 30 m held up just as well, and a lot of hubs had been waiting for no reason.

Then there were my own mistakes.

The biggest was that I got fixated on the infrastructure. The scheduling, the database and the sync were satisfying to build, and every part of them could be checked. Meanwhile, over two hundred hubs that needed a person to look at them had no way to get in front of one. They weren't on the review page and they weren't on any list someone owned. The pipeline was running fine and it was quietly leaving them behind. I only saw it when I sat down and went through each group of hubs by hand, a few days before a deadline, and had to ask my manager to hold off pushing the field teams until those hubs had somewhere to go.

I also deferred a guard and then forgot why I'd deferred it. Early on I noticed that the hub edit form could put an old location back: someone opens the page, a correction lands, they save, and the correction is undone. I decided not to guard against it for the first batch, because the next validation run would catch a revert within three hours and a person would see it. That was a reasonable call while a person was watching each batch. Making the updates automatic removed that person, so the guard went from optional to necessary.

Some mistakes were about order. I came close to switching the validation to read field submissions from the database while one submission still existed only in the spreadsheet. It would have quietly dropped out. Locally, I compared review answers that were still being read from the spreadsheet against ones from the database, and the counts didn't match. The spreadsheet had duplicates and my local settings still pointed at the old source. A runbook for a production step was missing a deploy between two steps, and it didn't mention an upload size limit that would have rejected the request before the application saw it. None of these broke anything, but each was only caught because someone stopped to check.

That leads to the last one. A few times I said where something ran, or what access something had, without checking. Some of those claims came from my tools and I repeated them as fact. Each one was wrong in a small way that cost a round of messages to correct.

What I'm taking from this:

- **Check that every item has a way to finish, not just that the pipeline runs.** A working pipeline tells you nothing about the cases it doesn't route anywhere. Counting what's stuck and why is part of the job, and it should happen weekly, not the week of the deadline.
- **Find out what a label or field means from how it's used, not from its name.** "Dupe" and "high confidence" both meant something narrower than they said.
- **Measure a threshold before it becomes a rule.** A guessed number written into the config is treated as a decision by everyone who reads it later.
- **Approve the rules, not each output, when the outputs are frequent.** Per-batch sign-off feels safer, but it makes the work wait on whoever is free, and in practice it gets rubber-stamped. Rules that are reviewed once, a record of every change, and an undo are safer and don't stall.
- **When you remove a person from a loop, list what they were catching.** Every check I deferred because "someone will notice" had to be built once nobody was looking.
- **Before switching a source, compare what the old and new ones hold.** And retire the old path everywhere, including local settings, or it keeps answering.
- **Don't say it unless you've checked it.** "I think it runs on the server" and "it runs on the server" lead to different decisions. That applies to what I tell people and to what I repeat from my tools.
- **Write for what the reader has to do.** Messages and merge requests got shorter and clearer every time I cut them back to the decision or action needed. A reviewer who only has to merge doesn't need a runbook.

The spreadsheet isn't gone yet. A couple of lists people work from still live there until they have owners. But the location data, its evidence and its history are in the database now, and corrections will happen without anyone having to remember to run them.
