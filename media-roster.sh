#!/usr/bin/env bash
# Media team roster: writes the project files into the folder you run it from.
# Run it inside your project folder (e.g. busandcode/media-roster):  bash media-roster.sh
# Your .env and node_modules are left alone.
set -euo pipefail

mkdir -p src supabase

cat > '.env.example' <<'__MEDIA_ROSTER_EOF__'
# Copy this file to .env and fill in from Supabase → Project Settings → API.
# The anon (publishable) key is safe to put in a website; the database rules protect writes.
VITE_SUPABASE_URL=https://YOUR-PROJECT.supabase.co
VITE_SUPABASE_ANON_KEY=YOUR-ANON-KEY
__MEDIA_ROSTER_EOF__

cat > '.gitignore' <<'__MEDIA_ROSTER_EOF__'
node_modules
dist
.env
.env.local
__MEDIA_ROSTER_EOF__

cat > 'README.md' <<'__MEDIA_ROSTER_EOF__'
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
__MEDIA_ROSTER_EOF__

cat > 'index.html' <<'__MEDIA_ROSTER_EOF__'
<!doctype html>
<html lang="en">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover" />
    <title>Media Team Roster</title>
    <link rel="preconnect" href="https://fonts.googleapis.com" />
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
    <link href="https://fonts.googleapis.com/css2?family=Bricolage+Grotesque:wght@400;500;700;800&display=swap" rel="stylesheet" />
  </head>
  <body>
    <div id="root"></div>
    <script type="module" src="/src/main.jsx"></script>
  </body>
</html>
__MEDIA_ROSTER_EOF__

