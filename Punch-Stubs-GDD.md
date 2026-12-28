# Punch Stubs

Game design document / Concept v0.1 / 27 December 2026

A lottery booth roguelite about making the right holes in the wrong tickets.

![Punch counter](mockups/punch-counter.png)

The punch counter. One selection lines up three tickets. A punch through an old hole, $10 and ×3 pays $60.

> Every punch spends a prize and makes a hole. Keep one ticket, and the holes you made become multipliers in the next round.

---

## 01 / Direction / The promise

*PDF page 2*

Lead with a small decision. You have one punch left and need $18. A safe corner pays $18. A second option pays $20 but uses the ×5 you wanted to keep. Which ticket will you take into tomorrow?

### What should feel good

**Line it up.** Turn a paper ticket and watch three highlighted positions change together. The receipt shows the arithmetic before you commit.

**Punch it.** Hear the spring load, see a clean circle fall away and watch the mechanical counter snap into place. Even a $3 win should feel physical.

**Break the odds.** Start by finding a good corner. End by engineering a press that turns scraps into tickets and tickets into another shower of scraps.

### How to read this handoff

**Core** covers the identity of the game. Keep the simultaneous punch, the choice of a used ticket and the permanent Prize Wall.

**Proposed rules** fill in details the concept left open. All quantities, odds, costs and timings are starting values for playtesting. The mockups guide art direction. Written rules take precedence over incidental artwork.

**Expansion** describes the larger game. The first playable version has a separate scope on page 18. No engine, deployment target or implementation is committed.

### Reading map

| Pages | Design questions |
| --- | --- |
| 3–5 | How does a turn work? What carries over? How is a receipt calculated? |
| 6–10 | Which symbols, tickets, bosses, purchases and tools shape a run? |
| 11–16 | What makes the skill tree huge? Which combinations change the rules? |
| 17–20 | How should it feel? What should a future team test and decide first? |

_Creative references include Scritchy Scratchy for tactile feedback, Dice A Million for scaling, Fishing Inc and Paperclip for progression, and the desk work in Papers, Please. The booth, art and mechanics are original proposals._

---

## 02 / Core loop / One stack, three punches

*PDF page 3*

The booth sells strange lottery tickets on a fading amusement pier. Each customer brings a quota. Pay it before the press runs dry or close for the night. All money is fictional.

### The round

**1. Deal.** Lay out three face-up 3×3 tickets. Start the first round with a sample stub bearing two old holes, a cash-heavy ticket and a multiplier ticket. Later, fill empty slots around the ticket you kept.

**2. Align.** Pick any cell. Highlight the same screen position on every ticket. You have two shared quarter-turns per round. One turn rotates one ticket 90° clockwise or counterclockwise. Its marks and holes travel with it.

**3. Preview.** Inspect the exact payout or the labeled range for a random effect. Trying a rotation is free until the punch confirms the arrangement. Undoing an uncommitted turn returns its cost.

**4. Punch.** Spend one of three punches. Resolve the selected cells together. The press cuts through fresh symbols and leaves holes. A cut made this round never doubles its own payout.

**5. Decide.** Once the quota is met, cash out immediately or use the remaining punches to prepare a better stub. Extra score earns no shop money by default. Each unspent base punch earns one extra coin.

**6. Keep.** Preview the next-round state of all three tickets. Choose one to carry forward with its remaining symbols and new holes. Discard the others, visit the shop and deal again.

### When a run ends

A shortfall after the last punch ends the run. Resolve all triggered effects and refunds first. If no legal target remains, settle immediately against the quota. Clearing the final boss wins the run. The results screen always shows permanent progress.

> Why spend a punch after winning? A corner hole can meet four different corners as a ticket turns. A center hole can only ever meet the center. Sometimes it pays to leave the booth early.

---

## 03 / Worked example / One punch, two rounds

*PDF page 4*

This two-deal tutorial starts from the cover mockup with $40 toward a $100 quota and two punches left. It skips the campaign’s Paper Jam boss so you can practice aligning a fresh ticket.

### Round 3. Take the top right

| Ticket | Selected cell | What happens on the punch |
| --- | --- | --- |
| Old Stub | Old hole ×2 | Doubles this payout, then becomes an ordinary empty hole. |
| Payday | $10 | Adds ten dollars to the base and leaves a new hole. |
| Triple Dip | ×3 | Triples the base and leaves a new hole. |

