import preferences from '@ohos.data.preferences';

let prefs: preferences.Preferences;

async function getPreferences() {
  if (!prefs) {
    prefs = await preferences.getPreferences(globalThis.getContext(), 'user_info');
  }
  return prefs;
}

export async function saveLoginInfo(key: string, value: string) {
  const store = await getPreferences();
  await store.put(key, value);
  await store.flush(); // 刷新保存
}

export async function getLoginInfo(key: string, value: string) {
  const store = await getPreferences();
  return await store.get(key, value);
}

export async function clearLoginInfo(key: string) {
  const store = await getPreferences();
  await store.delete(key);
  await store.flush();
}