cat > 'package-lock.json' <<'__MEDIA_ROSTER_EOF__'
{
  "name": "media-roster",
  "version": "1.0.0",
  "lockfileVersion": 3,
  "requires": true,
  "packages": {
    "": {
      "name": "media-roster",
      "version": "1.0.0",
      "dependencies": {
        "@supabase/supabase-js": "^2.120.0",
        "jspdf": "^4.2.1",
        "jspdf-autotable": "^5.0.9",
        "react": "^18.3.1",
        "react-dom": "^18.3.1"
      },
      "devDependencies": {
        "@vitejs/plugin-react": "^4.3.3",
        "vite": "^5.4.10"
      }
    },
    "node_modules/@babel/code-frame": {
      "version": "7.29.7",
      "resolved": "https://registry.npmjs.org/@babel/code-frame/-/code-frame-7.29.7.tgz",
      "integrity": "sha512-Aup7aUOfpbAUg2ROOJN6Iw5f9DMBlzu0mIkm/malLQFN/YQgO48wCj0Kxa3sEHJvPVFg7siR+qRInwXd2qhQKw==",
      "dev": true,
      "license": "MIT",
      "dependencies": {
        "@babel/helper-validator-identifier": "^7.29.7",
        "js-tokens": "^4.0.0",
        "picocolors": "^1.1.1"
      },
      "engines": {
        "node": ">=6.9.0"
      }
    },
    "node_modules/@babel/compat-data": {
      "version": "7.29.7",
      "resolved": "https://registry.npmjs.org/@babel/compat-data/-/compat-data-7.29.7.tgz",
      "integrity": "sha512-locTkQyKvwIEgBzVrn8693ebc97F2U8ZHjbXwDXJ5Fn2TCpNwTlKcaKLkdHop5c/icOFE7qt7Q9JC5hnKNa6Gg==",
      "dev": true,
      "license": "MIT",
      "engines": {
        "node": ">=6.9.0"
      }
    },
    "node_modules/@babel/core": {
      "version": "7.29.16",
      "resolved": "https://registry.npmjs.org/@babel/core/-/core-7.29.16.tgz",
      "integrity": "sha512-qK40pOeReBJY7B0JX6CCIfauMLAa0IlvuVYJ+aZBYLVJwmNUTvsQcEu0En9hVMmNjeSUSQYwvpi1JgXn5imIQw==",
      "dev": true,
      "license": "MIT",
      "dependencies": {
        "@babel/code-frame": "^7.29.7",
        "@babel/generator": "^7.29.16",
        "@babel/helper-compilation-targets": "^7.29.13",
        "@babel/helper-module-transforms": "^7.29.16",
        "@babel/helpers": "^7.29.16",
        "@babel/parser": "^7.29.15",
        "@babel/template": "^7.29.7",
        "@babel/traverse": "^7.29.16",
        "@babel/types": "^7.29.15",
        "@jridgewell/remapping": "^2.3.5",
        "convert-source-map": "^2.0.0",
        "debug": "^4.1.0",
        "gensync": "^1.0.0-beta.2",
        "json5": "^2.2.3",
        "semver": "^6.3.1"
      },
      "engines": {
        "node": ">=6.9.0"
      },
      "funding": {
        "type": "opencollective",
        "url": "https://opencollective.com/babel"
      }
    },
    "node_modules/@babel/generator": {
      "version": "7.29.16",
      "resolved": "https://registry.npmjs.org/@babel/generator/-/generator-7.29.16.tgz",
      "integrity": "sha512-yRtddtrcYdLJt0l70aP7usb2YpMHNXAdAvJW2hXdka5boR4vKMS/F5BTR5sULkbht9xPk/EKzbY2mCczMutZqQ==",
      "dev": true,
      "license": "MIT",
      "dependencies": {
        "@babel/parser": "^7.29.15",
        "@babel/types": "^7.29.15",
        "@jridgewell/gen-mapping": "^0.3.12",
        "@jridgewell/trace-mapping": "^0.3.28",
        "jsesc": "^3.0.2"
      },
      "engines": {
        "node": ">=6.9.0"
      }
    },
    "node_modules/@babel/helper-compilation-targets": {
      "version": "7.29.13",
      "resolved": "https://registry.npmjs.org/@babel/helper-compilation-targets/-/helper-compilation-targets-7.29.13.tgz",
      "integrity": "sha512-8WxJ4/Vmes3ghacj8VOJy3NW8eyHiFY/4thU/LSBuBE470+igjR/j1ZTNn8fV5VdNrLx6iXUwig526UdOvfP0w==",
      "dev": true,
      "license": "MIT",
      "dependencies": {
        "@babel/compat-data": "^7.29.7",
        "@babel/helper-validator-option": "^7.29.7",
        "browserslist": "^4.24.0",
        "lru-cache": "^5.1.1",
        "semver": "^6.3.1"
      },
      "engines": {
        "node": ">=6.9.0"
      }
    },
    "node_modules/@babel/helper-globals": {
      "version": "7.29.7",
      "resolved": "https://registry.npmjs.org/@babel/helper-globals/-/helper-globals-7.29.7.tgz",
      "integrity": "sha512-3nQVUAtvkKH9zahfWgw96Jc/uFOmjACE1kQz82E2lqWmHBgjzbNlsC22nuQTfahmWeQtTq5nQ/4Nnd2A1wj4zA==",
      "dev": true,
      "license": "MIT",
      "engines": {
        "node": ">=6.9.0"
      }
    },
    "node_modules/@babel/helper-module-imports": {
      "version": "7.29.7",
      "resolved": "https://registry.npmjs.org/@babel/helper-module-imports/-/helper-module-imports-7.29.7.tgz",
      "integrity": "sha512-ejHwrQQYcm9xnTivShn2IDOlIzInN34AXskvq9QicvCtEzq1Vzclu/tKF8Jq1Cg8JG2GL6/EmjgsCT7lXepE3g==",
      "dev": true,
      "license": "MIT",
      "dependencies": {
        "@babel/traverse": "^7.29.7",
        "@babel/types": "^7.29.7"
      },
      "engines": {
        "node": ">=6.9.0"
      }
    },
    "node_modules/@babel/helper-module-transforms": {
      "version": "7.29.16",
      "resolved": "https://registry.npmjs.org/@babel/helper-module-transforms/-/helper-module-transforms-7.29.16.tgz",
      "integrity": "sha512-jzdW9nRNJXbNAfcbtfZA75vcQK8c/PRniwNL1KIQukiptryb5JlCl+nwi3idOSj611tMgiZxb9PuKg1FI0BvVQ==",
      "dev": true,
      "license": "MIT",
      "dependencies": {
        "@babel/helper-module-imports": "^7.29.7",
        "@babel/helper-validator-identifier": "^7.29.7",
        "@babel/traverse": "^7.29.16"
      },
      "engines": {
        "node": ">=6.9.0"
      },
      "peerDependencies": {
        "@babel/core": "^7.0.0"
      }
    },
    "node_modules/@babel/helper-plugin-utils": {
      "version": "7.29.7",
      "resolved": "https://registry.npmjs.org/@babel/helper-plugin-utils/-/helper-plugin-utils-7.29.7.tgz",
      "integrity": "sha512-G7sHYigPY17oO5SYWnfD/0MTBwVR781S/JI643e/JhUYgVgWE/61SoW3NH9KWUKyKq5LVh3npif99Wkt6j86Jw==",
      "dev": true,
      "license": "MIT",
      "engines": {
        "node": ">=6.9.0"
      }
    },
    "node_modules/@babel/helper-string-parser": {
      "version": "7.29.15",
      "resolved": "https://registry.npmjs.org/@babel/helper-string-parser/-/helper-string-parser-7.29.15.tgz",
      "integrity": "sha512-C2FuapQ2Kh1OnVHAoLi5rD3GBJ8COb9Q609T6HEpLqaBAo560PDP5OxBE5dCI/h951MBO/+bCUYU5SZ+8ZlV+w==",
      "dev": true,
      "license": "MIT",
      "engines": {
        "node": ">=6.9.0"
      }
    },
    "node_modules/@babel/helper-validator-identifier": {
      "version": "7.29.7",
      "resolved": "https://registry.npmjs.org/@babel/helper-validator-identifier/-/helper-validator-identifier-7.29.7.tgz",
      "integrity": "sha512-qehxGkRj55h/ff8EMaJ+cYhyaKlHIxqYDn682wQD7RNp9UujOQsHog2uS0r2vzr4pW+sXf90NeeayjcNaX3fFg==",
      "dev": true,
      "license": "MIT",
      "engines": {
        "node": ">=6.9.0"
      }
    },
    "node_modules/@babel/helper-validator-option": {
      "version": "7.29.7",
      "resolved": "https://registry.npmjs.org/@babel/helper-validator-option/-/helper-validator-option-7.29.7.tgz",
      "integrity": "sha512-N9ZErrD+yW5geCDtBqnOoxmR8+tNKiGuxKlDpuJxfsqpa2dFcexaziGAE/qoHLiDDreVNMupxGmSoNlyvsA3gw==",
      "dev": true,
      "license": "MIT",
      "engines": {
        "node": ">=6.9.0"
      }
    },
    "node_modules/@babel/helpers": {
      "version": "7.29.16",
      "resolved": "https://registry.npmjs.org/@babel/helpers/-/helpers-7.29.16.tgz",
      "integrity": "sha512-JGNbyEyvOAvceLDQoO6b/w/HbW6KX3sdWgrPCFcAyHfhfsqRoRN14vfaG3GZ90g2dVK7UEe65giopuldeimBjg==",
      "dev": true,
      "license": "MIT",
      "dependencies": {
        "@babel/template": "^7.29.7",
        "@babel/types": "^7.29.15"
      },
      "engines": {
        "node": ">=6.9.0"
      }
    },
    "node_modules/@babel/parser": {
      "version": "7.29.15",
      "resolved": "https://registry.npmjs.org/@babel/parser/-/parser-7.29.15.tgz",
      "integrity": "sha512-RpKWyisHoP81twtSCgmE02iU0RnPcq1DN5bBEbpUePrjA9Q3wXhufnCJrrayPpoZieqFh3zyZQqwtSK0gGccRA==",
      "dev": true,
      "license": "MIT",
      "dependencies": {
        "@babel/types": "^7.29.15"
      },
      "bin": {
        "parser": "bin/babel-parser.js"
      },
      "engines": {
        "node": ">=6.0.0"
      }
    },
    "node_modules/@babel/plugin-transform-react-jsx-self": {
      "version": "7.29.7",
      "resolved": "https://registry.npmjs.org/@babel/plugin-transform-react-jsx-self/-/plugin-transform-react-jsx-self-7.29.7.tgz",
      "integrity": "sha512-TL0hMc9xzy86VD31nUiwzd5otRAcyEPcsegCxolO0PvcXuH1v0kECe/UIznYFihpkvU5wg/jk4v0TTEFfm53fw==",
      "dev": true,
      "license": "MIT",
      "dependencies": {
        "@babel/helper-plugin-utils": "^7.29.7"
      },
      "engines": {
        "node": ">=6.9.0"
      },
      "peerDependencies": {
        "@babel/core": "^7.0.0-0"
      }
    },
    "node_modules/@babel/plugin-transform-react-jsx-source": {
      "version": "7.29.7",
      "resolved": "https://registry.npmjs.org/@babel/plugin-transform-react-jsx-source/-/plugin-transform-react-jsx-source-7.29.7.tgz",
      "integrity": "sha512-06IyK09H3wi4cGbhDBwp5gUGo0IKtnYa8tyTiephirPCK6fbobVGiXMMI5zLQ4aKEYP3wZ3ArU44o+8KMrSG/Q==",
      "dev": true,
      "license": "MIT",
      "dependencies": {
        "@babel/helper-plugin-utils": "^7.29.7"
      },
      "engines": {
        "node": ">=6.9.0"
      },
      "peerDependencies": {
        "@babel/core": "^7.0.0-0"
      }
    },
    "node_modules/@babel/runtime": {
      "version": "7.29.16",
      "resolved": "https://registry.npmjs.org/@babel/runtime/-/runtime-7.29.16.tgz",
      "integrity": "sha512-LKBjGopxrQE0aFucNL69OyyyF143MOWUULEOftU3oCgyD35Sy84UUpVnt/sNvTb7ZmCyALSt7om+fojlW35zYQ==",
      "license": "MIT",
      "engines": {
        "node": ">=6.9.0"
      }
    },
    "node_modules/@babel/template": {
      "version": "7.29.7",
      "resolved": "https://registry.npmjs.org/@babel/template/-/template-7.29.7.tgz",
      "integrity": "sha512-puq+Gf35oI24FeN11LkoUQFqv9uwNeWpxXZi/Ji3rRIoKAzKnxRaZ+Gkj0vKS9ZCiTESfng1N9LyOyXvo+m+Gg==",
      "dev": true,
      "license": "MIT",
      "dependencies": {
        "@babel/code-frame": "^7.29.7",
        "@babel/parser": "^7.29.7",
        "@babel/types": "^7.29.7"
      },
      "engines": {
        "node": ">=6.9.0"
      }
    },
    "node_modules/@babel/traverse": {
      "version": "7.29.16",
      "resolved": "https://registry.npmjs.org/@babel/traverse/-/traverse-7.29.16.tgz",
      "integrity": "sha512-a16ah9dTLOLUq5BL7NElJ7keefg/276vgfTfExDf1PizddYboqRnQXDTooVPb0VArIqrKe8KLlghnTxlZFEZtQ==",
      "dev": true,
      "license": "MIT",
      "dependencies": {
        "@babel/code-frame": "^7.29.7",
        "@babel/generator": "^7.29.16",
        "@babel/helper-globals": "^7.29.7",
        "@babel/parser": "^7.29.15",
        "@babel/template": "^7.29.7",
        "@babel/types": "^7.29.15",
        "debug": "^4.3.1"
      },
      "engines": {
        "node": ">=6.9.0"
      }
    },
    "node_modules/@babel/types": {
      "version": "7.29.15",
      "resolved": "https://registry.npmjs.org/@babel/types/-/types-7.29.15.tgz",
      "integrity": "sha512-/XKpKDakL//LZ66bq1XsZOswuqeI5MZqPLDu18o3XdkU1fNJ7bdPtzgnc4ZNS+bBGHV0FJG8jjb8SwcC3nNVQQ==",
      "dev": true,
      "license": "MIT",
      "dependencies": {
        "@babel/helper-string-parser": "^7.29.15",
        "@babel/helper-validator-identifier": "^7.29.7"
      },
      "engines": {
        "node": ">=6.9.0"
      }
    },
    "node_modules/@esbuild/aix-ppc64": {
      "version": "0.21.5",
      "resolved": "https://registry.npmjs.org/@esbuild/aix-ppc64/-/aix-ppc64-0.21.5.tgz",
      "integrity": "sha512-1SDgH6ZSPTlggy1yI6+Dbkiz8xzpHJEVAlF/AM1tHPLsf5STom9rwtjE4hKAF20FfXXNTFqEYXyJNWh1GiZedQ==",
      "cpu": [
        "ppc64"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "aix"
      ],
      "engines": {
        "node": ">=12"
      }
    },
    "node_modules/@esbuild/android-arm": {
      "version": "0.21.5",
      "resolved": "https://registry.npmjs.org/@esbuild/android-arm/-/android-arm-0.21.5.tgz",
      "integrity": "sha512-vCPvzSjpPHEi1siZdlvAlsPxXl7WbOVUBBAowWug4rJHb68Ox8KualB+1ocNvT5fjv6wpkX6o/iEpbDrf68zcg==",
      "cpu": [
        "arm"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "android"
      ],
      "engines": {
        "node": ">=12"
      }
    },
    "node_modules/@esbuild/android-arm64": {
      "version": "0.21.5",
      "resolved": "https://registry.npmjs.org/@esbuild/android-arm64/-/android-arm64-0.21.5.tgz",
      "integrity": "sha512-c0uX9VAUBQ7dTDCjq+wdyGLowMdtR/GoC2U5IYk/7D1H1JYC0qseD7+11iMP2mRLN9RcCMRcjC4YMclCzGwS/A==",
      "cpu": [
        "arm64"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "android"
      ],
      "engines": {
        "node": ">=12"
      }
    },
    "node_modules/@esbuild/android-x64": {
      "version": "0.21.5",
      "resolved": "https://registry.npmjs.org/@esbuild/android-x64/-/android-x64-0.21.5.tgz",
      "integrity": "sha512-D7aPRUUNHRBwHxzxRvp856rjUHRFW1SdQATKXH2hqA0kAZb1hKmi02OpYRacl0TxIGz/ZmXWlbZgjwWYaCakTA==",
      "cpu": [
        "x64"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "android"
      ],
      "engines": {
        "node": ">=12"
      }
    },
    "node_modules/@esbuild/darwin-arm64": {
      "version": "0.21.5",
      "resolved": "https://registry.npmjs.org/@esbuild/darwin-arm64/-/darwin-arm64-0.21.5.tgz",
      "integrity": "sha512-DwqXqZyuk5AiWWf3UfLiRDJ5EDd49zg6O9wclZ7kUMv2WRFr4HKjXp/5t8JZ11QbQfUS6/cRCKGwYhtNAY88kQ==",
      "cpu": [
        "arm64"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "darwin"
      ],
      "engines": {
        "node": ">=12"
      }
    },
    "node_modules/@esbuild/darwin-x64": {
      "version": "0.21.5",
      "resolved": "https://registry.npmjs.org/@esbuild/darwin-x64/-/darwin-x64-0.21.5.tgz",
      "integrity": "sha512-se/JjF8NlmKVG4kNIuyWMV/22ZaerB+qaSi5MdrXtd6R08kvs2qCN4C09miupktDitvh8jRFflwGFBQcxZRjbw==",
      "cpu": [
        "x64"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "darwin"
      ],
      "engines": {
        "node": ">=12"
      }
    },
    "node_modules/@esbuild/freebsd-arm64": {
      "version": "0.21.5",
      "resolved": "https://registry.npmjs.org/@esbuild/freebsd-arm64/-/freebsd-arm64-0.21.5.tgz",
      "integrity": "sha512-5JcRxxRDUJLX8JXp/wcBCy3pENnCgBR9bN6JsY4OmhfUtIHe3ZW0mawA7+RDAcMLrMIZaf03NlQiX9DGyB8h4g==",
      "cpu": [
        "arm64"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "freebsd"
      ],
      "engines": {
        "node": ">=12"
      }
    },
    "node_modules/@esbuild/freebsd-x64": {
      "version": "0.21.5",
      "resolved": "https://registry.npmjs.org/@esbuild/freebsd-x64/-/freebsd-x64-0.21.5.tgz",
      "integrity": "sha512-J95kNBj1zkbMXtHVH29bBriQygMXqoVQOQYA+ISs0/2l3T9/kj42ow2mpqerRBxDJnmkUDCaQT/dfNXWX/ZZCQ==",
      "cpu": [
        "x64"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "freebsd"
      ],
      "engines": {
        "node": ">=12"
      }
    },
    "node_modules/@esbuild/linux-arm": {
      "version": "0.21.5",
      "resolved": "https://registry.npmjs.org/@esbuild/linux-arm/-/linux-arm-0.21.5.tgz",
      "integrity": "sha512-bPb5AHZtbeNGjCKVZ9UGqGwo8EUu4cLq68E95A53KlxAPRmUyYv2D6F0uUI65XisGOL1hBP5mTronbgo+0bFcA==",
      "cpu": [
        "arm"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "linux"
      ],
      "engines": {
        "node": ">=12"
      }
    },
    "node_modules/@esbuild/linux-arm64": {
      "version": "0.21.5",
      "resolved": "https://registry.npmjs.org/@esbuild/linux-arm64/-/linux-arm64-0.21.5.tgz",
      "integrity": "sha512-ibKvmyYzKsBeX8d8I7MH/TMfWDXBF3db4qM6sy+7re0YXya+K1cem3on9XgdT2EQGMu4hQyZhan7TeQ8XkGp4Q==",
      "cpu": [
        "arm64"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "linux"
      ],
      "engines": {
        "node": ">=12"
      }
    },
    "node_modules/@esbuild/linux-ia32": {
      "version": "0.21.5",
      "resolved": "https://registry.npmjs.org/@esbuild/linux-ia32/-/linux-ia32-0.21.5.tgz",
      "integrity": "sha512-YvjXDqLRqPDl2dvRODYmmhz4rPeVKYvppfGYKSNGdyZkA01046pLWyRKKI3ax8fbJoK5QbxblURkwK/MWY18Tg==",
      "cpu": [
        "ia32"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "linux"
      ],
      "engines": {
        "node": ">=12"
      }
    },
    "node_modules/@esbuild/linux-loong64": {
      "version": "0.21.5",
      "resolved": "https://registry.npmjs.org/@esbuild/linux-loong64/-/linux-loong64-0.21.5.tgz",
      "integrity": "sha512-uHf1BmMG8qEvzdrzAqg2SIG/02+4/DHB6a9Kbya0XDvwDEKCoC8ZRWI5JJvNdUjtciBGFQ5PuBlpEOXQj+JQSg==",
      "cpu": [
        "loong64"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "linux"
      ],
      "engines": {
        "node": ">=12"
      }
    },
    "node_modules/@esbuild/linux-mips64el": {
      "version": "0.21.5",
      "resolved": "https://registry.npmjs.org/@esbuild/linux-mips64el/-/linux-mips64el-0.21.5.tgz",
      "integrity": "sha512-IajOmO+KJK23bj52dFSNCMsz1QP1DqM6cwLUv3W1QwyxkyIWecfafnI555fvSGqEKwjMXVLokcV5ygHW5b3Jbg==",
      "cpu": [
        "mips64el"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "linux"
      ],
      "engines": {
        "node": ">=12"
      }
    },
    "node_modules/@esbuild/linux-ppc64": {
      "version": "0.21.5",
      "resolved": "https://registry.npmjs.org/@esbuild/linux-ppc64/-/linux-ppc64-0.21.5.tgz",
      "integrity": "sha512-1hHV/Z4OEfMwpLO8rp7CvlhBDnjsC3CttJXIhBi+5Aj5r+MBvy4egg7wCbe//hSsT+RvDAG7s81tAvpL2XAE4w==",
      "cpu": [
        "ppc64"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "linux"
      ],
      "engines": {
        "node": ">=12"
      }
    },
    "node_modules/@esbuild/linux-riscv64": {
      "version": "0.21.5",
      "resolved": "https://registry.npmjs.org/@esbuild/linux-riscv64/-/linux-riscv64-0.21.5.tgz",
      "integrity": "sha512-2HdXDMd9GMgTGrPWnJzP2ALSokE/0O5HhTUvWIbD3YdjME8JwvSCnNGBnTThKGEB91OZhzrJ4qIIxk/SBmyDDA==",
      "cpu": [
        "riscv64"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "linux"
      ],
      "engines": {
        "node": ">=12"
      }
    },
    "node_modules/@esbuild/linux-s390x": {
      "version": "0.21.5",
      "resolved": "https://registry.npmjs.org/@esbuild/linux-s390x/-/linux-s390x-0.21.5.tgz",
      "integrity": "sha512-zus5sxzqBJD3eXxwvjN1yQkRepANgxE9lgOW2qLnmr8ikMTphkjgXu1HR01K4FJg8h1kEEDAqDcZQtbrRnB41A==",
      "cpu": [
        "s390x"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "linux"
      ],
      "engines": {
        "node": ">=12"
      }
    },
    "node_modules/@esbuild/linux-x64": {
      "version": "0.21.5",
      "resolved": "https://registry.npmjs.org/@esbuild/linux-x64/-/linux-x64-0.21.5.tgz",
      "integrity": "sha512-1rYdTpyv03iycF1+BhzrzQJCdOuAOtaqHTWJZCWvijKD2N5Xu0TtVC8/+1faWqcP9iBCWOmjmhoH94dH82BxPQ==",
      "cpu": [
        "x64"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "linux"
      ],
      "engines": {
        "node": ">=12"
      }
    },
    "node_modules/@esbuild/netbsd-x64": {
      "version": "0.21.5",
      "resolved": "https://registry.npmjs.org/@esbuild/netbsd-x64/-/netbsd-x64-0.21.5.tgz",
      "integrity": "sha512-Woi2MXzXjMULccIwMnLciyZH4nCIMpWQAs049KEeMvOcNADVxo0UBIQPfSmxB3CWKedngg7sWZdLvLczpe0tLg==",
      "cpu": [
        "x64"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "netbsd"
      ],
      "engines": {
        "node": ">=12"
      }
    },
    "node_modules/@esbuild/openbsd-x64": {
      "version": "0.21.5",
      "resolved": "https://registry.npmjs.org/@esbuild/openbsd-x64/-/openbsd-x64-0.21.5.tgz",
      "integrity": "sha512-HLNNw99xsvx12lFBUwoT8EVCsSvRNDVxNpjZ7bPn947b8gJPzeHWyNVhFsaerc0n3TsbOINvRP2byTZ5LKezow==",
      "cpu": [
        "x64"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "openbsd"
      ],
      "engines": {
        "node": ">=12"
      }
    },
    "node_modules/@esbuild/sunos-x64": {
      "version": "0.21.5",
      "resolved": "https://registry.npmjs.org/@esbuild/sunos-x64/-/sunos-x64-0.21.5.tgz",
      "integrity": "sha512-6+gjmFpfy0BHU5Tpptkuh8+uw3mnrvgs+dSPQXQOv3ekbordwnzTVEb4qnIvQcYXq6gzkyTnoZ9dZG+D4garKg==",
      "cpu": [
        "x64"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "sunos"
      ],
      "engines": {
        "node": ">=12"
      }
    },
    "node_modules/@esbuild/win32-arm64": {
      "version": "0.21.5",
      "resolved": "https://registry.npmjs.org/@esbuild/win32-arm64/-/win32-arm64-0.21.5.tgz",
      "integrity": "sha512-Z0gOTd75VvXqyq7nsl93zwahcTROgqvuAcYDUr+vOv8uHhNSKROyU961kgtCD1e95IqPKSQKH7tBTslnS3tA8A==",
      "cpu": [
        "arm64"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "win32"
      ],
      "engines": {
        "node": ">=12"
      }
    },
    "node_modules/@esbuild/win32-ia32": {
      "version": "0.21.5",
      "resolved": "https://registry.npmjs.org/@esbuild/win32-ia32/-/win32-ia32-0.21.5.tgz",
      "integrity": "sha512-SWXFF1CL2RVNMaVs+BBClwtfZSvDgtL//G/smwAc5oVK/UPu2Gu9tIaRgFmYFFKrmg3SyAjSrElf0TiJ1v8fYA==",
      "cpu": [
        "ia32"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "win32"
      ],
      "engines": {
        "node": ">=12"
      }
    },
    "node_modules/@esbuild/win32-x64": {
      "version": "0.21.5",
      "resolved": "https://registry.npmjs.org/@esbuild/win32-x64/-/win32-x64-0.21.5.tgz",
      "integrity": "sha512-tQd/1efJuzPC6rCFwEvLtci/xNFcTZknmXs98FYDfGE4wP9ClFV98nyKrzJKVPMhdDnjzLhdUyMX4PsQAPjwIw==",
      "cpu": [
        "x64"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "win32"
      ],
      "engines": {
        "node": ">=12"
      }
    },
    "node_modules/@jridgewell/gen-mapping": {
      "version": "0.3.13",
      "resolved": "https://registry.npmjs.org/@jridgewell/gen-mapping/-/gen-mapping-0.3.13.tgz",
      "integrity": "sha512-2kkt/7niJ6MgEPxF0bYdQ6etZaA+fQvDcLKckhy1yIQOzaoKjBBjSj63/aLVjYE3qhRt5dvM+uUyfCg6UKCBbA==",
      "dev": true,
      "license": "MIT",
      "dependencies": {
        "@jridgewell/sourcemap-codec": "^1.5.0",
        "@jridgewell/trace-mapping": "^0.3.24"
      }
    },
    "node_modules/@jridgewell/remapping": {
      "version": "2.3.5",
      "resolved": "https://registry.npmjs.org/@jridgewell/remapping/-/remapping-2.3.5.tgz",
      "integrity": "sha512-LI9u/+laYG4Ds1TDKSJW2YPrIlcVYOwi2fUC6xB43lueCjgxV4lffOCZCtYFiH6TNOX+tQKXx97T4IKHbhyHEQ==",
      "dev": true,
      "license": "MIT",
      "dependencies": {
        "@jridgewell/gen-mapping": "^0.3.5",
        "@jridgewell/trace-mapping": "^0.3.24"
      }
    },
    "node_modules/@jridgewell/resolve-uri": {
      "version": "3.1.3",
      "resolved": "https://registry.npmjs.org/@jridgewell/resolve-uri/-/resolve-uri-3.1.3.tgz",
      "integrity": "sha512-lhTtjtoEArWBjismtfS761S9Hlyn+nIZqOZVYoZ1Xn82PMNMVnk+jj/NhC4fAXGTs7ydONcJiR5vyQBTMDu27g==",
      "dev": true,
      "license": "MIT",
      "engines": {
        "node": ">=6.0.0"
      }
    },
    "node_modules/@jridgewell/sourcemap-codec": {
      "version": "1.6.0",
      "resolved": "https://registry.npmjs.org/@jridgewell/sourcemap-codec/-/sourcemap-codec-1.6.0.tgz",
      "integrity": "sha512-T7jf+5zgsZHwNJ4lvQ7/aezbyk0nNX+zJVWpmHA7VYsEx7a7qr5Rg5IbtJFqkgze5Y2sruq1RUY8Q837Od7iFw==",
      "dev": true,
      "license": "MIT"
    },
    "node_modules/@jridgewell/trace-mapping": {
      "version": "0.3.31",
      "resolved": "https://registry.npmjs.org/@jridgewell/trace-mapping/-/trace-mapping-0.3.31.tgz",
      "integrity": "sha512-zzNR+SdQSDJzc8joaeP8QQoCQr8NuYx2dIIytl1QeBEZHJ9uW6hebsrYgbz8hJwUQao3TWCMtmfV8Nu1twOLAw==",
      "dev": true,
      "license": "MIT",
      "dependencies": {
        "@jridgewell/resolve-uri": "^3.1.0",
        "@jridgewell/sourcemap-codec": "^1.4.14"
      }
    },
    "node_modules/@rolldown/pluginutils": {
      "version": "1.0.0-beta.27",
      "resolved": "https://registry.npmjs.org/@rolldown/pluginutils/-/pluginutils-1.0.0-beta.27.tgz",
      "integrity": "sha512-+d0F4MKMCbeVUJwG96uQ4SgAznZNSq93I3V+9NHA4OpvqG8mRCpGdKmK8l/dl02h2CCDHwW2FqilnTyDcAnqjA==",
      "dev": true,
      "license": "MIT"
    },
    "node_modules/@rollup/rollup-android-arm-eabi": {
      "version": "4.69.2",
      "resolved": "https://registry.npmjs.org/@rollup/rollup-android-arm-eabi/-/rollup-android-arm-eabi-4.69.2.tgz",
      "integrity": "sha512-4+JXsmNwJb6k+ZH8DbhAtOkDIMw4EF3ETid87fuJYHaWcDhJM3sivk6TdADS922fs1lZ8g6UAc52GWRJvmcJDA==",
      "cpu": [
        "arm"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "android"
      ]
    },
    "node_modules/@rollup/rollup-android-arm64": {
      "version": "4.69.2",
      "resolved": "https://registry.npmjs.org/@rollup/rollup-android-arm64/-/rollup-android-arm64-4.69.2.tgz",
      "integrity": "sha512-DR2XoDSNZjVH2qfQJLI1RzoIWKuxcue6lsQDg6pjU4yqieGuSrPmakwoIIutSnK5XY1WFc3LmS+b7yQctszLFA==",
      "cpu": [
        "arm64"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "android"
      ]
    },
    "node_modules/@rollup/rollup-android-x64": {
      "version": "4.69.2",
      "resolved": "https://registry.npmjs.org/@rollup/rollup-android-x64/-/rollup-android-x64-4.69.2.tgz",
      "integrity": "sha512-D2WnF0yoNKNY9NGEya0cWcGjBIylYszDsz78jgKc2Tqwptkbk+8632DxcAvidO8Y4SFpPfIYPopAVJHsuuBtQQ==",
      "cpu": [
        "x64"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "android"
      ]
    },
    "node_modules/@rollup/rollup-darwin-arm64": {
      "version": "4.69.2",
      "resolved": "https://registry.npmjs.org/@rollup/rollup-darwin-arm64/-/rollup-darwin-arm64-4.69.2.tgz",
      "integrity": "sha512-FkeYu4VRtLUJulZOetHxl6/Oe08zH7zfDnNyvVhkedsHIAFgzjvObl+jSYiSBvuEgITwlRdMNA6X/0WpELGgkw==",
      "cpu": [
        "arm64"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "darwin"
      ]
    },
    "node_modules/@rollup/rollup-darwin-x64": {
      "version": "4.69.2",
      "resolved": "https://registry.npmjs.org/@rollup/rollup-darwin-x64/-/rollup-darwin-x64-4.69.2.tgz",
      "integrity": "sha512-KU/DAAcerxcb/WLBLY32fEhSoQs+LykYzaisaPO1pov8sCw/aw17o5adED31wi5hQYMSP133fonDbqFrgkUoRw==",
      "cpu": [
        "x64"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "darwin"
      ]
    },
    "node_modules/@rollup/rollup-freebsd-arm64": {
      "version": "4.69.2",
      "resolved": "https://registry.npmjs.org/@rollup/rollup-freebsd-arm64/-/rollup-freebsd-arm64-4.69.2.tgz",
      "integrity": "sha512-b44+iwtez8hpzaVfmtXy0mtycWZ9Y1mKwg6Rfr9zmVE7XzMCTP3Y/2ickf2DDw8I4N4JQ7iiKVBpw0OxHfzoaA==",
      "cpu": [
        "arm64"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "freebsd"
      ]
    },
    "node_modules/@rollup/rollup-freebsd-x64": {
      "version": "4.69.2",
      "resolved": "https://registry.npmjs.org/@rollup/rollup-freebsd-x64/-/rollup-freebsd-x64-4.69.2.tgz",
      "integrity": "sha512-elhGo18EUNJV5rJdJdgff4lHyRn6b1SwDfcMpyQ4GlhUScaoTCLwoZ66r/l0jMUFLvgBRu7L2ozZdWWp6x/rmg==",
      "cpu": [
        "x64"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "freebsd"
      ]
    },
    "node_modules/@rollup/rollup-linux-arm-gnueabihf": {
      "version": "4.69.2",
      "resolved": "https://registry.npmjs.org/@rollup/rollup-linux-arm-gnueabihf/-/rollup-linux-arm-gnueabihf-4.69.2.tgz",
      "integrity": "sha512-ONH5g7L1KNXwusJQLd1CfZgR7RrWzrXjBKx3qA/Ud4fLSv52jn0ub5mJqZ6LgRpSZCi7F42HGqF/rHvrAyDY7Q==",
      "cpu": [
        "arm"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "linux"
      ]
    },
    "node_modules/@rollup/rollup-linux-arm-musleabihf": {
      "version": "4.69.2",
      "resolved": "https://registry.npmjs.org/@rollup/rollup-linux-arm-musleabihf/-/rollup-linux-arm-musleabihf-4.69.2.tgz",
      "integrity": "sha512-wJBt9cLcboMyp+zXWDn3mxxpio29/+RCVxKMohO2+PiHMgUvyTdlMjQWk3xoWT1xUJSUsCpRvrlZCVHgUVivfQ==",
      "cpu": [
        "arm"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "linux"
      ]
    },
    "node_modules/@rollup/rollup-linux-arm64-gnu": {
      "version": "4.69.2",
      "resolved": "https://registry.npmjs.org/@rollup/rollup-linux-arm64-gnu/-/rollup-linux-arm64-gnu-4.69.2.tgz",
      "integrity": "sha512-yN8Fw0ggOx62ppjbBQh1C+VEj5ED8BaDFbdpBY98db0lC7TAn3iW4RVK28QWbJO+owXlLcqGoatjOIoQ++595A==",
      "cpu": [
        "arm64"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "linux"
      ]
    },
    "node_modules/@rollup/rollup-linux-arm64-musl": {
      "version": "4.69.2",
      "resolved": "https://registry.npmjs.org/@rollup/rollup-linux-arm64-musl/-/rollup-linux-arm64-musl-4.69.2.tgz",
      "integrity": "sha512-f5nXyEWYBTGfUbSRYuoC0Jis6USg31xbITegn/ykfsoGerYQG8lxqmVJ5qzbbG5Iez08YZodnjut+0TDj9lybg==",
      "cpu": [
        "arm64"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "linux"
      ]
    },
    "node_modules/@rollup/rollup-linux-loong64-gnu": {
      "version": "4.69.2",
      "resolved": "https://registry.npmjs.org/@rollup/rollup-linux-loong64-gnu/-/rollup-linux-loong64-gnu-4.69.2.tgz",
      "integrity": "sha512-AFV+MEeYk4RX5wEjdDG9ZaNHfvZmMycMJyoFeO8XgbobB3rR7a7IqYcVxNpC3YGIECH7DihUQB4MG8RyWtYibA==",
      "cpu": [
        "loong64"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "linux"
      ]
    },
    "node_modules/@rollup/rollup-linux-loong64-musl": {
      "version": "4.69.2",
      "resolved": "https://registry.npmjs.org/@rollup/rollup-linux-loong64-musl/-/rollup-linux-loong64-musl-4.69.2.tgz",
      "integrity": "sha512-1NLqfKVgZ2W87ttnsCyO7qa2jplE3+w5YuTcqFcSbGnh856UjUQgPgYriHcPLeOSjfMda9MEjkSBuRlixogFgQ==",
      "cpu": [
        "loong64"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "linux"
      ]
    },
    "node_modules/@rollup/rollup-linux-ppc64-gnu": {
      "version": "4.69.2",
      "resolved": "https://registry.npmjs.org/@rollup/rollup-linux-ppc64-gnu/-/rollup-linux-ppc64-gnu-4.69.2.tgz",
      "integrity": "sha512-GtD/zYRaCnKmprkcR2QG2vHHIFoNv/PACA/zlfKrucQ1zl5gbhtK4+7xztFEV3a0/9PVSv1i2M3OovklDWaddg==",
      "cpu": [
        "ppc64"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "linux"
      ]
    },
    "node_modules/@rollup/rollup-linux-ppc64-musl": {
      "version": "4.69.2",
      "resolved": "https://registry.npmjs.org/@rollup/rollup-linux-ppc64-musl/-/rollup-linux-ppc64-musl-4.69.2.tgz",
      "integrity": "sha512-66aTVv7j3cCftdj5X22CHMgSnPoBWaRVa8zk7Z8U9veLPCU/PQSP6dLYOeR5efg4vwqyHiMs2XLQRuALTX4jYw==",
      "cpu": [
        "ppc64"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "linux"
      ]
    },
    "node_modules/@rollup/rollup-linux-riscv64-gnu": {
      "version": "4.69.2",
      "resolved": "https://registry.npmjs.org/@rollup/rollup-linux-riscv64-gnu/-/rollup-linux-riscv64-gnu-4.69.2.tgz",
      "integrity": "sha512-/0pP6xC1CvzENgWzKp78GD31Gck5O5cgQ4RA6L/tnMl24JztKfUSkbjsVPrVg+f6pY1BdUKGOW/oL0oxQdddHw==",
      "cpu": [
        "riscv64"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "linux"
      ]
    },
    "node_modules/@rollup/rollup-linux-riscv64-musl": {
      "version": "4.69.2",
      "resolved": "https://registry.npmjs.org/@rollup/rollup-linux-riscv64-musl/-/rollup-linux-riscv64-musl-4.69.2.tgz",
      "integrity": "sha512-1pRZJ9EhC46pnO5nZhKvg7o8ZGfRldmvMmI9WG+zxlmmvkbz1B+72MOCDRIXa6azOJEZxWG390ZdLRCroK9KCg==",
      "cpu": [
        "riscv64"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "linux"
      ]
    },
    "node_modules/@rollup/rollup-linux-s390x-gnu": {
      "version": "4.69.2",
      "resolved": "https://registry.npmjs.org/@rollup/rollup-linux-s390x-gnu/-/rollup-linux-s390x-gnu-4.69.2.tgz",
      "integrity": "sha512-1OtbEn4eSRxLwcv3JyGAGCSDnzSRwhTXM0F0lqH+W3yk+VYsvRl+eMYspQ1OC3U9fRbYuaVADIXwXEMBzu+30Q==",
      "cpu": [
        "s390x"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "linux"
      ]
    },
    "node_modules/@rollup/rollup-linux-x64-gnu": {
      "version": "4.69.2",
      "resolved": "https://registry.npmjs.org/@rollup/rollup-linux-x64-gnu/-/rollup-linux-x64-gnu-4.69.2.tgz",
      "integrity": "sha512-f6r8/c2UkIDBKlw5qutZRjLMIlsBdb8auSvZODyG7+DX4dG8abi91IqnGxntj0K0PJTjLk1y6Z0An3noMOF7dw==",
      "cpu": [
        "x64"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "linux"
      ]
    },
    "node_modules/@rollup/rollup-linux-x64-musl": {
      "version": "4.69.2",
      "resolved": "https://registry.npmjs.org/@rollup/rollup-linux-x64-musl/-/rollup-linux-x64-musl-4.69.2.tgz",
      "integrity": "sha512-r0lxrwJN9QY8KwbjnWz6UGpWV5VXckFj4/eqnsRnhNniRG1xrq6ph4hrr6kVJABVvKnXa1kZLt3bGyjSa1lHAg==",
      "cpu": [
        "x64"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "linux"
      ]
    },
    "node_modules/@rollup/rollup-openbsd-x64": {
      "version": "4.69.2",
      "resolved": "https://registry.npmjs.org/@rollup/rollup-openbsd-x64/-/rollup-openbsd-x64-4.69.2.tgz",
      "integrity": "sha512-r94yeG4t+g0GLBpEsfokcIlNNVYaVVN6Ng+9JFRp54UZAqmr3Bu9Vfi1IfONqfL8A5HQhRl2zVhQFNXSYFbMfQ==",
      "cpu": [
        "x64"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "openbsd"
      ]
    },
    "node_modules/@rollup/rollup-openharmony-arm64": {
      "version": "4.69.2",
      "resolved": "https://registry.npmjs.org/@rollup/rollup-openharmony-arm64/-/rollup-openharmony-arm64-4.69.2.tgz",
      "integrity": "sha512-Iy+0E2dlt1bZh5EDGJYvutlw7xCebpLXSj4UcioF22atlZAGeBK1mzU87sKPACiK7E5i24MyCvYnOh9dYlYaCA==",
      "cpu": [
        "arm64"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "openharmony"
      ]
    },
    "node_modules/@rollup/rollup-win32-arm64-msvc": {
      "version": "4.69.2",
      "resolved": "https://registry.npmjs.org/@rollup/rollup-win32-arm64-msvc/-/rollup-win32-arm64-msvc-4.69.2.tgz",
      "integrity": "sha512-6QX54PqiBb3ghQrkoDjBQHFjdN38UDnKa8VySVIJ1/lWyTlovcr9zy7CuK0aRPVAo9THrM0M21WCJXBJNJqFMA==",
      "cpu": [
        "arm64"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "win32"
      ]
    },
    "node_modules/@rollup/rollup-win32-ia32-msvc": {
      "version": "4.69.2",
      "resolved": "https://registry.npmjs.org/@rollup/rollup-win32-ia32-msvc/-/rollup-win32-ia32-msvc-4.69.2.tgz",
      "integrity": "sha512-XrJjR/1yAYxg91k9xzscqLTJJoQJQcFnJrIlgFvpq//wpSTQy88fJ6HZ2XeNNrFnzYAMPRtVCL1/o5UpbOLqfw==",
      "cpu": [
        "ia32"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "win32"
      ]
    },
    "node_modules/@rollup/rollup-win32-x64-gnu": {
      "version": "4.69.2",
      "resolved": "https://registry.npmjs.org/@rollup/rollup-win32-x64-gnu/-/rollup-win32-x64-gnu-4.69.2.tgz",
      "integrity": "sha512-Ly3HSSfCDa7TM5qKuKaG41iRMx0DAbtDS0KEMK8dca773LaRRxZwKmb1vyGvlBUCjz89jttqM5AiQZ/GsPAHCg==",
      "cpu": [
        "x64"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "win32"
      ]
    },
    "node_modules/@rollup/rollup-win32-x64-msvc": {
      "version": "4.69.2",
      "resolved": "https://registry.npmjs.org/@rollup/rollup-win32-x64-msvc/-/rollup-win32-x64-msvc-4.69.2.tgz",
      "integrity": "sha512-fgFsmnRFyTzkNGdyAGloCpbMlBVeeajaz7njIovDfzaFZImR7ADo6TqoJ1xaP399bBT2JFH9cdONfP1De114aw==",
      "cpu": [
        "x64"
      ],
      "dev": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "win32"
      ]
    },
    "node_modules/@supabase/auth-js": {
      "version": "2.120.0",
      "resolved": "https://registry.npmjs.org/@supabase/auth-js/-/auth-js-2.120.0.tgz",
      "integrity": "sha512-gORJ9uYl2pmREaLi54wGWeFisPibvbYPEzMrzH1DKbdGBDiDRJ1Us0nVGkwCBQ9xt24ETD5TO+3tjKHaVNd2Gg==",
      "license": "MIT",
      "dependencies": {
        "tslib": "2.8.1"
      },
      "engines": {
        "node": ">=22.0.0"
      }
    },
    "node_modules/@supabase/functions-js": {
      "version": "2.120.0",
      "resolved": "https://registry.npmjs.org/@supabase/functions-js/-/functions-js-2.120.0.tgz",
      "integrity": "sha512-67++k8ZFik1Yg4101cuCJ0hrYKyFMZTjUaqrq+l2fFk1EEfeyiBkiTBeGjSEvJKp+3PtNsFT6YuXFIElHSRp+w==",
      "license": "MIT",
      "dependencies": {
        "tslib": "2.8.1"
      },
      "engines": {
        "node": ">=22.0.0"
      }
    },
    "node_modules/@supabase/phoenix": {
      "version": "0.4.5",
      "resolved": "https://registry.npmjs.org/@supabase/phoenix/-/phoenix-0.4.5.tgz",
      "integrity": "sha512-aAn9H9ovVyeApKy11OWOrrOGq8DV68yWeH4ud2lN9fzn4aO8Zb5GLL9m1pUg9nLqIcT+ZDfAcsZe0E/nqdv2lw==",
      "license": "MIT"
    },
    "node_modules/@supabase/postgrest-js": {
      "version": "2.120.0",
      "resolved": "https://registry.npmjs.org/@supabase/postgrest-js/-/postgrest-js-2.120.0.tgz",
      "integrity": "sha512-ApkAXcTuDEFqbOqHt0hjxvK/+bp7uUJ11xoDJeeoVpMmGy//O9+ubeFQIboo0aV8q32QU6IhChNB8g2WGVrMBw==",
      "license": "MIT",
      "dependencies": {
        "tslib": "2.8.1"
      },
      "engines": {
        "node": ">=22.0.0"
      }
    },
    "node_modules/@supabase/realtime-js": {
      "version": "2.120.0",
      "resolved": "https://registry.npmjs.org/@supabase/realtime-js/-/realtime-js-2.120.0.tgz",
      "integrity": "sha512-7cR0pLGlc4hVNROTNeF0WidA+s/UgHKDqADY0fYdCif2rhQxkPmLYIwFnStkI+l9F4tbK+8LX0lsI671a/97Mw==",
      "license": "MIT",
      "dependencies": {
        "@supabase/phoenix": "0.4.5",
        "tslib": "2.8.1"
      },
      "engines": {
        "node": ">=22.0.0"
      }
    },
    "node_modules/@supabase/storage-js": {
      "version": "2.120.0",
      "resolved": "https://registry.npmjs.org/@supabase/storage-js/-/storage-js-2.120.0.tgz",
      "integrity": "sha512-NzjmKCVs8WLrvxCoNM1ubIdxT1rOv3X9CtBp3u6/FhhFxJfbGEd56Z92LyfurBcGRv5avVgrnO4O8hS1tL7UNw==",
      "license": "MIT",
      "dependencies": {
        "iceberg-js": "^0.8.1",
        "tslib": "2.8.1"
      },
      "engines": {
        "node": ">=22.0.0"
      }
    },
    "node_modules/@supabase/supabase-js": {
      "version": "2.120.0",
      "resolved": "https://registry.npmjs.org/@supabase/supabase-js/-/supabase-js-2.120.0.tgz",
      "integrity": "sha512-OYTEJXaNElU3rx1lyIIsaA2kiGGN0yKDCWRhoYfL528hHyHAjiHaQw8Hulte+xRTaUkYLOCs2USyaGiL9xgRlA==",
      "license": "MIT",
      "dependencies": {
        "@supabase/auth-js": "2.120.0",
        "@supabase/functions-js": "2.120.0",
        "@supabase/postgrest-js": "2.120.0",
        "@supabase/realtime-js": "2.120.0",
        "@supabase/storage-js": "2.120.0"
      },
      "engines": {
        "node": ">=22.0.0"
      },
      "peerDependencies": {
        "@opentelemetry/api": ">=1.0.0"
      },
      "peerDependenciesMeta": {
        "@opentelemetry/api": {
          "optional": true
        }
      }
    },
    "node_modules/@types/babel__core": {
      "version": "7.20.5",
      "resolved": "https://registry.npmjs.org/@types/babel__core/-/babel__core-7.20.5.tgz",
      "integrity": "sha512-qoQprZvz5wQFJwMDqeseRXWv3rqMvhgpbXFfVyWhbx9X47POIA6i/+dXefEmZKoAgOaTdaIgNSMqMIU61yRyzA==",
      "dev": true,
      "license": "MIT",
      "dependencies": {
        "@babel/parser": "^7.20.7",
        "@babel/types": "^7.20.7",
        "@types/babel__generator": "*",
        "@types/babel__template": "*",
        "@types/babel__traverse": "*"
      }
    },
    "node_modules/@types/babel__generator": {
      "version": "7.27.0",
      "resolved": "https://registry.npmjs.org/@types/babel__generator/-/babel__generator-7.27.0.tgz",
      "integrity": "sha512-ufFd2Xi92OAVPYsy+P4n7/U7e68fex0+Ee8gSG9KX7eo084CWiQ4sdxktvdl0bOPupXtVJPY19zk6EwWqUQ8lg==",
      "dev": true,
      "license": "MIT",
      "dependencies": {
        "@babel/types": "^7.0.0"
      }
    },
    "node_modules/@types/babel__template": {
      "version": "7.4.4",
      "resolved": "https://registry.npmjs.org/@types/babel__template/-/babel__template-7.4.4.tgz",
      "integrity": "sha512-h/NUaSyG5EyxBIp8YRxo4RMe2/qQgvyowRwVMzhYhBCONbW8PUsg4lkFMrhgZhUe5z3L3MiLDuvyJ/CaPa2A8A==",
      "dev": true,
      "license": "MIT",
      "dependencies": {
        "@babel/parser": "^7.1.0",
        "@babel/types": "^7.0.0"
      }
    },
    "node_modules/@types/babel__traverse": {
      "version": "7.28.0",
      "resolved": "https://registry.npmjs.org/@types/babel__traverse/-/babel__traverse-7.28.0.tgz",
      "integrity": "sha512-8PvcXf70gTDZBgt9ptxJ8elBeBjcLOAcOtoO/mPJjtji1+CdGbHgm77om1GrsPxsiE+uXIpNSK64UYaIwQXd4Q==",
      "dev": true,
      "license": "MIT",
      "dependencies": {
        "@babel/types": "^7.28.2"
      }
    },
    "node_modules/@types/estree": {
      "version": "1.0.11",
      "resolved": "https://registry.npmjs.org/@types/estree/-/estree-1.0.11.tgz",
      "integrity": "sha512-YBdNe5JcjYR0sPhJW1QIeRCmI11YhYvaRuGCs9+WCeTTb+Yhb2BE2XMe5/wAqF10FK5g3+q1PDhQABfT7aX0gg==",
      "dev": true,
      "license": "MIT"
    },
    "node_modules/@types/pako": {
      "version": "2.0.4",
      "resolved": "https://registry.npmjs.org/@types/pako/-/pako-2.0.4.tgz",
      "integrity": "sha512-VWDCbrLeVXJM9fihYodcLiIv0ku+AlOa/TQ1SvYOaBuyrSKgEcro95LJyIsJ4vSo6BXIxOKxiJAat04CmST9Fw==",
      "license": "MIT"
    },
    "node_modules/@types/raf": {
      "version": "3.4.3",
      "resolved": "https://registry.npmjs.org/@types/raf/-/raf-3.4.3.tgz",
      "integrity": "sha512-c4YAvMedbPZ5tEyxzQdMoOhhJ4RD3rngZIdwC2/qDN3d7JpEhB6fiBRKVY1lg5B7Wk+uPBjn5f39j1/2MY1oOw==",
      "license": "MIT",
      "optional": true
    },
    "node_modules/@types/trusted-types": {
      "version": "2.0.7",
      "resolved": "https://registry.npmjs.org/@types/trusted-types/-/trusted-types-2.0.7.tgz",
      "integrity": "sha512-ScaPdn1dQczgbl0QFTeTOmVHFULt394XJgOQNoyVhZ6r2vLnMLJfBPd53SB52T/3G36VI1/g2MZaX0cwDuXsfw==",
      "license": "MIT",
      "optional": true
    },
    "node_modules/@vitejs/plugin-react": {
      "version": "4.7.0",
      "resolved": "https://registry.npmjs.org/@vitejs/plugin-react/-/plugin-react-4.7.0.tgz",
      "integrity": "sha512-gUu9hwfWvvEDBBmgtAowQCojwZmJ5mcLn3aufeCsitijs3+f2NsrPtlAWIR6OPiqljl96GVCUbLe0HyqIpVaoA==",
      "dev": true,
      "license": "MIT",
      "dependencies": {
        "@babel/core": "^7.28.0",
        "@babel/plugin-transform-react-jsx-self": "^7.27.1",
        "@babel/plugin-transform-react-jsx-source": "^7.27.1",
        "@rolldown/pluginutils": "1.0.0-beta.27",
        "@types/babel__core": "^7.20.5",
        "react-refresh": "^0.17.0"
      },
      "engines": {
        "node": "^14.18.0 || >=16.0.0"
      },
      "peerDependencies": {
        "vite": "^4.2.0 || ^5.0.0 || ^6.0.0 || ^7.0.0"
      }
    },
    "node_modules/base64-arraybuffer": {
      "version": "1.0.2",
      "resolved": "https://registry.npmjs.org/base64-arraybuffer/-/base64-arraybuffer-1.0.2.tgz",
      "integrity": "sha512-I3yl4r9QB5ZRY3XuJVEPfc2XhZO6YweFPI+UovAzn+8/hb3oJ6lnysaFcjVpkCPfVWFUDvoZ8kmVDP7WyRtYtQ==",
      "license": "MIT",
      "optional": true,
      "engines": {
        "node": ">= 0.6.0"
      }
    },
    "node_modules/baseline-browser-mapping": {
      "version": "2.11.41",
      "resolved": "https://registry.npmjs.org/baseline-browser-mapping/-/baseline-browser-mapping-2.11.41.tgz",
      "integrity": "sha512-yjL/sZCpbpL0ocwmrUe1YFUelyMcifcByF4UYCBDyubFXQRs3lUjo9VoPKdjoFFhmzLAAGNJb1GBBCQJ6B4eyg==",
      "dev": true,
      "license": "Apache-2.0",
      "bin": {
        "baseline-browser-mapping": "dist/cli.cjs"
      },
      "engines": {
        "node": ">=6.0.0"
      }
    },
    "node_modules/browserslist": {
      "version": "4.29.6",
      "resolved": "https://registry.npmjs.org/browserslist/-/browserslist-4.29.6.tgz",
      "integrity": "sha512-CmVVIQ3RVc5HxYEc9X84GvxK/C8C1wH8TlKAiO7uTxF8PDwt7r8t9Qk3J9NkMOVzX5O/HbLv3yzxZg9HPrnI9w==",
      "dev": true,
      "funding": [
        {
          "type": "opencollective",
          "url": "https://opencollective.com/browserslist"
        },
        {
          "type": "tidelift",
          "url": "https://tidelift.com/funding/github/npm/browserslist"
        },
        {
          "type": "github",
          "url": "https://github.com/sponsors/ai"
        }
      ],
      "license": "MIT",
      "dependencies": {
        "baseline-browser-mapping": "^2.11.37",
        "caniuse-lite": "^1.0.30001826",
        "electron-to-chromium": "^1.5.486",
        "node-releases": "^2.0.64",
        "update-browserslist-db": "^1.4.0"
      },
      "bin": {
        "browserslist": "cli.js"
      },
      "engines": {
        "node": "^6 || ^7 || ^8 || ^9 || ^10 || ^11 || ^12 || >=13.7"
      }
    },
    "node_modules/caniuse-lite": {
      "version": "1.0.30001829",
      "resolved": "https://registry.npmjs.org/caniuse-lite/-/caniuse-lite-1.0.30001829.tgz",
      "integrity": "sha512-FeVvlaVr3r+cdHIYXyZhtVkqroSYjYaoNxItxQNjusurUE+IqODawDsbzk02HJgi2RdKiaGGFm+EKbXku+yITg==",
      "dev": true,
      "funding": [
        {
          "type": "opencollective",
          "url": "https://opencollective.com/browserslist"
        },
        {
          "type": "tidelift",
          "url": "https://tidelift.com/funding/github/npm/caniuse-lite"
        },
        {
          "type": "github",
          "url": "https://github.com/sponsors/ai"
        }
      ],
      "license": "CC-BY-4.0"
    },
    "node_modules/canvg": {
      "version": "3.0.11",
      "resolved": "https://registry.npmjs.org/canvg/-/canvg-3.0.11.tgz",
      "integrity": "sha512-5ON+q7jCTgMp9cjpu4Jo6XbvfYwSB2Ow3kzHKfIyJfaCAOHLbdKPQqGKgfED/R5B+3TFFfe8pegYA+b423SRyA==",
      "license": "MIT",
      "optional": true,
      "dependencies": {
        "@babel/runtime": "^7.12.5",
        "@types/raf": "^3.4.0",
        "core-js": "^3.8.3",
        "raf": "^3.4.1",
        "regenerator-runtime": "^0.13.7",
        "rgbcolor": "^1.0.1",
        "stackblur-canvas": "^2.0.0",
        "svg-pathdata": "^6.0.3"
      },
      "engines": {
        "node": ">=10.0.0"
      }
    },
    "node_modules/convert-source-map": {
      "version": "2.0.0",
      "resolved": "https://registry.npmjs.org/convert-source-map/-/convert-source-map-2.0.0.tgz",
      "integrity": "sha512-Kvp459HrV2FEJ1CAsi1Ku+MY3kasH19TFykTz2xWmMeq6bk2NU3XXvfJ+Q61m0xktWwt+1HSYf3JZsTms3aRJg==",
      "dev": true,
      "license": "MIT"
    },
    "node_modules/core-js": {
      "version": "3.51.0",
      "resolved": "https://registry.npmjs.org/core-js/-/core-js-3.51.0.tgz",
      "integrity": "sha512-7bDKx/5jm5MxzsXxc93g6Z2+4ZsuT/MddrfRmTDJNAkWsYWHU8EVNEsBiIEWnMAMCHMmRfUEjkuo3jeNBOIHRw==",
      "hasInstallScript": true,
      "license": "MIT",
      "optional": true,
      "engines": {
        "node": "*"
      },
      "funding": {
        "type": "opencollective",
        "url": "https://opencollective.com/core-js"
      }
    },
    "node_modules/css-line-break": {
      "version": "2.1.0",
      "resolved": "https://registry.npmjs.org/css-line-break/-/css-line-break-2.1.0.tgz",
      "integrity": "sha512-FHcKFCZcAha3LwfVBhCQbW2nCNbkZXn7KVUJcsT5/P8YmfsVja0FMPJr0B903j/E69HUphKiV9iQArX8SDYA4w==",
      "license": "MIT",
      "optional": true,
      "dependencies": {
        "utrie": "^1.0.2"
      }
    },
    "node_modules/debug": {
      "version": "4.4.3",
      "resolved": "https://registry.npmjs.org/debug/-/debug-4.4.3.tgz",
      "integrity": "sha512-RGwwWnwQvkVfavKVt22FGLw+xYSdzARwm0ru6DhTVA3umU5hZc28V3kO4stgYryrTlLpuvgI9GiijltAjNbcqA==",
      "dev": true,
      "license": "MIT",
      "dependencies": {
        "ms": "^2.1.3"
      },
      "engines": {
        "node": ">=6.0"
      },
      "peerDependenciesMeta": {
        "supports-color": {
          "optional": true
        }
      }
    },
    "node_modules/dompurify": {
      "version": "3.5.0",
      "resolved": "https://registry.npmjs.org/dompurify/-/dompurify-3.5.0.tgz",
      "integrity": "sha512-LYC0ZkE8P1V42JsRYTwMdme/2ET8SpOc5AA2eOFjP/IadvRd2fwiT4TVz5vkfy0XUx12aS2UaRkTnfVPNOv9vw==",
      "license": "(MPL-2.0 OR Apache-2.0)",
      "optional": true,
      "optionalDependencies": {
        "@types/trusted-types": "^2.0.7"
      }
    },
    "node_modules/electron-to-chromium": {
      "version": "1.5.496",
      "resolved": "https://registry.npmjs.org/electron-to-chromium/-/electron-to-chromium-1.5.496.tgz",
      "integrity": "sha512-4sf4mO47X5zvV2sdcuxiI2JCk7isjijaim3YGhl3bleY+fOf7dvua8Ucg889v3htWk8bP3T2+eYVxx9bUGTvPQ==",
      "dev": true,
      "license": "ISC"
    },
    "node_modules/esbuild": {
      "version": "0.21.5",
      "resolved": "https://registry.npmjs.org/esbuild/-/esbuild-0.21.5.tgz",
      "integrity": "sha512-mg3OPMV4hXywwpoDxu3Qda5xCKQi+vCTZq8S9J/EpkhB2HzKXq4SNFZE3+NK93JYxc8VMSep+lOUSC/RVKaBqw==",
      "dev": true,
      "hasInstallScript": true,
      "license": "MIT",
      "bin": {
        "esbuild": "bin/esbuild"
      },
      "engines": {
        "node": ">=12"
      },
      "optionalDependencies": {
        "@esbuild/aix-ppc64": "0.21.5",
        "@esbuild/android-arm": "0.21.5",
        "@esbuild/android-arm64": "0.21.5",
        "@esbuild/android-x64": "0.21.5",
        "@esbuild/darwin-arm64": "0.21.5",
        "@esbuild/darwin-x64": "0.21.5",
        "@esbuild/freebsd-arm64": "0.21.5",
        "@esbuild/freebsd-x64": "0.21.5",
        "@esbuild/linux-arm": "0.21.5",
        "@esbuild/linux-arm64": "0.21.5",
        "@esbuild/linux-ia32": "0.21.5",
        "@esbuild/linux-loong64": "0.21.5",
        "@esbuild/linux-mips64el": "0.21.5",
        "@esbuild/linux-ppc64": "0.21.5",
        "@esbuild/linux-riscv64": "0.21.5",
        "@esbuild/linux-s390x": "0.21.5",
        "@esbuild/linux-x64": "0.21.5",
        "@esbuild/netbsd-x64": "0.21.5",
        "@esbuild/openbsd-x64": "0.21.5",
        "@esbuild/sunos-x64": "0.21.5",
        "@esbuild/win32-arm64": "0.21.5",
        "@esbuild/win32-ia32": "0.21.5",
        "@esbuild/win32-x64": "0.21.5"
      }
    },
    "node_modules/escalade": {
      "version": "3.2.0",
      "resolved": "https://registry.npmjs.org/escalade/-/escalade-3.2.0.tgz",
      "integrity": "sha512-WUj2qlxaQtO4g6Pq5c29GTcWGDyd8itL8zTlipgECz3JesAiiOKotd8JU6otB3PACgG6xkJUyVhboMS+bje/jA==",
      "dev": true,
      "license": "MIT",
      "engines": {
        "node": ">=6"
      }
    },
    "node_modules/fast-png": {
      "version": "6.4.0",
      "resolved": "https://registry.npmjs.org/fast-png/-/fast-png-6.4.0.tgz",
      "integrity": "sha512-kAqZq1TlgBjZcLr5mcN6NP5Rv4V2f22z00c3g8vRrwkcqjerx7BEhPbOnWCPqaHUl2XWQBJQvOT/FQhdMT7X/Q==",
      "license": "MIT",
      "dependencies": {
        "@types/pako": "^2.0.3",
        "iobuffer": "^5.3.2",
        "pako": "^2.1.0"
      }
    },
    "node_modules/fflate": {
      "version": "0.8.3",
      "resolved": "https://registry.npmjs.org/fflate/-/fflate-0.8.3.tgz",
      "integrity": "sha512-tbZNuJrLwGUp3zshBtdy4W+ORxZuIh8a5ilyIEQDC5rY1f3U20JMry0Ll3WBzU58EZKsEuJFXhb5gwv8CsPvgA==",
      "license": "MIT"
    },
    "node_modules/fsevents": {
      "version": "2.3.3",
      "resolved": "https://registry.npmjs.org/fsevents/-/fsevents-2.3.3.tgz",
      "integrity": "sha512-5xoDfX+fL7faATnagmWPpbFtwh/R77WmMMqqHGS65C3vvB0YHrgF+B1YmZ3441tMj5n63k0212XNoJwzlhffQw==",
      "dev": true,
      "hasInstallScript": true,
      "license": "MIT",
      "optional": true,
      "os": [
        "darwin"
      ],
      "engines": {
        "node": "^8.16.0 || ^10.6.0 || >=11.0.0"
      }
    },
    "node_modules/gensync": {
      "version": "1.0.0-beta.2",
      "resolved": "https://registry.npmjs.org/gensync/-/gensync-1.0.0-beta.2.tgz",
      "integrity": "sha512-3hN7NaskYvMDLQY55gnW3NQ+mesEAepTqlg+VEbj7zzqEMBVNhzcGYYeqFo/TlYz6eQiFcp1HcsCZO+nGgS8zg==",
      "dev": true,
      "license": "MIT",
      "engines": {
        "node": ">=6.9.0"
      }
    },
    "node_modules/html2canvas": {
      "version": "1.4.1",
      "resolved": "https://registry.npmjs.org/html2canvas/-/html2canvas-1.4.1.tgz",
      "integrity": "sha512-fPU6BHNpsyIhr8yyMpTLLxAbkaK8ArIBcmZIRiBLiDhjeqvXolaEmDGmELFuX9I4xDcaKKcJl+TKZLqruBbmWA==",
      "license": "MIT",
      "optional": true,
      "dependencies": {
        "css-line-break": "^2.1.0",
        "text-segmentation": "^1.0.3"
      },
      "engines": {
        "node": ">=8.0.0"
      }
    },
    "node_modules/iceberg-js": {
      "version": "0.8.1",
      "resolved": "https://registry.npmjs.org/iceberg-js/-/iceberg-js-0.8.1.tgz",
      "integrity": "sha512-1dhVQZXhcHje7798IVM+xoo/1ZdVfzOMIc8/rgVSijRK38EDqOJoGula9N/8ZI5RD8QTxNQtK/Gozpr+qUqRRA==",
      "license": "MIT",
      "engines": {
        "node": ">=20.0.0"
      }
    },
    "node_modules/iobuffer": {
      "version": "5.4.0",
      "resolved": "https://registry.npmjs.org/iobuffer/-/iobuffer-5.4.0.tgz",
      "integrity": "sha512-DRebOWuqDvxunfkNJAlc3IzWIPD5xVxwUNbHr7xKB8E6aLJxIPfNX3CoMJghcFjpv6RWQsrcJbghtEwSPoJqMA==",
      "license": "MIT"
    },
    "node_modules/js-tokens": {
      "version": "4.0.0",
      "resolved": "https://registry.npmjs.org/js-tokens/-/js-tokens-4.0.0.tgz",
      "integrity": "sha512-RdJUflcE3cUzKiMqQgsCu06FPu9UdIJO0beYbPhHN4k6apgJtifcoCtT9bcxOpYBtpD2kCM6Sbzg4CausW/PKQ==",
      "license": "MIT"
    },
    "node_modules/jsesc": {
      "version": "3.1.0",
      "resolved": "https://registry.npmjs.org/jsesc/-/jsesc-3.1.0.tgz",
      "integrity": "sha512-/sM3dO2FOzXjKQhJuo0Q173wf2KOo8t4I8vHy6lF9poUp7bKT0/NHE8fPX23PwfhnykfqnC2xRxOnVw5XuGIaA==",
      "dev": true,
      "license": "MIT",
      "bin": {
        "jsesc": "bin/jsesc"
      },
      "engines": {
        "node": ">=6"
      }
    },
    "node_modules/json5": {
      "version": "2.2.3",
      "resolved": "https://registry.npmjs.org/json5/-/json5-2.2.3.tgz",
      "integrity": "sha512-XmOWe7eyHYH14cLdVPoyg+GOH3rYX++KpzrylJwSW98t3Nk+U8XOl8FWKOgwtzdb8lXGf6zYwDUzeHMWfxasyg==",
      "dev": true,
      "license": "MIT",
      "bin": {
        "json5": "lib/cli.js"
      },
      "engines": {
        "node": ">=6"
      }
    },
    "node_modules/jspdf": {
      "version": "4.2.1",
      "resolved": "https://registry.npmjs.org/jspdf/-/jspdf-4.2.1.tgz",
      "integrity": "sha512-YyAXyvnmjTbR4bHQRLzex3CuINCDlQnBqoSYyjJwTP2x9jDLuKDzy7aKUl0hgx3uhcl7xzg32agn5vlie6HIlQ==",
      "license": "MIT",
      "dependencies": {
        "@babel/runtime": "^7.28.6",
        "fast-png": "^6.2.0",
        "fflate": "^0.8.1"
      },
      "optionalDependencies": {
        "canvg": "^3.0.11",
        "core-js": "^3.6.0",
        "dompurify": "^3.3.1",
        "html2canvas": "^1.0.0-rc.5"
      }
    },
    "node_modules/jspdf-autotable": {
      "version": "5.0.9",
      "resolved": "https://registry.npmjs.org/jspdf-autotable/-/jspdf-autotable-5.0.9.tgz",
      "integrity": "sha512-wIOG2ggjG6Y7qvqjgFACZZeu+oHxoxrhwCn1lTMxjPhojLVVvu2U2yS2srVCYl0CXe6pqiG/jQMIIS0CFn1ssw==",
      "license": "MIT",
      "peerDependencies": {
        "jspdf": "^2 || ^3 || ^4"
      }
    },
    "node_modules/loose-envify": {
      "version": "1.4.0",
      "resolved": "https://registry.npmjs.org/loose-envify/-/loose-envify-1.4.0.tgz",
      "integrity": "sha512-lyuxPGr/Wfhrlem2CL/UcnUc1zcqKAImBDzukY7Y5F/yQiNdko6+fRLevlw1HgMySw7f611UIY408EtxRSoK3Q==",
      "license": "MIT",
      "dependencies": {
        "js-tokens": "^3.0.0 || ^4.0.0"
      },
      "bin": {
        "loose-envify": "cli.js"
      }
    },
    "node_modules/lru-cache": {
      "version": "5.1.1",
      "resolved": "https://registry.npmjs.org/lru-cache/-/lru-cache-5.1.1.tgz",
      "integrity": "sha512-KpNARQA3Iwv+jTA0utUVVbrh+Jlrr1Fv0e56GGzAFOXN7dk/FviaDW8LHmK52DlcH4WP2n6gI8vN1aesBFgo9w==",
      "dev": true,
      "license": "ISC",
      "dependencies": {
        "yallist": "^3.0.2"
      }
    },
    "node_modules/ms": {
      "version": "2.1.3",
      "resolved": "https://registry.npmjs.org/ms/-/ms-2.1.3.tgz",
      "integrity": "sha512-6FlzubTLZG3J2a/NVCAleEhjzq5oxgHyaCU9yYXvcLsvoVaHJq/s5xXI6/XXP6tz7R9xAOtHnSO/tXtF3WRTlA==",
      "dev": true,
      "license": "MIT"
    },
    "node_modules/nanoid": {
      "version": "3.3.20",
      "resolved": "https://registry.npmjs.org/nanoid/-/nanoid-3.3.20.tgz",
      "integrity": "sha512-uKdg2G3GNCKQn9byYOpxbGqrT2fGO5KRt5J/8b3pok8rT6qxGWF6hxMyJiEYtAf+FVyYuD9hRaDqX5uPFYJ4ZQ==",
      "dev": true,
      "funding": [
        {
          "type": "github",
          "url": "https://github.com/sponsors/ai"
        }
      ],
      "license": "MIT",
      "bin": {
        "nanoid": "bin/nanoid.cjs"
      },
      "engines": {
        "node": "^10 || ^12 || ^13.7 || ^14 || >=15.0.1"
      }
    },
    "node_modules/node-releases": {
      "version": "2.0.66",
      "resolved": "https://registry.npmjs.org/node-releases/-/node-releases-2.0.66.tgz",
      "integrity": "sha512-uSMWN9/XtWzxaE0d9ZNHe00Hda6028AXH3WRjTsK71neiPCSeL5nGSD9MXTQX/6Qx0k7Op1AyyinmIUw9fBzrg==",
      "dev": true,
      "license": "MIT",
      "engines": {
        "node": ">=18"
      }
    },
    "node_modules/pako": {
      "version": "2.2.0",
      "resolved": "https://registry.npmjs.org/pako/-/pako-2.2.0.tgz",
      "integrity": "sha512-zJq6RP/5q+TO2OpFV3FHzlPnFjmkb7Nc99a5SNjJE+uu/PkpChs+NIZSSzbBoD+6kjiISXjfYdwj1ZRQ81dz/w==",
      "funding": [
        {
          "type": "github",
          "url": "https://github.com/sponsors/puzrin"
        },
        {
          "type": "github",
          "url": "https://github.com/sponsors/nodeca"
        }
      ],
      "license": "(MIT AND Zlib)"
    },
    "node_modules/performance-now": {
      "version": "2.1.0",
      "resolved": "https://registry.npmjs.org/performance-now/-/performance-now-2.1.0.tgz",
      "integrity": "sha512-7EAHlyLHI56VEIdK57uwHdHKIaAGbnXPiw0yWbarQZOKaKpvUIgW0jWRVLiatnM+XXlSwsanIBH/hzGMJulMow==",
      "license": "MIT",
      "optional": true
    },
    "node_modules/picocolors": {
      "version": "1.1.1",
      "resolved": "https://registry.npmjs.org/picocolors/-/picocolors-1.1.1.tgz",
      "integrity": "sha512-xceH2snhtb5M9liqDsmEw56le376mTZkEX/jEb/RxNFyegNul7eNslCXP9FDj/Lcu0X8KEyMceP2ntpaHrDEVA==",
      "dev": true,
      "license": "ISC"
    },
    "node_modules/postcss": {
      "version": "8.5.34",
      "resolved": "https://registry.npmjs.org/postcss/-/postcss-8.5.34.tgz",
      "integrity": "sha512-P1Qzj0XXZjMda74C7qiVnBG90UKNbyNUAOeQRBW8X63RsIMV57gevRqjnkELdwtZ/S2/uQFksJhmwuN8xShLPw==",
      "dev": true,
      "funding": [
        {
          "type": "opencollective",
          "url": "https://opencollective.com/postcss/"
        },
        {
          "type": "tidelift",
          "url": "https://tidelift.com/funding/github/npm/postcss"
        },
        {
          "type": "github",
          "url": "https://github.com/sponsors/ai"
        }
      ],
      "license": "MIT",
      "dependencies": {
        "nanoid": "^3.3.20",
        "picocolors": "^1.1.1",
        "source-map-js": "^1.2.4"
      },
      "engines": {
        "node": "^10 || ^12 || >=14"
      }
    },
    "node_modules/raf": {
      "version": "3.4.1",
      "resolved": "https://registry.npmjs.org/raf/-/raf-3.4.1.tgz",
      "integrity": "sha512-Sq4CW4QhwOHE8ucn6J34MqtZCeWFP2aQSmrlroYgqAV1PjStIhJXxYuTgUIfkEk7zTLjmIjLmU5q+fbD1NnOJA==",
      "license": "MIT",
      "optional": true,
      "dependencies": {
        "performance-now": "^2.1.0"
      }
    },
    "node_modules/react": {
      "version": "18.3.1",
      "resolved": "https://registry.npmjs.org/react/-/react-18.3.1.tgz",
      "integrity": "sha512-wS+hAgJShR0KhEvPJArfuPVN1+Hz1t0Y6n5jLrGQbkb4urgPE/0Rve+1kMB1v/oWgHgm4WIcV+i7F2pTVj+2iQ==",
      "license": "MIT",
      "dependencies": {
        "loose-envify": "^1.1.0"
      },
      "engines": {
        "node": ">=0.10.0"
      }
    },
    "node_modules/react-dom": {
      "version": "18.3.1",
      "resolved": "https://registry.npmjs.org/react-dom/-/react-dom-18.3.1.tgz",
      "integrity": "sha512-5m4nQKp+rZRb09LNH59GM4BxTh9251/ylbKIbpe7TpGxfJ+9kv6BLkLBXIjjspbgbnIBNqlI23tRnTWT0snUIw==",
      "license": "MIT",
      "dependencies": {
        "loose-envify": "^1.1.0",
        "scheduler": "^0.23.2"
      },
      "peerDependencies": {
        "react": "^18.3.1"
      }
    },
    "node_modules/react-refresh": {
      "version": "0.17.0",
      "resolved": "https://registry.npmjs.org/react-refresh/-/react-refresh-0.17.0.tgz",
      "integrity": "sha512-z6F7K9bV85EfseRCp2bzrpyQ0Gkw1uLoCel9XBVWPg/TjRj94SkJzUTGfOa4bs7iJvBWtQG0Wq7wnI0syw3EBQ==",
      "dev": true,
      "license": "MIT",
      "engines": {
        "node": ">=0.10.0"
      }
    },
    "node_modules/regenerator-runtime": {
      "version": "0.13.11",
      "resolved": "https://registry.npmjs.org/regenerator-runtime/-/regenerator-runtime-0.13.11.tgz",
      "integrity": "sha512-kY1AZVr2Ra+t+piVaJ4gxaFaReZVH40AKNo7UCX6W+dEwBo/2oZJzqfuN1qLq1oL45o56cPaTXELwrTh8Fpggg==",
      "license": "MIT",
      "optional": true
    },
    "node_modules/rgbcolor": {
      "version": "1.0.1",
      "resolved": "https://registry.npmjs.org/rgbcolor/-/rgbcolor-1.0.1.tgz",
      "integrity": "sha512-9aZLIrhRaD97sgVhtJOW6ckOEh6/GnvQtdVNfdZ6s67+3/XwLS9lBcQYzEEhYVeUowN7pRzMLsyGhK2i/xvWbw==",
      "license": "MIT OR SEE LICENSE IN FEEL-FREE.md",
      "optional": true,
      "engines": {
        "node": ">= 0.8.15"
      }
    },
    "node_modules/rollup": {
      "version": "4.69.2",
      "resolved": "https://registry.npmjs.org/rollup/-/rollup-4.69.2.tgz",
      "integrity": "sha512-r11X4mycgV5bGNZO36K8UrfeLvLDTyGDecTXleVN/Knv0R24n5FJrZ4jYsEKrcHX2imo22kkNK+nKW5VpFjIGA==",
      "dev": true,
      "license": "MIT",
      "dependencies": {
        "@types/estree": "^1.0.10"
      },
      "bin": {
        "rollup": "dist/bin/rollup"
      },
      "engines": {
        "node": ">=18.0.0",
        "npm": ">=8.0.0"
      },
      "optionalDependencies": {
        "@rollup/rollup-android-arm-eabi": "4.69.2",
        "@rollup/rollup-android-arm64": "4.69.2",
        "@rollup/rollup-android-x64": "4.69.2",
        "@rollup/rollup-darwin-arm64": "4.69.2",
        "@rollup/rollup-darwin-x64": "4.69.2",
        "@rollup/rollup-freebsd-arm64": "4.69.2",
        "@rollup/rollup-freebsd-x64": "4.69.2",
        "@rollup/rollup-linux-arm-gnueabihf": "4.69.2",
        "@rollup/rollup-linux-arm-musleabihf": "4.69.2",
        "@rollup/rollup-linux-arm64-gnu": "4.69.2",
        "@rollup/rollup-linux-arm64-musl": "4.69.2",
        "@rollup/rollup-linux-loong64-gnu": "4.69.2",
        "@rollup/rollup-linux-loong64-musl": "4.69.2",
        "@rollup/rollup-linux-ppc64-gnu": "4.69.2",
        "@rollup/rollup-linux-ppc64-musl": "4.69.2",
        "@rollup/rollup-linux-riscv64-gnu": "4.69.2",
        "@rollup/rollup-linux-riscv64-musl": "4.69.2",
        "@rollup/rollup-linux-s390x-gnu": "4.69.2",
        "@rollup/rollup-linux-x64-gnu": "4.69.2",
        "@rollup/rollup-linux-x64-musl": "4.69.2",
        "@rollup/rollup-openbsd-x64": "4.69.2",
        "@rollup/rollup-openharmony-arm64": "4.69.2",
        "@rollup/rollup-win32-arm64-msvc": "4.69.2",
        "@rollup/rollup-win32-ia32-msvc": "4.69.2",
        "@rollup/rollup-win32-x64-gnu": "4.69.2",
        "@rollup/rollup-win32-x64-msvc": "4.69.2",
        "fsevents": "~2.3.2"
      }
    },
    "node_modules/scheduler": {
      "version": "0.23.2",
      "resolved": "https://registry.npmjs.org/scheduler/-/scheduler-0.23.2.tgz",
      "integrity": "sha512-UOShsPwz7NrMUqhR6t0hWjFduvOzbtv7toDH1/hIrfRNIDBnnBWd0CwJTGvTpngVlmwGCdP9/Zl/tVrDqcuYzQ==",
      "license": "MIT",
      "dependencies": {
        "loose-envify": "^1.1.0"
      }
    },
    "node_modules/semver": {
      "version": "6.3.2",
      "resolved": "https://registry.npmjs.org/semver/-/semver-6.3.2.tgz",
      "integrity": "sha512-GYrCADwpu6yV5OAvchkQ27Z5wwMxWAEMg5NNWjyHh/5DboFFqbdbvYNIvZouQpxXyeMPoTOh0vdPYKlf0ZswdQ==",
      "dev": true,
      "license": "ISC",
      "bin": {
        "semver": "bin/semver.js"
      }
    },
    "node_modules/source-map-js": {
      "version": "1.3.0",
      "resolved": "https://registry.npmjs.org/source-map-js/-/source-map-js-1.3.0.tgz",
      "integrity": "sha512-pdUVfIWcK0kCgK831ibqkZDcL7I9zljjOu0TQFnA+fiQ6y1CYqYB7RkTOHHO45FGMg5P/Mvk/+4ToQ7gAYAL5Q==",
      "dev": true,
      "license": "BSD-3-Clause",
      "engines": {
        "node": ">=6.0.0"
      }
    },
    "node_modules/stackblur-canvas": {
      "version": "2.7.0",
      "resolved": "https://registry.npmjs.org/stackblur-canvas/-/stackblur-canvas-2.7.0.tgz",
      "integrity": "sha512-yf7OENo23AGJhBriGx0QivY5JP6Y1HbrrDI6WLt6C5auYZXlQrheoY8hD4ibekFKz1HOfE48Ww8kMWMnJD/zcQ==",
      "license": "MIT",
      "optional": true,
      "engines": {
        "node": ">=0.1.14"
      }
    },
    "node_modules/svg-pathdata": {
      "version": "6.0.3",
      "resolved": "https://registry.npmjs.org/svg-pathdata/-/svg-pathdata-6.0.3.tgz",
      "integrity": "sha512-qsjeeq5YjBZ5eMdFuUa4ZosMLxgr5RZ+F+Y1OrDhuOCEInRMA3x74XdBtggJcj9kOeInz0WE+LgCPDkZFlBYJw==",
      "license": "MIT",
      "optional": true,
      "engines": {
        "node": ">=12.0.0"
      }
    },
    "node_modules/text-segmentation": {
      "version": "1.0.3",
      "resolved": "https://registry.npmjs.org/text-segmentation/-/text-segmentation-1.0.3.tgz",
      "integrity": "sha512-iOiPUo/BGnZ6+54OsWxZidGCsdU8YbE4PSpdPinp7DeMtUJNJBoJ/ouUSTJjHkh1KntHaltHl/gDs2FC4i5+Nw==",
      "license": "MIT",
      "optional": true,
      "dependencies": {
        "utrie": "^1.0.2"
      }
    },
    "node_modules/tslib": {
      "version": "2.8.1",
      "resolved": "https://registry.npmjs.org/tslib/-/tslib-2.8.1.tgz",
      "integrity": "sha512-oJFu94HQb+KVduSUQL7wnpmqnfmLsOA/nAh6b6EH0wCEoK0/mPeXU6c3wKDV83MkOuHPRHtSXKKU99IBazS/2w==",
      "license": "0BSD"
    },
    "node_modules/update-browserslist-db": {
      "version": "1.4.0",
      "resolved": "https://registry.npmjs.org/update-browserslist-db/-/update-browserslist-db-1.4.0.tgz",
      "integrity": "sha512-WPJuOnjI9FWDct4fB+ej4Mz8opLaw5CDcZ2t44tFZ0vIQVYWzBhWR3mkixuUj/A7+vY4V9+ApOZ2YYLwdgq46w==",
      "dev": true,
      "funding": [
        {
          "type": "opencollective",
          "url": "https://opencollective.com/browserslist"
        },
        {
          "type": "tidelift",
          "url": "https://tidelift.com/funding/github/npm/browserslist"
        },
        {
          "type": "github",
          "url": "https://github.com/sponsors/ai"
        }
      ],
      "license": "MIT",
      "dependencies": {
        "escalade": "^3.2.0",
        "picocolors": "^1.1.1"
      },
      "bin": {
        "update-browserslist-db": "cli.js"
      },
      "peerDependencies": {
        "browserslist": ">= 4.21.0"
      }
    },
    "node_modules/utrie": {
      "version": "1.0.2",
      "resolved": "https://registry.npmjs.org/utrie/-/utrie-1.0.2.tgz",
      "integrity": "sha512-1MLa5ouZiOmQzUbjbu9VmjLzn1QLXBhwpUa7kdLUQK+KQ5KA9I1vk5U4YHe/X2Ch7PYnJfWuWT+VbuxbGwljhw==",
      "license": "MIT",
      "optional": true,
      "dependencies": {
        "base64-arraybuffer": "^1.0.2"
      }
    },
    "node_modules/vite": {
      "version": "5.4.21",
      "resolved": "https://registry.npmjs.org/vite/-/vite-5.4.21.tgz",
      "integrity": "sha512-o5a9xKjbtuhY6Bi5S3+HvbRERmouabWbyUcpXXUA1u+GNUKoROi9byOJ8M0nHbHYHkYICiMlqxkg1KkYmm25Sw==",
      "dev": true,
      "license": "MIT",
      "dependencies": {
        "esbuild": "^0.21.3",
        "postcss": "^8.4.43",
        "rollup": "^4.20.0"
      },
      "bin": {
        "vite": "bin/vite.js"
      },
      "engines": {
        "node": "^18.0.0 || >=20.0.0"
      },
      "funding": {
        "url": "https://github.com/vitejs/vite?sponsor=1"
      },
      "optionalDependencies": {
        "fsevents": "~2.3.3"
      },
      "peerDependencies": {
        "@types/node": "^18.0.0 || >=20.0.0",
        "less": "*",
        "lightningcss": "^1.21.0",
        "sass": "*",
        "sass-embedded": "*",
        "stylus": "*",
        "sugarss": "*",
        "terser": "^5.4.0"
      },
      "peerDependenciesMeta": {
        "@types/node": {
          "optional": true
        },
        "less": {
          "optional": true
        },
        "lightningcss": {
          "optional": true
        },
        "sass": {
          "optional": true
        },
        "sass-embedded": {
          "optional": true
        },
        "stylus": {
          "optional": true
        },
        "sugarss": {
          "optional": true
        },
        "terser": {
          "optional": true
        }
      }
    },
    "node_modules/yallist": {
      "version": "3.1.1",
      "resolved": "https://registry.npmjs.org/yallist/-/yallist-3.1.1.tgz",
      "integrity": "sha512-a4UGQaWPH59mOXUYnAG2ewncQS4i4F43Tv3JoAM+s2VDAmS9NsK8GpDMLrCHPksFT7h3K6TOoUNn2pb7RoXx4g==",
      "dev": true,
      "license": "ISC"
    }
  }
}
__MEDIA_ROSTER_EOF__

