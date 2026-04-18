# NO BEARS FLY IN WINTER — MVP Specification

> *A flight school tycoon game where you are the flight school.*
> *Aviation authenticity meets Two Point Hospital humor.*
> *Working title: **No Bears Fly In Winter**.*

---

## Brief for Claude Code

You are implementing **MVP v0.1 (tiny playable demo)** of *No Bears Fly In Winter* — a desktop idle/management game about running a tiny Declared Training Organisation (DTO) in a fictional European-feeling setting. The player IS the flight instructor running the business.

**Key principle: ship the smallest thing that is actually playable and fun.** Validate the core loop before expanding. Do not implement anything outside this spec — park extra ideas for review. The backlog document (`IDEAS_BACKLOG.md`) exists for everything out-of-scope.

**The player is Sasha — an aviation professional and flight instructor.** He will test this extensively and care about aviation authenticity even in the MVP. Placeholder numbers are fine (he'll refine them); placeholder *mechanics* are not.

---

## Tech stack (non-negotiable)

- **Engine:** Godot 4.x (latest stable). GDScript.
- **Platform target:** Windows desktop (primary). Linux/Mac builds are a bonus but not required for MVP.
- **Steam-readiness:** structure the project so exporting for Steam later is a config change, not a rewrite. Use Godot's export templates. No hard dependencies on external services, no cloud saves, no telemetry.
- **Privacy:** 100% local. All saves on the player's disk. No network calls. No analytics. No accounts.
- **Repo layout:** standard Godot project, sensible folder structure (`scenes/`, `scripts/`, `data/`, `assets/`, `ui/`). Use `.gitignore` for Godot's cache folders.

---

## Visual & UI aesthetic

- **Style:** MCDU / flight deck. Monospace font (e.g. JetBrains Mono, IBM Plex Mono, or a free pixel-monospace). Green/amber/white text on dark background. Think: real flight management computer.
- **Map panel:** simple colored shapes on a grid. Triangle = aircraft. Small square = building. Dot = student/person. Shapes animate (move, blink) to show activity. No pixel art in MVP. This is intentional.
- **Menus:** tables and lists. Think spreadsheet, not dashboard. Numbers matter. Bordered ASCII-style panels are encouraged.
- **Tone of UI copy:** clinical, bureaucratic, occasionally passive-aggressive (The Agency's voice).
- **Emojis in UI:** none in MVP. Too modern — breaks the aesthetic.
- **Loading/transitions:** typewriter text where it fits the bureaucratic theme.

---

## Core game loop (MVP)

1. Player accepts student applications → student enters training
2. Player (or hired instructor) conducts lessons → time advances → student accumulates hours
3. Student completes training → passes (MVP: always passes) → pays tuition → leaves
4. Money comes in → pay monthly obligations (lease, hangar, maintenance, insurance) → invest in fleet/self/hires
5. Reputation builds → more applicants → bigger operations
6. Cycle repeats, scales up

**Time scale:** 1 real-world minute = 1 in-game hour. Time only advances while game is open (no offline progression in MVP — add in v0.2).

---

## Opening sequence (must be implemented exactly as specified)

### Cold open

1. Black screen. Typewriter text appears in green monospace:
   > *"THE AGENCY"*
   > *Office of Declarations and Compliance*
   > *Reference: DTO-INIT-01 / Provisional*
2. Fade in to a letter:
   > *"Dear YOUR NAME HERE,*
   >
   > *Your provisional DTO acknowledgment has been received pending submission of Form 14-B, Form 14-C, Form 14-C-revised, and a Declaration of Emotional Readiness (Form 14-C-revised-final-v2-FINAL).*
   >
   > *Your application will be processed within 6–18 months.*
   >
   > *You may commence operations immediately at your own risk.*
   >
   > *Kind regards,*
   > *Regional Deputy Assistant Under-Secretary Borko"*
3. Letter dismisses. Player is dropped into game at their starting airfield.

### Starting state (hardcoded for MVP)

**Player character:**
- **Name:** "Your Name Here" — literally. Player cannot change this yet. (Name change unlocks at first DTO audit — see below.)
- **Licenses/Ratings:**
  - PPL(A) — "The Agency"-issued
  - SEP(L) class rating
  - FI(A) — **unrestricted** (no asterisk, no limitations)
  - CPL(A) theory — passed, practical outstanding
  - Privileges: VFR Day only
- **Total hours:** 321:12
  - 69:00 dual received
  - ~152:12 PIC misc
  - 100:00 instructor time
  - (These do not need to be tracked granularly in MVP — displayed in profile screen only.)
- **Starting cash:** €11,347 (backstory: insurance payout from previous employer's incident)
- **Backstory flavor text** (display once on first launch, dismissible):
  > *"You used to work at another DTO. The aircraft was not well maintained. You crashed, a little bit. The insurance paid out. Your friend Dario has a C152 he'll lease you. You found a small grass strip that'll rent you hangar space. The rest is up to you."*

**Starting assets:**
- 1× leased aircraft: **"Trainer-152"** (generic C152 equivalent)
  - Leased from: **Dario** (NPC — monthly lease fee: €800)
  - Condition: "Used. Complains on cold starts."

**Starting airfield:**
- Randomly-generated name from silly name list (see below)
- Biome: flat / moderate / grass strip (easy mode)
- Player rents hangar space (monthly: €300)

**Airfield name generator list (starter pool — pick randomly):**
- "Lower Lmaobreg Aerodrome"
- "Bumfield Upper"
- "St. Nevermind-on-the-Hill"
- "Krniški Vrh Aeroclub"
- "Moistwick Airpark"
- "North Flatshire Grass Strip"
- "Žabljek Regional"
- (Add 3–5 more in this spirit. Sasha will expand later.)

### Day 1 obligations (appear as tasks on startup)

Before the first flight, player must:
1. **Sign a maintenance contract** — three options presented:
   - **Cheap Maintenance** (€200/mo): "They know what a screwdriver is." Higher chance of aircraft issues (post-MVP — no effect yet, flavor only).
   - **Standard Maintenance** (€500/mo): "They know which end of the screwdriver to use."
   - **Premium Maintenance** (€1,200/mo): "They know there are different kinds of screwdrivers."
2. **Pay DTO declaration fee** to The Agency (one-time: €1,500)
3. **Pay insurance** (monthly: €400)

Player has one student application waiting in their inbox:
- **Name:** "Marko Ferrari" (flavor: claims to be distantly related to Enzo, definitely isn't)
- **Goal:** PPL(A) with SEP(L)
- **Availability:** Weekends only
- **Tuition they'll pay:** €8,500 upon graduation

---

## Core systems to implement (MVP)

### 1. Time and calendar system
- In-game clock: advances 1 hour per real-world minute while game is open and unpaused.
- Pause button. Hotkey: space.
- Calendar tracks: day, month, year. Start date: **1 April 2026** (Sasha's real today — easter egg).
- Seasonal flag: Winter = Dec/Jan/Feb. (Matters for silly regs, see below.)
- Daylight hours: summer longer, winter shorter. Flight lessons only happen in daylight (player is VFR Day only).

### 2. Student system
- **Application inbox:** new applications arrive periodically (MVP: one every 2–4 in-game days, random). Max queue: 5 pending.
- **Accept / decline** an application. Accepted students enter training.
- **Training progress:** each student needs X flight hours (MVP: 45 for PPL(A)) + Y theory hours (MVP: 100) to graduate.
- **Training happens** when player assigns a lesson slot to an available instructor + available aircraft + available student.
- **Graduation:** auto-triggers at required hours. Tuition is paid. Student leaves.
- MVP simplification: no checkride, no failure, no dropout. 100% pass rate. (Realism comes later.)

### 3. Instructor system (player + hires)
- **Player** is the only instructor at start.
- **Player stats:** current fatigue (0–100%), legal duty hours remaining today.
- When fatigued (>80%) or out of duty time, player cannot instruct — rest required.
- Hiring is **not in MVP** — add in v0.2. MVP ends when player has successfully run solo for a few in-game months.

### 4. Aircraft system
- **Trainer-152** is the only aircraft at start.
- Each aircraft has: status (available / in flight / in maintenance), hours since last service, fuel level.
- MVP simplification: aircraft never break, never run out of fuel mid-flight. Fuel tops up between flights automatically at cost (€60/flight). Maintenance is monthly overhead only.
- Buying new aircraft: in scope for MVP (use profits). Available for purchase:
  - **Trainer-152** (€45,000) — buy out from Dario? NO. New one only. Dario keeps his plane.
  - **Trainer-172** (€85,000) — bigger, better, 4-seater equivalent.
  - (2 aircraft models in MVP is fine.)

### 5. Money & expenses
- Monthly obligations (auto-deducted on the 1st of each in-game month):
  - Dario's lease: €800
  - Hangar rent: €300
  - Maintenance contract: €200 / €500 / €1,200 depending on choice
  - Insurance: €400
  - Any hired staff: (n/a in MVP)
- Per-flight costs: fuel (€60).
- Income: tuition on graduation.
- **Bankruptcy:** if cash drops below €0 for more than 7 in-game days, game over screen with Borko delivering a monologue.

### 6. Reputation (lite)
- Starts at 0. Each graduated student: +5. Each declined student: −1.
- Reputation affects: application arrival rate. (MVP: simple linear multiplier.)
- Reputation displayed as a number with a descriptor: 0–10 "Unknown", 11–25 "Local Weirdo", 26–50 "Known Locally", 51–100 "Respected", 101+ "Respected (Allegedly)".

### 7. The Agency notification system — THE CORE REVEAL

**CRITICAL DESIGN NOTE:** This system is what elevates the MVP from "functional tech demo" to "actual game." The player starts on **1 April 2026** (spring). For 8 in-game months, silly Agency regulations arrive and appear to be pure flavor — jokes to dismiss. Then **winter hits**. And suddenly the bear reg isn't funny — it's a *mechanic*. **The title of the game becomes a gameplay event.** This is the MVP's payoff moment and must land.

- **Silly reg notifications** arrive periodically (MVP: one every 5–10 in-game days, random).
- Display as letter-style popups with Agency letterhead.
- Dismissible.
- **Most regs are flavor-only in MVP.** BUT: specific regs have mechanical teeth and trigger when their conditions are met.
- **Students are assigned random "traits" on application** (hidden in their profile, visible but easy to miss):
  - `likes_bears` (30% chance) — relevant for winter reg
  - `named_kevin` (15% chance — name pool biased) — relevant for Kevin reg
  - `small_stature` (20% chance) — reserved for future
  - neutral otherwise
- Player *can* see these traits if they bother to click the student's detail view. Most players won't. This is the point.

**MVP regs with mechanical effect (MUST be implemented):**

1. **Winter Bear Advisory** (active Dec 1 – Feb 28):
   - Students with `likes_bears` trait **cannot be scheduled for training** during winter months
   - UI shows: "CANNOT SCHEDULE — Per Winter Advisory, student bear sentiment incompatible with season."
   - Lessons for affected students are blocked; they accumulate zero hours for 3 months
   - Player can still pay for their training (no refund), and they remain enrolled
   - **This is the reveal moment.** The first December is when the player realizes the title was always a warning.

2. **Kevin Documentation Requirement** (active year-round):
   - When a student with `named_kevin` trait tries to graduate, graduation is **blocked** until player files "Additional Documentation for Kevin" (one-click form, costs €50, takes 1 in-game day to process)
   - Until filed: Kevin sits in limbo, complaining via inbox message every few days
   - Unfiled after 30 days: Agency sends a sternly-worded letter. Reputation −2.

**MVP regs that remain flavor-only** (but reg text still arrives):
  3. *"Full Moon Directive: No solo flights are to be conducted during a full moon. Werewolf Liability Insurance remains pending legislative approval."*
  4. *"Tuesday Protocol: All pre-flight briefings on Tuesdays must contain a haiku. 5-7-5 format. The Agency has a rubric."*
  5. *"Solstice Repaint Notice: All aircraft operated during summer solstice must be painted one (1) color brighter. 'Brighter' is determined by The Agency."*
  6. *"CPL Theory Amendment (Leap Year Only): The CPL(A) theory exam will include one (1) question on frog husbandry. The correct answer is known only to The Agency."*
  7. *"Goodwill Clause: Every 14th flight must be declared as 'a goodwill gesture to birds.' Failure to do so may result in birds being declared goodwill gestures to you."*

**The two reg texts that go WITH the mechanical effects above:**
  1. *"Winter Advisory: Students expressing favorable opinions regarding bears are not to be trained during months where bears hibernate. This is for the bears' sake. And yours."* (ARRIVES IN APRIL — fades from memory until December hits)
  2. *"Documentation Advisory: Students named 'Kevin' require additional documentation. No further explanation is provided."* (ARRIVES EARLY — bites whenever a Kevin tries to graduate)

All written in the same cold, bureaucratic, faintly threatening tone. Borko energy.

### 8. Annual DTO audit (the name reveal gag)
- On the first-anniversary in-game day of DTO declaration, Borko shows up.
- Audit popup displays: "ANNUAL DTO COMPLIANCE REVIEW — INSPECTOR: Regional Deputy Assistant Under-Secretary Borko"
- Borko notes several "minor irregularities" — mostly flavor text.
- **Critical:** Borko delivers the line:
  > *"Mr. or Ms. Here, I note you have failed to complete Field 2-A of Form DTO-Init-01. Your legal operating name has been 'Your Name Here' for the entire fiscal year. This is a Category-4 administrative irregularity. Please submit a name now or I will assign one."*
- Name entry dialog appears for: **player character name** AND **DTO name**.
- If player cancels/closes without entering: Borko randomly assigns one from a list:
  - Player names: "Francis McAirplane", "Janez Flyman", "Captain Average", "Pilot Steve", "The Aviator (Generic)"
  - DTO names: "Generic DTO #4471", "Air Places Flight Training", "SkyHigh Academy (Please Do Not Sue)", "Another Flight School"

### 9. Minimized HUD (the always-on corner widget)
- When game window is minimized, a small **HUD widget** appears in the bottom-right corner of the screen.
- Always-on-top, draggable, stays visible over other windows.
- Shows 5 stats, refreshed in real-time:
  1. 💰 Cash: €X,XXX
  2. 👥 Students in training: X / Y (capacity)
  3. ⏱️ Next event: [description] in [time]
  4. ✈️ Fleet: X of Y available
  5. ⭐ Reputation: X
- (Emojis allowed here — it's a HUD, not a UI. Small visual anchors help readability.)
- Clicking the HUD restores the full game window.
- Closing the HUD quits the game (with confirm).

### 10. Save / load
- **Autosave every 30 seconds** to a local file in the game's user data directory.
- Save format: JSON, human-readable (Sasha likes this).
- Single save slot for MVP. (Multiple slots in v0.2.)
- On game start: auto-loads most recent save, or starts fresh if none.
- Offline progression: **NOT in MVP** (v0.2 feature). When game closes, time stops.

---

## Data structures (JSON — use these as canonical formats)

Store game data in `data/` folder as editable JSON files so Sasha can tune balance without touching code:

- `data/aircraft_types.json` — list of aircraft models, prices, stats
- `data/student_names.json` — pool of random first/last names for generating applicants (bias Kevin spawn rate appropriately — ~15%)
- `data/student_traits.json` — trait pool and spawn weights (bears 30%, Kevin 15%, etc.)
- `data/airfield_names.json` — the silly airfield name list
- `data/agency_regs.json` — the silly reg notification pool
- `data/economy.json` — prices, fees, tuition amounts
- `data/agency_quotes.json` — Borko's lines, random dismissals, etc.

Player's save file goes in Godot's user-data directory (`user://save.json`).

---

## Out of scope for MVP (do NOT implement — see backlog)

- Hiring staff (theory instructor, second FI, etc.)
- Self-training for new ratings (Night, IR, MEP, SEP(S), etc.)
- Multiple airfields / opening second school
- Other training paths (CPL, IR, ME, etc.)
- Checkride failures, student dropouts, realistic progression variance
- Aircraft malfunctions, maintenance events, AOG
- Real audits with consequences
- Weather affecting operations meaningfully (flag it, don't act on it)
- Biomes beyond the flat starter
- Offline progression
- Multiple save slots
- Settings menu beyond basics (volume, window mode)
- Sound effects / music (optional stretch — ambient MCDU beeps would be amazing but not required)
- Pixel art aircraft/buildings
- Other aviation businesses (banner towing, skydive, airline, etc.)

If you want to implement any of these, stop and check the backlog first. They are deliberately parked.

---

## Acceptance criteria for MVP

The MVP is **done** when Sasha can:

1. Launch the game on Windows.
2. See the cold open intro with Borko's welcome letter.
3. Sign a maintenance contract, pay DTO fees, and get set up on Day 1.
4. Accept Marko Ferrari as a student.
5. Conduct lessons (watch the little triangle fly on the map, hours tick up).
6. Graduate a student and receive tuition.
7. Pay monthly obligations on the 1st of the month.
8. Receive at least 3 silly Agency regulation notifications over ~30 in-game days.
9. Buy a second aircraft with accumulated profits.
10. Minimize the window and see the HUD in the corner.
11. Survive until the first-year anniversary and get audited by Borko, triggering the name reveal gag.
12. **Experience the first winter (December 1).** If they've accepted bear-liking students, see those lessons blocked and realize the title of the game was always a warning. This is the MVP's narrative payoff.
13. If a Kevin is enrolled, see graduation blocked until paperwork is filed.
14. Save and reload mid-game without losing progress.
15. Not be able to break the game by trying weird inputs (basic sanity checks on all user input).

When all 15 are working end-to-end, we ship MVP and plan v0.2.

---

## Development guidance

- **Build in vertical slices, not horizontal layers.** Get one student end-to-end (apply → accept → lesson → graduate → paid) before building the second aircraft system. Each milestone should be playable.
- **Commit frequently** with clear messages. Sasha wants to peek at progress.
- **If something is ambiguous:** default to the simpler implementation. The fancier version goes in the backlog.
- **Comment your code** for Sasha's benefit — he's a vibe coder, not an IT person. Explain *why*, not just *what*.
- **Prefer readable code over clever code.** This is a solo project that one human (Sasha) will maintain.
- **Godot idioms:** use signals for event-driven stuff (student graduates → emit signal → UI updates). Don't invent custom event systems.
- **Testing:** basic smoke tests are fine for MVP. No TDD required. Save/load test is mandatory.

---

## Final notes

This game is secretly a love letter to aviation bureaucracy written by people who live inside it. Every joke should feel *earned* by a pilot reading it. The Agency isn't mean for no reason — it's mean because real aviation regulators sometimes are, and the humor lands because it's almost true. Keep that tone even in throwaway UI copy.

**The signature moment of MVP is December 1st of Year 1.** The player has spent 8 in-game months building their DTO, accepting students, dismissing Agency notifications as flavor. Then winter arrives and the title of the game stops being funny and starts being *mechanical*. The player learns, the hard way, that the regulations were *never* jokes. That moment is what separates this from every other idle game on Steam. Protect it.

When in doubt: **what would Borko say?**

Good luck. Fly safe. Don't crash (a little bit).

— The briefing is complete. Begin at your convenience.
