# RN Base — React Native Template

## Structure

```
workspace/
├── rn-base/              ← this repo (template)
│   ├── android/          ← native Android (git tracked, build artifacts gitignored)
│   ├── ios/              ← native iOS (git tracked, build artifacts gitignored)
│   ├── src/              ← shared source code
│   ├── scripts/          ← rename script
│   ├── app.config.ts     ← app identity (name, bundle ID)
│   ├── package.json      ← locked versions
│   ├── package-lock.json ← lockfile (commit this!)
│   └── setup-native.sh   ← run once after cloning
└── create-app.sh         ← create a new project
```

## First-time setup (after cloning)

```bash
cd rn-base
bash setup-native.sh
```

This will:
1. Run `react-native init` to generate `android/` and `ios/`
2. `npm ci` — install exact versions from `package-lock.json`
3. `npm run rename` — patch app name in native files

Then build normally:
```bash
npm run android
npm run ios
```

---

## Create a new project

```bash
# Place create-app.sh next to rn-base/, then run:
bash create-app.sh
# or double-click (requires Git Bash as default .sh handler on Windows)
```

The script will:
1. Copy `rn-base/` to a new folder (skipping `node_modules`)
2. Update `app.config.ts` with the new name
3. `npm ci` (exact versions from lockfile)
4. `npm run rename` — renames Android, iOS, Xcode project, all files

---

## Rename app manually

Edit `app.config.ts`:
```ts
displayName: 'MyApp',
name: 'myapp',
bundleId: 'com.company.myapp',
packageName: 'com.company.myapp',
```

Then run:
```bash
npm run rename
```

---

## Source structure

```
src/
├── app/              # App entry point, providers (App.tsx)
├── features/         # Feature modules
│   └── [feature]/
│       ├── screens/
│       ├── hooks/
│       ├── store/
│       └── api/
├── navigation/       # RootNavigator, route types
└── shared/           # Shared across the app
    ├── components/
    ├── hooks/
    ├── lib/          # api.ts, queryClient.ts
    └── store/        # useAppStore.ts
```

## Path alias

Use `@app/` instead of relative paths:
```ts
import {api} from '@app/shared/lib/api';
import {useAppStore} from '@app/shared/store/useAppStore';
```

## Version locking

- **`package-lock.json`** must be committed to git — this guarantees identical installs across all machines
- Use `npm ci` instead of `npm install` when setting up
- Node version is locked via `.nvmrc` and `.node-version`

## Commands

| Command | Description |
|---|---|
| `npm run android` | Run on Android |
| `npm run ios` | Run on iOS |
| `npm run rename` | Rename app based on app.config.ts |
| `npm run typecheck` | TypeScript check |
| `npm ci` | Install exact versions from lockfile |