> Receipt     $10 × 2 × 3 = $60. The counter moves from $40 to $100. One punch remains.

### Why keep Triple Dip?

Triple Dip still has a ×2 on the middle left. Payday still has a ×2 in the center. Both will have a new top-right bonus hole. The edge multiplier can rotate to meet an edge prize. The center multiplier stays put.

You could punch the middle left for ($8 + $3) × 2 = $22. That would replace Triple Dip’s printed ×2 with a temporary ×2 hole and forfeit one shop coin. Instead, cash out, take the coin and keep Triple Dip.

### Tutorial round 4. Use what you made

The retained top-right hole lights up. A new ticket shows $15 in its top-left corner and the other shows ×4 in its top-right corner. Rotate the $15 ticket clockwise once. The top-right punch pays $15 × 2 × 4 = $120. One rotation remains.

### What the example teaches

The $60 punch gave you a second way to win. You spent the ×3, kept another multiplier, earned a coin and chose exactly where tomorrow’s bonus would appear.

_The screenshot shows an illustrative interface. A live board would also mark positions spent earlier that round and distinguish newly cut holes from active ones._

---

## 04 / Rules / How a punch pays

*PDF page 5*

Without upgrades, add cash first, then multiply. A stack of multipliers with no cash pays zero. Round down once per payout after all adjustments. Never multiply the running quota total.

| Aligned cells | Result | Reason |
| --- | --- | --- |
| $5, $10, $3 | $18 | Cash values add. |
| $10, ×3, ×5 | $150 | Printed multipliers stack multiplicatively. |
| Old hole, $10, ×3 | $60 | An active hole counts as ×2. |
| $100, ×10, VOID | $0 | VOID cancels this position before bonuses. |
| New hole, $8, ×2 | $16 | A fresh cut adds neither cash nor a bonus. |

### Resolution order

**Lock the board.** Spend the punch and staged rotations. Snapshot visible positions, resolve any random symbols once and apply replacements. Previewing never rolls the dice.

**Check each position.** A VOID cancels that position’s ordinary rewards and triggers. Cut its fresh cells anyway. Explicit insurance effects may still pay. Other positions in a pattern score separately.

**Count and cut.** Add cash, apply multipliers, then apply active round effects and boss rules. Mark fresh symbols as cut and active old holes as used. Triggered positions resolve in reading order. Pay each physical cell at most once per press.

**Settle.** Apply queued future effects, refunds and confetti. Check quota only after the full chain. The receipt lists individual contributions and the final net amount.

### The lifetime of a hole

A newly cut cell is empty until the next deal. On a kept ticket it becomes an active ×2 for one round, usable once. After use or expiry it stays empty, even if kept again. An unused printed symbol survives. A position needs at least one uncut printed symbol to be a legal target.

_This one-round lifetime is a proposed safeguard against carrying one fully perforated ticket forever. The Black Hole build deliberately bends it._

---

## 05 / Catalogue / Symbols and chain reactions

*PDF page 6*

The first eight entries form the proposed starter set. A hole is a cell state that acts like a symbol. The final four entries add more complex interactions later.

| Starter symbol | Effect and limits |
| --- | --- |
| Cash | Adds its printed dollar value. Early prizes range from $3 to $20. |
| Multiplier | Multiplies total cash at this position by its printed factor. |
| Old hole | Adds a ×2 factor once. Show a gold rim and a visible ×2 badge. |
| VOID | Pays zero here, consumes the cut and cancels local triggers. |
| Star | Activates the four orthogonal neighbors on its own ticket. Resolve each as an extra position across the stack, skipping repeats. |
| Bomb | Punches all eight surrounding positions within the grid. A corner reaches only three. Never wrap across edges. |
| Dice | Rolls one integer from 1 to 20 with equal odds. Use it as a multiplier. Show the minimum and maximum possible payout. |
| Crown | Doubles payouts from the next manual press onward for this round. Two crowns give ×4. The triggering chain gets no benefit. |

| Expansion | Effect and limits |
| --- | --- |
| Magnet | Pulls uncut orthogonal cash on its ticket into this base amount. Mark the pulled cells as cut to prevent a second payment. |
| Joker | Copies the aligned printed cash or multiplier producing the highest local payout. Break ties left to right. No copying other wilds. |
| Recycle | Restore a previously spent printed cell on this ticket after the press. The player chooses. A restored cell loses its pending hole bonus. |
| Rainbow | Choose a basic symbol from a displayed list before committing. No recursive wilds or additional rolls on preview. |