cat > 'package.json' <<'__MEDIA_ROSTER_EOF__'
{
  "name": "media-roster",
  "private": true,
  "version": "1.0.0",
  "type": "module",
  "scripts": {
    "dev": "vite",
    "build": "vite build",
    "preview": "vite preview"
  },
  "dependencies": {
    "@supabase/supabase-js": "^2.120.0",
    "jspdf": "^4.2.1",
    "jspdf-autotable": "^5.0.9",
    "react": "^18.3.1",
    "react-dom": "^18.3.1"
  },
  "devDependencies": {
    "@vitejs/plugin-react": "^4.3.3",
    "vite": "^5.4.10"
  }
}
__MEDIA_ROSTER_EOF__

cat > 'src/App.jsx' <<'__MEDIA_ROSTER_EOF__'
import { useCallback, useEffect, useMemo, useRef, useState } from "react";
import { ROLES, emptyService, countService, cloneService, autoMonth } from "./roster.js";
import { keyOf, monthKeyOf, shiftMonth, fmt, monthLabel, servicesIn } from "./dates.js";
import { supabase } from "./supabase.js";
import * as api from "./api.js";
import { loadLocal } from "./storage.js";
import { ADMIN_EMAIL, ADMIN_NAME } from "./config.js";
import Sheet from "./Sheet.jsx";

