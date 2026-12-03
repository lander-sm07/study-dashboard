# 📚 Study Dashboard

Your own clean dashboard for school deadlines, exams and to-dos, with reminders on your phone through Discord. It's free, it runs on your laptop and your phone, and your data is only visible to you.

**What you get**
- **Dashboard:** calendar, this week (Mon–Sun), a "next up" countdown, to-dos, upcoming deadlines, quick notes, weather for your town
- **Quick add:** type `Math exercises friday 23:59` and it works out the course, day and time
- **Calendar page:** click a day to add something on that date
- **Exam planner:** plan which course and chapters to study on which day
- **Chapters per course:** track each chapter: Summarized → Studied → Revised
- **New on Canvas:** see new assignments from Canvas (optional, if your school uses Canvas)
- **Discord reminders:** ☀️ a morning overview at 07:30, 🌙 a heads-up at 19:30 for tomorrow, ⏰ a ping about 3 hours before each deadline
- Light and dark mode, and it works like an app on your phone

**How it works:** the website runs for free on **GitHub Pages**. Your tasks are stored in your own free **Supabase** database, behind your own login. Every hour a small job on **GitHub** checks your deadlines and posts reminders to your **Discord** server; a free service called **cron-job.org** makes sure that job runs on time.

> ⏱️ Setup takes about **30–40 minutes**, one time. You don't need to know how to code: just follow the steps in order.
> You'll make free accounts on: **GitHub**, **Supabase**, **Discord** (if you don't have one) and **cron-job.org**.

---