### Reading a chain

A Star at the center reaches four edges. If one edge contains a Bomb, its neighbors join the queue once. A VOID at a different edge cancels only that edge. The receipt names the first trigger and groups the remaining payouts beneath it.

_A Star or Bomb contributes no cash by itself. In the starter set, expand each position once per press. Never let two adjacent bombs continually call each other._

---

## 06 / Catalogue / What comes off the roll

*PDF page 7*

Each ticket should advertise a strategy at a glance. The player can read every symbol before punching. Randomness comes from the deal, the shop and clearly marked risk symbols.

| Starter ticket | Nine starting positions | Reason to keep it |
| --- | --- | --- |
| Old Stub | 2 active holes, 6 cash, 1 VOID | Start with a usable pair of corners. Later copies can offer different hole patterns. |
| Payday | 7 cash, 1 multiplier, 1 VOID | Reliable base cash for a stack full of multipliers. |
| Triple Dip | 5 cash, 3 multipliers, 1 VOID | Save a large printed multiplier for the next deal. |
| Firecracker | 5 cash, 1 Star, 1 Bomb, 2 VOID | Clear several positions to prepare a heavily punched stub. |
| High Roller | 5 cash, 2 Dice, 1 multiplier, 1 VOID | Take a visible risk when safe moves fall short. |
| Royal Run | 5 cash, 1 Crown, 2 multipliers, 1 VOID | Keep the Crown for the first press of a new round. |

### Deal rules for a first playtest

Use a fixed opening deal for the tutorial. Later deals shuffle each ticket’s contents and preserve the player’s selected stub exactly. Give each fresh ticket at least one cash corner and one cash edge, subject to its printed mix.

Before presenting a deal, check that a legal cash payout exists. For the first stage, require a route to quota within the available presses and turns using ordinary results, without relying on a lucky die. Reshuffle fresh tickets only. Use a known good cash-heavy deal if repeated shuffles fail.

### Avoid nine versions of the same ticket

New families should change how players choose positions. A mirror ticket rewards symmetric holes. A train ticket pays for a continuous route. Carbon paper copies one symbol onto the next ticket. Reserve cosmetic variants for collection rewards.

_The mockup’s Round 3 layout is an art reference. Its mix of symbols may differ from the starter templates. A saved ticket can also have a different composition after play._

---

## 07 / Run structure / From the pier to orbit

*PDF page 8*

A full run targets 20–30 minutes. Each of six venues has three normal rounds and a fourth boss round. The 24 rounds allow roughly 50–75 seconds each, including shop time. There is no turn timer.

| Venue | Target quota¹ | Boss | Special rule |
| --- | --- | --- | --- |
| Street Kiosk | $50 | Paper Jam | No rotations. Deal a board that can be solved as printed. |
| Gas Station | $250 | The Taxman | Keep half of each payout, rounded down. Show net amounts. |
| Carnival | $2,500 | The Auditor | Cap each individual multiplier at ×5 before combining factors. |
| Casino | $50,000 | The Counterfeiter | Two marked spots hide fakes. Inspect one for free per press. A fake resolves as VOID. |
| National Lottery | $1 million | The Shredder | Remove one warned row after each manual press. Removed cells never create bonus holes. |
| Intergalactic Sweepstakes | $1 billion | The House | Copy the highest-rarity equipped upgrade as a surcharge. Show the exact cost before the round. |

_¹ These are illustrative mid-stage targets. The first stage starts at $50. The later leaps assume major changes to ticket denominations and upgrade combinations._

### Escalation without guesswork

Show the next boss and quota before the last shop of each venue. A player investing in rotations should see Paper Jam coming. Let that player buy a ticket with a guaranteed center prize.

For The House, break rarity ties by earliest purchase. Its surcharge might add $50 per free punch or a fixed premium per active multiplier. Each eligible upgrade needs a named countereffect with a visible cap.

### Early balance sheet

Try $50, $75, $100 and $100 for the Street Kiosk. Try $150, $200, $250 and $200 net for the Gas Station. Introduce larger base prizes before the second venue. Test both bosses with a starter loadout.

_Track the typical score, top score and failure rate separately. A rare chain worth millions should not determine what an ordinary run must earn._

