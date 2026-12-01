# Media team roster

A monthly roster for the media team (Videography, Photography, Projection, Excerpts) on every
Tuesday, Thursday and Sunday.

- **Everyone else** opens the site and sees the roster. No account needed, and they can't change anything.
- **The admin (busandcode@gmail.com)** types `yoursite/#admin` into the address bar to sign in and get the
  editing controls. There's no link to it on the page.

The roster lives in Supabase. The database itself only allows writes from busandcode@gmail.com, so
hiding the buttons isn't the only protection: nobody else can save changes even if they try to bypass the page.

## One-time setup

### 1. Create the database
1. Create a free project at https://supabase.com.
2. Open **SQL Editor**, start a new query, paste in everything from `supabase/schema.sql`, and click **Run**.
   This creates the tables, the "only the admin can edit" rules, and the starting team list.

### 2. Create the admin login
1. In **Authentication → Users**, choose **Add user → Create new user**.
2. Email: `busandcode@gmail.com`, choose a password, and tick **Auto Confirm User**.
3. In the Authentication settings, turn **off** "Allow new users to sign up", so nobody else can create an account.

### 3. Connect the site to the database
1. In **Project Settings → API**, copy the **Project URL** and the **anon / publishable key**.
2. Copy `.env.example` to `.env` and paste both values in.
   (The anon key is meant to be public. The database rules above are what keep the roster safe.)

### 4. Run it
```bash
npm install
npm run dev
```

### 5. Put it online
Deploy to any static host (Netlify, Vercel, Cloudflare Pages, etc.):
- Build command: `npm run build`
- Output folder: `dist`
- Add `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY` as environment variables in the host's settings.

Then share the site link with the team.

## Moving old data online
If you used the earlier offline version in a browser, sign in as admin **in that same browser**. A banner
offers to copy those assignments and names to the online roster.

## Changing the admin
Change the email in **both** `supabase/schema.sql` (re-run it in the SQL Editor) and `src/config.js`, then
create that user in Supabase.