const WIDE = "(min-width: 1100px)";
const isWide = () => window.matchMedia && window.matchMedia(WIDE).matches;

function copyText(text, onDone, onFail) {
  const fallback = () => {
    const ta = document.createElement("textarea");
    ta.value = text;
    document.body.appendChild(ta);
    ta.select();
    try {
      document.execCommand("copy");
      onDone();
    } catch (e) {
      onFail();
    }
    document.body.removeChild(ta);
  };
  if (navigator.clipboard && navigator.clipboard.writeText) {
    navigator.clipboard.writeText(text).then(onDone, fallback);
  } else {
    fallback();
  }
}

const short = day => day.slice(0, 3);
const OVERVIEW = "overview";
const useHash = () => {
  const [hash, setHash] = useState(() => window.location.hash);
  useEffect(() => {
    const h = () => setHash(window.location.hash);
    window.addEventListener("hashchange", h);
    return () => window.removeEventListener("hashchange", h);
  }, []);
  return hash;
};

function RoleCard({ role, names, available, canEdit, onAdd, onRemove }) {
  return (
    <section className={`role${canEdit ? "" : " readonly"}`} style={{ "--c": role.color }}>
      <h2>
        {role.name}
        <span>{names.length} {canEdit ? "assigned" : names.length === 1 ? "person" : "people"}</span>
      </h2>
      <div className="chips">
        {names.length === 0 ? (
          <span className="empty">{canEdit ? "Nobody yet" : "Not assigned yet"}</span>
        ) : (
          names.map(n => (
            <span className={`chip${canEdit ? "" : " plain"}`} key={n}>
              {n}
              {canEdit ? (
                <button aria-label={`Remove ${n} from ${role.name}`} onClick={() => onRemove(role.name, n)}>×</button>
              ) : null}
            </span>
          ))
        )}
      </div>
      {canEdit ? (
        <select
          aria-label={`Add someone to ${role.name}`}
          value=""
          disabled={available.length === 0}
          onChange={e => onAdd(role.name, e.target.value)}
        >
          <option value="">{available.length ? "Add a person" : "Everyone is assigned"}</option>
          {available.map(p => (
            <option key={p} value={p}>{p}</option>
          ))}
        </select>
      ) : null}
    </section>
  );
}