---

## 08 / Rewards / The shop and the cash drawer

*PDF page 9*

Separate the number that beats a quota from the money that buys upgrades. That keeps a spectacular jackpot from buying the entire shop at once.

| Resource | How it is earned | When it resets |
| --- | --- | --- |
| Dollars | Score from punches. Only the current quota matters. | Every round |
| Shop coins | 3 per clear, 1 per unused base punch, 2 extra per boss. | End of run |
| Confetti | One piece per fresh cell cut. Also called scraps. Some upgrades spend it automatically. | End of run |
| Prize stubs | 1 per clear plus 2 extra per boss. A first-ever failed run gives 1 consolation stub. | Permanent wallet |

### A quick stop between rounds

Offer three run upgrades, one previewed replacement ticket and a reroll button. Show the next quota and boss rule. A ticket bought here fills a fresh slot on the next deal. Never overwrite the player’s kept ticket.

**Prices.** Common upgrades cost 3 coins, uncommon 5 and rare 8. A replacement ticket costs 2. The first reroll costs 1 and each subsequent reroll costs one more. Reset that price at the next shop.

**Pacing.** Make buying optional. Keep the first shop simple with at least one affordable upgrade. After a boss, let the player take one of three free upgrades before shopping, except after the last boss.

**Loadout.** Try six active upgrade slots. At capacity, show the replacement consequences before purchase. No duplicate upgrades unless the description includes a stack limit.

### Example transaction

With no coins saved, meet a quota in two of three punches. Take 3 clear coins plus 1 unused-punch coin. Buy a 3-coin spring and bank the remaining coin. The $100 on the scoreboard resets. The 1 prize stub stays in your permanent wallet.

_Use different symbols and names for a kept ticket and a prize stub. “Keep this ticket” preserves paper. “Spend 8 stubs” purchases a permanent unlock._

---

## 09 / Equipment / Choose a punch

*PDF page 10*

Starting equipment changes the action the player performs. The first three tools test single-target accuracy, multiple targets and a change in geometry. The remaining five are expansion concepts.

| Tool | Signature action | Tradeoff |
| --- | --- | --- |
| Standard | One selected position per press. Three presses and two turns. | No special drawbacks. Use as the baseline. |
| Office Punch | Also hits the cell immediately to the right. At the edge, show only the valid cell. | Two base presses per round. A VOID affects its own position. |
| Star Punch | Also hits every immediately diagonal neighbor. | Two base presses and one rotation. Center hits five positions. |
| Stapler | Bind two tickets for the run. They rotate and carry forward as one pair. | One fewer fresh slot. Cannot also take Carbon Copy. |
| Scissors | Swap two symbols on one ticket before the first punch. | Uses both rotation charges. Holes cannot move this way. |
| Golden Punch | Earn a coin for every six fresh symbols destroyed. | Two base presses. Bonus coins cap at two per round. |
| Rusty Punch | Triple the payout on a working press. A visible one-in-four risk of a jam pays zero. | A jam consumes a press but leaves the paper intact. |
| Shredder | Destroy a chosen ticket for the sum of its printed cash. | No multipliers on that action. Cannot keep the shredded ticket. |

### How equipment is discovered

Start with Standard. Unlock Office Punch by hitting the selected cell and its immediate right neighbor in one punch. Then unlock Star Punch by reaching at least five distinct positions in a later punch. Later tools can come from boss challenges and the Prize Wall.

### Show the footprint

Before committing, outline every affected position, including missing neighbors at edges. Show each subtotal separately. A five-position press must still read as one player action with one cost.

_The shape of Star Punch differs from the Star symbol. The tool reaches diagonals. The printed symbol reaches orthogonal neighbors. Give them visibly different icons and hover previews._

---

## 10 / Permanent progression / The Prize Wall

*PDF page 11*

![Permanent progression](mockups/prize-wall.png)

The permanent tree. The selected Carbon Copy badge costs eight stubs. The player has twelve, so the purchase would leave four.

### A skill tree you can read like a map

Start at the central punch. Eight paths spread toward large illustrated badges. Small circles give immediate gains. Forks offer alternative approaches. Outer links let a specialist reach a neighboring branch without returning to the center.

**Buy with prize stubs.** Show the effect, actual change, price, prerequisites and conflicting equipment in a single ticket-shaped panel. Buying a node opens its connected paths. Never spend on hover.

