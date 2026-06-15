/**
 * Comprehensive project rename:
 * 1. react-native-rename  → renames iOS Xcode project and native directories
 * 2. Global find-and-replace → patches any remaining files
 *
 * Usage: npm run rename
 */

import {execSync} from 'child_process';
import fs from 'fs';
import path from 'path';
import appConfig from '../app.config';

const ROOT = process.cwd();

// Template defaults (original rn-base identity)
const OLD_NAME = 'rnbase';
const OLD_DISPLAY = 'RNBase';
const OLD_BUNDLE = 'com.company.rnbase';

const NEW_NAME = appConfig.name;
const NEW_DISPLAY = appConfig.displayName;
const NEW_BUNDLE = appConfig.bundleId;

if (OLD_NAME === NEW_NAME && OLD_BUNDLE === NEW_BUNDLE) {
  console.log('\n✅  Name is already correct. Nothing to do.\n');
  process.exit(0);
}

console.log('\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
console.log(` Rename: ${OLD_DISPLAY} → ${NEW_DISPLAY}`);
console.log(` Bundle: ${OLD_BUNDLE} → ${NEW_BUNDLE}`);
console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');

// Step 1: react-native-rename (handles Xcode project + native directory renames)
console.log('[1/2] Running react-native-rename...');
try {
  execSync(
    `npx react-native-rename "${NEW_DISPLAY}" -b "${NEW_BUNDLE}"`,
    {stdio: 'inherit', cwd: ROOT},
  );
} catch {
  console.error('react-native-rename failed, continuing with step 2...');
}

// Step 2: Global find-and-replace (patch any remaining files)
console.log('\n[2/2] Global find-and-replace...');

const SKIP_DIRS = new Set([
  'node_modules', '.git', 'build', 'Pods',
  '.gradle', '.cxx', 'DerivedData', '.idea',
]);

const TEXT_EXTENSIONS = new Set([
  '.ts', '.tsx', '.js', '.jsx', '.json',
  '.xml', '.gradle', '.kts', '.kt', '.java',
  '.swift', '.m', '.mm', '.h', '.c', '.cpp',
  '.plist', '.pbxproj', '.xcsettings', '.xcscheme', '.xcconfig',
  '.md', '.sh', '.txt', '.yaml', '.yml',
  '.env', '.properties', '.podspec', '.rb', '.storyboard',
]);

// Order matters: replace longer/more specific patterns first
const replacements: [RegExp, string][] = [
  [new RegExp(OLD_BUNDLE.replace(/\./g, '\\.'), 'g'), NEW_BUNDLE],
  [new RegExp(OLD_DISPLAY, 'g'), NEW_DISPLAY],
  [new RegExp(OLD_NAME.toUpperCase(), 'g'), NEW_NAME.toUpperCase()],
  [new RegExp(OLD_NAME, 'g'), NEW_NAME],
];

let patchedFiles = 0;

function processFile(filePath: string): void {
  try {
    const raw = fs.readFileSync(filePath);
    // Skip binary files
    if (raw.includes(0x00)) {return;}

    const content = raw.toString('utf8');
    const hasOldRef =
      content.includes(OLD_NAME) ||
      content.includes(OLD_DISPLAY) ||
      content.includes(OLD_BUNDLE);
    if (!hasOldRef) {return;}

    let updated = content;
    for (const [pattern, replacement] of replacements) {
      updated = updated.replace(pattern, replacement);
    }

    if (updated !== content) {
      fs.writeFileSync(filePath, updated, 'utf8');
      console.log(`  ✓ ${path.relative(ROOT, filePath)}`);
      patchedFiles++;
    }
  } catch {
    // skip unreadable files
  }
}

function walk(dir: string): void {
  let entries: fs.Dirent[];
  try {
    entries = fs.readdirSync(dir, {withFileTypes: true});
  } catch {
    return;
  }

  for (const entry of entries) {
    if (SKIP_DIRS.has(entry.name)) {continue;}
    const fullPath = path.join(dir, entry.name);

    if (entry.isDirectory()) {
      walk(fullPath);
    } else if (entry.isFile()) {
      const ext = path.extname(entry.name).toLowerCase();
      // Process: known text extensions, dotfiles, or files with no extension (Podfile, Makefile...)
      if (TEXT_EXTENSIONS.has(ext) || entry.name.startsWith('.') || ext === '') {
        processFile(fullPath);
      }
    }
  }
}

walk(ROOT);

console.log(`\n✅  Patched ${patchedFiles} file(s).`);
console.log('\n⚠️  Clean build required after rename:');
console.log('   Android : cd android && ./gradlew clean');
console.log('   iOS     : cd ios && pod install\n');