function SignIn({ onDone }) {
  const [email, setEmail] = useState(ADMIN_EMAIL);
  const [password, setPassword] = useState("");
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);

  const submit = async e => {
    e.preventDefault();
    setBusy(true);
    setError("");
    try {
      await api.signIn(email.trim(), password);
      onDone();
    } catch (err) {
      setError(/invalid/i.test(err.message) ? "Wrong email or password." : err.message);
    }
    setBusy(false);
  };

  return (
    <div className="wrap narrow">
      <h1>Admin sign-in</h1>
      <p className="sub">Only the roster admin can sign in. Everyone else can view the roster without an account.</p>
      <form className="panel signin" onSubmit={submit}>
        <label>
          Email
          <input type="email" autoComplete="username" value={email} onChange={e => setEmail(e.target.value)} required />
        </label>
        <label>
          Password
          <input type="password" autoComplete="current-password" value={password} onChange={e => setPassword(e.target.value)} required autoFocus />
        </label>
        {error ? <p className="error" role="alert">{error}</p> : null}
        <button className="btn primary" type="submit" disabled={busy}>{busy ? "Signing in…" : "Sign in"}</button>
      </form>
      <p><a href="#" className="link">← Back to the roster</a></p>
    </div>
  );
}

function SetupNeeded() {
  return (
    <div className="wrap narrow">
      <h1>Media team roster</h1>
      <div className="panel">
        <h3>Database not connected</h3>
        <p className="sub">
          Add <code>VITE_SUPABASE_URL</code> and <code>VITE_SUPABASE_ANON_KEY</code> to a <code>.env</code> file
          (or your host's environment settings), then rebuild. See README.md.
        </p>
      </div>
    </div>
  );
}

export default function App() {
  if (!supabase) return <SetupNeeded />;
  return <Roster />;
}

function Roster() {
  const hash = useHash();
  const today = keyOf(new Date());
  const thisMonth = monthKeyOf(new Date());
  const [monthKey, setMonthKey] = useState(thisMonth);
  const [people, setPeople] = useState([]);
  const [services, setServices] = useState({});
  const [loaded, setLoaded] = useState(false);
  const [loadError, setLoadError] = useState("");
  const [session, setSession] = useState(null);
  const [authReady, setAuthReady] = useState(false);
  const [tab, setTab] = useState(null);
  const [newName, setNewName] = useState("");
  const [toast, setToast] = useState("");
  const [saving, setSaving] = useState(0);
  // Open beside the roster on big screens; on phones it opens full-screen from a button.
  const [sheetOpen, setSheetOpen] = useState(isWide);
  const closeSheet = useCallback(() => setSheetOpen(false), []);
  const pickFromSheet = key => {
    setTab(key);
    if (!isWide()) {
      setSheetOpen(false);
      window.scrollTo({ top: 0 });
    }
  };

  // Stop the page behind the full-screen sheet from scrolling on phones.
  useEffect(() => {
    if (!sheetOpen || isWide()) return;
    const prev = document.body.style.overflow;
    document.body.style.overflow = "hidden";
    return () => { document.body.style.overflow = prev; };
  }, [sheetOpen]);
  const inFlight = useRef(0);
  const stale = useRef(false);

  const email = session && session.user && session.user.email ? session.user.email.toLowerCase() : "";
  const canEdit = email === ADMIN_EMAIL.toLowerCase();

  const refresh = useCallback(() => {
    api.loadAll().then(
      d => {
        setServices(d.services);
        setPeople(d.people);
        setLoaded(true);
        setLoadError("");
      },
      e => setLoadError(e.message || "Couldn't load the roster.")
    );
  }, []);

  useEffect(() => {
    refresh();
    // While the admin is mid-save, hold live updates and reload once the saves finish.
    return api.subscribe(() => {
      if (inFlight.current > 0) stale.current = true;
      else refresh();
    });
  }, [refresh]);

  useEffect(() => {
    api.getSession().then(s => { setSession(s); setAuthReady(true); });
    return api.onAuth(s => setSession(s));
  }, []);

  useEffect(() => {
    if (!toast) return;
    const t = setTimeout(() => setToast(""), 2600);
    return () => clearTimeout(t);
  }, [toast]);

  const write = async fn => {
    inFlight.current += 1;
    setSaving(inFlight.current);
    try {
      await fn();
    } catch (e) {
      setToast(`Couldn't save: ${e.message || "unknown error"}`);
      stale.current = true;
    } finally {
      inFlight.current -= 1;
      setSaving(inFlight.current);
      if (inFlight.current === 0 && stale.current) {
        stale.current = false;
        refresh();
      }
    }
  };

  const dates = useMemo(() => servicesIn(monthKey), [monthKey]);
  const planOf = key => services[key] || emptyService();

  const defaultTab = (dates.find(s => s.key >= today) || dates[0]).key;
  const active = tab === OVERVIEW || dates.some(s => s.key === tab) ? tab : defaultTab;

  const goMonth = mk => {
    setMonthKey(mk);
    setTab(null);
  };

  const isPast = monthKey < thisMonth;
  const monthTag = monthKey === thisMonth ? "This month" : isPast ? "Past month" : "Upcoming month";
  const monthCount = dates.reduce((n, s) => n + countService(services[s.key]), 0);

  // Apply locally first so the screen responds at once, then save.
  const saveMany = changes => {
    setServices(prev => ({ ...prev, ...changes }));
    write(() => api.saveServices(changes));
  };
  const saveOne = (key, s) => saveMany({ [key]: s });

  const savePeopleList = next => {
    setPeople(next);
    write(() => api.savePeople(next));
  };

  const assign = (key, role, name) => {
    if (!name) return;
    const s = cloneService(planOf(key));
    s[role].push(name);
    saveOne(key, s);
  };

  const unassign = (key, role, name) => {
    const s = cloneService(planOf(key));
    s[role] = s[role].filter(n => n !== name);
    saveOne(key, s);
  };

  const clearService = key => saveOne(key, emptyService());

  const clearMonth = () => {
    if (monthCount > 0 && !window.confirm(`Clear all ${monthCount} assignments in ${monthLabel(monthKey)}?`)) return;
    const changes = {};
    dates.forEach(s => { if (services[s.key]) changes[s.key] = emptyService(); });
    saveMany(changes);
    setToast(`${monthLabel(monthKey)} is cleared`);
  };

  const autoAssign = () => {
    if (people.length === 0) {
      setToast("Add people to the team first");
      return;
    }
    if (monthCount > 0 && !window.confirm(`Replace the ${monthCount} assignments already in ${monthLabel(monthKey)}?`)) return;
    saveMany(autoMonth(people, dates.map(s => s.key)));
    setToast(`Filled all ${dates.length} services in ${monthLabel(monthKey)}`);
  };

  const addPerson = () => {
    const n = newName.trim();
    if (!n) return;
    if (people.some(p => p.toLowerCase() === n.toLowerCase())) {
      setToast(`${n} is already on the list`);
      return;
    }
    savePeopleList([...people, n]);
    setNewName("");
  };

  // Removing someone takes them off this month's and later services; past months stay as a record.
  const removePerson = name => {
    if (!window.confirm(`Remove ${name} from the team? They'll also come off ${monthLabel(monthKey)} and later months.`)) return;
    savePeopleList(people.filter(p => p !== name));
    const changes = {};
    Object.keys(services).forEach(k => {
      if (k.slice(0, 7) < monthKey) return;
      const s = cloneService(services[k]);
      ROLES.forEach(r => { s[r.name] = s[r.name].filter(n => n !== name); });
      if (countService(s) !== countService(services[k])) changes[k] = s;
    });
    if (Object.keys(changes).length) saveMany(changes);
  };

  // Data saved in this browser by the older, offline versions of the app.
  const local = useMemo(() => (canEdit ? loadLocal() : { services: {}, people: [] }), [canEdit]);
  const localNew = Object.keys(local.services).filter(k => !services[k]);
  const localPeopleNew = local.people.filter(p => !people.includes(p));
  const importLocal = () => {
    const changes = {};
    localNew.forEach(k => { changes[k] = local.services[k]; });
    if (localNew.length) saveMany(changes);
    if (localPeopleNew.length) savePeopleList([...people, ...localPeopleNew]);
    setToast("Copied to the online roster");
  };

  const summary = svc => {
    const s = planOf(svc.key);
    const lines = [`${svc.day}, ${fmt(svc.date)}`];
    ROLES.forEach(r => {
      const who = s[r.name];
      lines.push(`${r.name}: ${who.length ? who.join(", ") : "—"}`);
    });
    return lines.join("\n");
  };

  const copy = text =>
    copyText(text, () => setToast("Copied. Paste it into WhatsApp"), () => setToast("Copy is blocked in this browser"));

  const copyMonth = () => copy(`Media team, ${monthLabel(monthKey)}\n\n${dates.map(summary).join("\n\n")}`);

  const pastMonths = useMemo(() => {
    const counts = {};
    Object.keys(services).forEach(k => {
      const c = countService(services[k]);
      if (c) counts[k.slice(0, 7)] = (counts[k.slice(0, 7)] || 0) + c;
    });
    return Object.keys(counts).sort().reverse().map(mk => ({ mk, count: counts[mk] }));
  }, [services]);

  const rowNames = useMemo(() => {
    const planned = dates.flatMap(s => ROLES.flatMap(r => planOf(s.key)[r.name]));
    return people.concat(planned.filter((n, i) => planned.indexOf(n) === i && !people.includes(n)));
  }, [people, services, dates]);

  const roleOf = (key, name) => ROLES.find(r => planOf(key)[r.name].includes(name));

  if (hash === "#admin" && authReady && !session) return <SignIn onDone={() => { window.location.hash = ""; }} />;

  const renderService = svc => {
    const s = planOf(svc.key);
    const taken = ROLES.flatMap(r => s[r.name]);
    const available = people.filter(p => !taken.includes(p));
    const label = `${short(svc.day)} ${fmt(svc.date)}`;
    return (
      <div>
        <div className="bar">
          <button className="btn primary" onClick={() => copy(summary(svc))}>Copy {label}</button>
          {canEdit ? <button className="btn" onClick={() => clearService(svc.key)}>Clear {label}</button> : null}
        </div>
        <div className="grid">
          {ROLES.map(r => (
            <RoleCard
              key={r.name}
              role={r}
              names={s[r.name]}
              available={available}
              canEdit={canEdit}
              onAdd={(role, n) => assign(svc.key, role, n)}
              onRemove={(role, n) => unassign(svc.key, role, n)}
            />
          ))}
        </div>
        {canEdit || taken.length ? (
          <div className="free">
            <h3>{canEdit ? "Free" : "Not serving"} on {svc.day}, {fmt(svc.date)} ({available.length})</h3>
            {available.length === 0 ? (
              <span className="empty">Everyone has a role.</span>
            ) : (
              <div className="chips">
                {available.map(p => (
                  <span className="chip plain" key={p}>{p}</span>
                ))}
              </div>
            )}
          </div>
        ) : null}
      </div>
    );
  };

  const renderOverview = () => (
    <div>
      <div className="bar">
        <button className="btn primary" onClick={copyMonth}>Copy whole month</button>
      </div>
      <div className="table-scroll">
        <table className="month">
          <thead>
            <tr>
              <th className="sticky">Person</th>
              {dates.map(s => (
                <th key={s.key}>
                  {short(s.day)}
                  <small>{s.date.getDate()}</small>
                </th>
              ))}
              <th>Total</th>
            </tr>
          </thead>
          <tbody>
            {rowNames.map(p => {
              const total = dates.filter(s => roleOf(s.key, p)).length;
              return (
                <tr key={p}>
                  <td className="sticky"><strong>{p}</strong></td>
                  {dates.map(s => {
                    const r = roleOf(s.key, p);
                    return (
                      <td key={s.key}>
                        {r ? (
                          <span className="tag" style={{ "--c": r.color }} title={r.name}>{r.name.slice(0, 5)}</span>
                        ) : (
                          <span className="dim">–</span>
                        )}
                      </td>
                    );
                  })}
                  <td><strong>{total}</strong></td>
                </tr>
              );
            })}
          </tbody>
        </table>
      </div>
      <div className="legend">
        {ROLES.map(r => (
          <span key={r.name}><span className="tag" style={{ "--c": r.color }}>{r.name.slice(0, 5)}</span> {r.name}</span>
        ))}
      </div>
    </div>
  );

  const activeService = dates.find(s => s.key === active);

  return (
    <div className={`wrap${sheetOpen ? " with-sheet" : ""}`}>
      {session ? (
        <div className={`adminbar${canEdit ? "" : " warn"}`}>
          {canEdit ? (
            <span>
              <strong>Admin</strong> · Signed in as {ADMIN_NAME}
              <small>{saving ? "Saving…" : "All changes saved"}</small>
            </span>
          ) : (
            <span><strong>View only</strong> · {email} can't edit this roster</span>
          )}
          <button className="btn" onClick={() => api.signOut()}>Sign out</button>
        </div>
      ) : null}

      <header>
        <div>
          <h1>Media team roster</h1>
          <p className="sub">
            {canEdit
              ? "Assign Videography, Photography, Projection and Excerpts for every Tuesday, Thursday and Sunday of the month."
              : "Who's on Videography, Photography, Projection and Excerpts each Tuesday, Thursday and Sunday."}
          </p>
        </div>
        <div className="bar" style={{ margin: 0 }}>
          {canEdit ? <button className="btn primary" onClick={autoAssign}>Auto-assign month</button> : null}
          {canEdit ? <button className="btn" onClick={clearMonth}>Clear month</button> : null}
          <button className="btn" aria-expanded={sheetOpen} onClick={() => setSheetOpen(o => !o)}>
            {sheetOpen ? "Hide roster sheet" : "Roster sheet"}
          </button>
        </div>
      </header>

      {canEdit && (localNew.length || localPeopleNew.length) ? (
        <div className="panel notice">
          <span>
            This browser has {localNew.length} service{localNew.length === 1 ? "" : "s"}
            {localPeopleNew.length ? ` and ${localPeopleNew.length} name${localPeopleNew.length === 1 ? "" : "s"}` : ""} saved
            from the old offline version that aren't online yet.
          </span>
          <button className="btn primary" onClick={importLocal}>Copy them online</button>
        </div>
      ) : null}

      <div className="layout">
      <main className="main">
      <div className="weeknav">
        <button className="arrow" aria-label="Previous month" onClick={() => goMonth(shiftMonth(monthKey, -1))}>‹</button>
        <div className="label">
          {monthLabel(monthKey)}
          <small>{monthTag} · {dates.length} services</small>
        </div>
        <button className="arrow" aria-label="Next month" onClick={() => goMonth(shiftMonth(monthKey, 1))}>›</button>
        <button className="btn" disabled={monthKey === thisMonth} onClick={() => goMonth(thisMonth)}>This month</button>
      </div>

      {loadError ? (
        <div className="panel error-panel" role="alert">
          Couldn't load the roster: {loadError} <button className="btn" onClick={refresh}>Try again</button>
        </div>
      ) : null}

      {!loaded && !loadError ? (
        <p className="empty">Loading roster…</p>
      ) : loaded ? (
        <>
          <div className="tabs" role="tablist">
            <button className="tab" role="tab" aria-selected={active === OVERVIEW} onClick={() => setTab(OVERVIEW)}>Overview</button>
            {dates.map(s => (
              <button
                key={s.key}
                className={`tab${countService(services[s.key]) ? " filled" : ""}${s.key === today ? " today" : ""}`}
                role="tab"
                aria-selected={active === s.key}
                onClick={() => setTab(s.key)}
              >
                {short(s.day)}
                <small>{fmt(s.date)}</small>
              </button>
            ))}
          </div>

          {active === OVERVIEW ? renderOverview() : renderService(activeService)}

          <div className="panel">
            <h3>Months</h3>
            {pastMonths.length === 0 ? (
              <span className="empty">Months with assignments will be listed here.</span>
            ) : (
              <div className="history">
                {pastMonths.map(({ mk, count }) => (
                  <button key={mk} aria-current={mk === monthKey} onClick={() => goMonth(mk)}>
                    {monthLabel(mk)}
                    <small>{count} assignments{mk === thisMonth ? " · this month" : ""}</small>
                  </button>
                ))}
              </div>
            )}
          </div>

          {canEdit ? (
            <div className="panel">
              <h3>People ({people.length})</h3>
              <div className="add">
                <input
                  type="text"
                  placeholder="Add a name"
                  value={newName}
                  aria-label="New person's name"
                  onChange={e => setNewName(e.target.value)}
                  onKeyDown={e => { if (e.key === "Enter") addPerson(); }}
                />
                <button className="btn" onClick={addPerson}>Add</button>
              </div>
              <div className="people">
                {people.map(p => (
                  <span className="chip" key={p}>
                    {p}
                    <button aria-label={`Remove ${p} from the team`} onClick={() => removePerson(p)}>×</button>
                  </span>
                ))}
              </div>
            </div>
          ) : null}
        </>
      ) : null}
      </main>

      {sheetOpen && loaded ? (
        <Sheet
          monthKey={monthKey}
          dates={dates}
          planOf={planOf}
          today={today}
          active={active}
          onPick={pickFromSheet}
          onClose={closeSheet}
          onError={setToast}
        />
      ) : null}
      </div>

      {toast ? <div className="toast" role="status">{toast}</div> : null}
    </div>
  );
}
__MEDIA_ROSTER_EOF__

cat > 'src/Sheet.jsx' <<'__MEDIA_ROSTER_EOF__'
import { useEffect, useState } from "react";
import { ROLES, countService } from "./roster.js";
import { fmt, monthLabel } from "./dates.js";
import { downloadMonthPdf } from "./pdf.js";

// Side panel listing every service in the month with each task and who is on it.
export default function Sheet({ monthKey, dates, planOf, today, active, onPick, onClose, onError }) {
  const [making, setMaking] = useState(false);

  useEffect(() => {
    const onKey = e => { if (e.key === "Escape") onClose(); };
    window.addEventListener("keydown", onKey);
    return () => window.removeEventListener("keydown", onKey);
  }, [onClose]);

  const pdf = async () => {
    setMaking(true);
    try {
      await downloadMonthPdf({ monthKey, dates, planOf });
    } catch (e) {
      onError("Couldn't make the PDF. Check your connection and try again.");
    }
    setMaking(false);
  };

  const filled = dates.filter(s => countService(planOf(s.key)) > 0).length;

  return (
    <aside className="sheet" aria-label="Roster sheet">
      <div className="sheet-head">
        <div>
          <h2>Roster sheet</h2>
          <small>{monthLabel(monthKey)} · {filled} of {dates.length} services planned</small>
        </div>
        <button className="icon-btn" aria-label="Close roster sheet" onClick={onClose}>×</button>
      </div>
      <button className="btn primary block" onClick={pdf} disabled={making}>
        {making ? "Making PDF…" : "Download PDF"}
      </button>
      <div className="sheet-list">
        {dates.map(s => {
          const plan = planOf(s.key);
          return (
            <article
              key={s.key}
              className={`svc${s.key < today ? " past" : ""}${s.key === active ? " current" : ""}`}
            >
              <button className="svc-date" onClick={() => onPick(s.key)} aria-label={`Open ${s.day} ${fmt(s.date)}`}>
                <span>{s.day}, {fmt(s.date)}</span>
                {s.key === today ? <em>Today</em> : null}
                <span className="go" aria-hidden="true">›</span>
              </button>
              <dl>
                {ROLES.map(r => (
                  <div key={r.name} style={{ "--c": r.color }}>
                    <dt>{r.name}</dt>
                    <dd className={plan[r.name].length ? "" : "dim"}>
                      {plan[r.name].length ? plan[r.name].join(", ") : "Not assigned"}
                    </dd>
                  </div>
                ))}
              </dl>
            </article>
          );
        })}
      </div>
    </aside>
  );
}
__MEDIA_ROSTER_EOF__

cat > 'src/api.js' <<'__MEDIA_ROSTER_EOF__'
import { supabase } from "./supabase.js";
import { countService, normalizeService } from "./roster.js";

const SERVICES = "roster_services";
const SETTINGS = "roster_settings";

const check = ({ data, error }) => {
  if (error) throw error;
  return data;
};

export async function loadAll() {
  const [rows, peopleRow] = await Promise.all([
    supabase.from(SERVICES).select("service_date, plan").then(check),
    supabase.from(SETTINGS).select("value").eq("key", "people").maybeSingle().then(check)
  ]);
  const services = {};
  (rows || []).forEach(r => { services[r.service_date] = normalizeService(r.plan); });
  const list = peopleRow && Array.isArray(peopleRow.value) ? peopleRow.value.filter(x => typeof x === "string") : [];
  return { services, people: list };
}

// Write the given services. Empty ones are deleted so the table only holds real assignments.
export async function saveServices(map) {
  const keys = Object.keys(map);
  const rows = keys.filter(k => countService(map[k]) > 0).map(k => ({ service_date: k, plan: map[k] }));
  const empty = keys.filter(k => countService(map[k]) === 0);
  if (rows.length) check(await supabase.from(SERVICES).upsert(rows));
  if (empty.length) check(await supabase.from(SERVICES).delete().in("service_date", empty));
}

export async function savePeople(people) {
  check(await supabase.from(SETTINGS).upsert({ key: "people", value: people }));
}

export function subscribe(onChange) {
  const ch = supabase
    .channel("roster")
    .on("postgres_changes", { event: "*", schema: "public", table: SERVICES }, onChange)
    .on("postgres_changes", { event: "*", schema: "public", table: SETTINGS }, onChange)
    .subscribe();
  return () => supabase.removeChannel(ch);
}

export async function getSession() {
  const { data } = await supabase.auth.getSession();
  return data.session;
}

export function onAuth(cb) {
  const { data } = supabase.auth.onAuthStateChange((_e, session) => cb(session));
  return () => data.subscription.unsubscribe();
}

export async function signIn(email, password) {
  check(await supabase.auth.signInWithPassword({ email, password }));
}

export async function signOut() {
  await supabase.auth.signOut();
}
__MEDIA_ROSTER_EOF__

cat > 'src/config.js' <<'__MEDIA_ROSTER_EOF__'
// Only this account sees editing controls. The database enforces the same rule
// (see supabase/schema.sql), so changing it here alone does not grant access.
export const ADMIN_EMAIL = "busandcode@gmail.com";
export const ADMIN_NAME = "Andrew";
__MEDIA_ROSTER_EOF__

cat > 'src/dates.js' <<'__MEDIA_ROSTER_EOF__'
import { DAY_OF_WEEKDAY } from "./roster.js";

const pad = n => String(n).padStart(2, "0");

export const keyOf = d => `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`;
export const monthKeyOf = d => `${d.getFullYear()}-${pad(d.getMonth() + 1)}`;

export const parseKey = k => {
  const [y, m, d] = k.split("-").map(Number);
  return new Date(y, m - 1, d || 1);
};

export const shiftMonth = (mk, n) => {
  const d = parseKey(mk);
  return monthKeyOf(new Date(d.getFullYear(), d.getMonth() + n, 1));
};

export const fmt = (d, withYear) =>
  d.toLocaleDateString("en-GB", withYear ? { day: "numeric", month: "short", year: "numeric" } : { day: "numeric", month: "short" });

export const monthLabel = mk => parseKey(mk).toLocaleDateString("en-GB", { month: "long", year: "numeric" });

// Every Tuesday, Thursday and Sunday in the month, in date order.
export const servicesIn = mk => {
  const first = parseKey(mk);
  const out = [];
  for (let d = new Date(first); d.getMonth() === first.getMonth(); d.setDate(d.getDate() + 1)) {
    const day = DAY_OF_WEEKDAY[d.getDay()];
    if (day) out.push({ key: keyOf(d), day, date: new Date(d) });
  }
  return out;
};

// Used only to carry over data saved by the old weekly version.
const OLD_DAY_OFFSET = { Tuesday: 1, Thursday: 3, Sunday: 6 };
export const dateOfWeekDay = (weekKey, day) => {
  const d = parseKey(weekKey);
  d.setDate(d.getDate() + OLD_DAY_OFFSET[day]);
  return keyOf(d);
};
__MEDIA_ROSTER_EOF__

cat > 'src/main.jsx' <<'__MEDIA_ROSTER_EOF__'
import React from "react";
import { createRoot } from "react-dom/client";
import App from "./App.jsx";
import "./styles.css";

createRoot(document.getElementById("root")).render(
  <React.StrictMode>
    <App />
  </React.StrictMode>
);
__MEDIA_ROSTER_EOF__

cat > 'src/pdf.js' <<'__MEDIA_ROSTER_EOF__'
import { ROLES } from "./roster.js";
import { fmt, monthLabel } from "./dates.js";

// Print colours for each role (the light-theme colours from styles.css).
const ROLE_RGB = {
  Videography: [214, 51, 108],
  Photography: [232, 137, 12],
  Projection: [11, 143, 106],
  Excerpts: [112, 72, 232]
};
const INK = [16, 26, 51];
const MUTED = [93, 103, 131];

// The PDF library is only downloaded when someone actually asks for a PDF.
export async function downloadMonthPdf({ monthKey, dates, planOf }) {
  const [{ jsPDF }, { autoTable }] = await Promise.all([import("jspdf"), import("jspdf-autotable")]);
  const doc = new jsPDF({ orientation: "landscape", unit: "pt", format: "a4" });
  const pageW = doc.internal.pageSize.getWidth();
  const margin = 36;

  doc.setFont("helvetica", "bold");
  doc.setFontSize(20);
  doc.setTextColor(...INK);
  doc.text(`Media team roster - ${monthLabel(monthKey)}`, margin, margin + 14);
  doc.setFont("helvetica", "normal");
  doc.setFontSize(10);
  doc.setTextColor(...MUTED);
  doc.text(`${dates.length} services: every Tuesday, Thursday and Sunday. Generated ${fmt(new Date(), true)}.`, margin, margin + 32);

  const body = dates.map(s => {
    const plan = planOf(s.key);
    return [`${s.day.slice(0, 3)} ${fmt(s.date)}`, ...ROLES.map(r => (plan[r.name].length ? plan[r.name].join(", ") : "-"))];
  });

  autoTable(doc, {
    startY: margin + 46,
    margin: { left: margin, right: margin },
    head: [["Date", ...ROLES.map(r => r.name)]],
    body,
    theme: "grid",
    styles: { font: "helvetica", fontSize: 10, cellPadding: 6, textColor: INK, lineColor: [217, 222, 233], lineWidth: 0.5, valign: "middle" },
    headStyles: { fontStyle: "bold", textColor: [255, 255, 255], fillColor: INK },
    columnStyles: { 0: { fontStyle: "bold", cellWidth: 78 } },
    didParseCell: data => {
      if (data.section === "head" && data.column.index > 0) {
        data.cell.styles.fillColor = ROLE_RGB[ROLES[data.column.index - 1].name];
      }
      if (data.section === "body") {
        if (dates[data.row.index].day === "Sunday") data.cell.styles.fillColor = [244, 246, 251];
        if (data.cell.raw === "-") data.cell.styles.textColor = MUTED;
      }
    },
    didDrawPage: () => {
      const h = doc.internal.pageSize.getHeight();
      doc.setFontSize(9);
      doc.setTextColor(...MUTED);
      doc.text(`Page ${doc.getNumberOfPages()}`, pageW - margin, h - 18, { align: "right" });
    }
  });

  doc.save(`media-roster-${monthKey}.pdf`);
}
__MEDIA_ROSTER_EOF__

cat > 'src/roster.js' <<'__MEDIA_ROSTER_EOF__'
export const DAYS = ["Tuesday", "Thursday", "Sunday"];
export const DAY_OF_WEEKDAY = { 2: "Tuesday", 4: "Thursday", 0: "Sunday" };

export const ROLES = [
  { name: "Videography", color: "var(--video)" },
  { name: "Photography", color: "var(--photo)" },
  { name: "Projection", color: "var(--proj)" },
  { name: "Excerpts", color: "var(--exc)" }
];

export const DEFAULT_PEOPLE = [
  "Inioluwa", "Dada", "Seyi", "Ayomide", "Deborah", "Tolu",
  "Daniel Abiodun", "Ayanfe", "Pelumi Evang", "Joy", "Torere", "Andrew"
];

// A service is one Tuesday/Thursday/Sunday: { Videography: [...], Photography: [...], ... }
export const emptyService = () => Object.fromEntries(ROLES.map(r => [r.name, []]));

export const normalizeService = raw => {
  const base = emptyService();
  if (!raw || typeof raw !== "object") return base;
  ROLES.forEach(r => {
    const list = raw[r.name];
    if (Array.isArray(list)) base[r.name] = list.filter(x => typeof x === "string");
  });
  return base;
};

export const countService = s => (s ? ROLES.reduce((n, r) => n + s[r.name].length, 0) : 0);

export const cloneService = s => JSON.parse(JSON.stringify(s || emptyService()));

export const shuffle = list => {
  const a = list.slice();
  for (let i = a.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1));
    [a[i], a[j]] = [a[j], a[i]];
  }
  return a;
};

