import { relationalStore } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { Constant } from '../common/Constant';
import { Logger } from '../common/Logger';

const TAG: string = 'DatabaseHelper';

const CREATE_POEM: string = `CREATE TABLE IF NOT EXISTS ${Constant.TABLE_POEM} (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  author TEXT NOT NULL,
  dynasty TEXT NOT NULL,
  content TEXT NOT NULL,
  notes TEXT DEFAULT '',
  translation TEXT DEFAULT '',
  created_at INTEGER NOT NULL DEFAULT 0
)`;

const CREATE_COLLECT: string = `CREATE TABLE IF NOT EXISTS ${Constant.TABLE_COLLECT} (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  poem_id INTEGER NOT NULL,
  created_at INTEGER NOT NULL DEFAULT 0,
  FOREIGN KEY(poem_id) REFERENCES ${Constant.TABLE_POEM}(id) ON DELETE CASCADE
)`;

const CREATE_CHECKIN: string = `CREATE TABLE IF NOT EXISTS ${Constant.TABLE_CHECKIN} (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  poem_id INTEGER NOT NULL,
  check_date TEXT NOT NULL UNIQUE,
  FOREIGN KEY(poem_id) REFERENCES ${Constant.TABLE_POEM}(id) ON DELETE CASCADE
)`;

const CREATE_POEM_NOTE: string = `CREATE TABLE IF NOT EXISTS ${Constant.TABLE_POEM_NOTE} (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  poem_id INTEGER NOT NULL,
  content TEXT NOT NULL DEFAULT '',
  updated_at INTEGER NOT NULL DEFAULT 0,
  FOREIGN KEY(poem_id) REFERENCES ${Constant.TABLE_POEM}(id) ON DELETE CASCADE
)`;

const CREATE_QUIZ_RECORD: string = `CREATE TABLE IF NOT EXISTS ${Constant.TABLE_QUIZ_RECORD} (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  score INTEGER NOT NULL DEFAULT 0,
  total INTEGER NOT NULL DEFAULT 0,
  created_at INTEGER NOT NULL DEFAULT 0
)`;

const CREATE_QUIZ_RECORD_DETAIL: string = `CREATE TABLE IF NOT EXISTS ${Constant.TABLE_QUIZ_RECORD_DETAIL} (
  record_id INTEGER PRIMARY KEY,
  questions_json TEXT NOT NULL DEFAULT '',
  answers_json TEXT NOT NULL DEFAULT '',
  FOREIGN KEY(record_id) REFERENCES ${Constant.TABLE_QUIZ_RECORD}(id) ON DELETE CASCADE
)`;

const CREATE_WRONG_QUESTION: string = `CREATE TABLE IF NOT EXISTS ${Constant.TABLE_WRONG_QUESTION} (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  poem_id INTEGER NOT NULL,
  question_type TEXT NOT NULL,
  question TEXT NOT NULL,
  user_answer TEXT NOT NULL DEFAULT '',
  correct_answer TEXT NOT NULL DEFAULT '',
  mastered INTEGER NOT NULL DEFAULT 0,
  created_at INTEGER NOT NULL DEFAULT 0,
  FOREIGN KEY(poem_id) REFERENCES ${Constant.TABLE_POEM}(id) ON DELETE CASCADE
)`;

const CREATE_SEARCH_HISTORY: string = `CREATE TABLE IF NOT EXISTS ${Constant.TABLE_SEARCH_HISTORY} (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  keyword TEXT NOT NULL UNIQUE,
  created_at INTEGER NOT NULL DEFAULT 0
)`;

const CREATE_UNIQUE_INDEX_COLLECT: string =
  `CREATE UNIQUE INDEX IF NOT EXISTS idx_collect_poem ON ${Constant.TABLE_COLLECT}(poem_id)`;
const CREATE_INDEX_CHECKIN: string =
  `CREATE INDEX IF NOT EXISTS idx_checkin_date ON ${Constant.TABLE_CHECKIN}(check_date)`;
const CREATE_INDEX_CHECKIN_POEM: string =
  `CREATE INDEX IF NOT EXISTS idx_checkin_poem ON ${Constant.TABLE_CHECKIN}(poem_id)`;
const CREATE_INDEX_NOTE: string =
  `CREATE INDEX IF NOT EXISTS idx_note_poem ON ${Constant.TABLE_POEM_NOTE}(poem_id)`;
const CREATE_INDEX_WRONG: string =
  `CREATE INDEX IF NOT EXISTS idx_wrong_poem ON ${Constant.TABLE_WRONG_QUESTION}(poem_id)`;

export class DatabaseHelper {
  private static instance: DatabaseHelper | null = null;
  private store: relationalStore.RdbStore | null = null;
  private initPromise: Promise<void> | null = null;

