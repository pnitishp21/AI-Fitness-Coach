# 🏋️ AI Fitness Expert: Your 24/7 Macro Tracking & Nutrition Coach

> An agentic AI system built on **n8n** that tracks your daily nutrition in natural language, calculates macros in real time, and coaches you proactively — so you never miss a protein target again.

---

## 🎯 Project Overview

Most fitness apps require tedious manual logging through clunky UIs. This project replaces that with a **conversational AI agent** you talk to like a coach — via WhatsApp or Telegram.

You say: *"Just had 2 scrambled eggs, a protein shake and an apple"*
The AI replies: *"Logged ✅ — You're at 1,100 kcal and 98g protein. You need ~72g more protein today. Try grilled chicken or Greek yogurt for dinner."*

That's it. No apps. No spreadsheets. Just a conversation.

---

## 👤 Personal Context (The Problem I Solved)

| Attribute | Value |
|-----------|-------|
| Age | 36 |
| Height | 5 ft 5 in |
| Weight | ~162 lb |
| Daily Steps | ~10,000 |
| Goal | Visible 6-pack abs while maintaining muscle mass |
| Daily Calorie Target | 1,700–1,750 kcal |
| Daily Protein Target | 170g |

**The problem:** I was logging meals in spreadsheets, forgetting mid-day, and only realising at night I had missed my protein target. I needed a system that works *with* my natural behaviour — texting — not against it.

---

## ⚙️ How It Works (The 7-Node n8n Workflow)

```
User sends meal via WhatsApp/Telegram
        ↓
[1] Webhook Trigger — captures message
        ↓
[2] LLM Meal Parser — extracts foods, estimates macros (JSON)
        ↓
[3] Nutrition API — validates/enriches with verified macro data
        ↓
[4] State Manager — updates daily running total in Supabase
        ↓
[5] Gap Analysis LLM — compares totals to targets, generates coaching tip
        ↓
[6] Reply Node — sends formatted summary back to user
        ↓
[7] Cron (9pm daily) — sends end-of-day summary to all active users
```

---

## 🧠 Tech Stack