**Find a build.** Let players pan, zoom, search by effect, filter affordable nodes, pin a destination and highlight its cheapest reachable route. Keep the selected node visible beside the panel.

**Keep choices meaningful.** Unlock major rule changes permanently, then equip at most two before a run. Small passive gains stay active. Allow a free change of equipped badges between runs.

_The eight illustrated branches are a visual direction. The branch counts and connections on the following pages are the design reference._

---

## 11 / Permanent progression / Eight branches, 800 nodes

*PDF page 12*

Treat 800 as a long-term content budget. Each branch needs a distinctive decision, a reason to invest early and a powerful reward at its edge.

| Branch | Nodes | Early direction | Signature late unlock |
| --- | --- | --- | --- |
| Punch Engineering | 120 | Improve reach and control where the press lands. | Industrial Die Cutter punches a chosen pattern at once. |
| Ticket Printing | 110 | Choose ticket families and move printed symbols. | Print a custom layout under a symbol budget. |
| Hole Manipulation | 100 | Preserve old holes and change which ones light up. | Deep Wells turns active holes into ×5. |
| Luck | 100 | Improve Dice outcomes and reveal uncertain payouts. | Roll each random effect twice and keep the better result. |
| Economics | 90 | Stretch shop coins and reward unused punches. | Compound Interest pays on coins saved by early checkout. |
| Recycling | 100 | Harvest more confetti and spend scraps on repairs. | Paper Mill turns scraps into another ticket. |
| Automation | 90 | Queue conditional actions and shorten repeat payouts. | Repeat a successful punch on an eligible target. |
| Forbidden Printing | 90 | Break normal limits for a visible cost. | Archive a ticket and draw it into a later run. |

### A path through Punch Engineering

**Sharpened Punch** raises cash by 5%. **Reinforced Spring** adds a rotation. **Double Tap** has a 10% chance to repeat a press. **Wide Head** adds a neighboring position. **Hydraulic Press** unlocks a fourth ticket layer. **Industrial Die Cutter** unlocks a pattern instead of a single point.

### Connections worth seeking

Link Hole Manipulation with Ticket Printing to move bonus holes. Link Economics with Recycling to sell excess confetti. Link Luck with Automation to choose the better of two automatic targets. Put bridge costs inside the branch budgets above.

_Reserve each branch’s final stretch for changes players can see on the board. Numerical gains alone will struggle to justify the size of the tree._

---

## 12 / First playtest / The first 40 permanent nodes

*PDF page 13*

Start with eight short paths of five purchases each. Each row begins at the central punch. Buy the first two nodes, then choose either fork. Either fork opens the badge. Return for the other fork later.

| Branch | First two purchases | Choose a fork | Equippable badge |
| --- | --- | --- | --- |
| Engineering | +5% cash, then +1 rotation. | +10% cash on corners or +15% on edges excluding corners. | Wide Head hits one neighboring cell on the first press. |
| Printing | Reveal next family, then draw two choices for one fresh slot. | Favor Payday or favor Triple Dip in that slot. | Carbon Copy keeps two tickets. Deal just one fresh ticket. |
| Holes | +1 coin on first hole payout per run, then +$2 base on active holes. | Favor a starting center hole or a corner hole. | Long Memory keeps unused bonus holes active one extra deal. |
| Luck | Reveal one die before the first press, then reroll one die per round. | Dice minimum 2 or +1 to rolls under 5. | Lucky Pair rolls twice and takes the higher value. |
| Economics | Start with 1 coin, then save 1 on the first reroll per shop. | Save 1 on tickets or earn +1 coin per boss. | Early Bird doubles the checkout coin bonus. |
| Recycling | Start with 3 confetti, then +1 scrap per manual press. | +2 scraps per VOID or +1 per used old hole. | Patch Kit spends 10 scraps to restore one cut per round. |
| Automation | Remember selection, then mark repeated alignments. | Highlight cash pairs or highlight hole matches. | Echo repeats the first winning press at the next cash position. |
| Forbidden | Preview the next boss at stage start, then reveal the next shop. | Trade a rotation for $5 base or a coin for a rotation once per round. | Overprint replaces a VOID with ×3 once per round for one coin. |

### Starting prices

Charge 1 and 2 stubs for the first two nodes, 3 and 4 for the two forks, then 8 for the badge. A complete row costs 18 stubs. The shortest path to one badge costs 14. All 40 cost 144. Test how often players switch branches.