// Split people into one group per role, then rotate the groups through the roles
// service by service, so across a month everyone takes each role in turn.
export const autoMonth = (people, serviceKeys) => {
  const order = shuffle(people);
  const size = Math.ceil(order.length / ROLES.length);
  const groups = ROLES.map((_, i) => order.slice(i * size, (i + 1) * size));
  const out = {};
  serviceKeys.forEach((key, si) => {
    const s = emptyService();
    ROLES.forEach((r, ri) => {
      s[r.name] = groups[(ri + si) % ROLES.length].slice();
    });
    out[key] = s;
  });
  return out;
};
__MEDIA_ROSTER_EOF__

cat > 'src/storage.js' <<'__MEDIA_ROSTER_EOF__'
// Reads roster data the older versions of this app saved in the browser, so the admin
// can copy it into the online roster once.
import { DAYS, countService, normalizeService } from "./roster.js";
import { dateOfWeekDay } from "./dates.js";

const read = key => {
  try {
    const raw = localStorage.getItem(key);
    return raw ? JSON.parse(raw) : null;
  } catch (e) {
    return null;
  }
};

const isDateKey = k => /^\d{4}-\d{2}-\d{2}$/.test(k);

export function loadLocal() {
  const services = {};
  const weeks = read("media-roster:weeks");
  if (weeks && typeof weeks === "object") {
    Object.keys(weeks).forEach(wk => {
      if (!isDateKey(wk) || !weeks[wk]) return;
      DAYS.forEach(day => {
        const s = normalizeService(weeks[wk][day]);
        if (countService(s) > 0) services[dateOfWeekDay(wk, day)] = s;
      });
    });
  }
  const monthly = read("media-roster:services");
  if (monthly && typeof monthly === "object") {
    Object.keys(monthly).forEach(k => {
      const s = normalizeService(monthly[k]);
      if (isDateKey(k) && countService(s) > 0) services[k] = s;
    });
  }
  const p = read("media-roster:people");
  const people = Array.isArray(p) ? p.filter(x => typeof x === "string") : [];
  return { services, people };
}
__MEDIA_ROSTER_EOF__