  static getInstance(): DatabaseHelper {
    if (DatabaseHelper.instance === null) {
      DatabaseHelper.instance = new DatabaseHelper();
    }
    return DatabaseHelper.instance;
  }

  private constructor() {
  }

  getStore(): relationalStore.RdbStore | null {
    return this.store;
  }

  async init(context: common.Context): Promise<void> {
    if (this.initPromise === null) {
      this.initPromise = this.doInit(context);
    }
    await this.initPromise;
  }

  private async doInit(context: common.Context): Promise<void> {
    try {
      const config: relationalStore.StoreConfig = {
        name: Constant.DB_NAME,
        securityLevel: relationalStore.SecurityLevel.S1
      };
      const store: relationalStore.RdbStore = await relationalStore.getRdbStore(context, config);
      await this.enableForeignKeys(store);
      await this.createTables(store);
      await this.migrate(store);
      Logger.info(TAG, `RDB initialized, version=${store.version}`);
      // 建表 / 迁移全部成功后才对外可见，避免并发查询读到半成品库
      this.store = store;
    } catch (e) {
      this.store = null;
      this.initPromise = null;
      Logger.error(TAG, `RDB init failed: ${JSON.stringify(e)}`);
      throw new Error(`RDB init failed: ${e instanceof Error ? e.message : JSON.stringify(e)}`);
    }
  }

  private async enableForeignKeys(store: relationalStore.RdbStore): Promise<void> {
    try {
      await store.executeSql('PRAGMA foreign_keys = ON');
    } catch (e) {
      Logger.warn(TAG, `enable foreign keys failed: ${JSON.stringify(e)}`);
    }
  }

  private async createTables(store: relationalStore.RdbStore): Promise<void> {
    const statements: string[] = [
      CREATE_POEM, CREATE_COLLECT, CREATE_CHECKIN, CREATE_POEM_NOTE,
      CREATE_QUIZ_RECORD, CREATE_QUIZ_RECORD_DETAIL, CREATE_WRONG_QUESTION, CREATE_SEARCH_HISTORY,
      CREATE_INDEX_CHECKIN, CREATE_INDEX_CHECKIN_POEM,
      CREATE_INDEX_NOTE, CREATE_INDEX_WRONG
    ];
    for (const sql of statements) {
      await store.executeSql(sql);
    }
  }

  private async migrate(store: relationalStore.RdbStore): Promise<void> {
    const current: number = store.version;
    if (current < 2) {
      await store.executeSql(
        `DELETE FROM ${Constant.TABLE_COLLECT} WHERE id NOT IN (SELECT MIN(id) FROM ${Constant.TABLE_COLLECT} GROUP BY poem_id)`);
      await store.executeSql('DROP INDEX IF EXISTS idx_collect_poem');
      await store.executeSql(CREATE_UNIQUE_INDEX_COLLECT);
    }
    if (current < Constant.DB_VERSION) {
      store.version = Constant.DB_VERSION;
    }
  }

  async runInTransaction(task: () => Promise<void>): Promise<void> {
    if (this.store === null) {
      throw new Error('RDB not initialized');
    }
    await this.store.beginTransaction();
    try {
      await task();
      await this.store.commit();
    } catch (e) {
      try {
        await this.store.executeSql('ROLLBACK');
      } catch (rollbackErr) {
        Logger.error(TAG, `rollback failed: ${JSON.stringify(rollbackErr)}`);
      }
      Logger.error(TAG, `transaction failed & rollback: ${JSON.stringify(e)}`);
      throw new Error(`transaction failed: ${e instanceof Error ? e.message : JSON.stringify(e)}`);
    }
  }

  async clearBusinessTables(): Promise<void> {
    if (this.store === null) {
      return;
    }
    await this.runInTransaction(async () => {
      await this.store!!.executeSql(`DELETE FROM ${Constant.TABLE_COLLECT}`);
      await this.store!!.executeSql(`DELETE FROM ${Constant.TABLE_CHECKIN}`);
      await this.store!!.executeSql(`DELETE FROM ${Constant.TABLE_POEM_NOTE}`);
      await this.store!!.executeSql(`DELETE FROM ${Constant.TABLE_QUIZ_RECORD_DETAIL}`);
      await this.store!!.executeSql(`DELETE FROM ${Constant.TABLE_QUIZ_RECORD}`);
      await this.store!!.executeSql(`DELETE FROM ${Constant.TABLE_WRONG_QUESTION}`);
      await this.store!!.executeSql(`DELETE FROM ${Constant.TABLE_SEARCH_HISTORY}`);
    });
    Logger.info(TAG, 'business tables cleared, poem preserved');
  }

  async close(): Promise<void> {
    if (this.store !== null) {
      try {
        await this.store.close();
      } catch (e) {
        Logger.error(TAG, `RDB close failed: ${JSON.stringify(e)}`);
      }
      this.store = null;
      Logger.info(TAG, 'RDB closed');
    }
  }
}
