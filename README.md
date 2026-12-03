# 📚 Study Dashboard

Your own clean dashboard for school deadlines, exams and to-dos. It's free, it runs on your laptop and your phone, and your data is only visible to you.

**What you get**
- **Dashboard:** calendar, this week (Mon–Sun), a "next up" countdown, to-dos, upcoming deadlines, quick notes, weather for your town
- **Quick add:** type `Math exercises friday 23:59` and it works out the course, day and time
- **Calendar page:** click a day to add something on that date
- **Exam planner:** plan which course and chapters to study on which day
- **Chapters per course:** track each chapter: Summarized → Studied → Revised
- Light and dark mode, and it works like an app on your phone

**Optional extras** (each has its own short guide, do them later if you like):
- 🔔 **[Discord reminders](docs/discord-reminders.md):** a morning overview at 07:30, a heads-up at 19:30 for tomorrow, and a ping about 3 hours before each deadline, on your phone (about 15 min)
- 🎓 **[New on Canvas](docs/canvas.md):** see new assignments from Canvas, if your school uses Canvas (about 5 min)

**How it works:** the website runs for free on **GitHub Pages**, and your tasks are stored in your own free **Supabase** database, behind your own login.

> ⏱️ The basic setup below takes about **15–20 minutes**, one time. You don't need to know how to code: just follow the steps in order.
> You'll make two free accounts: **GitHub** and **Supabase**.

---

## Step 1: Make your own copy on GitHub (2 min)
1. Make a free account on [github.com](https://github.com) if you don't have one, and log in.
2. On this page, click **Fork** (top right), then **Create fork**.
   You now have your own copy at `github.com/YOUR-USERNAME/study-dashboard`. From here on, **everything happens in your copy**.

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
7. **Get your keys:** go to **Project Settings → API Keys** (or click the green **Connect** button at the top). You need:
   - the **Project URL**, like `https://abcdefgh.supabase.co`
   - the **publishable** key (starts with `sb_publishable_`). This one is safe to put on your website.

   There's also a **secret** key (`sb_secret_...`). You only need it for the optional extras. **Never** put it in your code.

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

## Step 5: On your phone
Open your dashboard on your phone, log in, and add it to your home screen. On iPhone: Safari → Share → **Add to Home Screen**. On Android: Chrome → ⋮ → **Add to Home screen**. It then opens full-screen like an app.

**That's it, your dashboard is ready! 🎉** Want reminders on your phone? → **[Discord reminders guide](docs/discord-reminders.md)**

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
When this dashboard gets new features, open your copy on GitHub and click **Sync fork → Update branch**. Your settings and tasks stay as they are. If an update needs a database change, the update notes will say so (running `supabase/setup.sql` again is always safe).

## Privacy
- Your tasks are **not** in your GitHub copy. They're in your own Supabase database, and only your login can read them (sign-ups are switched off in step 3.6).
- The publishable key in `config.js` is meant to be public; it can't read anything without your login.
- Secret keys, webhooks, tokens and your Canvas link only ever go into GitHub Secrets or cron-job.org (see the optional guides). Never paste them in your code, in a chat or on social media.

## Troubleshooting
- **Site still shows demo mode after step 4:** wait 2 minutes and hard-refresh (Ctrl+F5). Check that both values in `config.js` are between quotes.
- **"Something went wrong" / "permission denied" after logging in:** run `supabase/setup.sql` again (step 3.4).
- **Login says "Invalid login credentials":** check the email/password from step 3.5, or reset it in Supabase under **Authentication → Users**.

## Files
```
index.html, css/, js/          the website
js/config.js                   your Supabase URL + publishable key (step 4)
supabase/setup.sql             database tables + security rules (step 3)
docs/                          the optional guides (Discord reminders, Canvas)
scripts/                       the reminder + Canvas jobs (optional extras)
.github/workflows/reminders.yml   the hourly job (optional extras)
```