cat > 'src/styles.css' <<'__MEDIA_ROSTER_EOF__'
:root{
  padding-top:env(safe-area-inset-top,0px);
  padding-bottom:env(safe-area-inset-bottom,0px);
  --bg:#eef1f6;--surface:#ffffff;--ink:#101a33;--muted:#5d6783;--line:#d9dee9;--accent:#2347f5;--accent-ink:#ffffff;--chip:#e6eaf4;
  --video:#d6336c;--photo:#e8890c;--proj:#0b8f6a;--exc:#7048e8;
  color-scheme:light;
}
@media (prefers-color-scheme:dark){
  :root:not([data-theme="light"]){
    --bg:#0c1222;--surface:#151d33;--ink:#eef1fa;--muted:#9aa5c4;--line:#27314f;--accent:#6b86ff;--accent-ink:#0c1222;--chip:#212b48;
    --video:#ff6b9a;--photo:#ffb04a;--proj:#3ddba8;--exc:#a58bff;
    color-scheme:dark;
  }
}
:root[data-theme="dark"]{
  --bg:#0c1222;--surface:#151d33;--ink:#eef1fa;--muted:#9aa5c4;--line:#27314f;--accent:#6b86ff;--accent-ink:#0c1222;--chip:#212b48;
  --video:#ff6b9a;--photo:#ffb04a;--proj:#3ddba8;--exc:#a58bff;
  color-scheme:dark;
}
*,*::before,*::after{box-sizing:inherit}
html{box-sizing:border-box}
html,body{margin:0}
body{background:var(--bg);color:var(--ink);font-family:"Bricolage Grotesque",system-ui,-apple-system,"Segoe UI",Roboto,sans-serif;line-height:1.45}
.wrap{max-width:1040px;margin:0 auto;padding:20px 16px 64px}
header{display:flex;flex-wrap:wrap;gap:12px;align-items:end;justify-content:space-between;margin-bottom:16px}
h1{font-size:clamp(28px,6vw,44px);line-height:1.05;margin:0;font-weight:800;letter-spacing:-.02em}
.sub{color:var(--muted);margin:6px 0 0;max-width:46ch}
button,select,input{font:inherit;color:inherit}
button{cursor:pointer}
button:disabled{cursor:default;opacity:.5}
:focus-visible{outline:3px solid var(--accent);outline-offset:2px}
.weeknav{display:flex;flex-wrap:wrap;align-items:center;gap:8px;margin-bottom:14px;background:var(--surface);border:1px solid var(--line);border-radius:14px;padding:10px}
.weeknav .label{flex:1;min-width:150px;text-align:center;font-weight:800;font-size:18px}
.weeknav .label small{display:block;font-weight:500;font-size:13px;color:var(--muted)}
.arrow{width:42px;height:42px;border-radius:10px;border:1px solid var(--line);background:var(--bg);font-size:20px;font-weight:700}
.tabs{display:flex;gap:6px;overflow-x:auto;padding-bottom:4px;margin-bottom:16px}
.tab{border:1px solid var(--line);background:var(--surface);padding:10px 18px;border-radius:999px;font-weight:700;white-space:nowrap}
.tab[aria-selected="true"]{background:var(--ink);color:var(--bg);border-color:var(--ink)}
.tab small{font-weight:500;opacity:.7;margin-left:6px}
.bar{display:flex;flex-wrap:wrap;gap:8px;align-items:center;margin-bottom:16px}
.btn{border:1px solid var(--line);background:var(--surface);padding:9px 14px;border-radius:10px;font-weight:600}
.btn.primary{background:var(--accent);color:var(--accent-ink);border-color:var(--accent)}
.btn:hover:not(:disabled){border-color:var(--ink)}
.grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(240px,1fr));gap:14px}
.role{background:var(--surface);border:1px solid var(--line);border-top:6px solid var(--c);border-radius:14px;padding:14px;display:flex;flex-direction:column;gap:10px;min-height:190px}
.role h2{margin:0;font-size:20px;display:flex;justify-content:space-between;align-items:baseline}
.role h2 span{font-size:14px;color:var(--muted);font-weight:500}
.chips{display:flex;flex-wrap:wrap;gap:6px;flex:1;align-content:flex-start}
.chip{display:inline-flex;align-items:center;gap:6px;background:var(--chip);border-radius:999px;padding:6px 8px 6px 12px;font-weight:600;font-size:15px}
.chip.plain{padding-right:12px}
.chip button{border:0;background:transparent;width:22px;height:22px;border-radius:50%;line-height:1;font-size:16px;color:var(--muted)}
.chip button:hover{background:var(--line);color:var(--ink)}
.empty{color:var(--muted);font-size:14px}
select,input[type=text]{width:100%;padding:10px 12px;border-radius:10px;border:1px solid var(--line);background:var(--bg)}
.free{margin-top:18px;background:var(--surface);border:1px dashed var(--line);border-radius:14px;padding:14px}
.free h3,.panel h3{margin:0 0 10px;font-size:16px}
.table-scroll{overflow-x:auto;background:var(--surface);border:1px solid var(--line);border-radius:14px}
table{border-collapse:collapse;width:100%;min-width:520px}
th,td{padding:10px 12px;text-align:left;border-bottom:1px solid var(--line);font-size:15px}
tr:last-child td{border-bottom:0}
th{font-weight:700;color:var(--muted);font-size:14px}
.tag{display:inline-block;border-radius:6px;padding:2px 8px;font-size:13px;font-weight:700;color:#fff;background:var(--c)}
.dim{color:var(--muted)}
.panel{margin-top:22px;background:var(--surface);border:1px solid var(--line);border-radius:14px;padding:14px}
.add{display:flex;gap:8px}
.add input{flex:1}
.people{display:flex;flex-wrap:wrap;gap:6px;margin-top:12px}
.history{display:grid;grid-template-columns:repeat(auto-fill,minmax(210px,1fr));gap:8px}
.history button{text-align:left;border:1px solid var(--line);background:var(--bg);border-radius:10px;padding:10px 12px;font-weight:600}
.history button[aria-current="true"]{border-color:var(--accent);box-shadow:inset 0 0 0 1px var(--accent)}
.history small{display:block;color:var(--muted);font-weight:500}
.toast{position:fixed;left:50%;transform:translateX(-50%);bottom:calc(20px + env(safe-area-inset-bottom,0px));background:var(--ink);color:var(--bg);padding:10px 16px;border-radius:10px;font-weight:600;max-width:90vw;text-align:center}
@media (prefers-reduced-motion:no-preference){.tab,.btn{transition:background .15s,border-color .15s}}
.tab.filled::after{content:"";display:inline-block;width:7px;height:7px;border-radius:50%;background:var(--proj);margin-left:8px;vertical-align:middle}
.tab.today:not([aria-selected="true"]){border-color:var(--accent)}
table.month{min-width:0}
table.month th,table.month td{padding:8px 6px;text-align:center;white-space:nowrap}
table.month th small{display:block;font-weight:500}
table.month .sticky{position:sticky;left:0;background:var(--surface);text-align:left;padding-left:12px;z-index:1;box-shadow:1px 0 0 var(--line)}
table.month .tag{font-size:12px;padding:2px 6px}
.legend{display:flex;flex-wrap:wrap;gap:12px;margin-top:10px;font-size:14px;color:var(--muted)}
/* Month nav: arrows always flank the label; "This month" drops to its own row on narrow screens */
.weeknav{display:grid;grid-template-columns:42px minmax(0,1fr) 42px auto;flex-wrap:nowrap}
.weeknav .label{min-width:0}
@media (max-width:480px){.weeknav .btn{grid-column:1/-1}}
/* Bigger touch targets for the remove buttons */
.chip{padding-right:4px}
.chip button{width:30px;height:30px;font-size:18px}
.wrap.narrow{max-width:460px}
.adminbar{display:flex;flex-wrap:wrap;gap:10px;align-items:center;justify-content:space-between;background:var(--surface);border:1px solid var(--accent);border-radius:12px;padding:8px 8px 8px 14px;margin-bottom:16px;font-size:15px}
.adminbar small{display:block;color:var(--muted)}
.adminbar.warn{border-color:var(--photo)}
.signin{display:flex;flex-direction:column;gap:12px}
.signin label{display:flex;flex-direction:column;gap:6px;font-weight:600}
.signin input{width:100%;padding:10px 12px;border-radius:10px;border:1px solid var(--line);background:var(--bg)}
.error{color:var(--video);margin:0;font-weight:600}
.error-panel{border-color:var(--video);margin:0 0 16px}
.notice{display:flex;flex-wrap:wrap;gap:10px;align-items:center;justify-content:space-between;margin:0 0 16px;border-color:var(--accent)}
.link{color:var(--accent);font-weight:600}
code{background:var(--chip);padding:1px 5px;border-radius:5px;font-size:.9em}
.role.readonly{min-height:0}
/* Roster sheet: beside the roster on wide screens, full-screen panel on phones and tablets */
.layout{display:block}
.sheet{position:fixed;inset:0;z-index:20;background:var(--surface);padding:16px 16px calc(16px + env(safe-area-inset-bottom,0px));overflow-y:auto;display:flex;flex-direction:column;gap:12px}
.sheet-head{display:flex;justify-content:space-between;align-items:flex-start;gap:10px}
.sheet-head h2{margin:0;font-size:22px;font-weight:800}
.sheet-head small{color:var(--muted)}
.icon-btn{width:40px;height:40px;flex:none;border-radius:10px;border:1px solid var(--line);background:var(--bg);font-size:22px;line-height:1}
.btn.block{width:100%}
.sheet-list{display:flex;flex-direction:column;gap:10px}
.svc{border:1px solid var(--line);border-radius:12px;background:var(--bg);overflow:hidden}
.svc.past{opacity:.6}
.svc.current{border-color:var(--accent);box-shadow:inset 0 0 0 1px var(--accent)}
.svc-date{display:flex;align-items:center;gap:8px;width:100%;border:0;background:transparent;padding:10px 12px 4px;font-weight:800;font-size:16px;text-align:left}
.svc-date em{font-style:normal;font-size:12px;font-weight:700;background:var(--accent);color:var(--accent-ink);border-radius:999px;padding:1px 8px}
.svc-date .go{margin-left:auto;color:var(--muted);font-size:20px}
.svc dl{margin:0;padding:2px 12px 10px}
.svc dl div{display:grid;grid-template-columns:104px minmax(0,1fr);gap:8px;padding:4px 0;border-top:1px dashed var(--line)}
.svc dl div:first-child{border-top:0}
.svc dt{font-size:13px;font-weight:700;color:var(--c)}
.svc dd{margin:0;font-size:14px;font-weight:600;overflow-wrap:anywhere}
.svc dd.dim{font-weight:500}
@media (min-width:1100px){
  .wrap.with-sheet{max-width:1440px}
  .with-sheet .layout{display:grid;grid-template-columns:minmax(0,1fr) 380px;gap:24px;align-items:start}
  .sheet{position:sticky;inset:auto;top:16px;z-index:auto;max-height:calc(100vh - 88px);border:1px solid var(--line);border-radius:14px}
}
/* Keep the sheet's title and PDF button in view; only the list of dates scrolls */
.sheet{overflow:hidden}
.sheet-list{flex:1;min-height:0;overflow-y:auto;overscroll-behavior:contain;padding-bottom:4px}
.svc{flex:none}
__MEDIA_ROSTER_EOF__

cat > 'src/supabase.js' <<'__MEDIA_ROSTER_EOF__'
import { createClient } from "@supabase/supabase-js";

const url = import.meta.env.VITE_SUPABASE_URL;
const key = import.meta.env.VITE_SUPABASE_ANON_KEY;

export const supabase = url && key ? createClient(url, key) : null;
__MEDIA_ROSTER_EOF__

cat > 'supabase/schema.sql' <<'__MEDIA_ROSTER_EOF__'
-- Media team roster: run this once in Supabase → SQL Editor → New query → Run.
-- Anyone can read the roster. Only the admin email below can change it.

-- 1. Who may edit. Change the email here if the admin ever changes.
create or replace function public.is_roster_admin()
returns boolean
language sql
stable
as $$
  select coalesce(lower(auth.jwt() ->> 'email') = 'busandcode@gmail.com', false)
$$;

-- 2. One row per service date (every Tuesday, Thursday and Sunday that has assignments).
create table if not exists public.roster_services (
  service_date date primary key,
  plan jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

-- 3. Settings, e.g. the team list under key 'people'.
create table if not exists public.roster_settings (
  key text primary key,
  value jsonb not null,
  updated_at timestamptz not null default now()
);

-- 4. Row Level Security: public read, admin-only write.
alter table public.roster_services enable row level security;
alter table public.roster_settings enable row level security;

drop policy if exists "Anyone can view services" on public.roster_services;
drop policy if exists "Admin inserts services" on public.roster_services;
drop policy if exists "Admin updates services" on public.roster_services;
drop policy if exists "Admin deletes services" on public.roster_services;
create policy "Anyone can view services" on public.roster_services for select to anon, authenticated using (true);
create policy "Admin inserts services" on public.roster_services for insert to authenticated with check (public.is_roster_admin());
create policy "Admin updates services" on public.roster_services for update to authenticated using (public.is_roster_admin()) with check (public.is_roster_admin());
create policy "Admin deletes services" on public.roster_services for delete to authenticated using (public.is_roster_admin());

drop policy if exists "Anyone can view settings" on public.roster_settings;
drop policy if exists "Admin inserts settings" on public.roster_settings;
drop policy if exists "Admin updates settings" on public.roster_settings;
drop policy if exists "Admin deletes settings" on public.roster_settings;
create policy "Anyone can view settings" on public.roster_settings for select to anon, authenticated using (true);
create policy "Admin inserts settings" on public.roster_settings for insert to authenticated with check (public.is_roster_admin());
create policy "Admin updates settings" on public.roster_settings for update to authenticated using (public.is_roster_admin()) with check (public.is_roster_admin());
create policy "Admin deletes settings" on public.roster_settings for delete to authenticated using (public.is_roster_admin());

grant select on public.roster_services, public.roster_settings to anon, authenticated;
grant insert, update, delete on public.roster_services, public.roster_settings to authenticated;

-- 5. Keep updated_at current.
create or replace function public.roster_touch()
returns trigger language plpgsql as $$
begin new.updated_at = now(); return new; end $$;
drop trigger if exists roster_services_touch on public.roster_services;
create trigger roster_services_touch before update on public.roster_services for each row execute function public.roster_touch();
drop trigger if exists roster_settings_touch on public.roster_settings;
create trigger roster_settings_touch before update on public.roster_settings for each row execute function public.roster_touch();

-- 6. Live updates: viewers' pages refresh by themselves when the roster changes.
do $$
begin
  begin alter publication supabase_realtime add table public.roster_services; exception when duplicate_object then null; end;
  begin alter publication supabase_realtime add table public.roster_settings; exception when duplicate_object then null; end;
end $$;

-- 7. Starting team list (only if none is saved yet).
insert into public.roster_settings (key, value) values (
  'people',
  '["Inioluwa","Dada","Seyi","Ayomide","Deborah","Tolu","Daniel Abiodun","Ayanfe","Pelumi Evang","Joy","Torere","Andrew"]'::jsonb
) on conflict (key) do nothing;
__MEDIA_ROSTER_EOF__

cat > 'vite.config.js' <<'__MEDIA_ROSTER_EOF__'
import { defineConfig } from "vite";
import react from "@vitejs/plugin-react";

export default defineConfig({
  plugins: [react()]
});
__MEDIA_ROSTER_EOF__

echo "Media roster files written to $(pwd)"
if [ ! -f .env ]; then
  echo "Next: create .env (see .env.example) with VITE_SUPABASE_URL and VITE_SUPABASE_ANON_KEY"
fi
echo "This update adds new packages, so run: npm install && npm run dev"