## Step 1: Make your own copy on GitHub (3 min)
1. Make a free account on [github.com](https://github.com) if you don't have one, and log in.
2. On this page, click **Fork** (top right), then **Create fork**.
   You now have your own copy at `github.com/YOUR-USERNAME/study-dashboard`. From here on, **everything happens in your copy**.
3. In your copy, click the **Actions** tab and then the green button **"I understand my workflows, go ahead and enable them"**. (GitHub switches this off in new copies; the reminders need it.)

## Step 2: Turn on the website (2 min)
1. In your copy, go to **Settings → Pages**.
2. Under **Branch**, choose **main** and **/ (root)**, then click **Save**.
3. Wait 1–2 minutes and refresh. Your site is live at **`https://YOUR-USERNAME.github.io/study-dashboard/`**.
   It opens in **demo mode** with example tasks, saved in that browser only. The next steps connect your own database.

## Step 3: Create your database (8 min)
1. Make a free account on [supabase.com](https://supabase.com). You can sign in with your GitHub account.
2. If it asks you to create an **organization**: any name, type **Personal**, plan **Free** ($0/month).
3. Click **New project**:
   - **Name:** `study-dashboard`
   - **Database password:** click **Generate a password** (you won't need it, but save it somewhere)
   - **Region:** the one closest to you (for Belgium/Netherlands: Frankfurt or Ireland)
   - Click **Create new project** and wait about a minute.
4. **Create the tables:** in the left bar, open **SQL Editor → New query**. Open the file [`supabase/setup.sql`](supabase/setup.sql) in your GitHub copy, click the **copy** icon (two little squares) at the top right of the code, paste it into Supabase and click **Run**. You should see *"Success. No rows returned"*.
5. **Create your login:** go to **Authentication → Users → Add user → Create new user**. Enter your email and a password you'll remember, tick **Auto Confirm User**, and click **Create user**.
6. **Block other sign-ups:** go to **Authentication → Sign In / Providers** and switch **off** "Allow new users to sign up". Click **Save**. Now only your account can ever log in.
7. **Get your keys:** go to **Project Settings → API Keys** (or click the green **Connect** button at the top). Keep this page open; you need:
   - the **Project URL**, like `https://abcdefgh.supabase.co`
   - the **publishable** key (starts with `sb_publishable_`). This one is safe to put on your website.
   - the **secret** key (starts with `sb_secret_`, click 👁 / Reveal). **Keep this one secret!** It only goes into GitHub Secrets in step 6, never in your code.

## Step 4: Connect your website to your database (3 min)
1. In your GitHub copy, open [`js/config.js`](js/config.js) and click the ✏️ **pencil** icon.
2. Fill in your **Project URL** and **publishable key** between the quotes:
   ```js
   SUPABASE_URL: "https://abcdefgh.supabase.co",
   SUPABASE_ANON_KEY: "sb_publishable_...",
   ```
3. Click **Commit changes…** → **Commit changes**.
4. Wait 1–2 minutes and open your site with a hard refresh (**Ctrl+F5**, or **Cmd+Shift+R** on Mac). You should see a **login screen**. Log in with the account from step 3.5. 🎉
5. In the app, open **⚙️ Settings**: fill in your **name** and search your **town** for the weather.
6. Go to **Courses** and add your courses (or just start typing tasks; new courses are created automatically).

## Step 5: Create your Discord webhook (3 min)
1. In Discord, open your own server (or create one: **+** in the left bar → **Create My Own**).
2. Create a text channel, for example `#deadlines`.
3. Click the ⚙️ next to the channel name → **Integrations → Webhooks → New Webhook** → **Copy Webhook URL**. Keep it handy. (Treat it like a password: anyone with this link can post in your channel.)
4. *(Optional, recommended)* To get **@mentioned** so your phone always buzzes: in Discord go to **User Settings → Advanced** and turn on **Developer Mode**. Then right-click your own name → **Copy User ID**.

## Step 6: Add your secrets to GitHub (4 min)
In your GitHub copy, go to **Settings → Secrets and variables → Actions → New repository secret**. Add these, one at a time (the **Name** must be exactly like this):

| Name | Value |
|---|---|
| `SUPABASE_URL` | your Project URL (step 3.7) |
| `SUPABASE_SERVICE_KEY` | your **secret** key `sb_secret_...` (step 3.7) |
| `DISCORD_WEBHOOK_URL` | the webhook URL (step 5.3) |
| `DISCORD_USER_ID` | your Discord user ID (step 5.4, optional) |
| `CANVAS_ICS_URL` | your Canvas calendar feed (step 7, optional) |

Secrets stay hidden, even though your copy is public.

*(Optional)* On the **Variables** tab you can add `DASHBOARD_URL` = your site link (the morning overview then links to it), and `TIMEZONE` if you don't live in the Brussels/Amsterdam/Paris time zone (for example `Europe/London`).

**Test it:** go to **Actions → Discord reminders → Run workflow → Run workflow**. Within about 30 seconds a ☀️ morning overview should appear in your Discord channel. If the run turns red ❌, see *Troubleshooting* below.

## Step 7: Canvas (optional, 2 min)
Only if your school uses Canvas (`something.instructure.com`).
1. In Canvas, open **Calendar** and click **Calendar Feed** (bottom right). Copy the link.
2. Add it on GitHub as the secret `CANVAS_ICS_URL` (step 6).
3. After the next run, the **🔔 New on Canvas** tab lists your assignments. The first run counts everything that's already there as "seen"; after that, new assignments show up as new. They're never added to your deadlines automatically: you click **Add to deadlines** if you want to.

## Step 8: Reminders on time with cron-job.org (8 min)
GitHub's own hourly schedule is "best effort": it often runs hours late or skips runs. cron-job.org starts the reminder job exactly on time instead.

**8a. Make a GitHub token** (it can only start the reminder job in your copy, nothing else):
1. On GitHub: your profile picture → **Settings** → at the very bottom **Developer settings** → **Personal access tokens → Fine-grained tokens → Generate new token**.
2. Fill in:
   - **Token name:** `cron-job reminders`
   - **Expiration:** the longest option (max. 1 year). Put a reminder in your calendar to renew it.
   - **Repository access:** **Only select repositories** → **study-dashboard**
   - **Permissions → Repository permissions → Actions:** **Read and write**
3. Click **Generate token** and **copy it right away** (GitHub only shows it once).

**8b. Create the job:**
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
5. After saving, **Next execution** should say the next half hour (e.g. *Today at 3:30 PM*). If it says *Tomorrow at 7:30*, the schedule is daily instead of hourly: set **Hours** to every hour.

**Test the whole chain:** add a task like `Test reminder today 18:00` (pick a time 1–3 hours from now) and click **Test run** on cron-job.org again. Discord should ping you *"⏰ Due in 2h!"*. Delete the test task afterwards.

## Step 9: On your phone
- Install Discord and make sure notifications are on for your server (at least for `#deadlines`).
- Open your dashboard and add it to your home screen. On iPhone: Safari → Share → **Add to Home Screen**. On Android: Chrome → ⋮ → **Add to Home screen**. It then opens full-screen like an app.

**You're done! 🎉**

---

## Using it
- **Add something:** type in the bar at the top and press Enter. It understands:
  - course names (`Math`, `Biology`, …)
  - days: `today`, `tomorrow`, `friday`, `next wed`, `12 dec`, `12/12`, `in 3 days` (Dutch works too: `morgen`, `vrijdag`)
  - times: `23:59`, `14u`, `9pm`
  - `exam` or `test` makes it an exam, `todo` makes it a to-do, `!` marks it important

  The ⚙️ button next to the bar opens the full form. Press **N** anywhere to jump to the add bar.
- Click a task to edit it. Click the circle to tick it off (it asks to confirm, and you can undo).
- **Courses → Chapters:** add chapters in one go (`Chapter 1-9`, `Module 4-7` or paste a list) and set each one to Summarized / Studied / Revised.
- **Exam planner:** set your exam period at the top, click a day, pick a course, what you'll do and which chapters. Tick the block when you're done and its chapters move up automatically. Add your exams as tasks of type **Exam** and they show up in pink.

## Getting updates
When this dashboard gets new features, open your copy on GitHub and click **Sync fork → Update branch**. Your settings, tasks and secrets stay as they are. If an update needs a database change, the update notes will say which SQL to run (running `supabase/setup.sql` again is always safe).

## Privacy
- Your tasks are **not** in your GitHub copy. They're in your own Supabase database, and only your login can read them (sign-ups are switched off in step 3.6).
- The publishable key in `config.js` is meant to be public; it can't read anything without your login.
- The secret key, webhook, token and Canvas link only live in GitHub Secrets and cron-job.org. Never paste them in your code, in a chat or on social media.

## Troubleshooting
- **Site still shows demo mode after step 4:** wait 2 minutes and hard-refresh (Ctrl+F5). Check that both values in `config.js` are between quotes.
- **"Something went wrong" / "permission denied" after logging in:** run `supabase/setup.sql` again (step 3.4).
- **A red ❌ run under Actions:** click it → click **remind** → open the step that failed and read the last lines:
  - `Missing SUPABASE_URL…` → a secret is missing or misspelled (step 6).
  - `Supabase 401` → `SUPABASE_SERVICE_KEY` should be the **secret** key, not the publishable one.
  - `Discord 404` → the webhook URL is wrong or the webhook was deleted.
- **cron-job.org test run gives 401:** the token is wrong (check the space after `Bearer`) or expired. **404:** typo in the URL, or the token has no access to study-dashboard. **422:** typo in the request body.
- **No morning message:** check that the cron-job runs at minute 30 and that **Next execution** is within the next hour.

## Files
```
index.html, css/, js/          the website
js/config.js                   your Supabase URL + publishable key (step 4)
supabase/setup.sql             database tables + security rules (step 3)
scripts/remind.mjs             the Discord reminders
scripts/canvas.mjs             the Canvas feed sync
.github/workflows/reminders.yml   the hourly job
```
