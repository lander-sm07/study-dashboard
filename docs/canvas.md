# 🎓 Optional: New on Canvas

If your school uses **Canvas** (a site like `yourschool.instructure.com`), the **🔔 New on Canvas** tab can show your Canvas assignments and tell you when a new one appears.
- Nothing is added to your deadlines automatically: you click **Add to deadlines** when you want to.
- It doesn't send any messages. It just shows a red number on the 🔔 tab when something new appears.

> ⏱️ About **5 minutes**. Do the [basic setup](../README.md) first.
> Already did the [Discord reminders](discord-reminders.md)? Then you can skip steps 2 and 3 below.

---

## Step 1: Copy your Canvas calendar link
1. In Canvas, open **Calendar**.
2. Click **Calendar Feed** (bottom right) and copy the link.
   Treat it like a password: anyone with this link can see your Canvas calendar.

## Step 2: Add your secrets to GitHub
1. In Supabase, go to **Project Settings → API Keys** and copy the **secret** key (`sb_secret_...`, click 👁 / Reveal).
2. In your GitHub copy, go to **Settings → Secrets and variables → Actions → New repository secret** and add:

| Name | Value |
|---|---|
| `SUPABASE_URL` | your Supabase Project URL (`https://….supabase.co`) |
| `SUPABASE_SERVICE_KEY` | the **secret** key `sb_secret_...` |
| `CANVAS_ICS_URL` | the Canvas calendar link from step 1 |

(If you already have the first two from the Discord guide, just add `CANVAS_ICS_URL`.)

## Step 3: Switch on the job
In your GitHub copy, click the **Actions** tab. If you see a green button **"I understand my workflows, go ahead and enable them"**, click it.

## Step 4: First sync
1. Go to **Actions → Discord reminders → Run workflow → Run workflow**. (The job is called "Discord reminders" but it also syncs Canvas. Without a Discord webhook it just skips the reminders.)
2. When it's green ✅, open your dashboard → **🔔 New on Canvas**. Your upcoming Canvas assignments are listed under **Upcoming on Canvas**.
3. The first sync counts everything that's already on Canvas as "seen". From then on, new assignments show up under **New**.

After that it syncs by itself every hour. GitHub's own timer can run late, but for Canvas that doesn't matter much. (If you also set up cron-job.org in the Discord guide, it runs exactly every hour.)

---

## Troubleshooting
- **The tab stays empty after a green run:** open the run → **remind** → **Sync Canvas feed** and read the last line. It should say `Canvas: … assignments synced`.
  - `Canvas feed 404` / `401` → the link is wrong or no longer valid; copy it again from Canvas.
  - `No CANVAS_ICS_URL secret set` → the secret is missing or misspelled.
- **Assignments have a grey course colour:** Canvas uses long course names. Use **Add to deadlines** and pick your own course name, or create a course with the same name as on Canvas.