_Proposed test values only. Give both forks distinct effects even if both are bought. All optional trades require a preview and confirmation._

---

## 13 / First playtest / 25 shop upgrades

*PDF page 14*

Keep these effects for one run. Prices follow the shop’s three rarity bands. Each line is one candidate upgrade, independent of the permanent tree.

| Common / 3 coins | Effect |
| --- | --- |
| Brass Spring | Gain one rotation each round. |
| Corner Clip | Add $3 to the base when targeting a corner. |
| Dead Center | Double the center payout once per round. |
| Clean Cut | Add $2 per fresh printed symbol in the selected position. |
| Spare Change | Get 1 extra coin for meeting quota exactly. |
| Sweeper | Gain 2 extra confetti per manual punch. |
| Rain Check | Carry one unused press forward instead of taking its coin. |
| Red Ink | VOID pays $5 compensation after cancellation. |
| Big Print | Cash printed at $5 or below pays double its face value. |
| Window Seat | The first old hole used each round gives ×3 instead of ×2. |

| Uncommon / 5 coins | Effect |
| --- | --- |
| Safety Catch | Ignore the first VOID of each round. Treat it as blank. |
| Loaded Die | A roll of 1 becomes 20. |
| Hot Foil | A printed ×2 touching an active hole on its ticket becomes ×4. |
| Perforator | Each manual corner punch also hits the opposite corner. |
| Royal Flush | A Crown affects its triggering press as well as later ones. |
| Scrap Dealer | Sell 10 confetti for 1 coin once per visit. |
| Fine Print | Add $10 base to a position with two printed multipliers. |
| Insurance | Refund the first zero-dollar manual press each round. |
| Second Shift | After two manual wins, add ×2 to the third manual press. |

| Rare / 8 coins | Effect |
| --- | --- |
| Paper Mill | Spend 20 scraps to deal a bonus ticket with a free punch. |
| Event Horizon | A connected group of active holes pulls in adjacent cash. |
| Photocopier | Replace one fresh deal per round with a copy of a kept ticket. |
| One Punch | Trade all but one base press for ×3 per surrendered press, compounded. |
| Golden Stamp | Double the first positive receipt in each round. |
| Claim Adjuster | Add VOID compensation to the base of the next winning press. |

---

## 14 / Build stories / Five ways to break the booth

*PDF page 15*

### Confetti Factory

**Sweeper + Paper Mill + Firecracker.** A press cuts three fresh cells and grants two extra scraps. Four such presses across rounds earn 20 scraps. The mill feeds a temporary ticket into the press and punches its best printed cash spot for free.

The bonus ticket is discarded after this free punch. It earns scraps but cannot trigger another Paper Mill action during the same press. Keep the spare scraps for the next press. The player gets the spectacle without an endless animation.

### The Black Hole

**Long Memory + Event Horizon + Deep Wells.** Save a cluster of adjacent bonus holes, then cash it in. One selected hole absorbs printed cash bordering its connected group on the same ticket. Consume all holes in that group but apply its ×5 only once. A nearly empty ticket becomes the most valuable one.

### The Insurance Scam

**Red Ink + Insurance + Claim Adjuster.** A canceled punch pays $5 compensation, restores the first failed press and adds $5 to the next winning base. With $10 and ×3 on that next press, the ordinary $30 becomes $45. Compensation never triggers another refund. Test failure before compensation.

### The Photocopier

**Carbon Copy + Photocopier + Payday.** Keep a multiplier ticket and a cash ticket. Fill the third slot with a copy of the multiplier ticket. Align two ×3 symbols with $10 for $90. Copies inherit used marks as well as bonuses. No extra fourth slot appears.

### The One Punch build

**One Punch + Golden Stamp + Wide Head.** Surrender two of three presses for ×9. Double the first winning receipt. A $20 combined payout becomes $360. If the whole press hits VOID, there is no second attempt. Surrendered punches never earn early checkout coins.

_When two effects set the same multiplier, use the higher replacement. Different factors still multiply. Show suppressed effects on the receipt so the player can see why a combination changed._

---

## 15 / Long game / The Printing Press

*PDF page 16*

After the first full victory, open a back room behind the booth. The player can now manufacture the tickets they used to buy. Let the scale grow from a hand tool to a self-running paper empire.

