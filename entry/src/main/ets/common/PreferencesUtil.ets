import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { Logger } from './Logger';

export class PreferencesUtil {
  private static instance: PreferencesUtil | null = null;
  private prefs: preferences.Preferences | null = null;
  private readonly tag: string = 'PreferencesUtil';

  static getInstance(): PreferencesUtil {
    if (PreferencesUtil.instance === null) {
      PreferencesUtil.instance = new PreferencesUtil();
    }
    return PreferencesUtil.instance;
  }

  private constructor() {
  }

  async init(context: common.Context): Promise<void> {
    try {
      this.prefs = await preferences.getPreferences(context, 'poem_prefs');
      Logger.info(this.tag, 'Preferences initialized');
    } catch (e) {
      Logger.error(this.tag, `Preferences init failed: ${JSON.stringify(e)}`);
    }
  }

  private getPrefs(): preferences.Preferences | null {
    return this.prefs;
  }

  async getBoolean(key: string, def: boolean = false): Promise<boolean> {
    const p = this.getPrefs();
    if (p === null) {
      return def;
    }
    try {
      return await p.get(key, def) as boolean;
    } catch (e) {
      Logger.error(this.tag, `getBoolean(${key}) failed: ${JSON.stringify(e)}`);
      return def;
    }
  }

  async getString(key: string, def: string = ''): Promise<string> {
    const p = this.getPrefs();
    if (p === null) {
      return def;
    }
    try {
      const v = await p.get(key, def);
      return v as string;
    } catch (e) {
      Logger.error(this.tag, `getString(${key}) failed: ${JSON.stringify(e)}`);
      return def;
    }
  }

  async getNumber(key: string, def: number = 0): Promise<number> {
    const p = this.getPrefs();
    if (p === null) {
      return def;
    }
    try {
      const v = await p.get(key, def);
      return Number(v);
    } catch (e) {
      Logger.error(this.tag, `getNumber(${key}) failed: ${JSON.stringify(e)}`);
      return def;
    }
  }

  async putBoolean(key: string, value: boolean): Promise<void> {
    const p = this.getPrefs();
    if (p === null) {
      return;
    }
    try {
      await p.put(key, value);
      await p.flush();
    } catch (e) {
      Logger.error(this.tag, `putBoolean(${key}) failed: ${JSON.stringify(e)}`);
    }
  }

  async putString(key: string, value: string): Promise<void> {
    const p = this.getPrefs();
    if (p === null) {
      return;
    }
    try {
      await p.put(key, value);
      await p.flush();
    } catch (e) {
      Logger.error(this.tag, `putString(${key}) failed: ${JSON.stringify(e)}`);
    }
  }

  async putNumber(key: string, value: number): Promise<void> {
    const p = this.getPrefs();
    if (p === null) {
      return;
    }
    try {
      await p.put(key, value);
      await p.flush();
    } catch (e) {
      Logger.error(this.tag, `putNumber(${key}) failed: ${JSON.stringify(e)}`);
    }
  }

  async delete(key: string): Promise<void> {
    const p = this.getPrefs();
    if (p === null) {
      return;
    }
    try {
      await p.delete(key);
      await p.flush();
    } catch (e) {
      Logger.error(this.tag, `delete(${key}) failed: ${JSON.stringify(e)}`);
    }
  }

  async clear(): Promise<void> {
    const p = this.getPrefs();
    if (p === null) {
      return;
    }
    try {
      await p.clear();
      await p.flush();
    } catch (e) {
      Logger.error(this.tag, `clear failed: ${JSON.stringify(e)}`);
    }
  }
}