| Layer | Tool |
|-------|------|
| Workflow Automation | [n8n](https://n8n.io) |
| Messaging Interface | WhatsApp Business API / Telegram Bot API |
| AI / LLM | Claude (Anthropic) or GPT-4o |
| Nutrition Data | Nutritionix API / USDA FoodData Central |
| Database | Supabase (PostgreSQL) |
| Hosting | Self-hosted n8n (Docker) or n8n Cloud |

---

## 📦 Node-by-Node Breakdown

### Node 1 — Webhook Trigger
Listens for incoming messages from WhatsApp or Telegram. Captures:
- `user_id` (sender phone number or Telegram ID)
- `timestamp`
- `message_body` (raw free-text meal description)

### Node 2 — LLM Meal Parser
Sends the raw message to Claude/GPT-4o with a structured prompt:

```
Extract all food items from this message. For each item, estimate:
- Food name
- Portion size
- Calories (kcal)
- Protein (g)
- Fat (g)

Return ONLY valid JSON in this format:
{ "foods": [...], "total_calories": X, "total_protein": X, "total_fat": X }
```

### Node 3 — Nutrition API Enrichment *(optional)*
For higher accuracy, cross-references parsed food names against Nutritionix or USDA FoodData API to retrieve verified macro values. Merges with LLM estimates.

### Node 4 — State Manager (Supabase)
- Reads today's log for the user (`user_id` + `date`)
- Appends the new meal entry
- Recalculates cumulative `total_kcal`, `total_protein`, `total_fat`
- Writes back to Supabase

**Database schema:**
```sql
CREATE TABLE meal_logs (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id TEXT NOT NULL,
  date DATE NOT NULL,
  meal_description TEXT,
  calories NUMERIC,
  protein_g NUMERIC,
  fat_g NUMERIC,
  logged_at TIMESTAMPTZ DEFAULT NOW()
);
```

### Node 5 — Gap Analysis LLM
Takes the daily running totals and user targets, generates a coaching message:

```
User targets: 1750 kcal, 170g protein
Current totals: 1100 kcal, 98g protein
Time: 4:30 PM

Generate a short, motivating coaching message. If protein < 80% of target
before 6pm, recommend 2 specific high-protein foods to close the gap.
```

### Node 6 — Reply Node
Sends a formatted message back via WhatsApp/Telegram:

```
✅ Meal logged!

📊 Today's Progress:
• Calories: 1,100 / 1,750 kcal (63%)
• Protein:  98g / 170g (58%)
• Fat:      42g

💡 Coach tip: You need ~72g more protein. 
   Try: grilled chicken breast (31g) + 
   Greek yogurt (17g) + protein shake (25g)
```

### Node 7 — Cron Trigger (9pm Daily)
Scheduled job that:
1. Queries all active users who haven't hit their targets
2. Sends a personalised end-of-day summary
3. Provides next-day meal suggestions based on deficit patterns

---

## 📊 Results

| Metric | Before | After |
|--------|--------|-------|
| Daily logging consistency | ~60% | ~95% |
| Protein target hit rate | ~50% | ~85% |
| Manual effort per day | ~15 min | < 30 sec |
| Mid-day deficit alerts | None | Proactive by 4pm |

---

## 🚀 How to Run This Yourself

### Prerequisites
- n8n installed ([docs](https://docs.n8n.io/getting-started/))
- Supabase account (free tier works)
- Anthropic or OpenAI API key
- Telegram Bot token (via [@BotFather](https://t.me/BotFather)) or WhatsApp Business API

### Setup Steps

**1. Clone this repo**
```bash
git clone https://github.com/yourusername/ai-fitness-expert
cd ai-fitness-expert
```

**2. Set up Supabase**
- Create a new Supabase project
- Run the SQL schema in `/database/schema.sql`
- Copy your Supabase URL and anon key

**3. Create your Telegram Bot**
- Message [@BotFather](https://t.me/BotFather) on Telegram
- Run `/newbot` and follow instructions
- Copy your bot token

**4. Import the n8n workflow**
- Open n8n → Workflows → Import from file
- Select `/workflow/ai-fitness-expert.json`
- Add your credentials (API keys, Supabase URL, bot token)

**5. Set your personal targets**
Update the `Config` node in n8n:
```json
{
  "daily_calories": 1750,
  "daily_protein_g": 170,
  "daily_fat_g": 60,
  "alert_time": "16:00",
  "eod_summary_time": "21:00"
}
```

**6. Activate the workflow**
- Toggle the workflow to Active in n8n
- Message your Telegram bot with a meal
- Watch it work 🎉

---

## 🌍 Scale to Thousands of Users (SaaS Model)

This workflow is fully multi-tenant. To serve multiple users:

1. **Onboarding flow** — Typeform → Stripe payment → auto-create user in Supabase
2. **User profiles** — each user has their own targets, preferences, and meal history stored by `user_id`
3. **Personalisation** — the AI coach improves with each interaction using meal history context
4. **Monetisation** — $9–19/month subscription, white-label option for personal trainers

**Target market:**
- Fitness enthusiasts tracking body recomposition
- Personal trainer clients
- Athletes managing performance nutrition
- Anyone serious about hitting macro targets

---

## 📁 Repository Structure

```
ai-fitness-expert/
├── README.md                    ← This file
├── workflow/
│   └── ai-fitness-expert.json  ← n8n workflow (importable)
├── database/
│   └── schema.sql              ← Supabase schema
├── prompts/
│   ├── meal-parser.md          ← LLM prompt: meal parsing
│   └── gap-analysis.md         ← LLM prompt: coaching & gap analysis
├── docs/
│   ├── workflow-diagram.png    ← Architecture diagram
│   └── interview-explainer.md  ← PM interview talking points
└── .env.example                ← Environment variables template
```

---

## 🎤 Built With a Product Mindset

This project was designed as a **real product**, not just a personal script:

- **User research:** I was the first user — documented the pain, set measurable targets
- **Product spec:** Defined inputs, outputs, edge cases before writing a single node
- **MVP thinking:** Started with Telegram (low friction) before WhatsApp
- **Scalability:** Multi-tenant from day one, not bolted on later
- **Metrics:** Defined success metrics upfront (logging consistency, target hit rate)

---

## 📄 License

MIT — fork it, adapt it, ship it.

---

## 🤝 Contributing

PRs welcome! Ideas for next features:
- [ ] Weekly progress reports with trend charts
- [ ] Recipe suggestions based on remaining macros
- [ ] Integration with Apple Health / Google Fit
- [ ] Voice message meal logging
- [ ] Smart grocery list generator

---

*Built by a PM who got tired of missing protein targets. Powered by agentic AI.*
