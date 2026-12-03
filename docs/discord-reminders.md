# 🔔 Optional: Discord reminders on your phone

Get reminders from your dashboard in a Discord channel, so your phone buzzes:
- ☀️ **07:30**: a morning overview: overdue, today, tomorrow, the next few days, and exams this week
- 🌙 **19:30**: a heads-up for everything due tomorrow
- ⏰ **about 3 hours before** each deadline (deadlines without a time count as 23:59)

> ⏱️ About **15 minutes**. Do the [basic setup](../README.md) first.
> You'll need **Discord** (app on your phone) and a free **cron-job.org** account.

**How it works:** a small job in your GitHub copy checks your deadlines every hour and posts to your Discord channel through a "webhook". cron-job.org starts that job on time every hour. (GitHub has its own timer too, but it often runs hours late.)

---

## Step 1: Create a Discord webhook (3 min)
1. In Discord, open your own server (or create one: **+** in the left bar → **Create My Own**).
2. Create a text channel, for example `#deadlines`.
3. Click the ⚙️ next to the channel name → **Integrations → Webhooks → New Webhook** → **Copy Webhook URL**. Keep it handy. (Treat it like a password: anyone with this link can post in your channel.)
4. *(Optional, recommended)* To get **@mentioned** so your phone always buzzes: in Discord go to **User Settings → Advanced** and turn on **Developer Mode**. Then right-click your own name → **Copy User ID**.

## Step 2: Add your secrets to GitHub (4 min)
1. In Supabase, go to **Project Settings → API Keys** and copy the **secret** key (`sb_secret_...`, click 👁 / Reveal). Keep it secret!
2. In your GitHub copy, go to **Settings → Secrets and variables → Actions → New repository secret**. Add these, one at a time (the **Name** must be exactly like this):

| Name | Value |
|---|---|
| `SUPABASE_URL` | your Supabase Project URL (`https://….supabase.co`) |
| `SUPABASE_SERVICE_KEY` | the **secret** key `sb_secret_...` |
| `DISCORD_WEBHOOK_URL` | the webhook URL from step 1 |
| `DISCORD_USER_ID` | your Discord user ID (optional) |

Secrets stay hidden, even though your copy is public.

*(Optional)* On the **Variables** tab you can add `DASHBOARD_URL` = your site link (the morning overview then links to it), and `TIMEZONE` if you don't live in the Brussels/Amsterdam/Paris time zone (for example `Europe/London`).

## Step 3: Switch on the job and test it (2 min)
1. In your GitHub copy, click the **Actions** tab. If you see a green button **"I understand my workflows, go ahead and enable them"**, click it. (GitHub switches jobs off in new copies.)
2. Click **Discord reminders** in the left list → **Run workflow** → **Run workflow**.
3. Within about 30 seconds a ☀️ morning overview should appear in your Discord channel. 🎉
   If the run turns red ❌, see *Troubleshooting* below.

## Step 4: Reminders on time with cron-job.org (6 min)
**4a. Make a GitHub token** (it can only start the reminder job in your copy, nothing else):
1. On GitHub: your profile picture → **Settings** → at the very bottom **Developer settings** → **Personal access tokens → Fine-grained tokens → Generate new token**.
2. Fill in:
   - **Token name:** `cron-job reminders`
   - **Expiration:** the longest option (max. 1 year). Put a reminder in your calendar to renew it.
   - **Repository access:** **Only select repositories** → **study-dashboard**
   - **Permissions → Repository permissions → Actions:** **Read and write**
3. Click **Generate token** and **copy it right away** (GitHub only shows it once).

**4b. Create the job:**
1. Make a free account on [cron-job.org](https://cron-job.org) → **Cronjobs → Create cronjob**.
2. **Common** tab:
   - **Title:** `Study dashboard reminders`
   - **URL:** `https://api.github.com/repos/YOUR-USERNAME/study-dashboard/actions/workflows/reminders.yml/dispatches` (replace YOUR-USERNAME)
   - **Execution schedule:** **Custom** → every day, every month, **every hour**, and only **minute 30**
   - Make sure the **time zone** is yours (e.g. Europe/Brussels)
3. **Advanced** tab:
   - **Request method:** `POST`
   - **Headers** (add all four):

     | Key | Value |
     |---|---|
     | `Authorization` | `Bearer ` + your token (with one space after "Bearer") |
     | `Accept` | `application/vnd.github+json` |
     | `Content-Type` | `application/json` |
     | `User-Agent` | `cron-job-study-dashboard` |
   - **Request body:**
     ```
     {"ref":"main","inputs":{"force_digest":"false"}}
     ```
4. **Save**. Then open the job (**Edit**) and click **Test run → Start test run**. You should see **204 No Content** ✅, and a new run appears under **Actions** on GitHub.
5. Check **Next execution**: it should be the next half hour (e.g. *Today at 3:30 PM*). If it says *Tomorrow at 7:30*, the schedule is daily instead of hourly: set **Hours** to every hour.
6. *(Tip)* In the job's settings, turn on email notifications for failures, so you know when something breaks (for example when the token expires).

**Test the whole chain:** on your dashboard, add a task like `Test reminder today 18:00` (pick a time 1–3 hours from now), then click **Test run** on cron-job.org again. Discord should ping you *"⏰ Due in 2h!"*. Delete the test task afterwards.

## Step 5: On your phone
Install Discord and make sure notifications are on for your server (at least for `#deadlines`). Done! 🎉

---

## Troubleshooting
- **Red ❌ run under Actions:** click it → **remind** → open the step that failed and read the last lines:
  - `Missing SUPABASE_URL or SUPABASE_SERVICE_KEY` → a secret is missing or misspelled (step 2).
  - `Supabase 401` → `SUPABASE_SERVICE_KEY` must be the **secret** key, not the publishable one.
  - `Discord 404` → the webhook URL is wrong or the webhook was deleted.
- **cron-job.org test run gives 401:** the token is wrong (check the space after `Bearer`) or expired. **404:** typo in the URL, or the token has no access to study-dashboard. **422:** typo in the request body.
- **No morning message:** check that the cron-job runs every hour at minute 30, and that the latest run under **Actions** is green.
- **Want to switch reminders off?** Delete the `DISCORD_WEBHOOK_URL` secret, or pause the job on cron-job.org.