### Prestige, with a clear receipt

**Proposed reset.** Offer a voluntary new edition after a full victory. Refund spent Prize Wall stubs into a new edition budget and unassign active paths. Keep unlocked tools, discoveries, cosmetic collections and challenge records. The player earns a permanent printing license.

**Before confirming.** Show the exact node count being cleared, stubs returned, unlocks retained and license gained. Offer a way to save the old allocation. Never reset a profile merely because a boss was defeated.

### License ideas in order of complexity

| License | What becomes possible |
| --- | --- |
| Custom stock | Design a starter ticket from a limited allowance. Large multipliers cost more and must be paired with weak cells. |
| Symbol workshop | Combine a basic symbol and one modifier. Show sample receipts before printing. No wilds that create more wilds. |
| Larger sheets | Expand to 4×4 and later 5×5. Revisit rotation costs, center bonuses, pattern size and accessibility before each jump. |
| Extra layers | Install a fourth ticket slot, then unlock more complex stacks. Keep the arithmetic visible when the papers overlap. |
| Alternate currency | Spend foil on permanent printing options. Explain its source and use before adding another wallet to the interface. |
| Night shift | Automate rounds under player-defined conditions. Pause for a loss risk, an unresolved choice or a boss. |

### Endless mode

Offer continued play after a win without forcing prestige. Escalate quotas and rotate boss clauses. Keep separate records for highest stage, largest single receipt and longest chain. Make long effects skippable while preserving the complete payout history.

_The prestige economy is an open design choice. The proposed refund protects time invested in a large tree. Test whether rearranging it feels rewarding before adding more reset layers._

---

## 16 / Presentation / The feel of the booth

*PDF page 17*

Use the punch counter on page 1 and Prize Wall on page 11 as the visual references. The world should feel like a well-used machine whose owner keeps finding new ways to cheat it.

### Information hierarchy

**Across the top.** Keep the quota, round number, remaining presses and remaining rotations visible. The mockup needs a rotation counter in the live design. Show which boss rule is active without covering a ticket.

**On the felt.** Lay the tickets side by side like an exploded view of one stack. Use matching outlines on all selected positions. Keep serial numbers and distressed edges outside the grid. Use ticket names and patterns as well as color.

**At the bottom.** Put the receipt beside a large red button. Show net payout, VOID warnings and random ranges before the press. Let players expand complicated chains into a line-by-line breakdown.

### Motion and sound direction

| Moment | Feedback |
| --- | --- |
| Aim and turn | A soft paper shuffle. Move the highlight and receipt together. Fade the previous alignment so changes are easy to follow. |
| Press | A brief spring load, metallic snap and a clearly cut circle. Try 150–250 ms for an ordinary press. Scatter a few paper dots. |
| Settle | Roll the mechanical counter up to the exact result. Escalate ticks and stamp a large win. Keep ordinary results under half a second. |
| Jackpot or loss | Tear the discarded tickets, let the bell ring for a jackpot and leave a readable final receipt. A miss gets a dry click. |

### Controls and access

Use pointer selection and a separate Punch action. For keyboard play, move by arrows, cycle tickets with Tab, turn with Q or E and confirm with Enter on the button. Escape cancels staged changes. Prevent held keys from buying or punching twice.

Offer high contrast, reduced motion, separate effects volume, instant settlement and larger labels. Distinguish an active hole, a new cut and an expired hole with badges and edge treatment. No vital information should depend on sound or red versus green.

---

## 17 / Future scope / What to test first

*PDF page 18*

After ten rounds across several attempts, does the player still care which ticket survives? A small, legible booth can answer that before the larger progression system is designed in full.

| Content | First playable target | Full-game ambition |
| --- | --- | --- |
| Ticket types | 6 | 80+ |
| Symbols including old hole | 8 | 50+ |
| Permanent nodes | 40 | 800 |
| Shop upgrades | 25 | 250+ |
| Starting tools | 3 | 20 |
| Bosses | 2 | 15+ |
| Venues | 2 | 6 |
| Rounds per standard run | 8 | 24 |

### Suggested order for a future Codex session

**A. Prove the punch.** Start with two fixed deals, Standard equipment and only cash, multipliers, active holes and VOID. Show alignment, rotation, preview, payment, a keep decision and the next deal. Reproduce page 4.

