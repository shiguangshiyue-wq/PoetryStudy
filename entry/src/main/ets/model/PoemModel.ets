import { relationalStore } from '@kit.ArkData';
import { DatabaseHelper } from './DatabaseHelper';
import { Poem } from '../entity/Poem';
import { Constant } from '../common/Constant';
import { Logger } from '../common/Logger';
import { SqlUtil } from '../common/SqlUtil';

const TAG: string = 'PoemModel';

export class DynAuthorPair {
  dynasty: string = '';
  author: string = '';
}

export class PoemModel {
  private static getStore(): relationalStore.RdbStore {
    const s: relationalStore.RdbStore | null = DatabaseHelper.getInstance().getStore();
    if (s === null) {
      throw new Error('RDB not initialized');
    }
    return s;
  }

  static escapeLike(input: string): string {
    return SqlUtil.escapeLike(input);
  }

  static async countAll(): Promise<number> {
    const rs: relationalStore.ResultSet = await PoemModel.getStore().querySql('SELECT COUNT(*) AS c FROM poem');
    let n: number = 0;
    if (rs.goToFirstRow()) {
      n = rs.getLong(rs.getColumnIndex('c'));
    }
    rs.close();
    return n;
  }

  static async queryPage(page: number, dynasty: string = '', author: string = ''): Promise<Poem[]> {
    const limit: number = Constant.PAGE_SIZE;
    const offset: number = page * limit;
    let where: string = '';
    const args: string[] = [];
    if (dynasty.length > 0) {
      where += ' WHERE dynasty = ?';
      args.push(dynasty);
    }
    if (author.length > 0) {
      where += where.length > 0 ? ' AND author = ?' : ' WHERE author = ?';
      args.push(author);
    }
    const sql: string = `SELECT * FROM poem${where} ORDER BY id LIMIT ? OFFSET ?`;
    args.push(`${limit}`, `${offset}`);
    const rs: relationalStore.ResultSet = await PoemModel.getStore().querySql(sql, args);
    return PoemModel.readList(rs);
  }

  static async getById(id: number): Promise<Poem | null> {
    const rs: relationalStore.ResultSet = await PoemModel.getStore().querySql(
      'SELECT * FROM poem WHERE id = ?', [`${id}`]);
    const list: Poem[] = PoemModel.readList(rs);
    return list.length > 0 ? list[0] : null;
  }

  static async search(keyword: string, limit: number = 0): Promise<Poem[]> {
    const kw: string = keyword.trim();
    if (kw.length === 0) {
      return [];
    }
    const like: string = `%${PoemModel.escapeLike(kw)}%`;
    let sql: string =
      `SELECT * FROM poem WHERE title LIKE ? ESCAPE '\\' OR author LIKE ? ESCAPE '\\' OR content LIKE ? ESCAPE '\\' ORDER BY id`;
    const args: string[] = [like, like, like];
    if (limit > 0) {
      sql += ' LIMIT ?';
      args.push(`${limit}`);
    }
    const rs: relationalStore.ResultSet = await PoemModel.getStore().querySql(sql, args);
    return PoemModel.readList(rs);
  }

  static async getDynasties(): Promise<string[]> {
    const rs: relationalStore.ResultSet = await PoemModel.getStore().querySql(
      'SELECT DISTINCT dynasty FROM poem ORDER BY id');
    const out: string[] = [];
    while (rs.goToNextRow()) {
      out.push(rs.getString(rs.getColumnIndex('dynasty')));
    }
    rs.close();
    return out;
  }

  static async getAuthors(dynasty: string = ''): Promise<string[]> {
    let sql: string = 'SELECT DISTINCT author FROM poem';
    const args: string[] = [];
    if (dynasty.length > 0) {
      sql += ' WHERE dynasty = ?';
      args.push(dynasty);
    }
    sql += ' ORDER BY id';
    const rs: relationalStore.ResultSet = await PoemModel.getStore().querySql(sql, args);
    const out: string[] = [];
    while (rs.goToNextRow()) {
      out.push(rs.getString(rs.getColumnIndex('author')));
    }
    rs.close();
    return out;
  }

  static async getTodayPoem(): Promise<Poem | null> {
    // 用"本地零点"算天数序号，否则 UTC+8 会在早上 8 点才换诗，
    // 导致今日推荐与 checkin.check_date（本地日期）错位
    const days: number = Math.floor(new Date().setHours(0, 0, 0, 0) / (24 * 60 * 60 * 1000));
    // 一次 SQL 查询完成：COUNT + MOD 算出偏移量，直接取目标行
    // MAX(COUNT,1) 防止 COUNT=0 时出现 x % 0 -> NULL，SQLite 对 OFFSET NULL 会抛 datatype mismatch
    const sql: string =
      'SELECT * FROM poem ORDER BY id LIMIT 1 OFFSET (? % MAX((SELECT COUNT(*) FROM poem), 1))';
    const rs: relationalStore.ResultSet = await PoemModel.getStore().querySql(sql, [`${days}`]);
    const list: Poem[] = PoemModel.readList(rs);
    return list.length > 0 ? list[0] : null;
  }

  static async randomPoems(count: number): Promise<Poem[]> {
    const rs: relationalStore.ResultSet = await PoemModel.getStore().querySql(
      'SELECT * FROM poem ORDER BY RANDOM() LIMIT ?', [`${count}`]);
    return PoemModel.readList(rs);
  }

  static async getPoemsByIds(ids: number[]): Promise<Poem[]> {
    if (ids.length === 0) {
      return [];
    }
    const placeholders: string = ids.map(() => '?').join(',');
    const args: string[] = ids.map((n: number) => `${n}`);
    const rs: relationalStore.ResultSet = await PoemModel.getStore().querySql(
      `SELECT * FROM poem WHERE id IN (${placeholders})`, args);
    return PoemModel.readList(rs);
  }

  private static readList(rs: relationalStore.ResultSet): Poem[] {
    const list: Poem[] = [];
    while (rs.goToNextRow()) {
      const p: Poem = new Poem();
      p.id = rs.getLong(rs.getColumnIndex(Constant.FIELD_ID));
      p.title = rs.getString(rs.getColumnIndex(Constant.FIELD_TITLE));
      p.author = rs.getString(rs.getColumnIndex(Constant.FIELD_AUTHOR));
      p.dynasty = rs.getString(rs.getColumnIndex(Constant.FIELD_DYNASTY));
      p.content = rs.getString(rs.getColumnIndex(Constant.FIELD_CONTENT));
      p.notes = rs.getString(rs.getColumnIndex(Constant.FIELD_NOTES));
      p.translation = rs.getString(rs.getColumnIndex(Constant.FIELD_TRANSLATION));
      p.createdAt = rs.getLong(rs.getColumnIndex(Constant.FIELD_CREATED_AT));
      list.push(p);
    }
    rs.close();
    Logger.debug(TAG, `readList size=${list.length}`);
    return list;
  }
}
