import { mkdirSync } from 'node:fs';
import { resolve } from 'node:path';
import { createStore } from './store.mjs';

export const sessionName = 'oneflock_web';
let store;

export function reviewStore() {
  if (!store) {
    const directory = resolve(process.env.ONEFLOCK_REVIEW_DATA ?? '.local');
    mkdirSync(directory, { recursive: true, mode: 0o700 });
    store = createStore(resolve(directory, 'attendance.sqlite'));
  }
  return store;
}
