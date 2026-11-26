import { relationalStore } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { util } from '@kit.ArkTS';
import { DatabaseHelper } from '../model/DatabaseHelper';
import { Constant } from '../common/Constant';
import { PreferencesUtil } from '../common/PreferencesUtil';
import { Logger } from '../common/Logger';

const TAG: string = 'InitDataService';

export class SeedPoem {
  title: string;
  author: string;
  dynasty: string;
  content: string;
  notes: string;
  translation: string;

  constructor(title: string, author: string, dynasty: string, content: string, notes: string, translation: string) {
    this.title = title;
    this.author = author;
    this.dynasty = dynasty;
    this.content = content;
    this.notes = notes;
    this.translation = translation;
  }
}

interface SeedPoemJson {
  title: string;
  author: string;
  dynasty: string;
  content: string;
  notes: string;
  translation: string;
}

export class InitDataService {
  private static async loadSeeds(context: common.Context): Promise<SeedPoem[]> {
    const data: Uint8Array = await context.resourceManager.getRawFileContent('poems.json');
    const decoder: util.TextDecoder = util.TextDecoder.create('utf-8');
    const text: string = decoder.decodeToString(data);
    const jsonList: SeedPoemJson[] = JSON.parse(text) as SeedPoemJson[];
    const seeds: SeedPoem[] = [];
    for (const item of jsonList) {
      seeds.push(new SeedPoem(item.title, item.author, item.dynasty,
        item.content, item.notes, item.translation));
    }
    return seeds;
  }

  static async ensureInit(context: common.Context): Promise<void> {
    const inited: boolean = await PreferencesUtil.getInstance().getBoolean(Constant.STORAGE_FIRST_INIT, false);
    if (inited) {
      Logger.info(TAG, 'seed already initialized, skip');
      return;
    }
    const helper: DatabaseHelper = DatabaseHelper.getInstance();
    await helper.init(context);
    const store: relationalStore.RdbStore | null = helper.getStore();
    if (store === null) {
      return;
    }
    const count: number = await InitDataService.countPoems(store);
    if (count > 0) {
      await PreferencesUtil.getInstance().putBoolean(Constant.STORAGE_FIRST_INIT, true);
      return;
    }
    const seeds: SeedPoem[] = await InitDataService.loadSeeds(context);
    await helper.runInTransaction(async () => {
      const now: number = Date.now();
      for (const s of seeds) {
        const values: relationalStore.ValuesBucket = {
          'title': s.title,
          'author': s.author,
          'dynasty': s.dynasty,
          'content': s.content,
          'notes': s.notes,
          'translation': s.translation,
          'created_at': now
        };
        await store!!.insert(Constant.TABLE_POEM, values, relationalStore.ConflictResolution.ON_CONFLICT_REPLACE);
      }
    });
    await PreferencesUtil.getInstance().putBoolean(Constant.STORAGE_FIRST_INIT, true);
    Logger.info(TAG, `seed inserted: ${seeds.length} poems`);
  }

  private static async countPoems(store: relationalStore.RdbStore): Promise<number> {
    const rs: relationalStore.ResultSet = await store.querySql('SELECT COUNT(*) AS c FROM poem');
    let n: number = 0;
    if (rs.goToFirstRow()) {
      n = rs.getLong(rs.getColumnIndex('c'));
    }
    rs.close();
    return n;
  }
}