**B. Prove the run.** Add shuffled tickets, the four remaining starter symbols, the shop, the other two starter tools and the eight rounds through The Taxman. Show why a run ended.

**C. Prove the return.** Add the first 40 permanent nodes, a saved wallet, equipment unlocks and an end-of-run receipt. Check whether losing motivates a different strategy on the next run.

**D. Expand only after playtesting.** Revisit quotas, counter readability and build diversity before adding new venues. Leave prestige, larger sheets, automation across rounds and hundreds of additional nodes for later decisions.

### Handoff boundary

This document describes a proposed game. It contains no playable build, source code or engine decision. The two images are concept mockups. A later implementation should keep controls, counters and ticket contents editable independently.

---

## 18 / Acceptance examples / What a correct result looks like

*PDF page 19*

Use these examples as repeatable checks when a build is eventually commissioned. Unless a row says otherwise, assume Standard equipment with no active upgrades or boss rules.

| Starting condition | Expected result |
| --- | --- |
| Top-right hole, $10, ×3 | Preview and receipt both show $60. From $40 the score reaches $100. Two remaining presses become one. |
| $15 in the top left | One clockwise quarter-turn moves it to the top right. Undo before pressing restores the orientation and charge. |
| $100, ×10, VOID | Earn $0. Spend the press. Cut all three symbols. A later new deal can still activate the holes on a kept ticket. |
| Fresh cut, $8, ×2 | Earn $16. The fresh cut adds no factor. Rotate that ticket and its empty cell moves with it. |
| Retain a cut corner | It lights up as ×2 once next round. Using it consumes the bonus. Keeping it again gives no further bonus by default. |
| Three empty cells | The position is unavailable. Clicking it spends nothing. A single fresh printed symbol restores eligibility. |
| Two adjacent Bombs | Score every reached position at most once. Stop when the queue is empty. The press costs one action. |
| Dice, $5, ×2 | Show $10–$200 before committing. A roll of 7 pays $70. Repeatedly opening a preview cannot reroll it. |
| Taxman, gross $25 | Net payout is $12. Show both the gross and withheld amounts. Add only the net to the quota. |
| Last press, exact quota | Resolve all effects first, then clear the round. A one-dollar shortfall with no refund ends the run. |
| Carbon Copy, 12 stubs | With prerequisites met, buy for 8 and retain 4. Equipping it allows two kept tickets and one fresh deal. |
| End a run after one boss | Four clears and one boss pay 6 permanent stubs. Reset score, shop coins, confetti and run upgrades. |

### Save and resume

For a future build, save at completed actions. Reloading should restore the same ticket orientation, cut cells, queued bonuses, shop offers and random outcomes. Settled payouts and purchased badges must never apply twice.

---

## 19 / Review / Decisions for the first playtest

*PDF page 20*

The design succeeds if someone can explain why they kept a seemingly worthless piece of paper and immediately wants to test that decision on the next deal.

### Questions worth answering in order

| Question | Proposed starting point | What to watch |
| --- | --- | --- |
| Do holes matter? | A hole doubles once next round, then expires. | Track which ticket survives and how many active holes pay out. Watch for automatic choices. |
| How much turning is fun? | Two shared quarter-turns. Allow undo until a punch. | Count backing out, repeated previews and time to a first press. |
| Is the game too solvable? | Exact previews for ordinary payouts. Show ranges for Dice. | Ask when a player chose risk and why. Do they simply scan for the largest number? |
| Can a new player win? | Guarantee an attainable first venue. Scale later deals with larger cash values. | Log shortfalls and whether a plausible winning route existed under the current boss rule. |
| Does a loss feel useful? | Give permanent stubs on clears. Offer a choice of early paths. | After losing, can the player name an upgrade that would change the next attempt? |
| Does the tree overwhelm? | Show eight branches and a guided first path. Expand nearby choices on demand. | Time a first purchase. Ask the player to find Carbon Copy without help. |

### Decisions still open

Choose a platform, input priorities, engine and save location when implementation is requested. Decide how strongly to favor guaranteed deals, how prestige should affect invested points and how far a single payout can scale. No target has been playtested yet.

### Brief for the next session

Read the core rules on pages 3–5 and the acceptance examples on page 19. Use the supplied mockups for art direction. If asked for a first prototype, begin with the two-deal exercise on page 18. Preserve the choice of which ticket to keep and make every dollar on the receipt explainable.
